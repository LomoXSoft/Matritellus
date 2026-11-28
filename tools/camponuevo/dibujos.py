"""The football ground's painted words (camponuevo.gd): CAMPO and DE FÚTBOL on the wall either side of its gate, in
blue serif capitals as on the real wall, and BAR over the bar's hatch. Transparent PNGs in godot/assets/camponuevo/.

    python tools/camponuevo/dibujos.py

After it, import them: Godot --headless --path godot --import
"""
import os
from PIL import Image, ImageDraw, ImageFont

OUT = os.path.join(os.path.dirname(__file__), '..', '..', 'godot', 'assets', 'camponuevo')
BLUE = (38, 78, 172, 255)
FONTS = ['C:/Windows/Fonts/timesbd.ttf', 'C:/Windows/Fonts/georgiab.ttf', '/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf']


def font(px):
    for f in FONTS:
        if os.path.exists(f):
            return ImageFont.truetype(f, px)
    raise SystemExit('no serif bold font found')


def words(name, text, px=220, pad=10, track=14, colour=BLUE):
    """One line of capitals, letter by letter with a little air between them, cropped to its ink."""
    f = font(px)
    widths = [f.getbbox(c)[2] for c in text]
    w = sum(widths) + track * (len(text) - 1) + pad * 2 + 40
    im = Image.new('RGBA', (w, px * 2), (colour[0], colour[1], colour[2], 0))
    d = ImageDraw.Draw(im)
    x = pad + 20
    for c, cw in zip(text, widths):
        d.text((x, px // 3), c, font=f, fill=colour)
        x += cw + track
    box = im.getchannel('A').getbbox()
    im = im.crop((box[0] - pad, box[1] - pad, box[2] + pad, box[3] + pad))
    # hard edges, the ink's colour under the clear pixels too (no pale fringe when it is filtered)
    a = im.getchannel('A')
    flat = Image.new('RGBA', im.size, (colour[0], colour[1], colour[2], 0))
    flat.putalpha(a)
    os.makedirs(OUT, exist_ok=True)
    flat.save(os.path.join(OUT, name + '.png'))
    print(name, flat.size, 'aspect %.3f' % (flat.size[0] / flat.size[1]))


words('campo', 'CAMPO')
words('futbol', 'DE FÚTBOL')
words('bar', 'BAR', px=160)
