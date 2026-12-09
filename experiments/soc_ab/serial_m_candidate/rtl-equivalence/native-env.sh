ulimit -c 0
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../../.." && pwd)
work=${MORPH_LEC_WORK:-$HOME/projects/morphcore-ibex/soc-timing/serial_m/front-proof}
ys="$HOME/.local/share/morphcore/orfs-tools-serial-proof/yosys/bin/yosys"
p="$root/physical/soc_sky130hd/artifacts"; v=serial_m_rim_north_10ns
export MORPH_LEC_WORK="$work"
core=$(awk '/Cpus_allowed_list/{print $2}' /proc/self/status | cut -d, -f1 | cut -d- -f1)
mkdir -p "$work"
if [[ ! -s "$work/no-core.so" || "$here/no-core.c" -nt "$work/no-core.so" ]]; then
  cc -shared -fPIC -O2 -o "$work/no-core.so" "$here/no-core.c"
fi
cap=(systemd-run --user --scope --quiet -p MemoryMax=850M -p MemorySwapMax=0 env "LD_PRELOAD=$work/no-core.so" taskset -c "$core")
"${cap[@]}" python3 -c 'from ctypes import CDLL; assert CDLL(None).prctl(3,0,0,0,0)==0'
export PATH="$(dirname "$ys"):$PATH"
