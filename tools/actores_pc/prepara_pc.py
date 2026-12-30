"""Transformación deliberadamente limitada a copias temporales de Windows y Linux."""
from contextlib import contextmanager
from pathlib import Path
from tempfile import TemporaryDirectory
import hashlib
import os
import re
import shutil

if __package__:
    from . import tablas_pc
else:
    import tablas_pc

HERE = Path(__file__).resolve().parent
GAME = 'scripts/game.gd'
PACK = 'scripts/actores_pc.gd'
BOOT = 'scripts/carga_actores_pc.gd'
TRIP = 'scripts/pueblo.gd'
PC = ('Windows Desktop', 'Linux')
ROW = re.compile(r'^const (\w+) :?= preload\("res://(scripts/\w+\.gd)"\)$')
LOADER = 'scripts/guiones_carga.gd'
GROUPS = {'scripts/guiones_vecinos.gd': (GAME, '_actor_code'),
          'scripts/guiones_lugares.gd': ('scripts/world.gd', '_place_code')}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def catalog(source):
    rows = {}
    seen = set()
    for line in source.splitlines():
        line = line.partition('#')[0].rstrip()
        if line in ('', 'extends RefCounted'):
            continue
        row = ROW.fullmatch(line)
        require(row and row[1] not in rows and row[2] not in seen, 'Invalid actor declaration: ' + line)
        rows[row[1]] = row[2]
        seen.add(row[2])
    require(rows, 'Empty catalog')
    return rows


def reachable(sources, roots):
    pending, scripts, media = set(roots), set(), set()
    pattern = re.compile(r"""(?:\bpreload\s*\(\s*|^\s*extends\s+)["']res://([^"']+)["']""")
    while pending:
        f = pending.pop()
        if f in scripts:
            continue
        require(f in sources, 'Missing script '+f)
        scripts.add(f)
        for line in sources[f].splitlines():
            for path in pattern.findall(line.partition('#')[0]):
                if path.endswith('.gd'):
                    pending.add(path)
                else:
                    media.add(path)
    return scripts, media


def plan(sources):
    """The game already loads both catalogs on desktop. Validate without rewriting it."""
    require(not sources.keys() & {PACK, BOOT}, 'Unexpected PC-only scripts in checkout')
    require({GAME, TRIP, LOADER, 'scripts/world.gd', *GROUPS} <= sources.keys(),
            'Missing shared catalog or loader')
    for path, (owner, field) in GROUPS.items():
        rows = catalog(sources[path])
        code = sources[owner]
        hook = f'var {field} = preload("res://{LOADER}").new("res://{path}")'
        require(hook in code and field+'.begin()' in code and field+'.finish()' in code,
                'Review shared loader in '+owner)
        uses = set(re.findall(re.escape(field+'.scripts().')+r'(\w+)', code))
        require(uses == rows.keys(), 'Review catalog references: '+str(sorted(uses ^ rows.keys())))
    main, retained = reachable(sources, [GAME])
    later, media = reachable(sources, GROUPS)
    require(not main.intersection(GROUPS), 'Catalog already preloaded')
    require(not (media - retained), 'Retain on the main thread: '+str(sorted(media - retained)))
    for path in later - main:
        require(not re.search(r'^(?:static func _static_init|static var .*?(?:\bload\(|\.new\())',
                              sources[path], re.M), 'Review worker initialization of '+path)
    require(TRIP in main and re.search(r'^static func actors\(', sources[TRIP], re.M), 'Review travel API')
    return {}


def shared_scripts():
    paths = {GAME, TRIP, 'scripts/world.gd', LOADER, *GROUPS}
    for path in GROUPS:
        paths.update(catalog((HERE.parents[1]/'godot'/path).read_text('utf8')).values())
    return paths


def validate_preset(cfg, preset):
    require(preset in PC, 'Desktop only')
    blocks = re.split(r'^\[preset\.\d+\]$', cfg, flags=re.M)
    block, = [b for b in blocks if f'\nname="{preset}"\n' in b]
    for line in [f'platform="{preset}"','custom_features="precarga_pc"',
                 'export_filter="all_resources"', 'script_export_mode=2']:
        require(line in block.splitlines(), 'Review PC preset: '+line)


def verify_records(records):
    """Consume the existing verifica_rc.index result for a desktop PCK."""
    needed = ['inicio_pc.tscn.remap', 'main.tscn.remap', 'envio/huellas_pc.txt', 'envio/ground.cache']
    for path in shared_scripts():
        needed.extend((path+'c', path+'.remap'))
    for path in needed:
        require(records.get(path, (0,))[0] > 0, 'Missing or empty PC entry '+path)
    require(not any(k.startswith(('scripts/actores_pc_lab.', 'scripts/edificios_pc_lab.'))
                    for k in records), 'Laboratory script exported')


