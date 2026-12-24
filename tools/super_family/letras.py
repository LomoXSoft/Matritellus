"""The lettering of "Super Family" (the user, 24 Dec 2026), drawn here stroke by stroke: no font is used.
Writes rotulo_super.gd: for each letter its outline rings and its triangles, one unit = the height of a capital."""
import math
from shapely.geometry import LineString, Point, Polygon
from shapely.ops import unary_union
from shapely.affinity import rotate
import shapely
T=.225
def arc(cx,cy,rx,ry,a,b,n=14): return [(cx+rx*math.cos(math.radians(a+(b-a)*i/n)),cy+ry*math.sin(math.radians(a+(b-a)*i/n))) for i in range(n+1)]
def L(p,w=T): return LineString(p).buffer(w/2,quad_segs=4)
C=.27
G={
 "S":[L(arc(.35,.69,.215,.175,28,270)+arc(.35,.32,.225,.19,90,-150),C)],
 "F":[L([(.15,.86),(.15,.13)],C),L([(.15,.86),(.60,.86)],C),L([(.15,.50),(.50,.50)],.23)],
 "u":[L([(.12,.57),(.12,.32)]+arc(.31,.32,.19,.205,180,360)+[(.50,.57)]),L([(.50,.57),(.50,.115)])],
 "p":[L([(.12,.57),(.12,-.17)]),L(arc(.35,.345,.23,.23,0,360,24))],
 "e":[L(arc(.35,.345,.235,.23,-4,298,24),.205),L([(.13,.335),(.575,.335)],.125)],
 "r":[L([(.12,.57),(.12,.115)]),L([(.12,.36),(.17,.48),(.26,.555),(.38,.57)])],
 "a":[L(arc(.35,.345,.23,.23,0,360,24)),L([(.58,.57),(.58,.115)])],
 "m":[L([(.12,.57),(.12,.115)]),L(arc(.29,.40,.17,.17,180,0)+[(.46,.115)]),L(arc(.63,.40,.17,.17,180,0)+[(.80,.115)])],
 "i":[L([(.12,.56),(.12,.115)])],
 "l":[L([(.12,.88),(.12,.115)])],
 "y":[L([(.12,.57),(.33,.15)]),L([(.55,.57),(.33,.12),(.22,-.10),(.07,-.155)])],
}
TILT={"S":-3,"u":2,"e":-3,"r":2,"F":-2,"a":2,"m":-1,"y":2}
def shape(c):
    g=unary_union(G[c]); g=rotate(g,TILT.get(c,0),origin=(g.centroid.x,.3)).simplify(.004)
    return g
def lay(t):
    x=0;o=[]
    for c in t:
        g=shape(c); b=g.bounds; g=shapely.affinity.translate(g,x-b[0],0); w=b[2]-b[0]; o.append(g)
        if c=="i": o.append(shapely.affinity.translate(Point(0,.86).buffer(.135,quad_segs=5),x+w/2,0))
        x+=w+.045
    return o,x-.045
def out(t):
    gs,w=lay(t); r=[]
    for k,g in enumerate(gs):
        rings=[list(p.exterior.coords)[:-1] for p in [g]]+[list(h.coords)[:-1] for h in g.interiors]
        tr=[q for q in shapely.constrained_delaunay_triangles(g).geoms]
        f=lambda ps:"["+",".join(f"{v:.3f}".rstrip("0").rstrip(".") or "0" for p in ps for v in p)+"]"
        dot=t=="Family" and k==gs.index(g) and g.area<.07 and g.bounds[1]>.65
        r.append(f'\t[{str(dot).lower()}, [{", ".join(f(q) for q in rings)}],\n\t\t{f([p for q in tr for p in list(q.exterior.coords)[:3]])}],')
    print(t,round(w,3),len(gs),sum(len(shapely.constrained_delaunay_triangles(g).geoms) for g in gs)); return w,"\n".join(r),gs
if __name__=="__main__":
    a,A,ga=out("Super"); b,B,gb=out("Family")
    open("rotulo_super.gd","w",encoding="utf8",newline="\n").write(f'''extends RefCounted
## The lettering of the supermarket "Super Family" (the user's name, 24 Dec 2026), drawn stroke by stroke by
## tools/super_family/letras.py: no font is used. One unit is the height of a capital. For each piece: whether it is
## the yellow dot of the i, its outline rings (x, y, x, y...) and its triangles (three points each).

const WIDE := [{a:.3f}, {b:.3f}]          # how wide each word is
const SUPER := [
{A}
]
const FAMILY := [
{B}
]
''')
    from PIL import Image,ImageDraw
    k=170; im=Image.new("RGB",(int((a+b+.9)*k),int(1.6*k)),(200,30,45)); d=ImageDraw.Draw(im)
    for gs,ox in((ga,.3),(gb,.3+a+.3)):
        for g in gs:
            q=lambda c:[((x+ox)*k,(1.25-y)*k) for x,y in c]
            d.polygon(q(g.exterior.coords),fill=(245,180,30) if g.area<.07 and g.bounds[1]>.65 else (255,255,255))
            for h in g.interiors: d.polygon(q(h.coords),fill=(200,30,45))
    im.save("letras.png")
