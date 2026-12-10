# MorphCore SoC · RISC-V 三精度神经网络处理器

English first · [Chinese below / 中文在后](#中文)

[Engineering diagrams](#engineering-figures) · [Layout and heat maps](#openroad-layout-and-heat-maps) · [开源工具与资料](#open-source-tools-and-references--开源工具与资料)

An RV32IMC SoC with a reconfigurable INT4/INT8/INT16 processing element, a 4×4 matrix accelerator, and an end-to-end SKY130HD physical implementation.

**Figure 10 · SoC architecture**

![SoC architecture](images/MorphCore_Chat_SVG_Bilingual/EN/10-soc-architecture.svg)

Follow the host through UART into the SoC. Ibex instruction fetch, Ibex data access and DMA are the three bus masters. The shared SRAM controller serves system, activation and weight banks. The NPU also has a dedicated memory path, a 4×4 INT8 matrix path, a precision-dot block and a local 1 KiB scratchpad. Dashed interrupt links carry completion events back toward the CPU.

## What is implemented

| Component | Implementation |
| --- | --- |
| Processor and interconnect | lowRISC Ibex runs bare-metal firmware. A shared bus connects instruction fetch, CPU data accesses, and DMA to ROM, SRAM, and memory-mapped devices. |
| Accelerator | Four 4-bit compute bricks per PE, a 4×4 MAC array, K tiling, GEMM, convolution, pooling, and quantized writeback. The integrated main matrix path uses INT8. The separate precision-dot interface handles INT4 and INT16 inference. |
| On-chip memory | Thirteen 1 KiB SRAM22 hard macros. System RAM, activation RAM, and weight RAM use four banks each. The NPU has one local scratchpad for buffering and results. |
| Interfaces and demo | UART, GPIO, timer, interrupt controller, and DMA. MorphCore Studio sends a quantized handwritten-digit frame and compares the CPU-returned results with a Python integer reference. |

## Verification and physical results

The UART boot test completes a 2×3 by 3×5 GEMM, returns ten results, and records 30 effective MACs. The frozen CPU configuration passed 48 ISA programs. The inference regression checked three fixed images in four precision modes, with **504 intermediate or score values and 12 classes** matching the integer reference. [System test guide](experiments/soc_system/README.md) · [ISA and inference evidence](docs/stage3/3.12-acceptance.md)

| Final SKY130HD result | Value |
| --- | ---: |
| Clock constraint | **80 MHz · 12.5 ns** |
| Setup WNS / TNS | **+1.573018 ns / 0 ns** |
| Hold WNS / TNS | **+0.114935 ns / 0 ns** |
| Router DRC / independent whole-chip DRC | **0 / 0** |
| Antenna nets / max slew / max capacitance violations | **0 / 0 / 0** |
| Hierarchical LVS opens / shorts | **0 / 0** |
| Routed CEC and supply connectivity | **Pass** |

These are post-layout results using extracted SPEF. The final archive contains the last DRC-clean routing checkpoint, the final ODB and GDS, the timing constraints, and the acceptance records.

[15 acceptance gates](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/acceptance-gates.json) · [Last DRC-clean ODB](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/routed-drc0.odb.gz) · [Final ODB](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/6_final.odb.gz) · [Final GDS](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/6_final.gds.gz) · [SHA-256 manifest](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/uncompressed.sha256)

### Post-layout gate-level simulation

The final routed gate netlist at **80 MHz (12.5 ns)** passed both **functional gate simulation in Icarus Verilog** and **SDF-annotated simulation in ModelSim** at TT, 25 °C and 1.8 V. GPIO readback, all ten signed GEMM results, and UART `BOOT OK` matched the frozen RTL boot case. Clock-wire, clock-buffer and SRAM output probes confirmed that annotated delays were active. This post-layout run covers boot and GEMM. The MNIST regression above is from RTL simulation. [Reproduction guide, SDF and logs](experiments/postlayout_312/README.md) · [Results](experiments/postlayout_312/evidence/result.json)

## What each agent did

| Agent | Role in MorphCore | Example |
| --- | --- | --- |
| **SiliconCrew** | Module implementation and self-checking functional verification | Organized Icarus Verilog runs for arithmetic and NPU interfaces. SRAM readback was compared with Python reference results, including a repeated START while busy. [Command tests](experiments/sram22_array_int8/README_command.md) |
| **RTLScout** | RTL optimization of the processing element | Generated and scored PE candidates. Eval 6 reduced stand-alone PE standard-cell area by about **50.9%** at the 10 ns comparison target. The separate whole-SoC A/B reduced mapped cell area by **1.15%** and increased estimated energy per frame by **5.61%**, at equal cycle count for that workload. [PE measurements](experiments/rtl_agent/sky130_pe_finish_20261129_123031/comparison.csv) · [SoC A/B](experiments/soc_ab/README.md) |
| **ORFS-Agent** | Physical-design parameter seeding and metric comparison | Supplied initial density, padding and CTS-related settings. Its deterministic routines compared CTS and finish reports. OpenROAD and independent checks produced the final evidence. [Parameter seed](physical/soc_sky130hd/agent-seed.mk) · [Physical design record](physical/soc_sky130hd/README.md) |

Our RTLScout integration uses **OpenCode** as its model runner. SiliconCrew uses a separate Codex SDK connection. [Agent setup](agents/README.md) · [OpenCode integration script](agents/rtlscout-plus.sh)

## Repository and demo

| Path | What it contains |
| --- | --- |
| [`rtl/`](rtl/) and [`spec/`](spec/) | Compute units, SoC interconnect and IP integration, and the generated address-map inputs |
| [`firmware/`](firmware/) | Boot ROM sources, drivers, and inference application |
| [`verification/`](verification/) and [`experiments/`](experiments/) | Testbenches, build scripts, and recorded results |
| [`physical/soc_sky130hd/`](physical/soc_sky130hd/) | ORFS configuration, constraints, Tcl/Python checks, and final layout evidence |
| [`models/mnist/`](models/mnist/) and [`studio/`](studio/) | Network weights, integer reference, UART sample frames, and browser demo |
| [`images/`](images/) | Bilingual architecture drawings and OpenROAD captures |

Open the Studio from [`studio/Start-Studio.cmd`](studio/Start-Studio.cmd) on the configured Windows/WSL setup. Choose a saved demo to replay existing results, or use the prepared simulation environment to submit a new image. [Studio instructions](studio/README.md) · [Pinned environment](environment.lock) · [Stage records](docs/stage3/PROGRESS.md)

## Engineering figures

Start with the system overview above, then follow the sections below from blocks and data flow to verification and physical design. The [Chinese edition](#中文) shows the same figures with Chinese labels and explanations.

### System and compute architecture · 09–16

#### Figure 09 · Project roadmap

![Project roadmap](images/MorphCore_Chat_SVG_Bilingual/EN/09-stage-roadmap.svg)

Read the four columns from left to right. Arithmetic blocks and the MAC array precede SRAM, DMA and CPU integration. MNIST then exercises the integrated system before the 80 MHz physical implementation and acceptance checks.

#### Figure 11 · System bus and MMIO map

![System bus and MMIO map](images/MorphCore_Chat_SVG_Bilingual/EN/11-bus-and-mmio.svg)

Round-robin arbitration chooses one of the three requesters and records its owner. Address decoding selects the destination, and the response mux returns the result to the recorded requester. The ROM starts at 0x00000000, NPU registers at 0x40000000, and the NPU output window at 0x52000000.

#### Figure 12 · 4-bit compute brick

![4-bit compute brick](images/MorphCore_Chat_SVG_Bilingual/EN/12-compute-brick.svg)

Interpret each nibble as unsigned first, then subtract 16 from its value when its sign-control bit and MSB are both set. Expanding the product gives the correction terms under the unsigned multiplier. The 9-bit signed output accommodates both −120 for signed −8 × unsigned 15 and +225 for unsigned 15 × 15.

#### Figure 13A · Processing element datapath

![Processing element datapath](images/MorphCore_Chat_SVG_Bilingual/EN/13a-pe-datapath.svg)

The mode selects the operand slices and independent sign controls sent to four shared bricks. Their partial products are sign-extended, shifted to their proper weights and added. Multi-cycle results are accumulated before out_valid marks the 32-bit output.

#### Figure 13B · INT4, INT8 and INT16 modes

![INT4, INT8 and INT16 modes](images/MorphCore_Chat_SVG_Bilingual/EN/13b-pe-precision-modes.svg)

Read each row as a different use of the same four bricks. INT4 computes four lane products in parallel for reduction into a dot product. INT8 builds one product from four nibble products. INT16 has sixteen nibble pairs, so the same bricks process four batches.

#### Figure 14 · 4×4 MAC array and tiling

![4×4 MAC array and tiling](images/MorphCore_Chat_SVG_Bilingual/EN/14-mac-array-and-tiles.svg)

For a given k, broadcast A[i,k] across row i and B[k,j] down column j. Their intersection updates C[i,j]. The array produces a tile of sixteen 36-bit values, and the task path accumulates across K tiles at 48 bits.

#### Figure 15 · SRAM banks and read timing

![SRAM banks and read timing](images/MorphCore_Chat_SVG_Bilingual/EN/15-sram-banks-and-read-timing.svg)

Banks 0–3 hold system data, 4–7 hold activations and 8–11 hold weights. Each group exposes 4 KiB. The NPU also has a local 1 KiB bank for bias and results. The shared controller arbitrates CPU/DMA and NPU reads, selects a bank and multiplexes its response. Figure 27b shows that sequence cycle by cycle.

#### Figure 16 · NPU internal interconnect

![NPU internal interconnect](images/MorphCore_Chat_SVG_Bilingual/EN/16-npu-internal-connections.svg)

The NPU decodes command registers, precision-dot registers at +0x100 and counters at +0x200. The main scheduler reads activations and weights, dispatches the 4×4 MAC array, then sends results through post-processing to local SRAM. Pooling has a direct writeback path, and the host-visible result path reads the packed words back.

### Data flow, inference and verification · 17–21

#### Figure 17A · CNN, GEMM and post-processing

![CNN, GEMM and post-processing](images/MorphCore_Chat_SVG_Bilingual/EN/17a-cnn-gemm-and-postprocessing.svg)

GEMM/GEMV consumes matrix tiles, and convolution generates equivalent MAC work from 1×1 or 3×3 windows. Accumulated values can receive bias, ReLU, rescaling and saturation before packing. The packing legend shows how many INT4, INT8 or INT16 values fit in a 32-bit word. The diagram also shows the 2×2 max/average pooling route.

#### Figure 17B · Integer quantization example

![Integer quantization example](images/MorphCore_Chat_SVG_Bilingual/EN/17b-quantization-example.svg)

The accumulator holds 101. Adding bias gives 106, which remains 106 after ReLU. Multiplying by 3/8 gives 39.75, and rounding gives 40. It already lies in the signed INT8 range, so saturation leaves it unchanged.

#### Figure 18 · DMA, peripherals and interrupts

![DMA, peripherals and interrupts](images/MorphCore_Chat_SVG_Bilingual/EN/18-dma-peripherals-and-irq.svg)

Firmware programs source, destination and word count, then starts the DMA. Each 32-bit word goes through read request/response and write request/response before the addresses advance. The DONE event goes to the interrupt controller, allowing the CPU to observe completion.

#### Figure 19 · Boot-to-GEMM execution sequence

![Boot-to-GEMM execution sequence](images/MorphCore_Chat_SVG_Bilingual/EN/19-boot-to-gemm-sequence.svg)

Read the time sequence from top to bottom. Ibex fetches instructions from boot ROM, starts DMA to populate activation and weight SRAM, and submits GEMM once data is ready. After the NPU completion interrupt, firmware reads the result from the output window.

#### Figure 20 · MNIST inference and reference comparison

![MNIST inference and reference comparison](images/MorphCore_Chat_SVG_Bilingual/EN/20-mnist-inference.svg)

The 28×28 input becomes 784 features. A 784-to-32 dense layer and a 32-to-10 layer produce ten class scores, and argmax chooses the digit. This is 25,408 effective MACs per image. In the illustrated mixed mode, the first layer uses the INT8 array and the second uses INT4 dot products.

#### Figure 21 · Verification and agent workflow

![Verification and agent workflow](images/MorphCore_Chat_SVG_Bilingual/EN/21-verification-and-agent-workflow.svg)

Match each hardware level with its check. The brick test exhausts 1,024 input and sign-mode combinations, array tests validate tiling, and NPU tests compare SRAM readback with a Python reference. Firmware and ISA tests exercise SoC integration. STA, DRC, LVS and CEC cover the implemented layout and netlist.

### PPA, physical design and waveforms · 22–28

#### Figure 22A · Single-PE area comparison

![Single-PE area comparison](images/MorphCore_Chat_SVG_Bilingual/EN/22a-single-pe-area.svg)

At the same SKY130HD 10 ns comparison target, the original PE uses 17,628.2 µm² of standard-cell area. Eval 5 uses 11,187 µm² and eval 6 uses 8,654.55 µm². Eval 6 cuts area by 50.91% at single-PE scope.

#### Figure 22B · Single-PE WNS comparison

![Single-PE WNS comparison](images/MorphCore_Chat_SVG_Bilingual/EN/22b-single-pe-wns.svg)

WNS is the smallest setup slack. The original single PE misses the 10 ns target by 0.327 ns. Eval 5 and eval 6 meet it with 0.208 ns and 0.131 ns to spare, respectively. Read this chart alongside the area chart to see what eval 6 trades for the smaller footprint.

#### Figure 22C · SoC PPA comparison

![SoC PPA comparison](images/MorphCore_Chat_SVG_Bilingual/EN/22c-soc-ppa-comparison.svg)

The whole-SoC A/B runs the same frame in 14,936,920 cycles for both variants. Eval 6 reduces mapped standard-cell area by 1.15%, while estimated average power rises from 33.3335 to 35.2031 mW. With equal runtime in this experiment, estimated frame energy rises by the same 5.61%.

#### Figure 23 · OpenROAD RTL-to-GDS flow

![OpenROAD RTL-to-GDS flow](images/MorphCore_Chat_SVG_Bilingual/EN/23-openroad-rtl-to-gds.svg)

Yosys produces the gate-level netlist. The physical flow places macros and cells, builds the power grid and clock tree, and turns global route guides into actual wires and vias. Extraction generates SPEF for STA, while DRC, LVS and CEC check geometry, connectivity and equivalence before final GDSII/ODB delivery.

#### Figure 24 · Physical closure checkpoints

![Physical closure checkpoints](images/MorphCore_Chat_SVG_Bilingual/EN/24-physical-closure-checkpoints.svg)

The curve records antenna-affected net counts through five native post-route repair passes. Some checkpoints rise as routing changes, showing why each repaired layout is measured again. After pass five, 6 antenna nets, 12 slew violations and 1 max-capacitance violation remained. The two targeted ECO passes brought all three counts and router DRC to zero.

#### Figure 25 · Final acceptance checks

![Final acceptance checks](images/MorphCore_Chat_SVG_Bilingual/EN/25-final-acceptance.svg)

The final layout at 80 MHz passed all 15 recorded gates. Setup and hold WNS are +1.573018 ns and +0.114935 ns with both TNS values zero. Timing uses extracted SPEF. The other checks cover router and independent DRC, antennas, electrical limits, hierarchical LVS, CEC and supply connectivity.

#### Figure 26 · NPU START and busy state

![NPU START and busy state](images/MorphCore_Chat_SVG_Bilingual/EN/26-npu-start-state.svg)

In IDLE, a valid START latches the descriptor and enters BUSY. A repeated START in BUSY is rejected while the original task keeps running. Firmware can read STATUS during work, and completion or failure is recorded for software to read back.

#### Figure 27A · PE INT16 waveform

![PE INT16 waveform](images/MorphCore_Chat_SVG_Bilingual/EN/27a-pe-int16-waveform.svg)

At E0, in_valid and in_ready accept the input. The four batches run across the next four clock intervals, with busy holding off a new input while the partial sums accumulate. The final result becomes valid at E4.

#### Figure 27B · SRAM read waveform

![SRAM read waveform](images/MorphCore_Chat_SVG_Bilingual/EN/27b-sram-read-waveform.svg)

Watch sys_req, sys_gnt, macro CE and sys_valid in order. The controller grants a request, enables the selected SRAM macro to read, and only then marks the returning data valid. sys_gnt acknowledges acceptance, while sys_valid tells the requester when to consume the data.

#### Figure 28 · Ibex firmware boot design

![Ibex firmware boot design](images/MorphCore_Chat_SVG_Bilingual/EN/28-ibex-firmware-boot-design.svg)

On the host, the RISC-V toolchain compiles C and startup assembly into an ELF, then objcopy and packing create the ROM image. On the chip, Ibex fetches instructions from the ROM at 0x00000000. Its data and interrupt ports connect firmware to SRAM, the accelerator and the peripherals.

## OpenROAD layout and heat maps

The floorplan, module overlay, power grid, wire close-ups, GUI, clock tree, placement density, and pin density come from the final 80 MHz layout. The routing congestion view comes from the E1 global-routing checkpoint.

### Layout and routing close-ups · 01–05

#### Figure 01 · Floorplan

![Floorplan](images/01-floorplan.png)

This view from the final ODB shows thirteen large SRAM footprints around the standard-cell region. Use the blank macro interiors and the corridors between them to orient yourself before zooming in to compare routing.

#### Figure 01A · Floorplan by module

![Floorplan by module](images/01a-floorplan-modules.png)

Each colored mark sits at a physical standard-cell location from the final DEF. Module attribution uses surviving hierarchical names, unambiguous named signal connections, and the logic feeding the Boot ROM output registers. The NPU is concentrated on the left, the Boot ROM forms the orange region in the upper center-right, and Ibex has concentrations above and below the right-side activation SRAM. Solid outlines mark the thirteen SRAM footprints. Gray geometry includes cells with no assigned module and physical-only cells.

#### Figure 02 · Power grid

![Power grid](images/02-power-grid.png)

The power-grid view exposes the repeated straps and their physical relationship to macro footprints and the core. OpenROAD Display Control assigns colors to layers. To identify VDD or VSS for a specific shape, inspect its net name in the database.

#### Figure 03 · SRAM pin routing

![SRAM pin routing](images/03-sram-pin-routing.png)

The close-up tracks signal wires from the edge of an SRAM macro into standard-cell routing. Follow the bends and layer changes to see how pins leave the macro edge before spreading into the core.

#### Figure 04 · Standard-cell routing

![Standard-cell routing](images/04-standard-cell-routing.png)

This zoom into the logic region shows dense horizontal and vertical segments on multiple metal layers. A crossing in the projected view can be two separate layers. Use layer toggles and net selection to trace a single connection.

#### Figure 05 · OpenROAD GUI

![OpenROAD GUI](images/05-openroad-gui.png)

Display Control on the left selects visible layers and heat maps. The center is the layout canvas and the Scripting panel below runs Tcl commands. Use Display Control to switch between the same full-chip view and individual wiring or density overlays.

#### Figure 05A · Final core clock tree

![Final core clock tree](images/05a-clock-tree.png)

OpenROAD Clock Tree Viewer export for core_clock in the final routed 80 MHz design, using the archived ODB, SDC and extracted SPEF. Follow the root at the top through the buffer branches to the clock sinks at the bottom. The vertical axis measures clock arrival latency in nanoseconds. The horizontal spacing is used to lay out the tree branches.

#### Figure 05C · Clock routing on the full-chip layout

![Clock routing on the full-chip layout](images/05c-clock-routing-layout.png)

OpenROAD layout-canvas export of the final 80 MHz core clock network. The colored lines show routed clock branches and the gray outlines show SRAM macro locations. This image uses the same 1765 × 1919 framing as Figure 01, so corresponding regions can be compared directly.

### Density and congestion heat maps · 06–08

#### Figure 06 · Placement density

![Placement density](images/06-placement-density.png)

Each colored bin summarizes placement occupancy at that location in the final ODB. The large rectangular blocks are SRAM macros. Compare the colors within the standard-cell region to see where logic is concentrated and where the central opening leaves more space.

#### Figure 07 · Pin density

![Pin density](images/07-pin-density.png)

This overlay summarizes the concentration of pins. Compare it with placement density to see where wiring must reach many terminals in a small area. The view helps locate candidate pin-access hotspots for inspection in the routing close-up.

#### Figure 08 · E1 global-routing congestion

![E1 global-routing congestion](images/08-e1-routing-congestion.png)

This is the E1 global-routing checkpoint, where the heat map compares estimated demand with available routing capacity. The warm cluster near the center identifies where the global router faced more competition for tracks. The final detailed-routing violation count comes from the separate acceptance evidence.

## Tapeout readiness

MorphCore has a routed SKY130HD core GDS, with timing verified at 80 MHz at the typical corner. To prepare a submission, we still need to finish the top-level pad integration and verify the assembled chip. In our latest local 50 MHz experiment, the global-routing candidate still had **−2.30 ns setup slack and −3.93 ns hold slack** at the slow corner, along with slew and capacitance violations. The remaining work is to resolve those violations, extract parasitics from the routed top level, and rerun multi-corner timing, DRC, LVS and power connectivity checks on the layout that would be submitted.

## Lessons from the project

1. **Leave timing margin in each block.** Budget for the rest of the SoC from the start. Inter-block wiring, the shared bus, and the clock tree affect timing once the blocks come together. Slow process corners can make some paths longer, and pad integration changes I/O delays and loads. A block that just meets timing on its own leaves little room for those changes.
2. **Budget time for redesign and retesting.** Functional simulation catches some issues early. Timing and physical checks after placement and routing reveal others. Use the reports to locate the problem, update the RTL, constraints, or physical implementation, then rerun the affected stages. MorphCore converged through repeated fixes and checks. Progress took patience and a willingness to revisit the approach when improvements stalled.
3. **Keep each iteration comparable and reversible.** Save a verified checkpoint with its netlist, constraints, run settings, and reports. Compare changes at the same frequency, process corner, and routing stage so the benefit and its cost are visible. If timing improves but placement, power connectivity, or routing regresses, return to the previous checkpoint and continue from there.

## 中文

MorphCore 是一颗基于 **Ibex RV32IMC** 的 SoC，集成 INT4、INT8、INT16 可重构 PE 和 **4×4 矩阵乘加阵列**，使用 SKY130HD 完成从 RTL 到 GDS 的物理实现。

**图 10 · SoC 整机架构**

![SoC 整机架构](images/MorphCore_Chat_SVG_Bilingual/ZH/10-soc-architecture.svg)

从顶部的 MorphCore Studio 顺着 UART 往下看。Ibex 取指口、数据口和 DMA 是三个总线主设备，经仲裁后访问 ROM、共享 SRAM 和外设。NPU 有自己的访存路径，内部包括 4×4 INT8 矩阵通路、独立精度点积单元和 1 KiB 暂存 SRAM。图中的中断连线把完成事件送回 CPU。

### 系统包含什么

| 模块 | 项目实现 |
| --- | --- |
| CPU 与互连 | Ibex 运行裸机固件，CPU 取指、数据口与 DMA 通过共享总线访问 ROM、SRAM 和外设。 |
| 加速器 | 每个 PE 由四个 4 位乘法小块组成，支持分块矩阵乘加、卷积、池化、量化和写回。整机主阵列走 INT8，独立点积接口承担 INT4、INT16 推理。 |
| 片上存储 | 共 13 颗 1 KiB SRAM22 硬宏。系统 RAM、激活、权重各 4 颗，另有 1 颗用于 NPU 暂存。 |
| 外设与演示 | UART、GPIO、Timer、中断控制器和 DMA。Studio 将手写数字打包送给固件，再把返回结果与 Python 整数模型对比。 |

### 验证与物理结果

启动用例执行 2×3 乘 3×5 的 GEMM，返回 10 项结果并核对 30 次有效 MAC。冻结的 CPU 配置通过 48 个指令测试。整机推理用三张固定图片跑四种精度，**504 个中间值或分数、12 个类别**均与整数黄金模型吻合。 [整机测试说明](experiments/soc_system/README.md) · [指令和推理证据](docs/stage3/3.12-acceptance.md)

| 最终 SKY130HD 结果 | 读数 |
| --- | ---: |
| 时钟约束 | **80 MHz · 12.5 ns** |
| Setup WNS / TNS | **+1.573018 ns / 0 ns** |
| Hold WNS / TNS | **+0.114935 ns / 0 ns** |
| 路由器 DRC / 独立全片 DRC | **0 / 0** |
| 天线网 / 最大转换时间 / 最大电容违例 | **0 / 0 / 0** |
| 层级 LVS 开路 / 短路 | **0 / 0** |
| 逻辑等价 CEC、VDD/VSS 连通 | **通过** |

时序使用最终走线提取的 SPEF。归档包含最后一轮 DRC 清零的路由检查点、交付 ODB、GDS、SDC 和验收记录。

[15 项验收](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/acceptance-gates.json) · [清零轮 ODB](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/routed-drc0.odb.gz) · [最终 ODB](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/6_final.odb.gz) · [最终 GDS](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/6_final.gds.gz) · [SHA-256 校验表](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/uncompressed.sha256)

#### 布局布线后仿真

用最终布线网表在 **80 MHz（12.5 ns）** 下分别跑了 **Icarus 门级功能后仿真**和 **ModelSim 带 SDF 延迟的后仿真**。GPIO 回读、10 个有符号 GEMM 结果和 UART 的 `BOOT OK` 均与前仿真一致。带延迟仿真使用 TT、25 °C、1.8 V 条件，通过时钟走线、时钟缓冲和 SRAM 输出的探针确认了回标。后仿真覆盖启动与 GEMM，上面的 MNIST 回归来自 RTL 仿真。 [复跑方法、SDF 和日志](experiments/postlayout_312/README.md) · [结果摘要](experiments/postlayout_312/evidence/result.json)

### 三个 Agent 的分工

| Agent | 在 MorphCore 中负责什么 | 实验记录 |
| --- | --- | --- |
| **SiliconCrew** | 协助实现模块，组织 Icarus Verilog 自检仿真 | 测试算术和 NPU 接口。将 SRAM 读回与 Python 黄金结果逐项对照，其中包括忙时重复写 START。 [命令测试](experiments/sram22_array_int8/README_command.md) |
| **RTLScout** | 修改和筛选单 PE 的 RTL 候选 | eval6 在 10 ns 单 PE 对照中把标准单元面积减少约 **50.9%**。同一帧整机 A/B 的周期数相同，映射面积少 **1.15%**，估算每帧能量增加 **5.61%**。 [单 PE 对照](experiments/rtl_agent/sky130_pe_finish_20261129_123031/comparison.csv) · [整机 A/B](experiments/soc_ab/README.md) |
| **ORFS-Agent** | 生成后端起始参数并比较 CTS、finish 指标 | 实际用确定性逻辑选择密度、间距、时钟树相关参数并排序候选。最终指标由 OpenROAD 和独立验证流程取得。 [起始参数](physical/soc_sky130hd/agent-seed.mk) · [后端记录](physical/soc_sky130hd/README.md) |

联调上，RTLScout 通过 **OpenCode** 运行模型，SiliconCrew 则接入 Codex SDK。 [Agent 使用记录](agents/README.md)

### 如何浏览项目

从 [规格](SPEC.md) 和 [图册](images/README.md) 了解系统，再到 [RTL](rtl/)、[固件](firmware/)、[实验与验证](experiments/)、[物理工程](physical/soc_sky130hd/) 回查。想体验演示，可以在配置好的 Windows/WSL 环境下启动 [MorphCore Studio](studio/README.md)，查看已保存的推理，或者提交一张自己的数字。 [阶段进展](docs/stage3/PROGRESS.md) · [环境版本](environment.lock)

### 中文工程图

#### 系统和计算架构 · 09–16

##### 图 09 · 项目阶段路线

![项目阶段路线](images/MorphCore_Chat_SVG_Bilingual/ZH/09-stage-roadmap.svg)

按从左到右的顺序看。先做算术小块、PE 和 MAC 阵列，再接入 SRAM、DMA、NPU 和 CPU。整机跑通 MNIST 后，最后看 80 MHz 版图与验收证据。

##### 图 11 · 系统总线与 MMIO 地址

![系统总线与 MMIO 地址](images/MorphCore_Chat_SVG_Bilingual/ZH/11-bus-and-mmio.svg)

三个主设备同时请求时，总线用轮询选一个，并记住这笔事务是谁发起的。地址译码负责选择目标，返回选择器再把结果送给原请求者。注意区分 0x40000000 的 NPU 寄存器窗口和 0x52000000 的结果读回窗口。

##### 图 12 · 4 位乘法小块

![4 位乘法小块](images/MorphCore_Chat_SVG_Bilingual/ZH/12-compute-brick.svg)

先把两个半字节按无符号送给 4×4 乘法器。某一侧开启有符号模式且最高位为 1，就从那一侧的数值减去 16。把两侧相乘展开，就是图里的三项修正。9 位有符号输出可以同时装下 −8 × 15 的 −120 和 15 × 15 的 +225。

##### 图 13A · PE 数据通路

![PE 数据通路](images/MorphCore_Chat_SVG_Bilingual/ZH/13a-pe-datapath.svg)

MODE 决定从两个 16 位操作数各取哪几个半字节、哪些半字节要按有符号解释。四个 Brick 的结果先做符号扩展，再按权重移位和相加。多周期模式还要把各拍的部分和累积起来，等 out_valid 拉起才取 32 位结果。

##### 图 13B · INT4、INT8 与 INT16 精度模式

![INT4、INT8 与 INT16 精度模式](images/MorphCore_Chat_SVG_Bilingual/ZH/13b-pe-precision-modes.svg)

三行对应同一组四个 Brick 的三种用法。INT4 并行算四路小乘积，再求和得到点积。INT8 将四个半字节乘积拼成一个完整乘积。INT16 一共要处理十六对半字节，因此分四批计算。

##### 图 14 · 4×4 MAC 阵列与分块

![4×4 MAC 阵列与分块](images/MorphCore_Chat_SVG_Bilingual/ZH/14-mac-array-and-tiles.svg)

固定一个 k 时，把 A[i,k] 沿第 i 行广播，把 B[k,j] 沿第 j 列广播。两者在 MAC(i,j) 相乘并累加到 C[i,j]。阵列一次输出 16 个 36 位结果，任务层跨多个 K 分块时用 48 位继续累加。

##### 图 15 · SRAM 分组与读时序

![SRAM 分组与读时序](images/MorphCore_Chat_SVG_Bilingual/ZH/15-sram-banks-and-read-timing.svg)

B0–B3 放系统数据，B4–B7 放激活，B8–B11 放权重，每组 4 KiB。第 13 颗宏在 NPU 内部，用于偏置与结果暂存。共享控制器先仲裁 CPU/DMA 和 NPU 的访存，再选银行、取回数据。想逐拍看读操作，可以接着看图 27b。

##### 图 16 · NPU 内部连接

![NPU 内部连接](images/MorphCore_Chat_SVG_Bilingual/ZH/16-npu-internal-connections.svg)

从顶部的 MMIO 入口分三路看。命令寄存器负责提交任务，+0x100 的精度点积和 +0x200 的计数器各有独立窗口。主调度器读激活与权重，交给 4×4 阵列，处理完再写回本地 SRAM。池化还有直接写回的路径。

#### 数据流、推理和验证 · 17–21

##### 图 17A · CNN、GEMM 与后处理

![CNN、GEMM 与后处理](images/MorphCore_Chat_SVG_Bilingual/ZH/17a-cnn-gemm-and-postprocessing.svg)

矩阵乘走分块，卷积按 1×1 或 3×3 的窗口组织乘加。累加完成后，结果按配置加偏置、过 ReLU、重新量化并做饱和截断。图底给出一个 32 位字能装 8 个 INT4、4 个 INT8 或 2 个 INT16 值。旁边是 2×2 最大值和平均值池化的路径。

##### 图 17B · 整数量化示例

![整数量化示例](images/MorphCore_Chat_SVG_Bilingual/ZH/17b-quantization-example.svg)

从累加器的 101 开始，加 5 得 106。106 为正，过 ReLU 后保持原值。乘 3/8 得 39.75，舍入得到 40。40 在有符号 INT8 的范围里，所以饱和截断后仍是 40。

##### 图 18 · DMA、外设与中断

![DMA、外设与中断](images/MorphCore_Chat_SVG_Bilingual/ZH/18-dma-peripherals-and-irq.svg)

CPU 写源地址、目的地址和字数，再发 START。DMA 每次搬一个 32 位字，先等读响应，再等写响应，完成后更新地址和计数。全部搬完才产生 DONE，通过中断控制器通知 CPU。

##### 图 19 · 从启动到 GEMM 的执行顺序

![从启动到 GEMM 的执行顺序](images/MorphCore_Chat_SVG_Bilingual/ZH/19-boot-to-gemm-sequence.svg)

从上往下沿时间看。Ibex 先从 ROM 取指，固件再开启 DMA，把激活和权重搬进对应 SRAM。等 DMA 完成后再启动 GEMM。收到 NPU 完成中断，CPU 才从结果窗口读回输出。

##### 图 20 · MNIST 推理与黄金模型对照

![MNIST 推理与黄金模型对照](images/MorphCore_Chat_SVG_Bilingual/ZH/20-mnist-inference.svg)

28×28 的图像展平成 784 个输入。第一层输出 32 个特征并做 ReLU，第二层得到 10 个类别分数，取最高分的数字。两层合计每张图 25,408 次有效 MAC。图中的混合精度示例是第一层用 INT8 主阵列，第二层用 INT4 点积。

##### 图 21 · 验证与 Agent 工作流

![验证与 Agent 工作流](images/MorphCore_Chat_SVG_Bilingual/ZH/21-verification-and-agent-workflow.svg)

对照每一层的验证方法看。Brick 穷举 1,024 组输入和符号配置，阵列测试检查分块，NPU 测试把 SRAM 读回与 Python 黄金模型对照，ISA 和固件测试再检查整机接口。时序、DRC、LVS 和 CEC 分别给出物理实现与网表的验收证据。

#### PPA、物理设计和波形 · 22–28

##### 图 22A · 单 PE 面积对照

![单 PE 面积对照](images/MorphCore_Chat_SVG_Bilingual/ZH/22a-single-pe-area.svg)

三根柱子都取自 SKY130HD、10 ns 条件下的单 PE finish 报告。原版面积是 17,628.2 µm²，eval5 是 11,187 µm²，eval6 是 8,654.55 µm²。节省 50.91% 的范围是单 PE。

##### 图 22B · 单 PE WNS 对照

![单 PE WNS 对照](images/MorphCore_Chat_SVG_Bilingual/ZH/22b-single-pe-wns.svg)

WNS 是最差 setup 裕量。原版在 10 ns 目标下还差 0.327 ns，eval5 有 0.208 ns 余量，eval6 有 0.131 ns。结合面积图一起看，eval6 在这个对照中面积更小，时序余量也比 eval5 少。

##### 图 22C · 整机 PPA 对照

![整机 PPA 对照](images/MorphCore_Chat_SVG_Bilingual/ZH/22c-soc-ppa-comparison.svg)

两版整机跑同一帧都花了 14,936,920 个周期。换成 eval6 后映射面积少了 1.15%，估算平均功耗从 33.3335 mW 升到 35.2031 mW。耗时相同，所以估算单帧能量也多了 5.61%。

##### 图 23 · OpenROAD 的 RTL 到 GDS 流程

![OpenROAD 的 RTL 到 GDS 流程](images/MorphCore_Chat_SVG_Bilingual/ZH/23-openroad-rtl-to-gds.svg)

先用 Yosys 得到门级网表，再定宏位置和电源网、摆标准单元、建时钟树。全局布线给出走线区域，详细布线才产生实际的金属与过孔。最后提取 SPEF 做 STA，并通过 DRC、LVS 和 CEC 检查几何、连通和逻辑等价。

##### 图 24 · 后端收敛的检查点

![后端收敛的检查点](images/MorphCore_Chat_SVG_Bilingual/ZH/24-physical-closure-checkpoints.svg)

曲线记录布线后五趟原生修复的天线违规网数。中间有反弹，因为重布线会改变全片的走线拓扑，需要每趟重测。第五趟后还剩 6 根天线违规网、12 条 slew、1 条最大电容违例。两趟定点 ECO 完成后，三项和路由器 DRC 都归零。

##### 图 25 · 最终验收项

![最终验收项](images/MorphCore_Chat_SVG_Bilingual/ZH/25-final-acceptance.svg)

最终 80 MHz 版图通过 15 项验收。读取实际走线提取出的 SPEF 后，setup 和 hold 最差裕量分别为 +1.573018 ns、+0.114935 ns，两项 TNS 均为 0。旁边的检查项覆盖两类 DRC、天线及电气违例、层级 LVS、CEC 和电源地连通。

##### 图 26 · NPU START 与忙状态

![NPU START 与忙状态](images/MorphCore_Chat_SVG_Bilingual/ZH/26-npu-start-state.svg)

空闲时写入合法的 START，NPU 才锁存本次任务的参数并进入 BUSY。忙时再写 START 会被拒绝，原任务继续。CPU 可以读 STATUS 判断进度，等本次任务结束再查询完成或错误状态。

##### 图 27A · PE INT16 波形

![PE INT16 波形](images/MorphCore_Chat_SVG_Bilingual/ZH/27a-pe-int16-waveform.svg)

E0 处 in_valid 和 in_ready 同时有效，表示这组输入被接收。接下来的四个拍间分别算 Batch 0 到 Batch 3，busy 期间继续累加并挡住新输入。E4 出现有效输出，可以取走结果。

##### 图 27B · SRAM 读波形

![SRAM 读波形](images/MorphCore_Chat_SVG_Bilingual/ZH/27b-sram-read-waveform.svg)

依次看 sys_req、sys_gnt、宏 CE 和 sys_valid。控制器先批准请求，再使能相应 SRAM 宏，等数据返回后才拉起 sys_valid。sys_gnt 表示请求已经接收，sys_valid 才表示数据现在可以读走。

##### 图 28 · Ibex 固件启动设计

![Ibex 固件启动设计](images/MorphCore_Chat_SVG_Bilingual/ZH/28-ibex-firmware-boot-design.svg)

先在电脑上用 RISC-V 工具链把 C 和 start.S 编译链接成 ELF，再提取并打包成 Boot ROM 的字数据。芯片启动时，Ibex 从 0x00000000 取指，之后固件通过数据口访问 SRAM、DMA 和 NPU，再通过中断跟外设协作。

### OpenROAD 版图与热力图

图 01 到图 07（含 01A、05A 和 05C）来自最终 80 MHz 交付版图。图 08 来自 E1 全局布线检查点，可以回看详细布线前的拥塞分布。

#### 版图和走线细节 · 01–05

##### 图 01 · 平面布局

![平面布局](images/01-floorplan.png)

这张来自最终 ODB 的全片图可以数出 13 个 SRAM 宏的轮廓，中间是标准单元区。先认清宏之间和宏与核心区之间的通道，再对照后面的细节图看线是从哪里引出来的。

##### 图 01A · 按模块标色的版图

![按模块标色的版图](images/01a-floorplan-modules-zh.png)

每个彩色标记都落在最终 DEF 里一个标准单元的实际位置上。标色使用网表里保留的层级名、归属清楚的信号连接和向 Boot ROM 输出寄存器回溯得到的逻辑。左侧青色主要是 NPU，中间偏右的橙色是 Boot ROM，右侧激活 SRAM 上下两片蓝色是 Ibex CPU。实线框对应 13 颗 SRAM 的实际边界，灰色区域保留归属未确定和只用于物理实现的单元。

##### 图 02 · 电源网络

![电源网络](images/02-power-grid.png)

规则排列的金属条构成供电网。对照上一张图，可以看宏区和标准单元区如何被供电结构覆盖。颜色按 OpenROAD 的显示图层设置，具体某条线属于 VDD 还是 VSS，要点选后在数据库里看网络名。

##### 图 03 · SRAM 引脚走线

![SRAM 引脚走线](images/03-sram-pin-routing.png)

从 SRAM 宏边缘往标准单元区追，可以看到信号怎样拐弯、换层，再分散到内部。宏脚周围的可用通道有限，这张图展示了实际版图里引脚走线是怎样接出去的。

##### 图 04 · 标准单元走线

![标准单元走线](images/04-standard-cell-routing.png)

放大逻辑区后，可以看到不同金属层的横向、纵向线段叠在一起。屏幕上的交叉点可能来自两个不同金属层。想看一根网怎么走，可以先关掉部分显示层，再点选网线。

##### 图 05 · OpenROAD 全屏视图

![OpenROAD 全屏视图](images/05-openroad-gui.png)

左侧 Display Control 控制金属层和热力图，中间是可缩放的版图窗口，底部 Scripting 可以输入 Tcl。布局密度和引脚密度可以在左栏切换，布线拥塞则打开相应的全局布线检查点查看。

##### 图 05A · 最终 core_clock 时钟树

![最终 core_clock 时钟树](images/05a-clock-tree.png)

这是 OpenROAD Clock Tree Viewer 从最终 80 MHz 版导出的 core_clock 时钟树，加载了归档的 ODB、SDC 和提取后的 SPEF。从顶部的根节点往下看，时钟经过多级缓冲后分到末端。纵轴是时钟到达延迟，单位为 ns；横向间距用于排开树的分支。

##### 图 05C · 全片版图上的时钟走线

![全片版图上的时钟走线](images/05c-clock-routing-layout.png)

这是 OpenROAD 直接从版图画布导出的最终 80 MHz 时钟走线。彩色线条显示时钟网的实际走向，灰色轮廓标出 SRAM 宏的位置。画面与图 01 同为 1765 × 1919，可直接对照同一位置。

#### 密度与拥塞热力图 · 06–08

##### 图 06 · 布局密度

![布局密度](images/06-placement-density.png)

每个色块表示最终 ODB 对应网格内的布局占用。先认出四周形状规整的 SRAM 宏，再比较中间标准单元区域的颜色，能看出哪里单元排得密、哪里留了更多空间。

##### 图 07 · 引脚密度

![引脚密度](images/07-pin-density.png)

这张统计每个网格内的引脚集中程度。和上一张对照，能找出哪些地方需要在较小范围内接入较多引脚。要判断某处是不是引脚难接，再放大去看真实走线和过孔。

##### 图 08 · E1 全局布线拥塞

![E1 全局布线拥塞](images/08-e1-routing-congestion.png)

这是 E1 全局布线检查点的图，颜色表示估算的走线需求相对于可用轨道容量的分布。中部偏暖的区域说明有更多网竞争有限轨道。最终详细布线是否还有违例，查图 25 对应的验收报告。

### 距离流片还有多远

MorphCore 已经有完成布局布线的 SKY130HD 核心 GDS，在典型工艺角通过了 80 MHz 时序检查。要把设计交给流片平台，还需要完成顶层 PAD 集成，并对接好外围的整片版图做验证。最近一次本地 50 MHz 实验中，全局布线候选在慢角的最差 Setup 裕量为 **−2.30 ns**，最差 Hold 裕量为 **−3.93 ns**，还有 Slew 和最大电容违例。后续要解决这些问题，从顶层详细走线提取寄生参数，再用最终提交的版图复查多工艺角时序、DRC、LVS 和供电连通性。

### 项目经验

1. **别急着把单个模块的时序裕量用光。** 在设计和布局布线阶段，就要给关键路径留出余量。模块接到 SoC 以后，跨模块连线、总线和时钟树都会影响时序。慢工艺角会增加部分路径的延迟，接入 PAD 后还要重新评估 I/O 路径的延迟和负载。单个模块刚好擦线通过，留给整机集成的调整空间就很小。越早把这些因素算进时序预算，后面越有余地。
2. **把反复修改和复测算进项目时间。** 有些问题在功能仿真里就能发现，有些要等到布局布线后，才会在时序或物理检查里出现。遇到违例，先看报告定位问题，再改 RTL、约束或物理实现，重跑受影响的步骤。MorphCore 的收敛靠的是一轮轮修、一轮轮验证。这个过程需要耐心，也需要在进展停滞时回头检查方案。
3. **每一轮都要能比较，也要能回退。** 保留一份验收通过的检查点，并记录当时的网表、约束、运行参数和报告。比较两次改动时，用同一个频率、工艺角和布线阶段。这样才能看清这次究竟改善了什么，又付出了什么代价。如果时序变好了，布局、供电或布线却出了问题，也能回到上一版继续。

## License · 许可证

Original MorphCore code and documentation are available under the [MIT License](LICENSE). Third-party components and materials, including Ibex and the SRAM macros, retain their respective licenses.

MorphCore 的原创代码和文档采用 [MIT 许可证](LICENSE)。Ibex、SRAM 宏等第三方组件和资料继续遵循各自的许可证。

## Open-source tools and references · 开源工具与资料

| Area / 类别 | Upstream tools and references / 上游项目与资料 | Use in MorphCore / 用途 |
| --- | --- | --- |
| Process and cells / 工艺与单元库 | [SkyWater SKY130 PDK and SKY130HD](https://skywater-pdk.readthedocs.io/en/main/contents.html) · [Open_PDKs](https://github.com/RTimothyEdwards/open_pdks) · [Volare](https://github.com/efabless/volare) | Technology rules, high-density standard cells, and the local process setup / 工艺规则、高密库和本地工艺环境 |
| CPU and test programs / CPU 核与测试 | [RISC-V ISA specification](https://riscv.org/specifications/ratified/) · [lowRISC Ibex](https://github.com/lowRISC/ibex) · [riscv-tests](https://github.com/riscv-software-src/riscv-tests) | Open ISA, integrated RTL core, and directed ISA tests / 指令规范、处理器核和指令回归 |
| Memory IP / SRAM 宏 | [SRAM22](https://github.com/ucb-substrate/sram22) · [SRAM22 SKY130 macros](https://github.com/ucb-substrate/sram22_sky130_macros) | Used the released `sram22_256x32m4w8` macro and its Verilog, LEF, Liberty, GDS, and circuit reference views / 使用发布的 1 KiB 硬宏及各视图 |
| RTL and firmware builds / RTL 与固件构建 | [sv2v](https://github.com/zachjs/sv2v) · [Yosys](https://github.com/YosysHQ/yosys) · [ABC](https://github.com/berkeley-abc/abc) · [RISC-V GNU Toolchain](https://github.com/riscv-collab/riscv-gnu-toolchain) · [GNU Binutils](https://www.gnu.org/software/binutils/) | SV conversion, synthesis, mapping, and bare-metal firmware packing / RTL 转换、综合映射和固件打包 |
| Simulation / 仿真 | [Icarus Verilog](https://github.com/steveicarus/iverilog) · [Verilator](https://verilator.org/) · [cocotb](https://github.com/cocotb/cocotb) · [FuseSoC](https://github.com/olofk/fusesoc) · [Edalize](https://github.com/olofk/edalize) | Module tests, Python-driven Brick reference checks, and Ibex/SoC simulation builds / 模块自检、Brick 的 Python 对照和整机仿真构建 |
| Physical implementation / 物理实现 | [OpenROAD](https://github.com/The-OpenROAD-Project/OpenROAD) · [ORFS](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts) · [OpenSTA](https://github.com/The-OpenROAD-Project/OpenSTA) · [OpenRCX](https://github.com/The-OpenROAD-Project/OpenROAD/tree/master/src/rcx) · [TritonRoute](https://github.com/The-OpenROAD-Project/OpenROAD/tree/master/src/drt) | Placement, CTS, routing, extracted RC, and timing / 布局、时钟树、布线、寄生与时序 |
| Independent checks / 独立验证 | [KLayout](https://www.klayout.de/) · [efabless SKY130 rules](https://github.com/efabless/sky130_klayout_pdk) · [MPW Precheck](https://github.com/efabless/mpw_precheck) · [Magic](https://github.com/RTimothyEdwards/magic) · [Netgen](https://github.com/RTimothyEdwards/netgen) · [EQY](https://github.com/YosysHQ/eqy) · [ABC CEC](https://github.com/berkeley-abc/abc) | Independent DRC and LVS, the transistor-level SRAM comparison, and logic equivalence / 独立 DRC/LVS、SRAM 单宏晶体管级对照和逻辑等价 |
| Agent frameworks / Agent 框架 | [SiliconCrew](https://github.com/naman-ranka/siliconcrew) · [RTLScout](https://github.com/huawei-csl/rtlscout) · [ORFS-Agent](https://github.com/ABKGroup/ORFS-Agent) · [OpenCode](https://opencode.ai/docs/) | Module work, PE candidate search, physical settings, and model-run integration / 模块开发、PE 搜索、物理参数与模型联调 |
| RTLScout dependency / RTLScout 依赖 | [Spire HDL](https://github.com/huawei-csl/spire-hdl) | Python-embedded hardware language installed with RTLScout. The selected MorphCore PE workflow uses Verilog/SystemVerilog. / 随 RTLScout 安装的 Python 硬件描述语言。MorphCore 采用的 PE 流程使用 Verilog/SystemVerilog。 |
| Data and reference / 数据与黄金模型 | [MNIST](https://keras.io/api/datasets/mnist/) · [Python](https://www.python.org/) · [NumPy](https://numpy.org/) | MNIST images, project-trained model, integer quantization and reference comparisons / 数据、项目训练权重、量化和整数对照 |
| Runtime plumbing / 运行环境 | [Ubuntu](https://ubuntu.com/) · [Moby / Docker Engine](https://github.com/moby/moby) · [GNU Make](https://www.gnu.org/software/make/) · [Tcl](https://www.tcl.tk/) · [Node.js](https://nodejs.org/) · [Playwright](https://playwright.dev/) · [Git](https://git-scm.com/) | Containerized and scripted builds, Studio browser integration checks, and revision tracking / 容器、流程脚本、浏览器联调与版本管理 |

Reference material / 参考资料 · [OpenROAD Flow Scripts user guide](https://openroad-flow-scripts.readthedocs.io/en/latest/) · [OpenROAD documentation](https://openroad.readthedocs.io/en/latest/) · [Ibex reference manual](https://ibex-core.readthedocs.io/en/latest/) · [SKY130 layer and design rules](https://skywater-pdk.readthedocs.io/en/main/rules.html) · [RTLScout paper](https://arxiv.org/abs/2606.06530).

For pinned revisions, see [`environment.lock`](environment.lock), the [Ibex build notes](experiments/ibex_bringup/README.md), and [SRAM view provenance](physical/soc_sky130hd/evidence/README.md). 模型会话使用 OpenAI 服务，工具、验证脚本和数据来源见上表。

Thank you to the maintainers and contributors of the projects above for openly sharing the tools, hardware designs, and documentation that helped us build and verify MorphCore. / 感谢上述开源项目的维护者和贡献者，把工具、硬件设计和技术资料开放给社区，帮助我们完成了 MorphCore 的设计与验证。
