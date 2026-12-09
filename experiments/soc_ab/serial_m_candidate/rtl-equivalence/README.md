# 3.12.3 · 从冻结 RTL 到 Sky130 触发器的等价检查

本目录对应 `serial_m_rim_north_10ns`。冻结输入是 `experiments/soc_ab/serial_m_candidate/generated/morphcore_soc.v`，SHA-256 为 `ed187047daf34701099e1d033d683a9f09d7ba119608857de77bd4454e599ef5`。物理版本的起点是 `physical/soc_sky130hd/artifacts/results/sky130hd/morphcore_soc/serial_m_rim_north_10ns/1_synth.rtlil`，SHA-256 为 `6c77b92357d61827cd42b3553df56fc0ce1fecc12803fc5644b35f62cae41f9b`。两个 SRAM 实例代表同一宏时，引脚接入比较，宏内部采用同一黑盒模型。

## 从什么地方开始看

先看 [冻结源码和物理前端校验](results/frontend-identity.log) 与 [参考快照逐字节比对](results/exact-anchor.log)。两次从冻结 Verilog 生成的 canonical RTLIL 逐字节相同。重放的是 `physical/soc_sky130hd/evidence/serial_m_rim_north_10ns/synthesis-audit-20261203-014342` 中同一套综合脚本。重放时多保存一份 FSM 编码表，并在映射 Sky130 触发器之前复印一次工具内存里的设计。第一次 ABC 的输入 BLIF、两次 ABC 之间的 `reference.v` 及最后的 `mapped.v` 均与交给物理流程的参考文件相同。ABC 会把运行时间写入输出 BLIF 首行，所以比较这个文件时只去除首行时间戳。这个步骤回答“验证的是哪份设计”。逻辑是否正确要看下面两组独立检查。

### FSM 的状态换了编号，接口会不会跟着变

打开 [FSM 编码检查](results/fsm.log) 及 [编码原表](results/recoding.txt)。从物理综合输入按原顺序进行 `proc`、展平、简化和 FSM 提取，在 `fsm_recode` 前后分别读取真实的 `$fsm` 单元。检查时逐一核对 32 个控制器的时钟、复位、控制输入/输出接线、复位状态、147 个状态码和 483 条转换条目。对同一个当前状态、同一组控制输入，每个表项都指向对应的下一状态和控制输出。Ibex 写回类型寄存器的抽象初态在两边都没有规定。

