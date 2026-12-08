"""Builds the Google Play package: dist/Matritellus.aab, an Android App Bundle signed with the game's own key.

    python tools/make_aab.py X.Y.Z      (the version being released; it must be the one make_apk.py wrote)
    python tools/make_aab.py            (the version already in godot/project.godot)

PublicarGooglePlay, 6 Dec 2026. Play takes App Bundles only for new apps (an .apk is refused), so Godot builds this one
with Gradle (its Android build template, android_source.zip, installed into the copy's android/ the first time).

Where it differs from make_apk.py:
- the project is tools/android_copia.py's Google Play copy (dist/_android_play/godot): the Android copy's textures, plus
  the feature "play" in its preset (actualiza.gd does not ask GitHub for a newer version: Play bars an app from updating
  itself by any other way) and the Gradle build of an .aab;
- godot/project.godot and godot/export_presets.cfg are only read, never written: the version goes into the copy;
- the radio (godot/radio, left out by Godot: .gdignore) goes into the same module and assets folder as the bundle's
  assets.sparsepck, which gets its entries, as in make_apk.py (in Godot's template the game's files go in an install-time
  asset pack, assetPackInstallTime, so a bundle over the base module's limit installs whole);
- an App Bundle is signed with jarsigner, not apksigner. The key is the release key of the APK on GitHub: the user
  uploads it to Play (Play App Signing, "export and upload a key from Java keystore"), so a phone with the GitHub APK can
  take Play's updates over it and keep its saves.

Then, when bundletool.jar is there (beside the keystore), bundletool checks the bundle (validate) and how big a phone's download is.
"""
import hashlib, io, json, os, pathlib, re, struct, subprocess, sys, zipfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
AND = pathlib.Path('C:/Users/luis_/Fable/tools/android')
GODOT = 'C:/Users/luis_/Fable/tools/godot/Godot_v4.7.2-stable_win64_console.exe'
JDK = AND / 'jdk-17.0.21+9'
KEYSTORE = AND / 'matritellus-release.keystore'
ALIAS = 'matritellus'
BUNDLETOOL = AND / 'bundletool.jar'                  # (Google's, github.com/google/bundletool: 1.18.3 since 6 Dec 2026)
OUT = ROOT / 'dist' / 'Matritellus.aab'
PROJECT = ROOT / 'godot' / 'project.godot'

sys.path.insert(0, str(ROOT / 'tools'))


# The radio as make_apk.py puts it in (its own copies of make_apk.py's helpers: that one is a script, not a module)
def read_sparsepck(data: bytes) -> set:
    """the paths in Godot 4.7's sparse bundle index (assets.sparsepck)"""
    assert data[:4] == b'GDPC', 'unexpected sparsepck header'
    dir_off = struct.unpack_from('<Q', data, 32)[0]
    fcount = struct.unpack_from('<I', data, dir_off)[0]
    out = set()
    off = dir_off + 4
    for _ in range(fcount):
        plen = struct.unpack_from('<I', data, off)[0]
        off += 4
        out.add(data[off:off + plen].rstrip(b'\x00').decode('utf8', 'replace'))
        off += plen + 36
    assert off == len(data), 'sparsepck trailing bytes: %d' % (len(data) - off)
    return out


def patch_sparsepck(data: bytes, extra: list) -> bytes:
    """the index with an entry for each (path, bytes) it has not got"""
    ver, _, _, _, flags = struct.unpack_from('<5I', data, 4)
    assert ver >= 3 and (flags & 0x4), 'unexpected sparsepck version/flags: v%d flags=0x%x' % (ver, flags)
    existing = read_sparsepck(data)
    dir_off = struct.unpack_from('<Q', data, 32)[0]
    fcount = struct.unpack_from('<I', data, dir_off)[0]
    out = bytearray(data)
    added = 0
    for rel, content in extra:
        if rel in existing:
            continue
        raw = rel.encode('utf8')
        padded = raw + b'\x00' * ((-len(raw)) % 4)
        out += struct.pack('<I', len(padded)) + padded
        out += struct.pack('<QQ', 0, len(content))
        out += hashlib.md5(content).digest()
        out += struct.pack('<I', 0)
        added += 1
    struct.pack_into('<I', out, dir_off, fcount + added)
    return bytes(out)


