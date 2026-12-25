"""Build the Android 4.7.2 template with non-indexed canvas polygons for Adreno.

Run python tools/android_canvas.py PATH_TO_GODOT_SOURCE 6 on a clean Godot
4.7.2-stable tree with ANDROID_HOME set, Android NDK r29 and SCons. First
run python misc/scripts/install_swappy_android.py in that tree.
Three changes to the GLES3 driver: PolygonBuffers are drawn without indices,
(android_mallas.patch) the small static mesh buffers share 1 MB ones, and
(android_enlaces.patch) a uniform buffer about to be written is bound by hand.
Every GL buffer is a memory mapping of the process, Android allows 65530 of
them, and the town alone came to 64600: the next one failed inside the Adreno
driver. As for the binding: glBindBufferBase binds the general point too, and
the engine writes through it at once; LDPlayer's driver loses that (error 0x502,
bufferId==0), so its camera and lights never arrived and the 3D stood still.
"""
from pathlib import Path
import hashlib
import os
import subprocess
import sys
import zipfile

MESHES = Path(__file__).with_name('android_mallas.patch')
BINDS = Path(__file__).with_name('android_enlaces.patch')       # (after MESHES)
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


def patch(root):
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
    for changes in (MESHES, BINDS):
        subprocess.run(['git', '-c', 'core.autocrlf=false', 'apply', '--whitespace=nowarn', '-'], cwd=root, check=True,
                       input=changes.read_bytes().replace(b'\r\n', b'\n'),
                       env=dict(os.environ, GIT_CEILING_DIRECTORIES=str(root.parent)))
    storage = root / 'drivers/gles3/storage'
    if not (storage / 'mesh_arena.h').exists() or '_mesh_buffer_add' not in (storage / 'mesh_storage.cpp').read_text('utf8'):
        raise ValueError('android_mallas.patch was not applied')
    for name, buffer in (('rasterizer_scene_gles3.cpp', 'p_ubo_buffer'), ('storage/particles_storage.cpp', 'p_particles->frame_params_ubo'),
                         ('rasterizer_canvas_gles3.cpp', 'state.canvas_instance_data_buffers[state.current_data_buffer_index].state_ubo')):
        if 'glBindBuffer(GL_UNIFORM_BUFFER, %s);' % buffer not in (root / 'drivers/gles3' / name).read_text('utf8'):
            raise ValueError('android_enlaces.patch was not applied to ' + name)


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
    return hashlib.sha256(b''.join(p.read_bytes().replace(b'\r\n', b'\n') for p in (Path(__file__), MESHES, BINDS))).hexdigest()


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
        if src.read(ARM + LIB) == data:
            return
        with zipfile.ZipFile(temp, 'w') as dst:
            for entry in src.infolist():
                dst.writestr(entry, data if entry.filename == ARM + LIB else src.read(entry))
    temp.replace(aar)


if __name__ == '__main__':
    root = Path(sys.argv[1]).resolve(strict=True)
    patch(root)
    subprocess.run([sys.executable, '-m', 'SCons', *SETTINGS, '-j' + str(int(sys.argv[2]))],
                   cwd=root, env=dict(os.environ, BUILD_NAME='matritellus'), check=True)
    install(root)
