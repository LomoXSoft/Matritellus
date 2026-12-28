"""The raised pavement and its kerb carried out to the asphalt, over the flat floor that showed beyond it
(godot/data/aceras_esquinas.json, laid by aceras_esquinas.gd). First `run_tests.py "calzada perfiles"`, which writes the
finished town's floors (logs/suelos064/tris.bin); then this, some three minutes. Again whenever houses or streets change."""
import sys, json, base64, time, collections, math, numpy as np, shapely
from shapely.geometry import Polygon, Point, MultiPolygon
from shapely.ops import unary_union
from multiprocessing import Pool
D='logs/suelos064/'
T=np.fromfile(D+'tris.bin','<f4').reshape(-1,10)
K=json.load(open(D+'clases.json',encoding='utf-8'))
kind=T[:,0].astype(int); X=T[:,[1,4,7]].astype('f8'); Y=T[:,[2,5,8]].astype('f8'); Z=T[:,[3,6,9]].astype('f8')
bx0,bx1,bz0,bz1=X.min(1),X.max(1),Z.min(1),Z.max(1)
def short(k):
    a,b=K[k].split('|',1); b='PAV' if 'BLO' in b else 'GROUND' if 'uniform sam' in b else 'WALL' if 'ONE_FACE' in b else b[:22]
    return a.replace('.gd','')+':'+b
SH=[short(i) for i in range(len(K))]
def road(k): return 'world.gd' in K[k] and '**asfalto' in K[k]
ROAD=np.array([road(i) for i in range(len(K))]); PAV=np.array([s=='world:PAV' for s in SH]); GR=np.array([s=='world:GROUND' for s in SH])
M=json.load(open('godot/data/map.json',encoding='utf-8')); RL=M['relief']; RH=np.array(RL['h']).reshape(RL['nz'],RL['nx'])*.01
def height(x,z):
    fx=np.clip((np.asarray(x)-RL['x0'])/RL['g'],0,RL['nx']-1.001); fz=np.clip((np.asarray(z)-RL['z0'])/RL['g'],0,RL['nz']-1.001)
    i=fx.astype(int); j=fz.astype(int); fx=fx-i; fz=fz-j; a=RH[j,i]; c=RH[j+1,i+1]; b=RH[j,i+1]; d=RH[j+1,i]
    return np.where(fx>=fz,a+fx*(b-a)+fz*(c-b),a+fz*(d-a)+fx*(c-d))
EL=Y.mean(1)-height(X.mean(1),Z.mean(1))
GOES=np.array([q.split(':')[0] in ('car','npc','perro','perros','matojos','cacas','traffic') for q in SH]); HOUSE=np.array([q=='world:WALL' for q in SH])
KERB=.2; REACH=2.5; R=16.0
def G(g):
    if g.is_empty: return MultiPolygon()
    g=shapely.set_precision(shapely.make_valid(g),.002)
    return MultiPolygon([q for q in parts(g)])
def NEAR(tree,l,g,d):
    """what of a list of big shapes lies within d of g: only that much of them is looked at"""
    b=g.bounds; q=shapely.box(b[0]-d-.5,b[1]-d-.5,b[2]+d+.5,b[3]+d+.5); return [shapely.clip_by_rect(l[i],*q.bounds) for i in tree.query(q)]
def AND(a,b): return G(shapely.intersection(G(a),G(b),grid_size=.002))
def SUB(a,b): return G(shapely.difference(G(a),G(b),grid_size=.002))
def OR(*l): return G(shapely.union_all([G(x) for x in l],grid_size=.002))
def polys(m):
    p=[Polygon([(X[t][q],Z[t][q]) for q in range(3)]) for t in m]
    return G(shapely.union_all([q if q.is_valid else q.buffer(0) for q in p if q.area>1e-6],grid_size=.002)) if p else MultiPolygon()
def parts(g): return [] if g.is_empty else [q for q in (g.geoms if hasattr(g,'geoms') else [g]) if q.geom_type=='Polygon' and q.area>1e-4]
STRIPS=[]
for s in json.load(open('godot/data/asfalto_bordillos.json')):
    for a,b in zip(s,s[1:]):
        q=Polygon([a[:2],a[2:],b[2:],b[:2]]); STRIPS.append(q if q.is_valid else q.buffer(0))
