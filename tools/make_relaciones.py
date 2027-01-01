"""Builds guion/relaciones.html — the relationship tree of Matritellus, for the writer (not part of the game).

Data: guion/relaciones.json (people, links, loose ends). Photos: guion/fotos/<id>.png, made by the game itself with
    godot --path godot --fixed-fps 60 -- --selftest --portraits
The page is one self-contained file (photos embedded) so it can be opened anywhere.

    python tools/make_relaciones.py
    python tools/make_relaciones.py --check   # check the Agenda, tree and photos without writing
"""
import argparse
import base64
import html
import json
import os
import re
from datetime import date

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "guion", "relaciones.json")
FOTOS = os.path.join(ROOT, "guion", "fotos")
OUT = os.path.join(ROOT, "guion", "relaciones.html")

DX, DY = 176, 186          # grid pitch of the drawing
R = 44                     # radius of a face
PAD_X, PAD_Y = 96, 70
KINDS = {"familia": "Familia", "trato": "Vecindad y trato", "negocio": "Negocio"}

e = html.escape


def photo(pid):
    path = os.path.join(FOTOS, pid + ".png")
    if not os.path.exists(path):
        return ""
    with open(path, "rb") as f:
        return "data:image/png;base64," + base64.b64encode(f.read()).decode("ascii")


def wrap(text, width):
    """breaks a name into lines of about `width` characters"""
    lines, line = [], ""
    for word in text.split():
        if line and len(line) + 1 + len(word) > width:
            lines.append(line)
            line = word
        else:
            line = (line + " " + word).strip()
    if line:
        lines.append(line)
    return lines


def check_agenda(people):
    # The tree also includes relatives and unnamed roles outside the collection.
    path = os.path.join(ROOT, "godot", "scripts", "gacha.gd")
    with open(path, encoding="utf-8-sig") as f:
        source = re.sub(r"(?m)#.*$", "", f.read())
    catalog = re.search(r"const\s+FIGURES\s*:=\s*(\[.*?\])", source, re.S)
    if not catalog:
        raise ValueError("No se encontró FIGURES en gacha.gd")
    ids = json.loads(re.sub(r",\s*\]", "]", catalog.group(1)))
    if not ids or len(ids) != len(set(ids)):
        raise ValueError("El catálogo está vacío o contiene identificadores repetidos")
    missing = sorted(set(ids) - people.keys())
    no_pic = [pid for pid in ids if pid in people and
              (not people[pid].get("foto") or not photo(pid))]
    if missing or no_pic:
        raise ValueError(f"Faltan en el árbol {missing}. Faltan retratos de {no_pic}.")
    print(f"Agenda y figuritas · {len(ids)} fichas con retrato en el árbol")


def curve(a, b, faces):
    """Bend short links around intervening portraits instead of suggesting a false connection."""
    dx, dy = b[0] - a[0], b[1] - a[1]
    length = (dx * dx + dy * dy) ** .5
    mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
    if length > DX * 3.5 or length < DX * 1.5:
        return mx, my
    nearby = [(x, y) for x, y in faces if (x, y) not in (a, b)
              and abs(x - mx) < abs(dx) / 2 + 150 and abs(y - my) < abs(dy) / 2 + 150]
    for offset in (0, 130, -130, 170, -170):
        control = (mx - offset * dy / length, my + offset * dx / length)
        samples = [point(a, control, b, i / 20) for i in range(1, 20)]
        if all((x - fx)**2 + (y - fy)**2 > (R + 10)**2 for fx, fy in nearby for x, y in samples):
            return control
    return mx, my


def point(a, control, b, t):
    return tuple(round((1-t)**2 * u + 2*t*(1-t)*c + t*t*v) for u, c, v in zip(a, control, b))


