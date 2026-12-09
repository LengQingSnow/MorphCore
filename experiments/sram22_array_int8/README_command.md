# 3.7.4 · NPU MMIO 寄存器与 START 规则

顶层 morphcore_npu_command 接收 32 位对齐的字节地址。下表列的是相对 NPU 的偏移。SoC 集成时再由总线译码映射基址。一次只处理一笔请求，所有响应保持到 rsp_valid 和 rsp_ready 同时有效。写寄存器按 req_wstrb 更新对应字节。

| 偏移 | 寄存器 | 访问 | 字段 |
|---|---|---|---|
| 0x000 | CONTROL | W | bit 0 写 1 提交 START。写 0 是空操作 |
| 0x004 | STATUS | R | bit 0 BUSY，bit 1 DONE，bit 2 ERROR |
| 0x008 | MODE | R/W | [2:0] opcode，[5:4] 输出精度，[8] bias，[9] ReLU，[10] stride2，[11] pad，[12] argmax |
| 0x00C | INPUT_BASE | R/W | GEMM 的 A 或卷积/池化输入的外部字节地址 |
| 0x010 | WEIGHT_BASE | R/W | GEMM 的 B 或卷积权重的外部字节地址 |
| 0x014 | GEMM_MN | R/W | [10:0] M，[26:16] N |
| 0x018 | GEMM_K | R/W | [9:0] K |
| 0x01C | CNN_HW | R/W | [7:0] H，[23:16] W |
| 0x020 | CNN_CHANNELS | R/W | [9:0] Cin，[26:16] Cout |
| 0x024 | QUANT | R/W | [15:0] 无符号缩放乘数，[21:16] 右移位数 |
| 0x028 | RESULT_DIMS | R | [10:0] 行数或输出 H，[26:16] 列数或输出 W |
| 0x02C | CLASS | R | [31] 结果有效，[10:0] 最大得分的列号 |
| 0x030 | OUTPUT_OFFSET | R | 结果区首地址，固定为 0x420 |
| 0x034 | BIAS_TOP_OFFSET | R | 第 0 列的偏置地址，固定为 0x7FC |
| 0x420–0x7FC | SRAM 数据区 | R/W | SRAM 字 8 至 255，沿用已有的结果打包与偏置布局 |

opcode 为 0/1/2/3/4 时依次表示 1×1 卷积、3×3 卷积、最大池化、平均池化、GEMM。GEMV 用 opcode 4 且 M=1。精度 0/1/2 分别是 INT4/INT8/INT16 输出，GEMM 和卷积仍接收有符号 INT8。量化乘数和移位在同一个任务内共享。池化用 INT8、步幅 2，Cin=Cout。Argmax 只用于单行 GEMM。描述符里的保留位写 0。

空闲且 CONTROL 的低字节被选中时，写 bit 0=1 接受一笔任务。该握手立即置 BUSY，清除上一笔的 DONE、ERROR、结果尺寸和分类结果，并锁定本次使用的寄存器值。任务运行期间可以读寄存器和查询 STATUS。重复 START、写描述符及访问 SRAM 返回当前 MMIO 请求的错误，运行中的任务继续执行。START 不排队。未对齐、未映射地址、读 CONTROL 及写只读寄存器也返回 MMIO 错误。CONTROL 中被字节掩码选中的保留位写 1 返回错误。精度、维度等任务参数不合法时，已收到的 START 有正常总线响应，任务以 STATUS.ERROR 结束。DONE 和 ERROR 保留到下一次成功提交 START 或复位。

完成后读取结果区。GEMM 的每一行或 CNN 的每个输出像素从新的 32 位字开始，较小的列号或通道号放低位，尾部补零。第 j 列/输出通道的偏置是 32 位补码，地址为 0x7FC−4j。任务启动后发生读错误时，SRAM 中可能已有部分写入，软件以 STATUS.DONE 为准。GEMM 按 3.7.1 的 A/B 分块布局读取，卷积和池化输入用 NHWC，卷积权重用 HWIO。

## 复现与验收

在 Ubuntu 运行以下命令。脚本使用已安装的 SiliconCrew 本地仿真工具调用 Icarus Verilog，再对照独立 Python 黄金模型。

    bash /mnt/e/Workspace/OpenROAD/2_MorphCore/experiments/sram22_array_int8/test-command-siliconcrew.sh

日志保存在 artifacts_command/siliconcrew.log。验收覆盖 2×3 乘 3×5 的 GEMM、带填充和步幅 2 的 3×3 卷积、单行 GEMV 的 Argmax，以及注入访存错误后重提 GEMM。忙时拒绝重复 START、描述符写入和 SRAM 访问，原 GEMM 只执行一次。共核对 18 个 SRAM 字，涵盖 37 个输出值。
