"""The other recorded instruments: sitar (one string, bent to every note as a player bends it), tanpura, djembe, conch, bell."""
import json, os, subprocess, numpy as np
from instruments import SR, SA, low
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'samples'); INFO = json.load(open(f'{D}/more.json')); _w = {}
rng = np.random.default_rng(5)
def wav(n):
    if n not in _w: _w[n] = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f'{D}/{n}.flac', '-f', 'f32le', '-'], capture_output=True, check=True, stdin=subprocess.DEVNULL).stdout, np.float32).astype(float)
    return _w[n]
def read(x, pos):
    i = np.clip(pos.astype(int), 1, len(x) - 3); u = pos - i; a, b, c, d = x[i - 1], x[i], x[i + 1], x[i + 2]
    y = b + .5 * u * (c - a + u * (2 * a - 5 * b + 4 * c - d + u * (3 * (b - c) + d - a))); return np.where(pos < len(x) - 3, y, 0)
def sitar(phrases, total, base=SA * 2):
    """phrases as for the flute: [(second, length, steps over base, loudness, glide, touched note)]. A glide is a pull on the
    string that still rings: no new stroke. Every stroke ends the ring of the one before."""
    out = np.zeros(int(SR * total) + SR); last = -1
    for ph in phrases:
        strokes = []
        for n in ph:
            if strokes and n[4] > .1: strokes[-1].append(n)
            else: strokes.append([n])
        for j, st in enumerate(strokes):
            k = rng.choice([c for c in range(8) if c != last]); last = k; x = wav(f'sitar/d{k}'); hz = INFO[f'sitar/d{k}']
            a = st[0][0]; end = strokes[j + 1][0][0] + .05 if j + 1 < len(strokes) else st[-1][0] + st[-1][1] + 1.2
            t = np.arange(int((end - a + .02) * SR)) / SR - .02 + a; p = np.full(len(t), float(st[0][2]))
            if st[0][5] is not None: p += (st[0][5] - st[0][2]) * (1 - np.clip((t - a - .04) / .06, 0, 1)) # touched from the other note
            for q, r in zip(st, st[1:]): u = np.clip((t - r[0] + r[4]) / r[4], 0, 1); p += (r[2] - q[2]) * (3 * u * u - 2 * u ** 3)
            if st[-1][1] > .9: p += .12 * np.clip((t - st[-1][0] - .4) / .5, 0, 1) * np.sin(2 * np.pi * 4.8 * t)
            rate = base * 2 ** (p / 12) / hz; pos = np.cumsum(rate); pos += .02 * SR - pos[int(.02 * SR)]; y = read(x, np.maximum(pos, 1)) * (pos > 1)
            f = int((.05 if j + 1 < len(strokes) else .9) * SR); y[-f:] *= np.linspace(1, 0, f) ** 2; i = int((a - .02) * SR); i0 = max(0, -i); m = min(len(y), len(out) - i); out[i + i0:i + m] += y[i0:m] * st[0][3] * rng.uniform(.9, 1.05)
    return out[:int(SR * total)]
def tanpura(total, size=1.0, fade=3.0):
    """Goes round as long as it is needed, tuned to Sa; size .5 = an octave lower."""
    x = wav('tanpura/bed'); n = int(SR * total); r = SA / INFO['tanpura/bed'] * size; pos = (np.arange(n) * r) % (len(x)); y = read(np.concatenate([x, x[:8]]), np.maximum(pos, 1)); t = np.arange(n) / SR; return y * np.clip(t / fade, 0, 1) * np.clip((total - t) / fade, 0, 1)
KIT = {'B': ('bass', 5), 'b': ('bump', 4), 'o': ('tone', 4), 'S': ('slap', 4), 'r': ('ring', 5), 't': ('tip', 4)}
GAIN = {'B': .8, 'b': .78, 'o': .85, 'S': 1.0, 'r': .65, 't': .5}
def djembe(rows, bpm, size=1.0, pan=.5, loud=1.0, loop=True, tail=1.5, swing=.004):
    """rows: one string, one sign a sixteenth, | and blanks ignored: B bass, b harder bass, o tone, S slap, r ring, t fingertip, - nothing. A capital A
    after a sign is not needed: the beat is a little louder by itself. size under 1 = a greater drum."""
    s = [c for c in rows if c in KIT or c == '-']; q = 15 / bpm; n = int(round(len(s) * q * SR)); e = int(tail * SR); out = np.zeros(n + e); last = {}
    for i, c in enumerate(s):
        if c == '-': continue
        name, m = KIT[c]; k = rng.choice([z for z in range(m) if z != last.get(c)]); last[c] = k; x = wav(f'djembe/{name}{k}'); r = size * (1 + rng.normal(0, .006)); y = read(x, np.arange(int(len(x) / r)) * r + 1)
        v = GAIN[c] * (1.0 if i % 4 == 0 else .8 if i % 2 == 0 else .68) * rng.uniform(.9, 1.06); a = max(0, int((i * q + rng.normal(0, swing) * (i > 0)) * SR)); y = y[:len(out) - a]; out[a:a + len(y)] += y * v
    if loop: z = out[:n].copy(); z[:e] += out[n:n + e]; out = z
    return np.stack([out * np.cos(pan * np.pi / 2), out * np.sin(pan * np.pi / 2)]) * loud * 1.2
def bell(total, at, step, loud=1.0):
    """One strike of a temple bell at every second of `at`, tuned to `step` over Sa."""
    x = wav('bell/strike'); r = SA * 2 ** (step / 12) / INFO['bell/strike']; y = read(x, np.arange(int(len(x) / r)) * r + 1); out = np.zeros(int(SR * total))
    for t in at: i = int(t * SR); m = min(len(y), len(out) - i); out[i:i + m] += y[:m] * rng.uniform(.8, 1)
    return out * loud
