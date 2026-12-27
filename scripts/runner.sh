#!/usr/bin/env bash
set -euo pipefail
[[ ${RUNNER_ENVIRONMENT:-} == github-hosted && ${RUNNER_OS:-} == Linux ]]
df -h .
# Only remove unused SDKs from the disposable GitHub VM.
sudo rm -rf /usr/local/lib/android /usr/share/dotnet /opt/ghc /usr/local/.ghcup /usr/share/swift /usr/local/share/boost /opt/hostedtoolcache/CodeQL
sudo apt-get -o Acquire::Retries=3 update
sudo apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
    build-essential gcc-multilib g++-multilib binutils bison flex gettext gawk \
    autoconf automake autopoint libtool pkgconf libncurses-dev zlib1g-dev libssl-dev \
    libelf-dev libglib2.0-dev libgmp-dev libmpc-dev libmpfr-dev libyaml-dev libpython3-dev \
    clang llvm lld dwarves device-tree-compiler gperf help2man intltool cmake ninja-build \
    python3-pyelftools python3-ply python3-setuptools python3-docutils \
    curl wget unzip rsync cpio file patch busybox squashfs-tools re2c subversion swig texinfo xxd zstd \
    bzip2 xz-utils zip p7zip-full ccache jq libreadline-dev libltdl-dev libgnutls28-dev
sudo apt-get clean
df -h .
