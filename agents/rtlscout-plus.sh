#!/usr/bin/env bash
set -euo pipefail

agents=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
runtime="$HOME/.local/share/morphcore"
profile="$runtime/opencode-v2-state"
binary="$runtime/opencode/2.3.2/opencode"
model=gpt-6.2-sol
effort=high

usage() {
  printf 'Usage: %s {login|status|check|smoke|run}\n' "$0" >&2
  exit 2
}

[[ $# == 1 ]] || usage
action=$1
case "$action" in
  login|status|check|smoke|run) ;;
  *) usage ;;
esac

if [[ ! -x "$binary" ]]; then
  printf 'OpenCode executable is missing: %s\n' "$binary" >&2
  exit 1
fi

umask 077
mkdir -p "$profile"/{data,config,cache,state}
chmod 700 "$profile"
export OPENCODE_DISABLE_AUTOUPDATE=true

profile_opencode() (
  export XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config"
  export XDG_CACHE_HOME="$profile/cache" XDG_STATE_HOME="$profile/state"
  unset OPENAI_API_KEY OPENCODE_AUTH_JSON
  cd -- "$profile"
  exec "$binary" --standalone "$@"
)

check_login() {
  local auth
  auth=$(profile_opencode auth list) || return
  if ! grep -iqE '(^|[^a-z0-9])openai([^a-z0-9]|$)' <<<"$auth"; then
    printf 'ChatGPT OAuth is not configured. Run: bash "%s" login\n' "$0" >&2
    return 1
  fi
  printf 'ChatGPT OAuth credentials found in the OpenCode profile.\n'
}

check_model() {
  local models
  models=$(profile_opencode models) || return
  if ! grep -Eq "^[[:space:]]*openai/${model//./[.]}([[:space:]]|$)" <<<"$models"; then
    printf 'Current OpenCode OAuth catalog does not list openai/%s.\n' "$model" >&2
    return 1
  fi
  printf 'OpenCode lists openai/%s. RTLScout reasoning preset: %s.\n' "$model" "$effort"
}

case "$action" in
  login)
    profile_opencode auth login openai --method chatgpt-browser
    check_login
    check_model
    exit
    ;;
  status)
    profile_opencode --version
    check_login
    check_model
    ;;
esac

docker_args=()
case "$action" in
  check)
    docker_args+=(--network none)
    ;;
  status)
    docker_args+=(--volume "$profile/data:/opencode-data")
    ;;
  smoke|run)
    check_login
    check_model
    runs="$runtime/rtlscout-plus-runs"
    mkdir -p "$runs"
    docker_args+=(
      --volume "$profile/data:/opencode-data"
      --volume "$runs:/runs"
    )
    ;;
esac

if [[ "$action" == run ]]; then
  bench_root="$(dirname -- "$agents")/experiments/rtl_agent"
  liberty="$agents/orfs_flow/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"
  test -d "$bench_root/morphcore_pe_multicycle"
  test -f "$liberty"
  docker_args+=(
    --volume "$bench_root:/benchmarks:ro"
    --volume "$liberty:/sky130_tt.lib:ro"
    --env SKY130_LIB_PATH=/sky130_tt.lib
  )
fi

# Supplementary group owns the tools under /home/vscode in this image.
exec docker run --rm --interactive --pull=never --user "$(id -u):$(id -g)" --group-add 1001 \
  --volume "$agents/rtlscout:/workspaces/rtl_scout:ro" \
  --volume "$binary:/usr/local/bin/opencode-original:ro" \
  --workdir /workspaces/rtl_scout \
  --env OPENCODE_DISABLE_AUTOUPDATE \
  "${docker_args[@]}" \
  --entrypoint /bin/bash morphcore-rtlscout:local -s -- "$action" "$model" "$effort" <<'CONTAINER'
set -euo pipefail
umask 077
action=$1
model=$2
export MORPHCORE_REASONING=$3
export PATH="/home/vscode/pyenv_eda/bin:/opt/tools/openroad/OpenROAD/bin:/opt/tools/opensta/app:/opt/tools/trace2power/bin:$PATH"
export PYTHONPATH="/workspaces/rtl_scout:/workspaces/rtl_scout/deps/spire-hdl"

