#!/usr/bin/env bash
set -euo pipefail
test "$PWD" = /out
export KIT=${KIT:-/job/verification}
export PATH=$KIT/runtime/bin:$KIT/runtime/binroot/bin:/usr/local/bin:/usr/bin:/bin
export LD_LIBRARY_PATH=$KIT/runtime/support CAD_ROOT=$KIT/runtime/binroot/lib
export PYTHONPATH=$KIT/runtime/site
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
p=$KIT/runtime/site/cf_precheck
f=$p/be_checks
sp=/job/scratch/klvs/$1
sha256sum "$sp/openframe_project_wrapper.gds.spice.gz" /job/package/gds/openframe_project_wrapper.gds \
 "$p/config.py" "$p/checks/oeb.py" "$p/checks/_oeb_report.py" "$f/run_oeb_check" "$f/run_openframe_check" \
 "$f/tech/sky130A"/{spi2cdl,cvcrc,cvc.models,cvc.power.openframe_project_wrapper} "$(command -v cvc_rv)" > input.sha256
cat input.sha256
cvc_rv --version
/usr/bin/python3 -Bu /job/klvs/recipe/check_oeb.py "$sp" 2>&1 | tee oe-stage.log
grep -F 'Running: run_oeb_check --noextract' oe-stage.log
sha256sum -c input.sha256
cat outputs/reports/cvc.oeb.report
