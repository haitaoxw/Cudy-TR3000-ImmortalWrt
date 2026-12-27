#!/usr/bin/env bash
set -euo pipefail
base=$(cd "$(dirname "$0")/.." && pwd)
out="$base/out"
mkdir "$out"
cd "${1:-$base/openwrt}"
target=bin/targets/mediatek/filogic
image=immortalwrt-mediatek-filogic-cudy_tr3000-v1-ubootmod
for pkg in kmod-amneziawg amneziawg-tools luci-proto-amneziawg dae luci-app-dae; do
    grep -F "$pkg - " "$target/$image.manifest" | grep "^$pkg - "
done
if grep -qi openclash "$target/$image.manifest"; then exit 1; fi
(cd "$target" && sha256sum -c sha256sums)
cp "$target/$image"-{initramfs-kernel,squashfs-sysupgrade}.bin "$target/$image.manifest" "$out/"
cp "$target"/{config,feeds,version}.buildinfo "$target/profiles.json" "$out/"
cp "$target"/packages/kmod-amneziawg_*.ipk bin/packages/*/*/{amneziawg-tools,luci-proto-amneziawg,luci-lib-uqr}_*.ipk "$out/"
cp .config "$out/full.config"
cp "${LOCK_FILE:-$base/source.lock}" "$out/source.lock"
cd "$out"
# GitHub Releases replaces tildes in asset names with dots.
for file in *.ipk; do
    if [[ $file == *'~'* ]]; then mv "$file" "${file//\~/.}"; fi
done
sha256sum * > sha256sums
sha256sum -c sha256sums
