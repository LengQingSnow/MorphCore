# MorphCore Agent 环境

项目目录为 `E:\Workspace\OpenROAD\2_MorphCore`，Ubuntu 中对应 `/mnt/e/Workspace/OpenROAD/2_MorphCore`。三个源码仓库、Dockerfile、启动脚本和验收日志都在 `agents` 下。正式物理设计使用 `sky130hd`。

## 启动 SiliconCrew

在 Ubuntu 启动后端。这个终端会显示请求日志，按 Ctrl+C 可以停止。

```bash
bash /mnt/e/Workspace/OpenROAD/2_MorphCore/agents/run-agent.sh siliconcrew
```

另开一个 PowerShell，启动本机网页。

```powershell
Set-Location -LiteralPath 'E:\Workspace\OpenROAD\2_MorphCore\agents\siliconcrew\frontend'
npm.cmd run dev -- --hostname 127.0.0.1 --port 3000
```

浏览器打开 [SiliconCrew 网页](http://127.0.0.1:3000/)。后端健康检查是 `http://127.0.0.1:8001/api/health`。

### 用 ChatGPT Plus 连接 Codex

MorphCore 的网页后端使用 OpenAI 官方的 Codex SDK 和配套运行时 0.172.0。模型列表由已授权的 ChatGPT 账号提供。现有会话可以在模型下拉框手动切换到 GPT-6.2 Sol 或 Astra。

新版虚拟环境位于 `/home/openroad/.local/share/morphcore/siliconcrew-codex-0.172.0`。如果以后需要恢复 0.144.4，将启动脚本中的 Python 路径改回 `/home/openroad/.local/share/morphcore/siliconcrew/bin/python`，再重启 SiliconCrew 后端。Codex 的运行目录与登录数据在虚拟环境之外。

启动脚本已启用 Codex，并把它的 SQLite 数据放在 Ubuntu 当前用户可写的目录。在 SiliconCrew 网页上选择 **Codex**，点 **Connect ChatGPT**。网页收到设备码后，按页面提示在浏览器完成账号授权。

网页出现 **ChatGPT connected** 后，可以用公开小例子测试工具调用。设备授权从 Ubuntu 发出，登录请求需要能正常访问 OpenAI。


## 启动 RTLScout

Ubuntu 中先跑离线加法器。看到 `Best: PASS` 即说明 RTLScout 可以运行评估工具。这个测试以 Yosys 单元计数作为指标。

```bash
bash /mnt/e/Workspace/OpenROAD/2_MorphCore/agents/run-agent.sh rtlscout-smoke
```

开放 API 计费并配置密钥之后，可在公开小例子上测试 GPT。将以下模型名换成 API 平台为本账户开放的模型 ID。

```bash
bash /mnt/e/Workspace/OpenROAD/2_MorphCore/agents/run-agent.sh rtlscout \
  --benchmark simple_adder --model local:gpt-5.4-mini \
  --cost-metric yosys_cells --max-steps 3
```

运行目录位于 Ubuntu 的 `/home/openroad/.local/share/morphcore/rtlscout-runs`。这里是 Linux 文件系统，RTLScout 可以保存仿真输入的时间戳和工作区。

## 启动 ORFS-Agent

```bash
bash /mnt/e/Workspace/OpenROAD/2_MorphCore/agents/run-agent.sh orfs-shell
```

进入容器后，当前目录是 `/agent`，固定版 Flow Scripts 目录是 `/orfs-flow/flow`。容器使用本机 OpenROAD 镜像中的工具和论文指定提交的流程脚本。环境离线检查日志在 `agents/execution_logs/orfs-agent-sky130hd-smoke.log`。

ORFS 的运行副本从两个仓库的 Git 提交导出到 Ubuntu 的 `/home/openroad/.local/share/morphcore`。兼容调整保存在 `agents/orfs-runtime-patch.py`，包括 Tcl 变量作用域、拥塞文件检查、新版详细布线参数，以及单并发、4 vCPU 和 6 GiB 的本机设置。批量运行默认跳过旧脚本的自动 GUI 截图，时序报告和 GDS 仍由正常流程生成。

论文分支提供 Anthropic、Claude on Vertex 和 Kimi 三种内置后端。有模型密钥前，`optimize.py` 可以走启发式参数生成。正式连接 GPT 需要单独验证兼容接口。

## API 密钥

在 Ubuntu 编辑权限为 `600` 的 `/home/openroad/.config/morphcore/api.env`。仓库和日志里只保留运行配置，密钥放在这个独立文件里。

```bash
nano /home/openroad/.config/morphcore/api.env
```

使用 OpenAI 官方平台时，填写 `OPENAI_API_KEY`，Base URL 保持模板里的官方地址。保存后重新启动 SiliconCrew 后端。RTLScout 每次运行会读取最新文件。
