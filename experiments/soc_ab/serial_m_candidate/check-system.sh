#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../.." && pwd)
export SOC_RELEASE_RTL="$here/generated/morphcore_soc.v"
export SOC_RELEASE_RESULTS="$here/simulation"
bash "$root/experiments/soc_system/release-regression.sh"
