"""Build the Android 4.7.2 template with non-indexed canvas polygons for Adreno.

Run python tools/android_canvas.py PATH_TO_GODOT_SOURCE 6 on a clean Godot
4.7.2-stable tree with ANDROID_HOME set, Android NDK r29 and SCons. First
run python misc/scripts/install_swappy_android.py in that tree.
Changes to the GLES3 driver: PolygonBuffers are drawn without indices,
(android_mallas.patch) the small static mesh buffers share 1 MB ones, and
(android_enlaces.patch) a uniform buffer about to be written is bound by hand.
Every GL buffer is a memory mapping of the process, Android allows 65530 of
them, and the town alone came to 64600: the next one failed inside the Adreno
driver. As for the binding: glBindBufferBase binds the general point too, and
the engine writes through it at once; LDPlayer's driver loses that (error 0x502,
bufferId==0), so its camera and lights never arrived and the 3D stood still.
Compile scene programs on first bind. Reuse the same program for zero or
more omni and spot lights to avoid recompiling the town at nightfall.
Rebase triangle indices in bulk when neighbouring parts are merged.
Optimize script execution and mesh creation for speed. Godot Memory uses
a pinned static mimalloc, leaving Android and plugin allocations untouched.
"""
from pathlib import Path
import hashlib
import os
import subprocess
import sys
import zipfile

MESHES = Path(__file__).with_name('android_mallas.patch')
BINDS = Path(__file__).with_name('android_enlaces.patch')       # (after MESHES)
PATCHES = (MESHES, BINDS, Path(__file__).with_name('android_escena_demanda.patch'),
           Path(__file__).with_name('android_luces.patch'),
           Path(__file__).with_name('android_indices.patch'),
           Path(__file__).with_name('android_velocidad.patch'),
           Path(__file__).with_name('android_nodos.patch'),
           Path(__file__).with_name('android_edificios.patch'),
           Path(__file__).with_name('android_memoria.patch'),
           Path(__file__).with_name('android_audio_qoa.patch'),
           Path(__file__).with_name('android_texturas_ram.patch'))
MI_REVISION = 'e84d276f0c867b7411002caac103343591dc974f'
MI_LICENSE = Path(__file__).with_name('mimalloc-LICENSE.txt')
MI_ASSET = 'assets/licenses/mimalloc.txt'
UPSTREAM = '9088855c87cfc4ad5d7bf4c019f80f573efa7dd1110556d246c5972001a698a5'
SETTINGS = ['platform=android', 'arch=arm64', 'target=template_release',
            'optimize=size', 'lto=none', 'debug_symbols=no', 'vulkan=no',
            'swappy=yes', 'openxr=no', 'module_glslang_enabled=no', 'module_openxr_enabled=no']
# Expand the small 2D index array once on polygon creation. Copy whole
# interleaved vertices including UVs, colors and skinning. The renderer
# already uses glDrawArraysInstanced for a PolygonBuffers with no EBO.
CHECKS = """\tif (!p_indices.is_empty()) {
\t\tERR_FAIL_COND_V(p_count < 0 || p_count > p_indices.size(), 0);
\t\tfor (int i = 0; i < p_count; ++i) {
\t\t\tERR_FAIL_INDEX_V(p_indices[i], vertex_count, 0);
\t\t}
\t}

"""
UPLOAD = """\t\tif (!p_indices.is_empty()) {
\t\t\tconst size_t bytes = size_t(stride) * sizeof(float);
\t\t\tVector<uint8_t> expanded;
\t\t\texpanded.resize(size_t(p_count) * bytes);
\t\t\tuint8_t *dst = expanded.ptrw();
\t\t\tconst uint8_t *src = polygon_buffer.ptr();
\t\t\tfor (int i = 0; i < p_count; ++i) {
\t\t\t\tmemcpy(dst + size_t(i) * bytes, src + size_t(p_indices[i]) * bytes, bytes);
\t\t\t}
\t\t\tpolygon_buffer = expanded;
\t\t\tpb.count = p_count;
\t\t}
\t\tGLES3::Utilities::get_singleton()->buffer_allocate_data(GL_ARRAY_BUFFER, pb.vertex_buffer, polygon_buffer.size(), polygon_buffer.ptr(), GL_STATIC_DRAW, "Polygon 2D vertex buffer");
\t}

"""


def allocator(root):
    dest = root / 'thirdparty/mimalloc'
    if not dest.exists():
        subprocess.run(['git', 'clone', '--depth', '1', '--branch', 'v2.5.6',
                        'https://github.com/microsoft/mimalloc.git', str(dest)], check=True)
    revision = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=dest, text=True).strip()
    if revision != MI_REVISION or subprocess.check_output(
            ['git', 'status', '--porcelain', '--', 'include', 'src', 'LICENSE'], cwd=dest):
        raise ValueError('Expected an unmodified mimalloc v2.5.6 checkout in ' + str(dest))
    if (dest / 'LICENSE').read_text('utf8') != MI_LICENSE.read_text('utf8'):
        raise ValueError('mimalloc notice mismatch')


