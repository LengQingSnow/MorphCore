"""Land five existing signal-port labels inside connected drawing metal."""

import json
from pathlib import Path
import re
import sys


source,out,log=map(Path,sys.argv[1:])
segments={
    "clk_i": "met3 ( 1719500 273700 ) ( 1719850 * 0 )",
    "gpio_i[2]": "met3 ( 200 976820 ) ( 700 * 0 )",
    "gpio_i[4]": "met2 ( 888950 120 ) ( * 540 0 )",
    "uart_rx_i": "met3 ( 200 877540 ) ( 700 * 0 )",
    "uart_tx_o": "met2 ( 888030 120 ) ( * 540 0 )",
}
done=set()
with source.open(encoding="ascii") as f,out.open("w",encoding="ascii",newline="\n") as g:
    read=False
    route=False
    net=None
    for line in f:
        s=line.strip()
        if s.startswith("NETS "):
            read=True
        if s=="END NETS":
            read=False
        if read and s.startswith("- "):
            net=s.split()[1].replace("\\","")
            route=False
        if read and s.startswith("+ ROUTED "):
            route=True
        if read and net in segments and s.endswith(";"):
            assert net not in done
            assert route, f"Missing routed path for {net}"
            if s!=";":
                g.write(line[:line.rindex(";")].rstrip()+"\n")
            g.write("      NEW "+segments[net]+" ;\n")
            done.add(net)
        else:
            g.write(line)
assert done==set(segments), sorted(set(segments)-done)
log.write_text(json.dumps(segments,indent=2)+"\n")
