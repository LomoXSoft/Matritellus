"""The sounds of the water in the Arroyuelos (crecida.gd), from real recordings, all CC0 (godot/assets/audio/CREDITOS.txt):
arroyo.ogg (a river in flood) and rodada.ogg (wheels going through it: many splashes laid over one another).
The user, 25 Dec 2026, of the rain's first sound, made of noise: «poco natural»; and loops must not be heard to close.
    python tools/crecida_son.py FOLDER_WITH_THE_RIVER FOLDER_WITH_THE_SPLASHES FOLDER_OUT"""
import subprocess, sys
import numpy as np
RATE = 32000
def read(path, low):
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-af', 'pan=mono|c0=c0,highpass=f=%d,aresample=%d' % (low, RATE), '-f', 'f32le', '-'], stdout=subprocess.PIPE, stdin=subprocess.DEVNULL, check=True).stdout
    return np.frombuffer(raw, '<f4').astype(float)
def ring(x, over):                             # its last seconds melted into its first
    n = int(RATE * over); a = np.sin(np.linspace(0, np.pi / 2, n)); body = x[:-n].copy()
    body[:n] = body[:n] * a + x[-n:] * a[::-1]
    return body
def save(x, name, rms):
    x = x * rms / x.std(); x = np.where(np.abs(x) > 0.4, np.sign(x) * (0.4 + 0.2 * np.tanh((np.abs(x) - 0.4) / 0.2)), x)
    out = '%s/%s.ogg' % (sys.argv[3], name)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(RATE), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '3', '-map_metadata', '-1', '-fflags', '+bitexact', out], input=x.astype('<f4').tobytes(), check=True)
    print(name, '%.1f s rms %.3f peak %.2f' % (len(x) / RATE, x.std(), np.abs(x).max()))
river = read(sys.argv[1] + '/02_River_High_Flow.mp3', 80)
save(ring(river[140 * RATE:162 * RATE], 2.0), 'arroyo', 0.085)
dice = np.random.default_rng(25); n = 6 * RATE; wash = np.zeros(n)
drops = [read('%s/splash_%02d.ogg' % (sys.argv[2], k), 200) for k in (2, 5, 7, 9, 10, 11, 12, 13, 14, 15)]
for k in range(110):                           # (each one that runs past the end goes on at the beginning: it has no seam at all)
    d = drops[k % len(drops)]; d = np.interp(np.arange(0, len(d) - 1, dice.uniform(0.75, 1.25)), np.arange(len(d)), d)
    at = int((k + dice.random()) / 110 * n); np.add.at(wash, (at + np.arange(len(d))) % n, d / d.std() * dice.uniform(0.5, 1.0))
bed = ring(read(sys.argv[1] + '/02_River_High_Flow.mp3', 900)[200 * RATE:207 * RATE], 1.0)
save(wash / wash.std() + 0.8 * bed / bed.std(), 'rodada', 0.12)
