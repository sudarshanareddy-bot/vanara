"""Makes every sound of the dark vertical slice (slice/assets/audio/*.wav).

All sounds are synthesized here, so they are original and free to use.
Swap any file for a real recording with the same name later.
Run:  python3 tools/make_slice_audio.py
"""
import os
import wave

import numpy as np
from scipy import signal

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "slice", "assets", "audio")
rng = np.random.default_rng(7)


def t_of(sec):
    return np.arange(int(sec * SR)) / SR


def save(name, x, peak=0.9):
    x = np.asarray(x, dtype=np.float64)
    m = np.max(np.abs(x)) or 1.0
    x = x / m * peak
    os.makedirs(OUT, exist_ok=True)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())


def lp(x, hz, order=2):
    b, a = signal.butter(order, hz / (SR / 2), "low")
    return signal.lfilter(b, a, x)


def hp(x, hz, order=2):
    b, a = signal.butter(order, hz / (SR / 2), "high")
    return signal.lfilter(b, a, x)


def bp(x, lo, hi, order=2):
    b, a = signal.butter(order, [lo / (SR / 2), hi / (SR / 2)], "band")
    return signal.lfilter(b, a, x)


def env(n, attack, decay_tau):
    t = np.arange(n) / SR
    e = np.exp(-t / decay_tau)
    a = int(attack * SR)
    if a > 0:
        e[:a] *= np.linspace(0, 1, a)
    return e


def noise(sec):
    return rng.standard_normal(int(sec * SR))


def loopify(x, fade=1.0):
    """Crossfade the tail into the head so the file loops without a click."""
    f = int(fade * SR)
    head, body, tail = x[:f], x[f:-f], x[-f:]
    ramp = np.linspace(0, 1, f)
    mixed = tail * (1 - ramp) + head * ramp
    return np.concatenate([body, mixed])


def ks_pluck(freq, sec, damp=0.996):
    """Karplus-Strong string, used for the tanpura drone."""
    n = int(sec * SR)
    p = int(SR / freq)
    buf = rng.uniform(-1, 1, p)
    out = np.zeros(n)
    for i in range(n):
        out[i] = buf[i % p]
        buf[i % p] = damp * 0.5 * (buf[i % p] + buf[(i + 1) % p])
    return out


# ---------------------------------------------------------------- music


def drum_hit(freq=90, sec=0.8, slap=0.3):
    t = t_of(sec)
    f = freq * (1 + 1.5 * np.exp(-t * 30))
    ph = 2 * np.pi * np.cumsum(f) / SR
    body = np.sin(ph) * env(len(t), 0.002, sec / 4)
    click = hp(noise(sec), 1500) * env(len(t), 0.0005, 0.01) * slap
    return body + click


# ---------------------------------------------------------------- loops
def wind():
    sec = 12
    t = t_of(sec)
    x = bp(noise(sec), 150, 900) * (0.5 + 0.5 * np.sin(2 * np.pi * t / 6.0 + 1) ** 2)
    x += bp(noise(sec), 1200, 2600) * 0.15 * (0.5 + 0.5 * np.sin(2 * np.pi * t / 4.0) ** 2)
    return loopify(x)


def fire():
    sec = 8
    x = lp(noise(sec), 300) * 0.8
    n = len(x)
    for _ in range(260):
        k = rng.integers(0, n - 2000)
        c = hp(rng.standard_normal(400), 2000) * env(400, 0.0, 0.002) * rng.uniform(0.3, 1.5)
        x[k:k + 400] += c
    return loopify(x, 0.5)


# ---------------------------------------------------------------- one shots
def swing(i):
    sec = 0.32
    t = t_of(sec)
    n = noise(sec)
    lo = 300 + 500 * i
    x = bp(n, lo, lo + 1500) * np.sin(np.pi * t / sec) ** 2
    x += bp(n, 120, 400) * np.sin(np.pi * t / sec) ** 3 * 0.8
    return x


def hit(i):
    sec = 0.45
    t = t_of(sec)
    f = (55 + 10 * i) * (1 + 2 * np.exp(-t * 40))
    body = np.sin(2 * np.pi * np.cumsum(f) / SR) * env(len(t), 0.001, 0.09)
    crunch = bp(noise(sec), 700, 3500) * env(len(t), 0.0, 0.035) * 0.8
    wet = lp(noise(sec), 900) * env(len(t), 0.005, 0.07) * 0.6
    return np.tanh((body * 1.4 + crunch + wet) * 2)


