# MorphCore 整片的 100 MHz 物理实现记录

本目录处理完整 `morphcore_soc`。用同一颗 SkyWater 130 nm 高密度标准单元库、同一颗 SRAM22 硬宏和 10 ns 时钟，比较 RTL、宏摆放和布局布线的结果。顶层包括真实 Ibex、总线、片上存储、NPU、UART 和 GPIO。每个 `FLOW_VARIANT` 对应独立的数据库、日志和报告。

## 1. 综合前先核对什么

- `config.mk` 指定 SKY130HD、SRAM 的 LEF、GDS、TT Liberty。LEF 给布局工具尺寸、障碍和引脚，GDS 给出实际几何，Liberty 给 STA 宏的延迟和检查。
- 查 Yosys 的 `synth_stat.txt` 和 OpenROAD 的 `2_4_floorplan_macro.log`。完整设计应保留 13 个 1 KiB SRAM。系统 RAM、权重、激活各四颗，NPU 临时存储一颗。另外的 2048×32 位固件 ROM 用综合逻辑实现，Yosys 读到它时需要把单个待展开存储器的上限设置为 65536 位。
- `constraint.sdc` 对 `clk_i` 定义 10 ns 周期。复位、UART RX 和 GPIO 输入以及数据输出采用 2 ns 最大、0 ns 最小接口延迟。顺序单元、时钟门控、宏输入的真实检查均保留。

## 2. 布局与供电为何要一起看

裸片尺寸为 1720×1920 µm，核心区约 1700×1900 µm。每颗 SRAM 原方向宽 422.88 µm、高 291.64 µm，旋转 90° 后宽 291.64 µm、高 422.88 µm。固定宏前先确定朝向和剩余逻辑区，再按宏的真实 `vdd/vss` 引脚接上标准单元域 `VDD/VSS`。`pdn.tcl` 让电源网络延伸到宏的 met2 接口。

移宏的对照用了完全相同的 `ibex_wb` 门级网表。前一版把宏分布在四行，后一版把 5 颗放下边、5 颗放上边，左边 2 颗、右边 1 颗，给中间的 CPU 和 NPU 腾出一片连续布局区。布局后 setup 最差裕量从 −7.62338 ns 变成 −5.80327 ns，改善 1.82011 ns。两版最差路径的起点仍属于 CPU 取指级，终点都在 `imd_val_q[67]`。引脚具体坐标和扇出可以在 `evidence/<variant>/3_place-setup-paths.json` 复查。

初版电源网的金属已经连通，ODB 却没有给片外层级使用的 `VDD/VSS` 端子。`add_pg_ports.tcl` 给每张网在已有的 met5 金属条上放一个真实端子，之后再运行 `check_power_grid -net VDD` 和 `check_power_grid -net VSS`。原始检查见 `evidence/tt_10ns/power-terminal-smoke.log`。

## 3. 从负裕量找到下一处值得改的地方

`report_checks -format json` 输出路径每个输入脚、输出脚的名称、坐标、到达时间。相邻两行属于同一个实例，就能用到达时间之差读出这一段门弧延迟；两行分属不同实例时，差值给出两脚之间报告的线延迟。先看起点、终点，再看中间每段，就能知道换宏位置和改 RTL 的效果各有多大。

最初的负裕量集中在卷积/池化的地址生成。拆开跨拍计算后，CPU 取指译码链成为主要瓶颈。以四行宏的 `ibex_wb_10ns` 为例，最差路径途经 68 个组合门弧。从起点 Q 按报告时间相减，缓冲器与反相器约 2.8744 ns，其他门弧约 14.1454 ns，脚间直接连线延迟约 0.1203 ns。最长一段两端距离 574 µm。负载电容也会拖慢上游门，影响会出现在门弧那一项。上述是布局估算；路由结束后再用 SPEF 检查。

ORFS-Agent 的 `OptimizationWorkflow.generate_initial_parameters` 从 `sky130hd/ibex` 给出起始参数。这次采用了全局/详细布局单元间距、TNS 修复比例、密度增量、CTS 簇大小/直径及 DPO 开关七项，详情见 `agent-seed.mk` 和 `evidence/orfs-agent-seed.json`。`compare-physical.py` 还调用同一 Agent 的 `_parse_run_metrics` 和 `analyze_metrics` 给已有 CTS/finish 结果排序。ECP 按“周期减去最差 setup 裕量”计算，单位是 ns；仅有 CTS 时用于预估。上述两步用的是仓库的确定性逻辑。RTL 的修改和宏布局选择另有具体报告依据。

