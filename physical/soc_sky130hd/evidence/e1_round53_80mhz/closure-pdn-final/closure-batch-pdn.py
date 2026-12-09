"""Batch repair the remaining SRAM M4/via4 spacing hotspots on the verified candidate."""

import argparse
from collections import Counter, defaultdict
import json
from pathlib import Path
import re
import runpy
from xml.etree.ElementTree import parse


def parse_args():
    p = argparse.ArgumentParser(description=__doc__)
    for name in ("source","original","lef","plan","marker_db","signal_shapes","output"):
        p.add_argument(name, type=Path)
    p.add_argument("--extend-plan", type=Path)
    return p.parse_args()


def main():
    a = parse_args()
    helper = runpy.run_path(str(Path(__file__).with_name("repair-south-sram-top-via.py")))
    geom = runpy.run_path(str(Path(__file__).with_name("expand-sram-pdn.py")))
    Placement, put, gap_sq, solve = [helper[k] for k in ("Placement","put","gap_sq","solve")]
    coord, fill_re, via_re, mark_point = [helper[k] for k in ("COORD","FILL","VIA","MARK_POINT")]
    w,h,_=geom["lef_ports"](a.lef)
    _,via_defs,orig_rows,orig_stacks,_,_ = geom["load_def"](a.original,w,h)
    plans = {b["name"]:b for b in json.loads(a.plan.read_text())["banks"]}
    obstacles = json.loads(a.signal_shapes.read_text())
    expand = {(r["bank"],r["rail"],r["row_y_dbu"]) for r in json.loads(a.extend_plan.read_text())["rows"]
              if r["counts"].get("predicted_pairs")} if a.extend_plan else set()
    bands = {(name,rail,y):(y-800,y+800) for name,rail,y in orig_rows}
    bands.update({(name,s["net"],s["source_y_dbu"]):(s["low_dbu"],s["high_dbu"])
                  for name,b in plans.items() for s in b["overlays"]})
    by_bank = defaultdict(list)
    for name,rail,y in bands:
        by_bank[name].append((rail,y))
    rows = defaultdict(Counter)
    unattributed = []
    for item in parse(a.marker_db).findall("items/item"):
        rule=item.findtext("category").strip("'")
        if rule not in {"m4.2","via4.2"}:
            continue
        body=item.findtext("values/value")
        pts=[(round(float(x)*1000),round(float(y)*1000)) for x,y in mark_point.findall(body)]
        x,y=(sum(axis)/len(axis) for axis in zip(*pts))
        name=next((n for n,b in plans.items() if b["bbox_dbu"][0]-5000 <= x <= b["bbox_dbu"][2]+5000
                  and b["bbox_dbu"][1]-5000 <= y <= b["bbox_dbu"][3]+5000),None)
        if name:
            rail,row=min(by_bank[name],key=lambda r:abs(r[1]-y))
            rows[name,rail,row][rule]+=1
        else:
            unattributed.append([rule,x,y])
    sites={}
    for name,rail,row in rows:
        sites[name,rail,row] = sorted((x,y+dy,y) for n,x,y,dy in plans[name]["contacts"]
                                     if n==rail and abs(y-row)<=100)
    expected={(rail,x,y) for (name,rail,row), ss in sites.items() for x,y,_ in ss}
    actual=defaultdict(dict)
    insert=defaultdict(list)
    with a.source.open(encoding="ascii") as f:
        running=False
        for no,line in enumerate(f,1):
            s=line.strip()
            if s.startswith("SPECIALNETS "):
                running=True
            if s=="END SPECIALNETS":
                break
            if not running:
                continue
            if s.startswith("- "):
                rail=s.split()[1]
            if v:=via_re.match(line):
                x,y=map(int,v.groups()[:2])
                if (rail,x,y) in expected:
                    actual[rail,x,y]["via"]=(no,line,v[3])
            if m:=fill_re.match(line):
                (x,y),(u,v)=[tuple(map(int,p)) for p in coord.findall(line)]
                cy=(y+v)//2
                if x==u and (rail,x,cy) in expected:
                    half=int(m[2])//2
                    actual[rail,x,cy]["fill"]=(no,line,(x-half,min(y,v),x+half,max(y,v)))
    assert not [k for k in expected if "via" not in actual[k]]
    changes={}
    summary=[]
    for (name,rail,row),ss in sorted(sites.items()):
        low_y,high_y=bands[name,rail,row]
        left,_,right,_=plans[name]["bbox_dbu"]
        wide=(name,rail,row) in expand
        m5_obs=[q for q in obstacles[name]["met5"]
                if gap_sq((left,low_y-5200,right,high_y+5200),q)<1605**2]
        candidate_ranges=[]
        choices,fixed=[],[]
        for x,y,y0 in ss:
            orig=orig_stacks[name][rail,x,y0]
            got=actual[rail,x,y]
            top_name=got["via"][2]
            assert top_name==orig["met4"][1].split()[-1]
            cut,top,m5=via_defs[top_name]
            low=via_defs[orig["met3"][1].split()[-1]][2]
            actual_top=put(top,x,y)
            literal=Placement(0,got["fill"][2] if "fill" in got else actual_top,actual_top,put(cut,x,y),True)
            fixed.append(put(low,x,y))
            candidates=[literal]
            m4_obs=[b for b in obstacles[name]["met4"] if gap_sq((x-900,y-5300,x+900,y+5300),b)<305**2]
            c_obs=[b for b in obstacles[name]["via4"] if gap_sq((x-400,y-5300,x+400,y+5300),b)<805**2]
            ranges=[(y+m5[1],y+m5[3])]
            for delta in (0,*(v for step in range(170,4251,170) for v in (step,-step))):
                ny=y+delta
                m5lo,m5hi=ny+m5[1],ny+m5[3]
                if not (low_y<=m5lo and m5hi<=high_y):
                    if not wide or any(gap_sq((left,min(low_y,m5lo),right,max(high_y,m5hi)),q)<1605**2 for q in m5_obs):
                        continue
                if not delta and "fill" not in got:
                    continue
                l,h=(min(y,ny)-330,max(y,ny)+330) if delta else literal.strip[1::2]
                strap=(x-200,l,x+200,h)
                n_top,n_cut=put(top,x,ny),put(cut,x,ny)
                if any(gap_sq(s,q)<305**2 for s in (n_top,strap) for q in m4_obs):
                    continue
                if any(gap_sq(n_cut,q)<805**2 for q in c_obs):
                    continue
                candidates.append(Placement(delta,strap,n_top,n_cut,False))
                ranges.append((m5lo,m5hi))
            choices.append(candidates)
            candidate_ranges.append(ranges)
        counts=Counter()
        moves=[]
        if ss:
            cost,path=solve(choices,fixed)
            counts["predicted_pairs"]=cost[0]
            ymin=min([low_y]+[r[j][0] for r,j in zip(candidate_ranges,path)])
            ymax=max([high_y]+[r[j][1] for r,j in zip(candidate_ranges,path)])
            if ymin<low_y or ymax>high_y:
                assert wide
                ymin=(ymin//5)*5
                ymax=((ymax+4)//5)*5
                if (ymin+ymax)%10:
                    ymax+=5
                assert all(gap_sq((left,ymin,right,ymax),q)>=1600**2 for q in m5_obs)
                center=(ymin+ymax)//2
                x0,y0,_=ss[0]
                no=actual[rail,x0,y0]["via"][0]
                insert[no].append(f"      NEW met5 {ymax-ymin} + SHAPE STRIPE ( {left} {center} ) ( {right} {center} )\n")
                counts["met5_extensions"]+=1
            for (x,y,_),options,j in zip(ss,choices,path):
                chosen=options[j]
                if chosen.original:
                    continue
                got=actual[rail,x,y]
                _,l,_,h=chosen.strip
                patch=f"      NEW met4 400 + SHAPE DRCFILL ( {x} {l} ) ( {x} {h} )\n"
                if "fill" in got:
                    no,line,_=got["fill"]
                    if patch!=line:
                        changes[no]=patch
                else:
                    insert[got["via"][0]].append(patch)
                counts["patch_edits"]+=1
                if chosen.shift:
                    no,line,_=got["via"]
                    changes[no]=coord.sub(f"( {x} {y+chosen.shift} )",line,count=1)
                    moves.append([x,y,y+chosen.shift])
                    counts["via4_moves"]+=1
        summary.append(dict(bank=name,rail=rail,row_y_dbu=row,old_markers=rows[name,rail,row],
                            counts=counts,via4_moves=moves,contacts=len(ss)))
    a.output.mkdir()
    with a.source.open(encoding="ascii") as inp, (a.output/"soc-pdn.def").open("w",encoding="ascii",newline="\n") as out:
        for no,line in enumerate(inp,1):
            out.writelines(insert.get(no,()))
            out.write(changes.get(no,line))
    report=dict(rows=summary,unattributed=unattributed,updated_def_records=len(changes),inserted_met4=len(insert))
    (a.output/"batch-pdn.json").write_text(json.dumps(report,indent=2)+"\n")
    print(f"Rows={len(rows)} unmatched_markers={len(unattributed)} records_changed={len(changes)} insertions={len(insert)}")
    print(dict(sum((x["counts"] for x in summary),Counter())),flush=True)
    print([(x["bank"],x["row_y_dbu"],dict(x["counts"])) for x in summary if x["counts"]["predicted_pairs"]],flush=True)


if __name__=="__main__":
    main()
