#!/usr/bin/env bash
set -euo pipefail
base=$(cd "$(dirname "$0")/.." && pwd)
cd "$base"
lock=${1:-source.lock}
revision() {
    local sha
    sha=$(awk -v key="$1" '$1 == key {print $2}' "$lock")
    [[ $sha =~ ^[0-9a-f]{40}$ ]] || { echo "Invalid lock entry: $1" >&2; exit 1; }
    echo "$sha"
}
ref=$(revision immortalwrt)
mkdir openwrt
git -C openwrt init --quiet
git -C openwrt remote add origin https://github.com/padavanonly/immortalwrt-mt798x-6.6.git
git -C openwrt fetch --depth 1 origin "$ref"
git -C openwrt checkout --detach "$ref"
if [[ $ref == ec9ef10efc65da1e6d1de4e2c043c0e13d08eed8 ]]; then
    echo r33648-ec9ef10efc > openwrt/version
fi
for name in packages luci routing telephony; do
    case $name in
        packages|luci) owner=immortalwrt ;;
        *) owner=openwrt ;;
    esac
    printf 'src-git %s https://github.com/%s/%s.git^%s\n' "$name" "$owner" "$name" "$(revision "$name")"
done > openwrt/feeds.conf
cp -a package/. openwrt/package/
cp -a files/. openwrt/files/
cp config/tr3000.config openwrt/.config
cd openwrt
./scripts/feeds update -a
for name in packages luci routing telephony; do
    [[ $(git -C "feeds/$name" rev-parse HEAD) == $(awk -v key="$name" '$2==key {sub(/.*\^/,"",$3); print $3}' feeds.conf) ]]
done
cp "$base/overrides/dae/Makefile" feeds/packages/net/dae/
./scripts/feeds update -i packages
./scripts/feeds install -a
make defconfig
for option in TARGET_mediatek_filogic_DEVICE_cudy_tr3000-v1-ubootmod PACKAGE_{kmod-amneziawg,amneziawg-tools,luci-proto-amneziawg,dae,luci-app-dae} KERNEL_DEBUG_INFO_BTF; do
    grep -Fx "CONFIG_$option=y" .config || { echo "Missing $option"; exit 1; }
done
! grep -q '^CONFIG_PACKAGE_luci-app-openclash=y' .config || exit 1
