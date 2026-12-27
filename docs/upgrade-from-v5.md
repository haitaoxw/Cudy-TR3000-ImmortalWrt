# 从 2026.12.27-r33659-3 首次升级

仅适用于 Cudy TR3000 V1 U-Boot Mod 的 112 MiB UBI 布局，且当前运行的是 [2026.12.27-r33659-3](https://github.com/haitaoxw/Cudy-TR3000-ImmortalWrt/releases/tag/2026.12.27-r33659-3)。升级由当前系统执行。该版仍将 TR3000 交给 FIT 处理器，缺少 `chosen/rootdisk` 时可能直接重启，继续运行旧固件。

先将配置备份下载到电脑，确认具备 U-Boot 救援条件。使用有线连接，保持供电。下面的命令只覆盖当前系统的升级脚本，不刷写固件或重启。原件保留在只读的 `/rom`。

```sh
sh -e <<'EOF_TR3000'
p=/lib/upgrade/platform.sh
[ "$(cat /tmp/sysinfo/board_name)" = "cudy,tr3000-v1-ubootmod" ]
grep -q "DISTRIB_REVISION='r33659-c377f2a926'" /rom/etc/openwrt_release
[ ! -e /sys/firmware/devicetree/base/chosen/rootdisk ]
grep -q '^mtd5: 07000000 00020000 "ubi"$' /proc/mtd
[ "$(cat /sys/class/ubi/ubi0/mtd_num)" = 5 ]
[ "$(cat /sys/class/ubi/ubi0_0/name)" = kernel ]
[ "$(cat /sys/class/ubi/ubi0_1/name)" = rootfs ]
[ "$(cat /sys/class/ubi/ubi0_2/name)" = rootfs_data ]
echo "d2d0aed430c973e4d8d0f7b3916345ab5bbb90abc3e3081e0a4856052ac686e8  $p" | sha256sum -c -
cmp "$p" "/rom$p"
t=$(mktemp "$p.XXXXXX")
trap 'rm -f "$t"' EXIT
sed '/cudy,tr3000-v1-ubootmod/d' "$p" > "$t"
sh -n "$t"
echo "55ace9c6a9e5837bfa0aea8d89477a3563288e6d5fe9d65ac73e7de2f5464394  $t" | sha256sum -c -
chmod 755 "$t"
mv -f "$t" "$p"
sync
echo 'TR3000 升级脚本已就绪'
EOF_TR3000
```

仅在出现“TR3000 升级脚本已就绪”后继续。任何检查失败都应停止，勿绕过检查或强制刷写。若尚未刷写固件，需要撤销上述操作，可在当前系统运行 `cp -p /rom/lib/upgrade/platform.sh /lib/upgrade/platform.sh && sync`。

通过 LuCI 上传带有 `platform.sha256` 的发布版中对应的 `squashfs-sysupgrade.bin`，先按 `sha256sums` 核对镜像，再确认保留配置升级。刷写会重建 UBI 卷，保留配置仅恢复选定文件，不保证保留额外安装的软件包。

如果前后使用相同的上游提交，系统版本号可能保持不变。重启后执行 `sha256sum /rom/lib/upgrade/platform.sh`，与发布页 `platform.sha256` 中的值核对。再执行 `cmp /rom/lib/upgrade/platform.sh /lib/upgrade/platform.sh && echo OK` 确认实际使用的脚本与新固件内置版本相同。
