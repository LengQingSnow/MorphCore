#!/usr/bin/env bash
set -euo pipefail

agents=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
runtime=/home/openroad/.local/share/morphcore
credentials=/home/openroad/.config/morphcore/api.env
if [[ -f "$credentials" ]]; then
  set -a
  source "$credentials"
  set +a
fi

case "${1:-}" in
  siliconcrew)
    cd "$agents/siliconcrew"
    export DEFAULT_MODEL="${MORPHCORE_SILICONCREW_MODEL:-gpt-5.4-mini}"
    export OPENAI_BASE_URL="${MORPHCORE_SILICONCREW_BASE_URL:-https://api.openai.com/v1}"
    export CODEX_ENABLED=1
    export SILICONCREW_CODEX_SQLITE_DIR="$runtime/siliconcrew-codex-sqlite"
    export SILICONCREW_CODEX_STATE_DIR="$runtime/siliconcrew-codex-state"
    exec "$runtime/siliconcrew-codex-0.172.0/bin/python" -m uvicorn api:app --host 127.0.0.1 --port 8001
    ;;
  rtlscout-smoke|rtlscout)
    cd "$agents/rtlscout"
    mkdir -p "$runtime/rtlscout-runs"
    docker_options=()
    if [[ "$1" == rtlscout-smoke ]]; then
      docker_options+=(--network none)
      set -- --benchmark simple_adder --model fake:simple_adder_pass --cost-metric yosys_cells
    else
      shift
      export LOCAL_BASE_URL="${MORPHCORE_RTLSCOUT_BASE_URL:-https://api.openai.com/v1}"
      export LOCAL_API_KEY="${MORPHCORE_RTLSCOUT_KEY:-${OPENAI_API_KEY:-}}"
      : "${LOCAL_API_KEY:?Configure MORPHCORE_RTLSCOUT_KEY or OPENAI_API_KEY in $credentials}"
      docker_options+=(-e LOCAL_BASE_URL -e LOCAL_API_KEY)
    fi
    exec docker run --rm --pull=never --user 0:0 "${docker_options[@]}" \
      -v "$PWD:/workspaces/rtl_scout:ro" -w /workspaces/rtl_scout \
      -v "$runtime/rtlscout-runs:/runs" \
      --entrypoint /bin/bash morphcore-rtlscout:local -c '
        export PATH="/home/vscode/pyenv_eda/bin:/opt/tools/openroad/OpenROAD/bin:/opt/tools/opensta/app:/opt/tools/trace2power/bin:$PATH"
        export PYTHONPATH="/workspaces/rtl_scout:/workspaces/rtl_scout/deps/spire-hdl"
        exec python -m rtlscout.run_benchmark --runs-dir /runs "$@"
      ' rtlscout "$@"
    ;;
  orfs-shell)
    test -f "$runtime/orfs_flow/flow/platforms/sky130hd/config.mk"
    exec docker run --rm -it --pull=never --cpus=4 --memory=6g \
      -e FLOW_HOME=/orfs-flow/flow \
      -e OPENROAD_EXE=/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad \
      -e YOSYS_EXE=/OpenROAD-flow-scripts/tools/install/yosys/bin/yosys \
      -e KLAYOUT_CMD=/usr/bin/klayout -e ORFS_AGENT_ENABLE_CONTEXT_TOOLS=0 \
      -e TOTAL_CPUS=4 -e TOTAL_RAM=6 \
      -e ORFS_AGENT_LLM_PROVIDER -e ORFS_AGENT_MODEL -e ANTHROPIC_API_KEY \
      -e MOONSHOT_API_KEY -e MOONSHOT_BASE_URL \
      -v "$runtime/orfs_agent:/agent" -v "$runtime/orfs_flow:/orfs-flow" \
      -w /agent --entrypoint /bin/bash morphcore-orfs-agent:local
    ;;
  *)
    printf 'Usage: %s {siliconcrew|rtlscout-smoke|rtlscout|orfs-shell}\n' "$0" >&2
    exit 2
    ;;
esac
