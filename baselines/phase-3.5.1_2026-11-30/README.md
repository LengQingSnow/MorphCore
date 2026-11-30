# MorphCore · Phase 3.5.1 冻结基线

冻结日期为 2026 年 11 月 30 日。本目录保存进入 MorphCore SoC 开发前的 RTL、既有验证记录和 Sky130HD 版图。项目 Git 标签为 `phase-3.5.1-20261130`，后续开发从 `soc-development` 分支开始。

## 归档内容

| 位置 | 内容 |
| --- | --- |
| `source/` | 原版 RTL、测试台、Python 黄金模型、SDC、后端配置、运行入口和环境锁定文件 |
| `source/pe-comparison/rtl/` | 单 PE 的原版、第 5 轮和第 6 轮候选。第 6 轮对应 RTLScout 的 `biasbin.sv` |
| `source/rtlscout-benchmark/` | 单 PE 三个版本共用的测试台、描述和评估入口 |
| `verification/recorded/` | 已有仿真、RTLScout 评估记录和阵列回归摘要 |
| `verification/waveforms/` | 已核对层级的原版 4×4 阵列 VCD，使用 gzip 压缩 |
| `physical/original/` | MAC、2×2 和 4×4 原版的综合与最终报告，以及 GDS、ODB、SPEF、DEF、网表和 SDC |
| `physical/pe-comparison/` | 单 PE 的原版、第 5 轮、第 6 轮的 OpenROAD 报告、版图和对照表 |
| `SHA256SUMS` | 归档内容的 SHA-256 清单 |

## 已有记录和当前状态

- 原版 2×2 和 4×4 的现有仿真记录分别显示交付了 108 和 112 个结果 tile，两套均通过。原版 4×4 的 VCD 存在，其他原版用例和优化 PE 的波形未找到可核实的现有文件。
- RTLScout 第 6 轮通过 1,035 项检查。Sky130HD 单 PE 在 10 ns 下的 setup 最差裕量为 +0.130581 ns，TNS 为 0，标准单元面积为 8,654.55 µm²。
- 原版 2×2 和 4×4 都有最终版图。10 ns 下 setup WNS 分别为 −2.38864 ns 和 −2.9944 ns，作为后续阵列时序对照。
- 第 6 轮 RTL 的当前验证范围是 PE 顶层。把它接入阵列后的回归和布线属于下一项工作。
- 本次整理采用已有日志和版图产物。归档时检查了输入快照的哈希、已有报告中的状态和最终文件的完整性。

## 查证入口

- [单 PE 布线数据](physical/pe-comparison/comparison.csv)
- [已有阵列仿真摘要](verification/recorded/original-array-regression.txt)
- [第 6 轮的原始评估摘要](verification/recorded/rtlscout/eval_6/summary.txt)
- [PE 快照来源和哈希](source/pe-comparison/inputs.json)
- [V6.0 方案快照](source/MorphCore-SoC-V6-plan.md)

在 Ubuntu 进入此目录后，运行 `sha256sum -c SHA256SUMS` 可以核查归档。复现实验时，可从 Git 标签取源文件，并使用 `environment.lock` 里的工具版本和归档中的约束。单 PE 的后端运行脚本已保存到 `source/pe-comparison/run-finish.sh`，它会在运行副本中生成日志及工作目录。
