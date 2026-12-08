r"""The Google Play listing's pictures (PublicarGooglePlay, 8 Dec 2026), out of the self-test's --ficha pictures:

    godot\...\Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1920x1080 -- --selftest --ficha --window
    python tools/ficha_play.py

writes into guion/google_play_imagenes/:
    destacada.png          the feature graphic, 1024 x 500: the town from the air at dusk, the name painted over it
                           (Kaushan Script, OFL, the menus' letters) and the line under it
    captura_1..8.jpg       the phone screenshots, 1920 x 1080 (16:9), in the order the listing shows them
"""
import pathlib
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
SHOTS = ROOT / 'godot' / 'shots'
OUT = ROOT / 'guion' / 'google_play_imagenes'
FONT = ROOT / 'godot' / 'assets' / 'fuentes' / 'KaushanScript-Regular.ttf'
ORDER = ['ficha_1_pueblo', 'ficha_7_charla', 'ficha_8_coche', 'ficha_5_noche', 'ficha_4_toros', 'ficha_3_molino',
         'ficha_6_plaza', 'ficha_2_petril']
LINE = 'Un pueblo de La Mancha entero para ti'


def _text(d: ImageDraw.ImageDraw, xy, text, font, fill, outline, width, shadow=None):
    if shadow:
        d.text((xy[0] + shadow[0], xy[1] + shadow[1]), text, font=font, fill=shadow[2], anchor='mm',
               stroke_width=width, stroke_fill=shadow[2])
    d.text(xy, text, font=font, fill=fill, anchor='mm', stroke_width=width, stroke_fill=outline)


def feature() -> None:
    src = Image.open(SHOTS / 'ficha_cartel.png').convert('RGB')
    w, h = src.size
    ch = round(w * 500 / 1024)
    top = round((h - ch) * 0.35)
    img = src.crop((0, top, w, top + ch)).resize((1024, 500), Image.LANCZOS)
    shade = Image.new('L', img.size, 0)                  # a soft darkening behind the words, so they read on the roofs
    sd = ImageDraw.Draw(shade)
    sd.ellipse((170, 95, 854, 405), fill=120)
    shade = shade.filter(ImageFilter.GaussianBlur(60))
    img = Image.composite(Image.new('RGB', img.size, (40, 22, 10)), img, shade)
    d = ImageDraw.Draw(img)
    big = ImageFont.truetype(str(FONT), 132)
    small = ImageFont.truetype(str(FONT), 40)
    _text(d, (512, 215), 'Matritellus', big, (255, 236, 170), (92, 46, 14), 6, (6, 8, (30, 14, 4)))
    _text(d, (512, 322), LINE, small, (255, 250, 236), (70, 34, 10), 3, (3, 4, (30, 14, 4)))
    img.save(OUT / 'destacada.png')


def screenshots() -> None:
    for i, name in enumerate(ORDER, 1):
        im = Image.open(SHOTS / (name + '.png')).convert('RGB')
        assert im.size == (1920, 1080), (name, im.size)
        im.save(OUT / ('captura_%d.jpg' % i), quality=92)


if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    feature()
    screenshots()
    for p in sorted(OUT.iterdir()):
        print(p.name, Image.open(p).size, '%.0f KB' % (p.stat().st_size / 1024))
