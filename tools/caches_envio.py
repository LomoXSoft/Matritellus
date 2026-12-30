"""The caches that go inside a package (godot/scripts/envio.gd), made just before it is exported.

    python tools/caches_envio.py dist/_android/godot --movil     the Android copy: ground, floor masks, dry plants and houses
    python tools/caches_envio.py dist/_android/godot --movil --sitios-cache    also bake the optional place pilot
    python tools/caches_envio.py godot                           the computer's: ground and dry plants
    python tools/caches_envio.py godot --casas                   ...and its houses too (to try the houses' path on a computer)
    python tools/caches_envio.py dist/_android_lite/godot --movil --lite     Matritellus Lite's (the Compatibility renderer)

The user, 5 Dec 2026: "la instalación tanto en PC como en android es rapidísima pero la carga muy lenta. No se podrían
"instalar" más cosas y quitarlas de la carga?". A phone's first start cut the ground to the relief, grew the dry plants
and built every house before anything could be played; these come made now, in res://envio/, and the game copies them
to user:// the first time (envio.gd).

How: a new mark (envio/sello.txt) is written first; then the game is run once from that very project with `--preparar`
(the installers' run: the town built, its caches written, and away) and `--cache-envio`, so the houses are built afresh
and written to user://casas_envio.cache under the mark (lotes.gd ship_key), not over the game's own casas.cache. With
--movil the run is the phone's: the Compatibility renderer and `--mallas-movil` (packed meshes, as lotes.gd makes them on a
phone). The ground and the plants are the game's own caches in user://, which that run has just checked against the map
(or made). If anything fails, envio/ is emptied and the tool stops with an error: a package never ships an old cache.

envio/ is never in the history (.gitignore): it is made again for each package.
"""
import hashlib, json, os, pathlib, re, shutil, subprocess, sys, time
from tempfile import TemporaryDirectory

ROOT = pathlib.Path(__file__).resolve().parent.parent
GODOT = 'C:/Users/luis_/Fable/tools/godot/Godot_v4.7.2-stable_win64_console.exe'
BAKE_HOME = os.environ.get('MATRI_BAKE_APPDATA') or os.environ.get('APPDATA', '')
USER = pathlib.Path(BAKE_HOME) / 'Godot' / 'app_userdata' / 'Matritellus'
SCRIPTS = ["casas", "casas_calles", "lotes", "parts", "texturas", "tela", "map_data", "world", "matojos", "envio", "suelo_cache", "barrios"]


# The house batches contain geometry, material keys and replayable house state.
# Sites may also retain state derived from previously built places and assets.
# Keep these sets separate so editing a shop doesn't invalidate all the houses.
PC_HOUSE_SCRIPTS = (*SCRIPTS, 'aceras_lotes', 'campo', 'lectura_lotes', 'prevision_sectores', 'medianeras', 'cuadros')


def pc_house_scripts(project: pathlib.Path) -> set[str]:
    # Read the runtime list from the very copy being packaged. New facade
    # generators must invalidate the houses as soon as Lotes registers them.
    source = (project / 'scripts/lotes.gd').read_text('utf8')
    declared = re.search(r'^const CACHE_SCRIPTS := (\[.*?\])', source, re.M | re.S)
    if not declared:
        raise ValueError('Missing CACHE_SCRIPTS in lotes.gd')
    names = json.loads(declared[1])
    if not names or not all(isinstance(s, str) and re.fullmatch(r'[a-z0-9_]+', s) for s in names):
        raise ValueError('Invalid CACHE_SCRIPTS in lotes.gd')
    return set(PC_HOUSE_SCRIPTS).union(names)


def _fingerprint(project: pathlib.Path, paths) -> str:
    digest = hashlib.sha256()
    for path in sorted(paths, key=lambda p: p.relative_to(project).as_posix()):
        digest.update(path.relative_to(project).as_posix().encode('utf8') + b'\0')
        with path.open('rb') as f:
            digest.update(hashlib.file_digest(f, 'sha256').digest())
    return digest.hexdigest()


