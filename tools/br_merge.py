"""Merge a batch of Brazilian Portuguese texts (caipira voices) into godot/scripts/loc_br.gd (guion/brasileiro_style.md).

    python tools/br_merge.py batch.json [batch2.json ...]     # {"key": value, ...}
    python tools/br_merge.py --check                          # only check what loc_br.gd has
    python tools/br_merge.py --dry batch.json                 # check a batch (with what loc_br.gd has), write nothing

The same checks as tools/pt_merge.py: every key in loc.gd's TX, exactly the shape of its "en", the English's %-formats in
the same order, its <button> and {calle}-style tokens, as many gender pairs ({a|b}, [[a|b]]) as the Spanish; no ¡ ¿; and
here the Pitufos are os Smurfs (never os Estrumpfes), and no Portugal-only words (telemóvel, ecrã). Unlike pt_merge, only
the batch's keys stop the merge: a key already in loc_br.gd that fails (loc.gd changed under it) is printed as a warning.
loc_br.gd is written in loc.gd's key order, with CRLF like loc.gd. A key that is not there shows the Portuguese of
loc_pt.gd, and then the English (Loc.raw).
"""
import json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOC = ROOT / 'godot/scripts/loc.gd'
BR = ROOT / 'godot/scripts/loc_br.gd'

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
        out.append('%s: ¡ or ¿ (Portuguese has none)' % key)
    if re.search(r'Pitufo|Estrumpfe', pt):
        out.append('%s: Pitufos/Estrumpfes (in Brazil they are os Smurfs)' % key)
    if re.search(r'telemóve|ecrã', pt):
        out.append('%s: a Portugal-only word (telemóvel, ecrã: celular, tela)' % key)
    return out


def main():
    src = LOC.read_text(encoding='utf-8')
    tx = literal(src, 'const TX := ')
    order = [k for k in re.findall(r'^\t"([A-Za-z0-9_]+)": \{', src, re.M) if k in tx]
    have = literal(BR.read_text(encoding='utf-8'), 'const BR := ') if BR.exists() else {}
    batch = {}
    for f in [a for a in sys.argv[1:] if not a.startswith('--')]:
        batch.update(json.loads(Path(f).read_text(encoding='utf-8')))
    def check(d):
        bad = []
        for k, v in d.items():
            if k not in tx or not isinstance(tx[k], dict) or 'en' not in tx[k]:
                bad.append('%s: not a key of loc.gd' % k)
            else:
                bad += problems(k, v, tx[k]['en'], tx[k].get('es'))
        return bad
    old_bad = check({k: v for k, v in have.items() if k not in batch})
    if old_bad:
        print('warning, already in loc_br.gd:\n  ' + '\n  '.join(old_bad))
    bad = check(batch)
    if bad:
        print('\n'.join(bad))
        sys.exit(1)
    if '--check' in sys.argv and old_bad:
        sys.exit(1)
    have.update(batch)
    if '--check' not in sys.argv and '--dry' not in sys.argv:
        lines = ['## Brazilian Portuguese texts ("br", caipira voices): written to guion/brasileiro_style.md, merged by tools/br_merge.py',
                 '## (which checks their shape against the English). A key that is not here shows the Portuguese of loc_pt.gd.',
                 'extends RefCounted', '', 'const BR := {']
        for k in order:
            if k in have:
                lines.append('\t%s: %s,' % (json.dumps(k), json.dumps(have[k], ensure_ascii=False)))
        lines.append('}')
        BR.write_text('\r\n'.join(lines) + '\r\n', encoding='utf-8', newline='')
    n = sum(len(strings(v)) for v in have.values())
    total = sum(len(strings(tx[k]['en'])) for k in order if isinstance(tx[k], dict) and 'en' in tx[k])
    print('ok: %d keys, %d of %d lines in Brazilian Portuguese' % (len(have), n, total))


main()
