# 3.11 · 把原版 PE 与 RTLScout 第 6 轮放回同一颗 SoC

2026-12-02。问题是换掉同一颗 MorphCore SoC 里的 PE 后，运行同一个神经网络要多久、占多大面积、耗多少能量。两版均从 UART 输入 MNIST 测试集第 0 张图，运行同一份 Ibex 固件，得出数字 **7**。32 个隐藏层输出和 10 个类别分数逐项通过独立 Python 黄金模型。**实测应用周期相同。eval6 的映射后标准单元面积减少 1.15%，在这次整帧活动下估算能耗增加 5.61%。** [机器可读结果](results/comparison.json)

## 哪些条件相同

实验采用原计划 3.11.1 的分工。SiliconCrew 验证好的控制器与外设、Ibex、DMA、三精度点积入口、INT8 阵列、13 颗 SRAM 硬宏和固件共同组成被测 SoC。只替换阵列和点积入口共用的 `reconfigurable_pe_multicycle` 及其内部 `compute_brick`。原版是第一次 RTLScout 对照中冻结的 `original.sv`，优化版是第 6 轮 `eval6.sv`。全片自身也随 PE 改变重新做一次逻辑映射。去掉这两个模块定义后，两套整片 Verilog 的剩余文本逐字节相同。[原方案第 3.11 节](../../baselines/phase-3.5.1_2026-11-30/source/MorphCore-SoC-V6-plan.md) · [输入哈希](results/inputs.json)

模型、权重、样本协议、CPU 软件、UART 位时序、计时边界和 SDC 完全一致。UART 输入帧为 26,262 B，串口协议补齐到 26,272 B；包含图像、各层权重及协议头。固件 SHA-256 与两份整片输入已记录。原版用 ORFS 单核配额做 synth，eval6 复用正式发布流程的 synth；两版采用同样的 ORFS 流程、Yosys/ABC、TT 25 °C、1.8 V SKY130HD 标准单元库及 SRAM 库。STA 使用 10 ns 时钟，尚未施加走线提取寄生和实际时钟树。[黄金数据](../../models/mnist/frames/int8_0.json) · [寄生条件和时钟](power.tcl)

## 先对一帧数据逐项算账

| 指标 | 原版 PE 全 SoC | eval6 全 SoC |
| --- | ---: | ---: |
| 标准单元数 | 57,864 | 55,516 |
| 标准单元面积（µm²） | 523,290.6272 | 517,283.6160 |
| 标准单元与 13 个宏合计面积（µm²） | 2,126,567.6272 | 2,120,560.6160 |
| 规划 die 面积（mm²） | 3.3024 | 3.3024 |
| 综合映射后 setup 最差裕量 / TNS（ns） | −6.455129 / −2718.104004 | −7.091374 / −3005.461426 |
| 同一 STA 报告的估算 Fmax（MHz） | 60.77 | 58.51 |
| BOOT OK 之后至 INFER OK 的整帧周期 | 14,936,920 | 14,936,920 |
| 两层有用 MAC | 25,408 | 25,408 |
| 按 10 ns 计算的整帧延迟（ms） | 149.3692 | 149.3692 |
| 整帧活动估算功耗（mW） | 33.33353 | 35.20313 |
| 估算单帧能耗（mJ） | 4.97900 | 5.25826 |
| 有效吞吐（GOPS） | 0.000340204 | 0.000340204 |
| 按规划 die 的有效算力密度（GOPS/mm²） | 0.000103017 | 0.000103017 |
| 有效能效（GOPS/W） | 0.0102061 | 0.0096640 |

这几种面积各回答一个问题。两份 `synth_stat.txt` 各有 13×123,329 µm² 硬宏，扣除共同的 1,603,277 µm² 后才得到标准单元面积。规划 die 的 1.72 mm×1.92 mm 则包括宏之间的空间、走线和布局留白。以含宏映射面积为分母时，有效算力密度分别是 0.000159978 和 0.000160431 GOPS/mm²。[原版综合统计](results/original/synth_stat.txt) · [eval6 综合统计](results/eval6/synth_stat.txt)

固件依次做 784×32 和 32×10 两层乘加，共 25,408 个有用 MAC。每次乘加算两次基本运算，故每帧 50,816 ops。整帧从时钟计数 63,282 到 15,000,202（右端开区间），包括串口搬运、CPU 控制、NPU 运算、串口吐出结果。固件内部计数区间要短一些，系统计数差为 14,759,758，单独读到 NPU 忙 247,476 拍、NPU 等存储 25,472 拍、DMA 写入 25,472 B、共享总线有请求等待 11,349,869 拍。这些量可能在同一拍发生，不能相加还原耗时。[原版 UART 日志](results/original/uart.log) · [eval6 全帧日志](results/eval6/frame.log)

