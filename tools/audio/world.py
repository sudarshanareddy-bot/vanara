"""Pieces for places and people, from recordings alone: sitar, tanpura, bansuri, djembe. python3 tools/audio/world.py <out folder> [names]
Then to_game.py <out folder>. Melodies are our own; one line of a tune = one round of 8 beats (signs: calm.py)."""
import sys, json, numpy as np
from scipy.signal import fftconvolve
from scipy.io import wavfile
import flute, more, drums
from calm import phrases
from instruments import SR, SA, room_ir, finish, high, low
rms = lambda x: np.sqrt((x ** 2).mean() + 1e-12)
def room(x, k):
    ir = room_ir(); x = x if x.ndim == 2 else np.stack([x, x]); return np.stack([fftconvolve(x[c], ir[c])[:x.shape[1]] for c in (0, 1)]) * k
def both(x, pan=.5): return np.stack([x * np.cos(pan * np.pi / 2), x * np.sin(pan * np.pi / 2)]) * 1.41
def tune(t, bpm, start, who, n, level, base=SA * 2):
    """-> sound and the notes, for measuring"""
    q = 60 / bpm; ph, b = phrases(t, q, start); y = (flute.play(ph, n, base) if who == 'flute' else more.sitar(ph, n, base)); return y * level / rms(y[np.abs(y) > .004]), [[x[0], x[1], x[2], base, who] for f in ph for x in f]
def length(t, bpm, start): return phrases(t, 60 / bpm, start)[1] * 60 / bpm
SITAR_GARDEN = """
P,:1 N,:1 S:2 R:1 ~G:2 .:1
G:1 R:.5 S:.5 N,:1 ~R:2 S:1 .:2
N,:.5 R:.5 G:1 M:1 ~P:3 .:2
P:1 M:.5 G:.5 R:1 G:1 ~R:1 S:2 .:1
S:.5 R:.5 G:1 (M)G:1 R:1 N,:1 D,:1 P,:2
D,:.5 N,:.5 R:1 ~S:3 .:3
"""
FLUTE_GARDEN = """
.:1 G:1 M:1 ~P:2 D:1 N:1 P:1
.:1 N:.5 D:.5 P:1 (P)M:1 G:2 .:2
R:1 G:1 M:1 D:1 ~N:2 .:2
S':1 N:.5 D:.5 P:1 M:.5 G:.5 ~R:3 .:1
"""
RAMA = """
R:1 m:1 ~P:4 .:2
n:1 P:1 (P)m:1 ~R:3 .:2
S:1 R:1 m:1 P:1 ~n:2 P:1 .:1
S':4 n:1 ~P:2 .:1
m:1 P:1 (n)P:1 m:1 ~R:3 .:1
m:1 R:1 ~S:5 .:1
"""
GRIEF = """
P:2 D:1 ~S':3 .:2
R':1 (g')R':1 S':1 ~D:3 .:2
P:1 D:1 P:1 g:1 ~R:3 .:1
.:1 g:1 R:1 ~S:4 .:1
S:1 R:1 g:1 ~P:3 .:2
D:1 P:1 (P)g:1 R:1 ~S:3 .:1
"""
RAVANA = """
S:2 r:1 ~S:3 .:2
G:1 r:1 ~S:2 N,:1 ~S:2 .:1
S:1 G:1 M:1 ~P:3 .:2
d:1 P:1 (P)M:1 G:1 ~r:3 .:1
M:.5 G:.5 r:1 N,:1 ~r:2 S:2 .:1
.:1 N,:1 r:1 ~S:4 .:1
"""
CAVE = """
.:4 P:1 ~S':3
.:3 N:1 (S')N:1 ~P:3
.:4 G:1 ~P:3
.:2 M:1 G:1 ~S:4
"""
def garden(out):
    a = length(SITAR_GARDEN, 72, 2); n = a + length(FLUTE_GARDEN, 72, 0) + length(SITAR_GARDEN.split('\n', 4)[4], 72, 0) + 3; k = round(a / (60 / 72)); f = k + 32
    s1, e1 = tune(SITAR_GARDEN, 72, 2, 'sitar', n, .1); s2, e2 = tune(SITAR_GARDEN.split('\n', 4)[4], 72, f, 'sitar', n, .1); fl, e3 = tune(FLUTE_GARDEN, 72, k, 'flute', n, .085)
    s = s1 + s2; tp = more.tanpura(n); tp *= .022 / rms(tp); finish(both(s, .42) + room(s, .28) + both(fl, .58) + room(fl, .4) + both(tp) + room(tp, .2), f'{out}/garden.wav', fade=2.5); return e1 + e3 + e2
def slow(name, t, bpm, who, level, bed, size=1.0, base=SA * 2, wet=.45):
    def f(out):
        n = length(t, bpm, 4) + 4; y, e = tune(t, bpm, 4, who, n, level, base); tp = more.tanpura(n, size, 4); tp *= bed / rms(tp); mix = both(y) + room(y, wet) + both(tp) + room(tp, .25)
        if name == 'ravana': d = more.djembe(('b' + '-' * 31) * 20, bpm, .4, loop=False)[:, :int(n * SR)]; d = np.pad(d, ((0, 0), (0, max(0, int(n * SR) - d.shape[1]))))[:, :mix.shape[1]]; d *= np.clip((n - 5 - np.arange(d.shape[1]) / SR) / 2, 0, 1); d = d * .25 / np.abs(d).max(); mix = mix + d + room(d, .5)
        if name == 'cave': d = more.bell(n, [2.5, 16.0, 28.5, 41.0], 36, .035); mix = mix + both(d, .6) + room(d, .8)
        finish(mix, f'{out}/{name}.wav', fade=3.5); return e
    return f
