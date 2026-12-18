# MorphCore SoC · RISC-V 三精度神经网络处理器

English first · [Chinese below / 中文在后](#中文)

[Engineering diagrams](#engineering-figures) · [Layout and heat maps](#openroad-layout-and-heat-maps) · [开源工具与资料](#open-source-tools-and-references--开源工具与资料)

An RV32IMC SoC with a reconfigurable INT4/INT8/INT16 processing element, a 4×4 matrix accelerator, and an end-to-end SKY130HD physical implementation.

**[Download the 50 MHz OpenFrame handoff (ZIP, 197 MB)](https://github.com/LengQingSnow/MorphCore/releases/download/openframe-50mhz-20261218/MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip)** · [SHA-256](https://github.com/LengQingSnow/MorphCore/releases/download/openframe-50mhz-20261218/MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip.sha256) · [Source and reports](tapeout/openframe/) · [Release notes](https://github.com/LengQingSnow/MorphCore/releases/tag/openframe-50mhz-20261218)

The routed user area meets setup and hold at TT, SS and FF. Independent KLayout LVS passed. The [default platform precheck](#tapeout-readiness) stopped during Magic extraction.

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

### OpenFrame user area · 50 MHz

The 20 ns timing model includes GPIO input drivers, routed wrapper wires, the reset buffer and the extracted core. Each corner uses the same nominal interconnect RC. The table gives the [single-corner runs](tapeout/openframe/reports/timing/isolated/index.json). [Figure 36B](images/MorphCore_Chat_SVG_Bilingual/EN/36b-corner-slack.svg) also shows the combined run.

| Core corner | Setup WNS | Hold WNS | Setup / hold TNS |
| --- | ---: | ---: | ---: |
| TT · 25 °C · 1.80 V | +5.538 ns | +0.180 ns | 0 / 0 ns |
| SS · 100 °C · 1.60 V | +0.124 ns | +0.356 ns | 0 / 0 ns |
| FF · −40 °C · 1.95 V | +6.334 ns | +0.112 ns | 0 / 0 ns |

### Earlier core checkpoint · 80 MHz

| Stage 3.12 · SKY130HD core at TT | Value |
| --- | ---: |
| Clock constraint | **80 MHz · 12.5 ns** |
| Setup WNS / TNS | **+1.573018 ns / 0 ns** |
| Hold WNS / TNS | **+0.114935 ns / 0 ns** |
| Core router DRC / independent core DRC | **0 / 0** |
| Antenna nets / max slew / max capacitance violations | **0 / 0 / 0** |
| Hierarchical LVS opens / shorts | **0 / 0** |
| Routed CEC and supply connectivity | **Pass** |

The 80 MHz core results use extracted SPEF. The following archive links refer to that core checkpoint.

[15 acceptance gates](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/acceptance-gates.json) · [Last DRC-clean ODB](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/routed-drc0.odb.gz) · [Final ODB](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/6_final.odb.gz) · [Final GDS](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/6_final.gds.gz) · [SHA-256 manifest](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/uncompressed.sha256)

### Core gate-level simulation at 80 MHz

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
| [`tapeout/openframe/`](tapeout/openframe/) | User wrapper RTL, I/O mapping, firmware, verification, physical integration and check results |
| [`images/`](images/README.md) | Bilingual diagrams, OpenROAD views and the merged OpenFrame layout |

Open the Studio from [`studio/Start-Studio.cmd`](studio/Start-Studio.cmd) on the configured Windows/WSL setup. Choose a saved demo to replay existing results, or use the prepared simulation environment to submit a new image. [Studio instructions](studio/README.md) · [Pinned environment](environment.lock) · [Stage records](docs/stage3/PROGRESS.md)

## Engineering figures

Start with the system overview above, then follow the sections below from blocks and data flow to verification and physical design. The [Chinese edition](#中文) shows the same figures with Chinese labels and explanations.

### System and compute architecture · 09–16

#### Figure 09 · Project roadmap

![Project roadmap](images/MorphCore_Chat_SVG_Bilingual/EN/09-stage-roadmap.svg)

Follow the four rows from compute blocks through integration and inference to physical implementation. The last row leads to the 50 MHz OpenFrame user design.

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

#### Figure 24 · Antenna repair on the 80 MHz core

![Physical closure checkpoints](images/MorphCore_Chat_SVG_Bilingual/EN/24-physical-closure-checkpoints.svg)

The curve records antenna-affected net counts through five native post-route repair passes. Some checkpoints rise as routing changes, showing why each repaired layout is measured again. After pass five, 6 antenna nets, 12 slew violations and 1 max-capacitance violation remained. The two targeted ECO passes brought all three counts and router DRC to zero.

#### Figure 25 · OpenFrame verification at 50 MHz

![OpenFrame verification summary](images/MorphCore_Chat_SVG_Bilingual/EN/25-final-acceptance.svg)

The 50 MHz user design adds the wrapper routes to the timing model. The [earlier 80 MHz result](images/MorphCore_Chat_SVG_Bilingual/EN/25a-core-80mhz.svg) covers the core at the typical corner.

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

Figures 01–07 use the routed 50 MHz core. Figure 08 preserves the earlier E1 global-routing estimate.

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

The right-hand timing panel highlights the worst typical-corner setup path on the layout. Compare the [slow-corner setup](images/05d-ss-timing-gui.png) and [fast-corner hold](images/05e-ff-hold-gui.png) views.

#### Figure 05A · Final core clock tree

![Final core clock tree](images/05a-clock-tree.png)

Follow the 50 MHz core clock from the root through the buffers to the sinks. The vertical scale measures arrival time in ns. The horizontal axis separates branches.

#### Figure 05C · Routed core clock network

![Clock routes on the core layout](images/05c-clock-routing-layout.png)

The colored branches show physical clock routes around the SRAMs. The view uses the same framing as Figure 01 for direct comparison.

### Density and congestion heat maps · 06–08

#### Figure 06 · Placement density

![Placement density](images/06-placement-density.png)

Each colored bin summarizes placement occupancy at that location in the final ODB. The large rectangular blocks are SRAM macros. Compare the colors within the standard-cell region to see where logic is concentrated and where the central opening leaves more space.

#### Figure 07 · Pin density

![Pin density](images/07-pin-density.png)

This overlay summarizes the concentration of pins. Compare it with placement density to see where wiring must reach many terminals in a small area. The view helps locate candidate pin-access hotspots for inspection in the routing close-up.

#### Figure 08 · E1 global-routing congestion

![E1 global-routing congestion](images/08-e1-routing-congestion.png)

The E1 heat map shows estimated demand relative to track capacity before detailed routing. For the actual 50 MHz routes, see the [five-layer maps](images/MorphCore_Chat_SVG_Bilingual/EN/35a-metal-trace-density.svg).

### OpenFrame integration and verification

#### Figure 08A · Merged user-area layout

![Merged user-area layout](images/08a-openframe-gds.png)

Find the thirteen SRAMs near the lower right to locate the core from Figure 01. The grid around it distributes power across the user area. The carrier supplies the external pad ring.

<details>
<summary>Figures 08B–08E · Explore the wrapper routes, supply grid and local buffers</summary>

**Figure 08B · Wrapper signal routes**

![Signal centerlines in the OpenFrame wrapper](images/08b-frame-signals.png)

Follow blue input routes and green output routes between the GPIOs and the core. Orange marks clock and reset, and gray marks loopbacks. The lines trace DEF centerlines with enlarged widths for readability.

**Figure 08C · Wrapper power grid**

![OpenROAD view of wrapper power distribution](images/08c-frame-power.png)

The core appears as one macro in this view. Compare the grid with Figure 08A to see where the supply stripes meet the core. The [physical contact report](tapeout/openframe/reports/integration/connectivity.json) checks those connections in the merged layout.

**Figure 08D · Reset buffer**

![Reset buffer in the integrated GDS](images/08d-frame-reset.png)

This close-up shows the reset buffer on the way into the core. The [timing model](tapeout/openframe/docs/timing.md) accounts for the buffer and its routing.

**Figure 08E · SRAM clock driver**

![Local driver serving an SRAM clock pin](images/08e-sram-leaf.png)

The SRAM clock pin presents a large load. A local driver uses one inverter followed by two in parallel to preserve polarity. The [cell notes](tapeout/openframe/support/morph_leaf_x32/) cover characterization and layout checks.

</details>

#### Figure 30 · GPIO assignment

![GPIO assignment](images/MorphCore_Chat_SVG_Bilingual/EN/30-gpio-map.svg)

GPIO 0 carries the clock. UART uses GPIO 37 for RX and 40 for TX. Two input bits land on GPIOs 36 and 39, so follow the bit labels when wiring the bus.

#### Figure 34B · Final routing pass

![Final routing pass](images/MorphCore_Chat_SVG_Bilingual/EN/34b-routing-closeout.svg)

The team returned to the saved placement, added 23 antenna diodes along existing wires and upsized two drivers. The last iteration cleared a met1 spacing violation between an SRAM clock route and VDD.

#### Figure 36B · Timing at 50 MHz across three corners

![Timing at 50 MHz across three corners](images/MorphCore_Chat_SVG_Bilingual/EN/36b-corner-slack.svg)

The same combined SPEF was checked with all three corners together and again in separate processes. Taking the smaller margin in each case leaves 124.1 ps for setup at SS and 109.5 ps for hold at FF.

#### Figure 37 · Boot test with the frame connected

![Boot test with the frame connected](images/MorphCore_Chat_SVG_Bilingual/EN/37-frame-boot.svg)

All four simulations checked GPIO, ten matrix results and the first UART packet. The timing run applied typical-corner SDF to the core.

#### Figure 38 · Independent KLayout LVS

![Independent KLayout LVS](images/MorphCore_Chat_SVG_Bilingual/EN/38-independent-lvs.svg)

KLayout compared the merged GDS with the reference netlist through the design hierarchy. The match covers the core, thirteen SRAMs and wrapper circuitry, totaling 2,066,988 devices.

The [figure gallery](images/README.md) includes wrapper routes, five metal layers, timing screenshots and the handoff rebuild.

## Tapeout readiness

The [OpenFrame user GDS](https://github.com/LengQingSnow/MorphCore/releases/tag/openframe-50mhz-20261218) passed [independent KLayout LVS](tapeout/openframe/independent_lvs/). The default precheck completed 11 of 14 steps before Magic extraction stopped. Separate GPIO and ROM checks also passed. [Figure 39](images/MorphCore_Chat_SVG_Bilingual/EN/39-precheck-status.svg) shows which checks ran separately. The [default run](tapeout/openframe/docs/precheck.md) has no final verdict. The package remains a draft for review and has not been submitted for fabrication.

## Lessons from the project

1. **Leave timing margin in each block.** Budget for the rest of the SoC from the start. Inter-block wiring, the shared bus, and the clock tree affect timing once the blocks come together. Slow process corners can make some paths longer, and pad integration changes I/O delays and loads. A block that just meets timing on its own leaves little room for those changes.
2. **Budget time for redesign and retesting.** Functional simulation catches some issues early. Timing and physical checks after placement and routing reveal others. Use the reports to locate the problem, update the RTL, constraints, or physical implementation, then rerun the affected stages. MorphCore converged through repeated fixes and checks. Progress took patience and a willingness to revisit the approach when improvements stalled.
3. **Keep each iteration comparable and reversible.** Save a verified checkpoint with its netlist, constraints, run settings, and reports. Compare changes at the same frequency, process corner, and routing stage so the benefit and its cost are visible. If timing improves but placement, power connectivity, or routing regresses, return to the previous checkpoint and continue from there.

## 中文

MorphCore 是一颗基于 **Ibex RV32IMC** 的 SoC，集成 INT4、INT8、INT16 可重构 PE 和 **4×4 矩阵乘加阵列**，使用 SKY130HD 完成从 RTL 到 GDS 的物理实现。

**[下载 50 MHz OpenFrame 流片交付包（ZIP，197 MB）](https://github.com/LengQingSnow/MorphCore/releases/download/openframe-50mhz-20261218/MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip)** · [校验文件](https://github.com/LengQingSnow/MorphCore/releases/download/openframe-50mhz-20261218/MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip.sha256) · [源码与报告](tapeout/openframe/#中文) · [发布说明](https://github.com/LengQingSnow/MorphCore/releases/tag/openframe-50mhz-20261218)

用户区在典型角、慢角和快角都通过了建立与保持时间检查，独立 KLayout LVS 也已通过。[平台默认预检](#距离流片还有多远)在 Magic 提取时中断。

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

#### OpenFrame 用户区 · 50 MHz

20 ns 的时序模型计入了 GPIO 输入驱动、外围走线、复位缓冲和核心寄生参数。三个工艺角沿用同一套标称互连 RC。下表列出[按角独立运行的结果](tapeout/openframe/reports/timing/isolated/index.json)，[图 36B](images/MorphCore_Chat_SVG_Bilingual/ZH/36b-corner-slack.svg)对照了三角联合分析。

| 核心工艺角 | 建立裕量 | 保持裕量 | 建立 / 保持 TNS |
| --- | ---: | ---: | ---: |
| TT · 25 °C · 1.80 V | +5.538 ns | +0.180 ns | 0 / 0 ns |
| SS · 100 °C · 1.60 V | +0.124 ns | +0.356 ns | 0 / 0 ns |
| FF · −40 °C · 1.95 V | +6.334 ns | +0.112 ns | 0 / 0 ns |

#### 早期核心版本 · 80 MHz

| 3.12 阶段 · SKY130HD 核心典型角（TT） | 读数 |
| --- | ---: |
| 时钟约束 | **80 MHz · 12.5 ns** |
| Setup WNS / TNS | **+1.573018 ns / 0 ns** |
| Hold WNS / TNS | **+0.114935 ns / 0 ns** |
| 核心布线 DRC / 独立核心 DRC | **0 / 0** |
| 天线网 / 最大转换时间 / 最大电容违例 | **0 / 0 / 0** |
| 层级 LVS 开路 / 短路 | **0 / 0** |
| 逻辑等价 CEC、VDD/VSS 连通 | **通过** |

这组 80 MHz 核心时序使用实际走线提取的 SPEF。下面的归档链接对应这一版核心。

[15 项验收](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/acceptance-gates.json) · [清零轮 ODB](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/routed-drc0.odb.gz) · [最终 ODB](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/6_final.odb.gz) · [最终 GDS](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/6_final.gds.gz) · [SHA-256 校验表](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/uncompressed.sha256)

#### 80 MHz 核心门级后仿真

用最终布线网表在 **80 MHz（12.5 ns）** 下分别跑了 **Icarus 门级功能后仿真**和 **ModelSim 带 SDF 延迟的后仿真**。GPIO 回读、10 个有符号 GEMM 结果和 UART 的 `BOOT OK` 均与前仿真一致。带延迟仿真使用 TT、25 °C、1.8 V 条件，通过时钟走线、时钟缓冲和 SRAM 输出的探针确认了回标。后仿真覆盖启动与 GEMM，上面的 MNIST 回归来自 RTL 仿真。 [复跑方法、SDF 和日志](experiments/postlayout_312/README.md) · [结果摘要](experiments/postlayout_312/evidence/result.json)

### 三个 Agent 的分工

| Agent | 在 MorphCore 中负责什么 | 实验记录 |
| --- | --- | --- |
| **SiliconCrew** | 协助实现模块，组织 Icarus Verilog 自检仿真 | 测试算术和 NPU 接口。将 SRAM 读回与 Python 黄金结果逐项对照，其中包括忙时重复写 START。 [命令测试](experiments/sram22_array_int8/README_command.md) |
| **RTLScout** | 修改和筛选单 PE 的 RTL 候选 | eval6 在 10 ns 单 PE 对照中把标准单元面积减少约 **50.9%**。同一帧整机 A/B 的周期数相同，映射面积少 **1.15%**，估算每帧能量增加 **5.61%**。 [单 PE 对照](experiments/rtl_agent/sky130_pe_finish_20261129_123031/comparison.csv) · [整机 A/B](experiments/soc_ab/README.md) |
| **ORFS-Agent** | 生成后端起始参数并比较 CTS、finish 指标 | 实际用确定性逻辑选择密度、间距、时钟树相关参数并排序候选。最终指标由 OpenROAD 和独立验证流程取得。 [起始参数](physical/soc_sky130hd/agent-seed.mk) · [后端记录](physical/soc_sky130hd/README.md) |

联调上，RTLScout 通过 **OpenCode** 运行模型，SiliconCrew 则接入 Codex SDK。 [Agent 使用记录](agents/README.md)

### 如何浏览项目

从 [规格](SPEC.md) 和 [图册](images/README.md) 了解系统，再到 [RTL](rtl/)、[固件](firmware/)、[实验与验证](experiments/)、[核心物理工程](physical/soc_sky130hd/) 和 [OpenFrame 用户区](tapeout/openframe/#中文) 回查。想体验演示，可以在配置好的 Windows/WSL 环境下启动 [MorphCore Studio](studio/README.md)，查看已保存的推理，或者提交一张自己的数字。 [阶段进展](docs/stage3/PROGRESS.md) · [环境版本](environment.lock)

### 中文工程图

#### 系统和计算架构 · 09–16

##### 图 09 · 项目阶段路线

![项目阶段路线](images/MorphCore_Chat_SVG_Bilingual/ZH/09-stage-roadmap.svg)

沿四行从上往下看。先搭好算术单元和矩阵阵列，再接入存储、DMA 和 CPU。用 MNIST 检查整机运行后，进入物理实现和 50 MHz 的 OpenFrame 集成。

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

##### 图 24 · 80 MHz 核心的天线修复过程

![后端收敛的检查点](images/MorphCore_Chat_SVG_Bilingual/ZH/24-physical-closure-checkpoints.svg)

曲线记录布线后五趟原生修复的天线违规网数。中间有反弹，因为重布线会改变全片的走线拓扑，需要每趟重测。第五趟后还剩 6 根天线违规网、12 条 slew、1 条最大电容违例。两趟定点 ECO 完成后，三项和路由器 DRC 都归零。

##### 图 25 · OpenFrame 用户区的 50 MHz 验证结果

![OpenFrame 用户区验证结果](images/MorphCore_Chat_SVG_Bilingual/ZH/25-final-acceptance.svg)

50 MHz 版把用户区外围走线也算进时序。之前的 [80 MHz 验收图](images/MorphCore_Chat_SVG_Bilingual/ZH/25a-core-80mhz.svg)记录的是典型角下的核心结果。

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

图 01 到图 07 来自 50 MHz 版本的核心版图。图 08 保留了早期 E1 全局布线阶段的拥塞估计。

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

右侧时序报告选中了典型角下最紧的建立路径，左边的版图同步高亮了这条路径。还可以对照[慢角 Setup 截图](images/05d-ss-timing-gui.png)和[快角 Hold 截图](images/05e-ff-hold-gui.png)。

##### 图 05A · 最终 core_clock 时钟树

![最终 core_clock 时钟树](images/05a-clock-tree.png)

从顶端往下看，50 MHz 核心的时钟经过多级缓冲分到末端。纵轴是时钟到达时间，单位为 ns。横向间距用来排开各条分支。

##### 图 05C · 核心版图上的时钟走线

![核心版图上的时钟走线](images/05c-clock-routing-layout.png)

彩色线条是实际时钟走线，灰色轮廓是 SRAM。画面范围与图 01 相同，可以直接对照。

#### 密度与拥塞热力图 · 06–08

##### 图 06 · 布局密度

![布局密度](images/06-placement-density.png)

每个色块表示最终 ODB 对应网格内的布局占用。先认出四周形状规整的 SRAM 宏，再比较中间标准单元区域的颜色，能看出哪里单元排得密、哪里留了更多空间。

##### 图 07 · 引脚密度

![引脚密度](images/07-pin-density.png)

这张统计每个网格内的引脚集中程度。和上一张对照，能找出哪些地方需要在较小范围内接入较多引脚。要判断某处是不是引脚难接，再放大去看真实走线和过孔。

##### 图 08 · E1 全局布线拥塞

![E1 全局布线拥塞](images/08-e1-routing-congestion.png)

E1 热力图显示详细布线前的走线需求和可用轨道容量。要看 50 MHz 版的实际走线分布，打开[五层金属分布图](images/MorphCore_Chat_SVG_Bilingual/ZH/35a-metal-trace-density.svg)。

#### OpenFrame 用户区与验证

##### 图 08A · 合并后的用户区版图

![合并后的用户区版图](images/08a-openframe-gds.png)

在图中偏右下方找到围成一圈的 13 颗 SRAM，就能认出图 01 里的核心。外面的网格负责给用户区供电。外围焊盘环由 OpenFrame 平台提供。

<details>
<summary>图 08B–08E · 展开查看外围走线、供电、复位和 SRAM 时钟驱动</summary>

**图 08B · 外围信号走线**

![OpenFrame 外围信号走线中心线](images/08b-frame-signals.png)

顺着蓝线能从 GPIO 找到核心输入，绿线则从核心连向输出。橙色表示时钟和复位，灰色表示回环。图里按 DEF 坐标画出走线中心线，线宽做了放大。

**图 08C · 外围供电网格**

![OpenROAD 中的外围供电网格](images/08c-frame-power.png)

这张图把核心整体显示成一个宏。对照图 08A，可以看出外围供电条带在哪里接入核心。[物理连通性报告](tapeout/openframe/reports/integration/connectivity.json)记录了合并版图后实际检查的接触点。

**图 08D · 复位缓冲器**

![合并版图中的复位缓冲器](images/08d-frame-reset.png)

复位信号进入核心前会经过这个缓冲器。[时序模型](tapeout/openframe/docs/timing.md)把它和相连走线的延迟一起算了进去。

**图 08E · SRAM 时钟驱动**

![SRAM 时钟引脚旁的局部驱动](images/08e-sram-leaf.png)

SRAM 时钟引脚的负载较大。这里先用一个反相器，再接两个并联的反相器，增强驱动能力并保持时钟极性。[单元说明](tapeout/openframe/support/morph_leaf_x32/)记录了延迟测量和版图检查的方法。

</details>

##### 图 30 · GPIO 分配

![GPIO 分配](images/MorphCore_Chat_SVG_Bilingual/ZH/30-gpio-map.svg)

GPIO 0 接时钟，37 和 40 分别负责串口接收和发送。8 位输入中有两位接到了 GPIO 36 和 39，接线时要按图中的位号对应。

##### 图 34B · 最后一次详细布线

![最后一次详细布线](images/MorphCore_Chat_SVG_Bilingual/ZH/34b-routing-closeout.svg)

回到保存的布局后，在已有走线附近补了 23 个天线二极管，并把两处驱动升档。最后一轮清掉了 SRAM 时钟线与 VDD 之间的 met1 间距违例。

##### 图 36B · 50 MHz 三工艺角时序

![50 MHz 三工艺角时序](images/MorphCore_Chat_SVG_Bilingual/ZH/36b-corner-slack.svg)

同一份组合 SPEF 分别做三角联合分析和单角复查。取两种结果中较小的值，最紧的 Setup 在慢角，还剩 124.1 ps。最紧的 Hold 在快角，还剩 109.5 ps。

##### 图 37 · 接入外围后的启动自检

![接入外围后的启动自检](images/MorphCore_Chat_SVG_Bilingual/ZH/37-frame-boot.svg)

四种仿真都核对了 GPIO、10 个矩阵结果和 UART 的第一包数据。带延迟仿真回标的是核心在典型角的 SDF。

##### 图 38 · 独立 KLayout LVS

![独立 KLayout LVS](images/MorphCore_Chat_SVG_Bilingual/ZH/38-independent-lvs.svg)

KLayout 读取合并后的 GDS，逐层对照参考网表。比对覆盖核心、13 颗 SRAM 和用户区外围，展开后共 2,066,988 个器件。

更多图片见[项目图册](images/README.md)，包括外围走线、五层金属分布、时序截图和交付包复核。

### 距离流片还有多远

OpenFrame 用户区 GDS 已通过[独立 KLayout LVS](tapeout/openframe/independent_lvs/)。平台默认预检的前 11 项通过，第 12 项在 Magic 提取时中断。GPIO 和 ROM 也分别检查通过。哪些项目是单独跑的，可以看[图 39](images/MorphCore_Chat_SVG_Bilingual/ZH/39-precheck-status.svg)。目前[默认预检](tapeout/openframe/docs/precheck.md)还没有完整结论。交付包保留 Draft 状态，尚未向平台提交流片。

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
| Process and cells / 工艺与单元库 | [SKY130 PDK and SKY130HD](https://skywater-pdk.readthedocs.io/en/main/contents.html) · [Open_PDKs](https://github.com/RTimothyEdwards/open_pdks) · [Volare](https://github.com/efabless/volare) · [Ciel](https://github.com/fossi-foundation/ciel) | Process rules, cell libraries and pinned SKY130A files / 工艺规则、标准单元库与固定版本的 SKY130A 工艺文件 |
| User area and I/O / 用户区和引脚 | [OpenFrame](https://github.com/chipfoundry/openframe_user_project) · [Caravel Lite](https://github.com/chipfoundry/caravel-lite) · [CF_gpio_config](https://github.com/chipfoundry/CF_gpio_config) | Wrapper geometry, carrier simulation models and [44 GPIO assignments](tapeout/openframe/verilog/dv/gpio_modes.csv) / 用户区边界、载板仿真模型与 44 路 GPIO 的配置 |
| CPU and test programs / CPU 核与测试 | [RISC-V ISA specification](https://riscv.org/specifications/ratified/) · [lowRISC Ibex](https://github.com/lowRISC/ibex) · [riscv-tests](https://github.com/riscv-software-src/riscv-tests) | Open ISA, integrated RTL core, and directed ISA tests / 指令规范、处理器核和指令回归 |
| Memory IP / SRAM 宏 | [SRAM22](https://github.com/ucb-substrate/sram22) · [SKY130 macros](https://github.com/ucb-substrate/sram22_sky130_macros) | Thirteen 1 KiB instances. The [project revision](tapeout/openframe/support/sram22/) adjusts a process marker while retaining the original timing model / 13 颗 1 KiB SRAM 共用修订后的标记层版图，沿用原时序模型 |
| Circuit simulation / 电路仿真 | [ngspice](https://ngspice.sourceforge.io/) · [Magic](https://github.com/RTimothyEdwards/magic) · [Netgen](https://github.com/RTimothyEdwards/netgen) | [SRAM clock and reset drivers](tapeout/openframe/support/morph_leaf_x32/), parasitic extraction, device checks and 216 characterization points / SRAM 时钟与复位驱动的寄生提取、器件比对和 216 个仿真表征点 |
| RTL and firmware builds / RTL 与固件构建 | [sv2v](https://github.com/zachjs/sv2v) · [Yosys](https://github.com/YosysHQ/yosys) · [ABC](https://github.com/berkeley-abc/abc) · [RISC-V GNU Toolchain](https://github.com/riscv-collab/riscv-gnu-toolchain) · [GNU Binutils](https://www.gnu.org/software/binutils/) | SV conversion, synthesis, mapping, and bare-metal firmware packing / RTL 转换、综合映射和固件打包 |
| Simulation / 仿真 | [Icarus Verilog](https://github.com/steveicarus/iverilog) · [Verilator](https://verilator.org/) · [cocotb](https://github.com/cocotb/cocotb) · [FuseSoC](https://github.com/olofk/fusesoc) · [Edalize](https://github.com/olofk/edalize) | Module tests, Python-driven Brick reference checks, and Ibex/SoC simulation builds / 模块自检、Brick 的 Python 对照和整机仿真构建 |
| Physical implementation / 物理实现 | [OpenROAD](https://github.com/The-OpenROAD-Project/OpenROAD) · [ORFS](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts) · [TritonRoute](https://github.com/The-OpenROAD-Project/OpenROAD/tree/master/src/drt) | Placement, clock tree, power grid, routing and local repairs / 布局、时钟树、供电网格、布线与局部修复 |
| Timing / 静态时序 | [OpenRCX](https://github.com/The-OpenROAD-Project/OpenROAD/tree/master/src/rcx) · [OpenSTA](https://github.com/The-OpenROAD-Project/OpenSTA) | Extracted parasitics and [TT, SS, FF checks](tapeout/openframe/docs/timing.md) on joined core and wrapper routes / 提取寄生参数，拼接核心与外围走线，核对三个工艺角的时序 |
| Physical verification / 物理验证 | [KLayout](https://www.klayout.de/) · [SKY130 rules](https://github.com/efabless/sky130_klayout_pdk) · [MPW Precheck](https://github.com/efabless/mpw_precheck) | Geometry checks and [independent hierarchical LVS](tapeout/openframe/independent_lvs/) on the OpenFrame user layout / 几何检查，以及使用项目提取规则进行的 OpenFrame 用户区独立分层 LVS |
| Platform precheck / 平台预检 | [cf-precheck 1.4.0](https://pypi.org/project/cf-precheck/1.4.0/) · [CVC](https://github.com/d-m-bailey/cvc) | [Default checks 1–11](tapeout/openframe/reports/precheck/completed-rows.txt), separate ROM and GPIO output-enable checks / 默认流程前 11 项、单独的 ROM 镜像和 GPIO 输出使能检查 |
| Logic equivalence / 逻辑等价 | [EQY](https://github.com/YosysHQ/eqy) · [ABC CEC](https://github.com/berkeley-abc/abc) | [Core equivalence](tapeout/openframe/reports/cec/result.json) after physical changes / 检查物理修复前后的核心逻辑是否等价 |
| Agent frameworks / Agent 框架 | [SiliconCrew](https://github.com/naman-ranka/siliconcrew) · [RTLScout](https://github.com/huawei-csl/rtlscout) · [ORFS-Agent](https://github.com/ABKGroup/ORFS-Agent) · [OpenCode](https://opencode.ai/docs/) | Module work, PE candidate search, physical settings, and model-run integration / 模块开发、PE 搜索、物理参数与模型联调 |
| RTLScout dependency / RTLScout 依赖 | [Spire HDL](https://github.com/huawei-csl/spire-hdl) | Python-embedded hardware language installed with RTLScout. The selected MorphCore PE workflow uses Verilog/SystemVerilog. / 随 RTLScout 安装的 Python 硬件描述语言。MorphCore 采用的 PE 流程使用 Verilog/SystemVerilog。 |
| Data and reference / 数据与黄金模型 | [MNIST](https://keras.io/api/datasets/mnist/) · [Python](https://www.python.org/) · [NumPy](https://numpy.org/) | MNIST images, project-trained model, integer quantization and reference comparisons / 数据、项目训练权重、量化和整数对照 |
| Runtime plumbing / 运行环境 | [Ubuntu](https://ubuntu.com/) · [Moby / Docker Engine](https://github.com/moby/moby) · [GNU Make](https://www.gnu.org/software/make/) · [Tcl](https://www.tcl.tk/) · [Node.js](https://nodejs.org/) · [Playwright](https://playwright.dev/) · [Git](https://git-scm.com/) | Containerized and scripted builds, Studio browser integration checks, and revision tracking / 容器、流程脚本、浏览器联调与版本管理 |

Reference material / 参考资料 · [OpenROAD Flow Scripts user guide](https://openroad-flow-scripts.readthedocs.io/en/latest/) · [OpenROAD documentation](https://openroad.readthedocs.io/en/latest/) · [Ibex reference manual](https://ibex-core.readthedocs.io/en/latest/) · [SKY130 layer and design rules](https://skywater-pdk.readthedocs.io/en/main/rules.html) · [RTLScout paper](https://arxiv.org/abs/2606.06530) · [OpenFrame integration](https://github.com/chipfoundry/openframe_user_project) · [SKY130A release manifest](https://chipfoundry.github.io/ciel-releases/sky130/3e0e31dcce8519a7dbb82590346db16d91b7244f/manifest.json).

For pinned revisions, see the [OpenFrame third-party notices](tapeout/openframe/licenses/THIRD_PARTY_NOTICES.md), [`environment.lock`](environment.lock), the [Ibex build notes](experiments/ibex_bringup/README.md), and [SRAM view provenance](physical/soc_sky130hd/evidence/README.md).

**Other tools / 其他工具** · ModelSim ran the OpenFrame digital simulations and TT core SDF replay. The agent sessions used OpenAI services. / OpenFrame 数字仿真和核心 TT SDF 回标使用 ModelSim，Agent 会话使用 OpenAI 服务。

Thank you to the maintainers and contributors of the projects above for openly sharing the tools, hardware designs, and documentation that helped us build and verify MorphCore. / 感谢上述开源项目的维护者和贡献者，把工具、硬件设计和技术资料开放给社区，帮助我们完成了 MorphCore 的设计与验证。
