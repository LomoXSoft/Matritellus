"""Merge French JSON batches or check the complete catalogue with --check.

    python tools/fr_merge.py --check
    python tools/fr_merge.py batch.json
"""
import argparse
import json
import re
from pathlib import Path

from cas_merge import LOC, PAIR, TOKS, literal, strings

FR = LOC.with_name('loc_fr.gd')
FMT = re.compile(r'%(?:[+0]?\d*)?(?:\.\d+)?[sdfi%]')
BUTTON = re.compile(r'<[a-zA-Z_0-9-]+>')
SPEAKER = re.compile(r'\[\[[^\[\]|]*\|[^\[\]|]*\]\]')
TURN = re.compile(r'^(?:[a-z_]+/|[A-Z]\|)')


def problems(key, value, es, en):
    if type(value) is not type(en):
        yield f'{key}: expected {type(en).__name__}'
    elif isinstance(value, list):
        if len(value) != len(en):
            yield f'{key}: expected {len(en)} entries, got {len(value)}'
        for i, (line, a, b) in enumerate(zip(value, es, en)):
            yield from problems(f'{key}[{i}]', line, a, b)
    else:
        # Tennis and the olive harvest read the speaker ID from the translated line.
        if TURN.findall(value) != TURN.findall(es):
            yield f'{key}: expected speaker prefix {TURN.findall(es)}'
        if FMT.findall(en) != FMT.findall(value):
            yield f'{key}: format {FMT.findall(value)} instead of {FMT.findall(en)}'
        for token in (BUTTON, TOKS):
            if sorted(token.findall(value)) != sorted(token.findall(en)):
                yield f'{key}: tokens {token.findall(value)} instead of {token.findall(en)}'
        for label, token in [('player', PAIR), ('speaker', SPEAKER)]:
            if len(token.findall(value)) != len(token.findall(es)):
                yield f'{key}: missing or extra {label} variants'
        for mark in ('*', '#', '~~', '((', '))'):
            if value.count(mark) != es.count(mark):
                yield f'{key}: missing or extra {mark}'
        # The first field is the Manchego expression to guess, including its punctuation.
        if key.startswith('ro_q_') and key.endswith('[0]'):
            if value != es:
                yield f'{key}: keep the original Manchego expression'
        elif (en.strip() and not value.strip()) or re.search(r'[¡¿]|\bX\d+\b|&(?:lt|gt|apos);', value):
            yield f'{key}: check {value!r}'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('batches', type=Path, nargs='*')
    parser.add_argument('--check', '--dry', action='store_true')
    args = parser.parse_args()
    tx = literal(LOC.read_text(encoding='utf-8'), 'const TX := ')
    data = literal(FR.read_text(encoding='utf-8'), 'const FR := ') if FR.exists() else {}
    for path in args.batches:
        data.update(json.loads(path.read_text(encoding='utf-8-sig')))
    errors = [f'{k}: missing or unknown key' for k in sorted(tx.keys() ^ data.keys())]
    for k, entry in tx.items():
        if k in data:
            errors.extend(problems(k, data[k], entry['es'], entry['en']))
    if errors:
        raise SystemExit('\n'.join(errors))
    if args.batches and not args.check:
        lines = ['## French with voices from Berry. See guion/french_style.md and tools/fr_merge.py.',
                 'extends RefCounted', '', 'const FR := {']
        for key in tx:
            lines.append(f'\t{json.dumps(key)}: {json.dumps(data[key], ensure_ascii=False)},')
        lines.append('}')
        FR.write_bytes(('\r\n'.join(lines) + '\r\n').encode())
    print(f'French OK: {len(data)} keys, {sum(len(strings(v)) for v in data.values())} lines')


if __name__ == '__main__':
    main()
