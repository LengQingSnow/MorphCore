# 3.8.1 · 让 Ibex 从 MorphCore 的 ROM 启动

2026-12-02 在 OpenROAD-Ubuntu-22.04 中运行。官方 Simple System 的 hello_test 通过。MorphCore 自己的 RTL 系统打印了 `Hello MorphCore\n`，Python 对照通过 9 项检查，另有 15 个上游指令测试程序全部通过。

## 怎么复现

在 Ubuntu 终端执行。脚本默认跑完官方例程、MorphCore 裸机程序和指令回归。

```bash
cd /mnt/e/Workspace/OpenROAD/2_MorphCore/experiments/ibex_bringup
bash run.sh
```

只看官方系统用 `bash run.sh official`。只看自己的系统和指令测试用 `bash run.sh morphcore`。Docker 使用本机已有的基础镜像 `morphcore-rtlscout:local` 派生出独立仿真镜像。编译缓存和上游源码默认放在 WSL 的 `~/projects/morphcore-ibex`，项目源码和验收日志放在本目录。

本次使用 Verilator 5.040、FuseSoC 2.4.3、Edalize 0.6.8、RISC-V GCC 13.2.0。编译器名称带 `riscv64`，编译参数选择 RV32 和 ILP32，产物是 ELF32。Ibex 固定在 `a99f3d294090e3b975d66d7a1c4c0e9b13c754e8`。该版本的上游工具在 Verilator 5.040 上报告一次 `fetch_ready` 的 UNOPTFLAT 并中止构建，因此构建选项单独关闭这类告警。官方例程使用上游原始 RTL 和软件。[Ibex 官方示例说明](https://github.com/lowRISC/ibex/blob/a99f3d294090e3b975d66d7a1c4c0e9b13c754e8/examples/simple_system/README.md)

## 从启动到第一个 H

1. `sw/link.ld` 把异常向量放在 ROM 地址 0，把 `_start` 放在 0x80。RTL 的 `boot_addr_i` 接 0，第一次取指和第一条执行指令都落在 0x80。可以在 `results/hello.dis` 与 `results/trace_core_00000000.log` 中对照同一条指令。
2. `sw/start.S` 建立栈、设置异常入口，把初值从 ROM 复制到 RAM 的 .data 区，再给 .bss 清零。随后调用 `sw/hello.c`。裸机 C 代码验证两个全局变量的值，并用字、字节、半字三种写法检查 RAM。总线记录的字节使能依次为 f、2、c，回读值为 0xbeefa544。
3. CPU 通过数据口读 ROM 里的字符串。见 `results/bus.log` 第 101–102 行。第 94 拍读 0x230，第 95 拍返回 0x6c6c6548。RISC-V 使用小端序，最低地址的字节是 0x48，即 H。这里 C 的循环判断和赋值各读一次 volatile 字符。
4. 同一份总线日志第 113 行是 `103 WR 20000000 1 00000048`。第 103 拍 CPU 向输出口 0x20000000 的最低字节写入 H，仿真台记录这个字符。最终由 16 次写操作组成整行，包括末尾换行。这是仿真字符口，后续 UART 再实现串行收发。
5. 打印结束后，程序执行跳转检查和一次机器态 ECALL。执行轨迹第 188 行的 PC 是 0x104，机器码是 0x00000073。异常处理程序把 mcause=11 和 mepc=0x104 写入 RAM 作为凭据，将 mepc 加 4，通过 MRET 返回 0x108 继续运行。
6. 软件最后在第 350 拍向 0x20000004 写 0，第 351 拍收到写响应。这是本仿真台的退出约定。Python 独立核对字符、退出和总线行为。C++ 还有 50000 拍看门狗，可识别程序跑飞或无响应。

`bus.log` 的首列是仿真台周期。IF 表示取指请求，RD 和 WR 表示数据请求，RSP 表示数据响应。读请求行末是写数据线的值，实际读回的数据在下一行 RSP。CPU 的取指接口会预取，判断某个分支有没有真正执行应看指令轨迹中的 PC。上游跟踪器用 `-->ecall` 标记引发异常的指令。

## 仿真中的地址和接口

| 地址 | 接的设备 | 用途 |
| --- | --- | --- |
| 0x00000000–0x00000fff | 4 KiB ROM | 取指、常量、.data 初值。指令口和数据口均可读 |
| 0x10000000–0x10000fff | 4 KiB RAM | 数据、栈和测试签名，支持四个字节写使能 |
| 0x20000000 | CONSOLE_TX | 最低字节写入一个字符 |
| 0x20000004 | SIM_EXIT | 32 位写 0 表示成功，非零表示固件报告失败 |

`rtl/morphcore_ibex_minimal.sv` 例化上游的 `ibex_top_tracing`。取指和数据口可以在请求当拍握手，并在下一拍分别收到响应。写请求同样需要响应。`tb/sim_main.cc` 驱动时钟和复位，记录总线事务与控制台。首次调试发现仅把复位从初值维持在低电平，启动时会在写 mtvec 处得到 mcause=2。仿真台改为显式给出高到低的复位边沿，随后保持复位五拍，固件得以正常启动。

## 验收记录

| 检查 | 实测结果 | 文件 |
| --- | --- | --- |
| Ibex 官方 hello_test | Hello simple system、DEADBEEF、BAADF00D 和交替的五次 Tick/Tock | results/official-console.log、results/official-sim.log |
| MorphCore 裸机程序 | 9 项自动检查通过，控制台为 16 字节，SIM_EXIT=0 | results/checks.log、results/console.log、results/simulator.log |
| 指令测试 | 15/15 个测试程序通过，覆盖加减、分支、直接和间接跳转、不同宽度访存、乘除 | results/isa-tests.log |
| 机器码和总线证据 | 可逐行对照 CPU 执行的指令和实际对外事务 | results/hello.elf、results/hello.sym、results/hello.dis、results/trace_core_00000000.log、results/bus.log |

指令测试来自 Ibex 仓库内固定版本的 riscv-tests，版本为 `f163ddfc9b0bf78fb8180012ffcfc93427f780f0`。`tb/riscv_test.h` 对接 MorphCore 的启动入口和退出寄存器，测试程序及其断言直接使用上游源码。15 项是本阶段选取的定向用例。下一阶段 3.8.2 再把这里固定一拍的应答扩展到带等待和错误响应的系统总线。[上游指令测试源码](https://github.com/riscv-software-src/riscv-tests/tree/f163ddfc9b0bf78fb8180012ffcfc93427f780f0/isa)
