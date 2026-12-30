r"""The project as the Android package is made from it: a copy of godot/ in dist/_android/godot whose 3D textures are
imported "VRAM compressed" (ETC2 on a phone) instead of lossless.

    python tools/android_copia.py          make or bring up to date the copy, and import it (make_apk.py calls it)
    python tools/android_copia.py --lite   the same for Matritellus Lite, in dist/_android_lite/godot (MATRI_LITE=1 make_apk.py)
    python tools/android_copia.py --play   the same for Google Play, in dist/_android_play/godot (make_aab.py)

The GitHub APK has the ads too, since 0.4.3 (the user, 8 Dec 2026: ads in the GitHub APK "from the version after 0.4.1";
«No me importa retrasar la release un poco»): the Android copy gets the two plugins of anuncios.gd and is built with
Gradle as well, into an APK (export_format 0), without the feature "play" (it keeps asking GitHub for new versions).

The Google Play copy (PublicarGooglePlay, 6 Dec 2026) is the Android copy as it is, the same package name and textures,
and then in its Android preset: the feature "play" (actualiza.gd does not ask GitHub: Play bars an app from updating
itself by any other way; the user: «Quitamos la auto-actualización en la versión de google play») and Godot's Gradle
build making an Android App Bundle (.aab), which Play takes instead of an APK. Its android/ folder (Godot's Gradle
template, put there by make_aab.py's export) is kept across mirrors.

Matritellus Lite (the user, 5 Dec 2026: "Vamos a probar a añadir una versión Lite con los puntos 1 a 4", "Si a todos"),
for the humblest phones, is a copy of its own, made as this one and then: its 3D textures at half their size on each side
(process/size_limit: a quarter of the memory again), the Compatibility renderer (OpenGL ES 3) in its project.godot, and
in its Android preset the feature "lite" (settings.gd: graphics at Muy baja always, fog at 170 m, fewer neighbours), a
package name of its own (com.lomoxgames.matritellus.lite: it installs beside the game, with its own saves) and the name
"Matritellus Lite". The normal package and godot/ are not touched.

Why (Sistemas, 28 Nov 2026; the user: "Bajar la memoria de vídeo en el móvil [...] solo para android. Steam Machine
ejecuta el juego bastante bien"): every texture of the game is imported lossless, so a graphics card keeps it as it
is, four bytes a pixel. On the computer and the Steam Machine that is fine and stays so (the shared godot/ folder is
never touched here: the other sessions' tests would reimport under their feet). On a phone the game took some 2.6 GB
of video memory -- a phone's video memory is its RAM -- 1.2 GB of it textures. Compressed, the 3D ones take a quarter.

Which textures: the lossless ones that make mipmaps (mipmaps/generate=true), the textures of 3D things (the photo
textures of the houses, the arcade machines, the cars...), to ETC2. Textures without mipmaps stay lossless (compression
smudges sharp edges), except the signs, lettering and murals on the town's 3D things listed in ASTC_LIST: those go to
ASTC 4x4, which keeps their edges (the user, 14 Dec 2026, on the before/after pictures: «Sí, a ASTC»; on the Realme
258 MB less of textures, the same load). Graffiti, pixel art and the menus' pictures are not on it and stay lossless.
So do the small and the thin ones (under MIN_SIDE pixels on their shorter side: the cars' colour strips of 1x32,
256x64...), where 4x4 blocks would bleed one colour into the next and nothing is saved. The photo sets' normal.jpg are
told they are normal maps (compress/normal_map=1: headless, nothing finds it out by itself).

How: robocopy mirrors godot/ (without shots/, the self-test's pictures, nor .godot/, the copy keeps its own cache, the
first time copied from godot/.godot so that only the changed textures are imported again). data/ is not copied: it is
a junction to godot/data. Then the copy's .import files are rewritten and Godot imports the copy (--import).

To throw the copy away: first `cmd /c rmdir dist\_android\godot\data` (the junction alone), then the rest. A deleting
that follows the junction (PowerShell's Remove-Item -Recurse, some file managers) would empty godot/data itself.
"""
import os, pathlib, re, shutil, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / 'godot'
COPY = ROOT / 'dist' / '_android' / 'godot'
COPY_LITE = ROOT / 'dist' / '_android_lite' / 'godot'
COPY_PLAY = ROOT / 'dist' / '_android_play' / 'godot'
LITE_PACKAGE = 'com.lomoxgames.matritellus.lite'
GODOT = 'C:/Users/luis_/Fable/tools/godot/Godot_v4.7.2-stable_win64_console.exe'
MIN_SIDE = 128
# The lettering, signs and murals put on 3D things that have no mipmaps, to ASTC 4x4 (compress/high_quality=true: what
# Godot makes for a phone with it; ETC2 without) -- a byte a pixel instead of four, edges kept far better than ETC2's
# (Optimización, 13 Dec 2026, M1 of guion/plan_zonas.md; Sistemas's conditions: an explicit list, MIN_SIDE kept, the
# photo sets of assets/texturas left on ETC2). The list (tools/astc_rotulos.txt: one path under godot/ a line, a tab and
# a size limit after it if it is to be made smaller too) comes from scripts/medir_memoria.gd (user://medir_texturas.txt:
# the textures on the town's meshes). No file, or an empty one: nothing changes. In Lite the listed ones are not halved
# (only their own limit): the user approved them at their size, and ASTC already takes a quarter.
ASTC_LIST = ROOT / 'tools' / 'astc_rotulos.txt'