def radio_entries(radio: pathlib.Path) -> list:
    """(path under assets/, bytes, zip compression) of every station's file, and radio/index.json listing them"""
    out = []
    for p in sorted(radio.rglob('*')):
        rel = p.relative_to(radio).as_posix()
        if p.is_file() and not rel.startswith('_reserva') and p.name not in ('.gdignore', 'LEEME.txt'):
            out.append(('radio/' + rel, p.read_bytes(), zipfile.ZIP_STORED if p.suffix.lower() in ('.ogg', '.mp3', '.png') else zipfile.ZIP_DEFLATED))
    stations = []
    n = 1
    while (radio / ('radio%d' % n)).is_dir():
        d = radio / ('radio%d' % n)
        files = sorted(q.name for q in d.iterdir() if q.is_file() and q.suffix.lower() in ('.ogg', '.mp3', '.wav'))
        stations.append({'dir': 'radio%d' % n, 'files': files})
        n += 1
    out.append(('radio/index.json', json.dumps({'stations': stations}, ensure_ascii=False, indent=2).encode('utf8'), zipfile.ZIP_DEFLATED))
    return out


env = dict(os.environ)
env['JAVA_HOME'] = str(JDK)
env['ANDROID_HOME'] = env['ANDROID_SDK_ROOT'] = str(AND / 'sdk')
# no Gradle daemon: one left behind keeps Godot's output pipe open, and the export never returns (6 Dec 2026: the .aab
# was made at 04:58 and the run sat waiting until the daemon was stopped by hand with gradlew --stop)
env['GRADLE_OPTS'] = (env.get('GRADLE_OPTS', '') + ' -Dorg.gradle.daemon=false').strip()
env['GODOT_ANDROID_KEYSTORE_RELEASE_PATH'] = str(KEYSTORE)
env['GODOT_ANDROID_KEYSTORE_RELEASE_USER'] = ALIAS
env['GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD'] = (AND / 'keystore_pass.txt').read_text().strip()


def _version() -> str:
    if len(sys.argv) > 1:
        return sys.argv[1].lstrip('v')
    m = re.search(r'^config/version="([^"]+)"', PROJECT.read_text(encoding='utf8'), re.M)
    return m.group(1) if m else '0.0.0'


VERSION = _version()
if not re.fullmatch(r'\d+\.\d+\.\d+', VERSION):
    sys.exit('the version must be X.Y.Z, not %r' % VERSION)
m = re.search(r'^config/version="([^"]+)"', PROJECT.read_text(encoding='utf8'), re.M)
if not m or m.group(1) != VERSION:
    sys.exit('godot/project.godot says %r: run make_apk.py %s first (it writes the version), then this' % (m and m.group(1), VERSION))
x, y, z = (int(n) for n in VERSION.split('.'))
CODE = max(1, x * 10000 + y * 100 + z)             # (the same code as the APK: Play only wants it to go up)

import android_copia
COPY = android_copia.prepare(play=True)
import caches_envio
caches_envio.make(COPY, True)

ep = COPY / 'export_presets.cfg'                     # (the copy's preset: the version, and no self-test script inside)
t = ep.read_text(encoding='utf8')
head, sep, rest = t.partition('name="Android"')
assert sep, 'no Android preset in the copy'
rest = re.sub(r'^version/code=.*$', 'version/code=%d' % CODE, rest, count=1, flags=re.M)
rest = re.sub(r'^version/name=.*$', 'version/name="%s"' % VERSION, rest, count=1, flags=re.M)
rest = re.sub(r'^exclude_filter="([^"]*)"', lambda m: 'exclude_filter="%s"' % ', '.join(p for p in (m.group(1), 'scripts/selftest.gd') if p), rest, count=1, flags=re.M)
ep.write_text(head + sep + rest, encoding='utf8', newline='\n')

OUT.parent.mkdir(exist_ok=True)
raw_out = OUT.with_name('_godot.aab')
if raw_out.exists():
    raw_out.unlink()
