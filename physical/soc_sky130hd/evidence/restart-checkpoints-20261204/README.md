# MorphCore 重启续跑检查点

| 分支 | 保存轮次 | ODB 来源 |
|---|---:|---|
| E0 | 9 | 第 9 轮调试快照。第 10 轮中途停止 |
| E1 | 5 | 第 5 轮收尾后的最终 ODB，原日志连通性通过 |
| E3G | 3 | 第 3 轮调试快照。第 4 轮中途暂停 |

各分支含 ODB、原始 10 ns 时序约束、同轮 DRC 坐标报告、日志副本、SHA-256 清单。E3 尚未进入详布，D5645 尚在布局阶段。旧第 15 轮和旧 guided 第 5 轮已另行归档。

重启后启动 Docker Desktop 和 Ubuntu。以下命令只验证 E1 保存的 ODB。

```bash
bash /mnt/e/Workspace/OpenROAD/2_MorphCore/physical/soc_sky130hd/evidence/restart-checkpoints-20261204/restart-repair.sh E1 verify
```

需要开始增量修复时，把最后的 `verify` 换成 `run 1`。E0 或 E3G 也可以替换 E1。脚本把整轮写入分支续跑目录，原始 ODB 只读。下次再运行会选上次保存的续跑轮次。

重启后的增量修复沿用已完成的详细走线，重新建立违例集合和路由搜索状态。重启前处于中途的轮次要从最后完整保存的 ODB 接起。