def _astc_list() -> dict:
    """path under godot/ -> size limit (0: as it is), from ASTC_LIST"""
    out = {}
    if ASTC_LIST.exists():
        for line in ASTC_LIST.read_text(encoding='utf8').splitlines():
            line = line.split('#', 1)[0].strip()
            if not line:
                continue
            parts = line.split('\t')
            out[parts[0].strip()] = int(parts[1]) if len(parts) > 1 and parts[1].strip() else 0
    return out


def _sides(src: pathlib.Path) -> tuple:
    """the picture's shorter and longer sides in pixels ((0, 0) if it cannot be read)"""
    try:
        from PIL import Image
        with Image.open(src) as im:
            return min(im.size), max(im.size)
    except Exception:
        return 0, 0


def _side(src: pathlib.Path) -> int:
    return _sides(src)[0]


def _mirror(COPY: pathlib.Path) -> None:
    COPY.mkdir(parents=True, exist_ok=True)
    first = ROOT / 'dist' / '_android' / 'godot' / '.godot'        # (Lite: the Android copy's, already compressed)
    if not (first.exists() and COPY != first.parent):
        first = SRC / '.godot'
    if not (COPY / '.godot').exists() and first.exists():
        shutil.copytree(first, COPY / '.godot')                     # (the first time: the imports already made)
    # /MIR: the same files (and gone the ones gone); /XD: not the pictures, not the cache, not data (a junction)
    r = subprocess.run(['robocopy', str(SRC), str(COPY), '/MIR', '/XD', str(SRC / 'shots'), str(SRC / '.godot'), str(SRC / 'data'),
                        str(COPY / '.godot'), str(COPY / 'data'), str(COPY / 'android'), '/XJ', '/NFL', '/NDL', '/NJH', '/NJS', '/NP', '/R:2', '/W:1'],
                       capture_output=True, text=True)
    if r.returncode >= 8:                                           # (robocopy: 0-7 are kinds of success)
        sys.exit('robocopy failed (%d): %s' % (r.returncode, r.stdout[-2000:]))
    data = COPY / 'data'
    if not data.exists():
        subprocess.run(['cmd', '/c', 'mklink', '/J', str(data), str(SRC / 'data')], check=True, capture_output=True)


