# SRAM clock and reset leaf

[Full ZIP](https://github.com/LengQingSnow/MorphCore/releases/download/openframe-50mhz-20261218/MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip) · [完整交付包](https://github.com/LengQingSnow/MorphCore/releases/tag/openframe-50mhz-20261218)
Paths in code refer to the unpacked archive. 文中所列路径以解压后的交付包为准。

Each of the 13 SRAMs presents a large clock and reset load. A locally placed, positive-unate leaf uses an HD clkinv_4 driving two identical HD clkinv_16 devices in parallel. Both final stage inputs see the same net. The cell has one input A, one output X and the HD body and supply terminals. Its 25.30 × 2.72 µm footprint occupies 55 sites in a single row. The leaf is reserved for these endpoints. Automatic logic mapping is disabled for the cell.

## Evidence

* [Geometry generator](create.py), standalone macro (`support/morph_leaf_x32/morph_leaf_x32.gds`), tap context (`support/morph_leaf_x32/tap_context.gds`), [LEF](morph_leaf_x32.lef) and [Verilog](morph_leaf_x32.v).
* [Physical netlist](lvs.spice), [independent circuit](leaf-ref.spi) and [Netgen comparison](leaf-compare.log). The cell is compared at device level. The post-layout RC view used for timing is [rc.spice](rc.spice).
* The [simulation driver](characterize.py) runs ngspice-36 at TT 1.80 V 25 °C, SS 1.60 V 100 °C and FF 1.95 V −40 °C. Each PVT has eight input slews × nine lumped loads. Use only the characterized data backed by 72 completed simulations per corner. The corresponding NLDM files are in [lib](../../lib/).
* Input transitions are 20–80%. Delay is measured between 50% crossings. CSV measurements include 10–90% and 20–80% slew. The SRAM input limit refers to 10–90%. [SS table](SS.csv), [TT table](TT.csv), [FF table](FF.csv).

## Rechecking the tables

From this directory, run `python3 -B check_tables.py .`. It rebuilds the library text in memory and compares every scalar and table with the files in this package. The diagnostic maxima cover the entire simulation grid, including 1.0 and 1.5 ns input ramps, which are outside the 0.60 ns operating limit.

To repeat the transistor simulations, use an empty working directory, copy `rc.spice` there and set `NG` to the ngspice executable and `SPICE_SCRIPTS` to the pinned PDK directory containing `sky130.lib.spice`. Run `python3 -B /path/to/characterize.py SS TT FF`. Then run `check_tables.py` with the new working directory as its argument. Simulator revisions can affect the last printed digits. Preserve any discrepancies for review.

## Interpretation

The library and layout are project engineering views. Operating limits used in STA are 0.60 ns on A and 0.36 pF on X. Separately check each receiver's transition, including the interconnect and the SRAM Liberty threshold. The receiver limit of 0.351 ns can be tighter than the cell's own limit. Check supply continuity, the tap context and any insertion-delay changes in the actual placed design. The PDK vendor has not characterized this combined cell.