def write_pc_fingerprints(project: pathlib.Path) -> None:
    """Make reusable local cache keys for Madridejos at export time only."""
    project = pathlib.Path(project)
    dest = project / 'envio' / 'huellas_pc.txt'
    dest.unlink(missing_ok=True)
    houses = {project / 'scripts' / (s + '.gd') for s in pc_house_scripts(project)}
    houses.update(project / 'data' / n for n in ('map.json', 'aceras_suelos.json', 'aceras_esquinas_pisar.json', 'medianeras.json'))
    houses.update((project / 'assets' / 'texturas').rglob('set.json'))
    table = project / 'envio' / 'casas_calles.tab'
    if table.is_file():
        houses.add(table)
    sites = set((project / 'scripts').rglob('*.gd'))
    sites.update((project / 'data').glob('*.json'))
    sites.update(p for p in (project / 'assets').rglob('*') if p.is_file())
    # Bind this manifest to its own export. The stamp is checked at runtime
    # but is deliberately absent from both persistent keys.
    stamp = (project / 'envio' / 'sello.txt').read_text('utf8').strip()
    if not stamp or '\n' in stamp or '|' in stamp or len(stamp) > 128:
        raise ValueError('Invalid PC export stamp')
    a = _fingerprint(project, houses)
    b = _fingerprint(project, sites - houses)
    dest.write_text(f'PC1|{stamp}|{a}|{b}\n', encoding='utf8', newline='\n')


INDOOR_SCRIPTS = frozenset(name + '_dentro' for name in (
    'iglesia', 'noche', 'merkocarry', 'boyo', 'chinos', 'silo', 'maxiprecio', 'tetoqa',
    'pisacastana', 'optica', 'vivero', 'polideportivo', 'estacion', 'real_garra', 'calia', 'tinf_c22'))


def verify_indoor_bounds(rooms: pathlib.Path, log: str) -> None:
    # Godot stores the script basenames as UTF-8 keys in the rooms dictionary.
    if not rooms.is_file() or not 0 < rooms.stat().st_size < 65536:
        raise RuntimeError('missing or invalid indoor bounds')
    names = {s.decode('ascii') for s in re.findall(rb'[a-z0-9_]+_dentro', rooms.read_bytes())}
    if names != INDOOR_SCRIPTS or f'dry plants: {len(INDOOR_SCRIPTS)} indoor bounds' not in log.splitlines():
        raise RuntimeError(f'incomplete indoor bounds: missing {sorted(INDOOR_SCRIPTS - names)}, '
                           f'unexpected {sorted(names - INDOOR_SCRIPTS)}; see caches_envio log')


def expected_streets(project: pathlib.Path) -> set[str]:
    """Derive the Android manifest from the actual build_part loops."""
    scripts = project / "scripts"
    source = (scripts / "sitios_cache.gd").read_text(encoding="utf8")

    def names(text, constant):
        match = re.search(r'^const ' + re.escape(constant) + r' := (\[.*\])', text, re.M)
        if not match:
            raise ValueError(f"Missing street list {constant}")
        values = json.loads(match[1])
        if (not isinstance(values, list) or not values and constant != 'STREET_LIVE'
                or not all(isinstance(v, str) and re.fullmatch('[a-z0-9_]+', v) for v in values)
                or len(values) != len(set(values))):
            raise ValueError(f"Invalid street list {constant}")
        return values

    result = set()
    for route in names(source, 'STREETS'):
        text = (scripts / f"{route}.gd").read_text(encoding="utf8")
        loop = re.search(r'for which: String in (\w+):', text)
        if not loop or '__' in route:
            raise ValueError(f"Invalid street builder {route}")
        for part in names(text, loop[1]):
            result.add(f"_street_{route}__{part}")
    live = set(names(source, 'STREET_LIVE'))
    if not live <= result:
        raise ValueError(f"Unknown STREET_LIVE entries {sorted(live - result)}")
    return result - live