def _flip(COPY: pathlib.Path, lite: bool = False) -> tuple:
    """the copy's lossless 3D textures to VRAM compressed (ETC2, Android only), and in Lite at half size; returns
    (flipped now, compressed in all)"""
    flipped = total = 0
    astc = _astc_list()
    for imp in COPY.rglob('*.import'):
        rel = imp.relative_to(COPY).as_posix()
        if rel.startswith('data/') or rel.startswith('.godot/'):
            continue
        text = imp.read_text(encoding='utf8')
        listed = rel[:-len('.import')] in astc and not rel.startswith('assets/texturas/')
        if 'importer="texture"' not in text or ('mipmaps/generate=true' not in text and not listed):
            continue
        short, long_ = _sides(imp.with_suffix(''))
        if short < MIN_SIDE:                                # (left as godot/ has it: robocopy has just put it back)
            continue
        new = re.sub(r'^compress/mode=(?:0|3|4)$', 'compress/mode=2', text, flags=re.M)
        if listed:                                          # (ASTC 4x4 on the phone, and smaller if the list says so)
            new = re.sub(r'^compress/high_quality=false$', 'compress/high_quality=true', new, flags=re.M)
            lim = astc[rel[:-len('.import')]]
            if lim and lim < long_:
                new = re.sub(r'^process/size_limit=\d+$', 'process/size_limit=%d' % lim, new, count=1, flags=re.M)
        if lite and not listed:                             # (half on each side, never under MIN_SIDE on the shorter)
            limit = max(long_ // 2, (long_ * MIN_SIDE + short - 1) // short)
            if limit < long_:
                if re.search(r'^process/size_limit=', new, re.M):
                    new = re.sub(r'^process/size_limit=\d+$', 'process/size_limit=%d' % limit, new, count=1, flags=re.M)
                else:
                    new = new.replace('[params]\n', '[params]\n\nprocess/size_limit=%d\n' % limit, 1)
        if rel.startswith('assets/texturas/'):              # (texturas_vram.py asks a computer for BC7 there: a phone keeps ETC2)
            new = re.sub(r'^compress/high_quality=true$', 'compress/high_quality=false', new, flags=re.M)
        if imp.name == 'normal.jpg.import' and rel.startswith('assets/texturas/'):
            new = re.sub(r'^compress/normal_map=\d', 'compress/normal_map=1', new, flags=re.M)
        if 'compress/mode=2' in new:
            total += 1
        if new != text:
            imp.write_text(new, encoding='utf8', newline='\n')
            flipped += 1
    return flipped, total


def _compact_maps(project: pathlib.Path) -> int:
    """Android build. Only reduce the normal and packed material
    channels. Keep original diffuse colours, lettering, HUD and other assets."""
    if project.resolve() == SRC.resolve():
        raise ValueError("This option belongs to an isolated Android copy.")
    count = 0
    for imp in (project / "assets" / "texturas").glob("*/*.jpg.import"):
        if imp.name not in ("normal.jpg.import", "arm.jpg.import"):
            continue
        data = imp.read_text(encoding="utf8")
        if 'importer="texture"' not in data or "compress/mode=2" not in data:
            continue
        limit = re.search(r"^process/size_limit=(\d+)$", data, re.M)
        if limit and 0 < int(limit[1]) <= 512:
            continue
        if limit:
            data = data[:limit.start(1)] + "512" + data[limit.end(1):]
        elif "[params]\n" in data:
            data = data.replace("[params]\n", "[params]\nprocess/size_limit=512\n", 1)
        else:
            raise ValueError(f"No import parameters in {imp}")
        imp.write_text(data, encoding="utf8", newline="\n")
        count += 1
    return count


def _check_compact_maps(project: pathlib.Path) -> dict:
    """Inspect Godot 4 GST2 dimensions to catch inherited full-size CTEX."""
    import struct
    sizes = {}
    for imp in (project / "assets" / "texturas").glob("*/*.jpg.import"):
        if imp.name not in ("normal.jpg.import", "arm.jpg.import"):
            continue
        data = imp.read_text(encoding="utf8")
        match = re.search(r'^path\.etc2="res://(\.godot/imported/[^"]+)"$', data, re.M)
        if not match:
            raise ValueError(f"Missing ETC2 for {imp}")
        path = project / match[1]
        with path.open("rb") as f:
            magic, version, w, h = struct.unpack("<4s3I", f.read(16))
        if magic != b"GST2" or version != 1 or min(w, h) <= 0 or max(w, h) > 512:
            raise ValueError(f"Unexpected GST2 header: {w} x {h} for {imp}")
        sizes[match[1]] = (w, h)
    if not sizes:
        raise ValueError("No matching material maps in this copy")
    return sizes


def _lite(COPY: pathlib.Path) -> None:
    """the Lite copy's project and Android preset (robocopy has just put back godot/'s own)"""
    p = COPY / 'project.godot'
    t = p.read_text(encoding='utf8')
    assert '[rendering]\n' in t and 'renderer/rendering_method' not in t
    t = t.replace('[rendering]\n', '[rendering]\n\nrenderer/rendering_method="gl_compatibility"\nrenderer/rendering_method.mobile="gl_compatibility"\n', 1)
    p.write_text(t, encoding='utf8', newline='\n')
    p = COPY / 'export_presets.cfg'
    t = p.read_text(encoding='utf8')
    head, sep, rest = t.partition('name="Android"')
    assert sep
    nxt = rest.find('\n[preset.', rest.find('[preset.1.options]') + 1)
    body, tail = (rest, '') if nxt < 0 else (rest[:nxt], rest[nxt:])
    for key, val in (('custom_features', '"lite"'), ('package/unique_name', '"%s"' % LITE_PACKAGE), ('package/name', '"Matritellus Lite"')):
        body, n = re.subn(r'^%s=.*$' % re.escape(key), '%s=%s' % (key, val), body, count=1, flags=re.M)
        assert n == 1, key
    p.write_text(head + sep + body + tail, encoding='utf8', newline='\n')


def _gradle(COPY: pathlib.Path, play: bool) -> None:
    """the copy's Android preset built with Gradle and with anuncios.gd's two plugins: an .aab with the feature "play"
    (Google Play), or an APK as it is (GitHub)"""
    p = COPY / 'export_presets.cfg'
    t = p.read_text(encoding='utf8')
    head, sep, rest = t.partition('name="Android"')
    assert sep
    nxt = rest.find('\n[preset.', rest.find('[preset.1.options]') + 1)
    body, tail = (rest, '') if nxt < 0 else (rest[:nxt], rest[nxt:])
    keys = [('gradle_build/use_gradle_build', 'true'), ('gradle_build/export_format', '1' if play else '0')]
    if play:
        keys.insert(0, ('custom_features', '"play"'))
    for key, val in keys:
        body, n = re.subn(r'^%s=.*$' % re.escape(key), '%s=%s' % (key, val), body, count=1, flags=re.M)
        assert n == 1, key
    p.write_text(head + sep + body + tail, encoding='utf8', newline='\n')
    # the two Android plugins of anuncios.gd, in these copies only, never godot/ nor Lite (tools/play_addons: godot-sdk-integrations' AdMob 7.0 and
    # Google Play Billing 3.3.0, MIT; robocopy has just taken addons/ away, godot/ has none): their export plugins put
    # their .aar, their Maven dependencies and AdMob's application id (AdmobPlugin/android_export.cfg) into the bundle
    shutil.copytree(ROOT / 'tools' / 'play_addons', COPY / 'addons', dirs_exist_ok=True)
    if play:      # Google Play's own update notice (tools/play_update, MatriUpdate): the Play package only, never the GitHub APK
        shutil.copytree(ROOT / 'tools' / 'play_addons_play', COPY / 'addons', dirs_exist_ok=True)
    p = COPY / 'project.godot'
    t = p.read_text(encoding='utf8')
    assert '[editor_plugins]' not in t
    t = t.rstrip('\n') + ('\n\n[editor_plugins]\n\nenabled=PackedStringArray("res://addons/AdmobPlugin/plugin.cfg", '
                          '"res://addons/GodotGooglePlayBilling/plugin.cfg"%s)\n' % (', "res://addons/MatriUpdate/plugin.cfg"' if play else ''))
    p.write_text(t, encoding='utf8', newline='\n')


def _pending_mobile_textures(project: pathlib.Path) -> list:
    """Verify the actual output, not only the requested importer options."""
    pending = []
    for imp in (project / "assets").rglob("*.import"):
        text = imp.read_text(encoding="utf8")
        if 'importer="texture"' not in text or not re.search(r'^compress/mode=2$', text, re.M):
            continue
        fmt = "astc" if "compress/high_quality=true" in text else "etc2"
        match = re.search(r'^path\.' + fmt + r'="res://(\.godot/imported/[^"]+\.ctex)"$', text, re.M)
        if not match or not (project / match[1]).is_file():
            pending.append(imp)
    return pending


def _import_mobile(project: pathlib.Path) -> None:
    # A first scan with an inherited PC .godot/imported but no editor file index can
    # accept the old CTEX, even after _flip changed the compression setting.
    for attempt in range(2):
        r = subprocess.run([GODOT, '--headless', '--path', str(project), '--import'],
                           capture_output=True, text=True, encoding='utf8', errors='replace')
        if r.returncode != 0:
            print(r.stdout[-3000:], r.stderr[-3000:])
            sys.exit('the Android copy could not be imported')
        pending = _pending_mobile_textures(project)
        if not pending:
            return
        if attempt == 0:
            print('android copy: requesting reimport of %d stale mobile textures' % len(pending))
            # A timestamp change alone is insufficient. Set aside only generated
            # CTEX files named in these imports so the editor finds a missing output.
            cache = project.resolve() / '.godot' / 'imported'
            stale = cache.parent / 'stale_android'
            if project.resolve() == SRC.resolve() or cache.resolve() != cache or stale.resolve() != stale:
                sys.exit('Refusing to invalidate textures outside an isolated Android cache')
            stale.mkdir(exist_ok=True)
            for imp in pending:
                for name in re.findall(r'^path(?:\.\w+)?="res://\.godot/imported/([^"/\\:]+\.ctex)"$',
                                       imp.read_text(encoding="utf8"), re.M):
                    output = cache / name
                    if output.is_file() and output.resolve().parent == cache:
                        output.replace(stale / name)
    sample = ', '.join(str(p.relative_to(project)) for p in pending[:5])
    sys.exit('Android import left %d textures without the requested GPU format: %s' % (len(pending), sample))


# Pass engine options before "--" in both distribution channels. Keep the
# full game and its quality settings, independently of the Lite preset.
ANDROID_ENGINE = '--rendering-method gl_compatibility --rendering-driver opengl3'
MOBILE_ARGS = ('--sitios-cache --matojos-cerca --texturas-envio --suelo-origen --super-cerca '
               '--vecinos-tandas --vecinos-eventos --interiores-cerca --foto-envio --pili-envio '
               '--compilar-carga --pulso-programado --sectores-visuales --barrios-sin-reserva')


def ensure_android_template(project: pathlib.Path) -> None:
    """Install the stock Gradle tree before the native library is patched on a fresh copy."""
    import tempfile
    import zipfile
    target = project / 'android'
    build = target / 'build'
    if build.is_dir():
        return
    if project.resolve() not in (COPY, COPY_PLAY) or target.is_symlink() or target.resolve() != target:
        raise ValueError('Expected an isolated Android export')
    version = re.search(r'Godot_v([\d.]+)-stable_', pathlib.Path(GODOT).name)
    if not version:
        raise ValueError('Review the Godot export template version')
    tag = version[1] + '.stable'
    archive = pathlib.Path(os.environ['APPDATA']) / 'Godot/export_templates' / tag / 'android_source.zip'
    target.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=target) as scratch:
        tree = pathlib.Path(scratch) / 'build'
        with zipfile.ZipFile(archive) as src:
            src.getinfo('libs/release/godot-lib.template_release.aar')
            src.extractall(tree)
        (tree / '.gdignore').touch()
        tree.rename(build)
    (target / '.build_version').write_text(tag, encoding='utf8')


