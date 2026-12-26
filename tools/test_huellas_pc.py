"""python -m unittest tools.test_huellas_pc"""
from pathlib import Path
import re
import tempfile
import unittest

from tools import caches_envio as cache
from tools.cache_casas_check import same_meshes


class MeshFingerprintTest(unittest.TestCase):
    a = 'lote_1 rot 0.0 far 0.0 mat ShaderMaterial fmt 45 n 10 verts 1234 attrs 567'
    b = 'lote_2 rot 0.5 far 5.0 mat Material fmt 78 n 11 verts 1234 attrs 890'
    stamp = "buildings: the merged meshes' fingerprint: 2 of them, "

    def test_only_order_changed(self):
        self.assertTrue(same_meshes([self.a, self.b], [self.b, self.a], self.stamp+'11', self.stamp+'22'))

    def test_bad_dump_or_conflicting_digest(self):
        original = [self.a, self.b]
        for rows in ([self.b], [self.b, self.b], [self.b, self.a+'1'], [self.b, '']):
            with self.subTest(rows=rows):
                self.assertFalse(same_meshes(original, rows, self.stamp+'11', self.stamp+'22'))
        self.assertFalse(same_meshes(original, original, self.stamp+'11', self.stamp+'22'))
        self.assertFalse(same_meshes(original, original[::-1], self.stamp+'11', ''))


class PCFingerprintsTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.project = Path(tmp.name)
        self.manifest = self.project / 'envio/huellas_pc.txt'
        for name in cache.PC_HOUSE_SCRIPTS:
            self.write('scripts/' + name + '.gd', name)
        self.write('scripts/lotes.gd', 'const CACHE_SCRIPTS := ["casas", "fachada_test"]')
        self.write('scripts/fachada_test.gd', 'facade')
        for name in ('data/map.json', 'data/aceras_suelos.json', 'data/aceras_esquinas_pisar.json', 'data/medianeras.json', 'assets/texturas/brick/set.json',
                     'assets/ies/bandera.png', 'scripts/sitios_cache.gd', 'scripts/plaza.gd'):
            self.write(name, name)
        self.write('envio/sello.txt', '20261219-pc-test')

    def write(self, name, text):
        file = self.project / name
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_text(text, encoding='utf8')

    def fingerprints(self):
        cache.write_pc_fingerprints(self.project)
        marker, stamp, houses, sites = self.manifest.read_text('utf8').strip().split('|')
        self.assertEqual(marker, 'PC1')
        self.assertEqual(stamp, (self.project / 'envio/sello.txt').read_text('utf8').strip())
        self.assertRegex(houses, r'^[0-9a-f]{64}$')
        self.assertRegex(sites, r'^[0-9a-f]{64}$')
        return houses, sites

    def test_hotfix_and_repack(self):
        before = self.fingerprints()
        self.write('envio/sello.txt', '20261220-pc-test')
        self.write('project.godot', 'config/version="0.5.7"')
        self.write('envio/ground.cache', 'regenerated')
        self.write('scripts/casas.gd', 'casas')
        self.assertEqual(self.fingerprints(), before)

    def test_house_inputs(self):
        previous = self.fingerprints()
        for name in ('scripts/casas_calles.gd', 'scripts/aceras_lotes.gd', 'scripts/world.gd', 'scripts/fachada_test.gd',
                     'assets/texturas/brick/set.json', 'data/map.json', 'envio/casas_calles.tab',
                     'data/medianeras.json', 'scripts/medianeras.gd', 'scripts/cuadros.gd',
                     'data/aceras_suelos.json', 'data/aceras_esquinas_pisar.json'):
            with self.subTest(name=name):
                self.write(name, 'changed')
                new = self.fingerprints()
                self.assertNotEqual(previous[0], new[0])
                previous = new

    def test_site_changes_keep_houses(self):
        previous = self.fingerprints()
        for name in ('scripts/plaza.gd', 'scripts/nuevo.gd', 'assets/ies/bandera.png'):
            with self.subTest(name=name):
                self.write(name, 'changed')
                new = self.fingerprints()
                self.assertEqual(previous[0], new[0])
                self.assertNotEqual(previous[1], new[1])
                previous = new
        (self.project / 'scripts/nuevo.gd').rename(self.project / 'scripts/otro.gd')
        self.assertNotEqual(self.fingerprints()[1], previous[1])

    def test_failure_does_not_keep_stale_manifest(self):
        self.fingerprints()
        self.write('envio/sello.txt', 'wrong|stamp')
        with self.assertRaises(ValueError):
            self.fingerprints()
        self.assertFalse(self.manifest.exists())
        self.write('envio/sello.txt', 'ok')
        self.fingerprints()
        (self.project / 'scripts/lotes.gd').unlink()
        with self.assertRaises(FileNotFoundError):
            self.fingerprints()
        self.assertFalse(self.manifest.exists())

    def test_includes_runtime_house_scripts(self):
        src = (cache.ROOT / 'godot/scripts/lotes.gd').read_text('utf8')
        declared = re.search(r'^const CACHE_SCRIPTS := \[(.*?)\]', src, re.M)
        self.assertIsNotNone(declared)
        scripts = cache.pc_house_scripts(cache.ROOT / 'godot')
        self.assertTrue(set(re.findall(r'"(\w+)"', declared[1])).issubset(scripts))
        self.assertTrue(all((cache.ROOT / 'godot/scripts' / (n + '.gd')).is_file() for n in scripts))


if __name__ == '__main__':
    unittest.main()
