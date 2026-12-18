#!/bin/bash
set -eu
export HOME=/tmp PYTHONPATH=/kit/runtime/site
export PATH=/kit/runtime/bin:/kit/runtime/binroot/bin:/usr/local/bin:/usr/bin:/bin
export LD_LIBRARY_PATH=/kit/runtime/support CAD_ROOT=/kit/runtime/binroot/lib
export PDK_ROOT=/kit/pdk PDK_PATH=/kit/pdk/sky130A PDKPATH=/kit/pdk/sky130A
export QT_QPA_PLATFORM=offscreen OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
cd /work
python3 -B - <<'PY'
from pathlib import Path
import re
src=Path('/kit/pdk/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice').read_text()
ref=Path('morph_leaf_x32.spice').read_text()
for i in [4,16]:
 ref+=re.search(r'(?ms)^\.subckt sky130_fd_sc_hd__clkinv_'+str(i)+r' .*?^\.ends.*?$',src)[0]+'\n'
Path('leaf-ref.spi').write_text(ref)
PY
netgen -batch lvs 'lvs.spice morph_leaf_x32' 'leaf-ref.spi morph_leaf_x32' "$PDKPATH/libs.tech/netgen/sky130A_setup.tcl" leaf-compare.log -json >netgen.log 2>&1
tail -14 leaf-compare.log
tail -3 netgen.log
grep -q 'Circuits match uniquely' leaf-compare.log
