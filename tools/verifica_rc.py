"""Verify the shipped Godot 4.7.2 game and both mobile profiles after building."""
from pathlib import Path
import hashlib
import struct
import sys
import tarfile
import zipfile

import android_copia
import caches_envio
import tablas_movil

DIST = android_copia.ROOT / 'dist'
SCRIPTS = ('game agenda almanaque barrudo carga_pared diario diario_textos ficha_vecindad '
           'inventario libreta mostrador plano_turistico probador tablon testamento npc mercao '
           'fondo_panoramico preferencias partidas menu touch settings intro '
           'olivas recuerdos luces_navidad cabalgata roscon_reyes garaje_casa copa_mototruca '
           'caza_perdiz amistad corrillos gachitas brofost primo medianeras luces_real '
           'noche_autos recuerdo_taxi z15_oro bici_ana mobileta_loli turnos_loli turnos_moda '
           'gaseosas gaseosas_body descanso_reparto boyo boyo_dentro catalogo_boyo '
           'cine_amarguillo vista_alegre villacanas_motor entradas_norte don_pedro '
           'atajo_gallinero arroyuelo_oliva calles_recuperadas cierres_segunda cipreses_aspas '
           'esquinas_cerradas esquinas_pendientes fachadas_segunda portal_parto solares_bordes '
           'tapias_repaso travesia_rollo').split()
IMAGES = 'agenda almanaque diario ficha libreta morral mostrador plano probador tablon testamento'.split()
CHRISTMAS = ('aguinaldo banda banda_cabalgata banda_faroles desfile_copos desfile_estrella '
             'desfile_mantecaos desfile_nevada desfile_parchis desfile_regalos desfile_reyes '
             'desfile_trineo palmas patio patio_escarcha patio_recreo ronda ronda_botella ronda_lumbre sala').split()
ART = ('diario/autos.png', 'premium/honor.png', 'diario/olivas.png', 'recuerdos/navidad.png', 'brofost/rotulo.svg',
       'brofost/helados.svg', 'primo/primo_pri.svg', 'primo/primo_arm.svg')


def new_assets():
    for name in ['navidad/' + track + '.ogg' for track in CHRISTMAS] + list(ART):
        key = 'assets/' + name
        # Godot derives the imported basename from the full resource path.
        suffix = hashlib.md5(('res://' + key).encode()).hexdigest()
        yield key, '.godot/imported/' + Path(key).name + '-' + suffix + '.'


def require(ok, label):
    if not ok:
        raise ValueError(label)


def index(stream, *, desktop_offsets=None):
    header = stream.read(40)
    require(header[:8] == b'GDPC\x04\x00\x00\x00', 'PCK format')
    base, directory = struct.unpack_from('<QQ', header, 24)
    if desktop_offsets is not None:
        require(struct.unpack_from('<I', header, 20)[0] == 2 and 40 <= base <= directory,
                'Expected a standalone desktop PCK with relative offsets')
    stream.seek(directory)
    count, = struct.unpack('<I', stream.read(4))
    records = {}
    for _ in range(count):
        size, = struct.unpack('<I', stream.read(4))
        path = stream.read(size).rstrip(b'\0').decode()
        offset, length, digest, flags = struct.unpack('<QQ16sI', stream.read(36))
        if desktop_offsets is not None:
            require(flags == 0 and base + offset + length <= directory, 'Invalid desktop entry '+path)
            desktop_offsets[path] = base + offset
        require(path not in records, 'duplicate ' + path)
        records[path] = (length, digest)
    for name in SCRIPTS:
        require('scripts/' + name + '.gdc' in records, 'script ' + name)
    for name in IMAGES:
        require(any(k.startswith('assets/' + name + '/') for k in records), 'art ' + name)
    for name in ('envio/ground.cache', 'envio/suelo.cache', 'envio/matojos.cache', 'data/map.json',
                 'data/camunas/map.json', 'project.binary'):
        require(records[name][0], name)
    require(not any(k.startswith(('scripts/selftest.gd', 'scripts/prueba_', 'shots/')) for k in records), 'test data')
    for key in ('data/aceras_enlaces.json', 'data/aceras_repaso.json', 'data/aceras_suelos.json',
                'data/misiones.json', 'data/medianeras.json', 'scripts/luces_real.gdshader'):
        require(key in records and records[key][0] > 0, 'missing ' + key)
    for key, prefix in new_assets():
        require(key + '.import' in records, 'missing import ' + key)
        require(any(k.startswith(prefix) and records[k][0] for k in records), 'missing payload ' + key)
    print(len(CHRISTMAS), 'Christmas tracks and', len(ART), 'new images verified')
    print(count, 'PCK paths, all visual groups present')
    return records


def radio(files, read):
    clips = sorted((android_copia.SRC / 'radio/eventos').glob('*/*.ogg'))
    require(len(clips) >= 8, 'missing source clips')
    for clip in clips:
        key = clip.relative_to(android_copia.SRC).as_posix()
        require(key in files and read(key) == clip.read_bytes(), key)
    print(len(clips), 'event clips verified')


