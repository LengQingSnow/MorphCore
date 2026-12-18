"""Read the instantiated ROM case table and compare the built little-endian bytes."""
import re,sys,hashlib
from pathlib import Path
path=Path(__file__).resolve().parents[1]
rtl=(path/'verilog/rtl/morphcore_soc.v').read_text(encoding='utf8')
source=rtl.split('module morphcore_boot_rom (',1)[1].split('endmodule',1)[0]
rows=re.findall(r"12'd(\d+): data_o <= 32'h([a-fA-F0-9]{8});",source)
if len(rows)!=len(dict(rows)) or "default: data_o <= 0;" not in source:sys.exit('Unexpected ROM representation')
rom=bytearray(16384)
for loc,word in rows:
    off=int(loc)*4
    if off>=len(rom):sys.exit('Invalid address')
    rom[off:off+4]=int(word,16).to_bytes(4,'little')
image=(Path(sys.argv[1]) if len(sys.argv)>1 else path/'firmware/soc.bin').read_bytes()
sig=hashlib.sha256(image).hexdigest()
if sig!='35ed2505a28c70f10bf8c8c295e1158d87a166d9b169083b4ee4cfdfb8949256':sys.exit('Unexpected image')
if len(image)!=4288 or rom[:len(image)]!=image or any(rom[len(image):]):sys.exit('ROM bytes differ')
print('PASS',len(image),'bytes identical. Other',len(rom)-len(image),'bytes zero.',sig)