def expected_places(project: pathlib.Path, *, movil: bool = False) -> set[str]:
    """Use the allowlist embedded in the exact project being baked."""
    source = (project / "scripts" / "sitios_cache.gd").read_text(encoding="utf8")
    groups = ['PLACES']
    if movil:
        groups.extend(['PC_PLACES', 'PC_EXTERIORS', 'MOBILE_ONLY'])
    result = set()
    for group in groups:
        match = re.search(r"^const " + group + r" := \{(.*?)^\}", source, re.M | re.S)
        if not match:
            raise ValueError(f"Missing {group} in sitios_cache.gd")
        names = re.findall(r'"(_build_[a-z0-9_]+)"\s*:', match[1])
        if not names or len(names) != len(set(names)) or result.intersection(names):
            raise ValueError(f"Invalid place list in {group}")
        result.update(names)
    if movil:
        result.update(expected_streets(project))
    return result


def make(project: pathlib.Path, movil: bool, casas: bool = False, lite: bool = False, sitios: bool = False,
         interiores: bool = False) -> None:
    if movil or os.environ.get('MATRI_BAKE_APPDATA'):
        _make(project, movil, casas, lite, sitios, interiores, BAKE_HOME, USER)
        return
    # PC exports must never borrow a player's graphics, warm-up key or files.
    # Keep temporary data outside res:// so it cannot enter the exported pack.
    with TemporaryDirectory(prefix='pc_bake_', dir=project.resolve().parent) as profile:
        user = pathlib.Path(profile) / 'Godot' / 'app_userdata' / 'Matritellus'
        _make(project, movil, casas, lite, sitios, interiores, profile, user)


