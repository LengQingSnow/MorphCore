# 详细布线在第 14 轮的内存保护

2026-12-03 08:27:56（UTC+8）监测到容器占用 6,278,426,624 bytes，峰值 6,295,732,224 bytes，原容器限额 6,442,450,944 bytes。WSL MemAvailable 655,540 kB、SwapFree 0。此前可读数据库及详细布线进程都保留。

已验证 Windows 注册表中 `OpenROAD-Ubuntu-22.04` 磁盘基目录 `E:\OpenROAD\runtime\ubuntu-22.04`；临时文件所在 Linux 文件系统为 /dev/sdd ext4。新文件 `/home/openroad/.local/share/morphcore/soc-drt-20261203.swap`，文件权限 0600，UUID `c4d9aebf-6554-40ef-8b86-9b42b37cc375`，优先级 −3；原有的 /dev/sdc 优先级 −2，继续优先使用。临时文件未写入 /etc/fstab，启用后的读回见 `memory-protection-swap.log`。

仅更新本次正式容器 `morphcore-soc-serial_m_rim_north_eco_10ns-finish-from-grt-20261203-021251` 到 6.5 GiB。操作后真实 memory.max=6979321856，memory.current=6212800512，memory.peak=6367145984；memory.events 的 max/oom/oom_kill 均为 0。

等 DRT 以及后续 DRC/LVS 内存峰值过去后，用 `swapon --show --bytes` 核对 UUID、该临时文件使用量、可用内存，确认可以安全回迁，再仅停用并回收该文件。

## 第 15 轮的内存峰值

北京时间 10:04，第 14 轮以 10,991 个标记结束并进入第 15 轮。10:06:53 复核内核时，`memory.peak` 已等于容器的 6.5 GiB 上限；`memory.events` 里的 `max` 为 1,681，`oom` 与 `oom_kill` 均为 0。`max` 记录触碰上限，不等于进程被杀。此时原临时 swap 已用约 1.17 GiB，整台 WSL 可用交换空间只余约 0.83 GiB，Windows 可用物理内存约 758 MiB。因此保持容器 RAM 限额，把第二块临时交换空间设在同一个 E 盘 Ubuntu 的 ext4 文件系统内。

10:08:20 启用新文件 `/home/openroad/.local/share/morphcore/soc-drt-20261203-pass15.swap`，UUID 为 `337d2f89-717f-49c6-b731-894fe214c5dc`，优先级 −4，大小 2,147,479,552 bytes，刚启用时用量为 0。此时 `SwapFree` 为 2,966,856 kB。它与第一块临时文件都没有加入启动配置。待布线和后续两个大内存版图检查完成，按上节的核对步骤回收两块临时文件。保留原有的 `/dev/sdc`。

## 同一晚 C 盘腾出的空间

凌晨 C 盘临时目录 `C:\Users\20474\AppData\Local\Temp\wsl-crashes` 里留下三份本工程工具的崩溃转储。把它们无损压缩到 E 盘，逐份比较解压内容与 C 盘原件的 SHA-256 后才移除原件。下表按 gzip 末尾的原始长度和 E 盘文件实长复核，三份均小于 4 GiB。[压缩件和对应校验文件](../tool-diagnostics/)

| 来源与记录编号 | C 盘原始字节数 | E 盘 gzip 字节数 |
| --- | ---: | ---: |
| OpenROAD，1796232946 | 816,443,392 | 176,371,020 |
| 流程镜像中的 Yosys，1796235639 | 2,917,101,320 | 28,875,155 |
| 等价检查的本地 Yosys，1796238567 | 508,186,624 | 93,478,699 |

腾出第一块操作空间时，临时移开的两份 Weston 转储（1795780890、1795781001）已放回原来的 `wsl-crashes` 目录。两份排版预览 `render-pass2.pdf` 和 `render-pass3.pdf` 已放回原工作目录的 `ppa-notes`。12 月 3 日上午再次逐个检查，这四条原路径都存在。三份长期归档的转储原始合计 3.95 GiB，E 盘压缩件合计 284.9 MiB。