## 4. 实际踩到的两个问题

1. 默认详细布局器在宏之间留下 65 处重叠。用同一个失败数据库测试增量 diamond 合法化，移动 90 个单元，最大位移 104.3 µm，之后 `check_placement` 通过。代码在 `detail-place.tcl`。时钟树和时序修复也会插入新单元，所以 `soc-load.tcl` 让 CTS、全局布线后的每一次增强合法化都调用已验证的实现，并再次查重叠。
2. 基础 DRC 规则对单颗宏报告了 15541 个 marker。对照发布方文件确认 LEF、GDS、Liberty、仿真模型均逐字节一致。用能识别 SRAM 核层 81/2 的 efabless MPW 规则重跑同一颗宏，244 个规则类别、0 个 marker。再故意画两处过窄的本地互连，一处位于普通区，一处位于 SRAM 核；规则分别报 1 个 `li.1` 和 1 个 `li.8`。项目保留了两套原始数据库和对照设计，便于分清普通逻辑区与 SRAM 内部的规则。`independent-drc.sh` 的 `sram_exclude=false` 会检查宏内部。全片仍需针对合并后的完整 GDS 单独检查。

## 5. 如何复现与验收

从项目根目录进入 Linux 终端；把 `variant` 换成要看的版本。

```bash
cd /mnt/e/Workspace/OpenROAD/2_MorphCore/physical/soc_sky130hd
variant=serial_m_rim_north_eco_10ns
bash start-stage.sh "$variant" finish
```

这会启动一个有名字的后台 Docker 进程。查看 `evidence/$variant/finish-*.log`，其中 `.start`、`.end`、`.exit` 分别保存开始时间、结束时间及退出码。Make 会从先前已完成阶段接续。阶段性的版图、约束、网表等保存在 `artifacts/results/sky130hd/morphcore_soc/$variant/`。各步单独日志和 JSON 位于并列的 `logs` 目录。

```bash
FLOW_VARIANT="$variant" bash path-profile.sh 3_place 3_place
python3 group_paths.py "evidence/$variant/3_place-setup-paths.json"
python3 compare-physical.py
```

第一行用当前布局估算寄生参数、列出每个路径组最多 500 个不同端点；第二行用发射/捕获寄存器的层次归组；第三行读所有已完成的阶段生成 `evidence/variant-comparison.json`。报告的 `ws` 是带符号的最差裕量。负值表示至少有一条路赶不上规定时间；TNS 把各违例终点的负裕量汇总。不同阶段的结果请读同一列比较。

得到 `6_final.odb/.spef/.sdc/.gds` 后再运行：

```bash
FLOW_VARIANT="$variant" bash check-final.sh
FLOW_VARIANT="$variant" bash independent-drc.sh soc
```

第一个命令读取最终 ODB 和提取的 SPEF，再查 setup/hold、slew、cap、天线和 13 颗 SRAM 的电源。第二个将工艺 DRC 用于最终 GDS。单宏晶体管 LVS 有独立的原始对比、正负对照与参考模型差异说明，见 `sram_lvs/results/verdict.json`。全片 LVS 需要查完整电路的布线和连接，逻辑等价检查还要核对 RTL 与门级逻辑。完成状态以各自的最终报告为准。

原始数据截至 2026-12-03；各版本的设计与阶段指标以 `evidence/variant-comparison.json` 和 `artifacts/logs/` 的实际文件为准。

## 6. 怎么从全局拥塞报告决定移哪一群单元

在 `prefetch_rim_10ns` 第一次全局布线的 `5_1_grt.log`，全片资源占用只有 39.01%，但纵向金属通道溢出 456 单位，其中 met4 有 338、met2 有 111。打开 `evidence/prefetch_rim_10ns/grt-reserve-013-first/congestion.rpt`，一个条目会给出方向、占用、可用通道和坐标。按矩形的下边缘纵坐标归组，热点集中在北侧宏行附近。把保留作余量的 13% 轨道开放给路由器后，实际几何障碍保持，溢出降到 36。重试 88 个消拥塞迭代后仍有，说明剩下的热点值得调整摆放。`analyze-congestion.py` 可对任何一份原始报告做同样的坐标统计。