def ship(project: pathlib.Path, lite: bool = False) -> None:
    """Bake from the full scripts first. Compact the tables only in the export copy."""
    import caches_envio
    import tablas_movil
    if project.resolve() not in ((COPY_LITE,) if lite else (COPY, COPY_PLAY)):
        raise ValueError('Unexpected shipping directory')
    if not lite and os.getenv('MATRI_DEPURAR') != '1':
        ensure_android_template(project)
    caches_envio.make(project, movil=True, lite=lite, sitios=not lite, interiores=not lite)
    if lite:
        return
    mobile_args = MOBILE_ARGS
    if os.getenv('MATRI_DEPURAR') != '1':
        import android_canvas
        android_canvas.prepare(project, GODOT)
        # Skipping the tour with the stock shader variants stalls at dusk.
        # Only opt in after installing the matching GLES release library.
        mobile_args += ' --sin-recorrido --fachadas-cerca'
    if not (project / 'envio/texturas.txt').stat().st_size:
        raise ValueError('Missing startup texture list')
    tablas_movil.pack(project, GODOT)
    preset = project / 'export_presets.cfg'
    head, sep, body = preset.read_text('utf8').partition('name="Android"')
    marker = '[preset.1.options]\n'
    if not sep or marker not in body or 'envio/*' not in body.split(marker)[0] or 'command_line/extra_args=' in body:
        raise ValueError('Review the Android preset before exporting')
    body = body.replace('envio/*', 'envio/*, envio/sitios/*', 1)
    body = body.replace(marker, marker + f'command_line/extra_args="{ANDROID_ENGINE} -- {mobile_args}"\n', 1)
    preset.write_text(head + sep + body, 'utf8', newline='\n')


def prepare(lite: bool = False, play: bool = False) -> pathlib.Path:
    COPY = COPY_LITE if lite else COPY_PLAY if play else globals()['COPY']
    _mirror(COPY)
    if lite:
        _lite(COPY)
    else:                                                   # (Google Play and the GitHub APK: Gradle and the ads' plugins)
        _gradle(COPY, play)
    flipped, total = _flip(COPY, lite)
    if not lite:
        _compact_maps(COPY)
    _import_mobile(COPY)
    if not lite:
        print('checked material maps:', len(_check_compact_maps(COPY)))
    print('android copy%s: %s, %d textures compressed%s (%d rewritten now)' % (' (Lite)' if lite else ' (Google Play)' if play else '', COPY, total, ' and halved' if lite else '', flipped))
    return COPY


if __name__ == '__main__':
    prepare('--lite' in sys.argv[1:], '--play' in sys.argv[1:])
