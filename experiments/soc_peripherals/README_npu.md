# 3.9 · CPU 怎样启动 NPU、读回结果和测量一次 GEMM

2026-12-02。这个实验把已有的 INT8 阵列命令接口、三精度点积单元和性能计数器接到同一个 CPU 数据总线。测试台在 CPU 一侧发出读写请求，在外存一侧故意延迟响应。完整 SoC 的 Ibex 固件实验另有独立记录。

## 从一次写入看总线如何工作

1. CPU 把矩阵的输入、权重地址、M/N/K、输出格式和量化配置写入 NPU。基址由 `../../rtl/soc/morphcore_map_pkg.sv` 与 `../../firmware/include/morphcore_map.h` 提供。
2. 向基址 `0x40000000` 写入 1。时钟上升沿看到 `req_i && gnt_o`，封装就记下本笔访问属于哪个设备。即使下拍 CPU 换掉地址，响应仍来自原先的设备。测试逐笔改变已完成握手的地址和字节使能来检查这一点。
3. 命令受理后 CPU 先收到写响应，NPU 随后读取激活和权重。NPU 等待 `mem_gnt_i` 后才能释放地址。外存用 `mem_valid_i` 送回一个字，封装先锁存，再按引擎的就绪信号交付，允许外存授权和返回之间隔几拍。
4. CPU 可以读 `STATUS`。bit0 为忙，bit1 表示成功完成，bit2 表示失败。忙时再写 START、修改描述符或访问板上输出 SRAM 会得到总线错误。任务成功或执行中报错都会令 `npu_done_o` 拉高一拍，外设中断块把这个脉冲记入 IRQ PENDING 的 bit2。CPU 可从 NPU STATUS 区分成功和失败。
5. 完成后 CPU 从 `0x52000000` 开始读取输出。该地址和命令基址加 `0x420` 指向同一个 SRAM 字，写一个地址后可从另一个地址读回。输出窗口共 992 字节，最后一个字是 `0x520003dc`。本实验还用 `be=0010` 把最后一个字从 `0xabcd0123` 改为 `0xabcdef23`，并检查窗口后的第一个字返回错误。

## 两种计算入口和软件用法

在本版硬件里，阵列 GEMM 的激活和权重是 INT8。描述符 `MODE[5:4]` 控制结果量化位宽。另一个入口在基址加 `0x100`，使用 RTLScout 优化后的多周期 PE，支持 INT4、INT8、INT16 点积。例如取 INT16 模式，对 TERM 写入 `0x0005fed4`，低半字 `0xfed4` 表示 −300，高半字 5 是另一个操作数。等待 STATUS 变为 0，ACC_HI/LO 拼出的 64 位有符号结果是 −1500。

阵列驱动在 `../../firmware/drivers/npu.h` 和 `npu.c`。本实验使用 2 行、3 列、K=5 的 GEMM，量化乘数为 1、右移 0 位。这些参数传给驱动时对应以下调用，真实 CPU 固件须先向这两片地址放入与用例一致的输入、权重。

```c
int rc = mc_npu_start_gemm(0x50000000u, 0x51000000u, 2, 3, 5,
                           MC_NPU_GEMM | MC_NPU_OUT_INT8, 1u);
if (rc == MC_IO_OK && mc_npu_wait(100000u) == MC_IO_OK) {
    uint32_t row0 = mc_npu_result_word(0);
    uint32_t row1 = mc_npu_result_word(1);
    /* 本用例 row0=0x0014f60a，row1=0x00f1fb05。 */
}
```

轮询上限按 STATUS 读取次数计。调用方包含 `npu.h` 和 `peripherals.h`，后一个头文件提供 MC_IO_OK 等返回码。软件应按有效输出形状、位宽和 SRAM 容量计算读回索引。上例每行打包一个字，从低字节读起得到两行 [10, −10, 20] 和 [5, −5, −15]。

## 怎样读性能计数器

