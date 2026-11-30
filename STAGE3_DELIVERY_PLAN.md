# OpenROAD 第三阶段 · MorphCore 选拔赛交付计划

目标是为苏州大学「一生一芯」项目选拔赛交付一套可现场演示、可复现的可重构精度矩阵乘加模块，争取第一名。演示依次呈现输入矩阵、硬件输出、软件参考结果和 Sky130HD 版图。技术说明聚焦实际做出的功能、验证方式，以及布线后量出来的改进。

## 现在做到哪里

截至 2026 年 11 月 29 日，原计划的 Phase 3.2 算术 RTL 已经实现，Phase 3.3 的阵列 RTL 已通过现有测试，Phase 3.4 已取得原版后端基线，Phase 3.5 已完成单 PE 的 RTLScout 优化和物理对照。**当前进入优化 PE 的阵列集成与验收。**

| 工作 | 已核对的结果 |
| --- | --- |
| 算术和控制 | 已有 Compute Brick、多周期 PE、36 位 MAC 累加器和 Python 算术参考模型。当前阵列接口支持 INT4、INT8、INT16。 |
| 原版阵列验证 | 现有 2×2、4×4 RTL 均已实现。本次用现有测试台离线复跑，两套均通过，分别交付了 108 和 112 个结果 tile。测试覆盖三种精度、INT4 尾项遮罩、反压和复位。 |
| 原版物理基线 | MAC、2×2 和 4×4 都有后端结果。原版 2×2、4×4 已生成 GDS，10 ns 下的 setup WNS 分别为 −2.389 ns 和 −2.994 ns。 |
| 单 PE 优化 | RTLScout 第 6 轮通过 1,035 项功能检查。单 PE 的原版、第 5 轮、第 6 轮均已跑到 OpenROAD finish。第 6 轮在 10 ns 下 setup 最差裕量 +0.131 ns，标准单元面积从 17,628.20 降到 8,654.55 µm²，减少 50.91%。 |
| 工具 | SiliconCrew 已用于 RTL 和仿真，RTLScout 已用于真实 PE 优化。ORFS-agent 已完成环境冒烟测试，真实 MorphCore 后端调优安排在阵列集成后按需执行。 |

## 接下来的交付顺序

### 1. 优化 PE 接入 2×2，拿到首个可交付版本

- 在独立实验配置里，用第 6 轮 PE 替换 2×2 MAC 使用的 PE。沿用项目现有的顶层接口、三种精度和任务节拍。
- 复用现有 2×2 测试台，逐元素核对矩阵结果，确认反压下输出稳定、任务中途复位行为正确。
- 继续使用 Sky130HD 和 10 ns 约束跑到 finish。记录 setup WNS/TNS、hold 违例数、详细布线 DRC 数、标准单元面积和周期数。若 10 ns 仍未关时序，根据最差路径做一轮有针对性的修复，必要时对照第 5 轮 PE。

### 2. 接入 4×4，准备比赛主展示

- 用通过 2×2 验收的 PE 跑现有 4×4 测试台和完整后端，用阵列顶层的实测结果做答辩图表。
- 准备一条可复现的演示命令。展示输入矩阵、预期输出、RTL 实际输出、逐元素对比和周期数，再打开对应的版图与时序报告。
- 4×4 作为主展示目标，2×2 作为现场可切换的保底版本。

### 3. 冻结设计与答辩材料

- 固定 RTL、测试向量、SDC、工具版本和运行命令。保留仿真输出、GDS/ODB、最终网表、时序和面积报告。
- 按可用工具完成版图检查并如实记录状态，包括详细布线检查、独立 DRC/LVS 和适用的等价性检查。
- 答辩说明集中在计算架构、功能证据、实际版图、面积与时序数据，以及 AI 工具具体帮了哪一步。

## 扩展项

主线验收后，可加入小型量化网络的一层作为应用演示。B0 固定 INT8、B1 独立双精度、完整的 M0–M3 对照矩阵和后端大规模搜索作为扩展实验，按交付进度决定是否做。遇到阵列时序瓶颈时，可以用 ORFS-agent 帮忙探索后端参数，用 OpenROAD 实际结果决定是否采用。

## 证据和复现入口

- [当前功能规格](SPEC.md)
- [2×2 测试台](verification/testbench/tb_morphcore_array_2x2.sv) · [4×4 测试台](verification/testbench/tb_morphcore_array_4x4.sv)
- [2×2 原版 STA](experiments/baseline/logs/sky130hd/morphcore_array_2x2/baseline_10ns/6_report.json) · [4×4 原版 STA](experiments/baseline/logs/sky130hd/morphcore_array_4x4/baseline_10ns/6_report.json)
- [单 PE 布线后对照](experiments/rtl_agent/sky130_pe_finish_20261129_123031/comparison.csv) · [第 6 轮 PE 快照](experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl/eval6.sv)
