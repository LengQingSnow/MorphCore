# **MorphCore SoC：第三阶段完整项目规划**

**项目名称：基于 AI Agent 辅助设计的 RISC-V 异构三精度神经网络处理器**

英文名称：*MorphCore — A RISC-V SoC with a Precision-Reconfigurable Neural Processing Unit*

版本：Stage III · V6.0

这一次，我们不再将 MorphCore 定位为单纯的 MAC 阵列，而是设计一颗具备程序执行能力、神经网络计算能力、存储管理能力和外设控制能力的异构 AI SoC。

考虑到你目前仅用一天就完成了三精度单 MAC、4×4 阵列仿真和初步优化，我们可以适当提高项目难度。但仍然保持第三阶段的核心原则：**以学习完整芯片设计和完成工程交付为主，不进行大量重复的科研对照实验。**

# **一、最终芯片架构**

CATMACHINE LAB / PROJECT 001

# **MorphCore SoC**

拟议的 SoC 目标架构。图中为 8×8 扩展形态，实际先用已经验证的 4×4 阵列集成。

这颗 SoC 由六个主要子系统组成。

| 子系统                  | 功能              | 实现方式        |
| -------------------- | --------------- | ----------- |
| RISC-V CPU           | 执行 C 程序，管理整个系统  | 集成开源 CPU IP |
| MorphCore NPU        | 神经网络核心计算        | 自主 RTL 设计   |
| Memory Subsystem     | 程序、权重、特征图存储     | SRAM、ROM、缓存 |
| Interconnect         | CPU、NPU、存储和外设通信 | 自主集成与总线适配   |
| DMA                  | 数据块自动搬运         | 自主设计        |
| Peripheral Subsystem | 外部通信、计时、中断      | 简化外设设计      |

其中 **MorphCore NPU 是我们自主设计的核心知识产权模块**，RISC-V 是用于构建完整系统的控制处理器，不需要从零重新设计 CPU。

# **二、最终设计规格**

我建议先确定一套必须实现的正式规格，再设定可以逐步提高的性能目标。不要一开始就同时改变阵列规模、频率、存储容量和系统架构。

| 参数         | SoC 正式目标                 | 性能冲刺目标          |
| ---------- | ------------------------ | --------------- |
| 制造工艺       | SKY130HD 130 nm          | SKY130HD        |
| CPU        | Ibex RV32IMC             | Ibex RV32IMC    |
| CPU 数量     | 单核                       | 单核              |
| NPU 阵列     | 4×4 PE                   | 8×8 PE          |
| 工作频率       | 100 MHz                  | 200 MHz         |
| 计算精度       | INT4/8/16                | INT4/8/16       |
| INT4 峰值算力  | 12.8 GOPS                | 102.4 GOPS      |
| INT8 峰值算力  | 3.2 GOPS                 | 25.6 GOPS       |
| INT16 峰值算力 | 0.8 GOPS                 | 6.4 GOPS        |
| 累加器        | 评估 48 bit                | 48 bit          |
| 片上可读写存储    | 8 KiB                    | 16–32 KiB       |
| 计算算子       | GEMM、Bias、ReLU、量化、Argmax | 增加 Conv、Pooling |
| 数据搬运       | DMA                      | 双缓冲 DMA         |
| 总线         | 32-bit 简化总线              | 可扩展标准总线         |
| 外设         | UART、Timer、GPIO          | 增加 SPI          |
| 软件         | Bare-metal C、Python SDK  | 多模型部署工具         |
| AI 应用      | MNIST                    | MNIST、小型 CNN    |

INT16 算力暂时按照每个 PE 四周期完成一次 MAC 估算；你已经实现的 INT16 单 MAC 如果采用了不同的流水线结构，则需要按实际启动间隔重新计算。频率和存储容量也都是设计目标，不是实测值。

## **2.1 为什么选择 Ibex 作为 CPU？**

| 特性            | PicoRV32 | Ibex   | CV32E40P    |
| ------------- | -------- | ------ | ----------- |
| CPU 类型        | 面积优化型    | 嵌入式处理器 | 嵌入式 DSP 处理器 |
| RTL 集成难度      | 低        | 中      | 中高          |
| 流水线           | 多周期执行    | 2～3 级  | 4 级         |
| OpenROAD 学习价值 | 较高       | 很高     | 很高          |
| 本项目适配性        | 备选       | **首选** | 后续考虑        |

选择 Ibex 有一个非常重要的原因：**OpenROAD-flow-scripts 官方就提供了 Ibex 在 SKY130HD 下的 RTL-to-GDS 教程。** 我们可以直接利用官方案例检查工具链对 CPU 的支持，再开展自主 SoC 集成。

