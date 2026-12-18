#!/bin/bash
set -euo pipefail
name=$(basename "${BASH_SOURCE[0]}" .sh)
name=${name#build_}
ver=v$1
DESTDIR=$2
srcpath=/share-rd/cdn_prd_cache/lixq/src/$name-$ver.tar.gz
[[ -n $DESTDIR ]]
[[ -f $srcpath ]]

export MANPATH=
export PCP_DIR=
export LD_LIBRARY_PATH=
export PKG_CONFIG_PATH=
export INFOPATH=
export PATH="$DESTDIR/usr/bin:/home/lixq/toolchains/Miniforge3/bin:/home/lixq/toolchains/gcc/usr/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin"
export CPPFLAGS="-I$DESTDIR/usr/include --sysroot=$DESTDIR"
export LDFLAGS=" -L$DESTDIR/lib64 -L$DESTDIR/usr/lib64 -Wl,-rpath-link,$DESTDIR/lib64:$DESTDIR/usr/lib64 --sysroot=$DESTDIR -Wl,-rpath,$DESTDIR/lib64:$DESTDIR/usr/lib64 -Wl,--dynamic-linker=$DESTDIR/lib64/ld-linux-x86-64.so.2"
export LIBRARY_PATH="$DESTDIR/usr/lib64:$DESTDIR/lib64"
export GCONV_PATH="$DESTDIR/usr/lib64/gconv"

mkdir -p "$DESTDIR/usr/lib64"
cd "$DESTDIR/usr/lib64"
for p in /home/lixq/toolchains/gcc/usr/lib64/libgcc* /home/lixq/toolchains/gcc/usr/lib64/libstdc++.s*[0-9o]; do
    [[ -f $(basename "$p") ]] && continue
    if [[ -L $p ]]; then
        ln -sf "$(readlink "$p")" "$(basename "$p")"
    else
        cp "$p" .
    fi
done

cd /home/lixq/src
rm -rf "$name-$ver"
tar -xf "$srcpath"
cd "/home/lixq/src/$name-$ver"
./configure "--prefix=$DESTDIR/usr" --shared
make -s "-j$(nproc)"
make -s "-j$(nproc)" install

cd "$DESTDIR/usr/lib"
[[ -f libnode.so ]] || ln -s libnode.so.[1-9]* libnode.so

"$DESTDIR/usr/bin/npm" config set registry https://repo.haplat.net/npm/
"$DESTDIR/usr/bin/npm" config set strict-ssl false
"$DESTDIR/usr/bin/npm" update -g --allow-remote=all
"$DESTDIR/usr/bin/npm" install -g markdownlint-cli2 --allow-remote=all
"$DESTDIR/usr/bin/npm" install -g prettier --allow-remote=all
"$DESTDIR/usr/bin/npm" install -g typescript --allow-remote=all
"$DESTDIR/usr/bin/npm" install -g typescript-language-server --allow-remote=all
"$DESTDIR/usr/bin/npm" install -g @vtsls/language-server --allow-remote=all
"$DESTDIR/usr/bin/npm" install -g bash-language-server --allow-remote=all
"$DESTDIR/usr/bin/npm" install -g markdown-toc --allow-remote=all
"$DESTDIR/usr/bin/npm" install -g neovim --allow-remote=all
"$DESTDIR/usr/bin/npm" install -g @copilotkit/aimock --allow-remote=all
ts_lsp_ver=$(grep '"version":' "$DESTDIR/usr/lib/node_modules/typescript-language-server/package.json" | awk -F '"' '{print $4}')
if [[ $ts_lsp_ver == 6.* ]]; then
    mkdir -p "$DESTDIR/usr/lib/node_modules/typescript-language-server/node_modules"
    ln -sfn /usr/lib/code-server/lib/vscode/extensions/node_modules/typescript "$DESTDIR/usr/lib/node_modules/typescript-language-server/node_modules/typescript"
fi
