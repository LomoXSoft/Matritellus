"""The sound of the rain (ambience.gd fall()), from real recordings, all CC0 (godot/assets/audio/CREDITOS.txt):
lluvia.ogg (a shower), lluvia_fuerte.ogg (a downpour, the same microphone) and lluvia_techo.ogg (against a window).
Each closes on itself with some seconds of its end melted into its beginning, cut where the two sound most alike. The user, 25 Dec 2026, of a first one made
of noise: «el agua suena poco natural, sobretodo al subir el volumen»: so it is the recording that changes, not the volume.
    python tools/lluvia_son.py FOLDER_WITH_THE_RECORDINGS FOLDER_OUT"""
import subprocess, sys
import numpy as np
RATE, RMS = 32000, 0.085
def read(path):                                # (one channel only: the two of them added up sound hollow)
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-af', 'pan=mono|c0=c0,highpass=f=90,aresample=%d' % RATE, '-f', 'f32le', '-'], stdout=subprocess.PIPE, stdin=subprocess.DEVNULL, check=True).stdout
    return np.frombuffer(raw, '<f4').astype(float)
def even(x):                                   # its slow swells halved, so that no loud moment comes round and round
    k = RATE // 10; m = len(x) // k; p = np.mean(x[:m * k].reshape(m, k) ** 2, 1)      # (a tenth of a second at a time)
    w = np.hanning(31); e = np.sqrt(np.convolve(np.pad(p, 15, mode='reflect'), w / w.sum(), 'valid'))
    return x * (np.sqrt(p.mean()) / np.interp(np.arange(len(x)), (np.arange(m) + 0.5) * k, e)) ** 0.6
def cut(x, over):                              # where to begin and to end: the pair of moments with the same tone
    k = RATE // 4; m = len(x) // k; f = np.abs(np.fft.rfft(x[:m * k].reshape(m, k) * np.hanning(k))) ** 2
    f = np.add.reduceat(f, np.unique(np.geomspace(20, k // 2 - 1, 20).astype(int)), 1); w = int(over * 4) + 4      # (the melting and a second more)
    t = np.log10(np.array([f[i:i + w].mean(0) for i in range(m - w + 1)])); best = (9e9, 0, 0)
    for a in range(0, m // 8):
        for b in range(m - w - m // 8, m - w + 1):
            best = min(best, (float(np.mean((t[a] - t[b]) ** 2)), a, b))
    return x[best[1] * k:(best[2] + int(over * 4)) * k]      # (its last `over` seconds sound as its first)
def ring(x, over):
    n = int(RATE * over); a = np.sin(np.linspace(0, np.pi / 2, n)); body = x[:-n].copy()
    body[:n] = body[:n] * a + x[-n:] * a[::-1]
    return body
for src, name, a, b, over in (('ylmir/4.ogg', 'lluvia', 0.3, 37.5, 2.0), ('ylmir/2.ogg', 'lluvia_fuerte', 0.3, 25.5, 3.5), ('window.wav', 'lluvia_techo', 0.1, 10.7, 2.0)):
    x = read(sys.argv[1] + '/' + src); x = x[int(a * RATE):min(int(b * RATE), len(x) - RATE // 10)]
    x = even(x); x = ring(cut(x, over) if name == 'lluvia_fuerte' else x, over);      # (the other two join better whole)
    x *= RMS / x.std(); x = np.where(np.abs(x) > 0.25, np.sign(x) * (0.25 + 0.12 * np.tanh((np.abs(x) - 0.25) / 0.12)), x)
    out = '%s/%s.ogg' % (sys.argv[2], name)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(RATE), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '3', '-map_metadata', '-1', '-fflags', '+bitexact', out], input=x.astype('<f4').tobytes(), check=True)
    y = subprocess.run(['ffmpeg', '-v', 'error', '-i', out, '-f', 'f32le', '-'], stdout=subprocess.PIPE, stdin=subprocess.DEVNULL).stdout; y = np.frombuffer(y, '<f4')
    s = lambda z: np.sqrt(np.mean(z ** 2)); print(name, '%.1f s rms %.3f peak %.2f' % (len(y) / RATE, s(y), np.abs(y).max()), 'ends %.3f %.3f' % (s(y[:RATE // 5]), s(y[-RATE // 5:])))
