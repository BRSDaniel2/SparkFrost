#!/usr/bin/env python3
"""Make the alarm's ringtones (assets/sounds/*.oga) from nothing but sines:
struck partials with soft tails. Needs numpy and ffmpeg."""
import os
import subprocess
import wave
from pathlib import Path

import numpy as np

SR = 48000
OUT = Path(__file__).resolve().parent.parent / "assets" / "sounds"
rng = np.random.default_rng(7)


def tone(freq, length, partials, amp=1.0):
    t = np.arange(int(SR * length)) / SR
    out = np.zeros((len(t), 2))
    for ratio, a, decay in partials:
        for ch, detune in ((0, 0.9994), (1, 1.0006)):
            out[:, ch] += a * np.sin(2 * np.pi * freq * ratio * detune * t + rng.random() * 6.28) * np.exp(-t / decay)
    return out * (np.minimum(1, t / 0.004) * np.minimum(1, (length - t) / 0.05))[:, None] * amp


def mix(length, events):
    out = np.zeros((int(SR * length), 2))
    for at, x, pan in events:
        i = int(at * SR)
        n = min(len(x), len(out) - i)
        out[i:i + n] += x[:n] * np.array([1 - pan * 0.5, 1 + pan * 0.5])
    for delay, gain in ((0.083, 0.22), (0.131, 0.17), (0.197, 0.12), (0.31, 0.08)):  # a small room
        k = int(delay * SR)
        echo = np.zeros_like(out)
        echo[k:] = out[:-k][:, ::-1]
        out = out + echo * gain
    out *= np.minimum(1, (length - np.arange(len(out)) / SR) / 0.25)[:, None]
    return out / np.abs(out).max() * 0.8


def save(name, x):
    OUT.mkdir(parents=True, exist_ok=True)
    raw = OUT / f"{name}.wav"
    with wave.open(str(raw), "wb") as f:
        f.setnchannels(2)
        f.setsampwidth(2)
        f.setframerate(SR)
        f.writeframes((x * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(raw), "-c:a", "libvorbis", "-q:a", "4", "-f", "ogg", str(OUT / f"{name}.oga")], check=True)
    os.remove(raw)


def note(semitones):
    return 440 * 2 ** (semitones / 12)


GLASS = [(1, 1, 0.9), (2.76, 0.45, 0.45), (5.4, 0.22, 0.2), (8.9, 0.08, 0.08)]
BELL = [(0.5, 0.5, 3.2), (1, 1, 2.6), (1.19, 0.35, 1.8), (2.0, 0.45, 1.3), (2.74, 0.3, 0.8), (3.76, 0.18, 0.45), (5.2, 0.1, 0.2)]
STRING = [(1, 1, 1.1), (2, 0.35, 0.6), (3, 0.18, 0.35), (4, 0.07, 0.2)]
SOFT = [(1, 1, 1.0), (2, 0.12, 0.4)]

ice = [(r + i * 0.2, tone(note(s), 1.8, GLASS, 1 if i == 3 else 0.7), (-1) ** i * 0.6) for r in (0, 2.4) for i, s in enumerate([7, 14, 19, 26, 23, 19])]
bell = [(0, tone(196, 5.5, BELL), 0)] + [(1.5 + i * 0.28, tone(note(s), 1.6, STRING, 0.45), (-1) ** i * 0.5) for i, s in enumerate([0, 1, 5, 7, 12])] + [(3.6, tone(196, 2.4, BELL, 0.7), 0)]
soft = [(i * 0.55, tone(note(s), 2.2, SOFT, 0.6), (-1) ** i * 0.3) for i, s in enumerate([0, 4, 7, 11, 7, 4])]
save("ice", mix(5.4, ice))
save("bell", mix(6.0, bell))
save("soft", mix(5.6, soft))