def verify_seed(records, seed):
    """The installer seed must be the same ground as the exported game, also on --keep."""
    with Path(seed).open('rb') as f:
        digest = hashlib.file_digest(f, 'md5').digest()
    require(records.get('envio/ground.cache') == (Path(seed).stat().st_size, digest), 'Stale ground seed')


def snapshot(root):
    """Copy import products, never editor state, exports, user files, or external radio."""
    names = ('assets', 'scripts', 'data', '.godot/imported', '.godot/.gdignore',
             '.godot/global_script_class_cache.cfg', '.godot/uid_cache.bin')
    result = {}
    def add(path):
        st = path.lstat()
        require(not path.is_symlink() and not getattr(st, 'st_file_attributes', 0) & 1024,
                'Unexpected link in project: '+str(path))
        if path.is_dir():
            for child in path.iterdir():
                add(child)
        else:
            require(path.is_file(), 'Unexpected source: '+str(path))
            result[path.relative_to(root)] = (st.st_size, st.st_mtime_ns)
    for name in names:
        add(root/name)
    for f in root.iterdir():
        if f.is_file() and not f.name.startswith('.'):
            add(f)
    return result


@contextmanager
def project_copy(root, preset, scratch, *, cancelled=lambda:False, reserve=2*1024**3):
    """Yield a private, disposable project. Bake first, export and retain its seed within this context."""
    root, scratch = Path(root).resolve(), Path(scratch).resolve()
    require(root.name == 'godot' and not scratch.is_relative_to(root), 'Separate PC workspace required')
    require(not os.environ.get('MATRI_BAKE_APPDATA'), 'Desktop bake requires an isolated profile')
    validate_preset((root/'export_presets.cfg').read_text('utf8'), preset)
    def check():
        if cancelled():
            raise InterruptedError('Cancelled desktop copy')
    check()
    require((root/'.godot').resolve() == root/'.godot', 'Linked import directory')
    files = snapshot(root)
    scratch.mkdir(parents=True, exist_ok=True)
    require(shutil.disk_usage(scratch).free >= reserve+sum(n for n,_ in files.values()), 'Insufficient space')
    with TemporaryDirectory(prefix='pc_', dir=scratch) as home:
        project = Path(home)/'godot'
        for rel in files:
            check()
            dest = project/rel
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(root/rel, dest)
        require(snapshot(root)==files, 'Checkout changed while copying')
        sources = {r.as_posix():(project/r).read_text('utf8') for r in files if r.suffix == '.gd'}
        generated = plan(sources)
        for rel,data in generated.items():
            (project/rel).write_text(data,'utf8',newline='\n')
        check()
        yield project
        check()
        for rel,data in generated.items():
            require((project/rel).read_text('utf8') == data, 'Edited while exporting: '+rel)


def seed_path(folder, preset):
    require(preset in PC, 'Desktop only')
    return Path(folder) / ('ground.cache' if preset == 'Linux' else '_userdata/ground.cache')


def verify_export(folder, preset, *, index=None, expected=None, houses=None):
    if index is None:
        from verifica_rc import index
    positions = {}
    with (Path(folder)/'Matritellus.pck').open('rb') as stream:
        records = index(stream, desktop_offsets=positions)
        tablas_pc.verify_pck(stream, records, positions, expected)
    if houses is not None:
        require((tablas_pc.HOUSES in records) == houses, 'Unexpected PC house seed selection')
    verify_records(records)
    verify_seed(records, seed_path(folder, preset))
    return records


def export_pc(root, folder, preset, engine, run, *, houses=False):
    """Use one snapshot for the bake, the executable and the installer seed."""
    import caches_envio
    root, folder = Path(root), Path(folder)
    seed = seed_path(folder, preset)
    linux = preset == 'Linux'
    option = '--export-release' if linux else '--export-pack'
    target = folder / ('Matritellus.x86_64' if linux else 'Matritellus.pck')
    with project_copy(root/'godot', preset, root/'dist/_build') as project:
        caches_envio.make(project, False, casas=houses, sitios=houses, interiores=True)
        expected = tablas_pc.prepare(project, engine, caches_envio)
        log = run([engine, '--headless', '--path', str(project), option, preset, str(target)])
        if 'ERROR:' in log:
            raise RuntimeError(log[-3000:])
        seed.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(project/'envio/ground.cache', seed)
        tablas_pc.verify_copy(project, expected)
        verify_export(folder, preset, expected=expected, houses=houses)
