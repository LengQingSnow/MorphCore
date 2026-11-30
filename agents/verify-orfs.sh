#!/usr/bin/env bash
set -euo pipefail

agents=/mnt/e/Workspace/OpenROAD/2_MorphCore/agents
runtime=/home/openroad/.local/share/morphcore
target=${1:-synth}
case "$target" in
  synth) log=orfs-agent-sky130hd-smoke.log ;;
  finish) log=orfs-agent-sky130hd-finish.log ;;
  *) exit 2 ;;
esac
for name in orfs_agent orfs_flow; do
  destination=$runtime/$name
  if [[ ! -d "$destination" ]]; then
    mkdir "$destination"
    repo=$agents/$name
    files=()
    if [[ "$name" == orfs_flow ]]; then files+=(flow); fi
    git -c "safe.directory=$repo" -C "$repo" archive HEAD "${files[@]}" | tar -x -C "$destination"
  fi
done
docker run --rm --pull=never --network none --cpus=4 --memory=6g \
  -e "SMOKE_TARGET=$target" \
  -v "$runtime/orfs_flow/flow:/pinned-flow:ro" -v "$runtime/orfs_agent:/agent:ro" \
  --entrypoint /bin/bash morphcore-orfs-agent:local -c '
    set -e
    mkdir /tmp/agent-smoke /tmp/orfs-smoke
    cp -a /agent/. /tmp/agent-smoke/
    cd /tmp/agent-smoke
    python -m pip check
    mkdir -p /tmp/agent-smoke/designs/sky130hd
    cp -a /pinned-flow/designs/sky130hd/aes /tmp/agent-smoke/designs/sky130hd/
    ORFS_AGENT_ENABLE_CONTEXT_TOOLS=0 ORFS_AGENT_DESIGNS_ROOT=/tmp/agent-smoke/designs python optimize.py sky130hd aes ECP 1
    test -s /tmp/agent-smoke/designs/sky130hd/aes/sky130hd_aes.csv
    cd /tmp/orfs-smoke
    ln -s /pinned-flow/designs designs
    make -f /pinned-flow/Makefile FLOW_HOME=/pinned-flow DESIGN_CONFIG=/pinned-flow/designs/sky130hd/gcd/config.mk \
      WORK_HOME=/tmp/orfs-smoke NUM_CORES=4 \
      OPENROAD_EXE=/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad \
      YOSYS_EXE=/OpenROAD-flow-scripts/tools/install/yosys/bin/yosys \
      KLAYOUT_CMD=/usr/bin/klayout EQUIVALENCE_CHECK=0 "$SMOKE_TARGET"
    find results/sky130hd/gcd/base -maxdepth 1 -type f -iname "*.v" -size +0c -print -quit | grep .
    if [[ "$SMOKE_TARGET" == finish ]]; then
      test -s results/sky130hd/gcd/base/6_final.gds
      printf "ORFS finish generated %s\n" results/sky130hd/gcd/base/6_final.gds
    fi
  ' 2>&1 | tee "$agents/execution_logs/$log"
