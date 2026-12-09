# MorphCore · 3.8.4 外设与 3.8.5 裸机驱动

2026-12-02，使用项目本地 SiliconCrew 的 run_simulation 工具调用 Icarus Verilog。65 笔 MMIO 请求全部得到一次响应，273 次检查通过。RISC-V GCC 13.2.0 把驱动编译为 ELF32 RISC-V 目标文件，代码 376 字节。

## 复现和证据

从项目 WSL 终端运行以下两条命令。第一条编译外设 RTL 并在引脚和总线上施加激励，第二条将软件驱动交叉编译成 Ibex 可用的目标文件。

```bash
cd /mnt/e/Workspace/OpenROAD/2_MorphCore/experiments/soc_peripherals
bash simulate.sh
bash build-driver.sh
```

- RTL 位于 `../../rtl/peripherals/morphcore_peripherals.sv`；用例位于 `tb_peripherals.sv`。
- SiliconCrew 的编译命令、运行命令和完整输出在 `results/siliconcrew.log`。查找末尾的 `MORPHCORE_PERIPHERALS_PASS transactions=65 checks=273`。
- 软件接口在 `../../firmware/drivers/peripherals.h` 和 `peripherals.c`。GCC 的 ELF 头、大小与导出函数在 `results/driver-build.log`。本目录覆盖外设级仿真和驱动交叉编译，整机的中断入口与 Ibex 软件测试由 SoC 集成实验记录。

## 先看一个字符是怎么出去的

CPU 先读 UART STATUS 的 bit0。读到 1，表示发送器空闲。CPU 把 0xA5 写进 TXDATA，外设在 `req_i && gnt_o` 的上升沿接受写入。下一拍 `valid_o` 通知 CPU 这笔写已经办完。

这个时候字符刚开始在线上走。引脚先拉低一位，随后依次发 bit0 到 bit7，末尾拉高一位。比如 0xA5 的数据位顺序是 1、0、1、0、0、1、0、1。总共 10 位，写响应已经返回期间仍会看到 TX_READY=0。

DIV 表示每个串行位占多少个系统时钟。测试写 DIV=8，每帧占 80 拍；在 100 MHz 时设置 DIV=868，波特率约 115207 bit/s。测试台自己在输出引脚的各个位中心采样并还原 0xA5 和 0x5A。接收测试则在输入引脚送出串行位，经双触发器同步、半位确认起始沿、整位采样和停止位检查，最后从 RXDATA 读回 0x96。

## 寄存器地址

寄存器使用 32 位、字对齐地址。四位 `be_i` 对应四个字节。所有成功写响应和错误响应的读数据均是 0。未知地址、无效方向和保留位检查失败会返回总线错误。

| 绝对地址 | 名称 | 行为 |
| --- | --- | --- |
| 0x20000000 | UART TXDATA | 只写，低字节有效。忙时写入返回错误，软件先查 TX_READY |
| 0x20000004 | UART RXDATA | 只读。一次成功的低字节读取消费一个字符；空时读取返回错误 |
| 0x20000008 | UART STATUS | bit0 TX_READY，bit1 RX_VALID，bit2 OVERRUN，bit3 FRAME_ERROR，bit4 RX_BUSY。bit2、3 写 1 清除 |
| 0x2000000C | UART DIV | 4–65535，复位 868，收发空闲时可改。主机待固件配置完成后开始发送 |
| 0x20001000 | GPIO OUT | 低 8 位可读写；仅低字节使能时更新引脚 |
| 0x20001004 | GPIO IN | 只读，低 8 位为经双触发器同步后的外部输入 |
| 0x20002000 | TIMER COUNT | 32 位读写，支持按字节写，启动后每拍加一 |
| 0x20002004 | TIMER COMPARE | 32 位读写，递增后的 COUNT 正好等于 COMPARE 时置 pending |
| 0x20002008 | TIMER CTRL | bit0 计数使能，bit1 中断输出使能。两位可分别控制 |
| 0x2000200C | TIMER STATUS | bit0 pending，写 1 清除；同拍新匹配优先保留 |
| 0x20003000 | IRQ PENDING | bit0 DMA 完成，bit1 DMA 错误，bit2 NPU 完成。记录各输入上升沿，写 1 清除；同拍新事件优先 |
| 0x20003004 | IRQ ENABLE | 上述三个源的输出使能位；屏蔽期间仍可记录事件 |
| 0x30000000 | DMA SRC | 源字节地址，按字节使能更新 |
| 0x30000004 | DMA DST | 目标字节地址，按字节使能更新 |
| 0x30000008 | DMA WORDS | 按 32 位字计数 |
| 0x3000000C | DMA START | 空闲时向 bit0 写 1，输出一拍启动脉冲；忙时重复启动或改描述符均产生总线错误 |
| 0x30000010 | DMA STATUS | bit0 BUSY，bit1 DONE，bit2 ERROR，来自 DMA 控制器 |

接收器可保存一个未读取字符。第二个完整帧到来时，如果旧字符尚未取走，保留旧字符并置 OVERRUN。停止位为低的帧会被丢弃并置 FRAME_ERROR。读靠后到达而发生溢出时，软件可先写 1 清除标志，再读旧字符，并让对端重新传输受影响的数据。

## 定时器和完成通知

在测试中，COUNT 被设为 0xfffffffc，COMPARE 被设为 1。打开计数和中断后，COUNT 越过 0xffffffff，递增到 1 时触发 `timer_irq_o`。关闭 bit1 会撤销中断输出，STATUS 仍保留事件。软件用 W1C 明确确认。安排下一次中断时可以写入新的 COMPARE。

DMA 与 NPU 的 DONE 可保持多个时钟。IRQ PENDING 检测上升沿，因此软件清除事件后，即使外部 DONE 仍为高，也不会重复进同一次中断。某个已使能位还在 PENDING 时，`external_irq_o` 就为高。整机中 Ibex 的 timer 和 external 两根中断输入分别接这两根线。

## 软件怎样使用

`mc_uart_write` 和 `mc_uart_read` 接受有限的轮询次数。超时返回 MC_IO_TIMEOUT，接收错误返回 MC_IO_ERROR。以每位 868 拍发送一个字符时，需要给下一次写提供足够的等待预算。如果需要测绝对时间，读取 Timer COUNT；轮询次数还受 CPU 指令和总线等待影响。

`mc_dma_start(src,dst,words)` 先检查字对齐、非零长度、末字地址是否溢出以及 BUSY 状态，然后写描述符并提交 START。`mc_dma_wait(limit)` 在有限次数内读取 DONE/ERROR。这样 CPU 提交后可以先做别的工作，也可以在 IRQ ENABLE 中使能 DMA 完成，再由中断程序确认。

在外设级实验中，DMA 状态端口由测试台控制，以单独检查寄存器协议。真实 DMA 的数据搬运已由 3.8.2 用真实 CPU 和 DMA 验证；CPU 写这些寄存器后进行搬运的完整证据，需从整个 SoC 的固件和仿真日志查看。