def patch(root):
    allocator(root)
    path = root / 'drivers/gles3/rasterizer_canvas_gles3.cpp'
    source = path.read_text('utf8')
    if hashlib.sha256(source.encode()).hexdigest() != UPSTREAM:
        raise ValueError('Expected unmodified Godot 4.7.2-stable GLES3 canvas')
    head = source.index('RasterizerCanvasGLES3::request_polygon(')
    check = source.index('\tPolygonBuffers pb;', head)
    upload = source.index('\t\tGLES3::Utilities::get_singleton()->buffer_allocate_data(GL_ARRAY_BUFFER, pb.vertex_buffer', check)
    end = source.index('\tglBindVertexArray(0);', upload)
    path.write_text(source[:check] + CHECKS + source[check:upload] + UPLOAD + source[end:], 'utf8', newline='\n')
    # Fed with LF whatever the checkout made of it. Without the ceiling, git skips the patch of a folder inside
    # another repository and still says all went well: so what it should have left is looked for too.
    for changes in PATCHES:
        subprocess.run(['git', '-c', 'core.autocrlf=false', 'apply', '--whitespace=nowarn', '-'], cwd=root, check=True,
                       input=changes.read_bytes().replace(b'\r\n', b'\n'),
                       env=dict(os.environ, GIT_CEILING_DIRECTORIES=str(root.parent)))
    storage = root / 'drivers/gles3/storage'
    if 'QOA exclusive loop end' not in (root / 'scene/resources/audio_stream_wav.cpp').read_text('utf8'):
        raise ValueError('android_audio_qoa.patch was not applied')
    if 'matritellus/compact_textures' not in (root / 'scene/resources/compressed_texture.cpp').read_text('utf8'):
        raise ValueError('android_texturas_ram.patch was not applied')
    if not (storage / 'mesh_arena.h').exists() or '_mesh_buffer_add' not in (storage / 'mesh_storage.cpp').read_text('utf8'):
        raise ValueError('android_mallas.patch was not applied')
    for name, buffer in (('rasterizer_scene_gles3.cpp', 'p_ubo_buffer'), ('storage/particles_storage.cpp', 'p_particles->frame_params_ubo'),
                         ('rasterizer_canvas_gles3.cpp', 'state.canvas_instance_data_buffers[state.current_data_buffer_index].state_ubo')):
        if 'glBindBuffer(GL_UNIFORM_BUFFER, %s);' % buffer not in (root / 'drivers/gles3' / name).read_text('utf8'):
            raise ValueError('android_enlaces.patch was not applied to ' + name)
    if 'if (name == "SceneShaderGLES3")' not in (storage.parent / 'shader_gles3.cpp').read_text('utf8'):
        raise ValueError('android_escena_demanda.patch was not applied')
    if 'Android uses the light count uniforms' not in (storage.parent / 'rasterizer_scene_gles3.cpp').read_text('utf8'):
        raise ValueError('android_luces.patch was not applied')
    if 'D_METHOD("matritellus_rebase"' not in (root / 'scene/resources/surface_tool.cpp').read_text('utf8'):
        raise ValueError('android_indices.patch was not applied')
    for shape in ('box', 'drum', 'ball'):
        if f'D_METHOD("matritellus_{shape}"' not in (root / 'scene/resources/surface_tool.cpp').read_text('utf8'):
            raise ValueError('Missing SurfaceTool helper for ' + shape)


LIB = 'libgodot_android.so'
DEST = Path.home() / '.cache' / 'matritellus' / '4.7.2' / 'arm64-v8a'
ARM = 'jni/arm64-v8a/'


def build_id(blob):
    # GNU build ID survives Gradle stripping symbols in a release.
    prefix = bytes.fromhex('040000001400000003000000474e5500')
    start = blob.find(prefix, 0, 65536)
    if start < 0 or blob[:5] != b'\x7fELF\x02' or blob[18:20] != b'\xb7\x00':
        raise ValueError('Expected an Android arm64 ELF with a GNU build ID')
    start += len(prefix)
    return blob[start:start+20]


def recipe_hash():
    return hashlib.sha256(b''.join(p.read_bytes().replace(b'\r\n', b'\n') for p in (Path(__file__), MI_LICENSE, *PATCHES))).hexdigest()


def install(root):
    source = root / 'platform/android/java/lib/libs/release/arm64-v8a' / LIB
    data = source.read_bytes()
    if b'matritellus' not in data:
        raise ValueError('Not a Matritellus export template')
    print('Godot ARM64', build_id(data).hex())
    DEST.mkdir(parents=True, exist_ok=True)
    (DEST / LIB).write_bytes(data)
    (DEST / 'recipe.sha256').write_text(recipe_hash())


def template():
    recipe = DEST / 'recipe.sha256'
    if not recipe.exists() or recipe.read_text() != recipe_hash():
        raise ValueError('Build the GLES Android library with tools/android_canvas.py first')
    return (DEST / LIB).read_bytes()


def prepare(project, godot):
    data = template()
    build = project / 'android/build'
    if not build.exists():
        subprocess.run([godot, '--headless', '--path', str(project),
                        '--install-android-build-template', '--quit'], check=True)
    # Only the release library inside the disposable Android copy changes.
    aar = build / 'libs/release/godot-lib.template_release.aar'
    if not aar.resolve().is_relative_to(project.resolve()):
        raise ValueError('Expected a local Gradle template')
    temp = aar.with_suffix('.tmp')
    with zipfile.ZipFile(aar) as src:
        notice = MI_LICENSE.read_bytes().replace(b'\r\n', b'\n')
        if src.read(ARM + LIB) == data and MI_ASSET in src.namelist() and src.read(MI_ASSET) == notice:
            return
        with zipfile.ZipFile(temp, 'w') as dst:
            for entry in src.infolist():
                if entry.filename != MI_ASSET:
                    dst.writestr(entry, data if entry.filename == ARM + LIB else src.read(entry))
            dst.writestr(MI_ASSET, notice)
    temp.replace(aar)


if __name__ == '__main__':
    root = Path(sys.argv[1]).resolve(strict=True)
    patch(root)
    subprocess.run([sys.executable, '-m', 'SCons', *SETTINGS, '-j' + str(int(sys.argv[2]))],
                   cwd=root, env=dict(os.environ, BUILD_NAME='matritellus'), check=True)
    install(root)
