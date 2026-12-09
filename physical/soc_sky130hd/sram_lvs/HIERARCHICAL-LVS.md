# 从一颗 SRAM 到处理器顶层的 LVS

独立核对分三步。第一步验证 SRAM 的实际晶体管与物理参考，第二步验证这张芯片版图中每种标准单元的实际晶体管与 SkyWater HD SPICE，第三步从已布线 GDS 的导体、接触孔、阱和衬底抽取连接，将全部实例端点与独立导出的 OpenROAD 布线数据库逐脚对照。这样把一个七万余管的 SRAM 放十三次，只需详细验证一次母版，再核对十三处实例的全部接线。

## 对照物

- SRAM 原件与必要的两处器件模型分类、感放多指表示转换、面积及长度属性验证见 [单宏记录](README.md)。每次系统运行另在自己的未修改 GDS 中找到 SRAM 母版，逐层与发布原件作多边形 XOR 并逐一比对顶层标记文字和坐标。`embedded-master.json` 记录所有放置变换。
- 标准单元以本次 GDS 内实际被引用的母版为准。KLayout 提取这些母版的原始版图，Magic 依固定 SKY130A 版本识别器件、引脚和物理尺寸，Netgen 逐一与发行版 `sky130_fd_sc_hd.spice` 的对应子电路核对。`hd-leaves/leaf-verdicts.json` 区分器件匹配与仅有端口的填充/tap 单元。每种单元另存 Netgen 原始 JSON 和文字报告。对声明为空的物理单元，两侧的版图抽取及原始参考须都无器件，全部端口名称须一致。它们的电源和阱接线仍由顶层实际几何核对。
- 顶层参考从同次 `6_final.odb` 获取每种母版、方位、原点和每个引脚的设计网。物理侧由 KLayout 读取原始 `6_final.gds` 并按 SKY130HD 掩膜抽取，用坐标认出某个实例，再比较它的每个端点。原点须使用 `getOrigin`。镜像与旋转后，实例原点与边界框左下角可能落在不同位置。
- 对一根设计网，所有相连端点应只落在一个提取网。在一根设计网中看到两个提取网意味着开路；同一提取网纳入了两根不同设计网的端点意味着短路。提取网编号没有特殊意义。比较保留 SRAM 的 82 个原始引脚名，并将包括 VDD、VSS 的实例接线列在 `wire-partition.json`。
- 惰性的连接抽取可能省略不接晶体管的衬底外端口。小探针中，原始规则实际少输出了 6,505 处 filler 的 VNB。查看 GDS 发现在本稿所用 PDK，P-well 的引脚**多边形**为 122/16，`VNB` 的**文字**为 64/59。Magic 的独立提取也把 VNB 标为 `pw` 衬底。验证在 122/16 扣除 NWELL、DNWELL 的区域加入原工艺共衬底模型，对每次放置变换后的真实物理坐标调用 KLayout `probe_net`。只有命中相同顶层提取网才计入。提取区域、文件摘要与实际点查询留在 `boundaries.lylvs`、`geometry-extract-inputs.sha256`、`physical-pins.tsv`。如果一个引脚有坐标探测和层级报告两种结果，还会检查二者相同。[KLayout 原始 API](https://www.klayout.de/doc-qt5/code/class_LayoutToNetlist.html)
- 七个悬空输出指该旧验证探针中的特定实例。若把设计上悬空的端点实际接到已用网或彼此误接，比较会报错。布线生成的独立 VIA 实例纳入电连接抽取。最终 SoC 还须有具名的 VDD、VSS 外端口，并核对各个 SRAM 上的 VDD 和 VSS。

## 用真实故障检查方法灵敏度

`bridge-control.sh` 始终在独立的 GDS 副本上运行。它读 SRAM 实例变换，在实际 `din[0]` 与 `din[1]` 标记位置之间添加有宽度的 M1 走线，重做几何连接抽取，并检查两条目标数据网确实被工具判为短接。桥碰到的其他网络依实际布局而异，记录写在 `bridge-net-partition.json`。

另一个对照保留原始 GDS，仅将用于比较的第一个 SRAM 的 `din[0]` 改接 `din[1]` 所对应的参考 net。原设计的网络在这个有错的期望中会出现冲突，见 `pin-swap-control.json`。源 ODB、GDS 和 RTL 保持原文件。

## 复现

从工程根目录，在已具备原 ORFS 镜像、WSL 工具及固定 PDK 的 Ubuntu 中运行。

```bash
bash physical/soc_sky130hd/sram_lvs/check-hier.sh probe tt_10ns
bash physical/soc_sky130hd/sram_lvs/check-hier.sh gemm tt_10ns
bash physical/soc_sky130hd/sram_lvs/check-hier.sh soc <已完成的变体名>
```

三个入口分别读旧的 SRAM 接口小系统、3.7.1 GEMM 的最后一次物理 ECO，以及最终 SoC。正向、负控按顺序运行，每一项在 `results/<顶层>-<变体>/` 下独立留档。只有该目录出现与实际 GDS 哈希相符的 `hierarchical-verdict.json` 才代表这次设计通过这里的分层检查。有源的标准单元（含天线二极管）须逐个通过，SRAM 单宏证据须通过，所有顶层实例与网须对齐；注入的两种故障也须被发现。

这些检查对应从发布版晶体管参考和实现连接到 GDS 的一致性。RTL 到实现网表的等价证明、工艺设计规则和时钟时序分别由 LEC、DRC、STA 报告记录。旧探针仅有信号顶层端口，它的供电网可以从单元、阱和宏引脚追踪。最终版本具有显式的电源顶层端口。

单独尝试的“整颗旧探针在 Magic 中全部提取后再比较”占用内存、单核持续工作，在顶层 `.ext` 写入期间经项目协作停止，以便最终 SoC 布线继续。记录在 `monolithic-status.txt`；这个对照没有生成完整 SPICE 或 Netgen 整体结果。