在 CTS 数据库中统计单元中心的纵坐标，北侧宏行外侧或间隙里挤着 5923 个标准单元，中央有 70743 个，南侧有 6112 个。于是 `prefetch_rim_north_10ns` 只给北侧空白区加布局约束，让全局布局先把逻辑放在中心。进入详细布局时将这 7 个区域设为 soft，保留原有 well tap 并通过合法化。它首次得到完整零溢出的全局路由，使用 27.05% 可用通道，走完 66284 个网。初次 global route 的线长为 5289415 µm。完成增量修复后，`5_1_grt.json` 给出 setup WS −3.25509 ns、TNS −631.684 ns。详细布线和最终提取的指标要看后续阶段文件。

同一份预取 RTL 还有一个算术映射对照。平台通常先用 Yosys `extract_fa` 找加法器，再用 `cells_adders_hd.v` 锁定成硬全加器/半加器。因为最差取指→执行路径在 17×17 乘加逻辑中经过多级全加器与半加器，我们在 `prefetch_rim_abc_10ns` 只清空 `ADDER_MAP_FILE`，让 ABC 重新组合这些逻辑。网表从 56049 个单元变为 66335 个，原来 2239 个库全加器和 3437 个库半加器消失。相同四边宏布局的 setup WS 从 −4.78178 ns 变为 −3.26339 ns。更小的组合延迟需要和增加的面积、布线开销一起比较。

## 7. 一条接近 0 的 setup 裕量，怎样继续查

把 CPU 的 M 扩展算术实现从 Fast 换成 Slow，固件、顶层引脚和时钟都相同。`serial_m_rim_10ns` 与 `prefetch_rim_abc_10ns` 也用了完全相同的周边宏布局和 ABC 映射。Yosys 输出中分别能找到 `gen_multdiv_slow` 与 `gen_multdiv_fast` 的实例。Slow 用更多周期做乘法，它能缩短某一级中需要串行完成的组合逻辑；软件实测的整机周期数与物理时钟频率应分别记录。

在两份 `4_1_cts.json` 中，Fast 的最差 setup 为 −0.834705 ns、TNS −134.915 ns。Slow 为 +0.00083844 ns、TNS 0，且 setup/hold 违例端点均为 0。0.00083844 ns 仅约 0.84 ps。重新打开同一个 Slow 版 ODB、读取 SDC、重新执行 `estimate_parasitics -placement` 后，独立报告得到 setup −0.00589 ns、TNS −0.01530 ns，hold +0.00402 ns、TNS 0。两组数各自保存在 `artifacts/logs/.../4_1_cts.json` 和 `evidence/serial_m_rim_10ns/4_cts-profile.log`。仅几皮秒的余量很容易受寄生估算影响，要以最终布线的 SPEF 再检验一次。

Slow 的详细布局报告还有一个容易误读的例子。查看 `3_detailed_place.rpt` 中 `Startpoint: rst_ni`、终点为 `instr_rdata_alu_id_o[22]` 的路径。报告先从外部输入延迟 2.00 ns 开始，经扇出缓冲与组合逻辑，到终点 `edfxtp_1/D` 时已经是 12.50 ns。下一沿时钟在 10.00 ns，到达截止时间扣去 0.28 ns setup 后为 9.72 ns，最后算出 −2.78 ns。这是一条数据建立检查；判断依据是实际终点 D 脚、参考边沿 CLK 以及 `library setup time` 这一行。仅凭起点名称带 rst 无法判断它是哪种检查。

时钟树虽能消除大量 setup 违例，Slow 初版仍报告 86 个 max-slew 违例。在 `4_cts-slew-cap.rpt` 首行，存储器第 9 组的 clk 上升/下降时间最差为 1.14945 ns，库的允许值为 0.351 ns。`4_cts-macro-clocks.log` 从 ODB 确认若干 `clkbuf_16` 同时带三四颗宏。单颗宏的时钟输入电容就有 0.221811 pF，再加上跨宏布线，驱动负载已经很大。我们先试了 CTS 自带的 `-macro_clustering_size 1`。工具日志中，14 个时钟根负载竟降成了 0 个，STA 返回无穷大，写 SDC 时还崩溃了。这次实验的 ODB、报告和崩溃记录都在 `evidence/serial_m_rim_north_10ns/cts-cluster-singleton-failure/`。

