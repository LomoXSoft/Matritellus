"""Regresiones de la exportación de escritorio. python -m unittest tools.test_precarga_pc"""
from pathlib import Path
import os
import re
import tempfile
import unittest
from unittest.mock import patch

from tools import caches_envio


PROJECT = Path(__file__).resolve().parents[1] / 'godot'


def resources(scripts):
    """Follow literal script dependencies without loading any scene or asset."""
    pending = list(scripts)
    seen = set()
    assets = set()
    while pending:
        name = pending.pop()
        if name in seen:
            continue
        seen.add(name)
        source = (PROJECT / name).read_text('utf8')
        for line in source.splitlines():
            if line.lstrip().startswith('#'):
                continue
            for path in re.findall(r'''(?:\bpreload\s*\(\s*|^\s*extends\s+)["']res://([^"']+)["']''', line):
                if path.endswith('.gd'):
                    pending.append(path)
                else:
                    assets.add(path)
    return assets


class DesktopPreparationTest(unittest.TestCase):
    def test_indoor_bounds(self):
        names = sorted(caches_envio.INDOOR_SCRIPTS)
        self.assertIn('boyo_dentro', names)
        self.assertTrue(all((PROJECT / 'scripts' / (key + '.gd')).is_file() for key in names))
        log = f'dry plants: {len(names)} indoor bounds'
        with tempfile.TemporaryDirectory() as root:
            rooms = Path(root) / 'interiores.rect'
            payload = b'\0'.join(name.encode() for name in names)
            rooms.write_bytes(payload)
            caches_envio.verify_indoor_bounds(rooms, log)
            with self.assertRaises(RuntimeError):
                caches_envio.verify_indoor_bounds(rooms, 'dry plants: 15 indoor bounds')
            rooms.write_bytes(payload.replace(b'boyo_dentro', b'otro_dentro'))
            with self.assertRaisesRegex(RuntimeError, 'boyo_dentro'):
                caches_envio.verify_indoor_bounds(rooms, log)

    def test_nested_loads(self):
        # With Godot 4.7.2 these nested loads left seven objects on exit.
        config = (PROJECT / 'project.godot').read_text('utf8')
        autoloads = re.findall(r'="\*res://([^"]+\.gd)"', config)
        needed = resources(['scripts/game.gd']) - resources(autoloads)
        early = resources(['scripts/inicio_pc.gd'])
        self.assertFalse(needed - early, f'Review new threaded dependencies: {needed - early}')
        self.assertTrue(all((PROJECT / path).is_file() for path in early))

    def test_desktop_only(self):
        config = (PROJECT / 'project.godot').read_text('utf8')
        self.assertIn('run/main_scene="res://main.tscn"', config)
        self.assertIn('run/main_scene.precarga_pc="res://inicio_pc.tscn"', config)
        presets = (PROJECT / 'export_presets.cfg').read_text('utf8')
        enabled = set()
        for preset in re.split(r'^\[preset\.\d+\]$', presets, flags=re.M)[1:]:
            features = re.search(r'^custom_features="([^"]*)"', preset, re.M)
            if features and 'precarga_pc' in features[1].split(','):
                enabled.add(re.search(r'^platform="([^"]*)"', preset, re.M)[1])
        self.assertEqual(enabled, {'Windows Desktop', 'Linux'})

    def test_isolated_pc_export(self):
        with tempfile.TemporaryDirectory() as root, patch.dict(os.environ, MATRI_BAKE_APPDATA=''):
            project = Path(root) / 'godot'
            project.mkdir()
            with patch.object(caches_envio, '_make') as bake:
                caches_envio.make(project, False, interiores=True)
            profile, data = bake.call_args.args[-2:]
            self.assertEqual(Path(profile).parent, project.resolve().parent)
            self.assertTrue(data.is_relative_to(Path(profile)))
            self.assertFalse(Path(profile).exists())
            self.assertTrue(project.exists())


if __name__ == '__main__':
    unittest.main()
