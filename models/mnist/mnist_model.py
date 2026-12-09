"""Quantize a bias-free trained MLP, evaluate with integers, and pack UART model frames."""
import argparse
import hashlib
import json
import os
from pathlib import Path
os.environ["OPENBLAS_NUM_THREADS"] = "2"
import numpy as np
from train import BASE, FIT, load_data, SEED

MODES = {"int4":(0,4,4),"int8":(1,8,8),"int16":(2,16,16),"mixed":(3,8,4)}
SAMPLES = (0,1,2)

def scale_weights(w,bits,percentile):
    bound = float(np.percentile(abs(w),percentile))
    limit = (1 << (bits-1)) - 1
    scale = limit/bound
    return scale, np.clip(np.rint(w.astype(np.float64)*scale),-limit,limit).astype(np.int64)

def pixels(x,bits):
    # Exact nearest for nonnegative integer pixels with odd denominator 255 (no ties).
    return (x.reshape(-1,784).astype(np.int64)*((1<<(bits-1))-1)+127)//255

def right_shift(x,s):
    if s == 0:
        return x
    return np.sign(x)*((np.abs(x)+(1<<(s-1)))>>s)

def shifts(x,maxval):
    bound = max(1.,float(np.percentile(x,99.5))/maxval)
    center = int(np.ceil(np.log2(bound)))
    return sorted({max(0,center+d) for d in (-2,-1,0,1)})

def calibrate(x,y,w1,w2,b1,b2):
    x = pixels(x,b1)
    label = y.reshape(-1)
    qmax=(1<<(b2-1))-1
    best=None
    for pc1 in ((99.,99.7,100.) if b1==4 else (100.,)):
        s1,a=scale_weights(w1,b1,pc1)
        first=np.maximum(x@a,0)
        for sh1 in shifts(first,qmax):
            h=np.minimum(right_shift(first,sh1),qmax)
            for pc2 in ((99.,99.7,100.) if b2==4 else (100.,)):
                s2,b=scale_weights(w2,b2,pc2)
                acc=h@b
                # Preserve signed score separation while allowing the largest calibration magnitude.
                sh2=0
                while np.abs(right_shift(acc,sh2)).max()>32767:
                    sh2+=1
                scores=np.clip(right_shift(acc,sh2),-32768,32767)
                ok=int(np.count_nonzero(scores.argmax(1)==label))
                saturation=int(np.count_nonzero(right_shift(first,sh1)>qmax))
                rank=(ok,-saturation,pc1+pc2,-sh1)
                if best is None or rank>best[0]:
                    best=(rank,dict(w1_scale=s1,w2_scale=s2,w1_pct=pc1,w2_pct=pc2,
                        shift1=sh1,shift2=sh2,calibration_correct=ok,
                        calibration_count=len(label),calibration_relu_saturations=saturation),a,b)
    return best[1:]

def infer(qx,a,b,sh1,sh2,bits2):
    h=np.clip(right_shift(qx@a,sh1),0,(1<<(bits2-1))-1)
    z=np.clip(right_shift(h@b,sh2),-32768,32767)
    return h,z

def storage_bytes(a,width):
    return a.astype("<i2" if width==16 else "i1").tobytes(order="C")

def weight_bytes(w,bits):
    if bits==8:
        k,n = w.shape
        padded=np.pad(w,((0,0),(0,(-n)%4)))
        return storage_bytes(padded.reshape(k,-1,4).transpose(1,0,2),bits)
    return storage_bytes(w.T,bits)

def packet(mode,px,w1,w2,sh1,sh2):
    tag,b1,b2=MODES[mode]
    return bytes((ord("M"),ord("C"),1,tag,sh1,sh2))+storage_bytes(px,b1)+weight_bytes(w1,b1)+weight_bytes(w2,b2)

def evaluate():
    with load_data() as d:
        xc,yc=d["x_train"][FIT:],d["y_train"][FIT:]
        xt,yt=d["x_test"],d["y_test"]
    model=BASE/"weights.npz"
    with np.load(model) as w:
        w1,w2=w["w1"],w["w2"]
    float_logits=np.maximum(xt.reshape(-1,784).astype("f4")/255 @ w1,0)@w2
    result=dict(seed=SEED,training_count=FIT,calibration_count=len(yc),test_count=len(yt),
        sample_indices=SAMPLES,weights_sha256=hashlib.sha256(model.read_bytes()).hexdigest(),
        float32_correct=int(np.count_nonzero(float_logits.argmax(1)==yt)),modes={})
    frames=BASE/"frames"
    frames.mkdir(exist_ok=True)
    for mode,(_,b1,b2) in MODES.items():
        params,a,b=calibrate(xc,yc,w1,w2,b1,b2)
        sh1,sh2=params["shift1"],params["shift2"]
        correct=0
        for pos in range(0,len(yt),256):
            _,z=infer(pixels(xt[pos:pos+256],b1),a,b,sh1,sh2,b2)
            correct+=int(np.count_nonzero(z.argmax(1)==yt[pos:pos+256]))
        record=dict(**params,test_correct=correct,accuracy=correct/len(yt),samples=[])
        print(mode,sh1,sh2,correct,len(yt),flush=True)
        for i in SAMPLES:
            px=pixels(xt[i:i+1],b1)
            h,z=infer(px,a,b,sh1,sh2,b2)
            data=packet(mode,px,a,b,sh1,sh2)
            stem=f"{mode}_{i}"
            (frames/(stem+".bin")).write_bytes(data)
            sample=dict(index=i,label=int(yt[i]),prediction=int(z.argmax()),hidden=h[0].tolist(),
                        scores=z[0].tolist(),bytes=len(data),sha256=hashlib.sha256(data).hexdigest())
            record["samples"].append(sample)
            (frames/(stem+".json")).write_text(json.dumps(sample,indent=2)+"\n")
        result["modes"][mode]=record
    (BASE/"evaluation.json").write_text(json.dumps(result,indent=2)+"\n")

def export(mode,index,out):
    if not 0<=index<10000: raise ValueError("test index must be 0..9999")
    record=json.loads((BASE/"evaluation.json").read_text())["modes"][mode]
    _,b1,b2=MODES[mode]
    with np.load(BASE/"weights.npz") as w, load_data() as d:
        _,a=scale_weights(w["w1"],b1,record["w1_pct"])
        _,b=scale_weights(w["w2"],b2,record["w2_pct"])
        x=pixels(d["x_test"][index:index+1],b1)
        y=int(d["y_test"][index])
    sh1,sh2=record["shift1"],record["shift2"]
    h,z=infer(x,a,b,sh1,sh2,b2)
    out.write_bytes(packet(mode,x,a,b,sh1,sh2))
    print(json.dumps(dict(index=index,label=y,prediction=int(z.argmax()),hidden=h[0].tolist(),scores=z[0].tolist())))

if __name__ == '__main__':
    parser=argparse.ArgumentParser()
    sub=parser.add_subparsers(dest='cmd',required=True)
    sub.add_parser('evaluate')
    p=sub.add_parser('pack')
    p.add_argument('mode',choices=MODES)
    p.add_argument('index',type=int)
    p.add_argument('output',type=Path)
    args=parser.parse_args()
    if args.cmd=='evaluate': evaluate()
    else: export(args.mode,args.index,args.output)
