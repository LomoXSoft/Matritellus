"""Anuncios de El Pregonero (tercera voz, aparte de Radio Patio), desde guion/pregonero.json.

Cada variante: un toque corto de corneta de pregonero + la voz (Gemini 2.5 Flash TTS, una sola voz,
seria y formal, en castellano manchego), normalizado a -15.5 LUFS como las emisoras y en Ogg Vorbis.

    python tools/make_pregonero.py                  # todos los eventos
    python tools/make_pregonero.py --only mercao    # solo un evento
    python tools/make_pregonero.py --sin-corneta    # solo la voz

Necesita GEMINI_API_KEY (o varias en GEMINI_API_KEYS, separadas por comas) en el entorno; nunca en un archivo.
Salen en godot/radio/eventos/<evento>/<evento>_1.ogg, _2.ogg...
"""
from __future__ import annotations

import argparse
import base64
import hashlib
import json
import os
import re
import subprocess
import tempfile
import time
import urllib.error
import urllib.request
import wave
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
SCRIPT_JSON = ROOT / "guion" / "pregonero.json"
OUT_ROOT = ROOT / "godot" / "radio" / "eventos"
SR = 44100
MODEL = "gemini-2.5-flash-preview-tts"
URL = f"https://generativelanguage.googleapis.com/v1beta/models/{MODEL}:generateContent"
CACHE = Path(tempfile.gettempdir()) / "matritellus_pregonero_cache"


def _keys() -> list[str]:
    raw = os.environ.get("GEMINI_API_KEYS", "") or os.environ.get("GEMINI_API_KEY", "")
    return [k.strip() for k in re.split(r"[\s,;]+", raw) if k.strip()]


def tts(text: str, voice: str, style: str, keys: list[str], state: dict) -> bytes:
    prompt = f"{style}\n\nTexto del pregón:\n{text}"
    tag = hashlib.sha1(f"{MODEL}|{voice}|{prompt}".encode("utf-8")).hexdigest()[:16]
    CACHE.mkdir(parents=True, exist_ok=True)
    cached = CACHE / f"{tag}.pcm"
    if cached.exists() and cached.stat().st_size > 4096:
        return cached.read_bytes()
    body = json.dumps({
        "contents": [{"parts": [{"text": prompt}]}],
        "generationConfig": {
            "responseModalities": ["AUDIO"],
            "speechConfig": {"voiceConfig": {"prebuiltVoiceConfig": {"voiceName": voice}}},
        },
    }).encode("utf-8")
    last = None
    for attempt in range(max(6, len(keys) * 3)):
        if state["i"] >= len(keys):
            break
        req = urllib.request.Request(URL, data=body, method="POST",
                                     headers={"Content-Type": "application/json", "x-goog-api-key": keys[state["i"]]})
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                data = json.loads(r.read().decode("utf-8"))
            parts = data["candidates"][0]["content"]["parts"]
            pcm = base64.b64decode(next(p["inlineData"]["data"] for p in parts if "inlineData" in p))
            if len(pcm) > 4096:
                cached.write_bytes(pcm)
                return pcm
        except urllib.error.HTTPError as e:
            msg = e.read().decode("utf-8", "replace")[:500]
            last = f"HTTP {e.code}: {msg}"
            low = msg.lower()
            if e.code in (402, 403) or (e.code == 429 and ("per day" in low or "perday" in low or "depleted" in low)):
                state["i"] += 1
                print(f"   (clave agotada, paso a la siguiente: {state['i'] + 1}/{len(keys)})", flush=True)
                continue
            time.sleep(12 + 8 * (attempt % 4) if e.code == 429 else 3)
        except Exception as exc:  # red
            last = str(exc)
            time.sleep(3)
    raise SystemExit(f"Gemini TTS ha fallado: {last}")


def pcm_to_mono(pcm: bytes) -> np.ndarray:
    res = subprocess.run(["ffmpeg", "-v", "error", "-f", "s16le", "-ar", "24000", "-ac", "1", "-i", "pipe:0",
                          "-f", "f32le", "-ac", "1", "-ar", str(SR), "pipe:1"], input=pcm, check=True, capture_output=True)
    return np.frombuffer(res.stdout, dtype=np.float32).copy()


def trim(x: np.ndarray, thr: float = 0.008) -> np.ndarray:
    idx = np.flatnonzero(np.abs(x) > thr)
    if idx.size == 0:
        return x
    a, b = max(0, idx[0] - int(0.02 * SR)), min(x.size, idx[-1] + int(0.12 * SR))
    y = x[a:b].copy()
    f = int(0.015 * SR)
    y[:f] *= np.linspace(0, 1, f, dtype=np.float32)
    y[-f:] *= np.linspace(1, 0, f, dtype=np.float32)
    return y


def hz(n: str) -> float:
    o = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}[n[0]]
    return 440.0 * 2 ** ((o - 9 + (int(n[-1]) - 4) * 12) / 12)


