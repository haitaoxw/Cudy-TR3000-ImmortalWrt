# Cudy TR3000 V1 U-Boot Mod · ImmortalWrt V2

[编译工作流](https://github.com/haitaoxw/Cudy-TR3000-ImmortalWrt/actions/workflows/build.yml) · [上游检查](https://github.com/haitaoxw/Cudy-TR3000-ImmortalWrt/actions/workflows/updates.yml) · [下载固件](https://github.com/haitaoxw/Cudy-TR3000-ImmortalWrt/releases)

仅构建 V2，包含 AmneziaWG、DAE、LuCI 和 `dae-update`。设备标识为 `cudy_tr3000-v1-ubootmod`。**请勿刷入原厂分区或其他型号。** 自动构建均为预发布版，需要实机验证。请先备份、核对分区和恢复方式，首次启动后设置强密码。

## TR3000 系统内升级

本项目的 [升级补丁](patches/001-tr3000-ubootmod-nand-sysupgrade.patch) 适用于 112 MiB UBI 分区，使用独立的 `kernel`、`rootfs` 和 `rootfs_data` 卷。编译前及发布前分别验证 TR3000 进入 NAND 升级流程。发布前还会从 sysupgrade 镜像中提取脚本与源码对比，校验失败时停止发布。

**从 [v2-ci-5-1 首次升级](docs/upgrade-from-v5.md) 需要先修正旧系统的升级脚本。** 已内置修复的版本可直接使用 LuCI 升级。相同上游提交的固件可用 `sha256sum /rom/lib/upgrade/platform.sh` 与该版 `platform.sha256` 对照确认。

## 在 GitHub 上编译

1. 打开 **Actions → Build TR3000 V2 → Run workflow**，选择 main。
2. 默认使用 [source.lock](source.lock) 中的主源码及四个 feeds。勾选最新上游选项会临时解析五个分支的最新提交，实际使用的完整 SHA 随产物发布，不改写 main 的锁定版本。两种模式均在构建开始时解析 DAE 和 AmneziaWG 版本，结果随固件保存为 `components.lock`。
3. 成功后从 Releases 下载同一版本的固件及 sha256sums。只下载部分文件时，在下载目录运行 `sha256sum --ignore-missing -c sha256sums`，确认所需镜像逐个显示 OK。内核模块只适用于同一内核 ABI。
4. 定制 [V2 配置](config/tr3000.config)、软件包、文件覆盖、版本锁或编译脚本并提交到 main 会自动编译。需要固定某次测试所用的上游版本时，将该次发布的 source.lock 写入仓库。复现历史构建还需使用发布标签对应的定制代码。

编译通过后会自动发布。若仅发布步骤失败，可在构建产物的 3 天保留期内打开 **Actions → Publish TR3000 V2 → Run workflow**，输入原构建页面地址中 `/runs/` 后的数字，无需重新编译。

## 自动维护

- 北京时间每天 04:17 检查上游，在任务摘要中列出变更及 DAE、AmneziaWG 版本。
- 每周日 05:17 再检查一次。与最近一次成功构建相比，主源码、四个 feeds 或稳定组件有变化才触发最新上游测试。GitHub 可能延迟执行定时任务，长期无仓库活动时也可能停用定时任务。
- 自动保留最近 5 个 `v2-ci-*` 预发布版本。要长期保留已验证的版本，在 Releases 中取消其预发布标记。历史本地备份独立保留。工作流不会连接或自动升级路由器。
- 不同构建的软件包签名公钥会变化，旧固件可能无法验证新构建的软件包索引。

## 版本与恢复

[本地 V2 历史备份](https://github.com/haitaoxw/Cudy-TR3000-ImmortalWrt/releases/tag/v2-local-20261207) 包含两种镜像、4 个配套 IPK、完整配置、软件清单、主源码与四个 feeds 的快照、AmneziaWG 和 DAE 的关键依赖。原始锁定版本早于上游后续的 mtwifi 安全修复，建议测试更新后再投入使用。

主源码来自 [padavanonly/immortalwrt-mt798x-6.6](https://github.com/padavanonly/immortalwrt-mt798x-6.6)。恢复时解压主源码到 openwrt，四个 feed 分别解压到 openwrt/feeds 下的同名目录（均去掉最外层目录）。执行 `scripts/patch-sysupgrade.sh` 应用升级补丁，复制本仓库 package、files 和 overrides/dae/Makefile 到对应位置，按 [准备脚本](scripts/prepare.sh) 生成索引、安装 feeds 和展开配置。历史源码快照不包含 Git 历史，版本元数据可能变化，其他构建依赖仍需联网获取。

## 组件版本规则

- [DAE](https://github.com/daeuniverse/dae/releases/latest) 和 [AmneziaWG 工具](https://github.com/amnezia-vpn/amneziawg-tools/releases/latest) 采用 GitHub 标记的最新正式 Release，排除草稿、预发布及 nightly。DAE 使用官方 ARM64 包，按发布资产的 SHA256 校验。工具版本解析为具体 Git 提交。
- [AmneziaWG 内核模块](https://github.com/amnezia-vpn/amneziawg-linux-kernel-module/tags) 没有 GitHub Release，按数字版本、日期和修订号选择最高正式标签，排除 RC 和测试标签。LuCI 和网络接口脚本使用本仓库的定制版本。
- 仓库内的 components.lock 是初始构建基线。Actions 在临时工作区覆盖该文件。要本地重建历史版本，使用对应定制代码及发布中的两个锁文件，再运行 scripts/prepare.sh。第三方组件遵循各自许可证。