args = [GODOT, '--headless', '--path', str(COPY)]
if not (COPY / 'android' / 'build').is_dir():
    args.append('--install-android-build-template')
r = subprocess.run(args + ['--export-release', 'Android', str(raw_out)], env=env, capture_output=True, text=True, encoding='utf8', errors='replace')
if r.returncode != 0 or not raw_out.exists():
    print(r.stdout[-5000:], r.stderr[-5000:])
    sys.exit('export failed')

# the radio, beside the bundle's assets.sparsepck (whichever module Godot put it in)
entries = radio_entries(ROOT / 'godot' / 'radio')
tmp = OUT.with_name('_radio.aab')
with zipfile.ZipFile(raw_out) as zin:
    sparse = [n for n in zin.namelist() if n.endswith('/assets/assets.sparsepck')]
    assert len(sparse) == 1, 'assets.sparsepck in the bundle: %r' % sparse
    assets_dir = sparse[0][:-len('assets.sparsepck')]          # e.g. "assetPackInstallTime/assets/"
    with zipfile.ZipFile(tmp, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zout:
        for it in zin.infolist():
            if it.filename.startswith('META-INF/'):            # (Godot's own signature: signed again below)
                continue
            data = zin.read(it.filename)
            if it.filename == sparse[0]:
                data = patch_sparsepck(data, [(rel, content) for rel, content, _ in entries])
            zi = zipfile.ZipInfo(it.filename, date_time=it.date_time)
            zi.external_attr = it.external_attr
            zout.writestr(zi, data, compress_type=it.compress_type)
        for rel, content, ctype in entries:
            zout.writestr(assets_dir + rel, content, compress_type=ctype)

if OUT.exists():
    OUT.unlink()
subprocess.run([str(JDK / 'bin' / 'jarsigner.exe'), '-keystore', str(KEYSTORE), '-storepass:file', str(AND / 'keystore_pass.txt'), '-keypass:file', str(AND / 'keystore_pass.txt'),
                '-sigalg', 'SHA256withRSA', '-digestalg', 'SHA-256', '-signedjar', str(OUT), str(tmp), ALIAS],
               env=env, check=True, capture_output=True)
v = subprocess.run([str(JDK / 'bin' / 'jarsigner.exe'), '-verify', str(OUT)], env=env, capture_output=True, text=True)
assert 'jar verified' in v.stdout, v.stdout[-2000:]

# every radio file in the bundle and in its index
with zipfile.ZipFile(OUT) as zchk:
    names = set(zchk.namelist())
    indexed = read_sparsepck(zchk.read(sparse[0]))
    mf = json.loads(zchk.read(assets_dir + 'radio/index.json').decode('utf8'))
    assert mf['stations'], 'no radio stations in index.json'
    for st in mf['stations']:
        for fn in st['files']:
            rel = 'radio/%s/%s' % (st['dir'], fn)
            assert (assets_dir + rel) in names and rel in indexed, 'missing radio track: ' + rel
for f in (tmp, raw_out):
    f.unlink()

size = ''
if BUNDLETOOL.exists():
    java = str(JDK / 'bin' / 'java.exe')
    subprocess.run([java, '-jar', str(BUNDLETOOL), 'validate', '--bundle', str(OUT)], check=True, capture_output=True)
    apks = OUT.with_name('_size.apks')
    if apks.exists():
        apks.unlink()
    subprocess.run([java, '-jar', str(BUNDLETOOL), 'build-apks', '--bundle', str(OUT), '--output', str(apks)], check=True, capture_output=True)
    s = subprocess.run([java, '-jar', str(BUNDLETOOL), 'get-size', 'total', '--apks', str(apks)], check=True, capture_output=True, text=True)
    apks.unlink()
    size = ', download %s' % ' / '.join('%.0f MB' % (int(n) / 2 ** 20) for n in s.stdout.strip().splitlines()[-1].split(','))
print('%s: version %s (code %d), %.0f MB, assets in %s, %d radio files, signed and verified%s' % (
    OUT, VERSION, CODE, OUT.stat().st_size / 2 ** 20, assets_dir, len(entries), size))
