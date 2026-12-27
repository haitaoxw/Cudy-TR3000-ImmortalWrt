#!/usr/bin/env bash
# Run on the build host only. Replace every flash handler with a recorder.
set -euo pipefail
platform=$1
nand=$2
busybox ash -n "$platform"
for setting in 'CI_UBIPART="${CI_UBIPART:-ubi}"' 'CI_KERNPART="${CI_KERNPART:-kernel}"' 'CI_ROOTPART="${CI_ROOTPART:-rootfs}"'; do
    grep -Fxq "$setting" "$nand" || { echo "Review NAND defaults: $setting" >&2; exit 1; }
done

busybox ash -es -- "$platform" <<'ASH'
. "$1"
board_name() { echo "$board"; }
nand_do_upgrade() { echo "nand:$1"; }
fit_do_upgrade() { echo "fit:$1"; }
default_do_upgrade() { echo "default:$1"; }
emmc_do_upgrade() { echo "emmc:$1"; }
check_route() {
    board=$1
    actual=$(platform_do_upgrade test.bin)
    echo "$board -> $actual"
    [ "$actual" = "$2:test.bin" ] || { echo "Expected $2 for $board" >&2; exit 1; }
}
check_route cudy,tr3000-v1-ubootmod nand
check_route cudy,wbr3000uax-v1-ubootmod fit
ASH