shim=$(mktemp -d)
export HOME="$shim/home"
export XDG_CACHE_HOME="$HOME/cache" XDG_CONFIG_HOME="$HOME/config"
export XDG_DATA_HOME="$HOME/data" XDG_STATE_HOME="$HOME/state"
mkdir -p "$HOME"
cat > "$shim/opencode" <<'SHIM'
#!/usr/bin/env bash
set -euo pipefail
if [[ "${1:-}" == run ]]; then
  args=("$@")
  for ((i=1; i<${#args[@]}; i++)); do
    if [[ "${args[i]}" == -m ]]; then
      args[i+1]+="#$MORPHCORE_REASONING"
      break
    fi
  done
  set -- "${args[@]}"
elif [[ "${1:-}" == export ]]; then
  shift
  set -- session export "$@"
fi
export PWD="$(pwd -P)"
exec "$MORPHCORE_OPENCODE_BIN" --standalone "$@"
SHIM
chmod 700 "$shim/opencode"
export PATH="$shim:$PATH"
export MORPHCORE_OPENCODE_BIN=/usr/local/bin/opencode-original

if [[ "$action" == check ]]; then
  opencode --version
  opencode run --help 2>&1 | grep -F 'provider/model#variant'
  mkdir "$shim/workspace"
  cat > "$shim/print-args" <<'TEST'
#!/usr/bin/env bash
printf '%s\n' "$@"
TEST
  chmod 700 "$shim/print-args"
  MORPHCORE_OPENCODE_BIN="$shim/print-args" python - "$model" "$shim/workspace" <<'PYTHON'
import json
import os
from pathlib import Path
import subprocess
import sys
from types import SimpleNamespace

from rtlscout import runner
from rtlscout.opencode_backend import render_opencode_config
from rtlscout.run_benchmark import default_benchmarks_roots, load_benchmarks

model = sys.argv[1]
runner.KNOWN_PROVIDERS.add("openai")
assert runner.parse_model_spec(f"openai:{model}") == ("openai", model)
assert load_benchmarks(default_benchmarks_roots(), ["simple_adder"])
request = SimpleNamespace(provider="openai", model=model, design_db_skills=False)
(Path(sys.argv[2]) / "opencode.json").write_text(json.dumps(render_opencode_config(request)))

for session in ([], ["--session", "offline-test"]):
    args = ["run", *session, "-m", f"openai/{model}", "--agent", "rtl"]
    output = subprocess.check_output(["opencode", *args], text=True).splitlines()
    args[args.index("-m") + 1] += "#" + os.environ["MORPHCORE_REASONING"]
    assert output == ["--standalone", *args], output
output = subprocess.check_output(["opencode", "export", "offline-test"], text=True).splitlines()
assert output == ["--standalone", "session", "export", "offline-test"], output
print("Offline check passed: model selector, reasoning preset, sample lookup, and session export command.")
PYTHON
  cd -- "$shim/workspace"
  "$MORPHCORE_OPENCODE_BIN" debug agents | grep -w rtl
  exit
fi

# Keep the OAuth file visible when RTLScout changes HOME for an OpenCode run.
export XDG_DATA_HOME=/opencode-data
unset OPENAI_API_KEY OPENCODE_AUTH_JSON
if [[ "$action" == status ]]; then
  opencode auth list | grep -qiE '(^|[^a-z0-9])openai([^a-z0-9]|$)'
  models=$(opencode models)
  grep -Eq "^[[:space:]]*openai/${model//./[.]}([[:space:]]|$)" <<<"$models"
  printf 'RTLScout Docker sees the ChatGPT connection and openai/%s.\n' "$model"
  exit
fi

if [[ "$action" == smoke ]]; then
  set -- --benchmark simple_adder --cost-metric yosys_cells --wall-clock-min 1
else
  set -- --benchmarks-root /benchmarks --benchmark morphcore_pe_multicycle --cost-metric sky130_adp
fi

exec python -c '
from rtlscout import runner
from rtlscout.run_benchmark import main

# Only OpenCode needs to accept this provider; ReAct uses a separate launcher.
runner.KNOWN_PROVIDERS.add("openai")
main()
' --agent-backend opencode --model "openai:$model" --runs-dir /runs "$@"
CONTAINER
