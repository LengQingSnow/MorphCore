"""Decode the wire protocol independently and recompute every representative output with Python ints."""
import hashlib
import json
import struct
from pathlib import Path

BASE=Path(__file__).resolve().parent

def signed_elements(stream,width,count):
    stride=2 if width==16 else 1
    raw=stream.read(stride*count)
    if len(raw)!=stride*count:
        raise ValueError("short frame")
    vals=struct.unpack("<"+str(count)+("h" if width==16 else "b"),raw)
    if width==4 and not all(-8<=x<=7 for x in vals):
        raise ValueError("invalid sign-extended INT4")
    return vals

def layer(stream,x,n,bits,shift,output_bits,relu):
    k=len(x)
    if bits==8:
        cols=[[] for _ in range(n)]
        for base in range(0,n,4):
            for _ in range(k):
                group=signed_elements(stream,8,4)
                for lane,w in enumerate(group):
                    if base+lane<n:
                        cols[base+lane].append(w)
                    elif w:
                        raise ValueError("nonzero padded column")
    else:
        cols=[signed_elements(stream,bits,k) for _ in range(n)]
    out=[]
    for col in cols:
        acc=sum(left*right for left,right in zip(x,col))
        if shift:
            quot,rem=divmod(abs(acc),1<<shift)
            acc=(1 if acc>=0 else -1)*(quot+(2*rem >= (1<<shift)))
        lo=0 if relu else -(1<<(output_bits-1))
        out.append(min((1<<(output_bits-1))-1,max(lo,acc)))
    return out

def golden_from_frame(file):
    with file.open("rb") as stream:
        if stream.read(3)!=b"MC\x01":
            raise ValueError("invalid header")
        tag,shift1,shift2=stream.read(3)
        bits1,bits2=((4,4),(8,8),(16,16),(8,4))[tag]
        x=signed_elements(stream,bits1,784)
        h=layer(stream,x,32,bits1,shift1,bits2,True)
        z=layer(stream,h,10,bits2,shift2,16,False)
        if stream.read(1): raise ValueError("extra frame bytes")
    return h,z

def check():
    lines=[]
    for name in ("int4","int8","int16","mixed"):
        for index in (0,1,2):
            path=BASE/"frames"/f"{name}_{index}.bin"
            ref=json.loads(path.with_suffix(".json").read_text())
            h,z=golden_from_frame(path)
            if h!=ref["hidden"] or z!=ref["scores"]:
                raise ValueError(f"integer output mismatch: {path}")
            if z.index(max(z))!=ref["prediction"] or hashlib.sha256(path.read_bytes()).hexdigest()!=ref["sha256"]:
                raise ValueError(f"class/hash mismatch: {path}")
            lines.append(f"PASS {path.name}: hidden 32/32, logits 10/10, digit {ref['prediction']}, expected label {ref['label']}")
    print("\n".join(lines))
    (BASE/"frame_checks.log").write_text("\n".join(lines)+"\n")
if __name__=="__main__":
    check()
