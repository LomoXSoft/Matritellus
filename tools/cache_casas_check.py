"""The houses' cache (godot/scripts/lotes.gd), checked: three boots of the game, one building the town with no cache,
one building it and writing the cache, one reading it, and the three must leave the same town.

    python tools/cache_casas_check.py            headless (about 4 minutes)
    python tools/cache_casas_check.py --window   with the real renderer, for honest timings
    python tools/cache_casas_check.py --window --movil   use Android's on-disk detail path on PC (--finos-archivo).
                                                  Packed meshes are already the default on both platforms.

Each boot prints (world.gd, --lotes-huella) a fingerprint of every merged mesh (name, turn, material, every byte), one
of what every house was left with (its own variables, how many children) and how many things the houses left with
the world. The third boot must read the cache. A change of mesh insertion order changes the rolling hash, so
compare the complete per-mesh fingerprints too. Houses and curtains must keep their original fingerprints.

Run it after touching casas.gd, casas_calles.gd or lotes.gd in any way that is more than a new house, and before a
release. All three launches share an empty temporary profile so an old cache cannot mask a broken writer.

House rule that this guards: a house that is nothing but its pieces is not worked out at all when the cache is read
(casas.gd build). Its building may leave things only in its own variables, in its children, in world.hand_tags and
in MapData.outlines. Anything else it is ever made to leave somewhere must be added to `left` in casas.gd build, or
the real game (which reads the cache; the self-test does not) would lose it.
"""
import re
import subprocess
import sys
import tempfile
import time
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GODOT = "C:/Users/luis_/Fable/tools/godot/Godot_v4.7.2-stable_win64_console.exe"
RUNS = [("none", "--sin-cache-casas"), ("written", "--cache-casas"), ("read", "--cache-casas")]
WANT = ["the merged meshes' fingerprint", "the houses' own fingerprint", "curtains' fingerprint"]
# (27 Nov 2026: each boot also leaves a line a merged mesh in user://lotes_huella.txt -- name, turn, how far it is drawn,
# material, format, vertices and a hash of its bytes --, so that when two boots differ this says in which meshes and in
# what. A difference only in "far" is the graphics options having changed between boots, not the cache.)


def mesh_lines(name: str, logs: Path, user: Path) -> list:
    src = user / "lotes_huella.txt"
    if not src.exists():
        return []
    text = src.read_text(encoding="utf-8")
    src.unlink()  # A later launch must write its own dump in this private profile.
    (logs / f"cache_casas_check_{name}_lotes.txt").write_text(text, encoding="utf-8")
    return text.splitlines()


def same_meshes(a: list, b: list, stamp_a: str, stamp_b: str) -> bool:
    """Compare every record, counting duplicates. Reject absent, stale-sized or truncated dumps."""
    for rows, stamp in ((a, stamp_a), (b, stamp_b)):
        count = re.search(r"fingerprint: (\d+) of them, \d+$", stamp)
        if not rows or not count or len(rows) != int(count[1]):
            return False
        if not all(re.fullmatch(r"lote_\S+ rot \S+ far \S+ mat .+ fmt \d+ n \d+ verts \d+ attrs \d+", row)
                   for row in rows):
            return False
    if a == b:
        return stamp_a == stamp_b
    return sorted(a) == sorted(b)


def tell_apart(a: list, b: list) -> str:
    if not a or not b:
        return "no lines a mesh to compare (user://lotes_huella.txt missing)"
    if len(a) != len(b):
        return "%d and %d merged meshes" % (len(a), len(b))
    pairs = [(x, y) for x, y in zip(a, b) if x != y]
    if not pairs:
        return "every mesh's line is the same, in the same order: what differs is not in the lines"
    far = r" far \S+ "
    only_far = all(re.sub(far, " ", x) == re.sub(far, " ", y) for x, y in pairs)
    out = "%d of %d meshes differ%s" % (len(pairs), len(a), ", only in how far they are drawn (the graphics options changed between boots?)" if only_far else "")
    return out + "".join("\n      %s\n      %s" % (x[:170], y[:170]) for x, y in pairs[:3])


