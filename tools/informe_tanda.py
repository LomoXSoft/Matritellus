"""One self-contained page with the before and after of a batch, for Luis to compare (asked for on 23 Dec 2026).

    python tools/informe_tanda.py SPEC.json FOLDER_BEFORE FOLDER_AFTER OUT.html

Take the same cameras twice (run_tests.py "vistas=..." --window), before hooking the batch and after it: the pictures
are paired by file name, vista_<name>.png. The spec: titulo, etiqueta, entrada, secciones [{id, nav, titulo, texto,
vistas [[name, caption], ...]}], hecho [...], pendiente [...], pie. No house numbers, plates or real names in the texts.
"""
import base64
import html
import io
import json
import sys

from PIL import Image

CSS = """*{box-sizing:border-box}html{scroll-padding-top:12px}body{background:#faf7ed;color:#243b34;font:17px/1.5 system-ui,sans-serif;max-width:1240px;padding:3vw 4vw;margin:auto}
h1,h2,h3{font:normal clamp(34px,5vw,58px)/1.08 Georgia,serif;letter-spacing:-.02em;margin:.3em 0}h2{font-size:clamp(27px,3.6vw,38px)}h3{font:650 17px/1.4 system-ui;letter-spacing:0;margin:22px 0 8px}
p,li{max-width:74ch}a{color:#196650;text-underline-offset:4px}.tag{font:bold 14px/1.6 system-ui;color:#984724}
nav{display:flex;flex-wrap:wrap;gap:6px;margin:18px 0}nav a{border:1px solid #bdc5b7;padding:6px 10px;font-size:14px;border-radius:5px;text-decoration:none}
article,footer{padding:22px 0;margin-top:14px;border-top:1px solid #c8c3b4}.par{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px}
.pic{border:0;padding:0;background:#e6e2d4;border-radius:8px;position:relative;cursor:zoom-in;display:block;width:100%;overflow:hidden}.pic img{display:block;width:100%;height:auto}
.pic span,#cual{background:#292c2ce6;color:#fff;padding:5px 11px;border-radius:4px;font:650 14px system-ui}.pic span{position:absolute;top:10px;left:10px}.pic.ahora span,#cual.ahora{background:#1a6354}
.pic:focus-visible,button:focus-visible{outline:3px solid #ac3e18;outline-offset:2px}footer{font-size:15px;color:#51655b}
dialog{border:0;background:#142421;color:#fff;max-width:99vw;padding:10px;border-radius:9px}dialog::backdrop{background:#111d}dialog img{display:block;width:min(94vw,1400px);max-height:80vh;object-fit:contain;cursor:pointer}
.barra{display:flex;gap:10px;align-items:center;flex-wrap:wrap;margin-bottom:9px;font-size:15px}.barra button{background:#fff;border:0;border-radius:5px;color:#165746;padding:9px 14px;cursor:pointer;font:600 15px system-ui}.barra #titulo{flex:1;min-width:12ch}
@media(max-width:680px){body{font-size:16px}.par{gap:6px}.pic span{font-size:12px;top:5px;left:5px;padding:3px 7px}}"""

JS = """const el=id=>document.getElementById(id),P=[...document.querySelectorAll('.pic')];let n=0;
function ver(i){n=(i+P.length)%P.length;const b=P[n],a=b.classList.contains('ahora');el('grande').src=b.firstChild.src;el('grande').alt=b.firstChild.alt;el('titulo').textContent=b.dataset.t;el('cual').textContent=a?'Ahora':'Antes';el('cual').className=a?'ahora':''}
P.forEach((b,i)=>b.onclick=()=>{ver(i);el('zoom').showModal()});const otra=()=>ver(n^1);
el('cambia').onclick=el('grande').onclick=otra;el('ant').onclick=()=>ver(n-2);el('sig').onclick=()=>ver(n+2);el('cierra').onclick=()=>el('zoom').close();
el('zoom').onclick=e=>{if(e.target===el('zoom'))el('zoom').close()};
el('zoom').onkeydown=e=>{if(e.key==='ArrowRight')ver(n+2);else if(e.key==='ArrowLeft')ver(n-2);else if(e.key==='ArrowUp'||e.key==='ArrowDown'){e.preventDefault();otra()}};"""


def photo(folder: str, name: str) -> str:
    out = io.BytesIO()
    Image.open("%s/vista_%s.png" % (folder, name)).convert("RGB").save(out, "WEBP", quality=84)
    return "data:image/webp;base64," + base64.b64encode(out.getvalue()).decode()


def main() -> None:
    spec, before, after, target = sys.argv[1:5]
    s = json.load(open(spec, encoding="utf-8"))
    e = html.escape
    nav, body = [], []
    for sec in s["secciones"]:
        nav.append('<a href="#%s">%s</a>' % (sec["id"], e(sec["nav"])))
        body.append('<article id="%s"><h2>%s</h2><p>%s</p>' % (sec["id"], e(sec["titulo"]), e(sec["texto"])))
        for name, caption in sec["vistas"]:
            body.append('<h3>%s</h3><div class="par">' % e(caption))
            for folder, word, cls in ((before, "Antes", "antes"), (after, "Ahora", "ahora")):
                body.append('<button class="pic %s" data-t="%s"><img loading="lazy" alt="%s" src="%s"><span>%s</span></button>' % (
                    cls, e(caption), e(caption + ", " + word.lower()), photo(folder, name), word))
            body.append("</div>")
        body.append("</article>")
    lists = "".join('<article id="%s"><h2>%s</h2><ul>%s</ul></article>' % (k, t, "".join("<li>%s</li>" % e(x) for x in s[k]))
                    for k, t in (("hecho", "Qué ha cambiado"), ("pendiente", "Qué debes saber")) if s.get(k))
    page = ('<!doctype html><html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
            '<title>%s · antes y ahora</title><style>%s</style><header><div class="tag">%s</div><h1>%s</h1><p>%s</p>'
            '<p>Pulsa una vista para ampliarla. Ya ampliada, púlsala otra vez para alternar entre antes y ahora sin mover la cámara.</p>'
            '<nav>%s</nav></header>%s%s<footer>%s</footer>'
            '<dialog id="zoom"><div class="barra"><span id="cual"></span><span id="titulo"></span><button id="cambia">Antes / Ahora</button>'
            '<button id="ant">Anterior</button><button id="sig">Siguiente</button><button id="cierra">Cerrar</button></div><img id="grande" alt=""></dialog>'
            '<script>%s</script></html>') % (e(s["titulo"]), CSS, e(s["etiqueta"]), e(s["titulo"]), e(s["entrada"]), "".join(nav), "".join(body), lists, e(s["pie"]), JS)
    open(target, "w", encoding="utf-8", newline="\n").write(page)
    print(target, round(len(page) / 1e6, 1), "MB")


main()
