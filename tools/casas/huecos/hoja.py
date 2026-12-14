import json, sys, os
from PIL import Image, ImageDraw, ImageFont
S, shots, out = sys.argv[1], sys.argv[2], sys.argv[3]; groups=[int(v) for v in sys.argv[4].split(',')]
C={c['n']:c for c in json.load(open(os.path.join(S,'huecos.json'),encoding='utf-8'))}
G={g['g']:g for g in json.load(open(os.path.join(S,'huecos_t1.json')))}
T=400; F=ImageFont.truetype("C:/Windows/Fonts/arial.ttf",20); f2=ImageFont.truetype("C:/Windows/Fonts/arial.ttf",15)
KIND={'0plantas':'0 plantas','osm':'OSM','solar':'frente libre'}
cells=[]
for gi in groups:
    o=Image.open(os.path.join(S,'ortho_huecos1','g%02d_m.jpg'%gi)).convert('RGB').resize((T,T))
    gm=Image.open(os.path.join(shots,'vista_hueco%02d.png'%gi)).convert('RGB'); w,h=gm.size
    gm=gm.crop(((w-h)//2,0,(w+h)//2,h)).resize((T,T))
    cell=Image.new('RGB',(2*T+10,T+56),(250,250,248)); cell.paste(o,(0,50)); cell.paste(gm,(T+10,50))
    d=ImageDraw.Draw(cell)
    d.text((6,4),'Grupo %d'%gi,fill=(0,0,0),font=F)
    d.text((6,28),'  '.join('%d: %s %d m²'%(n,KIND[C[n]['kind']],C[n]['m2']) for n in G[gi]['items'])[:110],fill=(60,60,60),font=f2)
    d.text((T-150,30),'',fill=(0,0,0))
    cells.append(cell)
cw,ch=cells[0].size; cols=2; rows=(len(cells)+1)//2
sheet=Image.new('RGB',(cols*cw+30,rows*ch+80),(255,255,255)); d=ImageDraw.Draw(sheet)
d.text((10,8),'Huecos del casco: ortofoto PNOA (izquierda; rojo = 0 plantas en Catastro, azul = edificio de OSM, amarillo = frente libre) y el juego hoy (derecha). Norte arriba.',fill=(0,0,0),font=f2)
d.text((10,30),'Ortofoto: PNOA máxima actualidad © Instituto Geográfico Nacional, CC BY 4.0',fill=(90,90,90),font=f2)
for i,c in enumerate(cells): sheet.paste(c,(10+(i%cols)*(cw+10),60+(i//cols)*ch))
sheet.save(out,quality=88); print(out, sheet.size)