def label_position(a, control, b, w, busy):
    """Stay on the line. The card still has the full text if the gap is too small."""
    for step in (0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7):
        t = 0.5 + step * 0.05
        x, y = point(a, control, b, t)
        left, right = x - w / 2 - 3, x + w / 2 + 3
        if left < 0 or any(left < r and right > l and y - 13 < bot and y + 13 > top
                           for l, top, r, bot in busy):
            continue
        busy.append((left, y - 13, right, y + 13))
        return x, y


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true", help="Validar el catálogo y el árbol sin generar HTML")
    args = parser.parse_args()
    with open(DATA, encoding="utf8") as f:
        data = json.load(f)
    people = {p["id"]: p for p in data["people"]}
    if len(people) != len(data["people"]):
        raise ValueError("Hay identificadores repetidos en relaciones.json")
    for link in data["links"]:
        assert link["a"] in people and link["b"] in people, link
        assert link["kind"] in KINDS, link
    spots = {}
    for p in data["people"]:
        spot = tuple(p["pos"])
        assert spot not in spots, "two people on the same square: %s and %s" % (spots[spot], p["id"])
        spots[spot] = p["id"]
    check_agenda(people)
    if args.check:
        return

    def at(pid):
        c, r = people[pid]["pos"]
        return PAD_X + c * DX, PAD_Y + r * DY

    cols = max(p["pos"][0] for p in data["people"]) + 1
    rows = max(p["pos"][1] for p in data["people"]) + 1
    width = PAD_X * 2 + (cols - 1) * DX
    height = PAD_Y + (rows - 1) * DY + 110

    svg = ['<svg viewBox="0 0 %d %d" width="%d" height="%d" aria-label="Árbol de relaciones">' % (width, height, width, height)]
    svg.append("<defs>")
    busy = [(width, 0, width + 1, height)]
    faces = [at(pid) for pid in people]
    for p in data["people"]:
        x, y = at(p["id"])
        lines = wrap(p["name"], 17)
        half = max(len(line) for line in lines) * 4.7 + 4
        busy.append((x - R - 3, y - R - 3, x + R + 3, y + R + 3))
        busy.append((x - half, y + R - 6, x + half, y + R + 9 + len(lines) * 17))
        svg.append('<clipPath id="c_%s"><circle cx="%d" cy="%d" r="%d"/></clipPath>' % (p["id"], x, y, R))
    svg.append("</defs>")

    # Give close neighbours priority over long lines crossing other groups.
    def distance(link):
        return sum((u - v) ** 2 for u, v in zip(people[link["a"]]["pos"], people[link["b"]]["pos"]))

    labels = []
    for link in sorted(data["links"], key=distance):
        ax, ay = at(link["a"])
        bx, by = at(link["b"])
        tip = e("%s · %s — %s" % (people[link["a"]]["name"], people[link["b"]]["name"], link["detail"]))
        far = distance(link) > 10
        control = curve((ax, ay), (bx, by), faces)
        path = f"M{ax} {ay} Q{control[0]:.1f} {control[1]:.1f} {bx} {by}"
        svg.append('<path class="k_%s%s" data-pair="%s %s" d="%s"><title>%s</title></path>'
                   % (link["kind"], " far" if far else "", link["a"], link["b"], path, tip))
        text = link["label"]
        if not text or far:
            continue
        w = 7 * len(text) + 14
        pos = label_position((ax, ay), control, (bx, by), w, busy)
        if not pos:
            continue
        mx, my = pos
        labels.append('<g class="lab k_%s"><rect x="%.0f" y="%.0f" width="%.0f" height="20" rx="10"/>'
                      '<text x="%.0f" y="%.0f">%s</text><title>%s</title></g>'
                      % (link["kind"], mx - w / 2, my - 10, w, mx, my + 4.5, e(text), tip))

    for p in data["people"]:
        x, y = at(p["id"])
        src = photo(p["id"]) if p.get("foto") else ""
        svg.append('<a class="person" id="node_%s" href="#p_%s" aria-label="%s">' % (p["id"], p["id"], e(p["name"])))
        if src:
            svg.append('<circle class="back" cx="%d" cy="%d" r="%d"/>' % (x, y, R))
            svg.append('<image href="%s" x="%d" y="%d" width="%d" height="%d" preserveAspectRatio="xMidYMin slice" clip-path="url(#c_%s)"/>'
                       % (src, x - R, y - R, R * 2, R * 2, p["id"]))
            svg.append('<circle class="ring" cx="%d" cy="%d" r="%d"/>' % (x, y, R))
        else:
            svg.append('<circle class="ghost" cx="%d" cy="%d" r="%d"/>' % (x, y, R - 6))
            svg.append('<text class="q" x="%d" y="%d">?</text>' % (x, y + 11))
        top = y + (R if src else R - 6) + 18
        for i, line in enumerate(wrap(p["name"], 17)):
            svg.append('<text class="name%s" x="%d" y="%d">%s</text>' % ("" if src else " faint", x, top + i * 17, e(line)))
        svg.append("</a>")
    svg.extend(labels)
    svg.append("</svg>")

    # the cards
    cards = []
    for p in data["people"]:
        mine = []
        for link in data["links"]:
            if p["id"] in (link["a"], link["b"]):
                other = people[link["b"] if link["a"] == p["id"] else link["a"]]
                label = " · " + e(link["label"]) if link["label"] else ""
                mine.append('<li><span class="dot k_%s"></span><a href="#p_%s"><b>%s</b></a>%s<br>%s <span class="src">%s</span></li>'
                            % (link["kind"], other["id"], e(other["name"]), label, e(link["detail"]), e(link["source"])))
        src = photo(p["id"]) if p.get("foto") else ""
        pic = '<img src="%s" alt="">' % src if src else '<div class="nopic">?</div>'
        tag = "" if p.get("foto") else '<span class="tag">solo se nombra</span>'
        cards.append(
            '<article class="card" id="p_%s">%s<div><h3>%s %s</h3><p>%s</p><p class="where">%s</p>%s%s</div></article>'
            % (p["id"], pic, e(p["name"]), tag, e(p["role"]), e(p["where"]),
               ('<p class="note">%s</p>' % e(p["notes"])) if p.get("notes") else "",
               ("<ul>%s</ul>" % "".join(mine)) if mine else '<p class="none">Sin relaciones dichas todavía.</p>'))

    seen = sum(1 for p in data["people"] if p.get("foto"))
    page = PAGE % {
        "svg": "\n".join(svg),
        "cards": "\n".join(cards),
        "cabos": "".join("<li>%s</li>" % e(c) for c in data.get("cabos", [])),
        "legend": "".join('<span><i class="sw k_%s"></i>%s</span>' % (k, v) for k, v in KINDS.items()),
        "count": "%d personajes en el juego · %d solo nombrados · %d relaciones" % (seen, len(people) - seen, len(data["links"])),
        "day": date.today().strftime("%d/%m/%Y"),
    }
    with open(OUT, "w", encoding="utf8", newline="\n") as f:
        f.write(page)
    print("relaciones.html: %d people, %d links, %d KB" % (len(people), len(data["links"]), os.path.getsize(OUT) // 1024))


PAGE = """<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Matritellus · Relaciones</title>
<style>
:root {
  --paper: #f8f5ec; --card: #fffdf7; --ink: #2a221c; --soft: #6d5f52; --line: #d9cfbd;
  --familia: #c0492f; --trato: #3b6f9a; --negocio: #a8791a; --wash: #cdd9e6;
}
@media (prefers-color-scheme: dark) {
  :root { --paper: #1d1a17; --card: #26221e; --ink: #f1eadc; --soft: #b3a696; --line: #453d35;
          --familia: #ec7a5e; --trato: #7fb2dc; --negocio: #e0b354; --wash: #3a4654; }
}
* { box-sizing: border-box; }
body { margin: 0; background: var(--paper); color: var(--ink); font: 16px/1.5 "Segoe UI", system-ui, sans-serif; }
main { max-width: 1500px; margin: 0 auto; padding: 28px 16px 60px; }
h1 { font-size: 30px; margin: 0 0 2px; letter-spacing: .01em; }
h2 { font-size: 20px; margin: 40px 0 12px; }
.sub { color: var(--soft); margin: 0 0 14px; }
.legend { display: flex; flex-wrap: wrap; gap: 6px 20px; font-size: 14px; color: var(--soft); margin: 0 0 10px; }
.legend span { display: inline-flex; align-items: center; gap: 7px; }
.sw { width: 26px; height: 0; border-top: 3px solid; display: inline-block; }
.sw.k_familia { border-color: var(--familia); } .sw.k_trato { border-color: var(--trato); }
.sw.k_negocio { border-color: var(--negocio); border-top-style: dashed; }
.ghostkey { width: 18px; height: 18px; border-radius: 50%%; border: 2px dashed var(--soft); display: inline-block; }
.tree { overflow: auto; max-height: 82vh; background: var(--card); border: 1px solid var(--line); border-radius: 14px; padding: 8px; }
.head, .actions { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 8px; }
form:not([hidden]) { display: flex; gap: 6px; max-width: 100%%; margin-bottom: 12px; }
input, button { font: inherit; border-radius: 8px; border: 1px solid var(--line); padding: 7px 12px; }
input { width: 295px; min-width: 0; background: var(--card); color: var(--ink); }
button { cursor: pointer; color: var(--card); background: var(--trato); }
dialog { padding: 14px; width: min(590px, 96vw); max-height: 88vh; border: 1px solid var(--line);
         background: var(--card); color: var(--ink); border-radius: 14px; }
dialog::backdrop { background: #19160e80; }
dialog .card { border: 0; padding: 12px 0; }
.actions { position: sticky; top: -14px; padding: 8px 0; background: var(--card); z-index: 1; }
.actions button:first-child { background: transparent; color: var(--trato); }
a { color: var(--trato); text-underline-offset: 3px; }
svg { display: block; margin: 0 auto; max-width: none; }
svg path { fill: none; stroke-width: 2.5; stroke-linecap: round; opacity: .8; }
svg path.far { stroke-width: 1.5; opacity: .18; }
svg path.active, svg path:hover { stroke-width: 4; opacity: 1; }
.person:is(:hover, :focus) circle { stroke: var(--trato); stroke-width: 5; }
path.k_familia { stroke: var(--familia); } path.k_trato { stroke: var(--trato); }
path.k_negocio { stroke: var(--negocio); stroke-dasharray: 7 6; }
.back { fill: var(--wash); } .ring { fill: none; stroke: var(--ink); stroke-width: 3; }
.ghost { fill: var(--card); stroke: var(--soft); stroke-width: 2.5; stroke-dasharray: 5 5; }
.q { font-size: 32px; font-weight: 700; fill: var(--soft); text-anchor: middle; }
.name { font-size: 14.5px; font-weight: 700; fill: var(--ink); text-anchor: middle;
        paint-order: stroke; stroke: var(--card); stroke-width: 5px; stroke-linejoin: round; }
.name.faint { font-weight: 600; font-style: italic; fill: var(--soft); }
.lab rect { fill: var(--card); stroke-width: 1.5; }
.lab text { font-size: 12.5px; font-weight: 600; text-anchor: middle; }
.lab.k_familia rect { stroke: var(--familia); } .lab.k_familia text { fill: var(--familia); }
.lab.k_trato rect { stroke: var(--trato); } .lab.k_trato text { fill: var(--trato); }
.lab.k_negocio rect { stroke: var(--negocio); } .lab.k_negocio text { fill: var(--negocio); }
.cards { display: grid; grid-template-columns: repeat(auto-fill, minmax(min(340px, 100%%), 1fr)); gap: 14px; align-items: start; }
.card:target { outline: 3px solid var(--trato); scroll-margin-top: 16px; }
.card { display: grid; grid-template-columns: 84px 1fr; gap: 14px; background: var(--card); border: 1px solid var(--line);
        border-radius: 12px; padding: 14px; overflow-wrap: anywhere; }
.card img, .nopic { width: 84px; height: 103px; border-radius: 6px; border: 2px solid var(--ink); background: var(--wash); object-fit: cover; }
.nopic { display: grid; place-items: center; font-size: 34px; font-weight: 700; color: var(--soft); border-style: dashed;
         border-color: var(--soft); background: none; }
.card h3 { margin: 0 0 4px; font-size: 17px; }
.card p { margin: 0 0 4px; }
.where { color: var(--soft); font-size: 14px; } .note { font-size: 14px; font-style: italic; }
.none { color: var(--soft); font-size: 14px; }
.tag { font-size: 11.5px; font-weight: 600; color: var(--soft); border: 1px dashed var(--soft); border-radius: 9px; padding: 1px 7px;
       vertical-align: 2px; margin-left: 4px; white-space: nowrap; }
.card ul { list-style: none; margin: 8px 0 0; padding: 8px 0 0; border-top: 1px solid var(--line); font-size: 14px; }
.card li { margin: 0 0 5px; padding-left: 16px; position: relative; }
.dot { position: absolute; left: 0; top: 7px; width: 9px; height: 9px; border-radius: 50%%; }
.dot.k_familia { background: var(--familia); } .dot.k_trato { background: var(--trato); } .dot.k_negocio { background: var(--negocio); }
.src { display: block; color: var(--soft); font-size: 12px; font-family: Consolas, monospace; }
@media (max-width: 520px) {
  .card { display: block; }
  .card img, .nopic { float: left; width: 64px; height: 79px; margin: 0 12px 6px 0; }
  .card ul { clear: both; }
}
.cabos { padding-left: 20px; } .cabos li { margin-bottom: 4px; }
footer { color: var(--soft); font-size: 13px; margin-top: 34px; }
code { font-family: Consolas, monospace; font-size: .92em; }
</style>
</head>
<body>
<main>
<div class="head">
<div><h1>Matritellus · quién es de quién</h1>
<p class="sub">%(count)s · %(day)s</p></div>
<form hidden><input type="search" list="names" aria-label="Nombre o mote" placeholder="Nombre o mote" required>
<datalist id="names"></datalist><button>Ver ficha</button></form>
</div>
<div class="legend">%(legend)s<span><i class="ghostkey"></i>Solo se le nombra en los diálogos</span></div>
<div class="tree">
%(svg)s
</div>
<h2>Fichas</h2>
<div class="cards">
%(cards)s
</div>
<h2>Cabos sueltos</h2>
<ul class="cabos">%(cabos)s</ul>
<footer>Documento de trabajo, no forma parte del juego. Sale de <code>guion/relaciones.json</code> con
<code>python tools/make_relaciones.py</code>; las fotos, del propio juego (<code>--selftest --portraits</code>).
El texto gris indica la fuente de cada relación. Para comprobar la Agenda y los retratos ejecuta <code>python tools/make_relaciones.py --check</code>.</footer>
</main>
<dialog aria-label="Ficha de personaje">
<div class="actions"><button id="locate">Ver en el árbol</button><button id="close">Cerrar</button></div>
<div id="detail"></div>
</dialog>
<script>
const dialog = document.querySelector('dialog');
const detail = document.querySelector('#detail');
const form = document.querySelector('form');
const input = form.querySelector('input');
const nodes = [...document.querySelectorAll('.person')];
const nameOf = node => node.getAttribute('aria-label');
const normal = str => str.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f«»]/g, '').trim();
let current;
function show(node) {
  current = node;
  const card = document.getElementById(node.getAttribute('href').slice(1));
  const copy = card.cloneNode(true);
  copy.removeAttribute('id');
  detail.replaceChildren(copy);
  if (!dialog.open) dialog.showModal();
  dialog.scrollTop = 0;
  document.querySelector('#close').focus({preventScroll:true});
}
document.addEventListener('click', event => {
  const link = event.target.closest('a[href^="#p_"]');
  if (!link || event.ctrlKey || event.metaKey || event.shiftKey) return;
  event.preventDefault();
  show(document.getElementById('node_' + link.getAttribute('href').slice(3)));
});
document.querySelector('#close').onclick = () => dialog.close();
document.querySelector('#locate').onclick = () => {
  dialog.close();
  current.scrollIntoView({block:'center', inline:'center'});
  current.focus({preventScroll:true});
};
for (const node of nodes.sort((a,b) => nameOf(a).localeCompare(nameOf(b), 'es'))) {
  document.querySelector('#names').append(new Option(nameOf(node), nameOf(node)));
  const edges = document.querySelectorAll('path[data-pair~="' + node.id.slice(5) + '"]');
  const highlight = () => edges.forEach(edge => edge.classList.toggle('active', node.matches(':hover, :focus')));
  for (const type of ['mouseenter','mouseleave','focus','blur']) node.addEventListener(type, highlight);
}
input.oninput = () => input.setCustomValidity('');
form.onsubmit = event => {
  event.preventDefault();
  const query = normal(input.value);
  const matches = nodes.filter(node => query && normal(nameOf(node)).includes(query));
  const match = matches.find(node => normal(nameOf(node)) === query) || (matches.length === 1 && matches[0]);
  if (match) show(match);
  else {
    input.setCustomValidity(matches.length ? 'Hay varios resultados. Elige un nombre de la lista.' : 'No encuentro a nadie con ese nombre o mote.');
    input.reportValidity();
  }
};
form.hidden = false;
</script>
</body>
</html>
"""

if __name__ == "__main__":
    main()
