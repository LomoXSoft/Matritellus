"""Regresión de bucles mono de Matritellus. Desde Developer PowerShell x64:
python tools/prueba_audio_qoa.py <fuentes de Godot 4.7.2> <AAB de referencia 0.7.1>

Usa los métodos del motor, con contenedores mínimos y una guarda antes de
leer cada cabecera. Compara los dos canales con la decodificación lineal.
"""
from pathlib import Path
import subprocess
import sys
import tempfile
import zipfile


def harness(wav):
    h = wav.with_suffix(".h").read_text("utf8")
    s = wav.read_text("utf8")
    s = s[s.index("template <typename Depth"):s.index("float AudioStreamPlaybackWAV::get_stream_sampling_rate")]
    call = "qoa_decode_frame(ofs_src,"
    if s.count(call) != 1:
        raise ValueError("Revisar el punto de instrumentación del decodificador QOA")
    s = s.replace(call, "if (ofs_src >= base->data.ptr()+base->data_bytes) throw 1; " + call)
    stub = r"""
#include <cstdint>
#include <cassert>
#include <cstdio>
#include <vector>
#include <fstream>
#include <iterator>
#define QOA_NO_STDIO
extern "C" {
#include "thirdparty/misc/qoa.h"
}
#define MIN(a,b) ((a)<(b)?(a):(b))
template<typename T>struct TightLocalVector:std::vector<T>{
 T*ptr(){return this->data();}bool is_empty(){return this->empty();}
};
struct AudioFrame{float left,right;AudioFrame(float a=0,float b=0):left(a),right(b){}};
struct AudioStreamWAV{
 enum Format{FORMAT_8_BITS,FORMAT_16_BITS,FORMAT_IMA_ADPCM,FORMAT_QOA}format=FORMAT_QOA;
 enum LoopMode{LOOP_DISABLED,LOOP_FORWARD,LOOP_PINGPONG,LOOP_BACKWARD}loop_mode=LOOP_FORWARD;
 int loop_begin=0,loop_end=0;uint64_t data_bytes;bool stereo=false;TightLocalVector<uint8_t> data;
};
struct AudioStreamPlaybackWAV {
"""+h[h.index('struct IMA_ADPCM_State'):h.index('bool _is_sample')].replace('Ref<AudioStreamWAV>','AudioStreamWAV*')+r"""
 int _mix_internal(AudioFrame*,int);
};
"""
    return stub + s + r"""
int main(int argc,char**argv){
 int total=0,bad=0;
 for(int k=1;k<argc;k++){
  std::ifstream in(argv[k],std::ios::binary);AudioStreamWAV w;
  w.data.assign(std::istreambuf_iterator<char>(in),{});w.data_bytes=w.data.size();
  AudioStreamPlaybackWAV a;a.base=&w;
  assert(qoa_decode_header(w.data.ptr(),w.data_bytes,&a.qoa.desc)==8);
  assert(a.qoa.desc.channels==1 && a.qoa.desc.samples>=128);
  a.qoa.frame_len=qoa_max_frame_size(&a.qoa.desc);a.qoa.dec.resize(QOA_FRAME_LEN);
  w.loop_end=a.qoa.desc.samples;
  qoa_desc ref={};
  auto expected=qoa_decode(w.data.ptr(),w.data_bytes,&ref);
  assert(expected && ref.samples==w.loop_end);
  int errors=0;
  for(int n=1;n<=128;n++){
   a.active=true;a.offset=w.loop_end-n;a.qoa.data_ofs=0;
   AudioFrame out[128];total++;
   try{assert(a._mix_internal(out,128)==128);}catch(int){errors++;bad++;continue;}
   for(int j=0;j<128;j++){
    float val=expected[(w.loop_end-n+j)%w.loop_end]/32767.0;
    if(out[j].left!=val || out[j].right!=val){bad++;break;}
   }
  }
  free(expected); if(errors)printf("%s %d/128 invalid frame headers\n",argv[k],errors);
 }
 printf("cases %d, failed windows %d\n",total,bad);return bad?1:0;
}
"""


def run(root, bundle, tmp):
    files = []
    with zipfile.ZipFile(bundle) as z:
        for name in z.namelist():
            if not name.endswith(".sample"):
                continue
            data = z.read(name)
            i = data.find(b"qoaf")
            if i < 0:
                continue
            size = int.from_bytes(data[i-4:i], "little")
            if not 8 < size <= len(data) - i:
                raise ValueError(name)
            filename = f"{len(files)}-{Path(name).name.split('-')[0]}.qoa"
            (tmp / filename).write_bytes(data[i:i+size])
            files.append(filename)
    if len(files) != 26:
        raise ValueError(f"Se esperaban 26 muestras QOA de 0.7.1, encontradas {len(files)}")
    (tmp / "test.cpp").write_text(harness(root / "scene/resources/audio_stream_wav.cpp"), "utf8")
    (tmp / "codec.c").write_text("""
#define QOA_NO_STDIO
#define QOA_IMPLEMENTATION
#include "thirdparty/misc/qoa.h"
""", "utf8")
    cl = ["cl.exe", "/nologo", "/O2", "/I" + str(root.resolve())]
    subprocess.run(cl + ["/c", "codec.c"], cwd=tmp, check=True)
    subprocess.run(cl + ["/EHsc", "/std:c++17", "test.cpp", "codec.obj"], cwd=tmp, check=True)
    return subprocess.run([tmp / "test.exe", *files], cwd=tmp).returncode


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as work:
        sys.exit(run(Path(sys.argv[1]), sys.argv[2], Path(work)))
