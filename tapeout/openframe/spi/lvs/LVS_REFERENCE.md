# MorphCore 的 SRAM22 晶体管参考

本目录保留供应方的 `sram22_256x32m4w8.spice` 及项目先前独立验证的 `sram22_256x32m4w8.physical.spice`。OpenFrame 的 LVS 配置只加载后者，避免将同一电路定义两次。两个文件都含完整层级和晶体管，未把 SRAM 设置为黑盒。标准单元由 ChipFoundry 预检包内的 SKY130A 基础配置引入。

- 供应方 GDS 解压后的 SHA-256 为 `fdce2603a8750c3ac24d950c67255d58fde1647e98bb45255376a55f94e440ed`。
- 原版 SPICE 统一为 LF 后的 SHA-256 为 `e962c0993633163fec4506be8a9cc25af0f00bafcd0d2073af517fef2105bcdb`。
- 用于 LVS 的独立参考 SHA-256 为 `9083a97e93bd76b71220ffa636a3837d7f4dbd2d338004f1cf4d88ce4e12e825`。

既有 SRAM22 宏级验证检查过三项模型处理。8 条器件模板沿用旧版 PMOS 型号命名，转换为现行的 `special_pfet_latch`。2 条全接地 strap 模板共计 569 个器件，按布局中的 SRAM 识别层改用 `special_nfet_latch`。11 条 sense amplifier 模板依据上游 auCDL 的并联管指数逐指展开，保留原来每指的四端、宽度和长度。版本及负对照记录在 [证据目录](sram22_evidence/source_audit.json)。既有验证同时检出了时钟误接和一个管指宽度改变两种对照故障。

两个 SPICE 的顶层顺序均为 `vdd vss clk we ce rstb addr[0..7] wmask[0..3] din[0..31] dout[0..31]`，82 个端口的集合与发布版 LEF 一致。Verilog 的信号顺序不同，门级网表应使用命名连接。全芯片电源应逐级对应到 SRAM 的 `vdd` 和 `vss`。

这里的历史报告只验证单颗 SRAM22 母版。要检查交付版顶层，请结合[用户区的独立 KLayout LVS](../../independent_lvs/README.md)和[平台预检记录](../../docs/precheck.md)。前者核对 13 个宏实例的实际接线和供电，后者列出平台工具已经完成的检查及尚缺的结论。

历史记录 sram22_evidence/macro-inputs.sha256 内已将本机路径前缀替换为 MORPHCORE/ 和 PDK_ROOT/，四个输入的 SHA-256 未变。第一项对应原始 SRAM 宏。交付版局部修订的掩膜差异与单宏验证见 [SRAM22 说明](../../support/sram22/README.md)。
