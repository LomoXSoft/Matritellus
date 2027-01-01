"""Arranque Android. Ejecutar python -m unittest tools.test_inicio_android"""
import re
import unittest

from tools.test_precarga_pc import PROJECT, resources


class AndroidStartTest(unittest.TestCase):
    def test_only_initial_android_scene_changes(self):
        project = (PROJECT / 'project.godot').read_text('utf8')
        self.assertIn('run/main_scene.android="res://inicio_android.tscn"', project)
        self.assertIn('run/main_scene="res://main.tscn"', project)
        travel = (PROJECT / 'scripts/viaje.gd').read_text('utf8')
        self.assertIn('res://main.tscn', travel)
        self.assertNotIn('res://inicio_android.tscn', travel)

    def test_boot_has_no_game_dependencies(self):
        scene = (PROJECT / 'inicio_android.tscn').read_text('utf8')
        self.assertEqual(re.findall(r'path="res://([^"]+)"', scene), ['scripts/inicio_android.gd'])
        # A preload here makes Main::start compile the dependency tree again.
        script = (PROJECT / 'scripts/inicio_android.gd').read_text('utf8')
        self.assertEqual(re.findall(r'\bpreload\("res://([^"]+)"\)', script),
                         ['assets/intro/lomo_games.png'])
        self.assertLess(script.index('await RenderingServer.frame_post_draw'),
                        script.index('ResourceLoader.load_threaded_request'))

    def test_background_loader_keeps_nested_assets_on_main_thread(self):
        script = (PROJECT / 'scripts/inicio_android.gd').read_text('utf8')
        deps = 'scripts/recursos_inicio.gd'
        self.assertLess(script.index(f'load("res://{deps}")'),
                        script.index('ResourceLoader.load_threaded_request'))
        project = (PROJECT / 'project.godot').read_text('utf8')
        autoloads = re.findall(r'="\*res://([^"]+\.gd)"', project)
        missing = resources(['scripts/game.gd']) - resources(autoloads) - resources([deps])
        self.assertFalse(missing, f'Check new nested dependencies before export: {missing}')


if __name__ == '__main__':
    unittest.main()
