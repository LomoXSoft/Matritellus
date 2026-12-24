"""Prepare and verify the six PC tables. Retain the receipt in the exported PCK."""
import hashlib
import json
from pathlib import Path
import re
import struct

if __package__ == 'tools.actores_pc':
    from tools import tablas_movil as tables
    from tools.caches_envio import expected_places
else:
    import tablas_movil as tables
    from caches_envio import expected_places

RECEIPT = 'envio/tablas_pc.json'
STAMP = 'envio/sello.txt'
KEYS = 'envio/huellas_pc.txt'
HOUSES = 'envio/casas.cache'
SITES = 'envio/sitios/'
SITE_MAX = 32 * 1024 * 1024


def require(ok, message):
    if not ok:
        raise ValueError(message)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def validate_rows(rows):
    require(isinstance(rows, dict) and rows.keys() == tables.TABLES.keys(), 'Incomplete PC tables')
    for name, row in rows.items():
        require(isinstance(row, list) and len(row) == 5 and all(type(n) is int for n in row[:3])
                and min(row[:2]) > 0 and 0 <= row[2] <= 0xffffffff
                and all(isinstance(s, str) and re.fullmatch('[0-9a-f]{64}', s) for s in row[3:]),
                'Invalid PC table manifest: '+name)


def house_sha(project):
    path = project / HOUSES
    if not path.exists():
        return None
    with path.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()


def verify_houses(stream, records, positions, stamp):
    """Check the optional seed, including on --keep, without loading the archive into RAM."""
    if HOUSES not in records:
        return None, None
    offset = positions[HOUSES]
    total = records[HOUSES][0]
    require(total >= 96, 'Truncated PC house cache')
    stream.seek(8)
    engine = '%d.%d.%d-stable (official)' % struct.unpack('<3I', stream.read(12))
    cfg = (tables.ROOT / 'godot/project.godot').read_text('utf8')
    version = re.search(r'^config/version="([^"]+)"$', cfg, re.M)
    require(version, 'Missing PC version')
    # FileAccess.store_var({"key": ship_key()}). Only decode this bounded string.
    stream.seek(offset)
    header = stream.read(32)
    require(len(header) == 32, 'Truncated PC house header')
    n, kind, count, string, length, label, value, size = struct.unpack('<5I4s2I', header)
    require((kind, count, string, length, label, value) == (27, 1, 4, 3, b'key\0', 4)
            and 0 < size < 65536 and n == 28 + ((size + 3) & ~3) and n + 4 < total - 12,
            'Invalid PC house header')
    raw_key = stream.read(size)
    key = raw_key.decode('utf8').split('|', 11)
    require(len(key) == 12 and key[:11] == ['MATRITELLUS-CASAS-2', 'envio', stamp.decode().strip(),
            version[1], engine, 'forward_plus', records['data/map.json'][1].hex(),
            '128.0', '512.0', 'packed', 'yeso128'] and key[11].startswith('{'), 'Incompatible PC house key')
    stream.seek(offset + total - 8)
    end, = struct.unpack('<Q', stream.read(8))
    require(n + 4 < end < total - 12, 'Invalid PC house index offset')
    stream.seek(offset + end)
    index_size, = struct.unpack('<I', stream.read(4))
    require(index_size >= 48 and end + 4 + index_size + 8 == total, 'Truncated PC house index')
    # _write_index stores the format mark first. Avoid unpickling arbitrary game data.
    kind, count = struct.unpack('<II', stream.read(8))
    mark = struct.pack('<2I4s2I20s', 4, 4, b'mark', 4, 19, b'MATRITELLUS-CASAS-2')
    require(kind == 27 and count >= 4 and stream.read(len(mark)) == mark, 'Invalid PC house index')
    with (tables.ROOT / 'godot/data/map.json').open('rb') as current:
        require(hashlib.file_digest(current, 'md5').hexdigest() == key[6], 'Stale PC map')
    fingerprint = hashlib.sha256()
    for path in ('data/map.json', HOUSES):
        stream.seek(positions[path])
        remaining, md5 = records[path]
        checksum = hashlib.md5()
        while remaining:
            block = stream.read(min(remaining, 256 * 1024))
            require(block, 'Truncated PCK entry '+path)
            checksum.update(block)
            if path == HOUSES:
                fingerprint.update(block)
            remaining -= len(block)
        require(checksum.digest() == md5, 'PCK data mismatch: '+path)
    return fingerprint.hexdigest(), raw_key


def site_paths(project, houses):
    if houses is None:
        return set()
    return {SITES + name + '.cache' for name in expected_places(project)}


def look_stamp():
    """aspecto.gd::stamp() as shipped: every part of the look that is on by default."""
    text = (tables.ROOT / 'godot/scripts/aspecto.gd').read_text('utf8')
    found = re.search(r'^\t\t_on = (\{"[^}]+\})$', text, re.M)
    require(found, 'Missing look stamp')
    return ','.join(k for k, on in json.loads(found[1]).items() if on).encode()


