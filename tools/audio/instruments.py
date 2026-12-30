"""Instruments for Vanara's sacred sounds and music. Everything is computed here: no samples, nothing borrowed.
All share the tuning (Sa = 136.1 Hz), tanpura, voices and temple room of the approved Om."""
import numpy as np
from scipy.signal import butter, sosfilt, lfilter
from scipy.io import wavfile
SR = 44100
SA = 136.1
rng = np.random.default_rng(11)

def hz(semi, base=SA): return base * 2 ** (semi / 12)
def T(d): return np.arange(int(SR * d)) / SR
def band(x, lo, hi, order=2): return sosfilt(butter(order, [lo, hi], 'band', fs=SR, output='sos'), x)
def low(x, f, order=2): return sosfilt(butter(order, f, 'low', fs=SR, output='sos'), x)
def high(x, f, order=2): return sosfilt(butter(order, f, 'high', fs=SR, output='sos'), x)
def adsr(t, a, r, d):
    """Smooth rise and fall inside d seconds."""
    return np.sin(np.clip(np.minimum(t / a, (d - t) / r), 0, 1) * np.pi / 2) ** 2
def slow(t, rate, depth):
    k = int(t[-1] * rate) + 4
    return np.interp(t, np.linspace(0, t[-1], k), rng.normal(0, depth, k))
def harmonics(ph, amps):
    """Sum of amps[h] * sin(h * ph); amps are numbers or curves."""
    z = np.exp(1j * ph); w = z.copy(); out = np.zeros(len(ph))
    for i, a in enumerate(amps):
        if i: w *= z
        out += a * w.imag
    return out
def phase(f): return 2 * np.pi * np.cumsum(f) / SR + rng.uniform(0, 6)

# ---------------------------------------------------------------- strings
def tanpura(f, d=9.0):
    u = T(d); s = np.zeros(len(u))
    for h in range(1, 34):
        if h * f > 7000: break
        s += h ** -.85 * (1 - np.exp(-u / (.02 + .012 * h))) * np.exp(-u * (.33 + .045 * h)) \
            * np.sin(2 * np.pi * h * f * np.sqrt(1 + 4e-5 * h * h) * u + rng.uniform(0, 6)) * (1 + .4 * np.sin(np.pi * u + h))
    return s * np.clip((d - u) / 1.5, 0, 1)
def santoor(f, v=1.0, d=3.2):
    """Hammered strings, three to a note, a hair apart."""
    u = T(d); s = np.zeros(len(u))
    for det in (-1.6, .3, 1.9):
        g = f * 2 ** (det / 1200)
        for h in range(1, 16):
            fh = h * g * np.sqrt(1 + 1.2e-4 * h * h)
            if fh > 9000: break
            s += abs(np.sin(np.pi * h * .13)) * h ** (-1.0 - .5 * (1 - v)) * np.exp(-u * (1.1 + .5 * h + f / 700)) * np.sin(2 * np.pi * fh * u + rng.uniform(0, 1))
    tap = band(rng.normal(0, 1, len(u)), 900, 4000) * np.exp(-u / .006)
    return v * (s + .25 * tap) * np.clip(u / .0015, 0, 1) * np.clip((d - u) / .3, 0, 1)
def veena(f, v=1.0, d=1.6, slide=0.0):
    """Plucked, with the pull of the string into the note and the buzz of the wide bridge."""
    u = T(d); bend = 2 ** (slide * np.exp(-u / .05) / 12) * (1 + .004 * np.sin(2 * np.pi * 5.2 * u) * np.clip((u - .25) / .3, 0, 1))
    n = min(28, int(6500 / f))
    amps = [abs(np.sin(np.pi * h * .19)) * h ** -.8 * (1 - .7 * np.exp(-u / (.008 * h))) * np.exp(-u * (1.0 + .22 * h)) for h in range(1, n + 1)]
    s = harmonics(phase(f * bend), amps) + .2 * band(rng.normal(0, 1, len(u)), 700, 3000) * np.exp(-u / .005)
    return v * s * np.clip(u / .001, 0, 1) * np.clip((d - u) / .1, 0, 1)