解决办法是在正常建完时钟树、开始修 setup 和 hold 之前，给 13 颗宏的 clk 各放一个 `clkbuf_16`。在 `buffer-macro-clocks.tcl` 中，`insert_buffer -load_pins` 指定所驱动的那一个 clk 输入；坐标来自旋转后的宏边缘。逐网查 ODB，13 条支路各只有一个缓冲器输出与一个宏时钟输入。这个版本还给时序修复设了 setup 0.08 ns、hold 0.04 ns 的目标余量。CTS 的 setup WS 为 +0.0523563 ns、TNS 为 0，完整全局布线后的 setup WS 为 +0.0574829 ns、TNS 为 0。最大电容违规为 0；边沿违规还有 18 条。

## 8. 已满足时序，为什么还要查 SRAM 的电气负载

打开同版的全局布线 `5_global_route.rpt`。剩下 18 条过慢的边沿，13 条都在 SRAM 的 rstb，另 5 条在 din。用 Liberty 查 rstb，输入电容约 0.327 pF。频率达标仍要处理这批边沿，因为库对引脚从低电平过渡到高电平、从高电平过渡到低电平所花的时间也有限制。

`serial_m_rim_north_eco_10ns` 从上一步保存的 CTS 数据库出发。按同一输入 slew 0.10 ns、输出负载约 0.33 pF 查库表，`clkinv_16` 的两个方向输出 slew 均约 0.22 ns。设计要维持原有 reset 极性，便串接两个反相器，让较强的第二级靠近宏脚。对那 5 个过慢的数据脚，用局部 `buf_8` 隔开原来的长线。读 `macro-data-eco.tcl` 可以沿着“确定输入脚 → 从 ODB 取物理坐标 → 插缓冲 → 合法化 → 全局布线”复现。

第一轮 GRT 里这 18 条都消失了，setup WS 提高到 +0.0687628 ns，TNS 为 0。查看新报告又多出 `memory.g_bank[0].u_mem/din[11]` 一条临界边沿。因此在全局路线已确定后再量一遍，针对仍超限的具体接收脚做一次局部缓冲与增量布线。首轮 GRT 的 ODB 压缩备份、散列和报告保存在 `evidence/serial_m_rim_north_eco_10ns/grt-before-final-slew*`。

最后这一脚在 `5_slew_cleanup_0.rpt` 中的允许值是 0.351000 ns，实测的全局布线估计为 0.352748 ns，超出 **1.748 ps**。在宏边缘的 (344.64, 321.38) µm 给它单独插入一颗 `buf_8` 并做增量布线。只需一轮，`5_slew_cleanup_1.rpt` 已无违规，setup WS 保持 +0.0687628 ns、TNS 为 0，setup/hold 违例端点及 max slew/max cap 计数均为 0。整片 GRT 容量报告为 27.59%，水平/垂直/合计溢出分别为 0/0/0；最后一次增量走线总长 5454056 µm。对应的 `5_1_grt.odb` 散列为 `5d9e95373576c97687bd0c8f7483130dc13c8632787e10311f6feafbf03ef0b7`。

详细布线从这份数据库继续。`start-stage.sh serial_m_rim_north_eco_10ns finish-from-grt` 会先记下输入数据库的 SHA256；`soc-load.tcl` 在布线成功返回时把原始结果另存为 `5_detail_before_antenna.odb`，以便天线增量修复出现问题时接着做。详细路线上的真实金属长度和耦合会改变 SPEF 中的寄生参数；100 MHz 的最终时序、功耗和独立 DRC 都应查 `6_final` 对应的报告。

下面两张图都是 OpenROAD GUI 从同一份 GRT 数据库导出的。第一张关掉金属层，打开 Instances 中的 StdCells 和 Macro，可以数到上下各 5 颗、左侧 2 颗、右侧 1 颗 SRAM。北面宏间通道里只有少量物理单元；中央密集的灰色图形是标准单元。第二张再打开 Layers 以及 Nets 的 Power 和 Ground，可以看到横跨宏的供电条带。图像可帮我们找位置，导通情况由 `check_power_grid` 单独检查。

![OpenROAD 全局布线阶段的标准单元和十三颗宏](evidence/serial_m_rim_north_eco_10ns/grt-placement.png)

![同一份数据库的 VDD 和 VSS 金属条带](evidence/serial_m_rim_north_eco_10ns/grt-power-grid.png)