def corneta() -> np.ndarray:
    """Toque corto de corneta de pregonero (arpegio de Do mayor con la última nota sostenida)."""
    notas = [("G4", 0.00, 0.16), ("C5", 0.17, 0.16), ("E5", 0.34, 0.16), ("G5", 0.51, 0.62)]
    out = np.zeros(int(1.35 * SR), dtype=np.float32)
    for n, t0, d in notas:
        f = hz(n)
        k = int(d * SR)
        t = np.arange(k, dtype=np.float32) / SR
        vib = 1 + 0.004 * np.sin(2 * np.pi * 5.5 * t) * np.clip(t / 0.25, 0, 1)
        ph = 2 * np.pi * np.cumsum(f * vib) / SR
        s = sum(a * np.sin(h * ph) for h, a in [(1, 1.0), (2, 0.62), (3, 0.45), (4, 0.28), (5, 0.16), (6, 0.08)])
        env = np.minimum(1, t / 0.025) * np.minimum(1, (d - t) / 0.06)
        s = np.tanh(1.6 * s * env) * 0.30
        i = int(t0 * SR)
        out[i:i + k] += s[: out.size - i]
    # un poco de sala (plaza del pueblo)
    for dly, g in ((0.045, 0.22), (0.09, 0.12), (0.16, 0.06)):
        d = int(dly * SR)
        out[d:] += out[:-d] * g
    return out


def build(text: str, voice: str, style: str, keys: list[str], state: dict, with_horn: bool) -> np.ndarray:
    v = trim(pcm_to_mono(tts(text, voice, style, keys, state)))
    rms = float(np.sqrt(np.mean(v[np.abs(v) > 0.02] ** 2)) or 1.0)
    v *= 0.17 / rms
    parts = [np.zeros(int(0.15 * SR), np.float32)]
    if with_horn:
        parts += [corneta(), np.zeros(int(0.25 * SR), np.float32)]
    parts += [v, np.zeros(int(0.35 * SR), np.float32)]
    y = np.concatenate(parts)
    return np.clip(y / max(1.0, float(np.max(np.abs(y))) / 0.95), -1, 1)


def save_ogg(mono: np.ndarray, path: Path, tempo: float) -> float:
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tf:
        tmp = Path(tf.name)
    try:
        with wave.open(str(tmp), "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
            w.writeframes((mono * 32767).astype(np.int16).tobytes())
        af = (f"atempo={tempo:.4f}," if abs(tempo - 1) > 0.005 else "") + \
             "highpass=f=80,equalizer=f=180:width_type=o:width=1.2:g=1.5,equalizer=f=3400:width_type=o:width=1.4:g=-1.2," \
             "acompressor=threshold=-18dB:ratio=2.2:attack=15:release=180:makeup=1.5,loudnorm=I=-15.5:TP=-2.0:LRA=7"
        subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", str(tmp), "-af", af, "-c:a", "libvorbis", "-q:a", "5",
                        "-ar", str(SR), "-ac", "2", str(path)], check=True)
    finally:
        tmp.unlink(missing_ok=True)
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(path)],
                         check=True, capture_output=True, text=True)
    return float(out.stdout.strip())


def main() -> None:
    ap = argparse.ArgumentParser(description="Genera los anuncios de El Pregonero.")
    ap.add_argument("--only", nargs="+", help="eventos a generar (por defecto todos)")
    ap.add_argument("--variantes", nargs="+", type=int, help="números de variante (1..N) a regenerar")
    ap.add_argument("--sin-corneta", action="store_true", help="sin el toque de corneta del principio")
    args = ap.parse_args()
    keys = _keys()
    if not keys:
        raise SystemExit("Falta GEMINI_API_KEY (o GEMINI_API_KEYS) en el entorno.")
    data = json.loads(SCRIPT_JSON.read_text(encoding="utf-8"))
    voice, style = data["voz"]["gemini_voice"], data["voz"]["estilo"]
    lo, hi = data.get("duracion_objetivo", [15.0, 20.0])
    state = {"i": 0}
    wanted_vars = set(args.variantes) if args.variantes else None
    for ev, cfg in data["eventos"].items():
        if args.only and ev not in args.only:
            continue
        ev_style = cfg.get("estilo", style)
        ev_lo, ev_hi = cfg.get("duracion_objetivo", [lo, hi])
        d = OUT_ROOT / ev
        d.mkdir(parents=True, exist_ok=True)
        for n, text in enumerate(cfg["variantes"], 1):
            if wanted_vars and n not in wanted_vars:
                continue
            mono = build(text, voice, ev_style, keys, state, not args.sin_corneta)
            raw = mono.size / SR
            target = min(max(raw, ev_lo + 0.3), ev_hi - 0.3)
            tempo = min(1.18, max(0.90, raw / target))       # (solo un empujoncito si se sale del margen)
            dur = save_ogg(mono, d / f"{ev}_{n}.ogg", tempo)
            print(f"{ev}_{n}.ogg  {dur:5.1f} s  (voz {raw:4.1f} s, tempo {tempo:.2f})", flush=True)
    print(f"\nListo en {OUT_ROOT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
