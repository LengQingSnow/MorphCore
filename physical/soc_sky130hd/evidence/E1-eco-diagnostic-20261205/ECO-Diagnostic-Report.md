# MorphCore SoC E1 增量 ECO 诊断

2026-12-05（UTC+8） · SKY130HD · 起始布局密度 54.25% · 时钟周期 10 ns

## 结论

从第 53 轮清零 ODB 出发，保留全部走线和单元、不换档，只走一次旧 ECO 使用的详细布线入口。该轮完整返回，未出现 `DRT-1010`，连通性通过。全片详细布线器 DRC 从 **0 增至 93**。输出数据库里有 **22 根网的显式平面走线段记录发生变化**，包括两根 SRAM 时钟网。当前入口连无换档对照都无法保持清零，单实例实验暂缓。已保存对照 ODB，供诊断使用。[对照日志](control.log) · [ODB 对比](control-geometry-diff.json) · [93 条违例](control-drc.rpt)

本次只执行了一轮详细布线。单实例换档、批量时序 ECO、完整重布线及任务 B 均未启动。

## 原始归档和工具环境

| 项目 | 核查结果 |
| --- | --- |
| 原始第 53 轮 | TritonRoute DRC 0，原始最终连通性 1。重新加载 ODB，`design_is_routed` 返回 1 |
| 原始数据库 | 89,852 个实例、69,022 个 ODB net，其中 69,020 个有 `dbWire`、69,020 个有 guide |
| SHA-256 | `0c9f87673da0222a0c21506dac493244d022f0ff3174b512e3c771330b5586ee`。原件和重启备份的 ODB 哈希相同，两份归档的清单在实验后均全部通过 |
| 原布线容器 | `morphcore-e1-overnight-20261204` 保留。当前 Docker 显示 `exited`、`paused=false`、重启策略 `no`。前后均为该状态，未恢复、删除或重建 |
| OpenROAD | `-version` 打印 `unknown`。镜像无 Git revision 标签，未取得与可执行文件对应的提交号 |
| 可执行文件指纹 | `0a4cdf08482bab2d99543e8b32b4b142e013becc7f2c1598afb39ba058193f53` |
| 本地 Docker 镜像 ID | `sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9` |

[原始布线日志](../E1-round53-DRC0-20261205/detail-rounds.log) · [原始校验清单](../E1-round53-DRC0-20261205/SHA256SUMS) · [实验后校验](archive-hash-after.log) · [容器状态](runtime-after.log) · [工具指纹](readonly.log)

## 旧 `DRT-1010` 指向什么

