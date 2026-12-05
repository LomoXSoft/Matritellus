"""The pictures of the optician "Óptica Calia" of the Calle del Teniente Infante (godot/assets/calia/), drawn with the
pens of dibujos.py (the Óptica Corsa's) in the Calia's navy. The user, 5 December 2026: «En vez de Opticalia Innova la
llamaremos Óptica Calia» and, for its inside: «Que se pueda entrar y vendan gafas. La dependienta se llamará Dalia».
The inside is the Corsa's set (calia_dentro.gd extends optica_dentro.gd); these are the pictures it hangs.

    python tools/optica/calia.py

mural.png      the back wall: "Óptica Calia" big in navy with a pair of glasses over it (see-through round it)
horario.png    the card of its hours (the game's, tinf_optica.gd HOURS_OPTICA): Monday to Friday 9:30-13:30 and
               17:00-20:30, Saturday 10:00-13:30, Sunday shut
placa.png      the plate of the optician behind the counter: "Óptica", Dalia (the name she was born with), what she is
novedades.png  the little sign over the wall of new frames (navy)
vintage.png    the little sign over the wall of old ones
optotipo.png   the eye chart (the same rows as the Corsa's)
After adding or changing them: Godot --headless --path godot --import.
"""
import os
from PIL import Image, ImageDraw
import dibujos as D

D.OUT = os.path.join(D.HERE, '..', '..', 'godot', 'assets', 'calia')
os.makedirs(D.OUT, exist_ok=True)
NAVY = (20, 40, 74)              # the boards of the front (tinf_optica.gd AZUL 0x14284a)
NAVY_DARK = (12, 26, 50)
D.GREEN = NAVY                   # (the pens of dibujos.py draw in D.GREEN)
D.GREEN_DARK = NAVY_DARK


def mural():
    w, h = 1024, 512
    s = 2
    W, H = w * s, h * s
    img = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    D.gafas(d, (W / 2, H * 0.24), H * 0.62, NAVY + (255,), int(H * 0.035))
    f = D.font(D.BOLD, int(H * 0.3))
    t = 'Óptica Calia'
    d.text(((W - d.textlength(t, font=f)) / 2, H * 0.44), t, font=f, fill=NAVY + (255,))
    img = img.resize((w, h), Image.LANCZOS)
    img.save(os.path.join(D.OUT, 'mural.png'))


def horario():
    w, h = 300, 400
    img = Image.new('RGB', (w, h), D.WHITE)
    d = ImageDraw.Draw(img)
    d.rectangle([6, 6, w - 7, h - 7], outline=NAVY, width=5)
    D.gafas(d, (w / 2, 46), 110, NAVY, 5)
    D.centred(d, 78, 'Óptica Calia', D.font(D.BOLD, 30), NAVY, w)
    fs = D.font(D.BOLD, 22)
    D.centred(d, 128, 'HORARIO', D.font(D.BOLD, 24), NAVY_DARK, w)
    rows = ['Lunes a viernes', '9:30 - 13:30', '17:00 - 20:30', 'Sábado', '10:00 - 13:30', 'Domingo cerrado']
    y = 170
    for i, a in enumerate(rows):
        D.centred(d, y, a, fs, D.INK if a[0].isdigit() else NAVY_DARK, w)
        y += 32 if i not in (2, 4) else 42
    img.save(os.path.join(D.OUT, 'horario.png'))


def placa():
    w, h = 400, 280
    img = Image.new('RGB', (w, h), NAVY)
    d = ImageDraw.Draw(img)
    d.rectangle([8, 8, w - 9, h - 9], outline=D.GOLD, width=3)
    D.centred(d, 24, 'Óptica', D.font(D.SCRIPT, 74), D.WHITE, w)
    D.centred(d, 138, 'Dalia', D.font(D.BOLD, 34), D.GOLD, w)
    D.centred(d, 186, 'óptica-optometrista', D.font(D.PLAIN, 26), D.WHITE, w)
    D.centred(d, 222, 'gafas graduadas y de sol', D.font(D.PLAIN, 22), (200, 210, 230), w)
    img.save(os.path.join(D.OUT, 'placa.png'))


if __name__ == '__main__':
    mural()
    horario()
    placa()
    D.novedades()
    D.vintage()
    D.optotipo()
    print('ok', os.path.abspath(D.OUT))
