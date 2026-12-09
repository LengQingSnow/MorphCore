# MorphCore 功能规格

本稿记录 V3.0 Phase 3.1 已讨论的 PE 算术规则，供 Python 黄金模型和后续 RTL 共用。

## PE 的三个算术模式

| 模式 | 输入 | 一次运算 | 输出 |
| --- | --- | --- | --- |
| INT4 | 两组输入各含 4 个带符号 4 位数，按相同 lane 配对 | 四路乘积相加 | 带符号 16 位 |
| INT8 | 两个带符号 8 位数 | 一次乘法 | 带符号 16 位 |
| INT16 | 两个带符号 16 位数 | 一次乘法 | 带符号 32 位 |

INT4 的结果是 $r=\sum_{i=0}^{3} a_i b_i$，其中 $a_i$ 和 $b_i$ 是第 $i$ 路操作数。单个乘积在 $[-56,64]$ 内，四项之和在 $[-224,256]$ 内。9 位有符号数的最大值是 255，所以四路总和至少需要 10 位。写到 16 位结果端口时保留符号。

INT8 的结果是 $r=ab$。输入范围是 $[-128,127]$，乘积范围是 $[-16256,16384]$。最大值来自 $(-128)\times(-128)$，因此结果需要 16 位有符号数。

INT16 的结果同样是 $r=ab$。输入范围是 $[-32768,32767]$，最小乘积是 $(-32768)\times32767=-1073709056$，最大乘积是 $(-32768)\times(-32768)=1073741824=2^{30}$。31 位有符号数的最大值是 $2^{30}-1$，因此完整乘积需要 32 位。

表中的位宽是各模式单次结果的编码宽度。若支持三种模式的 PE 共用一条 32 位结果总线，INT4 和 INT8 的 16 位结果须符号扩展到 32 位。

跨次累加属于后续的 Accumulator & Control。两个最大 INT16 乘积相加就得到 $2^{31}$，超过 32 位有符号数的最大值 $2^{31}-1$。累加器位宽和溢出行为留到累加器规格确定。

## INT16 如何复用 4×4 Compute Brick

把每个 16 位操作数拆成 4 个半字节，从最低位到最高位编号 0 到 3。只有第 3 个半字节包含 16 位数的符号位，应按 4 位补码读。第 0、1、2 个半字节都按无符号数读。用 $a_i,b_j$ 表示按这个规则读出的半字节数值，得到

$
a=\sum_{i=0}^{3} a_i 2^{4i},
\qquad
b=\sum_{j=0}^{3} b_j 2^{4j},
\qquad
ab=\sum_{i=0}^{3}\sum_{j=0}^{3}(a_i b_j)2^{4(i+j)}.
$

因此可以用 16 个 4×4 部分积复原完整乘积。每个部分积按自身符号扩展到结果位宽，再左移 $4(i+j)$ 位后相加。多周期 PE 用已有的四个 Brick 分四批完成这些乘法。每批固定一个 $a_i$，四个 Brick 分别乘 $b_0$ 至 $b_3$。

## 黄金模型怎样接收输入

模型以 Python 整数接收原始位串。INT4 每个操作数用 4 个元素表示，元素顺序就是 lane 0 到 3。INT8 和 INT16 每个操作数都用一个整数表示，原始位串范围分别是 <code>0x00</code> 到 <code>0xFF</code> 和 <code>0x0000</code> 到 <code>0xFFFF</code>。模型入口分别是 <code>int4_dot</code>、<code>int8_product</code> 和 <code>int16_product</code>。列表是 Python 调用约定。多周期 PE 的 INT4 输入把 lane 0 放在最低四位，lane 3 放在最高四位。

若原始位串的数值为 $x$，位宽为 $w$，模型按下面这条规则把它读成补码整数 $s_w(x)$。

$$
s_w(x)=
\begin{cases}
x,&0\le x<2^{w-1},\\
x-2^w,&2^{w-1}\le x<2^w.
\end{cases}
$$

例如，INT8 的输入位串 <code>0xE5</code> 按无符号数读是 229，按 8 位补码读是 $229-256=-27$。模型先解码，再做完整乘法或乘加。它用这条独立的算术定义来核对 RTL 的部分积拼接、符号处理和移位。

