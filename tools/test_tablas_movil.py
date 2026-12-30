from pathlib import Path
from tempfile import TemporaryDirectory
import hashlib
import json
import unittest
from unittest.mock import patch

from tools import tablas_movil as t


class TablesTest(unittest.TestCase):
    def test_house_table_preserves_roofs(self):
        prefix = 'extends RefCounted\n'
        table = 'const HOUSES := {\n "a": []\n}\n'
        roofs = '## Survey\nconst CUBIERTAS_REVISADAS := {"a": 1}\n'
        self.assertEqual(t.split_table(prefix + table + roofs, 'HOUSES'),
                         (prefix + roofs + '\n', table))
        with self.assertRaises(ValueError):
            t.split_table(prefix + table + roofs + 'func bad(): pass\n', 'HOUSES')

    def test_only_tail_dictionary(self):
        head = 'extends Node\nconst PRE := {}\n'
        table = 'const TX := {"hola": 3}\n'
        self.assertEqual(t.split_table(head + table, 'TX'), (head, table))
        for value in (head, head + table + "func example():\n\tpass\n", table + "const LOST := {}\n"):
            with self.assertRaises(ValueError):
                t.split_table(value, 'TX')

    def test_refuse_source_tree(self):
        with self.assertRaises(ValueError):
            t.pack(t.ROOT / 'godot', 'unused')

    def test_table_hash_and_source_hash(self):
        with TemporaryDirectory() as tmp, patch.object(t, 'ROOT', Path(tmp)):
            game = Path(tmp) / 'logs' / 'lab' / 'godot'
            source = Path(tmp) / 'godot' / 'scripts'
            source.mkdir(parents=True)
            (game / 'envio').mkdir(parents=True)
            (game / 'scripts').mkdir()
            manifest = {}
            for name, key in t.TABLES.items():
                text = 'extends Node\nconst ' + key + ' := {}\n'
                data = name.encode()
                values = [1, 5, 23, hashlib.sha256(data).hexdigest()]
                manifest[name] = values + [hashlib.sha256(text.encode()).hexdigest()]
                (game / 'envio' / (name + '.tab')).write_bytes(data)
                (source / (name + '.gd')).write_text(text, encoding='utf8')
                (game / 'scripts' / (name + '.gd')).write_text(
                    'extends Node\n' + t.declaration(name, values), encoding='utf8')
            (game.parent / 'tablas.json').write_text(json.dumps(manifest), encoding='utf8')
            t.verify(game)
            file = game / 'envio' / 'loc.tab'
            file.write_bytes(b'changed')
            with self.assertRaisesRegex(ValueError, 'Tabla distinta'):
                t.verify(game)
            file.write_bytes(b'loc')
            (source / 'loc.gd').write_text('extends Node\nconst TX := {"nueva": 1}\n', encoding='utf8')
            with self.assertRaisesRegex(ValueError, 'fuente'):
                t.verify(game)