def godot_running() -> bool:
    out = subprocess.run(["tasklist", "/FI", "IMAGENAME eq Godot*", "/FO", "CSV", "/NH"], capture_output=True, timeout=20).stdout
    return any(row.lower().startswith(b'"godot') for row in out.splitlines())


def boot(flag: str, log: Path, window: bool, movil: bool, env: dict) -> str:
    while godot_running():
        time.sleep(10)
    cmd = [GODOT] + ([] if window else ["--headless"]) + ["--path", str(ROOT / "godot")]
    if window:
        cmd += ["--rendering-method", "mobile", "--resolution", "1280x720"]
    cmd += ["--", "--selftest", "--palabros", "--timing", "--lotes-huella", flag] + (["--finos-archivo"] if movil else [])
    with open(log, "w", encoding="utf-8", errors="replace") as f:
        subprocess.run(cmd, stdout=f, stderr=subprocess.STDOUT, timeout=900, env=env, check=True)
    return log.read_text(encoding="utf-8", errors="replace")


def main() -> int:
    with tempfile.TemporaryDirectory(prefix="matritellus-casas-") as profile:
        return check_profile(profile)


def check_profile(profile: str) -> int:
    env = dict(os.environ, APPDATA=profile, LOCALAPPDATA=profile)
    user = Path(profile) / "Godot" / "app_userdata" / "Matritellus"
    window = "--window" in sys.argv
    movil = "--movil" in sys.argv
    logs = ROOT / "logs"
    logs.mkdir(exist_ok=True)
    got = []
    bad = []
    for name, flag in RUNS:
        text = boot(flag, logs / f"cache_casas_check_{name}.log", window, movil, env)
        if name == "read" and movil:
            details = re.search(r"buildings: details on disk (\d+) compressed bytes", text)
            if not details or int(details[1]) <= 0:
                bad.append("mobile detail blocks were not backed by a file")
            else:
                print(details[0])
        lines = {w: next((ln.strip() for ln in text.splitlines() if w in ln), "") for w in WANT}
        state = re.search(r"their cache: ([a-z]+)[^,]*, (\d+) MB, (\d+) ms, (\d+) houses not worked out", text)
        houses = re.search(r"boot: houses\s+(\d+) ms", text)
        failed = "SCRIPT ERROR" in text or "Parse Error" in text or "PALABROS OK (0 failed)" not in text
        got.append((name, lines, state, houses, failed, mesh_lines(name, logs, user)))
        print("%-8s cache %-8s %4s MB  houses step %6s ms  %s houses not worked out" % (
            name, state.group(1) if state else "?", state.group(2) if state else "?", houses.group(1) if houses else "?",
            state.group(4) if state else "?"))
    for w in WANT:
        seen = {g[1][w] for g in got}
        if w == WANT[0]:
            if all(same_meshes(a[5], b[5], a[1][w], b[1][w]) for i, a in enumerate(got) for b in got[i+1:]):
                if len(seen) != 1:
                    print("Mesh order changed. All %d individual mesh fingerprints match." % len(got[0][5]))
                continue
            bad.append("missing, incomplete or different per-mesh fingerprints")
        if len(seen) != 1 or "" in seen:
            bad.append("%s differs:\n    %s" % (w, "\n    ".join("%s: %s" % (g[0], g[1][w] or "(none printed)") for g in got)))
            if w == WANT[0]:
                for g in got[1:]:
                    if g[1][w] != got[0][1][w]:
                        bad.append("%s against %s: %s" % (got[0][0], g[0], tell_apart(got[0][5], g[5])))
    if any(g[4] for g in got):
        bad.append("script error or incomplete/failed PALABROS (see logs/cache_casas_check_*.log)")
    states = [g[2].group(1) if g[2] else "unknown" for g in got]
    if states != ["off", "written", "read"]:
        bad.append(f"expected cache off, written, read. Got {states}")
    if bad:
        print("CACHE CASAS FAILED\n  " + "\n  ".join(bad))
        return 1
    print("CACHE CASAS OK: the same town built, built and kept, and read back\n  " + "\n  ".join(got[0][1][w] for w in WANT))
    return 0


if __name__ == "__main__":
    sys.exit(main())
