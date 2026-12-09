# 3.7.2 · 神经网络后处理和 SRAM 写回

顶层是 morphcore_npu_post，复用 3.7.1 的 INT8 GEMM 与单颗 SRAM22。每个 48 位输出按行列坐标处理，最后写成 INT4、INT8 或 INT16。后处理输出精度由任务配置决定，乘加部分沿用 3.7.1 的 INT8 数据路径。

## 算术约定

1. 将有符号 32 位偏置与有符号 48 位累加值扩展后相加，保留 49 位得分。开启 ReLU 时把负分数改成 0，关闭时原值通过。
2. 用整任务共享的无符号 16 位 multiplier 和 0～63 的 shift 换算刻度。先乘 multiplier，再除以 2^shift。取最近的整数，正负半刻度均向离零的方向舍入，例子是 1.5 到 2，-1.5 到 -2。
3. 按有符号补码范围限幅。INT4 为 -8～7，INT8 为 -128～127，INT16 为 -32768～32767。
4. 单行任务可开启 Argmax。它比较激活后的 49 位有符号分数，列号从 0 开始，相同分数选列号较小者。class_valid 在任务完成后亮起，在下一个任务被接收时清除。分类层要保留负数分数时关闭 ReLU。

例如累加值为 101，偏置为 5，ReLU 开启，multiplier=3，shift=3，输出选 INT8。结果是 round((101+5)*3/8)=40，40 在 INT8 范围内。

## SRAM 地址和任务协议

| SRAM 字索引 | 用途 |
|---|---|
| 0～7 | 输入双缓冲 |
| 从 8 向上 | 量化结果，逐行从一个新字开始 |
| 255 向下 | 启用偏置时，第 j 列的有符号偏置由主机预先写到 255-j |

一个字有 32 位，可放 8 个 INT4、4 个 INT8 或 2 个 INT16。列号小的元素放在低位。行末填零，INT4 的最后一个元素可以单独占一个字节的低半部分。结果字地址等于 8 + row*ceil(N/每字元素数) + floor(col/每字元素数)。由于 SRAM 的写掩码以字节为单位，INT4 先把相邻两个半字节合成一个字节。

主机接口的 host_req_addr 是字索引，支持准备偏置和读回量化结果。任务期间主机等待，避免与阵列争用单口 SRAM。输出用字数加上偏置用字数必须不超过 248，超限会报 job_error，DMA 还未开始。DMA 在运行中出错时，已经提交的 SRAM 写入会保留，主机等到 job_done 再读取一批完整结果。Argmax 只接受 M=1。外部 A/B 读口仍采用 3.7.1 的块布局。写回采用行优先打包，送入下一笔 GEMM 前需由上层按 A/B 接口组织数据。

## 复现

在 Ubuntu 运行算术和集成回归。算术测试逐个比较 Python 生成的向量，集成测试检查通过主机口读回的每个 SRAM 字。

    bash /mnt/e/Workspace/OpenROAD/2_MorphCore/experiments/sram22_array_int8/test-mmio.sh requant
    bash /mnt/e/Workspace/OpenROAD/2_MorphCore/experiments/sram22_array_int8/test-mmio.sh post

以 Sky130HD、10 ns 运行布局布线。

    export MORPHCORE_ARTIFACT_DIR=/mnt/e/Workspace/OpenROAD/2_MorphCore/experiments/sram22_array_int8/artifacts_post
    bash /mnt/e/Workspace/OpenROAD/2_MorphCore/experiments/sram22_array_int8/run-finish.sh finish \
      DESIGN_CONFIG=/morphcore/experiments/sram22_array_int8/config_post.mk
