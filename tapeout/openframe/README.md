# MorphCore · OpenFrame 50 MHz

[Download the engineering handoff · 197 MB](https://github.com/LengQingSnow/MorphCore/releases/download/openframe-50mhz-20261218/MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip) · [SHA-256](MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip.sha256) · [Release notes](https://github.com/LengQingSnow/MorphCore/releases/tag/openframe-50mhz-20261218) · [中文](#中文)

The user-area top cell is `openframe_project_wrapper`. Inside it, `mprj` holds the routed MorphCore SoC and thirteen 1 KiB SRAMs. The carrier supplies the external pad ring. The project is in Draft and has not been submitted for fabrication.

## Download and verify

Download the named ZIP above. GitHub’s automatic source archives contain the repository snapshot. The release ZIP adds the complete GDS, ODB, DEF, extracted parasitics, timing libraries, netlists, simulation models and verification records.

With the ZIP and its checksum in the same directory, run the following commands on Linux or WSL.

```bash
sha256sum -c MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip.sha256
unzip MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip
cd MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218
python3 -B verify_release.py
```

Python 3.10 or later checks the archived files and cross-references offline. Use `gds/openframe_project_wrapper.gds` to inspect the assembled user layout. The separate core GDS is an input to reconstruction.

## What changed since the core checkpoint?

| Topic | What to inspect |
| --- | --- |
| Interfaces | [Wrapper RTL](verilog/rtl/openframe_project_wrapper.v), [pin map](verilog/dv/pin-map.csv), [GPIO modes](verilog/dv/gpio_modes.csv) and [boot test](docs/bringup.md) |
| Physical design | [Integration recipe](openlane/openframe_project_wrapper/), [last routing pass](docs/implementation.md), [SRAM marker changes](support/sram22/) and [local drivers](support/morph_leaf_x32/) |
| Timing | [20 ns constraints](sdc/frame_timing.sdc), [RC stitching](timing/join_rc.py), [three-corner analysis](reports/timing/replay-summary.json) and [isolated runs](reports/timing/isolated/index.json) |
| Logic and simulation | [Core CEC](reports/cec/result.json), [testbench](verilog/dv/tb_openframe.sv), [firmware](firmware/apps/main.c), [RTL](reports/dv/rtl/result.json), [powered gates](reports/dv/gl/result.json), [signal gates](reports/dv/signal/result.json) and [core TT SDF](reports/dv/sdf/result.json) |
| Layout verification | [Physical contacts](reports/integration/connectivity.json), [KLayout method](independent_lvs/), [hierarchical match](reports/klayout/chip/hierarchical-match.json), [OEB](reports/klayout/oeb/oeb.json) and [ROM](reports/precheck/hierarchy/audit.json) |
| Reproduction | [Assembly comparison](reports/reproduction/replay.json), [packaged sources and licenses](licenses/THIRD_PARTY_NOTICES.md) |

The 50 MHz model includes the wrapper traces with nominal wire RC. The smallest setup margin was 124.1 ps at SS and the smallest hold margin was 109.5 ps at FF across both runs. Independent KLayout LVS matched 2,066,988 devices in the user area. The [default precheck](docs/precheck.md) completed its first 11 checks and stopped in Magic extraction. The independent LVS, CVC and ROM results are recorded separately.

## 中文

[下载完整交付包](https://github.com/LengQingSnow/MorphCore/releases/download/openframe-50mhz-20261218/MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip) · [下载校验文件](https://github.com/LengQingSnow/MorphCore/releases/download/openframe-50mhz-20261218/MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip.sha256) · [返回项目](../../README.md#中文)

解压后先打开 `gds/openframe_project_wrapper.gds`。它包含接好外围的用户区，外部焊盘环由载片平台提供。GitHub 自动生成的源码包只包括仓库快照，完整的版图和报告在上方的交付 ZIP 里。

在解压目录中用 Python 3.10 或更高版本运行 `python -B verify_release.py`，即可核对文件摘要和各份报告对应的输入。这个命令只检查存档，复跑工具时请使用完整交付包。

- [接线与启动](docs/bringup.md)给出了时钟、复位、串口和 GPIO 的连接方法，以及启动自检应返回的矩阵结果。
- [物理实现](docs/implementation.md)记录了最后一次布线、接口修复和电源接触检查。[三工艺角时序](docs/timing.md)解释了外围和核心如何合并计算。
- [独立 KLayout LVS](independent_lvs/) 已匹配。平台[默认预检](docs/precheck.md)在第 12 项 Magic 提取时中断。另做的 GPIO 输出使能检查有 0 个错误和 25 条空闲引脚提示，ROM 镜像检查通过。目前项目保留 Draft 状态，尚未向平台提交流片。

## SHA-256

| Artifact / 文件 | SHA-256 |
| --- | --- |
| ZIP | `95c395d103de2ec07a78ec6403f8ebed503bbc5b506cda65f27cba581372f1d2` |
| `gds/openframe_project_wrapper.gds` | `594cb073c0ff710840fa4d86d14716a8d6f52ab72c244af36ca2071ed83efc45` |