| 模式 | A 输入 | B 输入 | 模型结果 | 结果位串 |
| --- | --- | --- | ---: | --- |
| INT8 | <code>0xE5</code> | <code>0x1D</code> | −783 | <code>0xFCF1</code> |
| INT8 | <code>0x80</code> | <code>0x80</code> | 16,384 | <code>0x4000</code> |
| INT4 | 四个 <code>0x8</code> | 四个 <code>0x8</code> | 256 | <code>0x0100</code> |
| INT4 | 四个 <code>0x8</code> | 四个 <code>0x7</code> | −224 | <code>0xFF20</code> |
| INT16 | <code>0xFFE5</code> | <code>0x001D</code> | −783 | <code>0xFFFFFCF1</code> |
| INT16 | <code>0x8000</code> | <code>0x8000</code> | 1,073,741,824 | <code>0x40000000</code> |
| INT16 | <code>0x8000</code> | <code>0x7FFF</code> | −1,073,709,056 | <code>0xC0008000</code> |

Python 返回带符号整数。测试平台按原始位串读取 RTL 结果时，INT4 和 INT8 的 16 位结果用 <code>result &amp; 0xFFFF</code> 编码，INT16 的 32 位结果用 <code>result &amp; 0xFFFFFFFF</code> 编码。输入超出位宽或 INT4 的 lane 数不等于 4 时，模型抛出 <code>ValueError</code>。

## 多周期 PE 的时序接口

<code>reconfigurable_pe_multicycle</code> 的两个输入都是 16 位原始位串，结果是 32 位有符号数。<code>mode</code> 为 2 位，<code>00</code> 选择 INT4，<code>01</code> 选择 INT8（只取低字节），<code>10</code> 选择 INT16，<code>11</code> 为保留码，在这个原型中返回 0。

- **E0 接收。** <code>in_valid</code> 和 <code>in_ready</code> 在上升沿同时为 1 时锁存 A、B 和模式，并清零本次乘法的中间和。一次只处理一笔，忙时 <code>in_ready=0</code>。
- **E1 或 E4 交付。** INT4、INT8 和保留码在 E1 沿后给出结果；INT16 在 E1 至 E4 依次算四批，在 E4 沿后交付旧中间和加上最后一批的结果。<code>result</code> 与 <code>out_valid</code> 同时有效，<code>out_valid</code> 保持一拍。结果交付后恢复 <code>in_ready</code>，下一上升沿可收新的请求。
- **复位。** <code>rst_n</code> 为低时 <code>in_ready=0</code>；复位覆盖上升沿时清空在途运算、<code>result</code> 和 <code>out_valid</code>。

这个原型假设下游每拍都能接收结果。阵列级的输出反压留到阵列接口设计。

## 跨事务累加与任务控制

<code>morphcore_mac</code> 复用一个多周期 PE。一个任务代表一个输出元素，任务长度 $T$ 是需要累加的完整 PE 结果个数。这个原型支持 $1\le T\le16$，任务期间使用同一精度。INT4 的一笔 PE 结果已经包含四路乘积之和。

- **启动。** <code>start_valid</code> 与 <code>start_ready</code> 在上升沿同时为 1 时，锁存 <code>start_mode</code> 和 <code>term_count</code>，清零累计值与计数。<code>start_ready</code> 只在空闲、非复位、长度合法且模式为 INT4、INT8 或 INT16 时为 1。
- **送入运算项。** 从启动后的下一上升沿起，<code>in_valid</code> 和 <code>in_ready</code> 同时为 1 就接收一笔 A、B。已接收 $T$ 笔后，<code>in_ready=0</code>。PE 可以在同一上升沿接收新的运算项，同时让外层累加器消费上一笔结果。
- **累加和交付。** PE 的每个有效结果先符号扩展到 36 位，再加到累计值。收到第 $T$ 个有效结果时，<code>result</code> 和单拍 <code>out_valid</code> 同时有效。结果下游可每拍接收。
- **复位。** <code>rst_n</code> 为低时两路 <code>ready</code> 都为 0。复位覆盖上升沿时取消进行中的任务，清空累计值、计数和输出。

最多累加 16 个结果时，最坏的 INT16 正向总和为 $16\times2^{30}=2^{34}$。35 位有符号数的最大值是 $2^{34}-1$，因此使用 36 位有符号结果，保留完整数学值。两笔 <code>0x8000</code> 乘 <code>0x8000</code> 的任务应输出 <code>0x080000000</code>，16 笔应输出 <code>0x400000000</code>。

## 2×2 输出驻留阵列

<code>morphcore_array_2x2</code> 接收逻辑形状为 $2\times K$ 的 A 和 $K\times2$ 的 B，输出一组 $2\times2$ 的 C。四个 <code>morphcore_mac</code> 分别在本地累计 $C_{ij}=\sum_{k=0}^{K-1} A_{ik}B_{kj}$。输入 <code>a_row0</code> 和 <code>a_row1</code> 按行广播，<code>b_col0</code> 和 <code>b_col1</code> 按列广播。输出 <code>c00</code>、<code>c01</code>、<code>c10</code>、<code>c11</code> 各为 36 位有符号数。