def _make(project, movil, casas, lite, sitios, interiores, profile, user):
    casas = casas or movil
    if sitios and not casas:
        raise ValueError('the place pilot depends on the house package key, add --movil or --casas')
    project = project.resolve()
    out = project / 'envio'
    if out.exists():
        shutil.rmtree(out)
    out.mkdir()
    h = hashlib.md5()
    for s in SCRIPTS:
        h.update((project / 'scripts' / (s + '.gd')).read_bytes())
    if sitios:
        for path in sorted((project / 'scripts').glob('*.gd')):
            h.update(path.name.encode('utf8'))
            h.update(path.read_bytes())
    h.update((project / 'data' / 'map.json').read_bytes())
    kind = 'lite' if lite else 'movil' if movil else 'pc'
    sello = '%s-%s-%s' % (time.strftime('%Y%m%d%H%M%S'), kind, h.hexdigest()[:12])
    (out / 'sello.txt').write_text(sello + '\n', encoding='utf8', newline='\n')
    made = user / 'casas_envio.cache'
    if made.exists():
        made.unlink()
    args = [GODOT, '--path', str(project), '--resolution', '1280x720']
    # sitios_cache.gd keys shipped places by rendering method.
    if movil or lite:
        args += ['--rendering-method', 'gl_compatibility']
    args += ['--', '--preparar', '--timing', '--hornear-suelo'] + (['--cache-envio'] if casas else []) + (['--mallas-movil'] if movil else [])
    if not movil and not lite:
        args.append('--solo-horneado-pc')
        if casas:
            args.append('--aceras-cache')
    if sitios:
        args.append('--sitios-cache')
    if interiores:
        args.append('--hornear-interiores')
    t0 = time.time()
    try:
        r = subprocess.run(args, cwd=str(project), capture_output=True, text=True, encoding='utf8', errors='replace',
                           env=dict(os.environ, APPDATA=profile), timeout=900)
        log = r.stdout + r.stderr
        code = r.returncode
    except subprocess.TimeoutExpired:
        log, code = 'timed out', -1
    (ROOT / 'logs').mkdir(exist_ok=True)
    (ROOT / 'logs' / ('caches_envio_%s.log' % kind)).write_text(log, encoding='utf8')
    said = [l for l in log.splitlines() if l.startswith('preparar:')]
    try:
        if code != 0 or not said or 'broken' in said[-1] or (casas and 'written' not in said[-1]):
            raise RuntimeError('the run failed (%s, exit %s): see logs/caches_envio_*.log' % (said[-1] if said else 'no preparar line', code))
        floor = user / 'suelo_envio.cache'
        if not floor.is_file() or 'floor cache: packed ' not in log:
            raise RuntimeError('missing or invalid floor cache')
        shutil.move(str(floor), str(out / 'suelo.cache'))
        if interiores:
            rooms = user / 'interiores_envio.rect'
            verify_indoor_bounds(rooms, log)
            shutil.move(str(rooms), str(out / 'interiores.rect'))
            for key, width, height in (('tomasa', 256, 316), ('pili', 120, 148)):
                portrait = user / (key + '_envio.foto')
                if not portrait.is_file() or f'prebuilt portrait: {key} {portrait.stat().st_size} bytes' not in log:
                    raise RuntimeError(f'missing portrait {key}')
                png = portrait.read_bytes()
                if not (32 <= len(png) <= 524288 and png.startswith(bytes.fromhex('89504e470d0a1a0a'))
                        and png[16:24] == width.to_bytes(4, 'big') + height.to_bytes(4, 'big')):
                    raise RuntimeError(f'invalid portrait dimensions or format for {key}')
                shutil.move(str(portrait), str(out / (key + '.foto')))
        # remember() records the keys actually requested while building the
        # town. A first installation can request them early like a reopening.
        if movil:
            textures = user / 'texturas_arranque.txt'
            if textures.is_file():
                keys = [k for k in textures.read_text(encoding='utf8').splitlines()
                        if re.fullmatch(r'[\w-]+/[\w-]+', k)
                        and (project / 'assets' / 'texturas' / (k + '.jpg')).is_file()]
                if keys:
                    (out / 'texturas.txt').write_text('\n'.join(sorted(set(keys))) + '\n',
                                                       encoding='utf8', newline='\n')
        if sitios:
            places = re.findall(r'^sitios-envio: (_(?:build|street)_[a-z0-9_]+) written\b', log, flags=re.M)
            if set(places) != expected_places(project, movil=movil) or len(places) != len(set(places)):
                raise RuntimeError('incomplete place pilot, see logs/caches_envio_*.log')
            directory = out / 'sitios'
            directory.mkdir()
            for name in places:
                src = user / 'sitios_envio' / (name + '.cache')
                if not src.is_file() or src.stat().st_size < 32:
                    raise RuntimeError('missing or empty place: ' + name)
                shutil.copyfile(src, directory / src.name)
        for name in ('ground.cache', 'matojos.cache'):
            if not (user / name).exists():
                raise RuntimeError('no %s in %s' % (name, user))
            shutil.copy2(user / name, out / name)
        if casas:
            if not made.exists():
                raise RuntimeError('no casas_envio.cache was written')
            shutil.move(str(made), str(out / 'casas.cache'))
        if not movil and not lite:
            write_pc_fingerprints(project)
    except Exception:
        shutil.rmtree(out, ignore_errors=True)
        raise
    if made.exists():
        made.unlink()
    sizes = ', '.join('%s %.1f MB' % (p.name, p.stat().st_size / 1048576) for p in sorted(out.iterdir()) if p.suffix == '.cache')
    print('caches_envio: %s in %.0f s: %s (mark %s)' % (out, time.time() - t0, sizes, sello))


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    make(pathlib.Path(sys.argv[1]), '--movil' in sys.argv[2:], '--casas' in sys.argv[2:], '--lite' in sys.argv[2:],
         sitios='--sitios-cache' in sys.argv[2:])
