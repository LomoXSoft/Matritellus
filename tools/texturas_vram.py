"""The photo textures (godot/assets/texturas/<set>/*.jpg) imported VRAM compressed on every platform (the user, 9 Dec
2026, «Empieza con esas dos», Optimización's guion/estudio_recursos.md: lossless they were ~485 MB of a computer's
video memory). color.jpg: high quality (BC7 on a computer: smooth plaster without blocks); normal.jpg: told it is a
normal map (RGTC); arm.jpg (only its red, the AO, is read): plain (BC1). Android's copy (android_copia.py) puts
high_quality back to false there, so a phone keeps ETC2 as before.

    python tools/texturas_vram.py            rewrite the .import files that need it (then Godot --import)
    python tools/texturas_vram.py --check    only say how many are not so yet (exit 1 if any)

tools/texturas.py writes only the .jpg: Godot makes each .import lossless when it first meets it, so run this after
adding a set (and then import).
"""
import pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent / 'godot' / 'assets' / 'texturas'


def want(imp: pathlib.Path, text: str) -> str:
    new = re.sub(r'^compress/mode=\d+$', 'compress/mode=2', text, flags=re.M)
    hq = 'true' if imp.name == 'color.jpg.import' else 'false'
    new = re.sub(r'^compress/high_quality=\w+$', 'compress/high_quality=' + hq, new, flags=re.M)
    if imp.name == 'normal.jpg.import':
        new = re.sub(r'^compress/normal_map=\d$', 'compress/normal_map=1', new, flags=re.M)
    return new


def main() -> int:
    check = '--check' in sys.argv
    todo = 0
    for imp in sorted(ROOT.glob('*/*.jpg.import')):
        text = imp.read_text(encoding='utf8')
        new = want(imp, text)
        if new != text:
            todo += 1
            if not check:
                imp.write_text(new, encoding='utf8', newline='\n')
    print('texturas_vram: %d of %d %s' % (todo, len(list(ROOT.glob('*/*.jpg.import'))), 'to change' if check else 'changed'))
    return 1 if (check and todo) else 0


if __name__ == '__main__':
    sys.exit(main())
