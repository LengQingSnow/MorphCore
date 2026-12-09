# 10% 候选恢复详细布线

2026-12-03 21:51（UTC+8）。上次内存保护在第 14 轮触发暂停。Docker 的 OpenROAD 进程号仍为 37435，恢复后 CPU 累计时间从 11:48:39 变为 11:48:45，说明从原现场恢复。旧版第 15 轮容器仍暂停。

E 盘承载的 WSL ext4 加了 6 GiB 临时交换文件 `soc-drt-20261203-reserve10-resume.swap`，优先级 -6，UUID 为 `616b76d8-370c-4172-9d8f-6cb968a78a57`。启用后空闲交换空间约 6.8 百万 KiB。

按最新要求运行到 OpenROAD 自然结束，原有第 15 轮和降幅提前停止的脚本已暂停。OpenROAD 的迭代上限仍为 64。原日志存于 route.log，恢复后的合并日志为 route-resumed.log，resume-status.json 记录 OpenROAD 的收尾状态和最终违例数。若实际可用内存与空闲交换空间持续不足，外部监控冻结容器以保留现场。
