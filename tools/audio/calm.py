"""Calm pieces from recordings alone: the bansuri, and a very light tabla under some. python3 tools/audio/calm.py <out folder> [names]
Then to_game.py <out folder>. Every tune is our own; notes stand on the beat of the tabla."""
import sys, re, json
import numpy as np
from scipy.signal import fftconvolve
from notation import read as bols, SWARA
from tabla import perform
from instruments import SR, SA, room_ir, finish
import flute
# note:beats. ~ glides here, (D)P touches D first, . = breath. One line = one round of 8.
PIECES = {
    # Mohanam, the open jungle
    'jungle': dict(bpm=76, drums=.030, tune="""
G:1 P:1 ~D:3 .:1 P:.5 D:.5 S':1
(S')D:1.5 P:.5 G:1 R:1 ~G:2.5 .:1.5
S:.5 R:.5 G:1 P:2 .:.5 D:.5 P:.5 G:.5 R:2
.:1 G:.5 P:.5 D:1 S':1 ~R':2.5 .:1.5
G':1 R':.5 S':.5 D:1.5 .:.5 S':1 D:.5 P:.5 ~G:2
.:1 P:1 (D)P:1 G:.5 R:.5 S:2.5 .:1.5
G:.5 P:.5 D:1 ~S':3 .:1 D:.5 S':.5 R':1
S':1 D:1 P:1.5 .:.5 G:1 (P)G:.5 R:.5 ~S:2
.:1 R:.5 G:.5 P:1 D:1 ~S':4
""", taal="""Dha------- Ge------- Na------- Tin------- | Na------- Ke------- Dhin------- Na-------
Dha------- Ge---Na--- Na------- Tin------- | Na------- Ke------- Dhin---Na--- Na-------"""),
    # Hamsadhwani, the sea: long notes that come like swell
    'beach': dict(bpm=66, drums=.024, tune="""
P:1 N:1 ~S':4 .:2
R':1 S':1 N:1 P:1 ~G:2.5 .:1.5
R:1 G:1 P:3 .:1 N:1 P:1
G:1 (P)G:1 R:1 ~S:3 .:2
G:1 P:1 N:1 S':1 ~R':3 .:1
G':1 R':1 S':1 N:.5 S':.5 ~P:3 .:1
N:1 S':1 P:1 G:1 R:1 G:1 P:1 .:1
R:1 G:1 ~S:4 .:2
""", taal="""Dhin------- - Na------- - | Tin------- - Na------- Ge-------"""),
    # Madhyamavati, beside a lamp: the flute alone
    'rest': dict(bpm=54, drums=0, tune="""
P:1 n:1 ~S':3 .:1.5 n:.5 P:1
m:1 (P)m:.5 R:.5 ~S:3 .:3
R:1 m:1 P:3 .:1 n:1 P:1
m:1 R:1 m:1 ~P:3 .:2
n:1 S':1 ~R':3 .:1 S':1 n:1
P:1 m:1 R:1 ~S:4 .:1
"""),
}
def semi(w): return SWARA[w[0]] + 12 * w.count("'") - 12 * w.count(',')
def phrases(tune, q, start):
    ph = []; cur = []; b = start
    for w in tune.split():
        m = re.fullmatch(r"(~?)(?:\((.+?)\))?([^:]+):([\d.]+)", w); d = float(m[4])
        if m[3] == '.':
            if cur: ph.append(cur); cur = []
        else: s = semi(m[3]); cur.append((b * q, d * q, s, .8 + .02 * max(0, s - 7) + (.05 if b % 8 == 0 else 0), .22 if m[1] else .04, semi(m[2]) if m[2] else None))
        b += d
    return (ph + [cur] if cur else ph), b
def make(name, out):
    p = PIECES[name]; q = 60 / p['bpm']; start = 8 if p['drums'] else 1
    for i, l in enumerate(p['tune'].strip().split('\n')): assert abs(sum(float(w.split(':')[1]) for w in l.split()) - 8) < 1e-9, (name, i, l)
    ph, beats = phrases(p['tune'], q, start); n = beats * q + 3
    rms = lambda x: np.sqrt((x ** 2).mean()); fl = flute.play(ph, n, SA * 2); fl *= .1 / rms(fl); ir = room_ir()
    wet = lambda x, k: np.stack([fftconvolve(x if x.ndim == 1 else x[c], ir[c])[:int(n * SR)] for c in (0, 1)]) * k
    mix = np.stack([fl * .66, fl * .62]) + wet(fl, .42)
    if p['drums']:
        lines = p['taal'].split('\n'); rounds = int(beats // 8); t = [f"instrument: tabla\nspeed: {p['bpm']}\nloud: 0.6"] + [lines[i % len(lines)] for i in range(rounds)] + ['Dhin']
        tb = perform(bols('\n'.join(t))['events'], n); tb *= p['drums'] / rms(tb); mix = mix + tb + wet(tb, .12)
    finish(mix, f'{out}/{name}.wav', fade=2.0)
    json.dump([[x[0], x[1], x[2]] for f in ph for x in f], open(f'{out}/{name}.json', 'w')); print(name, round(n, 1), 's')
if __name__ == '__main__':
    for n in sys.argv[2:] or PIECES: make(n, sys.argv[1])