TREE=shapely.STRtree(STRIPS)
def floors(cx,cz,R=R):
    m=np.flatnonzero((bx1>=cx-R)&(bx0<=cx+R)&(bz1>=cz-R)&(bz0<=cz+R)); box=shapely.box(cx-R,cz-R,cx+R,cz+R)
    k=kind[m]; e=EL[m]
    A=AND(OR(polys(m[ROAD[k]]),*[STRIPS[i] for i in TREE.query(box)]),box)
    lo=AND(polys(m[PAV[k]&(e<-.02)]),box); hi=AND(polys(m[PAV[k]&(e>=-.02)&(e<.2)]),box)
    o=(~PAV[k])&(~ROAD[k])&(~GR[k])&(~GOES[k])&(e>-.055)&(e<1.6)
    oth=AND(polys(m[o&(e<.06)]),box); flr=AND(polys(m[o&(e<.35)&(~HOUSE[k])]),box)      # (a floor somebody laid by hand is left alone)
    return box,G(A),G(lo),G(hi),G(oth),MultiPolygon([q for q in parts(G(flr)) if q.area>1.6 and q.buffer(-.3).area>.3])
SQUARE=160.0; TILE=24.0; EDGE=6.0
def one(a):
    """a tile of the town: the pieces of floor and of kerb in it (worked out EDGE beyond it, so that they meet)"""
    cx,cz=(a[0]+.5)*TILE,(a[1]+.5)*TILE; R=TILE/2+EDGE; none=(MultiPolygon(),)*4+({},)
    m=(bx1>=cx-R)&(bx0<=cx+R)&(bz1>=cz-R)&(bz0<=cz+R); k=kind[m]; e=EL[m]
    if not (ROAD[k].any() and (PAV[k]&(e<-.02)).any() and (PAV[k]&(e>=-.02)&(e<.2)).any()): return none
    box,A,lo,hi,oth,flr=floors(cx,cz,R)
    if lo.is_empty or hi.is_empty or A.is_empty: return none
    L=SUB(lo,OR(A.buffer(.005),hi.buffer(.005)))
    near=G(A.buffer(KERB,join_style=2))
    L=AND(SUB(L,OR(near,oth.buffer(.02))),A.buffer(3.4)); F=AND(L,hi.buffer(REACH,join_style=2,mitre_limit=1.6))
    F=AND(F.buffer(-.12,join_style=2).buffer(.12,join_style=2),F)
    T=shapely.box(cx-TILE/2,cz-TILE/2,cx+TILE/2,cz+TILE/2)
    hand=[q for q in parts(L) if q.distance(flr)<.12]; bad=OR(*[q.buffer(1.0) for q in parts(flr)]) if hand and not flr.is_empty else MultiPolygon()
    if not bad.is_empty: L=SUB(L,bad); F=SUB(F,bad)                       # (nothing up against a floor laid by hand)
    W=AND(SUB(SUB(near,A),hi.buffer(-.03)),lo.buffer(.02))                  # (where its kerb would go)
    return AND(F,T),AND(L,T),AND(W,T),AND(hi,T),{}
def safe(a):
    try: return one(a)
    except shapely.errors.GEOSException as e: return (MultiPolygon(),)*4+({'broken tile %d,%d'%tuple(a):1},)
def tiles():
    N=np.array(M['nodes']).reshape(-1,2); t=set()
    for ro in M['roads']:
        if ro['k']!=0: continue
        for a,b in zip(ro['p'],ro['p'][1:]):
            n=max(1,int(math.dist(N[a],N[b])/3)); q=N[a]+(N[b]-N[a])*(np.arange(n+1)/n)[:,None]
            for dx in (-7,0,7):
                for dz in (-7,0,7): t.update(map(tuple,np.floor((q+(dx,dz))/TILE).astype(int)))
    return sorted(t)
