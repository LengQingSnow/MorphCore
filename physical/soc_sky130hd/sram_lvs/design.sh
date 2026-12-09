# Source this file after setting here to the sram_lvs directory.
root=$(cd "$here/../../.." && pwd)
v=${2:-tt_10ns}
[[ "$v" =~ ^[a-zA-Z0-9_-]+$ ]]
case "$1" in
  probe) top=sram22_probe; count=1; base=experiments/sram22_1k_finish/artifacts_rstb_local ;;
  gemm) top=morphcore_npu_gemm; count=1; base=experiments/sram22_array_int8/artifacts_gemm/eco ;;
  soc) top=morphcore_soc; count=13; base=physical/soc_sky130hd/artifacts ;;
  *) echo "Choose probe, gemm, or soc and a flow variant" >&2; exit 2 ;;
esac