def rows(*r): return ''.join(r)
def layers(out, name, parts, whole):
    """All of one length, and all going round without a seam."""
    def wet(x, k): n = x.shape[1]; ir = room_ir(); y = np.stack([fftconvolve(x[c], ir[c]) for c in (0, 1)]); z = np.zeros_like(x); [np.add(z[:, :min(n, y.shape[1] - a)], y[:, a:a + n], out=z[:, :min(n, y.shape[1] - a)]) for a in range(0, y.shape[1], n)]; return x + k * z
    drums.OUT = out; drums.save({k: high(np.concatenate([wet(v, w)] * 2, 1), 34)[:, v.shape[1]:] for k, (v, w) in parts.items()}, whole); return []
def wild(out):
    b = 116; A = 'B--oo-S-B-oo--S-'; C = 'B-ooS--oB-oo-SS-'; E = 'B--SS-SS-oo-B-S-'; F = 'S-SS-S-S-SS-Sooo'
    lead = more.djembe(rows(A, A, A, C, A, A, C, F, A, C, A, C, E, E, C, F), b, 1.0, .58, .85)
    high_ = more.djembe(rows(*(['r-ttS-ttr-ttS-tt'] * 7 + ['S-SS-S-S-SS-S---'] + ['r-ttS-ttrtttS-tt'] * 7 + ['S-SS-S-S-SS-S---'])), b, 1.32, .3, .7)
    deep = more.djembe(rows(*(['B-----b-B---b---'] * 7 + ['B--B--B-B--B----']) * 2), b, .72, .5, .75)
    boss = more.djembe(rows(*(['B--b--B-B--b--bb'] * 3 + ['B-B-B-B-BbBbBbBb']) * 4), b, .62, .5, .9) + more.djembe(rows(*(['SoooSoooSoooSoSo'] * 3 + ['SSooSSooSSSSSSSS']) * 4), b, 1.15, .7, .55)
    return layers(out, 'wild', {'wild_fight': (lead + high_ + deep, .12), 'wild_boss': (boss, .22)}, 'wild')
def wild_near(out):
    b = 76; x = more.djembe(rows('B-------------b-', '----------------', 'B-----b---------', '----------r-r---', 'B-------------b-', '--------t---t---', 'B-----b---B-----', '----------------'), b, .62, .5, 1) + more.djembe(rows('----------------', '------o-o-------', '----------------', '----------------', '----------------', '------o-o--r----', '----------------', '----------------'), b, .8, .65, .6)
    return layers(out, 'wild_near', {'wild_near': (x, .4)}, None)
def war(out):
    b = 104; big = more.djembe(rows(*(['B---B-B-B---b-bb', 'B---B-B-B-b-B---', 'B---B-B-B---b-bb', 'B-B-B-B-BBBBb-b-']) * 4), b, .6, .5, .8); mid = more.djembe(rows(*(['--o-S--o--o-S-oo'] * 3 + ['S-ooS-ooS-S-SSSS']) * 4), b, .95, .35, .95)
    top = drums.part(b, '\n'.join([drums.A + drums.B + drums.A + drums.C] * 4), 1.0, .55)
    boss = more.djembe(rows(*(['BbB-BbB-BbB-BbBb'] * 3 + ['B-BBB-BBBBBBBBBB']) * 4), b, .72, .5, .7) + more.djembe(rows(*(['SoSoSSoSSoSoSSSS'] * 4) * 4), b, 1.2, .72, .55)
    m = big.shape[1]; assert abs(top.shape[1] - m) < 9, (top.shape, m); top = np.pad(top, ((0, 0), (0, 9)))[:, :m]; top *= rms(mid) * 1.0 / rms(top)
    return layers(out, 'war', {'war_fight': (big + mid + top, .2), 'war_boss': (boss, .22)}, 'war')
ALL = dict(garden=garden, rama=slow('rama', RAMA, 50, 'flute', .1, .03), grief=slow('grief', GRIEF, 52, 'flute', .1, .024), ravana=slow('ravana', RAVANA, 50, 'sitar', .1, .04, .5, SA),
           cave=slow('cave', CAVE, 48, 'sitar', .07, .04), wild=wild, wild_near=wild_near, war=war)
if __name__ == '__main__':
    for n in [n for n in sys.argv[2:] or ALL if n in ALL]: json.dump(ALL[n](sys.argv[1]), open(f'{sys.argv[1]}/{n}.json', 'w')); print('made', n)
    if 'conch' in (sys.argv[2:] or ['conch']): # the horn of the game: a real one, with the echo of the hills
        x = more.wav('conch/blow')[int(3.0 * SR):int(5.3 * SR)].copy(); x *= np.interp(np.arange(len(x)) / SR, [0, .12, 1.9, 2.3], [0, 1, .8, 0]); x = np.pad(x, (0, int(1.3 * SR))); m = both(x, .5) * .8 + room(x, .45); m *= np.clip((m.shape[1] - np.arange(m.shape[1])) / (1.2 * SR), 0, 1); wavfile.write(f'{sys.argv[1]}/conch.wav', SR, (m.mean(0) / np.abs(m.mean(0)).max() * .6 * 32767).astype(np.int16))