def vina(notes, tail=2.2, base=SA, v=1.0, dark=0.0, shake=1.0, soft=0.0):
    """The leading veena. notes: (start s, length s, semitone, loudness). Loudness 0 = no new pluck: the finger pulls the
    ringing string on to that note. The wide bridge makes the overtones bloom late and sink slowly (the buzz).
    Sa and Pa are held still, the other long notes are shaken, as the tradition has it. Returns (sound, first start)."""
    t0 = notes[0][0]; end = max(n[0] + n[1] for n in notes) - t0 + tail; out = np.zeros(int(SR * end) + 10); i = 0
    while i < len(notes):
        j = i + 1
        while j < len(notes) and notes[j][3] == 0: j += 1
        g = notes[i:j]; st = g[0][0] - t0; nxt = notes[j][0] - t0 if j < len(notes) else end
        d = min(nxt - st + .05, end - st); u = T(d); k = np.full(len(u), float(g[0][2])) - .55 * np.exp(-u / .035)
        for q, n in enumerate(g):
            x = u - (n[0] - t0 - st)
            if q: k += (n[2] - g[q - 1][2]) * (.5 - .5 * np.cos(np.pi * np.clip(x / min(.3, n[1] * .55), 0, 1)))
            if n[1] > .7 and n[2] % 12 not in (0, 7):
                k += shake * .38 * np.sin(2 * np.pi * 4.6 * x) * np.clip((x - .35) / .3, 0, 1) * np.clip((n[1] - x) / .2, 0, 1)
            elif n[1] > .9: k += .06 * np.sin(2 * np.pi * 5 * x) * np.clip((x - .5) / .4, 0, 1)
        f = base * 2 ** (k / 12); f0 = base * 2 ** (g[0][2] / 12); lv = g[0][3]; top = min(44, int(7000 / f0)); amps = []
        hc = 3 + 20 * lv * np.exp(-u / (.9 + dark * .6))
        for h in range(1, top + 1):
            pluck = (.25 + abs(np.sin(np.pi * h * .12))) * h ** (-.95 + .2 * lv) * (.45 if h == 1 else 1)
            pluck *= h ** (-.7 * soft); buzz = .55 * (1 - .9 * soft) * h ** -.45 * np.exp(-(np.log(h / hc) / .55) ** 2) * (1 - np.exp(-u / .05))
            wood = 1 + .9 / (1 + ((h * f0 - 230) / 70) ** 2) + .6 / (1 + ((h * f0 - 430) / 120) ** 2)
            amps.append(wood * (pluck * np.exp(-u * (.55 + .11 * h)) + buzz * np.exp(-u * .75)) * (1 + .25 * np.sin(2 * np.pi * .7 * u + h)))
        s = harmonics(phase(f), amps) + .7 * (1 - .85 * soft) * band(rng.normal(0, 1, len(u)), 900, 4200) * np.exp(-u / .006)
        s = lv * s * np.clip(u / (.0015 + .006 * soft), 0, 1) * np.clip((d - u) / .05, 0, 1); a = int(st * SR); out[a:a + len(s)] += s; i = j
    return v * out, t0
def side_strings(f=SA * 2, v=.5, d=3.5):
    """The three drone strings at the side, brushed with the little finger."""
    out = np.zeros(int(SR * (d + .2)))
    for i, q in enumerate((1, 1.5, 2)):
        x, _ = vina([(0, .5, 0, .5)], d - .5, f * q, soft=.8); a = int(.035 * i * SR); out[a:a + len(x)][:len(out) - a] += x[:len(out) - a]
    return v * out

_body = [(210, 90, 1.0), (450, 160, 1.1), (900, 400, .8), (2400, 1100, .45)]
def bowed(f, d, a=.12, r=.25, v=1.0, players=5, bright=1.0):
    """A small bowed section, left and right."""
    u = T(d); L = np.zeros(len(u)); R = L.copy(); e = adsr(u, a, r, d)
    for p in range(players):
        fr = f * 2 ** (rng.normal(0, 6) / 1200) * (1 + slow(u, 5, .0012) + .0035 * np.sin(2 * np.pi * rng.uniform(4.8, 5.8) * u + rng.uniform(0, 6)) * np.clip((u - .3) / .5, 0, 1))
        amps = []
        for h in range(1, int(min(5200, 5200 * bright) / f) + 1):
            b = .18 + sum(g / (1 + ((h * f - c) / w) ** 2) for c, w, g in _body)
            amps.append(b / h * np.exp(-h * f / (2600 * bright)))
        s = harmonics(phase(fr), amps) * (1 + slow(u, 9, .07))
        s += .012 * band(rng.normal(0, 1, len(u)), 1200, 4500)
        pan = .15 + .7 * p / max(1, players - 1)
        L += s * np.cos(pan * np.pi / 2); R += s * np.sin(pan * np.pi / 2)
    return v * np.stack([L, R]) * e / players

