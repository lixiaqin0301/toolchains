#!/bin/bash
set -euo pipefail
name=$(basename "${BASH_SOURCE[0]}" .sh)
name=${name#build_}
ver=$1
DESTDIR=$2
srcpath=/share-rd/cdn_prd_cache/lixq/src/$name-$ver.tar.bz2
[[ -n $DESTDIR ]]
[[ -f $srcpath ]]

export MANPATH=
export PCP_DIR=
export LD_LIBRARY_PATH=
export PKG_CONFIG_PATH=
export INFOPATH=
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin"
export LD_RUN_PATH="$DESTDIR/usr/lib64"

cd /home/lixq/src
rm -rf "$name-$ver"
tar -xf "$srcpath"
cd "/home/lixq/src/$name-$ver"
make -s "-j$(nproc)"
make -s "-j$(nproc)" install DESTDIR="$DESTDIR" PREFIX=/usr

cd "$DESTDIR"/lib64
rm -f libkeyutils.so
ln -s libkeyutils.so.1 libkeyutils.so

for d in lib lib64; do
    mkdir -p "$DESTDIR"/usr/$d
    cd "$DESTDIR"/usr/$d
    [[ -L libkeyutils.so.1 ]] || ln -s ../../lib64/libkeyutils.so.1.* libkeyutils.so.1
    [[ -L libkeyutils.so ]] || ln -s libkeyutils.so.1 libkeyutils.so
done
