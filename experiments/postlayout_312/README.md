# MorphCore · Final post-layout simulation

On December 9, 2026, the final SKY130HD gate netlist passed both functional gate simulation and SDF-annotated timing simulation at **80 MHz (12.5 ns)**. The same UART boot and signed 2×3 by 3×5 GEMM case ran in both simulators. Its GPIO value, ten GEMM results, and `BOOT OK` matched the frozen RTL UART reference after normalizing line endings. The case exercises CPU boot, UART, GPIO, DMA, SRAM, and the NPU.

## 结果

| 核查 | 方法 | 结果 |
| --- | --- | --- |
| 门级功能后仿真 | Icarus Verilog 13.0 开发版，用最终 `6_final.v`、SKY130HD 功能模型和 SRAM22 模型运行 | **通过** · [仿真日志](evidence/icarus-functional/sim.log) · [UART 输出](evidence/icarus-functional/uart.log) |
| 带延迟的门级后仿真 | ModelSim SE-64 2020.4，同一网表，回标 SKY130HD TT、25 °C、1.8 V 的 SDF typ 值，分辨率 1 ps | **通过** · [回标及仿真日志](evidence/modelsim-timed/sim.log) · [UART 输出](evidence/modelsim-timed/uart.log) |
| SRAM22 延迟对照 | 取同一份 SDF 的 Bank 0 条目，量测两个跳变方向 | **通过** · [探针日志](evidence/modelsim-sram-probe/sim.log) · [VCD 波形](evidence/modelsim-sram-probe/macro-probe.vcd) |

两轮记录均输出 `GPIO 0000003c` 和 `BOOT OK`。10 个有符号 GEMM 结果按行排列为 `[9, 5, 4, 7, 12]` 和 `[3, -2, 35, -10, -24]`。本次覆盖启动与 GEMM 用例。此前的 12 组 MNIST 回归属于 RTL 仿真。 [冻结 RTL 的 UART 输出](../soc_system/results/boot/uart.log) · [结果与哈希](evidence/result.json)

## 怎么读延迟结果

| 测点 | SDF typ | 仿真实测 |
| --- | ---: | ---: |
| 顶层时钟到第一级缓冲输入 `clkbuf_0_clk_i/A`，上升沿 | 33.93 ps | 34 ps |
| 第一级时钟缓冲 `A → X`，上升沿 | 184.42 ps | 184 ps |
| SRAM Bank 0 的 `clk → dout[0]`，输出上升 | 3347.13 ps | 3347 ps |
| SRAM Bank 0 的 `clk → dout[0]`，输出下降 | 3373.41 ps | 3373 ps |

整机日志给出 `clk_i → A` 为 34 ps、`clk_i → X` 为 218 ps，相减得到缓冲器延迟。整机日志也保留 SRAM 模型内部变量的 0 ps 记录。该变量在模型内部立刻更新，外部连线上的延迟由单独的 SRAM 对照验证。整机仿真期间未见 timing violation；回标有 9 条 `vsim-SDF-3438`，是 ModelSim 对 GPIO 和 UART 顶层输出互连指定的加注位置。归档日志保留了这些消息，移除了本机绝对路径和 Tool 启动横幅。

OpenROAD 加载最终 ODB、SDC、SPEF 和两份 Liberty，导出含 **173,972 条互连延迟、174,822 条单元路径延迟**的 SDF。压缩归档解压后与仿真用 SDF 的 SHA-256 完全相同。 [最终版图和网表](../../physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/) · [SDF 导出日志](evidence/export-sdf.log) · [完整 SDF](evidence/6_final.tt.sdf.gz)

## 本地复跑

依赖为项目既有 OpenROAD 镜像 `morphcore-orfs-agent:local`、固定版本 Icarus 容器、SKY130HD PDK 的 Verilog 和 Liberty、归档的 SRAM22 模型，以及本机 ModelSim。脚本使用工程现有的 WSL 缓存路径。可用 `SOC_SKY130_PLATFORM`、`SOC_SKY130_HD_ARCHIVE`、`SOC_WSL_INPUTS` 和 `MODELSIM_BIN` 覆盖相应位置。Windows 运行产生的文件留在 `output/postlayout-312`。

在 Ubuntu 的项目根目录生成输入并跑功能仿真：

    bash experiments/postlayout_312/scripts/inputs.sh
    bash experiments/postlayout_312/scripts/run-native.sh

在 Windows PowerShell 的项目根目录准备模型、跑 SDF 仿真并校验：

    & .\experiments\postlayout_312\scripts\prepare-modelsim.ps1
    & .\experiments\postlayout_312\scripts\run-modelsim.ps1 timed
    & .\experiments\postlayout_312\scripts\run-sram-probe.ps1
    python .\experiments\postlayout_312\scripts\verify-results.py .\output\postlayout-312

Icarus 在当前固定版本上加载整机 SDF 时触发 VPI 断言，因此带延迟回归使用 ModelSim。SRAM22 发布模型按同一份 SDF 在仿真副本中补上 416 条读出路径与 2,483 条检查声明，功能行为保持原样。标准单元仿真副本加了 ModelSim 所需的端口声明兼容处理。下载或在本机安装工具仍由原工具的发布流程提供。
