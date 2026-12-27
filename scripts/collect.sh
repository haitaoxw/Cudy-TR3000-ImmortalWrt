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
# Verify the installed script inside the sysupgrade image before publishing.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
tar -xOf "$target/$image-squashfs-sysupgrade.bin" sysupgrade-cudy_tr3000-v1-ubootmod/root > "$tmp/root.squashfs"
for file in platform.sh nand.sh; do
    unsquashfs -cat "$tmp/root.squashfs" "lib/upgrade/$file" > "$tmp/$file"
done
cmp target/linux/mediatek/filogic/base-files/lib/upgrade/platform.sh "$tmp/platform.sh"
"$base/scripts/check-sysupgrade.sh" "$tmp/platform.sh" "$tmp/nand.sh"
sha256sum "$tmp/platform.sh" | awk '{print $1 "  /rom/lib/upgrade/platform.sh"}' > "$out/platform.sha256"
cp "$target/$image"-{initramfs-kernel,squashfs-sysupgrade}.bin "$target/$image.manifest" "$out/"
cp "$target"/{config,feeds,version}.buildinfo "$target/profiles.json" "$out/"
cp "$target"/packages/kmod-amneziawg_*.ipk bin/packages/*/*/{amneziawg-tools,luci-proto-amneziawg,luci-lib-uqr}_*.ipk "$out/"
cp .config "$out/full.config"
cp "$base"/{source,components}.lock "$out/"
cd "$out"
# GitHub Releases replaces tildes in asset names with dots.
for file in *.ipk; do
    if [[ $file == *'~'* ]]; then mv "$file" "${file//\~/.}"; fi
done
sha256sum * > sha256sums
sha256sum -c sha256sums
