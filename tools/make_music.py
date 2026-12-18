"""Makes the placeholder background music (sounds/music_*.ogg).

Indian-flavoured loops built from simple synthesis: a tanpura-like drone,
a bansuri-like flute playing raga Bhupali (Sa Re Ga Pa Dha) and tabla-like
drums. Replace any file in sounds/ with a real recording of the same name.
Needs numpy and ffmpeg.  Run:  python tools/make_music.py
"""
import os, subprocess, sys
import numpy as np

SR = 32000
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sounds")
SA = 146.83  # D3
RATIO = {"S": 1, "R": 9 / 8, "G": 5 / 4, "P": 3 / 2, "D": 5 / 3, "S'": 2, "R'": 9 / 4, "G'": 5 / 2, "D,": 5 / 6, "P,": 3 / 4}
rng = np.random.default_rng(7)


def env(n, a=0.01, r=0.3):
    t = np.arange(n) / SR
    e = np.minimum(1, t / max(a, 1e-4)) * np.exp(-t / r)
    return e


def tanpura(total, f):
    out = np.zeros(total)
    period = int(SR * 4.0)
    for k, mul in enumerate([1.5, 2, 2, 1]):  # Pa Sa' Sa' Sa
        n = int(SR * 3.6)
        t = np.arange(n) / SR
        tone = sum(np.sin(2 * np.pi * f * mul * h * t + rng.random()) / h ** 1.2 for h in range(1, 9))
        tone *= (1 + 0.3 * np.sin(2 * np.pi * 0.7 * t)) * np.minimum(1, t / 0.05) * np.exp(-t / 2.5)
        for start in range(k * period // 4, total - n, period):
            out[start:start + n] += tone
    return out * 0.05


def flute(f, dur):
    n = int(SR * dur)
    t = np.arange(n) / SR
    vib = 1 + 0.006 * np.sin(2 * np.pi * 5.2 * t) * np.minimum(1, t / 0.3)
    ph = 2 * np.pi * np.cumsum(f * vib) / SR
    tone = np.sin(ph) + 0.25 * np.sin(2 * ph) + 0.08 * np.sin(3 * ph)
    breath = rng.standard_normal(n) * 0.04
    e = np.minimum(1, t / 0.06) * np.minimum(1, (dur - t) / 0.12).clip(0)
    return (tone + breath) * e * 0.18


def drum(kind):
    n = int(SR * 0.5)
    t = np.arange(n) / SR
    if kind == "dha":   # low bayan + high dayan
        low = np.sin(2 * np.pi * (90 + 60 * np.exp(-t * 18)) * t) * np.exp(-t / 0.22)
        high = np.sin(2 * np.pi * 420 * t) * np.exp(-t / 0.09)
        return (low * 0.6 + high * 0.3) * 0.5
    if kind == "na":
        return (np.sin(2 * np.pi * 520 * t) * np.exp(-t / 0.07) + rng.standard_normal(n) * np.exp(-t / 0.01) * 0.2) * 0.22
    if kind == "ge":
        return np.sin(2 * np.pi * (80 + 40 * np.exp(-t * 10)) * t) * np.exp(-t / 0.3) * 0.35
    return np.sin(2 * np.pi * 600 * t) * np.exp(-t / 0.03) * 0.1  # ti


def song(name, bpm, melody, bols, bars):
    beat = 60 / bpm
    total = int(SR * beat * 8 * bars)
    mix = tanpura(total, SA)
    if bols:
        for b in range(bars):
            for i, bol in enumerate(bols):
                if bol == "-":
                    continue
                s = int(SR * beat * (b * 8 + i * 8 / len(bols)))
                d = drum(bol)
                mix[s:s + len(d)] += d[: max(0, min(len(d), total - s))]
    pos = 0.0
    while pos < beat * 8 * bars - 0.01:
        for note, length in melody:
            if pos >= beat * 8 * bars - 0.01:
                break
            dur = length * beat
            if note != "-":
                fl = flute(SA * 2 * RATIO[note], min(dur, beat * 8 * bars - pos))
                s = int(SR * pos)
                mix[s:s + len(fl)] += fl[: max(0, total - s)]
            pos += dur
    # simple room echo so it sounds less dry
    d = int(SR * 0.23)
    mix[d:] += mix[:-d] * 0.25
    mix /= max(1e-6, np.abs(mix).max()) / 0.8
    wav = os.path.join(ROOT, name + ".wav")
    import wave
    with wave.open(wav, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((mix * 32767).astype("<i2").tobytes())
    ogg = os.path.join(ROOT, name + ".ogg")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav, "-c:a", "libvorbis", "-q:a", "3", ogg], check=True)
    os.remove(wav)
    print("wrote", ogg)


if __name__ == "__main__":
    os.makedirs(ROOT, exist_ok=True)
    calm = [("G", 2), ("R", 1), ("S", 1), ("D,", 2), ("S", 2), ("R", 1), ("G", 1), ("P", 2), ("G", 2), ("-", 2),
            ("P", 1), ("D", 1), ("S'", 2), ("D", 1), ("P", 1), ("G", 2), ("R", 1), ("G", 1), ("R", 1), ("S", 1), ("S", 2), ("-", 2)]
    song("music_menu", 66, calm, ["ge", "-", "-", "-", "na", "-", "-", "-"], 8)
    forest = [("S", 0.5), ("R", 0.5), ("G", 1), ("P", 0.5), ("G", 0.5), ("R", 1), ("G", 0.5), ("P", 0.5), ("D", 1), ("P", 1),
              ("S'", 1), ("D", 0.5), ("P", 0.5), ("G", 1), ("R", 0.5), ("S", 0.5), ("R", 1), ("G", 2), ("-", 2)]
    song("music_level", 92, forest, ["dha", "dha", "na", "dha", "dha", "na", "ti", "na"] * 2, 8)
    battle = [("S", 0.5), ("S", 0.5), ("G", 0.5), ("P", 0.5), ("D", 1), ("P", 0.5), ("G", 0.5), ("S'", 1), ("D", 1), ("P", 1), ("G", 1), ("R", 1)]
    song("music_boss", 132, battle, ["dha", "ti", "dha", "na", "ge", "na", "dha", "ti"] * 2, 8)