def slam():
    sec = 1.6
    t = t_of(sec)
    f = 38 * (1 + 2.5 * np.exp(-t * 18))
    body = np.sin(2 * np.pi * np.cumsum(f) / SR) * env(len(t), 0.001, 0.35)
    rub = lp(noise(sec), 700) * env(len(t), 0.002, 0.45)
    crack = hp(noise(sec), 2000) * env(len(t), 0.0, 0.05)
    return np.tanh((body * 1.5 + rub + crack * 0.6) * 1.8)


def hurt():
    sec = 0.35
    t = t_of(sec)
    f = 150 * (1 - 0.3 * t / sec)
    src = signal.sawtooth(2 * np.pi * np.cumsum(f) / SR)
    x = bp(src, 500, 900) + bp(src, 1100, 1500) * 0.4 + lp(noise(sec), 2000) * 0.2
    return x * env(len(t), 0.01, 0.12)


def bell():
    sec = 4.0
    t = t_of(sec)
    x = np.zeros_like(t)
    for r, a, d in [(1, 1, 2.5), (2.0, 0.6, 1.8), (2.76, 0.5, 1.2), (5.4, 0.3, 0.7), (8.93, 0.2, 0.4)]:
        x += a * np.sin(2 * np.pi * 392 * r * t) * np.exp(-t / d)
    x += hp(noise(sec), 3000) * env(len(t), 0, 0.01) * 0.3
    return x


def ward():
    sec = 1.8
    t = t_of(sec)
    x = np.zeros_like(t)
    for f in [660, 990, 1320, 1760, 2210]:
        x += np.sin(2 * np.pi * f * t * (1 - 0.3 * t / sec)) * np.exp(-t / 0.6) * rng.uniform(0.3, 1)
    x += bp(noise(sec), 3000, 8000) * env(len(t), 0, 0.3) * 0.5
    return x


def heartbeat():
    sec = 0.9
    x = np.zeros(int(sec * SR))
    for s, a in [(0.0, 1.0), (0.22, 0.7)]:
        d = drum_hit(48, 0.3, 0.0) * a
        k = int(s * SR)
        x[k:k + len(d)] += d
    return lp(x, 200)


def bolt():
    sec = 0.6
    t = t_of(sec)
    f = 900 * np.exp(-t * 3)
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * env(len(t), 0.005, 0.2)
    x += bp(noise(sec), 1500, 5000) * env(len(t), 0, 0.15) * 0.4
    return x


def click():
    sec = 0.12
    t = t_of(sec)
    return np.sin(2 * np.pi * 180 * t) * env(len(t), 0.001, 0.02) + bp(noise(sec), 2000, 5000) * env(len(t), 0, 0.006) * 0.4


def ignite():
    sec = 1.2
    t = t_of(sec)
    x = lp(noise(sec), 1500) * np.clip(t / 0.15, 0, 1) * np.exp(-t / 0.6)
    return x + fire()[: len(t)] * 0.4 * np.exp(-t / 0.8)


def koel():
    # the Asian koel: rising, whistled "ko-el, ko-el"
    out = []
    for k in range(2):
        for f0, f1, sec in [(1050 + k * 70, 1180 + k * 70, 0.13), (1250 + k * 70, 1620 + k * 90, 0.3)]:
            t = t_of(sec)
            f = np.linspace(f0, f1, len(t)) + 12 * np.sin(2 * np.pi * 22 * t)
            ph = 2 * np.pi * np.cumsum(f) / SR
            out.append((np.sin(ph) + 0.18 * np.sin(2 * ph)) * np.sin(np.pi * t / sec) ** 0.6)
            out.append(np.zeros(int(0.03 * SR)))
        out.append(np.zeros(int(0.16 * SR)))
    return np.concatenate(out)


def wardrum():
    x = np.zeros(int(1.1 * SR))
    for s, a in [(0.0, 1.0), (0.28, 0.8), (0.5, 1.0)]:
        d = drum_hit(70, 0.45, 0.25) * a
        k = int(s * SR)
        x[k:k + len(d)] += d[: len(x) - k]
    return x


def step():
    sec = 0.12
    t = t_of(sec)
    return lp(noise(sec), 600) * env(len(t), 0.002, 0.025)


if __name__ == "__main__":
    save("wind", wind(), 0.6)
    save("fire", fire(), 0.6)
    for i in range(3):
        save("swing%d" % i, swing(i), 0.6)
        save("hit%d" % i, hit(i), 0.95)
    save("slam", slam())
    save("hurt", hurt(), 0.7)
    save("bell", bell(), 0.7)
    save("ward", ward(), 0.7)
    save("heartbeat", heartbeat())
    save("bolt", bolt(), 0.6)
    save("click", click(), 0.5)
    save("ignite", ignite(), 0.7)
    save("step", step(), 0.25)
    save("koel", koel(), 0.6)
    save("wardrum", wardrum(), 0.95)
    print("audio written to", os.path.abspath(OUT))
