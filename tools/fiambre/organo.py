"""The Volsvaguen Fiambre's radio: a slow organ chorale of our own (no tune of anybody's), 32 s that loop.

    python tools/fiambre/organo.py        ->  godot/assets/audio/organo.wav  (22050 Hz, mono, 16 bit)

Sixteen chords of two seconds in D minor, five voices each, an organ's stops (drawbars) with a slow tremulant, and a
church's echo; the echo past the end is laid over the start so it loops without a seam (fiambre.gd plays it looped).
"""
import os
import wave
import numpy as np

SR = 22050
STEP = 2.0
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "godot", "assets", "audio", "organo.wav")

# bass, tenor, alto, soprano... as MIDI notes, one chord every STEP seconds
CHORDS = [
    [38, 50, 57, 65, 74], [38, 50, 57, 65, 76],      # D minor
    [38, 50, 58, 67, 74], [38, 50, 58, 67, 70],      # G minor over D
    [33, 45, 57, 61, 73], [33, 45, 55, 61, 67],      # A, A7
    [38, 50, 57, 65, 77], [38, 50, 57, 65, 74],      # D minor
    [34, 46, 58, 62, 74], [34, 46, 58, 65, 72],      # B flat
    [31, 43, 58, 62, 70], [31, 43, 55, 62, 67],      # G minor
    [33, 45, 57, 62, 69], [33, 45, 57, 61, 69],      # A sus4, A
    [38, 50, 57, 65, 74], [38, 50, 57, 62, 74],      # D minor
]
STOPS = [(1, 1.0), (2, 0.55), (3, 0.3), (4, 0.22), (6, 0.1), (8, 0.08)]     # (harmonic, weight)


def hz(m):
    return 440.0 * 2.0 ** ((m - 69) / 12.0)


def chord(notes, dur):
    t = np.arange(int(dur * SR)) / SR
    trem = 1.0 + 0.0025 * np.sin(2 * np.pi * 5.6 * t)            # the tremulant: a little wobble of pitch...
    amp = 0.92 + 0.08 * np.sin(2 * np.pi * 5.6 * t + 1.0)          # ...and of loudness
    out = np.zeros_like(t)
    for i, m in enumerate(notes):
        f = hz(m)
        ph = 2 * np.pi * f * np.cumsum(trem) / SR
        v = np.zeros_like(t)
        for h, w in STOPS:
            if f * h < SR / 2 - 500:
                v += w * np.sin(h * ph)
        out += v * (1.3 if i == 0 else 1.0) / (1.0 + 0.15 * i)
    env = np.ones_like(t)
    a, r = int(0.09 * SR), int(0.22 * SR)
    env[:a] = np.linspace(0.0, 1.0, a)
    env[-r:] = np.linspace(1.0, 0.0, r) ** 1.5
    return out * env * amp


def church(x):
    """a hall's echo: a few combs and an all-pass"""
    y = np.copy(x)
    for d, g in [(0.0297, 0.78), (0.0371, 0.76), (0.0411, 0.74), (0.0437, 0.72)]:
        n = int(d * SR)
        c = np.copy(x)
        for i in range(n, len(c)):
            c[i] += g * c[i - n]
        y += 0.22 * c
    n = int(0.005 * SR)
    ap = np.zeros_like(y)
    for i in range(len(y)):
        ap[i] = -0.6 * y[i] + (y[i - n] if i >= n else 0.0) + (0.6 * ap[i - n] if i >= n else 0.0)
    return ap


def main():
    total = len(CHORDS) * STEP
    tail = 4.0
    x = np.zeros(int((total + tail) * SR))
    for k, c in enumerate(CHORDS):
        s = chord(c, STEP + 0.06)                                  # (a hair of overlap: legato)
        i = int(k * STEP * SR)
        x[i:i + len(s)] += s
    x = 0.65 * x + 0.35 * church(x)
    n = int(total * SR)
    loop = x[:n].copy()
    loop[:len(x) - n] += x[n:]                                     # the echo past the end over the start: no seam
    loop -= loop.mean()
    loop *= 0.7 / np.max(np.abs(loop))
    pcm = (loop * 32767).astype(np.int16)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with wave.open(OUT, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    print(os.path.abspath(OUT), f"{total:.0f} s", os.path.getsize(OUT) // 1024, "KB")


if __name__ == "__main__":
    main()
