#!/usr/bin/env bash
set -euo pipefail
r="$(cd "$(dirname "$0")" && pwd)"
if [[ "${1:-}" == trial ]];then
 g=/job/scratch/klvs/leaftrial/test.gds
 top=trial_library
else
 g="${1:-/job/package/gds/openframe_project_wrapper.gds}"
 top=openframe_project_wrapper
fi
sha256sum "$g" "$r/physical.lvs" "$r/physical.sh" | tee design.sha256
if [[ "$top" = openframe_project_wrapper ]];then
 grep -q "^594cb073c0ff710840fa4d86d14716a8d6f52ab72c244af36ca2071ed83efc45 " design.sha256
fi
klayout -b -r "$r/physical.lvs" -rd "gds=$g" -rd "expected=$top" -rd "result=$PWD/derived.l2n.gz"
test -s derived.l2n.gz
sha256sum -c design.sha256
sha256sum derived.l2n.gz > derived.sha256
echo "KLayout hierarchy saved"
