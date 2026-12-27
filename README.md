# Cudy TR3000 V1 · ImmortalWrt

仅适用于 **U-Boot Mod 的 112 MiB UBI 分区布局**，请勿刷入原厂分区或其他机型。

基于 [ImmortalWrt 24.10 / Linux 6.6](https://github.com/padavanonly/immortalwrt-mt798x-6.6)，内置 LuCI、AmneziaWG、DAE 和 `dae-update`。

## [下载固件](https://github.com/haitaoxw/Cudy-TR3000-ImmortalWrt/releases)

| 文件 | 用途 |
| --- | --- |
| `*-squashfs-sysupgrade.bin` | OpenWrt 系统内升级 |
| `*-initramfs-kernel.bin` | 临时启动与救援 |
| `sha256sums` | 校验下载文件 |

自动构建以预发布版提供。刷写前请备份配置并核对 SHA256。

## 编译

- [手动编译](https://github.com/haitaoxw/Cudy-TR3000-ImmortalWrt/actions/workflows/build.yml) 默认使用 [锁定版本](source.lock)，可勾选最新上游源码及 feeds。
- 北京时间每天 04:17 检查更新，周日 05:17 有变化时自动编译。DAE 和 AmneziaWG 跟随上游稳定版本。
