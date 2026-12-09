# Phase 3.7.1 · INT8 GEMM 调度器

顶层为 `morphcore_npu_gemm`，使用现有 4×4 INT8 阵列和一颗 SRAM22。运行时接受 `1 ≤ M,N ≤ 1024`、`1 ≤ K ≤ 784` 的任务。任务通过 `job_valid && job_ready` 接收，A、B 的基址需要按 4 字节对齐。

## 矩阵数据怎么放

外部读接口每次返回一个 32 位字。从最低字节到最高字节依次放第 0 到第 3 个 INT8 槽。对于第 `mt` 个 A 行块、第 `nt` 个 B 列块和项号 `k`：

| 地址 | 四个字节 |
|---|---|
| `job_a_base + 4*(mt*K + k)` | `A[4*mt+0,k]` 到 `A[4*mt+3,k]` |
| `job_b_base + 4*(nt*K + k)` | `B[k,4*nt+0]` 到 `B[k,4*nt+3]` |

读请求与响应各用一组 `valid/ready` 信号。外部存储在请求握手后返回对应数据，响应在握手前保持稳定。调度器会屏蔽 M、N 尾块的无效字节。K 为奇数时，它会在内部补最后一项的零，省去无效外部读取。

## 计算和输出

行块外循环，列块内循环。每个 4×4 输出块从 `k=0` 起，每两项用阵列算一次。阵列算当前两项时，DMA 可以往另一个缓冲区搬下一组。16 个部分和驻留在调度器中。每个 INT8 乘积的绝对值最多为 16,384，因此 `K≤784` 的精确整数和用 25 位有符号数容纳，输出时符号扩展到 48 位。

`result_valid && result_ready` 交付一个 `(result_row, result_col, result_data)`，块内按行优先。最后一个结果被接收后，`job_done` 置位。非法任务参数、地址溢出或存储器响应错误通过 `job_error` 报告，下一次接受任务时刷新完成状态。

## 复现

在 Ubuntu 运行 RTL 测试和 Python 对照。

```bash
bash /mnt/e/Workspace/OpenROAD/2_MorphCore/experiments/sram22_array_int8/test-mmio.sh gemm
```

以 Sky130HD 和 10 ns 约束生成独立的后端结果。

```bash
export MORPHCORE_ARTIFACT_DIR=/mnt/e/Workspace/OpenROAD/2_MorphCore/experiments/sram22_array_int8/artifacts_gemm
bash /mnt/e/Workspace/OpenROAD/2_MorphCore/experiments/sram22_array_int8/run-finish.sh finish \
  DESIGN_CONFIG=/morphcore/experiments/sram22_array_int8/config_gemm.mk
```

## 2026-12-02 验收结果

SiliconCrew 本地仿真和独立 Python 黄金模型逐项核对通过，共 84 个结果。覆盖正负抵消、三维尾块、用合成输入模拟 MNIST 首层矩阵尺寸、K=1 以及结果端反压。详见 artifacts_gemm/siliconcrew.log。

Sky130HD TT、1.80 V、25 °C、10 ns 的最终结果在 artifacts_gemm/eco/results/sky130hd/morphcore_npu_gemm/tt_10ns/ 下。用 repair_gemm_physical.tcl 在原详细布线版图修复四条天线网络和一处 li1 违规，再重新填充、提取寄生参数并生成 GDS。修复后 setup 最差裕量 +0.8016 ns，hold 最差裕量 +0.0821 ns，两项 TNS 均为 0。OpenROAD 全版图几何检查和天线检查均为 0。SRAM 的 din[31]、din[26]、din[3]、din[25]、din[28] 仍超过 0.351 ns 转换时间上限。详见 artifacts_gemm/eco/sram-physical-check.log 和 artifacts_gemm/eco/final-drc.log。
