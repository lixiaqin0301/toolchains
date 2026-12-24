#!/bin/bash
set -euo pipefail
ver=$1
[[ -n "$ver" ]]

export MANPATH=
export PCP_DIR=
export LD_LIBRARY_PATH=
export PKG_CONFIG_PATH=
export INFOPATH=
export PATH="/home/lixq/toolchains/Miniforge3-$ver/bin:/home/lixq/toolchains/gcc/usr/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin"
export LDFLAGS="-static-libgcc -static-libstdc++"
export PKG_CONFIG_PATH="/home/lixq/toolchains/Miniforge3-$ver/lib/pkgconfig"

rm -rf /root/.pip
mkdir /root/.pip
cat > /root/.pip/pip.conf << EOF
[global]
index-url = https://repo.haplat.net/api/pypi/pypi-all/simple
EOF
rm -rf /root/.condarc
cat > /root/.condarc << EOF
show_channel_urls: true
default_channels:
  - https://repo.haplat.net/anaconda/pkgs/main
  - https://repo.haplat.net/anaconda/pkgs/r
  - https://repo.haplat.net/anaconda/pkgs/msys2
custom_channels:
  conda-forge: https://repo.haplat.net/anaconda/cloud
  msys2: https://repo.haplat.net/anaconda/cloud
  bioconda: https://repo.haplat.net/anaconda/cloud
  menpo: https://repo.haplat.net/anaconda/cloud
  pytorch: https://repo.haplat.net/anaconda/cloud
  simpleitk: https://repo.haplat.net/anaconda/cloud
report_errors: false
EOF
[[ -f "/share-rd/cdn_prd_cache/lixq/src/Miniforge3-$ver-Linux-x86_64.sh" ]]
rm -rf "/home/lixq/toolchains/Miniforge3-$ver"

bash "/share-rd/cdn_prd_cache/lixq/src/Miniforge3-$ver-Linux-x86_64.sh" -b -p "/home/lixq/toolchains/Miniforge3-$ver"

cd /home/lixq/toolchains
rm -rf Miniforge3
ln -s "Miniforge3-$ver" Miniforge3
/home/lixq/toolchains/Miniforge3/bin/pip3 install /tmp/onnxruntime-*_x86_64.whl
/home/lixq/toolchains/Miniforge3/bin/pip3 --trusted-host repo.haplat.net install aioquic ipython invoke neovim h11 pytz cryptography h2 hpack hyperframe json5 robotframework six websockets pytest pyparsing scapy pytest-timeout pytest-html python-jenkins markdown atlassian-python-api paramiko pycryptodome chardet requests requests_toolbelt atlassian urllib3 meson flask ipython invoke neovim h11 pytz cryptography h2 hpack hyperframe json5 robotframework six websockets pytest pyparsing scapy pytest-timeout pytest-html python-jenkins markdown atlassian-python-api paramiko pycryptodome chardet requests requests_toolbelt beautifulsoup4 atlassian urllib3 bs4 meson flask markdown PyYAML playwright atlassian-python-api lxml pip-review pyright ruff atheris
/home/lixq/toolchains/Miniforge3/bin/pip3 --trusted-host repo.haplat.net install "markitdown[all]"
/home/lixq/toolchains/Miniforge3/bin/pip3 install robotcode 'robotcode[languageserver]' robotframework-tidy robotframework-robocop
/home/lixq/toolchains/Miniforge3/bin/pip3 --trusted-host repo.haplat.net install cython
/home/lixq/toolchains/Miniforge3/bin/pip3 --trusted-host repo.haplat.net install pandas
rm -rf /home/lixq/toolchains/xorg-macros
/home/lixq/toolchains/Miniforge3/bin/conda create -y -p /home/lixq/toolchains/xorg-macros -c conda-forge --no-deps xorg-util-macros
for d in /home/lixq/toolchains/Miniforge3/lib/python*/site-packages; do
    [[ -d $d ]] || continue
    cat > "$d/shark-test.pth" << 'EOF'
/home/lixq/shark-test/lib
/home/lixq/shark-test/lib/archive
EOF
    cat > "$d/aigateway-test.pth" << 'EOF'
/home/lixq/aigateway-test-lib
/home/lixq/aigateway-test-lib/wsbot/nlib
EOF
done