def verify_sites(records, read, house_key):
    """Validate the v3 package keys and envelope without deserializing game objects."""
    names = {p for p in records if p.casefold().startswith(SITES)}
    require(names == site_paths(tables.ROOT / 'godot', house_key), 'Obsolete PC receipt or wrong site set')
    if not names:
        return {}
    # sitios_cache.gd::ship_key includes the actual renderer, four empty BUILD_FLAGS and the look.
    key = hashlib.md5(b'3|' + house_key + b'|forward_plus|||||' + look_stamp()).hexdigest()

    def string(value):
        data = value.encode('utf8')
        return struct.pack('<II', 4, len(data)) + data + bytes(-len(data) % 4)

    prefix = struct.pack('<II', 27, 7) + string('v') + struct.pack('<II', 2, 3) + string('key') + string(key) + string('step')
    sites = {}
    for path in sorted(names):
        require(32 <= records[path][0] <= SITE_MAX, 'Invalid PC site size: '+path)
        raw = read(path)
        start = prefix + string(Path(path).stem) + string('build_us')
        n, = struct.unpack_from('<I', raw)
        require(raw.startswith(start, 4) and len(start) + 32 <= n <= 65536 and n + 12 <= len(raw),
                'Incompatible PC site: '+path)
        size, = struct.unpack_from('<I', raw, n + 4)
        require(size == len(raw) - n - 8 and raw[n+8:n+12] == b'\x28\xb5\x2f\xfd',
                'Damaged PC site: '+path)
        sites[path] = sha(raw)
    return sites


def receipt(rows, stamp, keys, houses=None, sites=None):
    validate_rows(rows)
    parts = keys.strip().split(b'|')
    require(len(parts) == 4 and parts[0] == b'PC1' and stamp.strip() and parts[1] == stamp.strip()
            and all(re.fullmatch(b'[0-9a-f]{64}', v) for v in parts[2:]), 'Invalid PC fingerprints')
    readers = {}
    for name, values in rows.items():
        source = (tables.ROOT/'godot/scripts'/(name+'.gd')).read_text('utf8')
        require(sha(source.encode()) == values[4], 'Stale PC source: '+name)
        head, _ = tables.split_table(source, tables.TABLES[name])
        readers[name] = sha((head+tables.declaration(name, values[:4])).encode())
    data = dict(format=1, tables=rows, readers=readers, stamp=sha(stamp), fingerprints=sha(keys))
    require(bool(sites) == (houses is not None), 'Incomplete PC geometry receipt')
    if houses is not None:
        data['houses'] = houses
        data['sites'] = sites
    return (json.dumps(data, sort_keys=True, separators=(',',':'))+'\n').encode()


def copy_receipt(project, rows):
    houses = house_sha(project)
    folder = project / SITES
    names = {p.relative_to(project).as_posix() for p in folder.iterdir()} if folder.exists() else set()
    require(names == site_paths(project, houses), 'Wrong PC bake site set')
    sites = {}
    for name in names:
        path = project / name
        require(path.is_file() and path.resolve() == path and 32 <= path.stat().st_size <= SITE_MAX,
                'Invalid PC site: '+name)
        sites[name] = sha(path.read_bytes())
    return receipt(rows, (project/STAMP).read_bytes(), (project/KEYS).read_bytes(), houses, sites)


def prepare(project, engine, caches):
    """Call after caches.make, which replaces envio. Refresh the final keys here."""
    tables.pack(project, engine, desktop=True)
    rows = json.loads((project.parent/'tablas.json').read_text('utf8'))
    validate_rows(rows)
    caches.write_pc_fingerprints(project)
    result = copy_receipt(project, rows)
    (project/RECEIPT).write_bytes(result)
    return result


def verify_copy(project, expected):
    tables.verify(project)
    require((project/RECEIPT).read_bytes() == expected, 'Changed PC receipt')
    rows = json.loads((project.parent/'tablas.json').read_text('utf8'))
    require(copy_receipt(project, rows) == expected, 'Changed PC fingerprint, sites or tables')


def verify_pck(stream, records, positions, expected=None):
    """Check PCK bytes against its index, the baked receipt and the current checkout."""
    def read(name):
        require(name in positions and name in records, 'Missing desktop file '+name)
        length, digest = records[name]
        require(length > 0, 'Empty desktop file '+name)
        stream.seek(positions[name])
        raw = stream.read(length)
        require(len(raw) == length and hashlib.md5(raw).digest() == digest, 'PCK data mismatch: '+name)
        return raw

    names = {f'envio/{name}.tab' for name in tables.TABLES}
    require({k for k in records if k.casefold().startswith('envio/') and k.casefold().endswith('.tab')} == names,
            'Incorrect PC table set')
    actual = read(RECEIPT)
    require(expected is None or expected == actual, 'Wrong export receipt')
    data = json.loads(actual)
    require(isinstance(data, dict) and 'tables' in data, 'Missing PC receipt data')
    rows = data['tables']
    stamp = read(STAMP)
    houses, key = verify_houses(stream, records, positions, stamp)
    sites = verify_sites(records, read, key)
    require(receipt(rows, stamp, read(KEYS), houses, sites) == actual, 'Obsolete PC receipt')
    for name, row in rows.items():
        raw = read(f'envio/{name}.tab')
        require(sha(raw) == row[3], 'Stale PCK table: '+name)
        code = f'scripts/{name}.gdc'
        require(read(code).startswith(b'GDSC'), 'Invalid compiled script '+code)
        target = f'path="res://{code}"'.encode()
        require(target in read(f'scripts/{name}.gd.remap').splitlines(), 'Wrong remap: '+name)


def match_payload(stream, loose):
    """Catch a stale Windows ZIP or Linux TAR alongside a fresh loose export."""
    require(stream is not None, 'Missing packaged file')
    with stream, Path(loose).open('rb') as current:
        while chunk := current.read(1024*1024):
            require(stream.read(len(chunk)) == chunk, 'Stale package: '+str(loose))
        require(not stream.read(1), 'Trailing data in package: '+str(loose))