def facets(g):
    """cut along the ground's own triangles, so that each piece lies on one"""
    w=RL['g']; x0,z0,x1,z1=g.bounds
    for i in range(int((x0-RL['x0'])//w),int((x1-RL['x0'])//w)+1):
        for j in range(int((z0-RL['z0'])//w),int((z1-RL['z0'])//w)+1):
            x=RL['x0']+i*w; z=RL['z0']+j*w
            for t in ([(x,z),(x+w,z),(x+w,z+w)],[(x,z),(x+w,z+w),(x,z+w)]):
                q=Polygon(t)
                if q.intersects(g): yield from parts(shapely.intersection(g,q))
def flat(gs):
    v=[]
    for g in gs:
        for q in facets(g):
            for t in shapely.constrained_delaunay_triangles(q).geoms:
                if t.area<2e-4: continue
                a,b,c=[p[:2] for p in list(t.exterior.coords)[:3]]
                if (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])<0: b,c=c,b      # (all turning the way the streets' do)
                v+=[a,b,c]
    v=np.array(v).reshape(-1,2); return np.column_stack([v[:,0],height(v[:,0],v[:,1]),v[:,1]]).astype('<f4')
def mask(gs):
    """where one stands on them: squares of 8 m, a bit every 25 cm, 18 cm over the edge (MapData.on_corner)"""
    cells={}
    for g in gs:
        for i in range(int(g.bounds[0]//8),int(g.bounds[2]//8)+1):
            for j in range(int(g.bounds[1]//8),int(g.bounds[3]//8)+1):
                q=shapely.clip_by_rect(g,i*8-1,j*8-1,i*8+9,j*8+9)
                if q.is_empty: continue
                x=i*8+(np.arange(32)+.5)*.25; z=j*8+(np.arange(32)+.5)*.25; X_,Z_=np.meshgrid(x,z); q=q.buffer(.18); shapely.prepare(q)
                w=shapely.contains_xy(q,X_,Z_)
                if w.any(): cells[i,j]=cells.get((i,j),False)|w
    k=sorted(cells); return np.array(k,'<i4'),np.concatenate([np.packbits(cells[c].reshape(-1),bitorder='little') for c in k])
def rim(gs,hid,edge):
    """the edge that shows, two points to a stretch, its outside on the right"""
    H=shapely.STRtree(hid); E=shapely.STRtree(edge); out=[]
    by=lambda p: len(E.query(Point(p).buffer(.45),predicate='intersects'))>0
    for q in gs:
        c=list(shapely.geometry.polygon.orient(q,1.0).exterior.coords)
        for a,b in zip(c,c[1:]):
            if math.dist(a,b)<.12: continue
            e=shapely.LineString([a,b])
            for i in H.query(e):
                e=e.difference(hid[i])
                if e.is_empty: break
            for g in (e.geoms if hasattr(e,'geoms') else [e]):
                if g.geom_type!='LineString' or g.length<.12: continue
                p,r=g.coords[0],g.coords[-1]
                if not (by(p) or by(r)): continue                       # (the side of the houses: nobody sees it)
                n=max(1,math.ceil(g.length/6))
                for i in range(n): out+=[[p[k]+(r[k]-p[k])*(i+j)/n for k in (0,1)] for j in (0,1)]
    v=np.array(out).reshape(-1,2); return np.column_stack([v[:,0],height(v[:,0],v[:,1]),v[:,1]]).astype('<f4')
def crossings():
    N=np.array(M['nodes']).reshape(-1,2); nb=collections.defaultdict(list)
    for ro in M['roads']:
        if ro['k']!=0: continue
        for a,b in zip(ro['p'],ro['p'][1:]): nb[a].append(b); nb[b].append(a)
    J=[]
    for i,l in nb.items():
        if len(l)==2:
            u=N[l[0]]-N[i]; v=N[i]-N[l[1]]; t=abs(math.degrees(math.atan2(u[0]*v[1]-u[1]*v[0],u@v)))
            if t<25: continue
        elif len(l)<3: continue
        J.append(tuple(map(float,N[i])))
    return J
def twice(F,KB,keys,bits):
    """The houses' own kerbs with ours beside them (the user, 26 Dec 2026: «Búscalos»): a slab that stops a few centimetres short of
    the asphalt left its kerb (casas.gd's _acera, half a metre at a time) next to the one at the road's edge, and two ran side
    by side. Of those only ours stays: where theirs was goes in "dobles" (MapData.kerb_twice), and ours goes on all along."""
    cells={tuple(c):i for i,c in enumerate(keys.tolist())}; B=bits.reshape(-1,128)
    def on(x,z):
        i=cells.get((math.floor(x/8),math.floor(z/8))); b=(math.floor(z*4)&31)*32+(math.floor(x*4)&31)
        return i is not None and bool(B[i][b>>3]>>(b&7)&1)
    e=Y-height(X,Z); slab=np.array(['world.gd' in q and '#define BLO' in q for q in K]); ed=collections.defaultdict(list)
    for t in np.flatnonzero(slab[kind]&(np.abs(e-.03)<.006).all(1)):
        p=[(X[t,j],Z[t,j]) for j in range(3)]
        for j in range(3):
            a,b,c=p[j],p[j-2],p[j-1]; ed[tuple(sorted((round(q[0]*500),round(q[1]*500)) for q in (a,b)))].append((a,b,c))
    t=np.flatnonzero(ROAD[kind]); A=shapely.polygons(np.stack([X[t],Z[t]],-1)); A=np.array(list(A[shapely.area(A)>1e-4])+STRIPS,object); at=shapely.STRtree(A)
    ft=shapely.STRtree(F); spots=[]; new=[]; total=0.0
    for v in ed.values():
        a,b,c=v[0]; l=math.dist(a,b)
        if len(v)>1 or l<.3 or l>2.6: continue                     # (inside a slab; its foot along the wall is told apart below, by the road)
        u=((b[0]-a[0])/l,(b[1]-a[1])/l); n=(u[1],-u[0])
        if (c[0]-a[0])*n[0]+(c[1]-a[1])*n[1]>0: n=(-n[0],-n[1])
        s=lambda t,d: (a[0]+(b[0]-a[0])*t+n[0]*d,a[1]+(b[1]-a[1])*t+n[1]*d)
        m=Point(s(.5,.35))
        if min([A[i].distance(m) for i in at.query(m.buffer(.6))],default=9)>.55: continue
        cut=[on(*s((h+.5)/4,.3)) or on(*s((h+.5)/4,.5)) for h in range(-1,5)]      # (as casas.gd does it)
        for h in range(1,5):
            if not cut[h] and cut[h-1] and cut[min(h+1,5)]: cut[h]=True
        for h in range(4):
            if cut[h+1]: continue
            q=Polygon([s(h/4,0),s((h+1)/4,0),s((h+1)/4,.22),s(h/4,.22)]); r=[A[i] for i in at.query(q.buffer(.7))]
            if not .035<min([g.distance(q) for g in r],default=9)<.235: continue
            reach=Polygon([s(h/4-.002,.0),s((h+1)/4+.002,.0),s((h+1)/4+.002,.6),s(h/4-.002,.6)]); road=shapely.union_all([shapely.make_valid(g) for g in r],grid_size=.002)
            k=shapely.difference(shapely.intersection(road.buffer(KERB,join_style=2),reach),road.buffer(.001))
            k=[g for g in parts(k) if g.distance(q)<.05]
            if sum(g.area for g in k)<.6*KERB*l/4: continue
            spots.append([round(w,2) for w in s((h+.5)/4,.1)]); new+=k; total+=l/4
    KB=[g for g in parts(G(OR(*KB,*new).buffer(.008,join_style=2).buffer(-.008,join_style=2).simplify(.015)))]
    print('kerbs twice:',len(spots),'spots',round(total),'m'); return KB,spots
if __name__=='__main__':
    t0=time.time(); J=tiles()
    with Pool(6) as p: res=p.map(safe,J,chunksize=16)
    why=collections.Counter()
    for r in res: why.update(r[4])
    print(len(J),'tiles',round(time.time()-t0),'s;',dict(why),flush=True)
    def heal(k,d=.012): return parts(G(OR(*[r[k] for r in res if not r[k].is_empty]).buffer(d,join_style=2).buffer(-d,join_style=2)))
    F=heal(0); print('floors joined',round(time.time()-t0),'s',flush=True); HI=[q for r in res for q in parts(r[3])]; print(len(F),len(HI),round(time.time()-t0),'s',flush=True); ht=shapely.STRtree(HI)
    def touch(f): return sum(f.buffer(.27).intersection(h.buffer(0)).area for h in NEAR(ht,HI,f,.3))
    F=[f for f in F if f.area>.3 and touch(f)>.3]                # (not where a slab only brushes it with a corner)
    ft=shapely.STRtree(F); extra=[]
    for q in parts(SUB(OR(*[r[1] for r in res if not r[1].is_empty]).buffer(.006),OR(*F))):      # what stays low: a short gap between two raised stretches is raised too, and a short end
        q=q.buffer(-.02,join_style=2).buffer(.03,join_style=2)
        for c in parts(q):
            if c.area>=45: continue
            ends=[AND(c.buffer(.06),h) for h in NEAR(ft,F,c,.1)]; ends=parts(G(OR(*[e for e in ends if not e.is_empty]).buffer(.15))) if ends else []
            if ends and (c.area<8 or (c.area<45 and len(ends)>1)): extra.append(c)
    print(len(F),'raised,',len(extra),'short gaps',round(sum(c.area for c in extra)),'m2',round(time.time()-t0),'s',flush=True)
    F=G(OR(*F,*extra).buffer(.012,join_style=2).buffer(-.012,join_style=2)); F=[f for f in parts(F) if f.area>.5]
    ft=shapely.STRtree(F); KB=[]; F2=[]
    for r,t in zip(res,J):
        if r[2].is_empty: continue
        b=shapely.box(t[0]*TILE-.5,t[1]*TILE-.5,(t[0]+1)*TILE+.5,(t[1]+1)*TILE+.5); near=[G(shapely.clip_by_rect(F[i],*b.bounds)) for i in ft.query(b)]
        near=[n for n in near if not n.is_empty]
        if near: KB.append(AND(r[2],OR(*near).buffer(.32,join_style=2)))
    F=[f for f in parts(G(OR(*F).simplify(.03))) if f.area>.5]
    KB=parts(G(OR(*KB).buffer(.008,join_style=2).buffer(-.008,join_style=2).simplify(.015)))
    # the slivers of bare earth between two pavements that are not in line, and corners left open (Texturas, 25 Dec 2026)
    F=parts(G(OR(*F,*[G(Polygon(p).buffer(.05,join_style=2)) for n,p in json.load(open('tools/casas/cunas_acera.json',encoding='utf-8')) if not n.startswith('bordillo')])))
    # ...and the bits nobody paved, between one house's slab and the next (tools/huecos_acera.py)
    if '--sin_huecos' not in sys.argv: F=parts(G(OR(*F,*[G(Polygon(p).buffer(.05,join_style=2)) for n,p in json.load(open('tools/casas/huecos_acera.json',encoding='utf-8'))])))
    KB=parts(G(OR(*KB,*[G(Polygon(p)) for n,p in json.load(open('tools/casas/cunas_acera.json',encoding='utf-8')) if n.startswith('bordillo')])))
    keys,bits=mask(F); KB,spots=twice(F,KB,keys,bits)
    m=PAV[kind]&(EL>=-.02)&(EL<.2); near=shapely.STRtree(F); hid=[]
    for t in np.flatnonzero(m):
        q=Polygon(np.column_stack([X[t],Z[t]]))
        if q.area>1e-3 and len(near.query(q.buffer(.3))): hid.append(q.buffer(.05))
    ALL=parts(OR(*F,*KB).buffer(.02,join_style=2).buffer(-.02,join_style=2).simplify(.04))
    print('kerbs',len(KB),round(time.time()-t0),'s',flush=True)
    a,b,c=flat(F),flat(KB),rim(ALL,hid,KB); print('laid',round(time.time()-t0),'s',flush=True)
    where=([a for a in sys.argv[1:] if not a.startswith('--')] or ['godot/data/aceras_esquinas.json'])[0]; squares=collections.defaultdict(dict)
    for name,v,n in (('piso',a,3),('bordillo',b,3),('canto',c,2)):         # (in squares: only those in sight are drawn)
        v=v.reshape(-1,n,3); q=np.floor(v[:,:,[0,2]].mean(1)/SQUARE).astype(int)
        for u in np.unique(q,axis=0): squares[tuple(map(int,u))][name]=base64.b64encode(v[(q==u).all(1)].tobytes()).decode()
    json.dump([squares[k] for k in sorted(squares)],open(where,'w'))
    json.dump({**{k:base64.b64encode(v.tobytes()).decode() for k,v in (('casillas',keys),('puntos',bits))},'dobles':[w for p in spots for w in p]},open(where.replace('.json','_pisar.json'),'w')); print(len(squares),'squares')
    json.dump([{'at':[round(v,1) for v in f.representative_point().coords[0]],'m2':round(f.area,2),'piso':[round(float(v),3) for t in shapely.constrained_delaunay_triangles(f).geoms for p in list(t.exterior.coords)[:3] for v in p],'bordillo':[]} for f in F],open('logs/esquinas064/esquinas.json','w'))
    print(len(F),'pieces',round(sum(f.area for f in F)),'m2; triangles of floor',len(a)//3,'of kerb',len(b)//3,'edges',len(c)//2,round(time.time()-t0),'s')
