# Cudy TR3000 V1 U-Boot Mod · ImmortalWrt V2

仅构建 V2（AmneziaWG 3.1、DAE 2.1.3、LuCI 和 dae-update）。设备标识为 `cudy_tr3000-v1-ubootmod`，请勿刷入原厂分区或其他设备。构建通过后自动生成预发布版，仍需实机测试。

- [运行编译](../../actions/workflows/build.yml) 可选择 Run workflow 手动编译。修改配置、软件包、覆盖文件、版本锁或编译脚本后也会触发。
- [下载固件](../../releases) 时请同时核对 sha256sums。配套内核模块仅供同一构建使用。每次云端构建独立生成签名密钥。
- [主源码](https://github.com/padavanonly/immortalwrt-mt798x-6.6) 和四个 feeds 的提交见 [source.lock](source.lock)。[配置](config/tr3000.config) 取自原 V2 的 config.buildinfo。
- [AmneziaWG](https://github.com/amnezia-vpn) 的工具及内核模块固定到对应发布标签的提交。DAE 使用 [官方 ARM64 包](https://github.com/daeuniverse/dae/releases/tag/v2.1.3) 并校验 SHA256。第三方代码沿用各自许可证。

本仓库公开可读。不要提交签名私钥、VPN 配置、密码或订阅地址。