def mobile(play):
    import android_canvas
    project = android_copia.COPY_PLAY if play else android_copia.COPY
    tablas_movil.verify(project)
    for src in (android_copia.SRC / 'scripts').glob('*.gd'):
        if src.stem not in tablas_movil.TABLES and src.name != 'selftest.gd':
            require((project / 'scripts' / src.name).read_bytes() == src.read_bytes(), 'outdated ' + src.name)
    with zipfile.ZipFile(DIST / ('Matritellus.aab' if play else 'Matritellus.apk')) as z:
        names = z.namelist()
        require(len(names) == len(set(names)) and z.testzip() is None, 'invalid ZIP')
        native = ('base/' if play else '') + 'lib/arm64-v8a/' + android_canvas.LIB
        require(android_canvas.build_id(z.read(native)) == android_canvas.build_id(android_canvas.template()),
                'Android canvas template mismatch')
        notice = ('base/' if play else '') + android_canvas.MI_ASSET
        require(notice in names and z.read(notice) == android_canvas.MI_LICENSE.read_bytes().replace(b'\r\n', b'\n'),
                'Missing or stale mimalloc notice')
        sparse, = [k for k in names if k.endswith('assets/assets.sparsepck')]
        prefix = sparse[:-len('assets.sparsepck')]
        with z.open(sparse) as f:
            records = index(f)
        def read(name):
            return z.read(prefix + name)
        radio(records, read)
        cmd, = [k for k in names if k.endswith('assets/_cl_')]
        raw = z.read(cmd)
        args = []
        pos = 4
        for _ in range(struct.unpack_from('<I', raw)[0]):
            n, = struct.unpack_from('<I', raw, pos)
            args.append(raw[pos+4:pos+4+n].decode())
            pos += 4 + n
        opts = android_copia.ANDROID_ENGINE.split() + ['--'] + android_copia.MOBILE_ARGS.split()
        require(args[:len(opts)] == opts and not set(args).intersection(
            ('--timing', '--respiros', '--selftest', '--envio-prueba', '--perfil-grafico')), args)
        update = any(b'Lorg/matritellus/update/MatriUpdate;' in z.read(k) for k in names if k.endswith('.dex'))
        require(update == play, 'Play update plugin')
        binary = read('project.binary')
        require((b'play' in binary.split(b'custom_features', 1)[-1][:40]) == play, 'Play feature')
        required = {f'envio/sitios/{n}.cache' for n in caches_envio.expected_places(project, movil=True)}
        require({k for k in records if k.startswith('envio/sitios/')} == required, 'places')
        for file in (project / 'envio').rglob('*'):
            if file.is_file():
                k = file.relative_to(project).as_posix()
                require(k in records and read(k) == file.read_bytes(), k)
        for k in android_copia._check_compact_maps(project):
            require(k in records and read(k) == (project / k).read_bytes(), k)
        print(prefix, len(required), 'places, mobile options, compact maps and tables OK')
        return {k: v for k, v in records.items() if k.startswith(('scripts/', 'assets/', 'data/'))}


def desktop(linux):
    folder = DIST / ('Matritellus-Linux' if linux else 'Matritellus')
    from actores_pc.prepara_pc import verify_export
    from actores_pc.tablas_pc import match_payload
    records = verify_export(folder, 'Linux' if linux else 'Windows Desktop', index=index)
    for name in ('sello.txt', 'huellas_pc.txt', 'interiores.rect', 'tomasa.foto', 'pili.foto'):
        require(records.get('envio/' + name, (0,))[0] > 0, 'PC: missing ' + name)
    if linux:
        with tarfile.open(DIST / 'Matritellus-Linux.tar.gz') as t:
            files = {m.name.removeprefix('Matritellus/'): m for m in t if m.isfile()}
            for name in ('instalar.sh', 'desinstalar.sh', 'Matritellus.x86_64'):
                require(files[name].mode & 0o111, name)
            require(files['icon.png'].size > 0, 'missing icon')
            for name in ('Matritellus.pck', 'ground.cache'):
                match_payload(t.extractfile(files[name]), folder/name)
            radio(files, lambda k: t.extractfile(files[k]).read())
    else:
        with zipfile.ZipFile(DIST / '_build/payload.zip') as z:
            require(z.testzip() is None, 'Windows ZIP')
            for k in ('Matritellus.exe', 'Matritellus.ico', 'Desinstalar.exe', '_userdata/ground.cache'):
                require(z.getinfo(k).file_size > 0, k)
            for name in ('Matritellus.pck', '_userdata/ground.cache'):
                match_payload(z.open(name), folder/name)
            radio(z.namelist(), z.read)
    return {k: v for k, v in records.items() if k.startswith(('scripts/', 'assets/', 'data/'))}


if __name__ == '__main__':
    tests = {'apk': (mobile, False), 'aab': (mobile, True), 'windows': (desktop, False), 'linux': (desktop, True)}
    results = {}
    for name in sys.argv[1:] or tests:
        print(name)
        func, flag = tests[name]
        result = func(flag)
        if func in results:
            other = results[func]
            mismatch = [k for k in result.keys() | other.keys() if result.get(k) != other.get(k)]
            require(not mismatch, f'{len(mismatch)} differences {mismatch[:10]}')
            print(len(result), 'matching game files')
        results[func] = result
