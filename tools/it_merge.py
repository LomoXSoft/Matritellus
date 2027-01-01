"""Merge a batch of Italian texts into godot/scripts/loc_it.gd (guion/italian_style.md).

    python tools/it_merge.py batch.json [batch2.json ...]     # {"key": value, ...}
    python tools/it_merge.py --check                          # only check what loc_it.gd has
    python tools/it_merge.py --dry batch.json                 # check a batch (with what loc_it.gd has), write nothing

Every key must exist in loc.gd's TX, have exactly the shape of its "en" (outer and inner lengths), and keep the
English's %-formats in the same order, its <button> tokens and its {calle}-style tokens. Unlike the Japanese, the
Italian keeps the Spanish's gender pairs ({a|b}, [[a|b]]): as many as the Spanish line has. No ¡ ¿, no Pitufos nor Puffi (i
Pizzardoni). loc_it.gd is written in loc.gd's key order, with CRLF like loc.gd. (The parser is ja_merge.py's.)
"""
import json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOC = ROOT / 'godot/scripts/loc.gd'
IT = ROOT / 'godot/scripts/loc_it.gd'

_ja = (ROOT / 'tools/ja_merge.py').read_text(encoding='utf-8').split('\ndef main():')[0]
_ns = {'__file__': str(ROOT / 'tools/ja_merge.py'), '__name__': 'ja_merge_parts'}
exec(_ja, _ns)
literal, strings, FMT, BTN, TOK = _ns['literal'], _ns['strings'], _ns['FMT'], _ns['BTN'], _ns['TOK']
PAIR = re.compile(r'\{[^{}|]*\|[^{}|]*\}')
WHO = re.compile(r'\[\[[^\[\]|]*\|[^\[\]|]*\]\]')
TOKS = re.compile(r'\{(?:calle|ruta|nota|pena|quien|[a-z_]+)\}')


def problems(key, pt, en, es):
    out = []
    if type(pt) != type(en):
        return ['%s: %s where the English is %s' % (key, type(pt).__name__, type(en).__name__)]
    if isinstance(en, list):
        if len(pt) != len(en):
            return ['%s: %d items where the English has %d' % (key, len(pt), len(en))]
        es_l = es if isinstance(es, list) and len(es) == len(en) else [None] * len(en)
        for i, (a, b, c) in enumerate(zip(pt, en, es_l)):
            out += problems('%s[%d]' % (key, i), a, b, c)
        return out
    if FMT.findall(pt) != FMT.findall(en):
        out.append('%s: formats %s, English %s' % (key, FMT.findall(pt), FMT.findall(en)))
    if sorted(BTN.findall(pt)) != sorted(BTN.findall(en)):
        out.append('%s: buttons %s, English %s' % (key, BTN.findall(pt), BTN.findall(en)))
    if sorted(TOKS.findall(pt)) != sorted(TOKS.findall(en)):
        out.append('%s: tokens %s, English %s' % (key, TOKS.findall(pt), TOKS.findall(en)))
    if isinstance(es, str):
        if len(PAIR.findall(pt)) != len(PAIR.findall(es)):
            out.append('%s: %d {a|b} pairs, the Spanish has %d' % (key, len(PAIR.findall(pt)), len(PAIR.findall(es))))
        if len(WHO.findall(pt)) != len(WHO.findall(es)):
            out.append('%s: %d [[a|b]] pairs, the Spanish has %d' % (key, len(WHO.findall(pt)), len(WHO.findall(es))))
        for mark in ('*', '#', '~~'):
            if pt.count(mark) != es.count(mark) and es.count(mark) % 2 == 0:
                out.append('%s: %d «%s» marks, the Spanish has %d' % (key, pt.count(mark), mark, es.count(mark)))
    # The first field is the Manchego expression to guess, including its punctuation.
    if key.startswith('ro_q_') and key.endswith('[0]'):
        if pt != es:
            out.append('%s: keep the original Manchego expression' % key)
    elif '¡' in pt or '¿' in pt:
        out.append('%s: ¡ or ¿ (Italian has none)' % key)
    if re.search(r'Pitufo|(?i:puff)', pt):
        out.append('%s: Pitufos or Puffi (they are i Pizzardoni)' % key)
    return out


def main():
    src = LOC.read_text(encoding='utf-8')
    tx = literal(src, 'const TX := ')
    order = [k for k in re.findall(r'^\t"([A-Za-z0-9_]+)": \{', src, re.M) if k in tx]
    have = literal(IT.read_text(encoding='utf-8'), 'const IT := ') if IT.exists() else {}
    for f in [a for a in sys.argv[1:] if not a.startswith('--')]:
        have.update(json.loads(Path(f).read_text(encoding='utf-8')))
    bad = []
    for k, v in have.items():
        if k not in tx or not isinstance(tx[k], dict) or 'en' not in tx[k]:
            bad.append('%s: not a key of loc.gd' % k)
        else:
            bad += problems(k, v, tx[k]['en'], tx[k].get('es'))
    if bad:
        print('\n'.join(bad))
        sys.exit(1)
    if '--check' not in sys.argv and '--dry' not in sys.argv:
        lines = ['## Italian texts ("it", Ciociaria voices): written to guion/italian_style.md, merged by tools/it_merge.py',
                 '## (which checks their shape against the English). A key that is not here shows the English.',
                 'extends RefCounted', '', 'const IT := {']
        for k in order:
            if k in have:
                lines.append('\t%s: %s,' % (json.dumps(k), json.dumps(have[k], ensure_ascii=False)))
        lines.append('}')
        IT.write_text('\r\n'.join(lines) + '\r\n', encoding='utf-8', newline='')
    n = sum(len(strings(v)) for v in have.values())
    total = sum(len(strings(tx[k]['en'])) for k in order if isinstance(tx[k], dict) and 'en' in tx[k])
    print('ok: %d keys, %d of %d lines in Italian' % (len(have), n, total))


main()
