"""Check the Android and desktop place manifests without launching Godot."""
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

from tools.caches_envio import expected_places, expected_streets


PROJECT = Path(__file__).resolve().parents[1] / "godot"
EXTRA = {
    "_build_" + name for name in (
        "masahorro", "mercamona", "hostal", "maxiprecio", "pisacastana",
        "optica", "tetoqa", "camponuevo", "cementerio", "ferial", "avenida_norte",
    )
}


class ShippedPlacesTest(unittest.TestCase):
    def test_mobile_shells_have_world_steps(self):
        desktop = expected_places(PROJECT)
        android = expected_places(PROJECT, movil=True)
        self.assertEqual(len(desktop), 41)
        streets = expected_streets(PROJECT)
        self.assertEqual(len(streets), 88)
        self.assertNotIn("_street_calle_labradores__puntas", streets)
        self.assertNotIn("_street_san_rafael__placas", streets)
        self.assertNotIn("_street_salida_villacanas__campo", streets)
        self.assertEqual(android - desktop, EXTRA | streets)
        self.assertTrue(desktop < android)
        world = (PROJECT / "scripts/world.gd").read_text("utf8")
        for name in EXTRA:
            with self.subTest(name=name):
                self.assertIn(f"func {name}(", world)
                self.assertIn(f", {name}]", world)

    def test_street_manifest_rejects_stale_exclusions_and_duplicates(self):
        with TemporaryDirectory() as tmp:
            scripts = Path(tmp) / "scripts"
            scripts.mkdir()
            (scripts / "sitios_cache.gd").write_text(
                'const STREETS := ["calle"]\nconst STREET_LIVE := ["_street_calle__farolas"]', encoding="utf8")
            for parts, reason in [('["otro"]', "STREET_LIVE"), ('["a", "a"]', "PARTS")]:
                (scripts / "calle.gd").write_text(
                    f'const PARTS := {parts}\nfor which: String in PARTS:', encoding="utf8")
                with self.assertRaisesRegex(ValueError, reason):
                    expected_streets(Path(tmp))

    def test_duplicate_between_groups_rejected(self):
        with TemporaryDirectory() as tmp:
            project = Path(tmp)
            (project / "scripts").mkdir()
            source = (PROJECT / "scripts/sitios_cache.gd").read_text("utf8")
            source = source.replace('"_build_ferial":', '"_build_hostal":')
            (project / "scripts/sitios_cache.gd").write_text(source, encoding="utf8")
            with self.assertRaisesRegex(ValueError, "MOBILE_ONLY"):
                expected_places(project, movil=True)
