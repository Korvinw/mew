#!/usr/bin/env python3
"""Synthesizes the cat sounds: meow.wav, meow2.wav and purr.wav.

Usage (needs numpy):
    python tools/make_sounds.py --out Art
"""
import argparse
import os
import wave

import numpy as np

SR = 44100


def save(path, signal):
    signal = np.clip(signal, -1.0, 1.0)
    data = (signal * 32767.0).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


def smooth(x, cutoff):
    """Simple low-pass: convolve with an exponential kernel."""
    a = np.exp(-2.0 * np.pi * cutoff / SR)
    n = max(1, int(3.0 * SR / (2.0 * np.pi * cutoff)))
    k = a ** np.arange(n)
    k /= k.sum()
    return np.convolve(x, k, mode="same")


def curve(u, xs, ys=None):
    if ys is None:
        xs, ys = [p[0] for p in xs], [p[1] for p in xs]
    return np.interp(u, xs, ys)


def meow(dur, f0_pts, f1_pts, f2_pts, vibrato=5.5, vib_depth=0.02, breath=0.05, seed=0):
    """Voice-like meow: a pitch contour through two moving formants."""
    n = int(SR * dur)
    t = np.arange(n) / SR
    u = t / dur
    rng = np.random.default_rng(seed)
    f0 = curve(u, f0_pts) * (1.0 + vib_depth * np.sin(2.0 * np.pi * vibrato * t))
    phase = 2.0 * np.pi * np.cumsum(f0) / SR
    f1 = curve(u, f1_pts)
    f2 = curve(u, f2_pts)
    out = np.zeros(n)
    for h in range(1, 20):
        fh = f0 * h
        amp = (0.95 / (1.0 + ((fh - f1) / 260.0) ** 2)
               + 0.50 / (1.0 + ((fh - f2) / 420.0) ** 2)
               + 0.05 / (h ** 1.2))
        out += amp * np.sin(h * phase)
    out /= np.max(np.abs(out)) + 1e-9
    env = curve(u, [0.0, 0.06, 0.25, 0.68, 0.90, 1.0], [0.0, 0.72, 1.0, 0.85, 0.32, 0.0])
    out = (out + rng.standard_normal(n) * breath) * env
    return out * 0.78


def purr(dur=2.4, rate=26.0, seed=1):
    """Low rumbling purr: pulsed voice plus soft noise, in two breath cycles."""
    n = int(SR * dur)
    t = np.arange(n) / SR
    rng = np.random.default_rng(seed)
    noise = smooth(rng.standard_normal(n), 420.0)
    noise /= np.max(np.abs(noise)) + 1e-9
    body = 0.70 * np.sin(2.0 * np.pi * 112.0 * t) + 0.35 * np.sin(2.0 * np.pi * 224.0 * t + 0.4) + 0.9 * noise
    pulses = (0.5 + 0.5 * np.sin(2.0 * np.pi * rate * t)) ** 3
    breath = 0.62 + 0.38 * np.sin(2.0 * np.pi * t / 1.2 - 1.2)
    env = curve(t, [0.0, 0.25, dur - 0.35, dur], [0.0, 1.0, 1.0, 0.0])
    out = smooth(body * pulses * breath * env, 900.0)
    out /= np.max(np.abs(out)) + 1e-9
    return out * 0.50


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default="Art")
    args = ap.parse_args()
    os.makedirs(args.out, exist_ok=True)

    sounds = {
        "meow.wav": meow(
            0.58,
            [(0.0, 520.0), (0.22, 760.0), (0.55, 690.0), (0.85, 560.0), (1.0, 470.0)],
            [(0.0, 850.0), (0.35, 1250.0), (1.0, 800.0)],
            [(0.0, 2100.0), (0.4, 2500.0), (1.0, 1900.0)],
            seed=0,
        ),
        "meow2.wav": meow(
            0.46,
            [(0.0, 640.0), (0.25, 900.0), (0.6, 840.0), (1.0, 600.0)],
            [(0.0, 950.0), (0.35, 1400.0), (1.0, 880.0)],
            [(0.0, 2200.0), (0.4, 2700.0), (1.0, 2000.0)],
            vibrato=6.5, seed=2,
        ),
        "purr.wav": purr(),
    }
    for name, signal in sounds.items():
        path = os.path.join(args.out, name)
        save(path, signal)
        print("saved", path, "%.2f s" % (len(signal) / SR))


if __name__ == "__main__":
    main()
