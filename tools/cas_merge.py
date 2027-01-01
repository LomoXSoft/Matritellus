"""The Castilian texts («Español (castellano)», language code "cas"): godot/scripts/loc_cas.gd.

    python tools/cas_merge.py --check                  # what is missing, stale or still Manchego (exit 1 if any)
    python tools/cas_merge.py --draft lote.json        # a draft of every key that is missing or stale, to correct by hand
    python tools/cas_merge.py lote.json [...]          # merge {"key": value, ...}, whole keys with the shape of the "es"
    python tools/cas_merge.py --dry lote.json          # check a batch, write nothing

The Manchego "es" of loc.gd is the original and the default; loc_cas.gd holds only the keys that read differently in
neutral Spanish, and Loc.raw shows the "es" for the rest. Spelling, grammar and local words change; jokes, insults,
nicknames and names do not. tools/cas_visto.json keeps, for every key of loc.gd, the md5 of the Manchego it was written
from: a new key, or one whose Manchego has changed since, is reported until a batch brings it again (with the same text
as the "es" when nothing changes: then it only goes on the list). The key "@sueltos" of a batch is a dictionary of the
Spanish lines that live outside loc.gd (the newspaper, the Agenda's families): {"manchego": "castellano"}, for Loc.own().
"""
import hashlib, json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'tools'))
from castellano import conv

LOC = ROOT / 'godot/scripts/loc.gd'
CAS = ROOT / 'godot/scripts/loc_cas.gd'
SEEN = ROOT / 'tools/cas_visto.json'
_ja = (ROOT / 'tools/ja_merge.py').read_text(encoding='utf-8').split('\ndef main():')[0]
_ns = {'__file__': str(ROOT / 'tools/ja_merge.py'), '__name__': 'ja_merge_parts'}
exec(_ja, _ns)
literal, strings, FMT, BTN = _ns['literal'], _ns['strings'], _ns['FMT'], _ns['BTN']
PAIR = re.compile(r'\{[^{}|]*\|[^{}|]*\}')
WHO = re.compile(r'\[\[[^\[\]|]*\|[^\[\]|]*\]\]')
TOKS = re.compile(r'\{[A-Za-z_]+\}')
# names and nicknames are the same in both; the radio's quiz asks what the local words mean
SAME = ('n_', 'nombres_', 'motes_', 'ar_q_')
MEANT = {'ep_log_hecho',                                  # («y sus gorrinos»: castellano.py reads «y sus» as Manchego)
         'dog_hit_seen',                                  # (a «bolo» here is a skittle)
         'co_obj_fel'}                                    # («sus perchos»: his, not «os»)


def md5(v):
    return hashlib.md5('\x1f'.join(strings(v)).encode('utf-8')).hexdigest()


def problems(key, new, es):
    if type(new) != type(es):
        return ['%s: not the shape of the Manchego' % key]
    if isinstance(es, list):
        if len(new) != len(es):
            return ['%s: %d items where the Manchego has %d' % (key, len(new), len(es))]
        return [p for i, (a, b) in enumerate(zip(new, es)) for p in problems('%s[%d]' % (key, i), a, b)]
    out = []
    for what, rx in [('formats', FMT), ('buttons', BTN), ('tokens', TOKS)]:
        if rx.findall(new) != rx.findall(es):
            out.append('%s: %s %s, the Manchego %s' % (key, what, rx.findall(new), rx.findall(es)))
    for what, rx in [('{a|b}', PAIR), ('[[a|b]]', WHO)]:
        if len(rx.findall(new)) != len(rx.findall(es)):
            out.append('%s: %d %s pairs, the Manchego has %d' % (key, len(rx.findall(new)), what, len(rx.findall(es))))
    for mark in ('*', '#', '~~', '((', '\n'):
        if new.count(mark) != es.count(mark):
            out.append('%s: %d %r, the Manchego has %d' % (key, new.count(mark), mark, es.count(mark)))
    return out


