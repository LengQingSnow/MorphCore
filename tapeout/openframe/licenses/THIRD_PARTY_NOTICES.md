# Third-party notices for the MorphCore Verilog package

This directory contains the component notices for the simulation inputs, generated SoC RTL and OpenFrame integration. The bundled notices do not assign a new license to the user's original MorphCore work.

| Component | Source and release | Included notice |
| --- | --- | --- |
| OpenFrame project template | [chipfoundry/openframe_user_project](https://github.com/chipfoundry/openframe_user_project/tree/0f56ea66bf584d9b47e0e01c16449608358b6e18) | `openframe-user-project-LICENSE` and file headers |
| Caravel OpenFrame | [chipfoundry/caravel-lite](https://github.com/chipfoundry/caravel-lite/tree/82785967af97887e5f62c19cee1e957462dfe7e6), 2026.2.9 | `caravel-lite-LICENSE` and file headers |
| GPIO configuration | [chipfoundry/CF_gpio_config](https://github.com/chipfoundry/CF_gpio_config/tree/a8a225255573c0c20dd782916001a0d1b5759b61), tag `CF_gpio_config-v1.1.4` | `../ip/CF_gpio_config/LICENSE` and upstream metadata |
| Ibex, including vendored lowRISC primitives | [lowRISC/ibex](https://github.com/lowRISC/ibex/tree/a99f3d294090e3b975d66d7a1c4c0e9b13c754e8), [OpenTitan](https://github.com/lowRISC/opentitan/tree/1e061997389b1c257043b0dbd2388a19a6c2f6f1) | `ibex/LICENSE`, `ibex/NOTICE`, `ibex/CREDITS.md` |
| PULP stream primitives | [pulp-platform/common_cells](https://github.com/pulp-platform/common_cells/tree/63e1b679a70eca3a1d60d686bc1fa170ec08e1ab) as vendored by Ibex | `pulp-common-cells-LICENSE`, Solderpad Hardware License 0.51 |
| SRAM22 macro model | sram22-versions commit `de0a9a7cdabf941c807a5ab35864f80d97fccfea` | `sram22-LICENSE`, BSD 3-Clause |
| SKY130A digital models | Ciel revision `3e0e31dcce8519a7dbb82590346db16d91b7244f` | Apache 2.0 as identified in file headers. Full text in `caravel-lite-LICENSE` |
| vccd1_connection, vssd1_connection | OpenFrame template | ISC terms retained in the RTL source headers |

## Source transformations and attribution

The [OpenFrame IP manifest](../ip/dependencies.json) requests GPIO configuration v1.1.4. The local Git tag `CF_gpio_config-v1.1.4` resolves to the pinned commit above. The upstream YAML included at that commit still says `v1.0.0`. The RTL in the template, the IP checkout and this package have SHA-256 `70a5d12c167b9aebd82120b530c4b3d13a3012f41b040f7f0ed1108c92392b91`.

The OpenFrame wrapper was adapted for MorphCore, with 44 pad assignments, dedicated reset input and a powered reset buffer. The original Efabless header remains in the wrapper. The digital models under `verilog/dv/models` are upstream files. Simulator-only copies made by `verilog/dv/run.py` may adjust declarations and module names for ModelSim.

`verilog/rtl/morphcore_soc.v` is the frozen sv2v consolidation of Ibex, its vendored primitives, the project logic and embedded firmware ROM. Its original byte hash is preserved for comparison against the input to synthesis. The merged source omits the pre-conversion file headers. The relevant upstream attribution is retained here and in `ibex/NOTICE`.

- Copyright 2017 ETH Zurich and University of Bologna, see also CREDITS.md.
- Copyright 2018 ETH Zurich and University of Bologna, see also CREDITS.md.
- Copyright lowRISC contributors.
- Copyright lowRISC contributors (OpenTitan project).
- Copyright Microsoft Corporation.
- `stream_fork` is Copyright 2018 ETH Zurich and University of Bologna.
- `stream_join_dynamic` is Copyright 2020 ETH Zurich and University of Bologna.

The two stream primitives carry the Solderpad Hardware License, Version 0.51, from the pinned PULP revision. The included license text has Git blob ID `18e4f67692a9203423564bcd81b8c6c85140e747`. The included Ibex license, notice and credits are unmodified copies from the pinned checkout. SKY130 digital library files retain the SkyWater PDK authors' and Efabless notices.

The external ModelSim simulator and the ChipFoundry verification environment are not distributed here.

## Physical implementation

The user-designed portions of MorphCore are distributed under [MIT, Catmachine](../LICENSE). The [localized SRAM22 revision](../support/sram22/README.md) is derived from the [SKY130 SRAM22 macros](https://github.com/ucb-substrate/sram22_sky130_macros/tree/de0a9a7cdabf941c807a5ab35864f80d97fccfea) and retains their BSD-3-Clause notice. The physical LVS reference adaptations are listed [with the netlists](../spi/lvs/LVS_REFERENCE.md).

The new clock/reset leaf retains the original SKY130 HD inverter geometry and adds local interconnections. [SKY130 high-density standard cells](https://github.com/google/skywater-pdk-libs-sky130_fd_sc_hd) and other SKY130 library content retain the upstream notices and Apache License 2.0. Tool names refer to the build environment. Tool binaries and the full PDK are outside the submission archive.

## Independent KLayout extraction

The [physical extraction recipe](../independent_lvs/recipe/physical.lvs) adapts the SKY130HD layer, device and connectivity definitions in [OpenROAD-flow-scripts sky130hd.lylvs](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts/blob/ce8d36a7fef0ab9c47d183bcf078bce0f60f5a54/flow/platforms/sky130hd/lvs/sky130hd.lylvs) from the OpenROAD Project and contributors. The upstream XML file has SHA-256 `1afade11dd24ea4e64d1ffba54fc17a8f110286712ab942928d2f5e021bb3caf`. The project retains hierarchical extraction, handles 122/16 substrate markers outside the wells, separates 66/15 poly resistors, checks the top cell and archives the physical netlist before comparison. The upstream [license section](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts/blob/ce8d36a7fef0ab9c47d183bcf078bce0f60f5a54/README.md#license) distinguishes flow scripts from individual platforms.

The [HD SPICE reference](../independent_lvs/reference/sky130_fd_sc_hd.spice) retains the 2020 SkyWater PDK Authors' Apache 2.0 notice. The [Apache 2.0 license text](caravel-lite-LICENSE) accompanies the package. KLayout executes as an external tool. The project-specific comparison code, tables and control tests document this design's extraction and do not constitute an approved foundry deck.
