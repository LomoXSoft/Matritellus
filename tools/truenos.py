"""Two thunders, far-off and soft, made from filtered noise (godot/scripts/tormenta.gd): godot/assets/audio/trueno_0/1.wav"""
import numpy as np, wave, sys
RATE = 22050
def low(x, hz, order=2):
    f = np.fft.rfft(x); w = np.fft.rfftfreq(len(x), 1 / RATE)
    return np.fft.irfft(f / (1 + (w / hz) ** (2 * order)) ** 0.5, len(x))
def high(x, hz):
    f = np.fft.rfft(x); w = np.fft.rfftfreq(len(x), 1 / RATE)
    return np.fft.irfft(f * (w / hz) ** 2 / (1 + (w / hz) ** 2), len(x))
def thunder(seed, secs, claps):
    r = np.random.default_rng(seed); n = int(RATE * secs); t = np.arange(n) / RATE; out = np.zeros(n)
    for at, loud, hz, fall in claps:                 # (one body of noise per clap, each lower and longer than the last)
        env = np.where(t >= at, np.minimum((t - at) / 0.05, 1.0) * np.exp(-np.maximum(t - at, 0) / fall), 0.0)
        out += loud * env * low(r.standard_normal(n), hz) / 0.05 * (0.65 + 0.35 * low(r.standard_normal(n), 5) / 0.02 * 0.5)
    out = high(np.tanh(out / np.abs(out).max() * 1.6), 32)
    out *= np.minimum(1.0, (secs - t) / 0.8)
    return out / np.abs(out).max() * 0.85
for i, (secs, claps) in enumerate([(4.2, [(0.0, 0.8, 320, 0.35), (0.35, 1.0, 150, 0.8), (1.1, 0.7, 95, 1.1)]),
                                   (4.8, [(0.0, 0.45, 190, 0.5), (0.7, 1.0, 120, 0.9), (1.7, 0.8, 80, 1.2)])]):
    pcm = (thunder(40 + i, secs, claps) * 32767).astype('<i2')
    with wave.open(f'{sys.argv[1]}/trueno_{i}.wav', 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE); w.writeframes(pcm.tobytes())
    print(i, len(pcm) / RATE, 's rms', float(np.sqrt(np.mean((pcm / 32768.0) ** 2))))