def guitar(f, v=1.0, d=3.5, slide=0.0, bend_to=0.0, bend_at=.4, damp=.9965):
    """Steel-string guitar as a real vibrating string (a loop of delay). slide = semitones he slides in from;
    bend_to = semitones the string is pulled up after bend_at seconds, as on a sitar."""
    u = T(d + .1); N = SR / f - 1.0; k = int(N); fr = N - k
    x = np.zeros(len(u)); m = int(SR / f); b = low(rng.uniform(-1, 1, m * 3), 1300 + 4200 * v, 1)[m:2 * m]; x[:m] = b - b.mean()
    c = int(m * .17); x[c:] = x[c:] - .85 * x[:-c]
    taps = np.convolve([1 - fr, fr], [.12, .76, .12]); a = np.zeros(k + 5); a[0] = 1
    g = damp ** (130 / f) if f > 130 else damp; a[k:k + 4] = -g * taps
    s = lfilter([1], a, x)
    if slide or bend_to:
        r = 2 ** ((slide * (.5 + .5 * np.cos(np.pi * np.clip((u - .03) / .11, 0, 1))) + bend_to * (.5 - .5 * np.cos(np.pi * np.clip((u - bend_at) / .16, 0, 1)))
                   + .12 * np.sin(2 * np.pi * 5.3 * u) * np.clip((u - bend_at - .3) / .4, 0, 1)) / 12)
        s = np.interp(np.cumsum(r) - r[0], np.arange(len(s)), s, right=0)
    s = s + 1.1 * band(s, 85, 130, 1) + .8 * band(s, 180, 260, 1) + .35 * band(s, 380, 520, 1)
    s = low(s, 6500, 1); s /= np.abs(s[:SR // 5]).max()
    return v * s * np.clip((d + .1 - u) / .15, 0, 1)

# ---------------------------------------------------------------- breath
def bansuri(notes, total, base=SA * 2):
    """One continuous line. notes: (start s, length s, semitone, loudness, glide s). Notes that touch are one breath."""
    u = T(total); k = np.zeros(len(u)); e = np.zeros(len(u)); chiff = np.zeros(len(u)); vib = np.zeros(len(u)); last = None; end = -9
    for st, d, semi, v, gl in notes:
        i = int(st * SR); j = min(len(u), int((st + d) * SR)); x = u[i:j] - st; same = st - end < .06
        k[i:] = semi
        if same: k[i:j] = last + (semi - last) * (.5 - .5 * np.cos(np.pi * np.clip(x / gl, 0, 1)))
        else: k[i:j] = semi - .7 * np.exp(-x / .045)
        rise = np.clip(x / .09, 0, 1) if not same else 1
        e[i:j] = v * rise * (1 - .18 * np.exp(-((x - .03) / .03) ** 2) * same) * (.86 + .14 * np.sin(np.pi * np.clip(x / d, 0, 1)))
        if not same: chiff[i:j] += v * np.exp(-x / .035)
        vib[i:j] = np.clip((x - .45) / .8, 0, 1)
        last = semi; end = st + d
    # a breath ends softly
    g = np.hanning(int(.11 * SR)); g /= g.sum(); e = np.convolve(e, g, 'same')
    g = np.hanning(int(.05 * SR)); g /= g.sum(); k = np.convolve(np.pad(k, len(g), 'edge'), g, 'same')[len(g):-len(g)]
    w = np.sin(phase(np.full(len(u), 4.7) + slow(u, 1, .3)))
    f = base * 2 ** (k / 12) * (1 + vib * .0065 * w + slow(u, 3, .0012))
    amp = e * (1 + .13 * vib * w + slow(u, 8, .03)); ph = phase(f)
    s = harmonics(ph, [amp, .34 * amp ** 1.4, .2 * amp ** 1.7, .055 * amp ** 2, .035 * amp ** 2, .012 * amp ** 2])
    n = low(rng.normal(0, 1, len(u)), 130); n /= n.std()
    air = band(rng.normal(0, 1, len(u)), 1400, 6500)
    return s + amp * (.05 * n * np.sin(ph + .5) + .03 * n * np.sin(2 * ph)) + .035 * air * e + .25 * band(rng.normal(0, 1, len(u)), 700, 3500) * chiff
def horn(f, d, v=1.0, a=.18, r=.35, scoop=.09, body=((620, 260, 1.), (1250, 500, .5)), air=.05, fall=.0):
    """Conch and long war horn: the louder the breath, the brighter the tone."""
    u = T(d); e = adsr(u, a, r, d) * (1 + slow(u, 4, .05))
    fr = f * (1 - scoop * np.exp(-u / (.55 * a + .02)) - fall * np.clip((u - d + r * 1.3) / (r * 1.3), 0, 1) ** 2 + slow(u, 3, .0018) + .003 * np.sin(2 * np.pi * 5 * u) * np.clip(u - .8, 0, 1))
    amps = []
    for h in range(1, int(5000 / f) + 1):
        b = .35 + sum(g / (1 + ((h * f - c) / w) ** 2) for c, w, g in body)
        amps.append(b * h ** -.55 * np.exp(-h * f / (250 + 1500 * v * np.maximum(e, 0) ** 1.5)))
    n = band(rng.normal(0, 1, len(u)), 350, 3000)
    return v * e * harmonics(phase(fr), amps) + v * air * n * (e + 1.6 * np.exp(-((u - .06) / .07) ** 2))

# ---------------------------------------------------------------- voices, as in the Om
VOWEL = {'a': ([680, 1080, 2500], [1, .55, .16], [90, 110, 170]), 'o': ([450, 780, 2420], [1, .4, .08], [80, 98, 170]),
         'u': ([310, 760, 2250], [1, .22, .03], [70, 95, 170]), 'm': ([250, 1000, 2150], [1, .03, .008], [60, 200, 170])}
def voices(f, d, vowel='o', n=6, a=1.2, r=1.6, v=1.0, spread=.5):
    F, G, B = VOWEL[vowel]; u = T(d); L = np.zeros(len(u)); R = L.copy()
    for _ in range(n):
        f0 = f * 2 ** (rng.normal(0, 5) / 1200); sc = rng.uniform(.95, 1.06); dl = rng.uniform(0, min(.25, a * .4))
        fr = f0 * (1 + slow(u, 1.5, .0022) + slow(u, 7, .0007) - .03 * np.exp(-np.maximum(u - dl, 0) / .2)
                   + .0035 * np.sin(2 * np.pi * rng.uniform(4.2, 5) * u + rng.uniform(0, 6)) * np.clip((u - 1) / 2, 0, 1))
        am = [h ** -.75 * (sum(g / (1 + ((h * f0 - c * sc) / b) ** 2) for c, g, b in zip(F, G, B)) + .05 * np.exp(-h * f0 / 500)) for h in range(1, int(4200 / f0))]
        s = harmonics(phase(fr), am) * adsr(np.maximum(u - dl, 0), a, r, d - dl) * (1 + slow(u, 3, .05)); p = .5 + rng.uniform(-spread, spread) * .6
        L += s * np.cos(p * np.pi / 2); R += s * np.sin(p * np.pi / 2)
    return v * np.stack([L, R]) / n ** .7

# ---------------------------------------------------------------- rakshasas
def creature(d, pitch, mouth, loud, rough=.5, rate=28, breath=.4, size=1.0, drive=3.0, sub=.4, sharp=-.45):
    """A throat that is not human. pitch, loud: [(second, value)]; mouth: [(second, (f1, f2, f3))]; size > 1 = bigger skull."""
    u = T(d); cv = lambda p: np.interp(u, [q[0] for q in p], [q[1] for q in p])
    f = cv(pitch) * (1 + slow(u, 30, .02 + .05 * rough) + slow(u, 5, .02)); e = cv(loud); e = low(e, 30, 1)
    F = [np.interp(u, [q[0] for q in mouth], [q[1][i] / size for q in mouth]) * (1 + slow(u, 6, .03)) for i in range(3)]; W = [90 / size + 40, 130 / size + 50, 260]; G = [1, .75, .35]
    ph = phase(f); fm = f.mean(); amps = [h ** sharp * sum(g / (1 + ((h * f - c) / w) ** 2) for c, w, g in zip(F, W, G)) + .02 * h ** -1. for h in range(1, int(4200 / fm) + 1)]
    s = harmonics(ph, amps) + sub * harmonics(ph / 2, [0 if h % 2 == 0 else .7 * a for h, a in enumerate(np.repeat(amps, 2, axis=0)[:40], 1)])
    # flutter of loose folds: uneven, never a clean tremolo
    fl = np.cumsum(rate * (1 + slow(u, 12, .25))) / SR; s *= 1 - rough * (.5 + .5 * np.cos(2 * np.pi * fl)) ** 1.5
    n = 0
    for c, w, g in zip(F, W, G):
        z = low(rng.normal(0, 1, len(u)), w * 1.6, 1) + 1j * low(rng.normal(0, 1, len(u)), w * 1.6, 1); z /= np.abs(z).std() + 1e-9
        n = n + g * (z * np.exp(2j * np.pi * np.cumsum(c * 1.15) / SR)).real
    s = s / (s.std() + 1e-9) + breath * n / n.std() * (.6 + .4 * np.cos(2 * np.pi * fl))
    s = np.tanh(s * e * drive * .5) / np.tanh(drive * .5)
    return high(low(s, 7500 / size ** .5, 1), 30) * np.clip(u / .004, 0, 1) * np.clip((d - u) / .06, 0, 1)
def rattle(d, start, stop, v=1.0, f=900):
    """Dry clicking deep in the throat, from start to stop clicks a second."""
    u = T(d); c = np.cumsum(np.interp(u, [0, d], [start, stop]) * (1 + slow(u, 20, .2))) / SR; hit = np.flatnonzero(np.diff(np.floor(c)) > 0); out = np.zeros(len(u) + SR)
    for i in hit:
        x = T(.05); q = f * rng.uniform(.85, 1.2); out[i:i + len(x)] += rng.uniform(.5, 1) * np.exp(-x / .006) * (np.sin(2 * np.pi * q * x) + .6 * np.sin(2 * np.pi * q * 2.3 * x))
    return v * out[:len(u)] * np.sin(np.pi * u / d) ** .5

# ---------------------------------------------------------------- bronze
def bell(f, d=9.0, v=1.0, hard=1.0):
    """Temple bell. Each partial is a close pair, which gives the slow beating of cast bronze."""
    u = T(d); s = np.zeros(len(u))
    for q, a, dec in [(.5, .55, .28), (1, .9, .42), (1.2, .45, .6), (1.5, .3, .75), (2, 1, .8), (2.51, .33, 1.3), (2.67, .28, 1.5), (3.01, .4, 1.7), (4.03, .3, 2.4), (5.2, .2, 3.4), (6.5, .13, 4.6), (8.1, .09, 6.5), (9.9, .05, 9)]:
        if q * f > 12000: break
        for k in (0, 1):
            s += a * (.65 if k == 0 else .4) * q ** (-.45 * (2 - hard)) * np.exp(-u * dec * (1 + .12 * k)) * np.sin(2 * np.pi * (q * f + k * rng.uniform(.35, .9)) * u + rng.uniform(0, 6))
    s += .5 * hard * band(rng.normal(0, 1, len(u)), 1500, 7000) * np.exp(-u / .004)
    return v * s * np.clip(u / .001, 0, 1) * np.clip((d - u) / 1.5, 0, 1)
def manjira(v=1.0, f=2180, d=2.2, closed=False):
    """Small hand cymbals."""
    u = T(d); s = np.zeros(len(u)); k = 9 if closed else 1
    for q, a, dec in [(1, 1, 1.6), (1.006, .8, 1.7), (2.72, .5, 3), (2.735, .4, 3.2), (4.9, .22, 6)]:
        if f * q < 15000: s += a * np.exp(-u * dec * k) * np.sin(2 * np.pi * f * q * u + rng.uniform(0, 6))
    return v * s * np.clip(u / .001, 0, 1) * np.clip((d - u) / .3, 0, 1)
def ghungroo(v=1.0, d=.35, n=16):
    """Ankle bells: a handful of tiny bells that do not fall together."""
    u = T(d); s = np.zeros(len(u))
    for _ in range(n):
        at = abs(rng.normal(0, .035)); x = np.maximum(u - at, 0)
        s += (u >= at) * rng.uniform(.3, 1) * np.exp(-x * rng.uniform(25, 60)) * np.sin(2 * np.pi * rng.uniform(4200, 9000) * x)
    return v * s / n ** .5 * np.clip((d - u) / .05, 0, 1)

# ---------------------------------------------------------------- skins
def drum(f, v=1.0, d=1.1, drop=.35, dec=4.5, slap=.35, slapband=(250, 2200), modes=((1, 1), (1.59, .5), (2.14, .3), (2.3, .22), (2.65, .15), (3.16, .1))):
    u = T(d); fr = f * (1 + drop * v * np.exp(-u / .028)); s = np.zeros(len(u)); c = np.cumsum(fr) / SR
    for i, (q, a) in enumerate(modes):
        s += a * np.exp(-u * dec * (1 + 1.1 * i)) * np.sin(2 * np.pi * q * c + (0 if i == 0 else rng.uniform(0, 3)))
    n = rng.normal(0, 1, len(u))
    s += slap * v * band(n, *slapband) * np.exp(-u / .022) * 1.6 + .12 * v * high(n, 2500) * np.exp(-u / .004)
    return v * s * np.clip(u / .0008, 0, 1) * np.clip((d - u) / .1, 0, 1)
def nagada(v=1.0, size=1.0, n=4, wide=.7):
    """Big kettle war drums, several players who never land on exactly the same instant."""
    m = int(SR * 1.7); out = np.zeros((2, m))
    for i in range(n):
        s = drum(rng.uniform(56, 72) / size, v * rng.uniform(.85, 1), 1.5, .45, rng.uniform(3.2, 4.4), .5, (180, 1700))
        at = int(SR * abs(rng.normal(0, .006))); p = .5 + wide * (i / max(1, n - 1) - .5)
        out[0, at:at + len(s)] += s * np.cos(p * np.pi / 2); out[1, at:at + len(s)] += s * np.sin(p * np.pi / 2)
    return out / n ** .6
def dhol(v=1.0): return drum(118, v, .6, .3, 8, .5, (300, 2600))
def tili(v=1.0): return drum(390, v * .7, .25, .1, 22, .9, (1200, 5200))
def ge(v=1.0, bend=.35):
    """Low side of the tabla: the palm pushes the pitch up after the stroke."""
    u = T(.9); fr = 78 * (1 + bend * (1 - np.exp(-u / .09)) + .25 * np.exp(-u / .012)); c = 2 * np.pi * np.cumsum(fr) / SR
    s = np.sin(c) * np.exp(-u * 5) + .22 * np.sin(2 * c + 1) * np.exp(-u * 8) + .3 * band(rng.normal(0, 1, len(u)), 200, 1200) * np.exp(-u / .01)
    return v * s * np.clip(u / .001, 0, 1) * np.clip((.9 - u) / .1, 0, 1)
def na(v=1.0, open_=False, f=SA * 2):
    """High side of the tabla; its loaded skin rings in true harmonics."""
    u = T(.8); w = [(1, 1.0, 4), (2, .55, 7), (3, .3, 10), (4, .15, 14), (5, .08, 18)] if open_ else [(1, .12, 12), (2, .8, 9), (3, .75, 11), (4, .3, 15), (5, .2, 20)]
    s = sum(a * np.exp(-u * k) * np.sin(2 * np.pi * f * q * u * (1 + .002 * q)) for q, a, k in w)
    return v * (s + .5 * band(rng.normal(0, 1, len(u)), 1500, 6000) * np.exp(-u / .005)) * np.clip(u / .0008, 0, 1) * np.clip((.8 - u) / .1, 0, 1)
def tham(v=1.0):
    """Low side of the mridangam: deeper and drier than the tabla's, no push of the palm."""
    u = T(.8); c = 2 * np.pi * np.cumsum(68 * (1 + .3 * np.exp(-u / .02))) / SR
    return v * (np.sin(c) * np.exp(-u * 6) + .3 * np.sin(1.6 * c) * np.exp(-u * 11) + .4 * band(rng.normal(0, 1, len(u)), 150, 900) * np.exp(-u / .012)) * np.clip(u / .001, 0, 1)
def chapu(v=1.0, f=SA * 2):
    """The mridangam's bright half-open slap."""
    u = T(.5); s = sum(a * np.exp(-u * k) * np.sin(2 * np.pi * f * q * u) for q, a, k in [(1.5, .7, 9), (2.52, .7, 11), (3.55, .45, 14), (4.6, .25, 18)])
    return v * (s + .6 * band(rng.normal(0, 1, len(u)), 1200, 5000) * np.exp(-u / .007)) * np.clip(u / .0008, 0, 1) * np.clip((.5 - u) / .1, 0, 1)
def bols(m, bus, text, at, step, v=1.0):
    """Plays drum syllables, one a step ('-' = rest, 'a+b' = two in one step). Capital first letter = accent.
    Tabla: dha dhin ta tin ti ge ke. Mridangam: tham nam dhim chap."""
    hands = {'dha': ((ge, .9), (na, .8)), 'dhin': ((ge, .8), ('o', .8)), 'ta': ((na, .85),), 'tin': (('o', .75),), 'ti': ((ka, .5),), 'ge': ((ge, .75),), 'ke': ((ka, .65),),
             'tham': ((tham, 1.),), 'nam': ((na, .7),), 'dhim': (('o', .8),), 'chap': ((chapu, .7),)}
    for i, tok in enumerate(text.split()):
        for j, t in enumerate(parts := tok.split('+')):
            if t == '-': continue
            for f, g in hands[t.lower()]:
                x = na(1, True) if f == 'o' else f(1.0)
                m.add(bus, x, at + (i + j / len(parts)) * step + rng.normal(0, .003), v * g * (1.25 if t[0].isupper() else 1) * rng.uniform(.82, 1.05), .4 if f in (ge, tham) else .58)
def ka(v=1.0):
    u = T(.12); return v * band(rng.normal(0, 1, len(u)), 500, 3200) * np.exp(-u / .014) * np.clip(u / .001, 0, 1)

# ---------------------------------------------------------------- mixing
_ir = None
def room_ir():
    global _ir
    if _ir is None:
        r = np.random.default_rng(7); tt = T(3.6); out = []
        for _ in range(2):
            x = low(r.normal(0, 1, len(tt)) * np.exp(-tt * 2) * np.clip(tt / .025, 0, 1), 2600, 1); out.append(x / np.sqrt((x ** 2).sum()))
        _ir = np.stack(out)
    return _ir
class Mix:
    """Tracks added by time. loop=True folds every tail and echo back to the start, so the piece has no seam."""
    def __init__(s, seconds, loop=False): s.n = int(SR * seconds); s.loop = loop; s.bus = {}
    def add(s, name, x, at, gain=1.0, pan=.5):
        if x.ndim == 1: x = np.stack([x * np.cos(pan * np.pi / 2), x * np.sin(pan * np.pi / 2)]) * 1.2
        b = s.bus.setdefault(name, np.zeros((2, s.n))); i = int(round(at * SR)); m = x.shape[1]
        if s.loop: 
            idx = (i + np.arange(m)) % s.n
            for c in (0, 1): np.add.at(b[c], idx, x[c] * gain)
        else:
            i = max(0, i); m = min(m, s.n - i); b[:, i:i + m] += x[:, :m] * gain
    def render(s, levels):
        """levels: bus -> (loudness against the others in dB rms, echo share)"""
        out = np.zeros((2, s.n)); s.stem = {}; ir = room_ir(); m = s.n if s.loop else s.n + ir.shape[1]
        irf = np.fft.rfft(ir, m, axis=1)
        for k, (db, wet) in levels.items():
            x = s.bus[k]; act = x[:, np.abs(x).max(0) > np.abs(x).max() * .01]; x = x / np.sqrt((act ** 2).mean()) * 10 ** (db / 20)
            w = np.fft.irfft(np.fft.rfft(x, m, axis=1) * irf, m, axis=1)[:, :s.n]
            s.stem[k] = x + w * wet; out += s.stem[k]
        return out
def finish(x, name, peak=.82, drive=1.0, loop=False, fade=1.5):
    if loop: x = high(np.concatenate([x, x], 1), 34)[:, x.shape[1]:]
    else: x = high(x, 34) * np.clip((x.shape[1] / SR - T(x.shape[1] / SR)[:x.shape[1]]) / fade, 0, 1)
    x = np.tanh(x / np.abs(x).max() * drive); x *= peak / np.abs(x).max()
    wavfile.write(name, SR, (x.T * 32767).astype(np.int16)); return x
