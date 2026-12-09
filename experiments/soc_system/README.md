# 教学实验 · 从 C 程序到整机 UART 推理

## 1. 先看一张图

```mermaid
flowchart LR
  PC[电脑上的 Studio 或串口测试程序] <-->|8N1 串口| UART
  CPU[Ibex RV32IMC] <-->|取指与数据| BUS[32 位共享总线]
  BUS <--> UART
  BUS <--> BOOT[16 KiB 地址窗口内的固件 ROM]
  BUS <--> SYS[4 KiB 系统 SRAM]
  BUS <--> DMA[DMA 控制寄存器与总线主端口]
  BUS <--> NPU[NPU 寄存器与精度点积扩展]
  DMA --> MEM[激活与权重 SRAM 各 4 KiB]
  MEM --> ARRAY[4×4 主阵列]
  NPU --> ARRAY
  ARRAY --> SCRATCH[1 KiB NPU 暂存 SRAM]
  SCRATCH --> BUS
```

上位机通过 RX 输入字节，再通过 TX 收到结果。程序指令存放在 ROM。Ibex 跑 C 驱动，请求 DMA 搬运一块权重，写 START，最后读 SRAM。仿真器用串行波形和 CPU 交换数据，因此这条路径能一起检查 UART、驱动、地址译码、真实算术和结果读回。

## 2. 运行一次，找到真实证据

在 Ubuntu 终端执行。首次构建需要项目已有的 Docker 镜像 morphcore-ibex:3.8.1 和锁定版本的 Ibex checkout。

```bash
cd /mnt/e/Workspace/OpenROAD/2_MorphCore
python3 experiments/soc_system/gen_map.py --check
bash experiments/soc_system/run.sh boot
cat experiments/soc_system/results/boot/uart.log
bash experiments/soc_system/run.sh infer "$PWD/models/mnist/frames/int8_0.bin" "$PWD/experiments/soc_system/results/int8_0"
python3 experiments/soc_system/check_inference.py int8_0
```

第一条检查 RTL、固件、链接脚本的地址是否一致。boot 会重新编译当前源码并复位整机。infer 重用编译好的仿真器，第二个参数指定串口输入，第三个参数指定通信用的输出目录。改过 RTL、固件或测试驱动后，应先执行 build 或 boot 重建。对于推理结果，最后一条命令读取 uart.log，并将其中 32 个中间数和 10 个得分按有符号整数与 Python 黄金输出逐项比对，也检查输入帧 SHA256 和结束条件。仅看到程序打印 INFER OK 还不足以证明计算正确。

要重放全部固定样本，在上述目录运行。已有日志可以直接交给最后一条命令复核。

```bash
for mode in int4 int8 int16 mixed; do
  for i in 0 1 2; do
    id="${mode}_${i}"
    bash experiments/soc_system/run.sh infer "$PWD/models/mnist/frames/$id.bin" "$PWD/experiments/soc_system/results/$id" || break 2
  done
done
python3 experiments/soc_system/check_inference.py --json experiments/soc_system/results/inference.json
```

## 3. 由编译器生成 CPU 真正会取出的指令

`compile.sh` 调用 RISC-V GCC，指定 RV32IMC、Zicsr 和 ILP32 ABI。链接脚本把中断向量、复位入口和程序放进 ROM，将可写数据与栈放进 4 KiB 系统 SRAM。启动汇编建立栈、初始化数据，然后调用 main。GCC 链接出的 ELF 保留符号表，objcopy 导出字节，生成脚本每四字节构成一个小端 ROM 字。顶层通过 Ibex 指令总线读这份固件。

固件首先读 GPIO（测试夹具送入 0x3c），再按字节、半字写内存并读回整字；然后检查六个非法读和一条刻意插入的非法指令。出现 `Illegal instruction ... 0xffffffff` 后，机器中断处理函数读取 mcause 和 mepc，跳过这条特意固定为 4 字节的指令。后面仍能看到 GEMM 和 BOOT OK，就能核对程序确实恢复执行。另一个总线实验专门验证取指、读、写三种访问异常。

## 4. 用十个数理解 CPU、DMA 和 NPU 的分工

