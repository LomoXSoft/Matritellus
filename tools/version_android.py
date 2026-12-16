"""Use the Android preset for rebuilds and reserve a higher code for a new release."""
import re
from pathlib import Path


def version_code(version: str, presets: Path) -> int:
    parts = tuple(map(int, version.split('.')))
    major, minor, patch = parts
    base = max(1, major * 10000 + minor * 100 + patch)
    android = presets.read_text(encoding='utf8').partition('name="Android"')[2]
    name = re.search(r'^version/name="(\d+\.\d+\.\d+)"$', android, re.M)
    code = re.search(r'^version/code=(\d+)$', android, re.M)
    if not name or not code:
        raise ValueError('Check Android version/name and version/code in export_presets.cfg')
    previous = tuple(map(int, name[1].split('.')))
    if parts < previous:
        return base
    # RCs share the game's X.Y.Z. A replacement needs an explicit preset bump.
    return max(base, int(code[1]) + int(parts > previous))
