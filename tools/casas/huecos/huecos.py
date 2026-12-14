# candidates for buildings the game does not raise: 0-floor Catastro parts, OSM buildings Catastro lacks, open street fronts
import re, zipfile, json, math
import numpy as np
src=open('tools/bake_godot.py',encoding='utf-8').read()
exec(src[:src.index('osm = json.load')])
from shapely.geometry import Polygon, Point, LineString, box, MultiPolygon
from shapely.ops import unary_union
from shapely.strtree import STRtree
zf=zipfile.ZipFile('tools/catastro/A.ES.SDGC.BU.45088.zip')
def read(s): return zf.read([n for n in zf.namelist() if n.endswith(s)][0]).decode('utf-8')
use={}
for m in re.finditer(r'<bu-ext2d:Building gml:id="ES\.SDGC\.BU\.([^"]+)">(.*?)</bu-ext2d:Building>', read('.building.gml'), re.S):
    u=re.search(r'<bu-ext2d:currentUse>([^<]*)<',m.group(2)); use[m.group(1)]=u.group(1) if u else ''
up,zero=[],[]
for m in re.finditer(r'<bu-ext2d:BuildingPart gml:id="ES\.SDGC\.BU\.([^"]+)">(.*?)</bu-ext2d:BuildingPart>', read('.buildingpart.gml'), re.S):
    fl=re.search(r'numberOfFloorsAboveGround>(\d+)<',m.group(2)); fl=int(fl.group(1)) if fl else 0
    for ring in re.findall(r'<gml:exterior>.*?<gml:posList[^>]*>([^<]+)</gml:posList>', m.group(2), re.S):
        v=np.array(ring.split(),dtype=float).reshape(-1,2)
        p=Polygon([utm30_to_local(e,n) for e,n in v]).buffer(0)
        (up if fl>=1 else zero).append((m.group(1),p))
U=unary_union([p for _,p in up])
# the town's mass: built parts closed over 15 m gaps, the biggest piece
mass=U.buffer(15).buffer(-12)
core=max(mass.geoms,key=lambda g:g.area) if isinstance(mass,MultiPolygon) else mass
print('core area %.0f m2'%core.area)
mp=json.load(open('godot/data/map.json',encoding='utf-8'))
roads=[(LineString(list(zip(r['p'][::2],r['p'][1::2]))),r['w']) for r in mp['roads'] if len(r['p'])>=4]
corr=unary_union([l.buffer(w/2+0.3) for l,w in roads])
areas=unary_union([Polygon(list(zip(a['p'][::2],a['p'][1::2]))).buffer(0) for a in mp['areas'] if len(a['p'])>=6])
PLAZA=Point(-162.26,-72.25)
cands=[]
for pid,p in zero:
    if not p.intersects(core): continue
    left=p.difference(U)
    if left.area<15: continue
    cands.append({'kind':'0plantas','ref':pid,'use':use.get(pid.split('_part')[0],''),'m2':round(left.area),'c':[round(v,1) for v in left.centroid.coords[0]],'geom':left})
osm=json.load(open('tools/madridejos_osm.json',encoding='utf-8'))
nodes={e['id']:(e['lat'],e['lon']) for e in osm['elements'] if e['type']=='node'}
for e in osm['elements']:
    if e['type']=='way' and 'building' in e.get('tags',{}) and len(e['nodes'])>3:
        try: p=Polygon([proj(*nodes[n]) for n in e['nodes']]).buffer(0)
        except KeyError: continue
        if p.area>15 and p.intersects(core) and p.difference(U).area>0.6*p.area:
            cands.append({'kind':'osm','ref':'osm%d'%e['id'],'use':e['tags'].get('building'),'m2':round(p.area),'c':[round(v,1) for v in p.centroid.coords[0]],'geom':p})
# open street fronts: both sides of each road, 2.5 m past the roadway, nothing built within 3 m
Ub=U.buffer(3.0)
lots=[]
for l,w in roads:
    if l.length<8: continue
    for side in (1,-1):
        off=l.parallel_offset(w/2+2.5,'left' if side>0 else 'right')
        if off.is_empty: continue
        segs=list(off.geoms) if hasattr(off,'geoms') else [off]
        for sg in segs:
            n=int(sg.length/2)
            run=[]
            for i in range(n+1):
                q=sg.interpolate(i*2.0)
                ok=core.contains(q) and not Ub.contains(q) and not corr.contains(q) and not areas.contains(q)
                if ok: run.append(q)
                if (not ok or i==n) and run:
                    if len(run)>=5: lots.append(LineString([(r.x,r.y) for r in run]) if len(run)>1 else None)
                    run=[]
lotu=unary_union([x.buffer(4) for x in lots if x is not None])
for g in (lotu.geoms if hasattr(lotu,'geoms') else [lotu]):
    fr=sum(x.length for x in lots if x is not None and x.intersects(g))
    cands.append({'kind':'solar','ref':'','use':'','m2':round(g.area),'front_m':round(fr),'c':[round(v,1) for v in g.centroid.coords[0]],'geom':g})
for c in cands: c['d_plaza']=round(PLAZA.distance(Point(c['c'])))
cands.sort(key=lambda c:c['d_plaza'])
from collections import Counter
print(Counter(c['kind'] for c in cands))
for i,c in enumerate(cands): c['n']=i+1
out=[{k:v for k,v in c.items() if k!='geom'}|{'ring':[[round(x,1),round(z,1)] for x,z in (c['geom'].exterior.coords if c['geom'].geom_type=='Polygon' else max(c['geom'].geoms,key=lambda g:g.area).exterior.coords)]} for c in cands]
json.dump(out,open('tools/casas/huecos/huecos.json','w'),ensure_ascii=False)
for c in out[:25]: print(c['n'],c['kind'],c['ref'],c['use'],c['m2'],c.get('front_m',''),c['c'],c['d_plaza'])
print('within 300 m of the plaza:',sum(1 for c in out if c['d_plaza']<300),' 600 m:',sum(1 for c in out if c['d_plaza']<600))
