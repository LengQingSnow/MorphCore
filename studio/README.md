# MorphCore Studio · 从手写数字到 Ibex/NPU 的真实 UART 结果

在 Windows 双击同目录的 **Start-Studio.cmd**，或在 PowerShell 进入本目录执行下面这条命令。浏览器会打开本机的 127.0.0.1:8719，按 Ctrl+C 可以停止服务。页面从本地读取权重、样本与前端资源。

~~~powershell
python -B studio.py --open
~~~

页面左边先选一张固定 MNIST 样本，或者点“清空画板”后在中间写一个数字。原图是 28×28 的单通道灰度图，屏幕上放大显示。选好精度后点“运行 SoC 推理”。右边的“RTL 预测”取自固件返回的 CLASS，十条柱子显示有符号的类别得分，竖线左边代表负数。黄金模型和已知 MNIST 标签分别显示。手写图没有手工录入的真值标签。

如果只想看教学记录，点 UART 面板的“查看已保存的演示”。页面会读取本目录 evidence/drawn-mixed 中的原始像素和真实 RTL 结果，并标记“已保存”。再次点运行会提交新任务。输入时先启动 Docker Desktop，并确认 OpenROAD-Ubuntu-22.04 能使用已经构建的 morphcore-ibex:3.8.1 镜像。Windows Python 需要 NumPy；发行版和 Python 无需互相安装依赖。

## 一张图经过了哪些步骤

1. 画板将指针坐标变成 28×28 个 0–255 整数像素，相邻位置插值连线。手写输入按画板上的位置直接送入模型；把字写在画板中间有助于贴近 MNIST 的图像分布。固定图来自带 SHA-256 验证的官方测试集。
2. Python 使用项目已有的 784→32→10 权重与校准文件，按该档精度量化像素及权重，生成同一个二进制帧。Mixed 的第一层用 INT8 主阵列，第二层用 INT4 点积。INT16 层使用同一可重构 PE 的多周期乘法。具体字节序、输出舍入和权重铺排见 [模型说明](../models/mnist/README.md)。
3. 独立的整数黄金模型直接解开这份二进制帧计算预期的 32 个隐藏层数值、10 个最终得分和类别。每次点击单独建立 runs/日期-时间-随机号/，保存像素、帧、实际调用参数及哈希。
4. Windows 后端用 wsl.exe 调用项目自己的 experiments/soc_system/run.sh infer，传入帧和该次结果目录。该脚本在 Linux 中启动已编译的 Verilator 仿真，首次需要构建。Ibex 启动后执行固件，通过 UART 接收输入与权重，经系统总线提交 NPU 运算，再把隐藏层、得分、类别和计数器写回 UART。
5. 返回后，界面从 uart.log 核对字段个数、8 位十六进制格式、补码符号、类别及 INFER OK，再逐项比对整数黄金模型。应用出错会显示后端退出码或具体解析错误。完整日志和本轮 result.json 均保存在本地目录。

## 读懂系统监视器

|字段|固件实际取数的范围|
|---|---|
|SoC 周期|由固件分别在开始读 784 个输入前、两层完成后读取计数器并取差，含窗口内的 CPU、UART 数据接收、DMA、NPU 与等待开销。UART 打印结果在窗口之后。|
|主阵列任务忙周期|主阵列命令控制器 job_busy 拉高的拍数。独立点积扩展的工作在总周期中，未并入这个局部计数。|
|存储等待、总线等待|前者累计主阵列请求等授权或等返回的拍数；后者累计总线上至少一个主设备请求尚未获准的拍数。多设备可以同时等，两项也可能重叠。|
|主阵列 MAC 数|成功完成的主阵列 GEMM 累加有效 M×N×K。混合模式的点积层单独执行。|
|DMA 字节|DMA 作为主设备完成的成功写响应数 × 4 字节。|
|主阵列利用率（整段推理）|主阵列有效 MAC 数 ÷（16 个 PE × 整段推理周期）。这个值统计包含 CPU 及串口开销的整段时间。|
|按 100 MHz 折算|SoC 周期 × 10 ns，单位换成 ms。这里的 100 MHz 是目标时钟。|
|电脑仿真墙钟|从本地启动 WSL 脚本到它退出的真实时间，可能包含 Docker 启动和首次构建。|
|CPU 执行固件|本次 UART 日志中的 BOOT OK。|

六项硬件计数器的来源见 firmware/apps/inference.c、rtl/soc/morphcore_npu_device.sv 和 rtl/soc/morphcore_soc.sv。各次读取经 MMIO 顺序进行。当前六项数据没有能量计数；计算 Energy/Inference 还要取得同一版本、同一负载通电窗口下的平均功耗。

## 一次额外的手写图验收

这次测试从空白画板开始，在真实 Edge 浏览器注入鼠标按下、移动和松开事件，画了一个“2”，选择 Mixed 后点击运行。输入独立于三张固定样本。模型两层的输出经 CPU 和系统总线回到 UART。得分表和十六进制原文见现场截图。

![Mixed 手写输入与真实 RTL 输出](evidence/drawn-mixed/studio.png)

|本次实测|结果|
|---|---|
|RTL 预测、独立整数预测|2、2|
|两个层面逐项比对|隐藏层 32/32，得分 10/10|
|十个有符号整数得分|−29、10、62、14、−83、−20、−86、−21、−10、−37|
|SoC 周期、100 MHz 折算用时、本机墙钟|14,726,085、147.26085 ms、37.6165 s|
|主阵列任务忙、阵列存储等待、总线等待|243,184、25,088、11,324,684 周期|
|主阵列有效 MAC、DMA 写字节|25,088、25,088|
|帧|26,198 字节，SHA-256 53159beb169c0001d4344d2bcbf56e26a1600732f136cdfbb2f2551b0504150d|

原始画板和提交命令保存在 [request.json](evidence/drawn-mixed/request.json)，上传帧见 [frame.bin](evidence/drawn-mixed/frame.bin)，原始 UART 见 [uart.log](evidence/drawn-mixed/uart.log)，两侧完整向量及校验见 [result.json](evidence/drawn-mixed/result.json)。[sim.log](evidence/drawn-mixed/sim.log) 用周期编号标出打印每一行的时刻；其中最终时刻包含启动和最后的 UART 打印，与表中固件窗口的周期范围不同。

## 复现验证

~~~powershell
python -B test_studio.py
node check_browser.mjs
~~~

第一条把三张预先选定的样本在四种精度上重新生成帧，和既有 12 个校验包逐字节比较，也向 UART 解析器送入缺字段、符号位和重复字段等夹具。第二条要求本地 Edge、Node 及正常工作的 SoC 后端；它启动临时回环端口，进行一次真实的浏览器手写推理，更新 evidence/drawn-mixed。每轮真实运行仍独立保存在 runs/。本机的墙钟与重跑时的系统负载有关。仅需重看旧结果和重拍当前界面，可运行 node check_browser.mjs --replay，这条命令直接读取已保存证据。

固定三张 MNIST 图像用于端到端硬件复核；另加的一张手绘图检查实时画板到 RTL 的链路。完整官方测试集的四种精度准确率在 [模型记录](../models/mnist/evaluation.json) 中，由软件整数模型评测。
