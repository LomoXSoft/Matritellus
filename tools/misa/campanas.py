"""The Sunday mass's bells (misa.gd): a peal of two church bells of our own, struck one after the other, as the
village bells call to mass (the user, 14 Dec 2026: the three calls at 11:00, 11:30 and 11:45 are this, played three times).

    python tools/misa/campanas.py         ->  godot/assets/audio/campanas.wav  (22050 Hz, mono, 16 bit, ~17 s)

Each bell is a sum of a church bell's inharmonic partials (hum, prime, minor third, fifth, nominal and the ones
above), each dying away at its own rate, with a short clang of noise at the strike; the big bell and the small one
alternate fourteen times, then both ring out. A little echo, as off the houses round the church.
"""
import os
import wave
import numpy as np

SR = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "godot", "assets", "audio", "campanas.wav")

# (ratio to the strike note, loudness, seconds to die away to a third)
PARTIALS = [(0.5, 0.45, 5.5), (1.0, 0.8, 4.0), (1.19, 0.55, 3.0), (1.5, 0.3, 2.4), (2.0, 1.0, 2.6),
            (2.52, 0.35, 1.6), (3.0, 0.28, 1.2), (4.07, 0.22, 0.8), (5.2, 0.12, 0.5)]
BIG = 196.0          # the strike notes (G3 and the C above it)
SMALL = 261.6
STRIKES = 14
EVERY = 0.78         # seconds between two strokes
RING = 5.0           # after the last stroke


def bell(f0, secs, rng):
    t = np.arange(int(SR * secs)) / SR
    out = np.zeros_like(t)
    for ratio, amp, tau in PARTIALS:
        f = f0 * ratio * (1.0 + rng.uniform(-0.002, 0.002))
        beat = 1.0 + 0.04 * np.sin(2 * np.pi * rng.uniform(0.6, 1.6) * t)       # (a bell's slow warble)
        out += amp * beat * np.exp(-t / tau) * np.sin(2 * np.pi * f * t + rng.uniform(0, 6.28))
    clang = rng.normal(0, 1, t.size) * np.exp(-t / 0.012) * 0.6
    return out + clang


def main():
    rng = np.random.default_rng(1406)
    total = int(SR * (STRIKES * EVERY + RING))
    mix = np.zeros(total)
    for k in range(STRIKES):
        f0 = BIG if k % 2 == 0 else SMALL
        start = int(SR * (k * EVERY + rng.uniform(-0.03, 0.03)))
        start = max(0, start)
        b = bell(f0, (total - start) / SR, rng) * (0.9 if k % 2 == 0 else 0.7)
        mix[start:start + b.size] += b[:total - start]
    for delay, gain in [(0.11, 0.28), (0.23, 0.17), (0.41, 0.09)]:           # (off the house fronts round the square)
        d = int(SR * delay)
        mix[d:] += mix[:-d] * gain
    fade = int(SR * 1.5)
    mix[-fade:] *= np.linspace(1.0, 0.0, fade)
    mix = mix / np.max(np.abs(mix)) * 0.89
    data = (mix * 32767).astype(np.int16)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with wave.open(OUT, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())
    print("written", os.path.normpath(OUT), "%.1f s" % (total / SR))


if __name__ == "__main__":
    main()
