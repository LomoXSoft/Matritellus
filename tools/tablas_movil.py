"""Materializa las tablas de una copia de exportación, sin modificar los originales."""
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
from tempfile import TemporaryDirectory

TABLES = {'casas_calles': 'HOUSES', 'loc': 'TX', 'loc_br': 'BR',
          'loc_it': 'IT', 'loc_ja': 'JA', 'loc_pt': 'PT',
          'loc_cas': 'CAS'}
ROOT = Path(__file__).resolve().parents[1]


def split_table(text, key):
    # Keep the separate roof survey as an ordinary constant in casas_calles.gd.
    # Split on its own top-level declaration, preserving its documentation.
    if key == 'HOUSES':
        roofs = re.search(r'^(?:##[^\n]*\n)*const CUBIERTAS_REVISADAS := \{', text, re.M)
        if roofs:
            prefix, table = split_table(text[:roofs.start()], key)
            extra = text[roofs.start():]
            split_table(extra, 'CUBIERTAS_REVISADAS')
            return prefix + extra.rstrip() + '\n\n', table
    match = re.search(r'^const ' + key + r'\s*:?=\s*\{', text, re.M)
    if not match or not text.rstrip().endswith('}') or re.search(
            r'^(?:var|func|static|const|class|enum|signal|@)\b', text[match.end():], re.M):
        raise ValueError(f'La tabla {key} debe ser la última declaración.')
    return text[:match.start()], text[match.start():]


def declaration(name, values):
    count, size, checksum, _ = values
    key = TABLES[name]
    return f'''# Generated in the Android laboratory from {name}.gd.
static var {key}: Dictionary:
	get:
		if {key}.is_empty():
			var packed := FileAccess.get_file_as_bytes("res://envio/{name}.tab")
			var data := packed.decompress({size}, FileAccess.COMPRESSION_ZSTD)
			if data.size() != {size} or hash(data) != {checksum}:
				push_error("Invalid table {name}")
				return {{}}
			{key} = bytes_to_var(data)
			{key}.make_read_only()
		return {key}
'''


def _desktop_copy(game):
    """Only direct children of the private, disposable PC build directory."""
    if (game.name != 'godot' or game.parent.parent != ROOT / 'dist/_build'
            or not re.fullmatch(r'pc_[a-z0-9_]{8}', game.parent.name)):
        raise ValueError('Ubicación temporal de escritorio no válida')
    for folder in (game / 'scripts', game / 'envio'):
        if not folder.is_dir() or folder.resolve() != folder:
            raise ValueError('Carpeta temporal enlazada o ausente')
    for name in TABLES:
        path = game / 'scripts' / (name + '.gd')
        if not path.is_file() or path.resolve() != path or path.stat().st_nlink != 1:
            raise ValueError('Falta una copia independiente de ' + name)
    outputs = [game.parent / f for f in ('tablas.json', 'tablas_compile.log', 'tablas_verify.log')]
    outputs.extend(game / 'envio' / (name + '.tab') for name in TABLES)
    outputs.append(game / 'envio/tablas_pc.json')
    if any(p.exists() or p.is_symlink() for p in outputs):
        raise ValueError('El directorio temporal ya contiene tablas o registros')


def pack(game, godot, *, desktop=False):
    game = Path(game).resolve()
    exports = (ROOT / 'dist/_android/godot', ROOT / 'dist/_android_play/godot')
    env = None
    if desktop:
        _desktop_copy(game)
        env = dict(os.environ, APPDATA=str(game.parent), LOCALAPPDATA=str(game.parent))
    elif (game not in exports and not game.is_relative_to(ROOT / 'logs')) or not (game / 'envio').is_dir():
        raise ValueError('Solo se puede preparar una copia de exportación con su envío.')
    files = {name: game / 'scripts' / (name + '.gd') for name in TABLES}
    original = {k: v.read_text(encoding='utf8') for k, v in files.items()}
    parts = {k: split_table(v, TABLES[k]) for k, v in original.items()}
    lab = game.parent
    with TemporaryDirectory(dir=lab) as tmp:
        temp = Path(tmp)
        (temp / 'envio').mkdir()
        (temp / 'project.godot').write_text('config_version=5\n[application]\nconfig/name="AstraTables"\n')
        shutil.copyfile(Path(__file__).with_suffix('.gd'), temp / 'run.gd')
        for name, (_, body) in parts.items():
            (temp / (name + '.gd')).write_text('extends RefCounted\n' + body, 'utf8', newline='\n')
        for step in ('compile', 'verify'):
            log = lab / ('tablas_' + step + '.log')
            args = [str(godot), '--headless', '--path', str(temp), '--script', 'res://run.gd', '--', '--' + step]
            with log.open('w', encoding='utf8') as out:
                subprocess.run(args, stdout=out, stderr=subprocess.STDOUT, timeout=90, check=True, env=env)
            data = log.read_text(encoding='utf8', errors='replace')
            if 'ERROR:' in data or 'tables: all' not in data:
                raise RuntimeError(f'Revisar {log}')
            if step == 'compile':
                manifest = json.loads((temp / 'manifest.json').read_text('utf8'))
                if set(manifest) != set(TABLES):
                    raise ValueError('Faltan tablas')
                for name, values in manifest.items():
                    (temp / (name + '.gd')).write_text('extends RefCounted\n' + declaration(name, values),
                                                        'utf8', newline='\n')
            for name, values in manifest.items():
                if f'tables: {name} [{values[0]}, {values[1]}, {values[2]},' not in data:
                    raise RuntimeError(f'Diferencias en {name}, revisar {log}')
        for name in TABLES:
            shutil.copyfile(temp / 'envio' / (name + '.tab'), game / 'envio' / (name + '.tab'))
            files[name].write_text(parts[name][0] + declaration(name, manifest[name]), 'utf8', newline='\n')
        for name, values in manifest.items():
            values.append(hashlib.sha256(original[name].encode()).hexdigest())
        (lab / 'tablas.json').write_text(json.dumps(manifest, indent=2) + '\n', 'utf8', newline='\n')
    verify(game)


def verify(game):
    manifest = json.loads((game.parent / 'tablas.json').read_text(encoding='utf8'))
    for name, key in TABLES.items():
        src = ROOT / 'godot' / 'scripts' / (name + '.gd')
        source = src.read_text(encoding='utf8')
        head, _ = split_table(source, key)
        if hashlib.sha256(source.encode()).hexdigest() != manifest[name][4]:
            raise ValueError(f'La fuente de {name} cambió desde el empaquetado')
        actual = (game / 'scripts' / src.name).read_text(encoding='utf8')
        if actual != head + declaration(name, manifest[name][:4]):
            raise ValueError(f'Copia distinta de {name}')
        if hashlib.sha256((game / 'envio' / (name + '.tab')).read_bytes()).hexdigest() != manifest[name][3]:
            raise ValueError(f'Tabla distinta de {name}')
