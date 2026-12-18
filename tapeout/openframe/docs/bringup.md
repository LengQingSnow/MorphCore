# OpenFrame I/O and boot test · 引脚与启动自检

[Full ZIP](https://github.com/LengQingSnow/MorphCore/releases/download/openframe-50mhz-20261218/MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip) · [完整交付包](https://github.com/LengQingSnow/MorphCore/releases/tag/openframe-50mhz-20261218)
Paths in code refer to the unpacked archive. 文中所列路径以解压后的交付包为准。

[44 GPIO configurations](../verilog/dv/gpio_modes.csv) · [Core ports](../verilog/dv/pin-map.csv) · [User wrapper](../verilog/rtl/openframe_project_wrapper.v) · [Full-frame testbench](../verilog/dv/tb_openframe.sv) · [Firmware](../firmware/apps/main.c)

## Boundary

Use the OpenFrame GPIO indices in this table. Translate them through the platform's package pinout before making a board. The carrier supplies its pad ring, pad supplies and reset circuitry. The design's digital power and ground are `vccd1` and `vssd1`. The user reset path runs from the frame's `resetb_l` through `u_resetbuf` into `mprj.rst_ni`. The analog supply ramp, bond wires and board are outside the digital simulation.

| Port | GPIO index | Mode |
|---|---|---|
| clk_i | 0 | Input, rising edge |
| gpio_i[0] through gpio_i[7] | 2, 3, 36, 5, 39, 6, 7, 8 in that order | Inputs |
| gpio_o[0] through gpio_o[7] | 9 through 16 | Push-pull outputs |
| uart_rx_i | 37 | Pulled-up input, host TX connects here |
| uart_tx_o | 40 | Push-pull output, host RX connects here |
| Unused | 1, 4, 17–35, 38, 41–43 | Mode 0 |
| Active-low reset | Dedicated reset | Separate from the 44 GPIOs |

GPIO 37 uses `CF_gpio_config.MODE_INPUT_PU`. DM is 111 and the weak output drives a pull-up. The receiver remains enabled. Check [the IP source](../ip/CF_gpio_config/rtl/CF_gpio_config.v) when interpreting the output-enable bit.

## Digital stimulus and observations

Use the supply, reset and I/O requirements supplied for the selected carrier. For the digital checks use the following sequence.

1. Apply the input clock, assert reset, and check that the eight GPIO outputs read 0 and TX idles high. Exercise a walking one on the eight inputs. Then set `gpio_i[7:0]` to `0x3c`. This sets GPIO 36, 5, 39 and 6 high. Release reset.
2. Receive UART 8N1. The boot firmware sets 32 clocks per bit. At 50 MHz the bit period is 640 ns, or 1,562,500 baud. At any alternate clock frequency use the actual frequency divided by 32.
3. Look for `gpio_o=0x51`. The firmware reads the GPIO bus, copies 12 activation bytes and 24 weight bytes by DMA, asks the NPU to compute a 2×3 by 3×5 product, and compares all ten results against the CPU calculation. The signed values should be 9, 5, 4, 7, 12, 3, −2, 35, −10 and −24. The separate dot-product tests exercise all three operand modes.
4. Compare the [exact UART transcript](../verilog/dv/reference-uart.txt). A firmware error may print `FAIL` and a code, with `0xee` on the output bus. The pass sequence is

```text
GPIO 0000003c
GEMM 00000009 00000005 00000004 00000007 0000000c 00000003 fffffffe 00000023 fffffff6 ffffffe8
BOOT OK
```

5. After the first binary credit byte `0xe1`, the test waits two bit times and sends a 32-byte block. Indices 0 through 5 contain `4d 43 01 01 00 00`. The remaining bytes use `0xa5 XOR index`, numbered from zero. The second credit confirms consumption of this block. Boot verification ends there. This transaction covers the start of the inference protocol. A complete image classification needs the remaining blocks and a reference result.

## Reproducible ROM

The CPU starts in a ROM implemented as logic. The included soc.bin (`firmware/soc.bin`) is a verification reference. Booting the chip does not require uploading it over UART. To compare the actual case table in the submitted RTL with a fresh build use the following commands from the root of this archive. Choose a fresh output directory.

```sh
python3 -B firmware/compare_image.py
bash firmware/rebuild.sh ../morph-fw-test
python3 -B firmware/compare_image.py ../morph-fw-test/soc.bin
```

The reference build used RISC-V GCC 13.2.0 with the flags in [rebuild.sh](../firmware/rebuild.sh). Its build log (`firmware/build.log`) lists the executable sizes. The 4,288 bytes update the used part of a 4,096-word ROM. Every byte in the remaining range reads as zero. A changed firmware image requires a new RTL and physical implementation.

## 中文速查

表内的数字对应 OpenFrame 的 GPIO 编号。做测试板时还要对照所选封装的引脚表。给 GPIO 0 输入时钟，在复位期间把八位输入设为 `0x3c`，其中 GPIO 36、5、39、6 为高。释放复位后，在 GPIO 9 至 16 上按位读取 `0x51`，再从 GPIO 40 接收启动信息。50 MHz 时选择 1,562,500 波特、8 位数据、无校验、1 位停止位。若改变时钟频率，串口波特率也会按时钟频率除以 32 改变。

串口依次打印 GPIO 读数、十个矩阵结果和 `BOOT OK`。随后 FPGA 或上位机收到首个二进制字节 `0xe1`，再从 GPIO 37 发入上文的 32 字节测试块。收到第二个 `0xe1` 说明首块已接收。该启动测试覆盖 DMA、矩阵计算、三档点积和串口流控。完整推理需要另行发送后续数据。