启动测试使用有负数的矩阵 A（2×3）与 B（3×5）。原始数据在 `firmware/apps/main.c` 的 av、bv 中。第一项是 1×1 + (−2)×(−1) + 3×2 = 9。CPU 把输入放入 staging，DMA 依照源地址、目的地址和字数搬到激活/权重 SRAM。CPU 配置 M=2、N=5、K=3，写 START，再自己完成 0 至 15 求和并等待完成。NPU 写回输出，CPU 用有符号字节读取。实际 UART 内容为：

```text
GEMM 00000009 00000005 00000004 00000007 0000000c 00000003 fffffffe 00000023 fffffff6 ffffffe8
BOOT OK
```

按十进制是第一行 [9, 5, 4, 7, 12]，第二行 [3, −2, 35, −10, −24]。输出有 10 项，每项需要 3 次乘加，因此功能检查预期 30 个有效 MAC。Busy 时重复 START、注入错误后恢复与计数器逐项含义见 [NPU 接口教学](../soc_peripherals/README_npu.md)。

## 5. 解读手写数字的输出

模型使用 784→32→10 的两层整数全连接网络。由于 4 KiB 权重 SRAM 装不下整网，PC 按约定顺序流入数据。固件收到 32 字节再给下一次传输信用，块间可以等 CPU 处理与 DMA。INT8 的两层都能走 4×4 阵列，每四个输出一组。Mixed 第一层用主阵列，第二层将四个 INT4 数打包给点积扩展。全 INT4 和全 INT16 当前通过点积扩展计算。各模式有不同的数据包装和调度开销。

实际 INT8 样本 0 的 SCORES 行为 `fffffdcc ffffecff 00000313 00000aa0 ffffe14a fffff5b3 ffffcf87 00001b56 fffff707 000001d0`。第一个值是 −564，第八个值 0x1b56 是 6998，也是十项里的最大值。类别编号从 0 开始，因此程序发回 CLASS 00000007。样本选取、训练集和全部准确率参考 [整数模型](../../models/mnist/README.md)，可交互界面参考 [Studio](../../studio/README.md)。

## 6. 周期、利用率和功耗各自怎样读

UART 的 METRICS 六项依次是推理窗口总周期、命令引擎忙周期、命令引擎等存储的周期、完成的 GEMM 有效 MAC 数、DMA 有效写入字节、系统总线有请求等待授权的周期。这些计数可能同时增长。多个主机同一拍等待，总线等待计数只加一。点积扩展内部的运算不增加主阵列 GEMM MAC 计数。用原始隐藏/输出维度计算的两层总数学 MAC 数是 784×32 + 32×10 = 25,408。

按目标频率换算单次时间的公式为 $t=C/f$。在整机 STA 确认前，100 MHz 是折算假设。以 $U=N_{MAC}/(16C)$ 表示每拍主阵列 16 个位置的有效使用比例时，需写清 C 取推理总窗口还是主阵列忙窗口，以及 N 是否只包含 GEMM。对于只有点积扩展工作的模式，GEMM 计数 0，不能用它代表全芯片算力为零。RTL 仿真运行的电脑墙钟、从复位直到串口打印结束的周期、固件读取的推理窗口应单列。

若用 STA 功耗乘以推理时间估算焦耳，还需列明功耗来自哪个版本、活动窗口、PVT 及 SRAM 是否计入。只有延迟和 MAC 时先记录它们，待取得可对应的功耗再换算。

## 7. 从仿真切换到物理实现

```bash
bash experiments/soc_system/build-rtl.sh
cat experiments/soc_system/generated/sha256.json
```

这会重新构建固件并用 sv2v 导出顶层 morphcore_soc。仿真读取 SRAM 的行为模型，物理流程使用同名的 LEF、Liberty、GDS 等硬宏视图。12 颗分别组成系统、激活、权重 SRAM，另有一颗属于 NPU，综合后应找到 13 颗。若把硬宏换成触发器，面积、时序和供电分析就会改变。实际物理配置见 `physical/soc_sky130hd/config.mk`，各阶段状态见 [工程记录](../../docs/stage3/PROGRESS.md)。
