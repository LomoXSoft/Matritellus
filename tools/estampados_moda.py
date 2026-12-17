"""Procedural UV decals for the shop clothes. Run from the repository root with Pillow."""
from pathlib import Path
from math import sin, cos, pi
from random import Random
from PIL import Image, ImageDraw, ImageFont

out = Path("godot/assets/moda")
out.mkdir(parents=True, exist_ok=True)
font = "godot/assets/fuentes/KaushanScript-Regular.ttf"
cream, ink, sun, red, sea = "#fff4d7", "#172139", "#ffcb38", "#dc343b", "#27c0b9"
rng = Random(87)


def disc(x, y, r, color):
    pen.ellipse((x-r, y-r, x+r, y+r), color)


def line(points, color, width=4):
    pen.line(points, color, width, joint="curve")


def word(text, y, size, color=cream, stroke=ink):
    f = ImageFont.truetype(font, size)
    while f.getlength(text) > 226:
        f = ImageFont.truetype(font, f.size-1)
    pen.text((512, y), text, color, f, anchor="mm", stroke_width=3, stroke_fill=stroke)


def chevron(y, color, thick, rise=55):
    line([(0, y+rise), (260, y), (512, y+rise), (764, y), (1024, y+rise)], color, thick)


for k in range(31, 91):
    im = Image.new("RGBA", (1024, 336))
    pen = ImageDraw.Draw(im)
    if k in (31, 81):
        disc(512, 132, 75, ink)
        for t in range(12):
            a = pi*t/6
            line([(512+70*cos(a),132+70*sin(a)),(512+84*cos(a),132+84*sin(a))], sun, 19)
        disc(512, 132, 59, red if k == 31 else sea)
        word("Talleres" if k == 31 else "Desatascos", 88, 46)
        word("Julián" if k == 31 else "Manolo", 151, 70, sun)
        word("Madridejos", 212, 30)
    elif k in (32, 85):
        disc(512, 132, 92, "#ff7755")
        disc(512, 124, 77, sun)
        for x in range(424,602,14):
            pen.rectangle((x, rng.randrange(67,154), x+10, 177), ink)
        for y in range(170,221,10):
            line([(x,y+4*sin(x/9)) for x in range(419,606,3)], sea, 7)
        word("Benidorm" if k == 32 else "Ibiza", 138, 82)
        word("Sol y playa" if k == 32 else "Mi hijo está en Ibiza", 55, 33)
        if k == 85:
            word("y me trajo esto", 228, 32)
    elif k in (33, 47, 50, 56, 86):
        step = {33:32,47:8,50:64,56:64,86:16}[k]
        for x in range(0,1024,step):
            pen.rectangle((x,0,x+step*(0.5 if k in (50,56) else 0.26),336), {47:"#422c28",50:ink,56:cream,86:ink}.get(k,cream))
        if k == 56:
            word("Madridejos", 135, 47, sun)
            word("11", 201, 60)
    elif k in (34,42,62,72):
        for x in range(-400,1450,64):
            if k in (34,42):
                for y in range(0,361,72):
                    if k == 42:
                        pen.polygon([(x,y-34),(x+31,y),(x,y+34),(x-31,y)], ink if (x+y)%128 < 64 else "#c68753")
                for direction in [-1,1]:
                    line([(x,0),(x+direction*298,336)],cream,3)
            else:
                for offset, color, size in [(0,ink,13),(15,sun,3),(44,cream,3)]:
                    line([(x+offset,0),(x+offset,336)],color,size)
                    line([(0,x+offset),(1024,x+offset)],color,size)
    elif k == 35:
        for x in (256,768):
            for d in (-30,-10,10,30):
                line([(x+d,0),(x+d,336)],cream,11)
        word("Cuatro", 96, 29)
    elif k == 36:
        for x in range(0,1050,43):
            h = rng.randint(114,227)
            for s,c in [(0,red),(26,"#ff8822"),(64,sun)]:
                pen.polygon([(x-26,336),(x-19,h+s+57),(x-5,h+s+83),(x+12,h+s),(x+9,h+s+85),(x+25,h+s+61),(x+22,336)],c)
    elif k in (38,76,82):
        if k == 38:
            pen.rectangle((0,0,1024,336),"#d29755")
        for _ in range(210):
            x,y = rng.randrange(1024),rng.randrange(336)
            if k == 38:
                pen.ellipse((x-11,y-9,x+13,y+8),"#44222a")
                disc(x+5,y,6,"#995732")
            else:
                pen.polygon([(x+rng.randrange(-40,40),y+rng.randrange(-23,23)) for _ in range(7)],rng.choice(["#303c29","#a18d61","#727849"]))
    elif k in (37,52,55,57,75):
        c = {37:"#e55553",52:sun,55:"#ec579a",57:"#3579e6",75:"#bd4149"}[k]
        for y, col, width in [(47,ink,65),(89,c,32),(118,cream,13),(139,sea,12)]:
            chevron(y,col,width,75 if k==55 else 32)
        if k == 52:
            word("La Mancha",190,44)
    elif k in (49,51,54,70):
        word({49:"FUERZA",51:"BASKET",54:"ESPAÑA",70:"TOLEDO"}[k],103,42,sun)
        word({49:"100",51:"23",54:"10",70:"1981"}[k],184,96)
    elif k in (61,65,68,74,87):
        for y in range(10,340,20 if k==65 else 42):
            for x in range(0,1025,16 if k==65 else 42):
                x += (y//20%2)*8
                if k==65:
                    disc(x,y,6,rng.choice([cream,sun,"#d28a86","#ae6c94"]))
                elif k in (61,74):
                    disc(x,y,6 if k==61 else 10,cream if k==61 else ink)
                elif k==68:
                    pen.arc((x-22,y-22,x+22,y+20),0,180,cream,5)
                else:
                    line([(x,y),(x+42,y)],rng.choice([red,ink,sun,cream]),16)
    elif k in (71,73,79,83):
        disc(512,138,84,ink)
        pen.polygon([(530,45),(450,149),(513,128),(465,226),(580,106),(526,118)],sun if k==71 else sea)
        word({71:"Los Baches",73:"La Mancha",79:"Sobreviví",83:"Cavernas"}[k],123,56)
        word({71:"ROCK",73:"45710",79:"a las fiestas",83:"KAE"}[k],181,44,red if k==71 else sun)
    elif k == 80:
        word("Banco",92,36)
        word("Cantabria",134,46,sun)
    elif k == 84:
        for x in range(24,1024,73):
            for y in range(15,336,59):
                for i in range(6):
                    disc(x+9*cos(i*pi/3),y+9*sin(i*pi/3),6,cream)
                disc(x,y,6,red)
    elif k == 88:
        word("¡Viva la feria!",142,45)
        for x in range(0,1024,18):
            disc(x,rng.randrange(45,236),4,rng.choice([sea,sun,red]))
    elif k == 89:
        for _ in range(30):
            disc(rng.gauss(539,27),rng.gauss(176,34),rng.randrange(3,14),"#b82e13")
    elif k == 90:
        for y in (58,213):
            line([(x,y+(x//32%2)*29) for x in range(0,1056,32)],cream,12)
        for x in range(0,1024,83):
            for a in range(6):
                line([(x,148),(x+31*cos(a*pi/3),148+31*sin(a*pi/3))],cream,6)
    if im.getbbox():
        im.save(out / f"tejido_{k}.png", optimize=True)

