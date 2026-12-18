#!/bin/bash
set -eu
export HOME=/tmp PYTHONPATH=/kit/runtime/site
export PATH=/kit/runtime/bin:/kit/runtime/binroot/bin:/usr/local/bin:/usr/bin:/bin
export LD_LIBRARY_PATH=/kit/runtime/support CAD_ROOT=/kit/runtime/binroot/lib
export PDK_ROOT=/kit/pdk PDK_PATH=/kit/pdk/sky130A PDKPATH=/kit/pdk/sky130A
export QT_QPA_PLATFORM=offscreen OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
cd /work
python3 -B create.py
magic -dnull -noconsole -rcfile "$PDKPATH/libs.tech/magic/sky130A.magicrc" < extract.tcl > magic.log 2>&1
tail -24 magic.log | cut -c1-200
head -9 extracted.spice
