import json, sys, os
from PIL import Image, ImageDraw, ImageFont
S=sys.argv[1]; d=sys.argv[2]
C={c['n']:c for c in json.load(open(os.path.join(S,'huecos.json'),encoding='utf-8'))}
G={g['g']:g for g in json.load(open(os.path.join(S,'huecos_t1.json')))}
for f in sorted(os.listdir(d)):
    if not f.endswith('.jpg') or f.endswith('_m.jpg'): continue
    gi=int(f[1:3]); m=json.load(open(os.path.join(d,f[:-4]+'.json'))); im=Image.open(os.path.join(d,f)).convert('RGB')
    sc=im.width/(m['x1']-m['x0']); im=im.resize((max(500,im.width),)*2) if im.width<500 else im; sc=im.width/(m['x1']-m['x0'])
    dr=ImageDraw.Draw(im)
    for n in G[gi]['items']:
        c=C[n]; pts=[((x-m['x0'])*sc,(z-m['z0'])*sc) for x,z in c['ring']]
        col=(255,40,40) if c['kind']=='0plantas' else ((40,160,255) if c['kind']=='osm' else (255,220,0))
        dr.line(pts+[pts[0]],fill=col,width=3)
        cx,cz=((c['c'][0]-m['x0'])*sc,(c['c'][1]-m['z0'])*sc)
        dr.text((cx-6,cz-6),str(n),fill=(255,255,255),stroke_width=2,stroke_fill=(0,0,0),font=ImageFont.load_default(size=18))
    im.save(os.path.join(d,f[:-4]+'_m.jpg'),quality=88)
