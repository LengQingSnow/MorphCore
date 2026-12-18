# SRAM22 physical derivative for MorphCore

## What changed

This submission uses a project-specific physical derivative of the [1 KiB SRAM22 release](https://github.com/ucb-substrate/sram22_sky130_macros/tree/de0a9a7cdabf941c807a5ab35864f80d97fccfea) at commit `de0a9a7cdabf941c807a5ab35864f80d97fccfea`. The logical interface, 82 terminals, port order and cell name `sram22_256x32m4w8` are unchanged. Keep the original vendor macro separate. Replacing the macro with the upstream GDS would reintroduce the rule markers described below. See [BSD license](LICENSE.txt).

| Evidence | Result |
|---|---|
| Original GDS, decompressed | `fdce2603a8750c3ac24d950c67255d58fde1647e98bb45255376a55f94e440ed` |
| MorphCore hierarchical GDS | `fe185030833f88095b789c00b8ad80cb3ae79ece87f14c7403b8cc927a6afccc` |
| KLayout on master | 46 `lvtn.ENC.2` markers before, zero FEOL/BEOL/off-grid markers after |
| Single-layer addition | 46 rectangles of 110 nm × 20 nm on `125/44`, total 0.1012 µm² per master |
| Geometric comparison | 40 layer/datatype pairs and 1,480 master labels. No unexpected additions, deletions or label changes |
| Extracted SRAM vs. [independent schematic](../../spi/lvs/LVS_REFERENCE.md) | Unique match, 82 pins, 19,572 nets, 74,092 devices after parallel reduction |

Each addition extends the existing low-threshold marker to the n-well edge. The checks exclude overlap with active, tap, poly or well regions and confirm that gate membership is unchanged. Cell timing uses the original transistor and interconnect characterization. The modification has no new characterization from the SRAM provider. Review this derivative and its checks with the platform engineer.

The integrated GDS flattens the **interior of the SRAM master** before process-specific contact recognition. There are still 13 distinct placements of that master. See the integration mask comparison for the exact exported instance transforms and master geometry. The stand-alone hierarchical copy in this directory is a reference, not a second top-level design.

## How to audit it

1. Compare [original findings](sram22.lyrdb), [explicit edit list](sram22_u0.json) and [the rechecked master](sram22_u0.lyrdb). All coordinates of the edit list use nm. The scripts use KLayout's Python module. The physical verification decks have no project exceptions for these markers.
2. [Variant audit](variant_audit.json) compares the original and serialized derivative with the flattened master on which DRC and LVS were executed. Polygon counts and differences are checked separately from text.
3. [The extraction record](ram-extraction.log) includes warnings. [The audit](terminal_audit.json) accounts for all 22,514 terminal messages by net. Device counts by type, W and L match the independently expanded SPICE including the tied-source/drain subset. The upstream circuit has 99,565 transistors before reduction. [Netgen](ram-compare.log) checked connectivity separately, including the 82 terminals.
4. For regeneration the original scripts document the build-container paths. The original master is mounted at `/original`, local CF tools and PDK at `/kit`, and an independent scratch area at `/out`. Complete command logs and large transient extractions remain in the local build area. GDS timestamps can change file hashes. Compare actual geometry and pin names as well.
