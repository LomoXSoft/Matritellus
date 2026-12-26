"""Pruebas offline con procesos simulados y PCK sintéticos. Ninguna invoca Godot."""
from pathlib import Path
from tempfile import TemporaryDirectory
from types import SimpleNamespace
from unittest.mock import patch
import hashlib
import importlib.util
import io
import json
import os
import struct
import tarfile
import zipfile
import sys
import unittest

if not __package__ and not Path(__file__).with_name('tablas_movil.py').exists():
    sys.path.insert(0,str(Path(__file__).resolve().parents[1]))

if __package__:
    from . import tablas_pc as pc, prepara_pc as desktop
else:
    import tablas_pc as pc, prepara_pc as desktop

t = pc.tables
HERE = Path(__file__).resolve().parent
REPO = next(p for p in HERE.parents if (p/'godot/project.godot').is_file())
RC = HERE/'verifica_rc.py'
if not RC.exists():
    RC = REPO/'tools/verifica_rc.py'


def verification_module():
    spec = importlib.util.spec_from_file_location('pc_index',RC)
    module = importlib.util.module_from_spec(spec)
    fake = dict(android_copia=SimpleNamespace(ROOT=REPO), caches_envio=SimpleNamespace(), tablas_movil=t)
    with patch.dict(sys.modules,fake):
        spec.loader.exec_module(module)
    return module


def synthetic_pck(payload, *, bad_offset=False, flags=0):
    stream = io.BytesIO()
    stream.write(bytes(112))
    directory = bytearray(struct.pack('<I', len(payload)))
    for key, raw in payload.items():
        name = key.encode()
        offset = stream.tell()-112
        if bad_offset:
            offset += 2**40
        directory += struct.pack('<I',len(name)) + name
        directory += struct.pack('<QQ16sI',offset,len(raw),hashlib.md5(raw).digest(),flags)
        stream.write(raw)
    position = stream.tell()
    stream.write(directory)
    stream.seek(0)
    stream.write(struct.pack('<4s5I2Q',b'GDPC',4,4,7,2,2,112,position))
    stream.seek(0)
    return stream