令 $N$ 为同一活动窗口的时钟数，周期 $T=10\,\mathrm{ns}$，总功耗 $P$ 取标注活动后的报告。时间为 $NT$，能量为 $PNT$，有效吞吐为 $2\,\mathrm{MAC}/(NT)$。以原版为例，33.33353 mW × 149.3692 ms = 4.97900 mJ。两版的综合 STA 在 10 ns 都有负裕量，所以表内以名义 100 MHz 换算的毫秒、功耗、吞吐与能量属于同一假设点。实际芯片能用的频率要看最终布局布线的时序。这里只做一次原版全片综合，最终版物理流程另有记录。

## 为什么同样的程序会得出不同的功耗

Verilator 在两版相同的时刻开始和停止 SAIF，记录每根 RTL 信号的 0/1 时长及翻转数。随后用 Yosys 网表的位连接号，把能按层级、名称和位号确定的信号映射到实际库单元引脚。同一物理连接若有相互矛盾的观测就跳过。OpenSTA 从这些引脚向未直接测得的逻辑传播活动，并结合转移时间、负载和 Liberty 功耗表估算全片功耗。[连接匹配算法](map_activity.py) · [eval6 全帧匹配统计](results/eval6/frame-map.json)

查看 `frame-sta.log` 时，首个 Total 是工具默认活动；SAIF 注入后最后一个 Total 才对应这一帧。两版分别直接标注 39,463/208,018 个引脚（18.97%）与 42,716/201,174（21.23%）。寄存器占两份报告的主要部分，顺序单元功耗从 25.9682 升到 27.7958 mW，与其库面积从 187,243.33 升到 198,143.79 µm² 的方向一致。整帧两版宏组估算均为 3.96886 mW。这里没有逐一改变寄存器来测因果，直接标注覆盖率也有所不同。结论限于对应的功耗估算条件。[原版 STA 与功耗](results/original/frame-sta.log) · [eval6 STA 与功耗](results/eval6/frame-sta.log)

## 阵列为什么没有跑满

首次推理 GEMM 是一行图像乘四列权重、每列长度 784，共 3,136 个有用 MAC。抓取 busy 由高到低这 30,402 拍后，16 个 PE 的 `pe_out_valid` 各高了 784 拍。结合每个结果仅脉冲一拍的 PE 接口，可数出共发出 12,544 个乘积，其中 25% 对应真实输出，其余来自补齐的阵列行。整帧累计 101,888 个物理乘积，有用比例 24.94%，末层 10 列还要补齐尾部。[首次 GEMM 活动](results/eval6/gemm-map.json) · [整帧活动](results/eval6/frame-map.json)

若问题改为“连续供数时 16 个 PE 的全部计算机会用了多少”，还要把空闲时间算进去。INT8 多周期 PE 每两拍最多接受一项。首次 GEMM 只占 `3136/(30402×16/2) = 1.289%` 的理论机会。再把串口与 CPU 等待纳入整帧边界，有效占比是 0.02126%。首次 GEMM 窗口估算为 33.62534 → 35.53478 mW，功耗、有效利用率都应注明取样区间。若要缩短真实演示时间，首先可量化重复传权重花了多少周期，以及让权重常驻能节省多少；这种系统级改动留作单独实验。

## 怎样复现

只想复核数据，可运行下面最后一条命令。要在后续项目版本重放这组历史实验，使用 `restore` 解压受 SHA-256 保护的两份整片 RTL、综合映射网表、SDC 和仿真主程序。8 个历史文件已实际解压并校验过，总压缩大小约 2.4 MiB。[冻结清单](frozen/sha256.json)

```bash
cd /mnt/e/Workspace/OpenROAD/2_MorphCore/experiments/soc_ab
export SOC_AB_WORK="$HOME/projects/morphcore-soc-ab-replay"
bash run.sh restore
bash run.sh sim original
bash run.sh sim eval6
bash run.sh frame original
bash run.sh frame eval6
bash power.sh original gemm
bash power.sh original frame
bash power.sh eval6 gemm
bash power.sh eval6 frame
python3 -B summarize.py
```

若要从工程源文件重建原版的综合，先比对 `results/inputs.json` 中的发布哈希，换一个 `SOC_AB_WORK`，依次运行 `bash run.sh prepare` 和 `bash run.sh synth original`，并使用冻结的 ORFS 参数。上面的重放命令直接采用已验证的两份综合网表。

CPU 执行每一帧时，测试主机在真实 UART 波形上发数据并收回结果。监视器只旁听 `npu.job_busy`，以便在相同任务的起止处记录活动。原始 SAIF、映射统计、OpenSTA 报告、串口日志以及两版汇总均保存在 `results/`。C 外设驱动与 NPU 驱动均引用 `../include/morphcore_map.h`，MMIO 基址由共享地址表生成。[活动记录方法](trace_main.py) · [逐项对照脚本](summarize.py)