## 9. STA 过线以后，怎样发现电源短接

把上节的 GRT 数据库交给 `check_power_grid -net VDD`，它报告 6 处孤立 met1 和 6 个 VPWR 脚未接，另有 VPWR/VGND 图形相交。13 颗 SRAM 的供电脚此时都连到了正确名字的网。下一步直接看报出的位置：六个新增缓冲器均处在上下翻转的 MX 行，单元本身却是 R0。上下相邻的标准单元行共用电源条带；方向反了，单元的 VPWR 脚便落到 VSS 一侧。先前的 `check_placement` 能检查重叠，这六处只用它检查仍会通过。

在 `align-row-power.tcl` 中先扫整片单元的高度、行范围和方向，只翻转与所在行电源极性不符的单元，保持原左下角坐标。保留每条信号线的接线关系；翻转会移动信号引脚，因此用 `global_route -start_incremental` 和 `-end_incremental` 将该动作纳入增量走线，并重新估算寄生参数。最后遍查 90024 个行内单元，错误为 0；实际 VDD 与 VSS 均返回 `All shapes on net … are connected`。setup WS 为 +0.0687628 ns，setup/hold 违规端点为 0，slew/cap 仍为 0。

真正交给详细布线的 GRT ODB SHA256 为 `a0bcd5b7ff3a4927e3a185321143b11e396d45e46d66fb8c9bac46a723542a5e`。软件读这份 ODB 导出的功能网表与翻转前逐字节一致，SHA256 为 `ee89b6e6b047fe76277dfeeb2f43be5603af85f55c4bcecdc222d6a41e183113`。原始失败、修正副本、正式文件只读复核分别见 `grid-audit-20261203-020609`、`grid-audit-20261203-020908`、`grid-audit-20261203-021331`。其中可查每一颗宏的供电名字、每一处翻转和最终双轨结果。

## 10. 详细布线日志里，怎么算“同一个错误还在”

看 `evidence/serial_m_rim_north_eco_10ns/finish-from-grt-20261203-021251.log`。TritonRoute 先用全局布线的导轨找确切的金属和过孔位置，再反复拆掉相互冲突的段重布。首轮 `Number of violations = 162672`，第 3 轮为 49682，第 5 轮为 30985，第 10 轮为 18898。`Completing 100%` 指一轮搜索走到结尾；该行之后的 `DRT-0199` 给出工具重新统计的完整数。用 `python3 route-progress.py <运行日志>` 可生成逐轮表，包含用时、总线长和过孔数。

如果要分辨“同一片区域一直拥塞”和“同两个对象在同一处一直短接”，只比总数不够。第 5 轮的 `5_route_drc.rpt-5.rpt` 实际写出 15659 条，第 10 轮的 `5_route_drc.rpt-10.rpt` 写出 13441 条。两份文件里的 Short 都恰好只有 10000 条，控制台统计的实际短接更多。因此我们分别保留完整统计与可逐个定位的样本。运行 `python3 compare-route-drc.py <第5轮报告> <第10轮报告>`，按规则、金属层、源对象及四个边界坐标全部匹配。两份样本有 5969 条完全相同，占第 5 轮可见样本的 38.12%；仅在前一份和后一份可见的分别有 9690 和 7472 条。剩下的记录里另有 45 对虽然规则、层和框都一样，涉及对象却变了。Metal Spacing 的条目没有触及截断上限，从 5607 降到 3408，仍在原处的有 1514 条。

再把坐标按 100 µm 切格。重复出现的 5969 条里，有 5547 条聚在四个格子内，覆盖 x=1000–1200 µm、y=500–700 µm。最热格标准单元和物理单元的实际投影面积只有约 22%，对比区域可达 65%。这些热点还要查信号走向。举例，`net14087` 经 6 级缓冲追到数据总线地址寄存器 `fabric.d_addr_o[4]`。另一个样本的报错框中心 (1157.55, 567.27) µm 落在 `_089754_` 的范围内，这个门的 A1、B1 两脚恰是报告的两条短接网。同一对网留下 25 个相互重叠的几何标记；不能把它们直接换算成 25 条独立坏线。完整对照、单元坐标和统计见 `detail-route-5-versus-10.json`、`detail-route-pin-pair-correlation.json` 与 `grt-100um-area.tsv`。
