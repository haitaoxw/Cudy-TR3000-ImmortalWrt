#!/usr/bin/env bash
set -euo pipefail
base=$(cd "$(dirname "$0")/.." && pwd)
cd "$base"
revision() {
    local sha
    sha=$(awk -v key="$1" '$1 == key {print $2}' source.lock)
    [[ $sha =~ ^[0-9a-f]{40}$ ]] || { echo "Invalid lock entry: $1" >&2; exit 1; }
    echo "$sha"
}
checkout() {
    local dir=$1 repo=$2 ref=$3 attempt
    git -C "$dir" init -q || return 1
    git -C "$dir" remote add origin "https://github.com/$repo.git" || return 1
    for attempt in 1 2 3; do
        if timeout 90s git -C "$dir" -c http.lowSpeedLimit=1024 -c http.lowSpeedTime=25 fetch --no-tags --depth=1 origin "$ref"; then
            git -C "$dir" checkout --detach "$ref" || return 1
            [[ $(git -C "$dir" rev-parse HEAD) == "$ref" ]]
            return
        fi
        sleep "$((attempt * 5))"
    done
    return 1
}
ref=$(revision immortalwrt)
mkdir openwrt
if checkout openwrt padavanonly/immortalwrt-mt798x-6.6 "$ref"; then
    # LuCI uses path history, autocore uses the number of commits touching it.
    git -C openwrt config remote.origin.promisor true
    git -C openwrt config remote.origin.partialclonefilter blob:none
    timeout 360s git -C openwrt fetch --unshallow --filter=blob:none --no-tags origin "$ref" ||
        timeout 360s git -C openwrt fetch --unshallow --filter=blob:none --no-tags origin "$ref"
    git -C openwrt update-ref refs/remotes/origin/build "$ref"
    git -C openwrt checkout -q -b build --track origin/build
else
    # The migration snapshot is a git archive of exactly this upstream commit.
    [[ $ref == ec9ef10efc65da1e6d1de4e2c043c0e13d08eed8 ]] || exit 1
    archive="immortalwrt-$ref.tar.zst"
    curl -fLsS --connect-timeout 15 --retry 3 -o "$archive" "https://github.com/haitaoxw/Cudy-TR3000-ImmortalWrt/releases/download/v2-local-20261207/$archive"
    echo "646e3702ed73bed189619ce58c474077710bc282f256c03e7594708e2e1ffd4b  $archive" | sha256sum -c -
    tar -xf "$archive" --strip-components=1 -C openwrt
    echo 1784784897 > openwrt/version.date
fi
if [[ $ref == ec9ef10efc65da1e6d1de4e2c043c0e13d08eed8 ]]; then
    echo r33648-ec9ef10efc > openwrt/version
fi
scripts/patch-sysupgrade.sh
for name in packages luci routing telephony; do
    case $name in
        packages|luci) owner=immortalwrt ;;
        *) owner=openwrt ;;
    esac
    sha=$(revision "$name")
    mkdir -p "openwrt/feeds/$name"
    checkout "openwrt/feeds/$name" "$owner/$name" "$sha"
    printf 'src-git %s https://github.com/%s/%s.git^%s\n' "$name" "$owner" "$name" "$sha" >> openwrt/feeds.conf
done
scripts/components.py apply
cp -a package/. openwrt/package/
cp -a files/. openwrt/files/
cp overrides/dae/Makefile openwrt/feeds/packages/net/dae/
cd openwrt
./scripts/feeds update -i -a
./scripts/feeds install -a
# feeds install may regenerate an existing .config before all packages are visible.
cp "$base/config/tr3000.config" .config
make defconfig
for option in TARGET_mediatek_filogic_DEVICE_cudy_tr3000-v1-ubootmod PACKAGE_{kmod-amneziawg,amneziawg-tools,luci-proto-amneziawg,dae,luci-app-dae} KERNEL_DEBUG_INFO_BTF KERNEL_XDP_SOCKETS; do
    grep -Fx "CONFIG_$option=y" .config || { echo "Missing $option"; exit 1; }
done
if grep -q '^CONFIG_PACKAGE_luci-app-openclash=y' .config; then exit 1; fi