以下偏移都相对 `0x40000000`。所有读数是复位以来的 32 位累计值，达到上限后回绕。想测单次任务，可保存启动前、结束后两次读数，以无符号减法取差值。CPU 读取多个计数器会跨多个时钟，TOTAL_CYCLES 的读数也会随程序继续增长。

| 偏移 | 名称 | 每次计入什么 |
| --- | --- | --- |
| 0x200 | TOTAL_CYCLES | SoC 顶层传入的系统时钟计数 |
| 0x204 | NPU_BUSY_CYCLES | 命令处于 ISSUE 或 ACTIVE 的时钟数 |
| 0x208 | NPU_MEMORY_WAIT | 每拍检查两种等待。读请求正在等授权，或者之前读请求已获授权、数据仍未返回。一个时钟最多加一 |
| 0x20c | RETIRED_GEMM_MACS | 每个成功的阵列 GEMM 累加描述符 M×N×K。失败、卷积和单独点积入口不会增加这个值 |
| 0x210 | DMA_BYTES | SoC 顶层传入的 DMA 字节计数 |
| 0x214 | BUS_WAIT | SoC 顶层传入的共享数据通路等待计数，顶层决定哪些主设备计入 |
| 0x218 | SUCCESSFUL_JOBS | 命令引擎成功完成一次加一 |
| 0x21c | FAILED_JOBS | 命令引擎以错误完成一次加一。CPU 错误访问寄存器只得到总线错误 |

例如 GEMM 计算 2×3 个结果，每个结果含 5 次乘加，因此成功一次会加 30。硬件在完成时锁住 M/N/K，复用 32 位移位加法器算这笔数，省下两个直接串联的乘法器。若 CPU 立刻读取 0x20c 或启动下一笔任务，这两项访问会等到这次计数入账。数值衡量的是该任务数学上需要多少次 MAC，研究边缘 tile 空槽或 PE 实际活动时仍需测量相应的 PE 有效信号。

## 本次仿真的结果怎么核对

在 WSL 项目目录运行：

```bash
cd /mnt/e/Workspace/OpenROAD/2_MorphCore/experiments/soc_peripherals
bash simulate-npu.sh
bash build-driver.sh
```

`simulate-npu.sh` 调用项目里真实的 SiliconCrew `run_simulation`，由 Icarus 编译和运行 RTL。它先跑全局寄存器封装，再用已有 3.7.4 测试台检查旧接口，最后由旧版独立 Python 黄金模型核对 SRAM 输出。

| 记录 | 可查的输出 | 对应的检查 |
| --- | --- | --- |
| `results/npu-device.log` | `NPU_DEVICE_RESULT 0014f60a 00f1fb05 macs=30 wait=43 busy=548` | 首次 GEMM 读出 2 个 SRAM 字。测试台独立按总线握手数出 43 拍等存储，硬件计数相同。这个 548 拍取自测试台给定的外存延迟和启动后人为暂停授权 |
| 同一日志 | `MORPHCORE_NPU_DEVICE_PASS` | 一次成功、一次注入读存储错误、再一次成功，收到了 3 个退休脉冲。成功任务计数为 2，失败为 1，累计 60 次有效 GEMM MAC |
| `results/command-golden.log` | `18/18 SRAM words, 37 output elements` | 原命令模块保留旧端口后，原测试台和独立黄金模型仍给出一致结果 |
| `results/driver-build.log` | `npu.o` | GCC 为 RV32IMC/ILP32 生成 NPU 驱动目标文件。整套固件是否跑通要看 SoC 级日志 |

RTL 入口是 `../../rtl/soc/morphcore_npu_device.sv`。NPU 原有命令状态机在 `../sram22_array_int8/morphcore_npu_command.sv`，用显式端口送出忙闲、退休和尺寸。三精度子设备在 `../../rtl/npu/precision_dot_mmio.sv`。端口协议和测试台时序可逐行对照 `tb_npu_device.sv`。