class Tables(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rc = verification_module()

    def setUp(self):
        tmp = TemporaryDirectory(dir=HERE)
        self.addCleanup(tmp.cleanup)
        env=patch.dict(os.environ,MATRI_BAKE_APPDATA='')
        env.start()
        self.addCleanup(env.stop)
        self.root = Path(tmp.name)
        self.project = self.root/'dist/_build/pc_q1234567/godot'
        self.src = self.root/'godot/scripts'
        self.out = self.project/'envio'
        self.src.mkdir(parents=True)
        self.out.mkdir(parents=True)
        (self.project/'scripts').mkdir()
        for name,key in t.TABLES.items():
            text = 'extends RefCounted\nconst '+key+' := {"entry":1}\n'
            (self.src/(name+'.gd')).write_text(text,'utf8')
            (self.project/'scripts'/(name+'.gd')).write_text(text,'utf8')
        (self.project/pc.STAMP).write_bytes(b'EXPORT-pc-stamp\n')
        (self.project/pc.KEYS).write_bytes(b'pre-bake')
        self.rows = {}
        self.calls = []
        for obj,key,value in [(t,'ROOT',self.root),(t,'__file__',str(REPO/'tools/tablas_movil.py')),
                              (t.subprocess,'run',self.fake_engine)]:
            guard = patch.object(obj,key,value)
            guard.start()
            self.addCleanup(guard.stop)

    def fake_engine(self,args,*,stdout,env,**kwargs):
        self.assertEqual(args[0],'fake')
        self.assertEqual(Path(env['APPDATA']),self.project.parent)
        tmp = Path(args[args.index('--path')+1])
        self.assertEqual(tmp.parent,self.project.parent)
        self.calls.append(args[-1])
        for name,key in t.TABLES.items():
            data = b'table_'+name.encode()
            if args[-1]=='--compile':
                self.rows[name]=[1,len(data),617,pc.sha(data)]
                (tmp/'envio'/(name+'.tab')).write_bytes(data)
            else:
                self.assertIn(t.declaration(name,self.rows[name]),(tmp/(name+'.gd')).read_text('utf8'))
            stdout.write(f'tables: {name} [1, {len(data)}, 617, ok]\n')
        (tmp/'manifest.json').write_text(json.dumps(self.rows),'utf8')
        stdout.write('tables: all 0 ms\n')

    def write_pc_fingerprints(self,project):
        self.assertEqual(self.calls,['--compile','--verify'])
        self.assertTrue((project/'envio/casas_calles.tab').exists())
        self.assertIn('static var HOUSES:',(project/'scripts/casas_calles.gd').read_text('utf8'))
        self.calls.append('fingerprints')
        (project/pc.KEYS).write_bytes(b'PC1|EXPORT-pc-stamp|'+b'0'*64+b'|'+b'a'*64+b'\n')

    def build(self):
        expected=pc.prepare(self.project,'fake',self)
        self.assertEqual(self.calls,['--compile','--verify','fingerprints'])
        pc.verify_copy(self.project,expected)
        return expected,self.payload()

    def payload(self):
        payload = {p.relative_to(self.project).as_posix():p.read_bytes() for p in self.out.rglob('*') if p.is_file()}
        for name in t.TABLES:
            code=f'scripts/{name}.gdc'
            payload[code]=b'GDSC'+name.encode()
            payload[code[:-1]+'.remap']=f'[remap]\n\npath="res://{code}"\n'.encode()
        for key in ('envio/ground.cache','envio/suelo.cache','envio/matojos.cache','data/map.json',
                    'data/camunas/map.json','project.binary','data/aceras_enlaces.json','data/medianeras.json',
                    'data/aceras_repaso.json','data/aceras_suelos.json','data/misiones.json','scripts/luces_real.gdshader'):
            payload[key]=b'data'
        for key,prefix in self.rc.new_assets():
            payload[key+'.import']=b'import'
            payload[prefix+'fixture']=b'payload'
        for name in self.rc.SCRIPTS:
            payload[f'scripts/{name}.gdc']=b'GDSC'
        for name in self.rc.IMAGES:
            payload[f'assets/{name}/icon']=b'icon'
        return payload

    def check(self,payload,expected=None):
        positions={}
        stream=synthetic_pck(payload)
        records=self.rc.index(stream,desktop_offsets=positions)
        pc.verify_pck(stream,records,positions,expected)

    @staticmethod
    def house_blob(stamp='EXPORT-pc-stamp', version='1.2.3', renderer='forward_plus'):
        key='|'.join(('MATRITELLUS-CASAS-2','envio',stamp,version,'4.7.2-stable (official)',renderer,
                      hashlib.md5(b'data').hexdigest(),'128.0','512.0','packed','yeso128','{}')).encode()
        body=struct.pack('<4I4s2I',27,1,4,3,b'key\0',4,len(key))+key+bytes((-len(key))%4)
        head=struct.pack('<I',len(body))+body+bytes(300000)
        idx=struct.pack('<4I4s2I20s',27,4,4,4,b'mark',4,19,b'MATRITELLUS-CASAS-2')
        for field in (b'cells',b'fine',b'houses'):
            idx+=struct.pack('<II',4,len(field))+field+bytes((-len(field))%4)+struct.pack('<II',27,0)
        return head+struct.pack('<I',len(idx))+idx+struct.pack('<Q',len(head))

    def make_sites(self):
        source = (REPO/'godot/scripts/sitios_cache.gd').read_bytes()
        for directory in (self.src, self.project/'scripts'):
            path = directory/'sitios_cache.gd'
            if not path.exists():
                path.write_bytes(source)
            self.assertEqual(path.read_bytes(),source)
            (directory/'aspecto.gd').write_bytes((REPO/'godot/scripts/aspecto.gd').read_bytes())
        self.assertIn(b'const VERSION := 3\n', source.replace(b'\r\n',b'\n'))
        self.assertIn(b'const BUILD_FLAGS := ["--colores-sueltos", "--cajas-viejas", "--todo", "--sin-medias"]', source)
        seed = self.house_blob()
        house_key = seed[32:32+struct.unpack_from('<I',seed,28)[0]]
        key = hashlib.md5(b'|'.join([b'3',house_key,b'forward_plus',b'',b'',b'',b'',pc.look_stamp()])).hexdigest()

        def string(s):
            return struct.pack('<II',4,len(s))+s.encode()+bytes(-len(s)%4)

        folder = self.project/pc.SITES
        folder.mkdir()
        names = pc.expected_places(self.project)
        self.assertEqual(len(names),41)
        self.assertFalse(names & {'_build_hostal','_build_masahorro','_build_mercamona'})
        for name in names:
            header = (struct.pack('<II',27,7)+string('v')+struct.pack('<II',2,3)+string('key')+string(key)
                      +string('step')+string(name)+string('build_us')+struct.pack('<II',2,10)
                      +string('rs')+struct.pack('<II',2,256)+string('hash')+struct.pack('<II',2,1)
                      +string('fp')+struct.pack('<II',27,0))
            payload = bytes.fromhex('28b52ffd') + b'fixture'
            (folder/(name+'.cache')).write_bytes(struct.pack('<I',len(header))+header+struct.pack('<I',len(payload))+payload)

    def test_release_content(self):
        _, payload = self.build()
        music = next(k for k in payload if k.startswith('.godot/imported/desfile_reyes.ogg-'))
        for key in ('scripts/luces_real.gdshader', 'data/medianeras.json', 'data/aceras_repaso.json',
                    'data/aceras_suelos.json', 'data/misiones.json', music, 'assets/diario/olivas.png.import'):
            with self.subTest(key=key), self.assertRaisesRegex(ValueError, 'missing'):
                self.check({k:v for k,v in payload.items() if k != key})
        with self.assertRaisesRegex(ValueError, 'test data'):
            self.check(payload | {'scripts/prueba_navidad.gdc': b'GDSC'})

    def test_house_seed(self):
        (self.src.parent/'project.godot').write_text('config/version="1.2.3"\n','utf8')
        (self.src.parent/'data').mkdir()
        (self.src.parent/'data/map.json').write_bytes(b'data')
        seed=self.project/pc.HOUSES
        seed.write_bytes(self.house_blob())
        self.make_sites()
        expected,payload=self.build()
        self.check(payload,expected)
        self.check(payload)
        with self.assertRaisesRegex(ValueError,'Obsolete PC receipt'):
            self.check({k:v for k,v in payload.items() if k!=pc.HOUSES})
        for bad in [self.house_blob('old-pc'),self.house_blob(version='1.2.2'),
                    self.house_blob(renderer='mobile'),seed.read_bytes()[:-1],b'']:
            with self.assertRaises(ValueError):
                self.check(payload | {pc.HOUSES:bad})
        with self.assertRaisesRegex(ValueError,'Incompatible PC house key'):
            self.check(payload | {'data/map.json':b'other'})
        invalid=seed.read_bytes().replace(b'mark',b'xxxx')
        with self.assertRaisesRegex(ValueError,'Invalid PC house index'):
            self.check(payload | {pc.HOUSES:invalid})
        positions={}
        stream=synthetic_pck(payload)
        records=self.rc.index(stream,desktop_offsets=positions)
        stream.seek(positions[pc.HOUSES]+270000)
        stream.write(b'X')
        with self.assertRaisesRegex(ValueError,'PCK data mismatch'):
            pc.verify_pck(stream,records,positions)
        with seed.open('r+b') as f:
            f.seek(270000)
            f.write(b'X')
        with self.assertRaisesRegex(ValueError,'Obsolete PC receipt'):
            self.check(payload | {pc.HOUSES:seed.read_bytes()})
        with self.assertRaisesRegex(ValueError,'Changed PC fingerprint'):
            pc.verify_copy(self.project,expected)

    def test_sites_and_keep(self):
        (self.src.parent/'project.godot').write_text('config/version="1.2.3"\n','utf8')
        (self.src.parent/'data').mkdir()
        (self.src.parent/'data/map.json').write_bytes(b'data')
        (self.project/pc.HOUSES).write_bytes(self.house_blob())
        self.make_sites()
        expected,payload=self.build()
        self.check(payload)
        names=json.loads(expected)['sites']
        self.assertEqual(len(names),41)
        plaza=pc.SITES+'_build_plaza.cache'
        original=payload[plaza]
        self.assertEqual(names[plaza],pc.sha(original))
        # A stale renderer, step or format must be rejected even if the package
        # just received a matching SHA-256 receipt and a new PCK index.
        for bad in (original[:28]+struct.pack('<I',4)+original[32:],
                    original[:52]+b'!'+original[53:],payload[pc.SITES+'_build_paseo.cache']):
            changed=json.loads(expected)
            changed['sites'][plaza]=pc.sha(bad)
            manifest=(json.dumps(changed,sort_keys=True,separators=(',',':'))+'\n').encode()
            with self.assertRaisesRegex(ValueError,'Incompatible PC site'):
                self.check(payload | {plaza:bad,pc.RECEIPT:manifest})
        for wrong in [b'',original[:-1],original[:-1]+b'!',payload[pc.SITES+'_build_paseo.cache'],
                      original.replace(b'_build_plaza',b'_build_other'),original[:52]+b'!' + original[53:]]:
            with self.assertRaises(ValueError):
                self.check(payload | {plaza:wrong})
        positions={}
        f=synthetic_pck(payload)
        records=self.rc.index(f,desktop_offsets=positions)
        f.seek(positions[plaza]+len(original)-1)
        f.write(b'!')
        with self.assertRaisesRegex(ValueError,'PCK data mismatch'):
            pc.verify_pck(f,records,positions)
        for extra in [pc.SITES+'_build_hostal.cache',plaza.upper()]:
            with self.assertRaisesRegex(ValueError,'wrong site set'):
                self.check(payload | {extra:original})
        with self.assertRaisesRegex(ValueError,'wrong site set'):
            self.check({k:v for k,v in payload.items() if k!=plaza})
        with self.assertRaisesRegex(ValueError,'wrong site set'):
            self.check({k:v for k,v in payload.items() if not k.startswith(pc.SITES)})
        receipt=json.loads(expected)
        del receipt['sites']
        with self.assertRaisesRegex(ValueError,'Obsolete PC receipt'):
            self.check(payload | {pc.RECEIPT:json.dumps(receipt,sort_keys=True,separators=(',',':')).encode()+b'\n'})
        (self.project/plaza).write_bytes(original[:-1]+b'!')
        with self.assertRaisesRegex(ValueError,'Changed PC fingerprint'):
            pc.verify_copy(self.project,expected)
        (self.project/plaza).unlink()
        with self.assertRaisesRegex(ValueError,'Wrong PC bake site set'):
            pc.verify_copy(self.project,expected)

    def test_scratch_isolated(self):
        for path in [self.root/'godot', self.root/'logs/fake/godot', self.root/'dist/_android/godot',
                     self.root/'dist/_build/pc_short/godot',self.project.parent/'other']:
            with self.assertRaisesRegex(ValueError,'temporal'):
                t.pack(path,'fake',desktop=True)
        with self.assertRaisesRegex(ValueError,'exportación'):
            t.pack(self.project,'fake')
        (self.out/'loc.tab').write_bytes(b'old')
        with self.assertRaisesRegex(ValueError,'ya contiene'):
            t.pack(self.project,'fake',desktop=True)
        self.assertFalse(self.calls)

    def test_hardlink_rejected(self):
        try:
            (self.root/'other').hardlink_to(self.project/'scripts/loc.gd')
        except OSError:
            self.skipTest('Filesystem has no hard links')
        with self.assertRaisesRegex(ValueError,'independiente'):
            t.pack(self.project,'fake',desktop=True)
        self.assertFalse(self.calls)

    def test_compile_cancelled(self):
        with patch.object(t.subprocess,'run',side_effect=KeyboardInterrupt):
            with self.assertRaises(KeyboardInterrupt):
                pc.prepare(self.project,'fake',self)
        self.assertEqual(list(self.out.glob('*.tab')),[])
        self.assertFalse((self.project/pc.RECEIPT).exists())
        self.assertEqual((self.project/'scripts/loc.gd').read_bytes(),(self.src/'loc.gd').read_bytes())

    def test_export_archive_and_recheck(self):
        # Real fingerprint generator and verifier. Only the engine and unrelated assets are simulated.
        spec=importlib.util.spec_from_file_location('offline_cache',REPO/'tools/caches_envio.py')
        cache=importlib.util.module_from_spec(spec)
        spec.loader.exec_module(cache)
        source=self.src.parent
        for directory in ('assets','data','.godot/imported'):
            (source/directory).mkdir(parents=True)
        for key in ('.godot/.gdignore','.godot/global_script_class_cache.cfg',
                    '.godot/uid_cache.bin','data/map.json','data/aceras_suelos.json','data/aceras_esquinas_pisar.json','data/medianeras.json','project.godot'):
            (source/key).write_bytes(b'fixture')
        (source/'export_presets.cfg').write_text((REPO/'godot/export_presets.cfg').read_text('utf8'),'utf8')
        for name in set(cache.PC_HOUSE_SCRIPTS) - set(t.TABLES):
            (self.src/(name+'.gd')).write_bytes(b'fixture')
        (self.src/'lotes.gd').write_bytes(b'const CACHE_SCRIPTS := ["casas"]')
        (source/'project.godot').write_text('config/version="1.2.3"\n', 'utf8')
        (source/'data/map.json').write_bytes(b'data')
        for name in ('sitios_cache.gd','aspecto.gd'):
            (self.src/name).write_bytes((REPO/'godot/scripts'/name).read_bytes())
        originals={p.name:p.read_bytes() for p in self.src.glob('*.gd')}
        old=[]
        def bake(project,mobile,interiores,casas,sitios):
            self.assertTrue(casas and sitios)
            self.assertTrue(interiores and not mobile)
            self.project=project
            self.out=project/'envio'
            self.out.mkdir()
            (project/pc.STAMP).write_bytes(b'EXPORT-pc-stamp')
            for name in ('ground.cache','interiores.rect','tomasa.foto','pili.foto'):
                (self.out/name).write_bytes(b'data')
            (project/pc.HOUSES).write_bytes(self.house_blob())
            self.make_sites()
            cache.write_pc_fingerprints(project)
            old.append((project/pc.KEYS).read_bytes())
        def engine(args):
            self.assertEqual(self.calls,['--compile','--verify'])
            self.assertNotEqual(old[-1],(self.project/pc.KEYS).read_bytes())
            payload=self.payload()
            names=desktop.catalog((HERE/'actores_pc.gd').read_text('utf8')).values()
            for name in [desktop.BOOT,desktop.PACK,desktop.GAME,desktop.TRIP,*names]:
                payload[name+'c']=b'GDSC'
                payload[name+'.remap']=b'redirect'
            for scene in ('inicio_pc','main'):
                payload[scene+'.tscn.remap']=b'redirect'
            dest=Path(args[-1])
            dest.write_bytes(b'program')
            (dest.parent/'Matritellus.pck').write_bytes(synthetic_pck(payload).read())
            return 'exported'
        modules={'verifica_rc':self.rc, 'caches_envio':cache, 'actores_pc':SimpleNamespace(),
                 'actores_pc.prepara_pc':desktop, 'actores_pc.tablas_pc':pc}
        generated={desktop.GAME:'game',desktop.BOOT:'boot',desktop.PACK:'pack'}
        with patch.dict(sys.modules,modules),patch.object(cache,'make',bake),patch.object(desktop,'plan',return_value=generated), \
                patch.object(self.rc,'DIST',self.root/'dist'),patch.object(self.rc,'radio',lambda names,read:None):
            for preset in desktop.PC:
                self.calls.clear()
                linux=preset=='Linux'
                dest=self.root/'dist'/('Matritellus-Linux' if linux else 'Matritellus')
                dest.mkdir()
                desktop.export_pc(self.root,dest,preset,'fake',engine,houses=True)
                self.assertFalse(self.project.exists())
                self.assertEqual(originals,{p.name:p.read_bytes() for p in self.src.glob('*.gd')})
                packed=(dest/'Matritellus.pck').read_bytes()
                seed=desktop.seed_path(dest,preset).read_bytes()
                for stale in (False,True):
                    pck=packed+b'old' if stale else packed
                    if linux:
                        files={'Matritellus.pck':pck,'ground.cache':seed,'instalar.sh':b'install',
                               'desinstalar.sh':b'uninstall','Matritellus.x86_64':b'game','icon.png':b'icon'}
                        with tarfile.open(dest.parent/'Matritellus-Linux.tar.gz','w:gz') as archive:
                            for key,value in files.items():
                                info=tarfile.TarInfo('Matritellus/'+key)
                                info.size=len(value)
                                info.mode=0o755
                                archive.addfile(info,io.BytesIO(value))
                    else:
                        with zipfile.ZipFile(dest.parent/'_build/payload.zip','w') as archive:
                            archive.writestr('Matritellus.pck',pck)
                            archive.writestr('_userdata/ground.cache',seed)
                            for key in ('Matritellus.exe','Matritellus.ico','Desinstalar.exe'):
                                archive.writestr(key,b'fixture')
                    if stale:
                        with self.assertRaisesRegex(ValueError,'Trailing data'):
                            self.rc.desktop(linux)
                    else:
                        self.assertIn('scripts/loc.gdc',self.rc.desktop(linux))

    def test_valid_export_and_keep(self):
        expected,payload=self.build()
        self.assertNotIn('sites',json.loads(expected))
        with self.assertRaisesRegex(ValueError,'wrong site set'):
            self.check(payload | {pc.SITES+'_build_plaza.cache':b'old'})
        self.check(payload,expected)
        self.check(payload)
        with self.assertRaisesRegex(ValueError,'Wrong export'):
            self.check(payload,b'stale')
        with self.assertRaisesRegex(ValueError,'ya contiene'):
            t.pack(self.project,'fake',desktop=True)

    def test_stale_sources_and_copy(self):
        expected,payload=self.build()
        (self.project/'scripts/loc.gd').write_bytes(b'obsolete')
        with self.assertRaisesRegex(ValueError,'Copia distinta'):
            pc.verify_copy(self.project,expected)
        (self.src/'loc.gd').write_bytes(b'changed')
        with self.assertRaisesRegex(ValueError,'Stale PC source'):
            self.check(payload)

    def test_missing_extra_or_corrupt_tables(self):
        expected,payload=self.build()
        for key in [pc.RECEIPT,'envio/loc_it.tab','scripts/loc_it.gdc','scripts/loc_it.gd.remap']:
            with self.assertRaises(ValueError):
                self.check({k:v for k,v in payload.items() if k!=key})
        for key,value in [('envio/extra.TAB',b'old'),('envio/loc_pt.tab',b'wrong'),
                          ('scripts/loc.gdc',b'invalid'), ('scripts/loc.gd.remap',b'wrong'),
                          (pc.STAMP,b'other'),(pc.KEYS,b'obsolete'),('envio/loc_ja.tab',b'')]:
            with self.assertRaises(ValueError):
                self.check(payload | {key:value})
        manifest=json.loads(expected)
        manifest['tables'].pop('loc_ja')
        with self.assertRaisesRegex(ValueError,'Incomplete'):
            self.check(payload | {pc.RECEIPT:json.dumps(manifest).encode()})

    def test_real_bytes_and_offsets(self):
        _,payload=self.build()
        positions={}
        f=synthetic_pck(payload)
        records=self.rc.index(f,desktop_offsets=positions)
        self.assertEqual(records,self.rc.index(synthetic_pck(payload)))
        f.seek(positions['envio/loc.tab'])
        f.write(b'X')
        with self.assertRaisesRegex(ValueError,'PCK data mismatch'):
            pc.verify_pck(f,records,positions)
        for kwargs in [dict(flags=1),dict(bad_offset=True)]:
            # Android sparse indexes use the path list without following offsets.
            self.assertEqual(records,self.rc.index(synthetic_pck(payload,**kwargs)))
            with self.assertRaisesRegex(ValueError,'desktop entry'):
                self.rc.index(synthetic_pck(payload,**kwargs),desktop_offsets={})

    def test_stale_payload(self):
        target=self.project/pc.STAMP
        pc.match_payload(io.BytesIO(target.read_bytes()),target)
        for value in [b'',b'new',target.read_bytes()+b'older']:
            with self.assertRaises(ValueError):
                pc.match_payload(io.BytesIO(value),target)


if __name__ == '__main__':
    unittest.main(verbosity=2)
