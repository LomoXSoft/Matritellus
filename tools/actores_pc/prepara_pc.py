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
ROW = re.compile(r'^const (\w+) = preload\("res://(scripts/\w+\.gd)"\)$')
STAGES = {'_setup_places_and_actors', '_boot_rest'}
WAIT = '''			var actor_start := Time.get_ticks_usec()
			while _actor_job.waiting():
				await _board_frame()
				if not is_inside_tree() or is_queued_for_deletion():
					return
			if not _actor_job.finish(MapData.town != "", EXPECTED):
				push_error("Missing or invalid actor scripts")
				get_tree().quit(4)
				return
			if OS.get_cmdline_user_args().has("--timing"):
				print("boot: actors wait_us ", Time.get_ticks_usec() - actor_start)
'''


def require(ok, message):
    if not ok:
        raise ValueError(message)


def catalog(source):
    rows = {}
    seen = set()
    for line in source.splitlines():
        if line.startswith('#') or line in ('', 'extends RefCounted'):
            continue
        row = ROW.fullmatch(line)
        require(row and row[1] not in rows and row[2] not in seen, 'Invalid actor declaration: ' + line)
        rows[row[1]] = row[2]
        seen.add(row[2])
    require(rows, 'Empty catalog')
    return rows


def replace_once(text, old, new):
    require(text.count(old) == 1, 'Expected one hook: ' + old)
    return text.replace(old, new)


def transform(src, rows):
    """Only move reviewed constructors. Any new code stays in Game until reviewed."""
    require('_actor_job' not in src and PACK not in src, 'Game already transformed')
    lines = src.splitlines(keepends=True)
    scope = ''
    contexts = []
    for line in lines:
        if line.startswith(('func ', 'static func ')):
            scope = line.split('func ')[1].split('(')[0]
        elif line.strip() and not line.startswith(('\t', '#')):
            scope = ''
        contexts.append(scope)
    for name, path in rows.items():
        literal = f'preload("res://{path}")'
        direct = name.startswith('Direct_')
        if not direct:
            decl = f'const {name} = {literal}'
            indices = [i for i, line in enumerate(lines) if line.partition('#')[0].rstrip() == decl]
            require(len(indices) == 1, 'Review declaration of '+name)
            lines[indices[0]] = '\n'
        token = literal if direct else name
        pattern = re.compile(r'(?<!\w)' + re.escape(token) + r'(?!\w)')
        matches = [i for i, line in enumerate(lines) if pattern.search(line.partition('#')[0])]
        require(len(matches) == 1, 'Review references to ' + name)
        i = matches[0]
        require(contexts[i] in STAGES and re.fullmatch(
            r'\s*(?:var )?\w+ = ' + re.escape(token) + r'\.new\((?:self)?\)\s*',
            lines[i].partition('#')[0]), 'Review constructor of ' + name)
        lines[i] = replace_once(lines[i], token+'.new(', '_actor_job.scripts.'+name+'.new(')
    text = ''.join(lines)
    text = replace_once(text, 'await preload("res://scripts/pueblo.gd").actors(self)',
                        'await _actor_job.town.actors(self)')
    hook = 'func _exit_tree() -> void:\n'
    text = replace_once(text, hook, f'var _actor_job = preload("res://{BOOT}").new()\n\n'+hook+'\t_actor_job.close()\n')
    hook = '\tvar done_n := 0\n'
    text = replace_once(text, hook, '\t_actor_job.start(not OS.get_cmdline_user_args().has("--sin-paralelo-actores"))\n'+hook)
    hook = '\t\tif _win_step == "actors":\n'
    text = replace_once(text, hook, hook+WAIT.replace("EXPECTED", str(len(rows))))
    require(text.index('_actor_job.start(') < text.index('for st in steps_todo:') < text.index(hook) <
            text.index('while (await st[1].call())'), 'Actor barrier moved')
    return text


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
    """Pure transformation and dependency checks, also usable on a laboratory snapshot."""
    require(not sources.keys() & {PACK, BOOT}, 'Unexpected PC-only scripts in checkout')
    generated = {p: (HERE/Path(p).name).read_text('utf8') for p in (PACK, BOOT)}
    rows = catalog(generated[PACK])
    external = re.compile(r"""(?:\.\s*|["'])(?:""" + '|'.join(n for n in rows if not n.startswith('Direct_')) + r')\b')
    for path, data in sources.items():
        if path != GAME:
            require(not external.search(data), 'Review external reference in '+path)
    generated[GAME] = transform(sources[GAME], rows)
    files = sources | generated
    main, retained = reachable(files, [GAME])
    later, media = reachable(files, [PACK])
    require(not (media - retained), 'Retain on the main thread: '+str(sorted(media - retained)))
    for path in later - main:
        require(not re.search(r'^(?:static func _static_init|static var .*?(?:\bload\(|\.new\())',
                              files[path], re.M), 'Review worker initialization of '+path)
    trip, _ = reachable(files, [TRIP])
    require(re.search(r'^static func actors\(', files[TRIP], re.M), 'Review travel API')
    require(TRIP not in main | later, 'Unexpected early travel dependency')
    original, _ = reachable(sources, [GAME])
    require(original == (main | later | trip) - {PACK, BOOT}, 'Dependency graph differs')
    return generated


def validate_preset(cfg, preset):
    require(preset in PC, 'Desktop only')
    blocks = re.split(r'^\[preset\.\d+\]$', cfg, flags=re.M)
    block, = [b for b in blocks if f'\nname="{preset}"\n' in b]
    for line in [f'platform="{preset}"','custom_features="precarga_pc"',
                 'export_filter="all_resources"', 'script_export_mode=2']:
        require(line in block.splitlines(), 'Review PC preset: '+line)


def verify_records(records):
    """Consume the existing verifica_rc.index result for a desktop PCK."""
    rows = catalog((HERE/Path(PACK).name).read_text('utf8'))
    needed = ['inicio_pc.tscn.remap', 'main.tscn.remap', 'envio/huellas_pc.txt', 'envio/ground.cache']
    for path in [GAME, BOOT, PACK, TRIP, *rows.values()]:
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
