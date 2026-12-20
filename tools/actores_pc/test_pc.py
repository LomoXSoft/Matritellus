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
        cls.out = cls.new[pc.GAME]
        cls.helper = cls.new[pc.BOOT]
        cls.rows = pc.catalog(cls.new[pc.PACK])

    def test_scoped_rewrite(self):
        self.assertEqual(set(self.new), {pc.GAME, pc.PACK, pc.BOOT})
        self.assertEqual(self.original, (ROOT/pc.GAME).read_text('utf8'))
        self.assertFalse((ROOT/pc.PACK).exists() or (ROOT/pc.BOOT).exists())
        self.assertEqual(len(self.rows),91)
        self.assertIn('const VasileS = preload(', self.out)
        self.assertEqual(self.out.count('_actor_job.scripts.'), len(self.rows))
        restored = self.out.replace('_actor_job.scripts.', '')
        for name,path in self.rows.items():
            if name.startswith('Direct_'):
                restored = restored.replace(name+'.new(', f'preload("res://{path}").new(')
        def constructors(code):
            return [l for l in code.splitlines() if '.new(' in l and 'var _actor_job' not in l]
        self.assertEqual(constructors(restored), constructors(self.original))
        self.assertEqual(self.out.count('get_tree().quit(4)'), self.original.count('get_tree().quit(4)')+1)

    def test_graph(self):
        scripts = self.sources | self.new
        main, assets = pc.reachable(scripts,[pc.GAME])
        later, media = pc.reachable(scripts,[pc.PACK])
        trip,_ = pc.reachable(scripts,[pc.TRIP])
        self.assertIn('assets/diario/aplausos.wav',assets)
        self.assertFalse(media-assets)
        self.assertNotIn(pc.PACK,main)
        self.assertNotIn(pc.TRIP,main|later)
        self.assertIn('scripts/camunas_fiesta.gd',trip-main-later)
        self.assertIn('scripts/xandro.gd',later-main)
        self.assertIn('scripts/world.gd',main)
        self.assertFalse(any('edificios_pc' in p for p in scripts))

    def test_travel_contract(self):
        fn='_setup_places_and_actors'
        original=body(self.original,fn)
        current=body(self.out,fn)
        self.assertIn('if MapData.town != "":', current)
        self.assertEqual(current.count('await _actor_job.town.actors(self)'),1)
        self.assertEqual(current.split('await _actor_job.town.actors(self)')[0],
                         original.split('await preload("res://scripts/pueblo.gd").actors(self)')[0])
        self.assertIn('await _actor_job.town.actors(self)\n\t\treturn\n\tRecressS.prefetch()',current)
        self.assertIn('static func actors(',self.sources[pc.TRIP])
        self.assertIn('if not _actor_job.finish(MapData.town != "", 91):',self.out)
        self.assertIn('if travelling:\n\t\ttown = _loader.load(TOWN)',self.helper)
        self.assertIn('not town.can_instantiate()',self.helper)
        self.assertNotIn('static var',self.helper)

    def test_close_and_failure_contract(self):
        self.assertEqual(body(self.original,'_notification'),body(self.out,'_notification'))
        self.assertIn('get_tree().quit(3)',body(self.out,'_notification'))
        self.assertIn('_actor_job.close()\n\t_release_town()',body(self.out,'_exit_tree'))
        self.assertIn('while _actor_job.waiting():\n\t\t\t\tawait _board_frame()', self.out)
        self.assertIn('if not is_inside_tree() or is_queued_for_deletion():',self.out)
        self.assertIn('if not _pending:\n\t\treturn\n\t_pending = false',body(self.helper,'_take'))
        self.assertEqual(self.helper.count('_loader.load_threaded_get('),1)
        self.assertIn('_closed = true\n\t_take()\n\tscripts = null\n\ttown = null', body(self.helper,'close'))
        self.assertNotIn('_loader.load(',body(self.helper,'close'))
        self.assertIn('if scripts == null:\n\t\tscripts = _loader.load(PACK)',body(self.helper,'finish'))
        self.assertIn('if constants.size() != expected:',body(self.helper,'finish'))
        self.assertNotIn('user://',self.helper)

    def test_incompatible_sources(self):
        for extra in ('var hidden = PoliceS.new()', 'func f():\n\tpass # harmless\n\tvar c = PoliceS.new()'):
            with self.assertRaisesRegex(ValueError,'PoliceS'):
                pc.transform(self.original+'\n'+extra,self.rows)
        with self.assertRaises(ValueError):
            pc.transform(self.original.replace('const PoliceS =','const LostS ='), self.rows)
        with self.assertRaises(ValueError):
            pc.transform(self.out,self.rows)
        with self.assertRaisesRegex(ValueError,'external reference'):
            pc.plan({'other.gd':'func f(g): return g.XandroS.new()'} | self.sources)
        with self.assertRaisesRegex(ValueError,'Empty catalog'):
            pc.catalog('extends RefCounted')
        with self.assertRaisesRegex(ValueError,'Invalid actor'):
            pc.catalog(self.new[pc.PACK]+'func _init(): pass\n')

    def test_worker_guard(self):
        for extra,problem in [('const Art = preload("res://new_texture.png")','Retain on the main thread'),
                              ('static func _static_init(): pass', 'worker initialization')]:
            copy=self.sources.copy()
            copy['scripts/xandro.gd']+='\n'+extra+'\n'
            with self.assertRaisesRegex(ValueError,problem):
                pc.plan(copy)

    def test_pck_manifest(self):
        files = ['main.tscn.remap','inicio_pc.tscn.remap','envio/huellas_pc.txt','envio/ground.cache']
        for name in [pc.GAME, pc.TRIP, pc.BOOT,pc.PACK,*self.rows.values()]:
            files.extend([name+'c',name+'.remap'])
        records = {f:(5,b'') for f in files}
        pc.verify_records(records)
        for key in ('scripts/pueblo.gdc','scripts/actores_pc.gd.remap','scripts/game.gdc','envio/ground.cache'):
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
