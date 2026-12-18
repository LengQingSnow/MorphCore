"""Bind only a physical VNB label to a bulk shape lifted to the parent.
No inferred connection by master name. Each occurrence needs a parent-cluster test.
"""
from gold import check
HD='sky130_fd_sc_hd__'
DIODE=HD+'diode_2'
MASTERS={HD+i for i in ('fill_1','fill_2','fill_4','fill_8','conb_1','diode_2')}
PORT="P_WELL_122_16"
def check_projection(name,data):
    check(name in MASTERS and data['marker']=='122/16' and data['layer']=='64/59' and
          data['label']=='VNB' and data['local_port']==PORT,name,'unverified body marker')
    x,y=data['xy']
    l,b,r,t=data['rect']
    u,v,w,z=data['coverage']
    check(all(type(a)==int for a in [x,y,l,b,r,t,u,v,w,z]),name)
    check(u<=l<x<r<=w and v<=b<y<t<=z,name,'VNB label outside the well marker')
    if name==DIODE:
        a,c,d,e=data['diffusion']
        check((u,v,w,z)==(min(a,l),min(b,c),max(d,r),max(t,e)) and a<d and c<e,
              name,'diode not covered by the body region')
    else:check(data['coverage']==data['rect'],name)
    return PORT
def projected_pieces(data):
    yield data['rect']
    if 'diffusion' in data:
        x,y=data['xy']
        l,b,r,t=data['diffusion']
        # Span from the label (inside the marker) to all of the N+.
        # Keep the lower extension of 122/16 at its actual width.
        yield [min(l,x),min(b,y),max(r,x),max(t,y)]
def read_marker(k,layout,cell):
    def reg(layer,dt):
        return k.Region(cell.shapes(layout.layer(layer,dt))).merged()
    def coords(q):return [q.left,q.bottom,q.right,q.top]
    marker=reg(122,16)
    b=marker.bbox()
    check(cell.name in MASTERS and marker.size()==1 and marker.area()==b.area(),cell.name,'voltage marker')
    texts={(s.text.string,s.text.x,s.text.y) for s in cell.shapes(layout.layer(64,59)).each() if s.is_text()}
    check(len(texts)==1,cell.name,'p-well body labels',texts)
    label,x,y=next(iter(texts))
    data=dict(marker='122/16',label=label,layer='64/59',xy=[x,y],rect=coords(b),local_port=PORT)
    if cell.name==DIODE:
        diff=reg(65,20)&reg(93,44)&reg(81,23)
        check(diff.size()==1 and diff.area()==diff.bbox().area(),cell.name,'diode cathode')
        data['diffusion']=coords(diff.bbox())
        b=b+diff.bbox()
    data['coverage']=coords(b)
    # Include the full marker, the diode N+ rectangle and the strip between them.
    test=k.Region()
    for box in projected_pieces(data):test.insert(k.Box(*box))
    check(test.merged().size()==1,'disconnected well pieces',cell.name)
    check((test-(reg(236,0)|marker)).is_empty(),cell.name,'outside p-substrate')
    check((test&(reg(64,18)|reg(64,20))).is_empty(),cell.name,'well encroachment')
    check_projection(cell.name,data)
    return data
def validate_parent(data,ground):
    check(data['marker']=='122/16' and data['layer']=='l9' and data['cluster']==ground and ground,
          'ground label/contact mismatch')
    check(data['outside_area_nm2']==0 and data['total']==sum(data['markers'].values())>0,
          'uncovered well marker',data['outside_area_nm2'])
    check(set(data['projected'])==set(data['markers']),'uncovered body types')
    check(data['covered_area_nm2']>0,'no projected area')
    for n,entry in data['projected'].items():
        check_projection(n,entry)
        check(data['markers'][n]>0,n)
    return data['projected']
