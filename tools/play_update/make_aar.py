r"""The MatriUpdate Android plugin (Google Play's in-app updates) as an .aar for the Google Play package.

    python tools/play_update/make_aar.py

Compiles src/org/matritellus/update/MatriUpdate.java with the JDK of the Android export against android.jar, Godot's
own godot-lib (from the Google Play copy's Gradle template, dist/_android_play/godot/android/build/libs) and the three
Google libraries it calls (app-update 2.1.0, core-common 2.0.3, play-services-tasks 18.0.2, fetched once from Google's
Maven into dist/_play_update_deps; only to compile against: the Gradle build of the bundle takes app-update from Maven by
itself, export_plugin.gd says so). Writes tools/play_addons_play/MatriUpdate/bin/{release,debug}/MatriUpdate-*.aar,
which android_copia.py --play puts in the Google Play copy only (never the GitHub APK).
"""
import pathlib, shutil, subprocess, sys, tempfile, urllib.request, zipfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
HERE = pathlib.Path(__file__).resolve().parent
JDK = pathlib.Path('C:/Users/luis_/Fable/tools/android/jdk-17.0.21+9/bin')
ANDROID_JAR = pathlib.Path('C:/Users/luis_/Fable/tools/android/sdk/platforms/android-36/android.jar')
GODOT_LIB = ROOT / 'dist' / '_android_play' / 'godot' / 'android' / 'build' / 'libs' / 'release' / 'godot-lib.template_release.aar'
DEPS = ROOT / 'dist' / '_play_update_deps'
MAVEN = 'https://dl.google.com/dl/android/maven2/com/google/android/'
LIBS = ['play/app-update/2.1.0/app-update-2.1.0.aar', 'play/core-common/2.0.3/core-common-2.0.3.aar',
        'gms/play-services-tasks/18.0.2/play-services-tasks-18.0.2.aar']
OUT = ROOT / 'tools' / 'play_addons_play' / 'MatriUpdate' / 'bin'


def _jar_of(aar: pathlib.Path, into: pathlib.Path) -> pathlib.Path:
    jar = into / (aar.stem + '.jar')
    with zipfile.ZipFile(aar) as z:
        jar.write_bytes(z.read('classes.jar'))
    return jar


def main() -> None:
    assert GODOT_LIB.exists(), 'make the Google Play copy first (python tools/android_copia.py --play)'
    DEPS.mkdir(parents=True, exist_ok=True)
    for lib in LIBS:
        dst = DEPS / lib.rsplit('/', 1)[1]
        if not dst.exists():
            urllib.request.urlretrieve(MAVEN + lib, dst)
    with tempfile.TemporaryDirectory() as t:
        t = pathlib.Path(t)
        cp = [str(ANDROID_JAR), str(_jar_of(GODOT_LIB, t))] + [str(_jar_of(DEPS / l.rsplit('/', 1)[1], t)) for l in LIBS]
        classes = t / 'classes'
        classes.mkdir()
        src = sorted(str(p) for p in (HERE / 'src').rglob('*.java'))
        subprocess.run([str(JDK / 'javac.exe'), '-proc:none', '-source', '17', '-target', '17', '-nowarn', '-encoding', 'utf8',
                        '-cp', ';'.join(cp), '-d', str(classes)] + src, check=True)
        jar = t / 'classes.jar'
        subprocess.run([str(JDK / 'jar.exe'), 'cf', str(jar), '-C', str(classes), '.'], check=True)
        for kind in ('release', 'debug'):
            d = OUT / kind
            d.mkdir(parents=True, exist_ok=True)
            aar = d / ('MatriUpdate-%s.aar' % kind)
            with zipfile.ZipFile(aar, 'w', zipfile.ZIP_DEFLATED) as z:
                z.write(HERE / 'AndroidManifest.xml', 'AndroidManifest.xml')
                z.write(jar, 'classes.jar')
                z.writestr('R.txt', '')
            print('wrote', aar, aar.stat().st_size, 'bytes')


if __name__ == '__main__':
    main()