def left(key, new):
    """what still reads as Manchego"""
    if key.startswith("ro_q_") and isinstance(new, list):
        # The first item is the Manchego term itself, even in Castilian.
        new = new[1:]
    elif key.startswith(SAME) or key in MEANT:
        return []
    return ['%s: still Manchego? %s  ->  %s' % (key, s, conv(s)) for s in strings(new) if conv(s) != s]


def main():
    src = LOC.read_text(encoding='utf-8')
    tx = {k: v for k, v in literal(src, 'const TX := ').items() if isinstance(v, dict) and 'es' in v}
    order = [k for k in re.findall(r'^\t"([A-Za-z0-9_]+)": \{', src, re.M) if k in tx]
    old = CAS.read_text(encoding='utf-8') if CAS.exists() else ''
    have = literal(old, 'const CAS := ') if old else {}
    loose = literal(old, 'const SUELTOS := ') if old else {}
    seen = json.loads(SEEN.read_text(encoding='utf-8')) if SEEN.exists() else {}
    files = [a for a in sys.argv[1:] if not a.startswith('--')]
    pending = [k for k in order if seen.get(k) != md5(tx[k]['es'])]
    if '--draft' in sys.argv:
        def go(v): return [go(x) for x in v] if isinstance(v, list) else conv(v)
        out = {k: tx[k]['es'] if k.startswith(SAME) else go(tx[k]['es']) for k in pending}
        for k in pending:
            if k.startswith("ro_q_") and isinstance(out[k], list):
                out[k][0] = tx[k]['es'][0]
        Path(files[0]).write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding='utf-8')
        print('%d keys to read and merge: %s' % (len(out), files[0]))
        return
    batch = {}
    for f in files:
        batch.update(json.loads(Path(f).read_text(encoding='utf-8')))
    loose.update(batch.pop('@sueltos', {}))
    bad = []
    for k, v in batch.items():
        bad += ['%s: not a key of loc.gd' % k] if k not in tx else problems(k, v, tx[k]['es']) + left(k, v)
    if bad:
        print('\n'.join(bad))
        sys.exit(1)
    for k, v in batch.items():
        seen[k] = md5(tx[k]['es'])
        have.pop(k, None)
        if v != tx[k]['es']:
            have[k] = v
    if files and '--dry' not in sys.argv:
        lines = ['## Neutral Spanish texts ("cas", «Español (castellano)»; the user, 24 Dec 2026): written by tools/cas_merge.py, never by',
                 '## hand. Only the keys that read differently from the Manchego "es" of loc.gd, which is shown for the rest.',
                 'extends RefCounted', '', '## the Spanish lines that live outside loc.gd (Loc.own)', 'const SUELTOS := {']
        lines += ['\t%s: %s,' % (json.dumps(a, ensure_ascii=False), json.dumps(b, ensure_ascii=False)) for a, b in loose.items()]
        lines += ['}', '', 'const CAS := {']
        lines += ['\t%s: %s,' % (json.dumps(k), json.dumps(have[k], ensure_ascii=False)) for k in order if k in have]
        lines.append('}')
        CAS.write_text('\r\n'.join(lines) + '\r\n', encoding='utf-8', newline='')
        SEEN.write_text(json.dumps({k: seen[k] for k in order if k in seen}, indent=0) + '\n', encoding='utf-8', newline='\n')
    pending = [k for k in order if seen.get(k) != md5(tx[k]['es'])]
    bad = ['%s: not a key of loc.gd any more' % k for k in have if k not in tx]
    for k in order:
        if k in pending:
            bad.append('%s: %s' % (k, 'the Manchego has changed since' if k in seen else 'no Castilian version yet'))
        else:
            bad += problems(k, have.get(k, tx[k]['es']), tx[k]['es']) + left(k, have.get(k, tx[k]['es']))
    if bad:
        print('\n'.join(bad))
        print('-> python tools/cas_merge.py --draft lote.json, read it, then python tools/cas_merge.py lote.json')
        sys.exit(1)
    print('ok: %d keys, %d of %d lines read differently in Castilian' % (len(have),
          sum(a != b for k in have for a, b in zip(strings(have[k]), strings(tx[k]['es']))), sum(len(strings(tx[k]['es'])) for k in order)))


if __name__ == '__main__':
    main()
