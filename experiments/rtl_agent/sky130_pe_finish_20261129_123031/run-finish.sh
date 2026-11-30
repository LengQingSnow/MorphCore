#!/usr/bin/env bash
set -euo pipefail

job=$(cd -- "$(dirname -- "$0")" && pwd)
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
image=morphcore-orfs-agent:local
tool_root=/OpenROAD-flow-scripts/tools/install
set -o noclobber
mkdir -p "$job/console" "$job/work"
rc=0
if [[ $# == 0 ]]; then
  set -- original eval5 eval6
fi
for variant in "$@"; do
  case "$variant" in
    original|eval5|eval6) ;;
    *) exit 2 ;;
  esac
  log="$job/console/$variant.log"
  if [[ -e "$log" ]]; then
    printf 'Attempt already logged: %s\n' "$log" >&2
    rc=1
    continue
  fi
  printf 'Starting %s\n' "$variant"
  set +e
  docker run --rm --pull=never --network none --cpus=4 --memory=6g --name "morphcore-pe-123031-$variant" \
    -v "$flow:/orfs-flow/flow:ro" -v "$job:/job:ro" -v "$job/work:/work" \
    -w /orfs-flow/flow -e QT_QPA_PLATFORM=offscreen \
    --entrypoint make "$image" FLOW_HOME=/orfs-flow/flow WORK_HOME=/work \
    DESIGN_CONFIG=/job/config.mk "PE_RTL=/job/rtl/$variant.sv" "FLOW_VARIANT=$variant" NUM_CORES=4 \
    "OPENROAD_EXE=$tool_root/OpenROAD/bin/openroad" "YOSYS_EXE=$tool_root/yosys/bin/yosys" \
    KLAYOUT_CMD=/usr/bin/klayout finish >"$log" 2>&1
  result=$?
  set -e
  printf '%s\n' "$result" >"$job/console/$variant.exit"
  printf 'Finished %s (exit %s)\n' "$variant" "$result"
  if [[ "$result" != 0 ]]; then
    tail -n 15 "$log"
    rc=1
  fi
done
exit "$rc"
