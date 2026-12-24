"""The streets with some chequered pavement, every house of them, numbered, to mark which have it.

    python tools/aceras_detalle.py OUT      -> OUT/det_00.jpg..., OUT/detalle.json [[number, house, street, x, z], ...]
"""
import json
import sys
from concurrent.futures import ThreadPoolExecutor

from PIL import Image, ImageDraw, ImageFont

import aceras_hojas as H

STREETS = """Avenida de Castilla La Mancha|Avenida de la Constitución|Avenida de la Reina Sofía|Calle Ilusión|Calle Juan Carlos I|Calle Real|Calle Santa Clara|Calle Sueños|Calle Cervantes|Calle de Cervantes|Calle de Colón|Calle de Covadonga|Calle de Don Jesús Requejo|Calle de Don Pedro de Castilla|Calle de Federico García Lorca|Calle de Federico Martín Bahamontes|Calle de Garcilaso de la Vega|Calle de Jesús y María|Calle de Lepanto|Calle de Madrid|Calle de Manuel Álvarez de Ugena|Calle de Matías Pérez|Calle de Miguel Herández|Calle de Pedro Salinas|Calle de Rafael Alberti|Calle de Ramón y Cajal|Calle de Roma|Calle de San Francisco|Calle de San Rafael|Calle de Santa Ana|Calle de Santa Margarita|Calle Vista Alegre|Calle de Vista Alegre|Calle de Vázquez de Mella|Calle de Zaragoza|Calle de Zurbarán|Calle de la Alameda|Calle de la Oliva|Calle de la Plaza|Calle de la Rosa de Santa María|Calle de la Rosa del Azafrán|Calle de la Rosa del Salvador|Calle de la Soledad|Calle de los Arcos|Calle de los Ángeles|Calle del Arroyuelo Bajo|Calle del Arroyuelo Medio|Calle del Callejón Pando|Calle del Cristo|Calle del Cristo del Humilladero|Calle del Levante|Calle del Molino|Calle del Porvenir|Calle del Salvador|Calle del Santo|Calle del Suspiro|Calle del Teniente Infante|Paseo de Sancho Álvarez|Paseo del Cristo|Travesía de Alemania|Travesía de San Francisco|Travesía de Zaragoza""".split('|')
TW, TH, COLS, ROWS = 196, 112, 10, 17

out = H.Path(sys.argv[1])
seen, l = set(), []
for s in STREETS:
    q = H.by.get(s, [])
    if not q:
        print('no houses:', s)
        continue
    ax = 0 if max(p[0][0] for p in q) - min(p[0][0] for p in q) > max(p[0][1] for p in q) - min(p[0][1] for p in q) else 1
    for p, k, rc in sorted(q, key=lambda e: e[0][ax]):
        l.append([len(l), k, s, round(p[0], 1), round(p[1], 1), rc])
json.dump([e[:5] for e in l], open(out / 'detalle.json', 'w', encoding='utf8'), ensure_ascii=False)


def thumb(rc):
    try:
        im = Image.open(H.BASE / rc / 'fachada.jpg')
        im.draft('RGB', (400, 400))
        im = im.convert('RGB')
    except OSError:
        return Image.new('RGB', (TW, TH))
    return im.crop((0, int(im.height * .66), im.width, im.height)).resize((TW - 1, TH - 1))


with ThreadPoolExecutor(12) as ex:
    pics = list(ex.map(lambda e: thumb(e[5]), l))
f = ImageFont.truetype('arialbd.ttf', 15)
n = COLS * ROWS
for s in range(0, len(l), n):
    W = Image.new('RGB', (COLS * TW, ROWS * TH))
    d = ImageDraw.Draw(W)
    for i, e in enumerate(l[s:s + n]):
        x, y = i % COLS * TW, i // COLS * TH
        W.paste(pics[s + i], (x, y))
        t = str(e[0])
        d.rectangle([x, y, x + 8 * len(t) + 6, y + 17], fill=(0, 0, 0))
        d.text((x + 3, y), t, fill=(255, 235, 60) if s + i == 0 or l[s + i - 1][2] == e[2] else (90, 255, 120), font=f)
    W.save(out / ('det_%02d.jpg' % (s // n)), quality=85)
print(len(l), 'houses,', (len(l) + n - 1) // n, 'sheets')
