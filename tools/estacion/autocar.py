"""The coaches of the bus station (estacion.gd): readies the free model and its two paints.

    python -I tools/estacion/autocar.py

From tools/descargas/polypizza/bus/bus.glb ("Bus" by Poly by Google, CC-BY 3.0, https://poly.pizza/m/4CPpvEmrMoF,
downloaded 28 Nov 2026) to godot/assets/estacion/: bus.glb (the model as it came: one mesh, one small palette
texture) and bus_bolsa.png (the same palette with the body's white turned blue: the "Bolsa" coach; the "Sumar" one
keeps the model's own white). Then run Godot's --import. Front of the model: +z; its body is 45 units wide (50 with
the mirrors), 157.5 long, 48.8 tall.
"""
import io, json, os, shutil, struct
from PIL import Image
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, 'tools', 'descargas', 'polypizza', 'bus', 'bus.glb')
OUT = os.path.join(ROOT, 'godot', 'assets', 'estacion')
BODY = (238, 238, 238)
BLUE = (34, 78, 158)
os.makedirs(OUT, exist_ok=True)
b = open(SRC, 'rb').read()
n = struct.unpack('<I', b[12:16])[0]
j = json.loads(b[20:20 + n])
bv = j['bufferViews'][j['images'][0]['bufferView']]
off = 20 + n + 8 + bv.get('byteOffset', 0)
im = Image.open(io.BytesIO(b[off:off + bv['byteLength']])).convert('RGB')
px = im.load()
swapped = 0
for y in range(im.height):
    for x in range(im.width):
        if px[x, y] == BODY:
            px[x, y] = BLUE
            swapped += 1
assert swapped > 1000, swapped
im.save(os.path.join(OUT, 'bus_bolsa.png'))
shutil.copyfile(SRC, os.path.join(OUT, 'bus.glb'))
open(os.path.join(OUT, 'CREDITOS.txt'), 'w', encoding='utf-8', newline='\n').write(
    'bus.glb  "Bus" by Poly by Google  --  CC-BY 3.0 (attribution required)  --  https://poly.pizza/m/4CPpvEmrMoF  --  '
    'downloaded 2026-11-28 from Poly Pizza  --  used for: the two coaches parked at the bus station (estacion.gd), '
    'lettered "SUMAR" and "BOLSA" (made-up names); bus_bolsa.png is its palette with the white turned blue '
    '(tools/estacion/autocar.py)\n')
print('bus.glb, bus_bolsa.png (%d pixels turned), CREDITOS.txt ->' % swapped, OUT)