[image](https://www.google.com/s2/favicons?domain=https://openroad-flow-scripts.readthedocs.io\&sz=32)

OpenROAD Flow documentation+1



此外，PicoRV32 的官方仓库已经于 2026 年 9 月 8 日归档，虽然仍然可以使用，但从长期维护角度看，我更倾向于 Ibex。

[image](https://www.google.com/s2/favicons?domain=https://github.com\&sz=32)

A Size-Optimized RISC-V CPU · GitHub



相关资料：

- [Ibex CPU 官方仓库](https://github.com/lowRISC/ibex?utm_source=chatgpt.com)
- [OpenROAD 官方 Ibex 实现教程](https://openroad-flow-scripts.readthedocs.io/en/latest/tutorials/FlowTutorial.html?utm_source=chatgpt.com)
- [Ibex 配置文档](https://ibex-core.readthedocs.io/en/latest/02_user/configuration.html?utm_source=chatgpt.com)

# **三、完整项目开发流程**

我们重新设计 Phase 3.5～3.13，前面已经完成的内容全部保留。

**3.1–3.4**

**原有 ASIC 设计**

单 MAC、计算阵列、初步物理实现

**3.5**

**Compute Architecture**

三精度计算架构升级

**3.6**

**Memory Architecture**

存储系统与数据搬运

**3.7**

**Neural Processing Unit**

完整 NPU 与神经网络算子

**3.8**

**RISC-V Subsystem**

CPU、总线、外设、固件

**3.9**

**SoC Integration**

CPU 与 NPU 异构系统集成

**3.10**

**AI Deployment**

真实神经网络部署

**3.11**

**AI-Assisted Optimization**

RTLScout 与 ORFS-Agent 优化

**3.12**

**Physical Implementation**

最终物理设计与验证

**3.13**

**Project Release**

工程文件与竞赛答辩

# **Phase 3.5 — 三精度计算架构升级**

**目标：将已经完成的单 MAC 和 4×4 MAC 阵列，升级为可以被完整 NPU 调用的计算引擎。**

### **3.5.1 保存已有优化成果**

首先冻结一个能够正常运行的版本，作为项目的安全基线。

保存原始 RTL、RTLScout 优化 RTL、功能测试、波形、综合报告和现有布局布线结果。

后面所有扩展都在新的开发分支进行，不破坏已经完成的版本。

### **3.5.2 完善 PE 微架构**

目标 PE 结构示意，具体部分积与流水线结构沿用经过验证的 RTLScout 优化实现。

接下来重点完成以下功能。

| 功能    | 设计要求              |
| ----- | ----------------- |
| INT4  | 打包输入、并行点积         |
| INT8  | 部分积融合             |
| INT16 | 多周期或流水线部分积计算      |
| 精度切换  | 在任务边界安全切换         |
| 乘加累积  | 支持连续多个 K 维数据      |
| 累加器清零 | 新任务开始时自动执行        |
| 饱和与溢出 | 明确定义结果及状态         |
| 流水线控制 | Valid、Ready、Stall |
| 数据有效性 | 支持尾块掩码            |

### **3.5.3 累加器位宽重新设计**

三种计算精度不能简单共用原来的 32-bit 累加器，而不考虑最大累积长度。

对于有符号 INT16：

\\[ S\_{\max}=K\cdot 2^{30} \\]

当 \\(K=784\\) 时，最坏情况下至少需要 41 bit 有符号累加器。

建议评估 48 bit，使计算引擎具备更大的矩阵累积能力，同时需要为偏置加法预留范围。

### **3.5.4 阵列参数化**

## **MorphCore 可扩展计算阵列**

4×48×816×16

目标频率

**100 MHz**

INT4

## **204.80**

GOPS

INT8

## **51.20**

GOPS

INT16

## **12.80**

GOPS

理想满载理论值，INT16 假设每四周期接受一次新运算，16×16 仅作为长期扩展参考。

这一阶段可以直接尝试 8×8 阵列的综合和布局布线。如果面积和时序能够接受，就使用 8×8 作为最终 SoC 的计算阵列；否则继续采用已经验证的 4×4。

### **Phase 3.5 验收**

三精度阵列完整回归通过，能够执行任意受支持尺寸的矩阵块，所有精度切换、尾块、累加及握手测试通过，并获得至少一版有效物理实现。

# **Phase 3.6 — 存储架构与数据搬运**

**目标：解决 AI 芯片中真正重要的存储带宽和数据复用问题。**

这一阶段的学习价值甚至可能超过 MAC 的算术设计。

## **3.6.1 设计片上存储层次**

**外部 Flash / RAM / Host**

存储完整模型、程序及输入数据

**System SRAM**

CPU 程序运行数据、堆栈、任务描述符

**DMA Engine**

**Activation SRAM**

A

B

**Weight SRAM**

A

B

**PE Array**

局部累加寄存器与数据复用

**Output SRAM**

### **存储容量规划**

| 存储区域                | 基础容量      | 升级容量       |
| ------------------- | --------- | ---------- |
| Boot ROM            | 2–4 KiB   | 4 KiB      |
| CPU System SRAM     | 4 KiB     | 16 KiB     |
| Activation Buffer A | 512 B     | 2 KiB      |
| Activation Buffer B | 512 B     | 2 KiB      |
| Weight Buffer A     | 1 KiB     | 4 KiB      |
| Weight Buffer B     | 1 KiB     | 4 KiB      |
| Output Buffer       | 1 KiB     | 4 KiB      |
| 可读写存储合计             | **8 KiB** | **32 KiB** |

Boot ROM 容量单独计算。基础配置下完整 MNIST 权重仍存储在外部，由主机分块提供；32 KiB 配置也需要根据实际分区判断能否同时容纳整个模型和程序。

## **3.6.2 真正的 SRAM 宏集成**

之前的 GCD 和 MAC 项目主要涉及标准单元设计，现在我们可以第一次接触 Macro Design。

SKY130 平台存在 OpenRAM 和 SRAM22 等开源存储宏方案。ORFS 的 `sky130ram` 目录提供 1、2、4 KiB 等配置，但并非所有配置都能直接构建和使用。

[image](https://www.google.com/s2/favicons?domain=https://github.com\&sz=32)

GitHub



我建议在这一阶段最开始就进行一个 **1 KiB SRAM 独立集成实验**，不要等到整个 SoC 完成才发现宏单元不兼容。

| 文件            | 作用            |
| ------------- | ------------- |
| Verilog Model | RTL 功能仿真      |
| Liberty（.lib） | 时序和功耗分析       |
| LEF           | 宏单元尺寸、引脚与布线障碍 |
| GDS           | 最终物理版图        |
| SPICE/CDL     | 电路与 LVS 验证    |

SRAM22 已经提供针对 SKY130 和 OpenROAD 的宏单元集成教程，其中包含宏实例化、时序库导入、物理布局与供电连接。

[image](https://www.google.com/s2/favicons?domain=https://sram22.com\&sz=32)

SRAM22



参考：[SRAM22 OpenROAD Integration](https://sram22.com/docs/tutorial/openroad/?utm_source=chatgpt.com)

这一步会让你学到此前纯标准单元项目没有涉及的知识：Macro Placement、Halo、PDN、引脚访问、宏时序模型和混合尺寸布局。

## **3.6.3 DMA 控制器**

DMA 的作用是让 CPU 不再逐个读写神经网络权重。

CPU 只需要写入源地址、目标地址、传输长度，再启动 DMA。

**RISC-V CPU**

配置 DMA

**DMA Registers**

SRC / DST / LEN / CTRL

**DMA State Machine**

基础 DMA 在片上可寻址存储之间搬运数据；外部存储访问需要额外控制器。

第一版 DMA 不需要支持复杂的 AXI Burst、Scatter-Gather 或 DDR 控制，只需要支持连续的 32-bit 数据块搬运、等待响应、总线仲裁、完成状态和异常处理。

后续增加双缓冲，使 DMA 搬运下一组数据的同时，NPU 计算当前数据。

### **Phase 3.6 验收**

CPU 或测试平台可以通过统一地址访问缓存；DMA 搬运结果逐字节正确；双缓冲切换没有读写冲突；SRAM 宏在仿真、综合和物理实现中保持一致。如果宏集成暂时失败，保留小容量寄存器缓存作为可工作的降级配置。

# **Phase 3.7 — 完整 NPU 子系统**

**目标：将 MAC 阵列、存储器和神经网络算子整合成一颗能够接受高级计算任务的处理器。**

## **3.7.1 硬件计算调度器**

目前 4×4 阵列只能同时容纳有限数量的计算任务。真实神经网络的矩阵尺寸远大于阵列，因此需要设计自动分块控制器。

\\[ C\_{M\times N}=A\_{M\times K}B\_{K\times N} \\]

调度器需要管理 M、N、K 三个维度的循环，以及每次计算所需的数据地址。

例如 MNIST 第一层：

\\[ A\_{1\times784}\times B\_{784\times32} =C\_{1\times32} \\]

对于 4×4 阵列，单张图片的 M 维度只有 1，阵列利用率会受到限制。我们可以进一步支持 GEMV 调度，或者通过批量推理让多个样本并行运行。

这部分将涉及真正的计算架构知识：

| 设计内容              | 学习内容        |
| ----------------- | ----------- |
| GEMM Scheduler    | 矩阵分块        |
| GEMV Scheduler    | 向量矩阵乘法映射    |
| Address Generator | 多维数据地址生成    |
| Output Stationary | 部分和驻留       |
| Data Reuse        | 行列广播、数据复用   |
| Tail Mask         | 非整数倍矩阵处理    |
| Stall Controller  | 存储器与计算流水线同步 |

## **3.7.2 神经网络后处理引擎**

**Matrix Accumulation**

48-bit 累加结果

**Bias Addition**

偏置相加

**Activation**

ReLU / Bypass

**Requantization**

定点缩放、移位、舍入

**Saturation**

INT4 / INT8 / INT16 限幅

**Write-back**

结果写回片上存储

重点实现量化电路，因为它直接决定三精度计算是否能够应用到真实神经网络。

例如第一层使用 INT8，第二层使用 INT4，就需要将第一层宽位累加结果转换为 INT4 输入，而不是直接截断低位。

同时增加独立的 Argmax 比较模块，用于最终分类。

## **3.7.3 CNN 卷积计算引擎**

卷积不需要重新设计一套 MAC 阵列，而是通过新的地址生成方式复用现有阵列。

建议支持以下算子：

| 算子             | 硬件实现      | 优先级 |
| -------------- | --------- | --- |
| GEMM           | 矩阵计算调度    | P0  |
| GEMV           | 向量计算调度    | P0  |
| Bias           | 宽位加法器     | P0  |
| ReLU           | 比较器       | P0  |
| Requantization | 定点缩放器     | P0  |
| Argmax         | 比较及索引记录   | P0  |
| Conv2D 1×1     | 通道矩阵乘法    | P1  |
| Conv2D 3×3     | 滑动窗口与地址生成 | P1  |
| MaxPool 2×2    | 比较器       | P1  |
| AveragePool    | 累加与缩放     | P2  |
| Softmax        | CPU 软件执行  | P2  |

Softmax、Sigmoid 等复杂非线性函数没有必要全部硬件化。RISC-V 的加入正好使我们能够将低频、复杂且不适合专用阵列的运算留给 CPU。

## **3.7.4 任务描述符与命令处理器**

由于我们已经选择 RISC-V，我不建议再设计另一套完整的通用指令集。

更好的方案是设计一个 NPU 专用任务描述符，通过内存映射寄存器（MMIO）提交计算任务。

一个任务可以包含：

```
typedef struct {
    uint32_t opcode;
    uint32_t precision;

    uint32_t input_addr;
    uint32_t weight_addr;
    uint32_t output_addr;

    uint32_t M;
    uint32_t N;
    uint32_t K;

    uint32_t activation;
    uint32_t scale;
    uint32_t shift;
    uint32_t flags;
} npu_task_t;
```

这是初步的软件接口定义。卷积尺寸、偏置地址、逐通道量化参数和完整的二进制编码需要在 SPEC 中补充。

RISC-V 提交描述符，NPU 自动执行对应的计算任务。这样 CPU 不需要参与每个 MAC 的运算控制。

### **Phase 3.7 验收**

独立 NPU 能接受矩阵计算任务，自动完成数据读取、分块计算、累加、偏置、激活、重新量化和结果写回。此时即使没有 RISC-V，它也已经是一套完整可用的 AI 加速器 IP。

# **Phase 3.8 — RISC-V 处理器子系统**

**目标：真正掌握嵌入式处理器、SoC 总线和裸机程序执行。**

## **3.8.1 运行独立 Ibex CPU**

首先不要连接 NPU，而是建立一个最小的 RISC-V 系统。

需要完成 CPU 官方测试、取指、访存、跳转、异常处理以及基本的启动程序。

第一次验收的标志是：**由我们搭建的 SoC RTL 仿真执行真实的 RISC-V 机器指令，并输出 Hello MorphCore。**

## **3.8.2 设计系统总线**

我们不需要一开始就实现复杂的 AXI4 总线。

Ibex 具有独立的指令和数据访问接口，可以通过适配模块连接自定义的简化总线。第一版支持 32-bit 地址、32-bit 数据、字节写使能、请求响应、等待周期和错误响应即可。

CPU 和 DMA 作为总线访问发起方，需要经过仲裁器访问共享存储区域。CPU 取指和数据访问也需要正确处理竞争关系。

## **3.8.3 自主设计地址映射**

下面是一份拟议的 SoC 地址空间。

| 起始地址          | 模块                | 说明        |
| ------------- | ----------------- | --------- |
| `0x0000_0000` | Boot ROM          | 启动程序      |
| `0x1000_0000` | System SRAM       | 程序数据、堆栈   |
| `0x2000_0000` | UART              | 串口通信      |
| `0x2000_1000` | GPIO              | 通用输入输出    |
| `0x2000_2000` | Timer             | 计时与中断     |
| `0x3000_0000` | DMA               | 搬运控制寄存器   |
| `0x4000_0000` | NPU Control       | NPU 控制寄存器 |
| `0x5000_0000` | Activation Buffer | 输入特征存储    |
| `0x5100_0000` | Weight Buffer     | 权重存储      |
| `0x5200_0000` | Output Buffer     | 输出结果存储    |

地址映射只是逻辑地址窗口，绝不意味着每个窗口都具有数 MB 的物理存储容量。超出实际容量的访问应返回错误。

CPU 的复位入口、启动地址和链接脚本必须与该地址映射一致。

## **3.8.4 外设设计**

| 外设                   | 用途               |
| -------------------- | ---------------- |
| UART                 | 与电脑交换数据、输出调试信息   |
| GPIO                 | 控制 LED 或连接简单设备   |
| Timer                | 周期计时、性能统计、中断     |
| Interrupt Controller | NPU、DMA 完成通知     |
| SPI Master（可选）       | 访问板载 Flash、外部存储器 |

这部分可以由 SiliconCrew 协助完成，你负责审核接口协议、状态机和时序逻辑。

## **3.8.5 RISC-V 软件开发环境**

增加 RISC-V GCC 裸机编译工具链，编写：

```
firmware/
├── boot/
│   └── start.S
├── linker.ld
├── drivers/
│   ├── uart.c
│   ├── timer.c
│   ├── dma.c
│   └── npu.c
├── applications/
│   ├── hello_world.c
│   ├── memory_test.c
│   └── mnist.c
└── Makefile
```

C 程序的完整执行流程：

**C / Assembly 源代码**

**RISC-V GCC**

编译、汇编、链接

**ELF / Binary / Memory Image**

**Boot ROM / SRAM**

**Ibex CPU 执行机器指令**

**通过 MMIO 控制硬件**

这意味着以后我们不仅能够写 RTL，还能够编写运行在自己设计的 SoC 上的 C 程序。

### **Phase 3.8 验收**

RISC-V CPU 通过必要测试；能够在 RTL 仿真中运行裸机程序；RAM 读写、UART 输出、Timer 计时和异常访问处理正确。随后完成最小 RISC-V 子系统的初步综合与物理实现。

# **Phase 3.9 — 异构 SoC 系统集成**

这一阶段是整个项目最重要的节点。

**让 RISC-V 负责程序与任务管理，让 MorphCore NPU 负责真正的 AI 计算。**

## **3.9.1 NPU 控制寄存器**

拟议寄存器定义：

| Offset | Register    | 功能              |
| ------ | ----------- | --------------- |
| `0x00` | CTRL        | 启动、清除           |
| `0x04` | STATUS      | Busy、Done、Error |
| `0x08` | PRECISION   | INT4/8/16       |
| `0x0C` | OPCODE      | 计算类型            |
| `0x10` | INPUT_ADDR  | 输入地址            |
| `0x14` | WEIGHT_ADDR | 权重地址            |
| `0x18` | OUTPUT_ADDR | 输出地址            |
| `0x1C` | MATRIX_M    | 矩阵维度            |
| `0x20` | MATRIX_N    | 矩阵维度            |
| `0x24` | MATRIX_K    | 矩阵维度            |
| `0x28` | ACT_CONFIG  | 激活函数            |
| `0x2C` | QUANT_SCALE | 量化比例            |
| `0x30` | QUANT_SHIFT | 移位参数            |
| `0x34` | IRQ_STATUS  | 中断状态            |
| `0x38` | CYCLE_COUNT | 计算周期            |
| `0x3C` | MAC_COUNT   | 有效 MAC 数量       |

随后根据上述寄存器编写 C 驱动。

```
#include <stdint.h>

#define NPU_BASE 0x40000000u
#define NPU_REG(off) \
    (*(volatile uint32_t *)(NPU_BASE + (off)))

void npu_gemm(uint32_t a,
              uint32_t b,
              uint32_t c,
              uint32_t m,
              uint32_t n,
              uint32_t k)
{
    NPU_REG(0x10) = a;
    NPU_REG(0x14) = b;
    NPU_REG(0x18) = c;

    NPU_REG(0x1C) = m;
    NPU_REG(0x20) = n;
    NPU_REG(0x24) = k;

    NPU_REG(0x00) = 1;
}
```

这是未来驱动的简化示例，正式驱动还需要设置算子、精度、清除旧状态，并在启动后处理完成标志、错误和超时。

## **3.9.2 CPU 与 NPU 并行工作**

异构系统并行执行的理想示意，实际重叠程度取决于总线和存储器端口资源。

与原版最大的不同在于，CPU 提交任务后，NPU 可以自主完成一部分计算，而不是由上位机逐周期提供运算控制信号。

期间 CPU 可以处理其他任务，DMA 可以尝试加载下一块数据。

## **3.9.3 系统级性能计数器**

这个模块不难，但非常重要。

| 计数器                | 用途      |
| ------------------ | ------- |
| Total Cycles       | 总运行周期   |
| Compute Cycles     | 计算周期    |
| Stall Cycles       | 等待数据周期  |
| Valid MACs         | 有效乘加数量  |
| DMA Bytes          | 数据搬运量   |
| Memory Wait Cycles | 存储器等待时间 |
| Idle Cycles        | 空闲周期    |

有了这些数据，我们才能计算真实的阵列利用率、有效吞吐量、带宽瓶颈和端到端延迟。

例如：

\\[ U\_{\text{PE}}= \frac{N\_{\text{valid MAC}}} {N\_{\text{peak MAC/cycle}}\cdot N\_{\text{cycles}}} \\]

而不是单纯使用理论峰值算力评价芯片。

### **Phase 3.9 验收**

- RISC-V 可以通过 MMIO 启动 NPU。
- DMA 可以向 NPU 存储区域搬运数据。
- NPU 可以完成任务并写回结果。
- CPU 可以正确获取结果及完成状态。
- INT4、INT8、INT16 全部通过系统级回归。
- 总线冲突、复位、非法指令、非法地址和连续任务均经过测试。
- 完整 SoC 可以综合并进入布局布线。

完成这一阶段后，我们才能正式称它为 MorphCore SoC，而不是在一个 MAC 阵列旁边简单放置了一颗 RISC-V CPU。

# **Phase 3.10 — 神经网络部署与软件开发**

**目标：在自己设计的 RISC-V 异构 SoC 上运行真正的神经网络程序。**

这比原版的 Python 直接控制 Verilator 更进一步。

原来是电脑负责调度 NPU，现在是仿真中的 RISC-V CPU 执行程序，调用自主设计的 NPU。

## **3.10.1 软硬件协同执行流程**

**PC / PyTorch**

训练模型、量化、生成权重及输入文件

**RISC-V GCC**

编译 MNIST 推理固件

MorphCore SoC · Verilator

**Ibex CPU**

执行真实 RISC-V 机器指令

MMIO / DMA / SRAM

**MorphCore NPU**

三精度计算阵列、激活、量化

CPU 读取结果 → UART 输出

**MorphCore Studio**

显示推理结果与真实性能数据

## **3.10.2 支持的模型**

我建议完成三个难度层级。

| 模型            | 应用                 | 验证目标        | 优先级 |
| ------------- | ------------------ | ----------- | --- |
| MLP：784→32→10 | MNIST 手写数字识别       | 三精度、GEMM、量化 | P0  |
| Tiny CNN      | Fashion-MNIST 服装分类 | 卷积、池化、数据调度  | P1  |
| DS-CNN        | 语音关键词识别            | 深度卷积、多算子调度  | P2  |

不需要追求大型模型。三个不同类型的网络主要是为了验证架构的通用性，而不是创造新的神经网络。

## **3.10.3 混合精度推理**

MorphCore 最具特色的功能是逐层精度配置，因此可以展示以下运行模式。

| 模式              | 第一层   | 第二层   |
| --------------- | ----- | ----- |
| High Precision  | INT16 | INT16 |
| Balanced        | INT8  | INT8  |
| High Throughput | INT4  | INT4  |
| Mixed Precision | INT8  | INT4  |

统计不同模式下的实际识别准确率、运算周期、有效 MAC 数量、存储占用和能耗估算。

INT16 不一定比 INT8 获得更高的识别准确率，INT4 也不一定在端到端推理中获得四倍加速。这些需要通过真实模型验证。

## **3.10.4 最终交互式演示程序**

# **MorphCore Studio**

UI Concept

RISC-V Heterogeneous AI Processor

MNIST 输入示意

Prediction

# **3**

Mixed Precision

**RISC-V + NPU**

RTL Simulation Backend

| System Monitor     | 状态  |
| ------------------ | --- |
| CPU Boot           | 待验证 |
| DMA Transfer       | 待测  |
| NPU Compute Cycles | 待测  |
| PE Utilization     | 待测  |
| Inference Latency  | 待测  |
| Estimated Energy   | 待测  |
| Golden Model Match | 待验证 |

最终界面必须连接真实的 SoC 仿真后端。图中数字仅为界面设计示意。

现场可以展示手写数字识别、三种精度切换、CPU 与 NPU 的工作状态、数据搬运过程以及实际周期统计。

需要明确区分 Verilator 在电脑上运行所消耗的实际时间，与依据 SoC 周期数和目标时钟频率换算出的芯片预计运行时间。

### **Phase 3.10 验收**

由 Ibex 执行编译后的 MNIST 固件，通过系统总线调用 MorphCore NPU，完成两层神经网络推理，输出结果与独立整数黄金模型一致。完整软件测试集用于测量模型准确率，RTL 端至少验证预先选定的代表性样本，并记录实际覆盖范围。

# **Phase 3.11 — 多智能体辅助芯片优化**

这一阶段才集中使用三个专业 AI Agent。此前每个模块开发完成时也应做初步综合，不能将全部优化工作积压到最后。

## **3.11.1 Agent 的明确分工**

**Human Architect + GPT / Codex**

系统规格、架构决策、代码审查、项目集成

**SiliconCrew**

辅助 DMA、外设、控制器和验证模块的设计。

**RTLScout**

优化 PE、宽位累加器、量化乘法器、比较树等自主算术模块。

**ORFS-Agent**

优化布局、时序、拥塞、面积及物理参数；具体目标根据工具支持情况配置。

**Independent Verification**

功能、时序、等价性、PPA 和物理规则检查

既然 RTLScout 在你已有的单 MAC 上取得了很好的结果，后续我建议继续让它优化新加入的算术模块。

但是不建议让 RTLScout 直接重写整个 Ibex CPU 或 SoC 总线。成熟的开源 CPU 应尽量保持上游逻辑，控制模块的优化也必须经过严格的协议验证。

## **3.11.2 最终 PPA 优化策略**

| 优化层级 | 优化目标                              |
| ---- | --------------------------------- |
| PE 级 | 算术结构、流水线、部分积融合                    |
| 阵列级  | 广播网络、高扇出信号、寄存器使能                  |
| 存储级  | 数据复用、存储端口与双缓冲                     |
| 系统级  | CPU 与 DMA 仲裁、总线瓶颈                 |
| 物理级  | Macro Placement、CTS、Timing Repair |
| 功耗级  | Operand Isolation、空闲模块使能          |

只需要保留一套优化前基线和最终优化版本，不进行十几组架构消融实验。

最终评价指标不仅包含 PPA，也要包含真实应用性能。

| 指标                   | 意义      |
| -------------------- | ------- |
| Fmax                 | 时序性能    |
| Cell Area / Die Area | 芯片面积    |
| Total Power          | 估算功耗    |
| GOPS/mm²             | 算力密度    |
| GOPS/W               | 计算能效    |
| Inference Latency    | 端到端推理延迟 |
| Energy/Inference     | 单次推理能耗  |
| PE Utilization       | 阵列实际利用率 |

功耗和能效必须使用明确的电压、温度、工艺角、时钟和工作负载条件。能够导出 VCD/SAIF 活动数据时，优先使用真实推理活动进行功耗估算。

# **Phase 3.12 — SKY130HD 完整物理实现**

这一次我们将面对与 GCD 完全不同的复杂设计。

不仅有大量标准单元，还有 CPU、NPU、系统总线和可能的 SRAM 宏单元。

## **3.12.1 SoC Floorplan**

概念性布局规划，不代表实际模块面积或最终版图比例。

这一阶段需要学习：

| 物理设计内容              | 学习重点              |
| ------------------- | ----------------- |
| Hierarchical Design | 模块层次与物理约束         |
| Macro Placement     | SRAM 宏布局          |
| PDN                 | CPU、NPU、SRAM 供电网络 |
| Pin Placement       | 数据与控制接口           |
| Placement           | 标准单元布局            |
| CTS                 | 大规模时钟树            |
| Routing             | 宏障碍与布线拥塞          |
| STA                 | CPU、NPU、存储器关键路径   |
| Extraction          | 寄生参数              |
| DRC / LVS           | 物理规则与连接一致性        |

## **3.12.2 频率优化**

先完成 100 MHz 下的整个 SoC 时序收敛。

| 时钟约束    | 对应频率    | 定位   |
| ------- | ------- | ---- |
| 10 ns   | 100 MHz | 正式目标 |
| 8 ns    | 125 MHz | 优化目标 |
| 6.67 ns | 150 MHz | 性能挑战 |
| 5 ns    | 200 MHz | 冲刺目标 |

这里真正困难的可能不再是 MAC，而是 CPU 访存路径、宽位累加器、总线多路选择器、SRAM 访问或者高扇出控制网络。

不建议在本次项目中引入多个异步时钟域。先采用统一时钟，避免增加 CDC 验证复杂度。200 MHz 是否能达到，要由完整布线后 STA 决定。

## **3.12.3 最终工程验收**

| 验证内容                           | 目标     |
| ------------------------------ | ------ |
| RTL Regression                 | Pass   |
| CPU Instruction Tests          | Pass   |
| SoC Integration Tests          | Pass   |
| MNIST Hardware Inference       | Pass   |
| Logical Equivalence            | Pass   |
| Setup / Hold WS                | ≥ 0    |
| Setup / Hold TNS               | 0      |
| Unintended Unconstrained Paths | 0      |
| Max Slew / Capacitance         | 无未解决违例 |
| Router DRC                     | 0      |
| Independent DRC                | 0      |
| LVS                            | Match  |
| Antenna                        | 无未解决违例 |
| SRAM Power Connectivity        | 正确     |
| Final GDSII                    | 成功生成   |

多工艺角 STA、IR Drop 和基于工作负载的功耗分析作为进一步的工程完善任务。

注意：由于当前课程没有要求芯片 PAD、ESD 和封装，我们交付的是 SoC Core 级物理设计，不应将这些验证结果直接描述为完整裸片已经满足商业代工厂的正式流片签核要求。

# **Phase 3.13 — 最终工程交付**

建议沿用原有 MorphCore 仓库，在其中增加 SoC 子系统，而不是重新创建一个完全独立的项目。

```
MorphCore/
├── README.md
├── SPEC.md
├── ARCHITECTURE.md
├── LICENSE
│
├── rtl/
│   ├── compute/
│   │   ├── mac/
│   │   ├── pe/
│   │   └── array/
│   ├── npu/
│   │   ├── scheduler/
│   │   ├── convolution/
│   │   ├── activation/
│   │   └── quantization/
│   ├── memory/
│   ├── dma/
│   ├── interconnect/
│   ├── peripherals/
│   └── soc_top.sv
│
├── third_party/
│   └── ibex/
│
├── firmware/
│   ├── boot/
│   ├── drivers/
│   └── applications/
│
├── models/
│   ├── mnist/
│   └── tiny_cnn/
│
├── sdk/
├── studio/
├── verification/
├── agents/
│   ├── siliconcrew/
│   ├── rtlscout/
│   └── orfs_agent/
│
├── physical/
│   ├── nangate45/
│   ├── sky130hd/
│   └── macros/
│
├── scripts/
├── experiments/
├── release/
└── docs/
    ├── technical_report/
    ├── agent_report/
    ├── learning_notes/
    └── presentation/
```

Ibex 等开源 IP 必须单独注明来源、固定版本并保留对应许可证。所有 MorphCore 自主模块、数据与实验仍然独立开发，不使用之前光通信项目的代码、实验数据或未公开成果。

# **四、完整时间安排**

今天是 2026 年 11 月 29 日，距离计划中的 12 月 14 日最终交付还有约两周。

虽然你当前进度非常快，但 SoC 集成与 SRAM 物理实现的复杂度会明显高于单个 MAC。因此我建议采用以下紧凑的挑战性安排。

## **MorphCore SoC Development Roadmap**

2026.11.30 — 2026.12.14部分模块并行开发，时间为计划预算，不是已经完成或能够保证完成的进度。

| 日期          | 主要任务       | 必须获得的成果            |
| ----------- | ---------- | ------------------ |
| 11.30–12.01 | Phase 3.5  | 三精度计算引擎、阵列扩展       |
| 11.30–12.03 | Phase 3.6  | SRAM 实验、DMA、双缓冲    |
| 12.02–12.05 | Phase 3.7  | 完整 NPU 子系统         |
| 12.01–12.04 | Phase 3.8  | 最小 RISC-V SoC、裸机程序 |
| 12.05–12.07 | Phase 3.9  | RISC-V 成功调用 NPU    |
| 12.07–12.09 | Phase 3.10 | MNIST 系统级推理        |
| 12.08–12.10 | Phase 3.11 | 最终 PPA 优化          |
| 12.09–12.12 | Phase 3.12 | 最终物理实现、验证          |
| 12.12–12.14 | Phase 3.13 | 工程归档与答辩            |

其中最重要的是五个里程碑。

**项目里程碑**

0/5

**12.01 — M1 · Compute Engine**

三精度阵列完成，确定阵列规模

**12.05 — M2 · Subsystems Ready**

独立 NPU 与 RISC-V 子系统均可运行

**12.07 — M3 · SoC Alive**

CPU 成功调用 NPU 完成计算

**12.10 — M4 · AI Inference**

真实 MNIST 推理通过，功能冻结

**12.14 — M5 · Release**

最终 GDS、验证报告、软件及答辩材料

如果 12 月 7 日 SoC 集成尚未通过，暂缓 CNN、8×8 扩展、SPI 等非核心功能。如果 SRAM 宏仍存在无法解决的问题，缩小存储配置。如果整个 SoC 无法及时完成物理收敛，至少保留独立 NPU 的完整交付成果，并如实展示 SoC 当前完成程度。

# **五、完成这个项目后，你能学到什么？**

| 知识方向     | 具体内容                            |
| -------- | ------------------------------- |
| 数字 IC 设计 | RTL、FSM、流水线、算术电路                |
| 计算机体系结构  | PE、数据流、数据复用、矩阵调度                |
| AI 芯片    | NPU、量化、混合精度、CNN                 |
| 存储架构     | SRAM、Bank、DMA、Ping-Pong         |
| RISC-V   | CPU 集成、指令执行、异常处理                |
| SoC 设计   | 总线、MMIO、外设、中断                   |
| 嵌入式软件    | GCC、链接脚本、裸机 C、驱动                |
| EDA      | 综合、STA、布局布线、Macro Placement     |
| AI-EDA   | RTLScout、SiliconCrew、ORFS-Agent |
| 芯片验证     | 黄金模型、模块回归、系统级验证、LEC             |
| 物理验证     | DRC、LVS、PDN、时序收敛                |

这几乎覆盖了一条数字芯片从计算架构设计、RTL 实现到软硬件协同和物理实现的完整工程链路。

与你之前的 GCD 学习项目相比，最大的提升并不是代码量，而是你开始学习如何组织一颗真正的复杂数字芯片。

# **六、MorphCore SoC 的技术定位**

如果最终完成全部冲刺目标，那么它的规格将是：

CATMACHINE LAB / PROJECT 001

# **MorphCore SoC**

*A Heterogeneous RISC-V AI Processor*

制造工艺

# **130 nm**

挑战频率

# **200 MHz**

控制处理器

# **RV32IMC**

NPU 阵列

# **8×8 PE**

INT4 峰值目标

# **102.4**

GOPS

INT8 峰值目标

# **25.6**

GOPS

INT16 峰值目标

# **6.4**

GOPS

片上可读写存储

# **32 KiB**

| Subsystem    | Specification              |
| ------------ | -------------------------- |
| CPU          | lowRISC Ibex               |
| NPU          | 自主三精度可重构架构                 |
| Memory       | SRAM + DMA + Double Buffer |
| Operators    | GEMM / Conv / ReLU / Pool  |
| Software     | Bare-metal C + Python SDK  |
| Applications | MNIST / Tiny CNN           |
| EDA          | OpenROAD + AI Agents       |

全部为挑战目标。尚未验证 200 MHz、8×8 阵列、32 KiB SRAM 同时集成的可行性。

如果这些功能能够全部实现，并完成严格的功能验证、真实 AI 推理和物理设计，那么作为本科生自主芯片项目，它将具有很强的工程综合性。

商业 microNPU 的计算规模可以作为参考，但不能据此宣称达到商业芯片水平，因为我们还缺少完整的制造验证、可靠性测试、成熟模型编译器和大量实际应用测试。

# **七、现在最应该开始做什么？**

结合你目前已经完成的单 MAC 和 4×4 阵列，我建议下一步立即开启三条开发线。

| 开发线      | 内容                            | 优先级 |
| -------- | ----------------------------- | --- |
| A：自主 NPU | 三精度阵列、硬件分块、量化、计算调度            | P0  |
| B：Memory | SRAM 宏独立试验、存储接口、DMA           | P0  |
| C：RISC-V | 官方 Ibex 仿真、SKY130HD 实现、最小 SoC | P0  |

三条线在接口规范确定之后可以并行推进，最后在 Phase 3.9 汇合。

我目前尚未检查你最新的 MAC 源码、RTLScout 优化报告、实际 PPA 数据和本机 SRAM 宏资源，因此上述位宽、缓存容量、总线结构和频率均为我拟定的工程方案，需要以已有实现为基础进行修订。

**我的建议是正式将 MorphCore SoC 作为第三阶段的挑战目标，但将独立 MorphCore NPU 作为最低交付保障。**

第三阶段做出一颗完整的异构 AI SoC；第四阶段再研究如何自动优化它；第五阶段深入 OpenROAD 源码；第六阶段以这颗芯片为实验平台开展 AI-EDA 科研。

这样，MorphCore 不仅是你的一次选拔赛作品，也能成为未来一年持续学习计算架构、芯片设计和 EDA 算法的自主实验平台。