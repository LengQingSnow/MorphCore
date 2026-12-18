# Reading the timing reports · 怎么读这份时序报告

[Constraints](../sdc/frame_timing.sdc) · [Pin map](../verilog/dv/pin-map.csv) · [Replay script](../timing/run.sh) · [Summary](../reports/timing/replay-summary.json) · [Bench setup](bringup.md)

## Which path is timed?

Trace a word from an external GPIO to the first register. The model starts with the GPIO receiver in the SKY130 I/O library, follows the routed user-wrapper trace up to the core boundary, and continues over the extracted core net to the receiving gate. The clock travels on GPIO 0 through the corresponding clock route and propagated clock tree. A register-to-register path includes launch and capture clock delay. On outputs, the model ends with the user-wrapper route and an explicit load at the connection to the carrier.

The reset path is separate. The level shifter drives `resetb_l`, followed by the actual routed buffer `u_resetbuf` and the core reset network. The timing script reconstructs that buffer in memory once. The physical wrapper already contains the instance. The [net stitcher](../timing/join_rc.py) checks the mapping of 20 signal ports, adds the external resistance tree to the corresponding core node, and accounts for wrapper coupling as grounded capacitance. Inspect the per-port values when evaluating a different carrier.

| Scene | Core, SRAM and leaf libraries | GPIO receiver library suffix |
| --- | --- | --- |
| TT | 25 °C, 1.80 V | `tt_tt_025C_1v80_3v30` |
| SS | 100 °C, 1.60 V | `ss_ss_100C_1v60_3v00` |
| FF | −40 °C, 1.95 V | `ff_ff_n40C_1v95_5v50` |

The library suffixes describe available characterization points. Use the carrier's operating specification when setting supply voltages. All three scenes use one nominal OpenRCX interconnect extraction. There is no independent fast/slow wire sweep. The SRAM timing uses the original [SRAM22 library](../support/sram22/README.md) with the documented marker-only layout revision. The [custom SRAM clock and reset drivers](../support/morph_leaf_x32/README.md) have project characterization and dedicated receiver-slew checks.

## Reproduce the analysis

Use a Linux environment with a compatible OpenROAD build that reads the supplied ODB and supports `define_scene`, Python 3, Bash and the matching SKY130A files. Start from the project root. Provide an existing parent for the scratch directory and a new final directory name.

```bash
python3 -B verify_release.py
bash timing/run.sh "$PDK_ROOT/sky130A" ../morphcore-sta-review
```

The first command reads the recorded checks and verifies hashes. The second checks the PDK library files against [pdk.sha256](../timing/pdk.sha256), builds a fresh combined SPEF, runs STA at all three corners and writes fresh reports into the new directory. Compare the per-scene WNS, TNS, violating endpoints, electrical checks, parasitic annotations and leaf results with the [recorded reports](../reports/timing/). Changes in the timing tool or PDK require a new comparison.

## 在什么条件下可以使用这个频率

拿一个输入引脚举例。外部数据先经过 GPIO 接收器，再走过用户区外围的连线，最后进入核内寄存器。时钟也要从 GPIO 0 走到寄存器。判断数据能否按时到达，需要把这两条路的延迟一起算进去。复位另外经过电平转换器和一颗实际布在外围的缓冲器。输出端算到用户区交界处，外部接收端用负载表示。

- 用户区的时钟周期见 `sdc/frame_timing.sdc` 中的 `create_clock`。频率用 MHz 表示时，等于 1000 除以周期的纳秒数。
- 数据的输入、输出延迟都按最小 0 ns、最大 2 ns 约束。时钟、数据输入和复位所用驱动模型的输入转换时间按 0.20 ns 设置。每个 GPIO 数据输出和串口发送端附加 0.0375 pF 负载。这个值对应数字交界处，不能据此决定测试板上的外接电容。
- 先在每个角看 Setup 和 Hold 的 WNS，确认最差路径都满足要求，再看 TNS、违例端点、转换时间、电容、时钟和复位检查。Setup 反映数据最晚能否赶到，Hold 反映数据会不会变得太早。降低频率通常能给 Setup 留出时间，Hold、电容和天线问题仍要分别检查。
- 三组分析沿用同一份标称互连提取，改变的是器件库条件。输入接收器和复位电平转换器用了对应的库模型。完整外框的数字仿真另外验证启动和数据交换。带延迟仿真只回标核心 TT SDF，封装、板级和模拟电源行为需要结合实际载板评估。
