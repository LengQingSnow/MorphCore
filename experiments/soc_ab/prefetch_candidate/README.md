# 3.12 · Ibex 预取地址如何挪动加法，同时保持每拍接口一致

2026-12-03。基线是本项目冻结的 Ibex 提交 `a99f3d294090e3b975d66d7a1c4c0e9b13c754e8`。在 `ibex_wb_10ns` 的 floorplan STA 中，一条 setup 路径从 `instr_rdata_alu_id_o[23]/Q` 出发，到 `prefetch_buffer_i.fetch_addr_q[31]/D` 结束。第 327 行的数据到达为 12.59 ns，第 335 行的要求为 9.74 ns，setup 裕量 −2.85 ns。这个候选针对地址计算的末段。[基线路径](../../../physical/soc_sky130hd/artifacts/reports/sky130hd/morphcore_soc/ibex_wb_10ns/2_floorplan_final.rpt)

## 原版在一个时钟周期内做什么

一次新取指或分支到来时，预取器更新下一次要访问的地址。先选基址。发生分支时用 `addr_i`；顺序取指时用旧取指地址对齐到 4 字节的值。是否加四由 `valid_new_req && !valid_req_q` 决定。当新请求与分支同拍，这是两个同时生效的条件。总线上本次展示分支目标，硬件还要记住之后该取哪一个字。另一个寄存器 `stored_addr_q` 专门负责在总线未 grant 时保持已经发出的地址。

令 $B$ 为本拍选中的基址，$I$ 为是否加四的 1 位标志。原版在使能时把 $(B+4I)\bmod 2^{32}$ 写入寄存器。指令译码产生的较晚信号因此会穿过基址或增量选择，再经过进位网络，才能到达寄存器 D 脚。

## 候选在哪一拍算出同一个结果

候选在原更新边沿同时寄存 $B$ 和 $I$。边沿后立即用这两个寄存器的输出组合出同一个 $B+4I$。下一个消费者仍在原来那一拍拿到完整地址。地址低两位直通，将 bit 2…31 分成五组六位。对于每组，只有 $I=1$ 且本组以下、从 bit 2 起的所有位都为 1 时，才向本组加一。第一个组的进位直接取 $I$。bit 31 的进位溢出自然丢弃，实现 32 位回绕。分别保存基址和进位会多引入一个状态位。

若这一拍没有地址更新，两份状态都保持。若更新，候选重构的逻辑地址等于原寄存器写入值，因此相同的分支、grant 和 FIFO 状态会在相同周期触发请求。ResetAll=1 时两个候选寄存器一起清零；ResetAll=0 时与原版一样，由启动分支建立地址状态。原先用于保持未获授权请求的 `stored_addr_q`、取消分支前请求的逻辑和 FIFO 均沿用上游实现。[源文件](ibex_prefetch_buffer.sv) · [逐行差异](candidate.diff)

## 怎样证明没有偷走一拍

证明用的是完整的 Ibex 预取模块和原始 `ibex_fetch_fifo.sv`。两边共用所有输入，所有输出都接入同一个顶层。sv2v 先转换 SystemVerilog，EQY 分区后以 Yosys SAT 策略进行时序归纳。策略深度参数取 12，日志中的 PASS 表示归纳证明成立。ResetAll=0 与 1 分别证明。独立的定向与随机 Icarus 检查对每个配置在 16,395 个采样点比较了全部 101 个输出位，包含边沿前后、停顿、未获 grant 的请求、跳转、复位及地址回绕。

| 对照 | ResetAll=0 | ResetAll=1 |
| --- | --- | --- |
| 原版 对 正常候选 | EQY PASS | EQY PASS |
| 原版 对 故意在分支时忽略增量的版本 | EQY FAIL，fetch_addr_q 分区 | EQY FAIL，fetch_addr_q 分区 |
| 同拍分支+发请求，次拍检查总线地址 | 原版与候选均 0，负控为 0xfffffffc | 原版与候选均 0，负控为 0xfffffffc |

这个错误容易用一笔取指看懂。输入目标 `0xfffffffe` 的低两位是 2，当拍总线给出对齐地址 `0xfffffffc`。这次已经发出一个新请求，逻辑地址应加 4 回绕到 `0x00000002`，下拍总线给出对齐地址 0。若分支时漏记增量，就会错误地再访问 `0xfffffffc`。[真实反例](results/simulation-0.log) · [ResetAll=0 的归纳证明](results/candidate-0.log) · [ResetAll=1 的归纳证明](results/candidate-1.log) · [负控原始日志](results/negative-1.log)

## 怎样复现和决定取舍

从 WSL 进入本目录运行 `bash prove.sh` 和 `bash sim.sh`。这会核对冻结提交，从原始文件生成候选并分别证明两个 ResetAll 配置。单独复核某一配置时可运行 `bash prove.sh 0` 或 `bash prove.sh 1`。源哈希和四份 EQY 日志保存在 `results/`。上游仓库以只读形式传入工具。

功能通过后，应在同一 SoC、同一后端阶段检查新的最坏路径。优先同时查看三处：译码到新基址寄存器、基址寄存器到下一次地址、基址寄存器到 CPU 取指总线入口。这个改动把部分加法搬到寄存器输出侧，后两处的组合延迟可能增加。整片 PPA 与是否采用由相同检查点的 STA 给出。
