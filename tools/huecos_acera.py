# huecos de tierra (o de baldosa hundida) entre aceras seguidas de un mismo lado de la calle
import sys
AV=sys.argv[1:]; sys.argv=sys.argv[:1]
exec(open('tools/aceras_esquinas.py',encoding='utf-8').read().split("if __name__=='__main__':")[0])
CP=[]
for S in json.load(open('godot/data/aceras_esquinas.json')):
    for key in ('piso','bordillo'):
        if key in S:
            for v in np.frombuffer(base64.b64decode(S[key]),'<f4').reshape(-1,3,3).astype('f8'):
                q=Polygon(v[:,[0,2]]); 
                if q.area>1e-4: CP.append(q)
CT=shapely.STRtree(CP)
OUT=[shapely.make_valid(Polygon(np.array(o).reshape(-1,2))) for o in M['outlines']]; OT=shapely.STRtree(OUT)
Nn=np.array(M['nodes']).reshape(-1,2)
TR=[shapely.LineString(Nn[r['p']]).buffer(r['w']/2+.3) for r in M['roads'] if r['k']==1 and len(r['p'])>1]; TT=shapely.STRtree(TR)
AR=[(a['k'],shapely.make_valid(Polygon(np.array(a['p']).reshape(-1,2)))) for a in M['areas']]; AT=shapely.STRtree([a[1] for a in AR])
RC,RB=3.2,1.6
def close(g,r): return G(shapely.make_valid(g).buffer(r,join_style=2,mitre_limit=2).buffer(-r-.001,join_style=2,mitre_limit=2))
TILE=40.0; MAR=16.0; BOLSA=90.0
def wall(l,O): return shapely.intersection(l,O.buffer(.06)).length
def hue(a):
    cx,cz=(a[0]+.5)*TILE,(a[1]+.5)*TILE; R=TILE/2+MAR
    m=(bx1>=cx-R)&(bx0<=cx+R)&(bz1>=cz-R)&(bz0<=cz+R); k=kind[m]
    if not (ROAD[k].any() and PAV[k].any()): return []
    try:
        box,A,lo,hi,oth,flr=floors(cx,cz,R)
        if hi.is_empty or A.is_empty: return []
        cor=AND(OR(*[CP[i] for i in CT.query(box)]),box); Q=OR(hi,cor); Q=G(Q.buffer(.03,join_style=2).buffer(-.03,join_style=2))
        O=AND(OR(*[OUT[i] for i in OT.query(box)]),box); tr=OR(*[TR[i] for i in TT.query(box)]); par=OR(*[AR[i][1] for i in AT.query(box)])
        busy=OR(Q,O,A,lo,oth.buffer(.02),tr,par); free=SUB(box,busy); free=G(free.buffer(-.04,join_style=2).buffer(.04,join_style=2))
        edge=box.exterior.buffer(.05); T=shapely.box(cx-TILE/2,cz-TILE/2,cx+TILE/2,cz+TILE/2); r=[]
        c1=close(Q,RC)
        for f in parts(free):
            if f.intersects(edge) or f.area>=BOLSA:
                tipo='franja'; l=parts(G(AND(AND(f,c1),A.buffer(7.5)).buffer(-.06,join_style=2).buffer(.06,join_style=2)))
            else: tipo='bolsa'; l=[Polygon(f.exterior)] if False else [f]
            for q in l:
                if q.area<.12 or not T.covers(q.representative_point()): continue
                e=q.exterior; w=wall(e,O); t=shapely.intersection(e,Q.buffer(.07)).length; resto=max(0,e.length-w-t)
                r.append(dict(tipo=tipo,a=round(q.area,2),bajo=0,muro=round(w/e.length,2),toca=round(t/max(.01,e.length-w),2),tocam=round(t,2),calz=round(q.distance(A),2),mano=round(q.distance(flr),2) if not flr.is_empty else 9,areas=[],p=[round(v,2) for v in q.representative_point().coords[0]],g=shapely.to_wkt(q,rounding_precision=3)))
        return r
    except shapely.errors.GEOSException as e: return [dict(roto=1,a=0,p=[cx,cz])]
if __name__=='__main__':
    t0=time.time(); J=tiles() if len(AV)<4 else [t for t in tiles() if abs((t[0]+.5)*TILE-float(AV[1]))<float(AV[3]) and abs((t[1]+.5)*TILE-float(AV[2]))<float(AV[3])]
    with Pool(6) as p: r=[q for l in p.map(hue,J,chunksize=4) for q in l]
    json.dump(r,open(AV[0],'w')); g=[q for q in r if 'roto' not in q]
    print(len(J),'cuadros',len(r)-len(g),'rotos;',len(g),'huecos',round(sum(q['a'] for q in g)),'m2',round(time.time()-t0),'s')
    for ti in ('bolsa','franja'):
        for lo_,hi_ in ((.12,.5),(.5,1),(1,2),(2,5),(5,15),(15,40),(40,9999)):
            l=[q for q in g if lo_<=q['a']<hi_ and q['tipo']==ti]; print(ti,'%5.1f-%5.0f m2'%(lo_,hi_),len(l),round(sum(q['a'] for q in l)),'m2; toca>=.5:',sum(q['toca']>=.5 for q in l),'a mano',sum(q['mano']<.12 for q in l),'lejos',sum(q['calz']>7 for q in l))
