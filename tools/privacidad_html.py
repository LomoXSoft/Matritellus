r"""The privacy policy's public page (PublicarGooglePlay, 8 Dec 2026).

    python -X utf8 tools/privacidad_html.py

reads guion/privacidad.md (Spanish, then English after the "---") and writes guion/pages/privacidad.html and
guion/pages/index.html (a link to it). Those two files are what the gh-pages branch holds:
https://lomoxsoft.github.io/Matritellus/privacidad.html is the URL given to Google Play and AdMob.
Only the little Markdown the policy uses: # / ## headings, paragraphs, "- " lists, **bold**, *italics*, <links>.
"""
import html
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / 'guion' / 'privacidad.md'
OUT = ROOT / 'guion' / 'pages'


def inline(t: str) -> str:
    t = html.escape(t, quote=False)
    t = re.sub(r'&lt;(https?://[^&\s]+)&gt;', r'<a href="\1">\1</a>', t)
    t = re.sub(r'&lt;([\w.+-]+@[\w.-]+)&gt;', r'<a href="mailto:\1">\1</a>', t)
    t = re.sub(r'\*\*(.+?)\*\*', r'<strong>\1</strong>', t)
    t = re.sub(r'\*(.+?)\*', r'<em>\1</em>', t)
    return t


def block(md: str) -> str:
    out, para, items = [], [], []

    def flush():
        if para:
            out.append('<p>%s</p>' % inline(' '.join(para)))
            para.clear()
        if items:
            out.append('<ul>\n%s\n</ul>' % '\n'.join('<li>%s</li>' % inline(i) for i in items))
            items.clear()

    for line in md.splitlines():
        s = line.strip()
        if s.startswith('<!--'):
            continue
        if not s:
            flush()
        elif s.startswith('## '):
            flush()
            out.append('<h2>%s</h2>' % inline(s[3:]))
        elif s.startswith('# '):
            flush()
            out.append('<h1>%s</h1>' % inline(s[2:]))
        elif s.startswith('- '):
            if para:
                flush()
            items.append(s[2:])
        else:
            para.append(s)
    flush()
    return '\n'.join(out)


STYLE = """body{margin:0;background:#f6efe2;color:#2b1d12;font:17px/1.6 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif}
main{max-width:46rem;margin:0 auto;padding:2rem 1.25rem 4rem}
h1{font-size:1.9rem;line-height:1.2;color:#7a3413;margin:2.5rem 0 .25rem}
h2{font-size:1.2rem;color:#7a3413;margin:2rem 0 .4rem}
a{color:#1f4e8c}
nav{font-size:.95rem;margin-bottom:1rem}
hr{border:0;border-top:1px solid #d8c7a8;margin:3rem 0}
em{color:#6b5a48}"""


def page(title: str, body: str, lang: str = 'es') -> str:
    return ('<!DOCTYPE html>\n<html lang="%s">\n<head>\n<meta charset="utf-8">\n'
            '<meta name="viewport" content="width=device-width, initial-scale=1">\n<title>%s</title>\n'
            '<style>\n%s\n</style>\n</head>\n<body>\n<main>\n%s\n</main>\n</body>\n</html>\n') % (lang, html.escape(title), STYLE, body)


def main() -> None:
    md = SRC.read_text(encoding='utf-8')
    es, en = md.split('\n---\n', 1)
    body = ('<nav><a href="#en">English below</a></nav>\n' + block(es) + '\n<hr>\n<section id="en" lang="en">\n'
            + block(en) + '\n</section>')
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / 'privacidad.html').write_text(page('Matritellus · Política de privacidad / Privacy policy', body), encoding='utf-8', newline='\n')
    idx = ('<h1>Matritellus</h1>\n<p>Un juego de LomoXGames.</p>\n<ul>\n'
           '<li><a href="privacidad.html">Política de privacidad / Privacy policy</a></li>\n'
           '<li><a href="https://github.com/LomoXSoft/Matritellus">GitHub</a></li>\n</ul>')
    (OUT / 'index.html').write_text(page('Matritellus', idx), encoding='utf-8', newline='\n')
    for p in sorted(OUT.iterdir()):
        print(p.name, p.stat().st_size)


if __name__ == '__main__':
    main()