| 模式 | 合法的逻辑元素数 <code>k_elements</code> | 四个 MAC 各自收到的运算项数 |
| --- | --- | --- |
| <code>00</code> INT4 | 1–64 | $T=\lceil K/4\rceil$，每笔从低四位起依次打包四个元素，尾笔超出 $K$ 的 lane 在阵列内部置零 |
| <code>01</code> INT8 | 1–16 | $T=K$，每笔使用低八位 |
| <code>10</code> INT16 | 1–16 | $T=K$，每笔使用完整 16 位 |

- **启动。** <code>start_valid</code> 与 <code>start_ready</code> 同时为 1 的上升沿，四个 MAC 一起启动。阵列仅在空闲、结果缓冲为空、非复位、模式和 $K$ 合法时给出 <code>start_ready</code>。
- **输入。** 四个 MAC 都可接收时，阵列给出 <code>in_ready</code>。<code>in_valid</code> 与 <code>in_ready</code> 同时为 1 的上升沿，四个 MAC 同时接收一笔行列输入。
- **输出。** 四个结果一起存入一组输出寄存器。<code>out_valid</code> 和四个结果保持有效，直到 <code>out_ready</code> 为 1 的上升沿接收。等待中的结果占用缓冲，接收后可以在下一上升沿启动新任务。
- **复位。** <code>rst_n</code> 为低时两路输入 <code>ready</code> 均为 0。复位覆盖上升沿时取消正在计算的任务及缓冲里的结果。

## 参数化阵列与 4×4 顶层

<code>morphcore_array</code> 支持 <code>DIM=2</code> 或 <code>DIM=4</code>，复用 $\mathrm{DIM}^2$ 个 <code>morphcore_mac</code>。<code>morphcore_array_4x4</code> 把此参数固定为 4，计算 $4\times K$ 的 A 乘以 $K\times4$ 的 B。任务、输入、输出握手以及 K 的范围和尾项遮罩沿用上一节。

- <code>a_rows</code> 和 <code>b_cols</code> 各为 $\mathrm{DIM}\times16$ 位。第 $r$ 行 A 在 <code>a_rows[16*r+:16]</code>，第 $c$ 列 B 在 <code>b_cols[16*c+:16]</code>。
- <code>c_tile</code> 为 $\mathrm{DIM}^2\times36$ 位。$C_{rc}$ 在 <code>c_tile[36*(r*DIM+c)+:36]</code>，每段按独立的 36 位二补码解释。4×4 时输出共 576 位，$C_{00}$ 在最低位段，$C_{33}$ 在最高位段。
- 4×4 每笔有效输入将四行 A 和四列 B 广播到 16 个 MAC。这 16 个 MAC 在同一上升沿接收，算完后把结果整组锁存，直到 <code>out_valid</code> 和 <code>out_ready</code> 同时为 1 的上升沿交付。

## 4×4 跨 K 块累加（Phase 3.5.3）

`morphcore_k_accumulator` 接收一个 4×4 输出 tile 的计算任务。任务经 `start_valid && start_ready` 接收，锁存 `start_mode[1:0]`、`k_total[9:0]` 和 `bias_tile[511:0]`。合法 K 是 1–784，支持 INT4、INT8、INT16。偏置按行优先打包为 16 个有符号 32 位值，每个输出单独取对应偏置。

- 阵列接口沿用 `in_valid/in_ready` 和 64 位 `a_rows/b_cols`。每个内部块使用当前剩余 K 和单块上限的较小值。INT4 的上限为 64 个逻辑元素，每笔打包四个元素，最后一拍沿用阵列尾项遮罩。INT8、INT16 的上限均为 16 个逻辑元素。
- 每块返回 16 个 36 位有符号部分和。外层每拍合并一行的四个部分和，四拍合并整块，随后推进剩余 K。所有块结束后，用同一组加法器给每个输出加一次符号扩展后的偏置。
- `c_tile[767:0]` 包含 16 个有符号 48 位值。槽位 `c_tile[48*(4*r+c)+:48]` 对应输出 `C[r][c]`。结果在 `out_valid && out_ready` 的上升沿交付，在反压期间保持。此接口输出全精度整数和，后续量化可消费这一结果。
- 低有效复位在上升沿清除在途任务和待交付结果，复位期间 `start_ready`、`in_ready`、`out_valid` 均为低。

本文依据《MorphCore 第三阶段正式学习计划 V3.0》和本次对 PE 位宽、符号及握手的讨论。