旧第 5 轮完成引脚访问和轨道分配，进入 `Start 0th optimization iteration` 后报出 13 条 `Unsupported non-orthogonal wire`，涉及 8 根网。11 条在 `met1`，2 条在 `met2`。该错误表示路由器拿到的线段两个端点的 X 和 Y 都不同。官方消息表将编号定位到 `FlexDR_init.cpp`，本地二进制的精确源代码版本仍待确认。[旧第 5 轮日志](../E1-setup-auto-20261205/round-5/drt.log) · [OpenROAD 消息表](https://openroad.readthedocs.io/en/latest/user/MessagesFinal.html)

从清零 ODB 导出 DEF，检查其 `NETS` 节可解析的 686,090 条显式平面线段，未发现斜线。旧第 5 轮报出的 13 对坐标也没有出现在原 ODB 导出的同网同层线段中。此检查覆盖导出的普通网走线数据，未覆盖 SRAM 宏内部金属、特殊网，以及路由器临时构建的线段。[几何核对](source-segment-audit.json)

| 旧日志样例 | 几何或端点证据 |
| --- | --- |
| `SRAM_CLK_LEAF_2_OUT14303`，`met1`，(336.51, 1162.63) → (347.53, 1162.29) µm | 第一端点落在 bank 11 宏的外框范围内。该网端点表显示它直接接 bank 11 的 `clk` |
| `SRAM_CLK_LEAF_9_OUT14310`，`met1` | 同样直接接 SRAM 的 `clk`，对应 bank 7 |
| `net13290`，`met2`，(693.45, 270.47) → (693.91, 271.49) µm | 最近的 SRAM 外框约 21.09 µm。归档端点为标准单元，涉及缓冲器和多路选择器 |
| `net2417`，`met1` | 报错线段端点离最近 SRAM 外框约 286.99 µm |

距离取错误线段两个端点中离 SRAM 外框较近的一端。它用于描述位置。各条网是否直接连接宏脚需看端点表。[宏坐标、样例及端点](source-geometry.tsv) · [距离与坐标](source-segment-audit.json)

旧第 5 轮的 8 根报错网都未出现在那轮按单元改动生成的 `reroute-net-names.txt` 中。旧驱动还另行收集 SRAM 数据网和补充名单，导入合并后的 guide，再移除收集网的旧走线。因此，原日志牵涉到换档列表之外的路由器处理范围。仅凭现在的证据，还无法把旧报错归到换档、编辑后 ODB、合并 guide 或移除旧线段中的某一项。[旧改布清单](../E1-setup-auto-20261205/round-5/reroute-net-names.txt) · [旧驱动](../E1-setup-auto-20261205/drivers/morph-eco-drt.tcl)

## 无单元修改对照

1. 容器以只读方式挂载第 53 轮归档，加载原 SDC 和典型工艺库。保持信号层 `met1–met5`、时钟层 `met3–met5` 设置。
2. 导出已存 guide 并读回，保留旧入口在初始化详细布线前导入 guide 的步骤。按网比较，前后都是 69,020 根网和 562,177 个 guide 矩形。每根网的记录顺序发生变化，矩形坐标、层和计数均一致。读回时工具还提示，guide 文件本身无法用于寄生估算。
3. 执行 `detailed_route -single_step_dr`，完成 pin access、guide 处理、轨道分配和路由初始化。只调用一次 `drt::step_dr`，日志显示为 `0th optimization iteration`。初始化约 219 秒，该轮约 70 秒。
4. `drt::step_end` 后保存对照 ODB。再次独立加载两份 ODB，连通性均返回 1。比较两个 DEF 的 89,852 条组件记录，记录零变化。普通网的显式平面线段按网、层、端点比较，22 根网的记录有变化。这个比较统计平面线段，未逐一比较过孔和补丁金属。

[实验驱动](drivers/eco-diagnose-control.tcl) · [对照日志](control.log) · [对照状态](control-status.json) · [导出前 guide](control-before.guide) · [读回后 guide](control-after.guide) · [几何对比](control-geometry-diff.json)

| 检查项 | 第 53 轮基准 | 无换档对照 |
| --- | ---: | ---: |
| 全片 TritonRoute DRC | 0 | **93**，全为 Metal Spacing，其中 met1 92、li1 1 |
| `design_is_routed` | 1 | 1 |
| 时钟约束 | 10 ns | 10 ns |
| 中止型错误 | — | 无，详细布线迭代只执行 1 次 |
| 提取后的 Setup WNS | −0.757948 ns | — |
| 提取后的 Setup TNS | −104.481583 ns | — |
| 提取后的 Hold WNS / TNS | +0.128375 ns / 0 ns | — |
| 逻辑等价性 | 本次未重跑 | 未进入候选验收 |

对照已因 DRC 退化淘汰，未为它重提取 RC、出 STA 结论或运行逻辑等价性。日志状态 `verified_step` 只表示这一步执行完成并保存了输出。启动时 Windows 换行曾导致 Python 入口未加载，发生在 OpenROAD 启动前。修正传参后，OpenROAD 的对照运行只有一次。[原始提取后时序](../E1-round53-DRC0-20261205/setup-hold.log) · [对照 DRC](control-drc.rpt)

## 下一步建议

1. 下一次仍从清零原件复制。先验证当前构建能否直接使用 ODB 内已有的 guide，再做一组不经过 guide 文本重新导入的无换档短对照。维持相同线程数、引脚访问、路由配置和单轮上限。对比 22 根网的平面线段以及 met1/li1 的 DRC，借此把 guide 重新读入这一项单独拿出来检查。
2. 如果无换档入口能保持 DRC 0 和连通，再做一个 Ibex 取指或预取相关单元的同功能换档。记录合法化实际移动的实例和受影响网络，验证只有预期的网络进入重布区域。最多跑一轮详细布线，遇到致命错误立即停止。继续保留并检查与 SRAM 时钟网有关的原走线。
3. 单实例通过后再决定是否重放历史第 5 轮方案。该轮报告的重布前 Setup WNS −0.458077 ns、TNS −59.580070 ns 仍是中间估计。最终候选须完成 RC 提取、全片 DRC、连通性、逻辑等价性以及 setup/hold 检查。目标仍是 10 ns、DRC 0、Setup WNS ≥ 0、Setup TNS = 0，Hold 通过。

[旧换档的重布前时序](../E1-setup-auto-20261205/round-5/edit.log#L318) · [OpenROAD 详细布线文档](https://openroad.readthedocs.io/en/latest/main/openroad/drt/README.html)

补充核对 E1 的 `5_1_grt.json`。这份 54.25% 基准的全局布线报告为 Setup WNS **−0.15513 ns**、Setup TNS **−7.53747 ns**。第 53 轮的时序取自已完成详细布线并提取寄生后的报告。[E1 全局布线报告](../closure-screen-20261204/E1/work/logs/sky130hd/morphcore_soc/serial_m_rim_north_eco_10ns/5_1_grt.json)