再看 [不同编码实际门逻辑的逐项检查](results/fsm-gates.log)。把提取出的各张表分别映射成原编码和 one-hot 寄存器与组合逻辑，用独立的 Python 解释同一张表。每种编码核对了 4,642,239 组能唯一确定次态和输出的“当前状态 × 控制输入”，逐位检查次态和每个有效输出。另有 769 组抽象输入出现重叠表项或缺少唯一定义。例子是 Ibex 串行乘除控制器状态 0，在人为把控制输入独立设置为十进制 570 时，表内有两条记录同时匹配且次态不同。要说清这种情况在芯片上能否发生，必须保留产生这些输入的原电路。这里的数字没有包含这 769 组。下面的整片检查保留真实信号生成逻辑，补上了这项限制。表格式的位序与[上游 FsmData 的序列化定义](https://github.com/YosysHQ/yosys/blob/main/passes/fsm/fsmdata.h)一致。

### 回到整片，验证 FSM 抽取到实际门电路的转换

读 [整片 FSM 比较](results/whole-fsm.log) 和 [合法状态与负例](results/fsm-invariant.log)。同一份物理综合输入在 `fsm_detect` 之前和 `fsm_map` 之后各留一份快照。两端都有 761 个多位存储实例，其中 729 个名字、类型和参数相同，32 个状态寄存器改变了编码。给两边同一个合法状态序号，分别译成它们的实际编码，把两边的 next-state 用各自的码表译回状态编号。除此之外，保留每一条组合连线，比较普通寄存器输入与控制、13 颗硬 SRAM 及 3 个推断存储阵列的引脚，以及顶层输出。这样 Ibex 自己的译码逻辑也参与检查。端点数为 10,852 个输入位和 12,067 个输出位，ABC 用 28.11 秒返回等价。二值比较对综合中的显式 X 使用相同的 `setundef -zero` 语义。Ibex 写回类型具有未指定的抽象初态，两边从对应的合法当前状态开始比较。

额外检查对每个 FSM 的 next-state 加一条约束，要求至少匹配一个合法码。32 项全部通过。因此在本比较的合法状态关系内，从这一拍推到下一拍仍然成立。负例把第一个 FSM 的条件改成“必须同时匹配两个不同状态”，工具立即指出输出 `valid0` 不等价。

### 两条不同的算术映射最后是否产生相同的结果

一边取刚核验过 FSM 的设计，在相同 Yosys 下执行 `synth -top morphcore_soc -nofsm -noabc`，用工具默认的算术映射生成参考；另一边取发布 ORFS 实际使用 Kogge–Stone 附加映射和第一次 ABC 后的全片网表。两端各有 8,499 与 8,381 个单比特存储单元。按可见信号把 8,448 个源状态直接对应到目标 FF，允许多个源 FF 对应同一目标 FF；另有 6 位对应常数 0，45 个不同阵列位置的 PE 控制位对应其他 PE 的同类控制位。每一项常量和重复状态关系都是待证明的次态和保持条件。将对应状态同值，给外部输入和 SRAM 返回值任意布尔组合，比较全部顶层输出、13 个 SRAM 的输入、有效时钟、边沿次态和异步保持行为，结果见 [全片算术和逻辑映射 CEC](results/fine-cec.log)。8,808 个输入位、26,124 个输出位，ABC 返回等价，用时 39.48 秒。

合并状态的一个直观例子：在两个 PE 内各有一个同步控制 FF。如果当前相同，而且 MCU 无论如何访问、阵列无论接收什么有效输入，这两个 FF 的下一个值也相同，那么保留一个 FF 可以同时供给两处。本检验逐项比较了这一关系，同时检查了复位或停钟时的保持行为。中间的 [状态清点](results/prefix-full-inventory.log) 便于定位别名，单凭这张清单不能推出等价。

### 启动 ROM 的 4,096 个地址是否仍读出原程序

[BOOT ROM 逐地址比对](results/boot-rom.log) 直接读取冻结 Verilog 中的 1,066 个显式数据字，其余地址按源码中的 default 返回零。在实际首次 ABC 后的整片网表里，沿输出的 32 个存储单元向前追溯 6,671 个组合门，把地址 `addr[13:2]` 的 4,096 个取值全部带入。全部 131,072 个数据位一致。额外核实了寄存器的时钟、读使能及同步清零优先级，`dreq[0]=0` 时现有输出字保持。

### 8,381 个时序单元如何逐个验证

[触发器与锁存器映射结果](results/dff.log) 对应第一次 ABC 之后到 `reference.v` 的真实两个设计。先按实例名把 8,381 个存储单元全部配对。对综合器一侧，按每种 Yosys 单元的时钟极性、同步或异步复位、使能与复位优先级计算行为。对工艺库一侧，直接读取这次用到的 1.80 V、25 °C Liberty 中的 `clocked_on`、`next_state`、`clear`、`preset` 或锁存器的 `enable`。这里保留每个门原来的实际接线。一些输入条件已被综合器挪到 D 端的逻辑里，单看触发器型号会漏掉这类错误。

然后给两个设计的每一对 Q 同一个任意值，比较有效时钟、有效边沿应写入的值，以及两个边沿之间的行为。这样，异步复位、负沿 FF、透明锁存器和附加的使能逻辑都实际参与比较。13 个 SRAM 在两个设计中按同一实例的引脚向外展开。宏返回值可任意变化，送入宏的引脚也参加比较。全片共 8,808 个输入位、25,776 个待比输出位，ABC CEC 返回等价，差异输出为 0。

### 报告的结论应该写多大

已独立验证 FSM 抽取、重编码及重新生成门逻辑，跨两套算术/门映射的整片逐拍关系，以及实际 Sky130 时序单元映射。冻结 Verilog 里的启动程序另有逐地址的全覆盖检查。48 个 ISA 测试和 12 帧固件推理的记录另见本目录上一级，它们回答软件工作负载是否正常。全片参考仍使用同一版本 Yosys 来解释 Verilog、处理进程并生成通用布尔逻辑。对“Yosys 自己有没有把两条路径共用的语言特性或优化错误地理解为同一件事”，本次全片 CEC 无法给出独立判定。BOOT ROM 的逐位检查、ISA 测试与整帧测试分别补充了不同的覆盖。两次 ABC 自身及后续物理网表等价的证据归档在物理项目下。

## 在 WSL 复现

从本目录运行以下命令。重放和 CEC 分步单核执行，容器内存上限 850–900 MiB。临时文件默认存放在 `~/projects/morphcore-ibex/soc-timing/serial_m/front-proof`，可用 `MORPH_LEC_WORK` 指定独立目录。请保留冻结项目挂载和本机同一镜像。

```bash
bash anchored-replay.sh
bash stage.sh fsm
bash stage.sh fsm-gates
bash stage.sh dff
bash native-capture.sh
bash whole-fsm.sh
bash check-valid.sh
bash prefix-inventory.sh
bash prefix-optimizations.sh
bash fine-cec.sh
bash check-rom.sh
```
从 native-capture 起的步骤使用从同一镜像提取的 Yosys 0.68+post 和 ABC，可在 Docker API 忙时在 WSL 原生执行。脚本固定一个可用核心，使用用户级 cgroup 将实际内存封顶 850 MiB，并在运行测试工具前核查进程转储标志为 0。
可供项目笔记或 CI 读取的数字在 [结构化结果](results/proof-summary.json)。
