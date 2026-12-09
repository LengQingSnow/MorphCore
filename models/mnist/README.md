# 3.10 · 用真实 MNIST 权重驱动片上推理

输入 28×28 手写灰度图，张平成 784 个数。第一层计算 32 个带符号点积，做舍入、ReLU 和饱和。第二层将这 32 个值送入 10 组权重，得到数字 0–9 的整数得分，最大得分所在列就是预测。两个全连接层都不带偏置。工程内保存训练权重、完整软件测试结果、四种模式的串口数据和对应黄金结果。

## 如何复现

在 Windows 的本目录运行。已有校验通过的数据在 cache/mnist.npz。换机器时用 PowerShell 下载：

```powershell
New-Item -ItemType Directory -Force cache
curl.exe --fail https://storage.googleapis.com/tensorflow/tf-keras-datasets/mnist.npz -o cache/mnist.npz
Get-FileHash cache/mnist.npz -Algorithm SHA256
python -B train.py
python -B mnist_model.py evaluate
python -B check_frames.py
python -B mnist_model.py pack int8 0 int8-sample.bin
```

本次运行环境是 Python 3.10.11 和 NumPy 2.2.6。脚本首先检查数据 SHA256 为 `731c5ac602752760c8e48fbffcf8c3b850d9dc2a2aedcf2cc48468fc17b673d1`。用原训练集前 58,976 张训练权重，末尾 1,024 张独立选择量化参数，测试集 10,000 张只测最终准确率。完整训练 14 轮，固定种子 38210，批大小 256，用 Adam 最小化交叉熵。逐轮损失见 training.csv。本次完整权重文件 SHA256 为 `b8749bdd13d0caa4db9d46dfe4118b68d13e4391773b09f564c7908e0ac7c915`。[Keras MNIST 说明](https://keras.io/api/datasets/mnist/) · [本次数据原件](https://storage.googleapis.com/tensorflow/tf-keras-datasets/mnist.npz)

## 整数黄金模型

精度为 b 时，像素 x（0–255）转成 `(x*(2^(b-1)-1)+127)//255`。权重乘本层缩放系数、取最近整数并对称饱和。校准只在预先定义的小范围内选择权重裁剪百分位和第一层右移量，按校准集分类正确数排序。第二层选择能容纳校准分数绝对值的最小右移。精度从第一层过渡到第二层时，隐藏结果存入第二层输入位宽。对于 shift 大于 0 的有符号累加值 s：

```text
rounded = sign(s) * ((abs(s) + 2^(shift-1)) >> shift)
```

右移 0 位直接保留 s；恰好一半时向远离零的方向舍入。第一层压入 [0, 2^(b2-1)-1]，第二层统一压入 [-32768, 32767]。参考程序使用 int64 累加。evaluate 的主路径以 NumPy 整数矩阵乘法计算；check_frames.py 从二进制逐列解包，用 Python 整数逐项点积和 divmod 舍入，独立核对 12 帧共 504 个中间值/得分。

|模式|第一/二层权重宽度|shift1 / shift2|完整软件测试集|单帧字节|
|---|---|---|---:|---:|
|INT4|4 / 4|7 / 0|9,565 / 10,000|26,198|
|INT8|8 / 8|10 / 1|9,650 / 10,000|26,262|
|INT16|16 / 16|20 / 15|9,667 / 10,000|52,390|
|Mixed|8 / 4|14 / 0|9,548 / 10,000|26,198|

同一浮点模型得分为 9,667 / 10,000。各模式的原始尺度、校准与测试统计在 evaluation.json。固定 RTL 样本按测试集索引 0、1、2 选择，对应标签 7、2、1。每个 frames/*.json 含预期隐藏层 32 值、最终 10 值和类别。本目录记录软件黄金结果；整机 RTL 通过情况由 SoC 仿真日志独立确认。

## 如何读 UART 帧

先读 6 字节头：ASCII M、C，版本 1，模式号 0/1/2/3（INT4/INT8/INT16/Mixed），第一层 shift，第二层 shift。随后顺序传入 784 个输入数、形状 784×32 和 32×10 的两层权重。

INT4 每个值用带符号的 1 字节传送；INT8 用 1 字节；INT16 用小端 2 字节。INT8 层按每 4 列一组，每个 k 连续放四个 lane，末组的空列补零。INT4 与 INT16 层按列优先流出，每列依次传 k 个数。Mixed 的输入、第一层权重走 INT8 打包，第二层权重走 INT4 打包。帧长度随模式确定，无长度字段。
