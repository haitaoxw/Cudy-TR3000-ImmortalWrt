# Cudy TR3000 V1 U-Boot Mod · ImmortalWrt V2

[编译工作流](https://github.com/haitaoxw/Cudy-TR3000-ImmortalWrt/actions/workflows/build.yml) · [上游检查](https://github.com/haitaoxw/Cudy-TR3000-ImmortalWrt/actions/workflows/updates.yml) · [下载固件](https://github.com/haitaoxw/Cudy-TR3000-ImmortalWrt/releases)

仅构建 V2，包含 AmneziaWG 3.1、DAE 2.1.3、LuCI 和 `dae-update`。设备标识为 `cudy_tr3000-v1-ubootmod`。**请勿刷入原厂分区或其他型号。** 自动构建均为预发布版，需要实机验证。请先备份、核对分区和恢复方式，首次启动后设置强密码。

## 在 GitHub 上编译

1. 打开 **Actions → Build TR3000 V2 → Run workflow**，选择 main。
2. 默认使用 [source.lock](source.lock) 中的主源码及四个 feeds。勾选最新上游选项会临时解析五个分支的最新提交，实际使用的完整 SHA 随产物发布，不改写 main 的锁定版本。
3. 成功后从 Releases 下载同一版本的固件及 sha256sums。只下载部分文件时，在下载目录运行 `sha256sum --ignore-missing -c sha256sums`，确认所需镜像逐个显示 OK。内核模块只适用于同一内核 ABI。
4. 定制 [V2 配置](config/tr3000.config)、软件包、文件覆盖、版本锁或编译脚本并提交到 main 会自动编译。需要固定某次测试所用的上游版本时，将该次发布的 source.lock 写入仓库。复现历史构建还需使用发布标签对应的定制代码。

## 自动维护

- 北京时间每天 04:17 检查上游，在任务摘要中列出变更及 DAE、AmneziaWG 版本。组件版本和哈希需审查后更新。
- 每周日 05:17 再检查一次。与最近一次成功构建相比，主源码或四个 feeds 的提交有变化才触发最新上游测试。GitHub 可能延迟执行定时任务，长期无仓库活动时也可能停用定时任务。
- 自动保留最近 5 个 `v2-ci-*` 预发布版本。要长期保留已验证的版本，在 Releases 中取消其预发布标记。历史本地备份独立保留。工作流不会连接或自动升级路由器。
- 每次云端构建独立生成签名密钥。不要提交签名私钥、VPN 配置、密码或订阅地址。本仓库公开可读。

## 版本与恢复

[本地 V2 历史备份](https://github.com/haitaoxw/Cudy-TR3000-ImmortalWrt/releases/tag/v2-local-20261207) 包含两种镜像、4 个配套 IPK、完整配置、软件清单、主源码与四个 feeds 的快照、AmneziaWG 和 DAE 的关键依赖。原始锁定版本早于上游后续的 mtwifi 安全修复，建议测试更新后再投入使用。

主源码来自 [padavanonly/immortalwrt-mt798x-6.6](https://github.com/padavanonly/immortalwrt-mt798x-6.6)。恢复时解压主源码到 openwrt，四个 feed 分别解压到 openwrt/feeds 下的同名目录（均去掉最外层目录）。复制本仓库 package、files 和 overrides/dae/Makefile 到对应位置，按 [准备脚本](scripts/prepare.sh) 生成索引、安装 feeds 和展开配置。历史源码快照不包含 Git 历史，版本元数据可能变化，其他构建依赖仍需联网获取。

[AmneziaWG](https://github.com/amnezia-vpn) 工具和内核模块锁定到原发布标签的提交。DAE 使用 [官方 ARM64 包](https://github.com/daeuniverse/dae/releases/tag/v2.1.3) 并校验 SHA256。第三方组件遵循各自许可证。
