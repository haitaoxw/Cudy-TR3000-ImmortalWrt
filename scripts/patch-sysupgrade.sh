#!/usr/bin/env bash
set -euo pipefail
base=$(cd "$(dirname "$0")/.." && pwd)
cd "${1:-$base/openwrt}"
platform=target/linux/mediatek/filogic/base-files/lib/upgrade/platform.sh
patchfile="$base/patches/001-tr3000-ubootmod-nand-sysupgrade.patch"
if git apply --check "$patchfile" 2>/dev/null; then
    git apply "$patchfile"
elif git apply --reverse --check "$patchfile" 2>/dev/null; then
    echo "TR3000 already uses the patched layout"
else
    echo "TR3000 upgrade logic changed upstream. Review the NAND patch before building." >&2
    exit 1
fi
"$base/scripts/check-sysupgrade.sh" "$PWD/$platform" "$PWD/package/base-files/files/lib/upgrade/nand.sh"
