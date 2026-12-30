"""The bansuri, from real notes (samples/bansuri): one breath at a time. The recordings are bent and joined, never looped as they are."""
import json, os, subprocess, numpy as np
from instruments import SR, SA
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'samples/bansuri')
NOTE = json.load(open(f'{D}/notes.json')); _wav = {}
HELD = {k: v for k, v in NOTE.items() if k[0] == 's'}; TONGUE = {k: v for k, v in NOTE.items() if k[0] == 't'}
rng = np.random.default_rng(11)
def wav(n):
    if n not in _wav: _wav[n] = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f'{D}/{n}.flac', '-f', 'f32le', '-'], capture_output=True, check=True, stdin=subprocess.DEVNULL).stdout, np.float32).astype(float)
    return _wav[n]
def fit(tail, x, at, per):
    """The place near `at` where x swings together with `tail`."""
    n = len(tail); at = int(min(max(at, 0), len(x) - n - 2 * per - 2)); c = np.array([(tail * x[at + k:at + k + n]).sum() for k in range(int(2 * per))]); return at + int(c.argmax())
def longer(x, need, per):
    """More of the same breath: jumps to other places of the note, each time where the waves meet."""
    out = x.copy(); f = int(.12 * SR); w = np.sin(np.linspace(0, np.pi / 2, f)) ** 2
    while len(out) < need:
        q = out[-f:]; at = fit(q, x, rng.uniform(.02, .35) * len(x), per); out = np.concatenate([out[:-f], q * (1 - w) + x[at:at + f] * w, x[at + f:]])
    return out
def read(x, pos):
    i = np.clip(pos.astype(int), 1, len(x) - 3); u = pos - i; a, b, c, d = x[i - 1], x[i], x[i + 1], x[i + 2]
    return b + .5 * u * (c - a + u * (2 * a - 5 * b + 4 * c - d + u * (3 * (b - c) + d - a)))
def breath(notes, low, tail=.22):
    """notes: (second, length, semitones over `low`, loudness, glide: seconds the pitch needs to come here from the note before,
    kan: a note touched before or None), one after the other without a gap. -> (sound, seconds before the first note begins)"""
    pre = .3; t0 = notes[0][0]; end = notes[-1][0] + notes[-1][1]; n = int((end - t0 + pre + tail) * SR); t = np.arange(n) / SR - pre + t0
    # 1. the pitch of the whole breath, arriving at every note on its beat
    p = np.full(n, float(notes[0][2]))
    for k, (a, d, s, v, g, kan) in enumerate(notes):
        if k:
            was = notes[k - 1][2]; g = max(g, .035); u = np.clip((t - (a - g + (.012 if g < .05 else 0))) / g, 0, 1); p = np.where(t >= a - g, was + (s - was) * (3 * u * u - 2 * u ** 3), p)
        if kan is not None and k: # touched just before the beat, the note itself stands on it
            was = notes[k - 1][2]; u = np.clip((t - a + .1) / .03, 0, 1); w = np.clip((t - a + .025) / .035, 0, 1); p = np.where((t >= a - .1) & (t < a + .01), was + (kan - was) * u * (1 - w) + (s - was) * w, p)
        if d > .7: # the swing comes late, and grows
            q = np.clip((t - a - .4 * d) / (.35 * d), 0, 1) * np.clip((a + d - t) / .12, 0, 1); p = p + q * .16 * np.sin(2 * np.pi * np.cumsum(4.6 + .5 * q) / SR)
    p += .035 * np.interp(t, np.arange(t[0], t[-1] + .5, .23), rng.normal(0, 1, len(np.arange(t[0], t[-1] + .5, .23))))
    p -= .25 * np.clip((t - end) / tail, 0, 1); hz = low * 2 ** (p / 12)
    # 2. every note from its own recording, handed over while the waves swing together
    out = np.zeros(n); f = int(.045 * SR); shift = 12 * np.log2(low / 338.5)
    for k, (a, d, s, v, g, kan) in enumerate(notes):
        def near(tab): return min(tab, key=lambda m: (abs(tab[m]['step'] - s), -len(wav(m)) if d > 1.2 else len(wav(m)) * (d <= .7)))
        m = near(HELD); y = wav(m); base = HELD[m]['hz']; per = SR / base
        i0 = 0 if k == 0 else int((a - max(g, .035) / 2 - t[0]) * SR) - f // 2; i1 = n if k == len(notes) - 1 else int((notes[k + 1][0] - max(notes[k + 1][4], .035) / 2 - t[0]) * SR) + f // 2 + 1
        step = hz[i0:i1] / base; pos = np.cumsum(step); y = longer(y, pos[-1] + 4 * per + 4 * f, per)
        if k == 0: # the tongue
            c = near(TONGUE); z = wav(c); st = TONGUE[c]['start']; b = int(pre * SR); r = hz / TONGUE[c]['hz']; zp = np.cumsum(r); zp += st * SR - zp[b]
            h = int(.085 * SR); w = int(.06 * SR); j = b + h
            for _ in range(3): # half of its loudness is reached on the beat
                head = np.where(zp > 1, read(z, np.maximum(zp, 1)), 0); l = np.convolve(np.abs(head[:j + w]), np.ones(400) / 400, 'same'); full = l[j - w // 2:j + w // 2].mean(); late = int(np.argmax(l > full * .5)) - b; zp += late * r[b]
            e = np.sqrt((head[j - w:j + w] ** 2).mean()); head *= .1 / e
            q = head[j:j + w]; at = fit(q[:w], read(y, 2 + np.cumsum(step)[:int(6 * f)]), .01 * SR, SR / hz[j]); body = read(y, 2 + np.concatenate([np.zeros(1), np.cumsum(step[j:])])[:-1] + np.cumsum(step)[at])
            x = head[:i1].copy(); ramp = np.clip(np.arange(i1 - j) / w, 0, 1); x[j:] = x[j:] * (1 - ramp) + body * ramp; out[:i1] = x
        else:
            seg = read(y, 2 + pos); q = out[i0:i0 + f]; at = fit(q, read(y, 2 + np.cumsum(np.full(int(8 * f), step[0]))), .01 * SR, SR / hz[i0]); seg = read(y, 2 + pos + at * step[0]); w = np.linspace(0, 1, f)
            out[i0:i0 + f] = q * (1 - w) + seg[:f] * w; out[i0 + f:i1] = seg[f:]
    # 3. the breath: swells on long notes, rests between
    A = np.array([[a + (.02 if k else -pre), v * (.8 if d > .7 and k else .92 if k else 1) * (.62 if s > 14 else 1)] for k, (a, d, s, v, g, kan) in enumerate(notes)] + [[a + d * .45, v * (1.25 if d > .7 else 1) * (.62 if s > 14 else 1)] for a, d, s, v, g, kan in notes] + [[end, notes[-1][3] * .65]]); A = A[A[:, 0].argsort()]
    out *= np.interp(t, A[:, 0], A[:, 1]) * np.interp(t, [end - .1, end + tail], [1, 0]) ** 1.6
    return out, pre
def play(phrases, total, low):
    x = np.zeros(int(SR * total) + SR)
    for ph in phrases: y, pre = breath(ph, low); i = int((ph[0][0] - pre) * SR); j = max(0, -i); m = min(len(y), len(x) - i); x[i + j:i + m] += y[j:m]
    return x[:int(SR * total)]
