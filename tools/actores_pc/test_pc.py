"""Pruebas offline del empaquetador de PC. No inicia motores ni escribe en el proyecto."""
from pathlib import Path
from unittest.mock import Mock, patch
import os
import sys
import tempfile
import unittest

if not __package__ and not Path(__file__).with_name('tablas_movil.py').exists():
    sys.path.insert(0,str(Path(__file__).resolve().parents[1]))

if __package__:
    from . import prepara_pc as pc
else:
    import prepara_pc as pc

ROOT = next(p/'godot' for p in pc.HERE.parents if (p/'godot/project.godot').is_file())


def body(src, name):
    return src.split('func '+name+'(',1)[1].split('\nfunc ',1)[0]


class RealSources(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.sources = {f.relative_to(ROOT).as_posix(): f.read_text('utf8')
                       for f in (ROOT/'scripts').rglob('*.gd')}
        cls.new = pc.plan(cls.sources)
        cls.original = cls.sources[pc.GAME]
        cls.helper = cls.sources[pc.LOADER]

    def test_shared_catalogs(self):
        self.assertEqual(self.new, {})
        self.assertFalse((ROOT/pc.PACK).exists() or (ROOT/pc.BOOT).exists())
        self.assertTrue({'scripts/police.gd','scripts/xandro.gd','scripts/plaza.gd'} <= pc.shared_scripts())

    def test_graph(self):
        main, assets = pc.reachable(self.sources,[pc.GAME])
        later, media = pc.reachable(self.sources,pc.GROUPS)
        self.assertFalse(media-assets)
        self.assertFalse(main.intersection(pc.GROUPS))
        self.assertIn(pc.TRIP,main)
        self.assertIn('scripts/xandro.gd',later-main)
        self.assertIn('scripts/world.gd',main)

    def test_travel_contract(self):
        fn=body(self.original,'_setup_places_and_actors')
        self.assertIn('if MapData.town != "":',fn)
        self.assertEqual(fn.count('await preload("res://scripts/pueblo.gd").actors(self)'),1)
        self.assertIn('static func actors(',self.sources[pc.TRIP])

    def test_close_and_failure_contract(self):
        self.assertIn('_actor_code.finish()', body(self.original, '_exit_tree'))
        self.assertIn('_place_code.finish()', body(self.sources['scripts/world.gd'], '_notification'))
        self.assertIn('if _pending:\n\t\t_pending = false',body(self.helper,'finish'))
        self.assertEqual(self.helper.count('ResourceLoader.load_threaded_get('),1)
        self.assertIn('if _resource == null:\n\t\t\t_resource = load(_path)',body(self.helper,'scripts'))
        self.assertNotIn('user://',self.helper)

    def test_incompatible_sources(self):
        for key in [pc.LOADER, *pc.GROUPS, 'scripts/police.gd']:
            copy = self.sources.copy()
            del copy[key]
            with self.assertRaises(ValueError):
                pc.plan(copy)
        for hook in ['_actor_code.begin()', '_actor_code.scripts().PoliceS']:
            with self.assertRaises(ValueError):
                pc.plan(self.sources | {pc.GAME: self.original.replace(hook,'bad')})
        with self.assertRaisesRegex(ValueError,'Empty catalog'):
            pc.catalog('extends RefCounted')
        with self.assertRaisesRegex(ValueError,'Invalid actor'):
            pc.catalog(self.sources[next(iter(pc.GROUPS))]+'func _init(): pass\n')

    def test_worker_guard(self):
        for extra,problem in [('const Art = preload("res://new_texture.png")','Retain on the main thread'),
                              ('static func _static_init(): pass', 'worker initialization')]:
            copy=self.sources.copy()
            copy['scripts/xandro.gd']+='\n'+extra+'\n'
            with self.assertRaisesRegex(ValueError,problem):
                pc.plan(copy)

    def test_pck_manifest(self):
        files = ['main.tscn.remap','inicio_pc.tscn.remap','envio/huellas_pc.txt','envio/ground.cache']
        for name in pc.shared_scripts():
            files.extend([name+'c',name+'.remap'])
        records = {f:(5,b'') for f in files}
        pc.verify_records(records)
        for key in ('scripts/pueblo.gdc','scripts/guiones_vecinos.gd.remap','scripts/game.gdc','envio/ground.cache'):
            with self.assertRaisesRegex(ValueError,key):
                pc.verify_records(records | {key:(0,b'')})
        with self.assertRaisesRegex(ValueError,'Laboratory'):
            pc.verify_records(records | {'scripts/actores_pc_lab.gdc':(1,b'')})


class IsolatedWorkspace(unittest.TestCase):
    def setUp(self):
        tmp=tempfile.TemporaryDirectory(dir=pc.HERE)
        self.addCleanup(tmp.cleanup)
        self.src=Path(tmp.name)/'godot'
        self.scratch=Path(tmp.name)/'lab'
        self.scratch.mkdir()
        for d in ('assets','scripts','data','radio','shots','envio','.godot/imported','.godot/editor'):
            (self.src/d).mkdir(parents=True)
            (self.src/d/'example').write_text('example')
        for f in ('.godot/.gdignore','.godot/uid_cache.bin','.godot/global_script_class_cache.cfg',
                  'project.godot',pc.GAME):
            (self.src/f).write_text('original')
        (self.src/'export_presets.cfg').write_text((ROOT/'export_presets.cfg').read_text('utf8'),'utf8')
        env=patch.dict(os.environ,MATRI_BAKE_APPDATA='')
        env.start()
        self.addCleanup(env.stop)
        stub=patch.object(pc,'plan',return_value={pc.GAME:'converted',pc.PACK:'pack',pc.BOOT:'helper'})
        stub.start()
        self.addCleanup(stub.stop)

    def copy(self,preset='Windows Desktop',**args):
        return pc.project_copy(self.src,preset,self.scratch,**args)

    def tearDown(self):
        self.assertEqual([],list(self.scratch.iterdir()))
        self.assertEqual('original',(self.src/pc.GAME).read_text())
        self.assertEqual('example',(self.src/'envio/example').read_text())
        self.assertFalse((self.src/pc.PACK).exists())

    def test_seed(self):
        path=self.src/'envio/example'
        digest=pc.hashlib.md5(path.read_bytes()).digest()
        records={'envio/ground.cache':(path.stat().st_size,digest)}
        pc.verify_seed(records,path)
        with self.assertRaisesRegex(ValueError,'Stale ground'):
            pc.verify_seed({'envio/ground.cache':(7,b"0"*16)},path)

    def test_windows_linux(self):
        for preset in pc.PC:
            with self.copy(preset) as project:
                self.assertEqual((project/pc.GAME).read_text(),'converted')
                self.assertEqual((project/'.godot/imported/example').read_text(),'example')
                self.assertFalse(any((project/d).exists() for d in ['radio','shots','envio','.godot/editor']))
                (project/'assets/example').write_text('edited')
                self.assertEqual((self.src/'assets/example').read_text(),'example')

    def test_desktop_export(self):
        for preset in pc.PC:
            desktop=self.src.parent/preset
            desktop.mkdir()
            calls=[]
            def bake(project,mobile,interiores,casas,sitios):
                self.assertFalse(sitios)
                self.assertFalse(casas)
                self.assertFalse(mobile)
                self.assertTrue(interiores)
                self.assertEqual('converted',(project/pc.GAME).read_text())
                (project/'envio').mkdir()
                (project/'envio/ground.cache').write_bytes(b'floor')
                calls.append(project)
            def exporter(args):
                self.assertEqual(Path(args[3]),calls[0])
                self.assertEqual(args[4], '--export-pack' if preset == 'Windows Desktop' else '--export-release')
                self.assertEqual(args[5],preset)
                (desktop/'Matritellus.pck').write_bytes(b'pack')
                Path(args[6]).write_bytes(b'export')
                return 'done'
            rec={'envio/ground.cache':(5,pc.hashlib.md5(b'floor').digest())}
            modules={'caches_envio': Mock(make=bake),'verifica_rc': Mock(index=lambda f,**kwargs:rec)}
            with patch.dict(sys.modules,modules), patch.object(pc,'tablas_pc') as compact, patch.object(pc,'verify_records') as verify:
                pc.export_pc(self.src.parent,desktop,preset,'fake',exporter)
                verify.assert_called_once_with(rec)
                compact.prepare.assert_called_once_with(calls[0], 'fake', modules['caches_envio'])
                compact.verify_copy.assert_called_once_with(calls[0], compact.prepare.return_value)
                compact.verify_pck.assert_called_once()
                self.assertEqual(pc.seed_path(desktop,preset).read_bytes(),b'floor')
                self.assertFalse(calls[0].exists())
                pc.seed_path(desktop,preset).write_bytes(b'wrong')
                with self.assertRaisesRegex(ValueError,'Stale ground'):
                    pc.verify_export(desktop,preset)
                for failure in [lambda args:'ERROR: invalid script', Mock(side_effect=KeyboardInterrupt)]:
                    with self.assertRaises((RuntimeError,KeyboardInterrupt)):
                        pc.export_pc(self.src.parent,desktop,preset,'fake',failure)
                    self.assertFalse(calls[-1].exists())

    def test_abort(self):
        for reason in (InterruptedError,KeyboardInterrupt,SystemExit,RuntimeError):
            with self.assertRaises(reason):
                with self.copy() as project:
                    raise reason('abort')
            self.assertFalse(project.exists())
        state=iter((False,False,True))
        with self.assertRaises(InterruptedError):
            with self.copy(cancelled=lambda:next(state)):
                self.fail('unexpected export')

    def test_invalid_export(self):
        for wrong in ('Android','android','Unknown'):
            with self.assertRaisesRegex(ValueError,'Desktop only'):
                with self.copy(wrong): self.fail()
        with self.assertRaisesRegex(ValueError,'Insufficient space'):
            with self.copy(reserve=10**22): self.fail()
        with self.assertRaisesRegex(ValueError,'Edited while exporting'):
            with self.copy() as project: (project/pc.PACK).write_text('broken')
        with self.assertRaisesRegex(ValueError,'Separate PC workspace'):
            with pc.project_copy(self.src,'Linux',self.src/'sub'): self.fail()
        with patch.dict(os.environ,MATRI_BAKE_APPDATA='unsafe'), self.assertRaisesRegex(ValueError,'isolated profile'):
            with self.copy(): self.fail()

if __name__=='__main__':
    unittest.main(verbosity=2)
