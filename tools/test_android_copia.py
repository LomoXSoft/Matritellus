"""python -m unittest tools.test_android_copia (sin iniciar Godot)."""
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

from tools import android_copia as android


class AndroidImportTest(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.cache = self.root / ".godot" / "imported"
        self.cache.mkdir(parents=True)
        (self.root / "assets").mkdir()

    def texture(self, name, quality, output="", mode=2):
        imp = self.root / "assets" / (name + ".png.import")
        suffix = "." + output if output else ""
        file = name + suffix + ".ctex"
        imp.write_text(
            f'importer="texture"\npath{suffix}="res://.godot/imported/{file}"\n'
            f'[params]\ncompress/mode={mode}\ncompress/high_quality={quality}\n',
            encoding="utf8")
        (self.cache / file).write_bytes(b"fixture")
        return imp

    def test_compact_maps_keep_colour_and_existing_limits(self):
        import struct
        root = self.root / "assets/texturas/stone"
        root.mkdir(parents=True)
        for key, limit in [("color", 0), ("normal", 0), ("arm", 256)]:
            (root / (key + ".jpg.import")).write_text(
                f'importer="texture"\npath.etc2="res://.godot/imported/{key}.ctex"\n'
                f'[params]\ncompress/mode=2\nprocess/size_limit={limit}\n', encoding="utf8")
            (self.cache / (key + ".ctex")).write_bytes(struct.pack("<4s3I", b"GST2", 1, 512, 512))
        self.assertEqual(android._compact_maps(self.root), 1)
        self.assertEqual(android._compact_maps(self.root), 0)
        self.assertIn("size_limit=0", (root / "color.jpg.import").read_text())
        self.assertIn("size_limit=256", (root / "arm.jpg.import").read_text())
        self.assertEqual(len(android._check_compact_maps(self.root)), 2)
        (self.cache / "normal.ctex").write_bytes(struct.pack("<4s3I", b"GST2", 1, 1024, 1024))
        with self.assertRaisesRegex(ValueError, "GST2"):
            android._check_compact_maps(self.root)

    def test_mobile_outputs(self):
        self.texture("ui", "false", mode=0)
        self.texture("foto", "false", "etc2")
        sign = self.texture("rotulo", "true", "astc")
        self.assertEqual(android._pending_mobile_textures(self.root), [])
        (self.cache / "rotulo.astc.ctex").unlink()
        self.assertEqual(android._pending_mobile_textures(self.root), [sign])

    @patch.object(android.subprocess, "run")
    def test_reimports_only_invalid_outputs(self, run):
        self.texture("foto", "false", "etc2")
        self.texture("rotulo", "true")
        run.return_value.returncode = 0

        def import_once(*args, **kwargs):
            if run.call_count == 2:
                self.assertFalse((self.cache / "rotulo.ctex").exists())
                self.assertTrue((self.cache / "foto.etc2.ctex").exists())
                self.texture("rotulo", "true", "astc")
            return run.return_value

        run.side_effect = import_once
        android._import_mobile(self.root)
        self.assertEqual(run.call_count, 2)

    @patch.object(android.subprocess, "run")
    def test_stops_before_export_on_unresolved_format(self, run):
        self.texture("rotulo", "true", "etc2")
        run.return_value.returncode = 0
        with self.assertRaisesRegex(SystemExit, "1 textures"):
            android._import_mobile(self.root)
        self.assertEqual(run.call_count, 2)
