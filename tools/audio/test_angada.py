"""Test for Reddy: Angada's theme, only the real bansuri and the real tabla."""
import sys, re, json
import numpy as np
from notation import read as bols, SWARA
from tabla import perform
from instruments import SR, SA, room_ir, high, finish
from scipy.signal import fftconvolve
import flute
OUT = sys.argv[1]; BPM = 96; q = 60 / BPM
# note:beats. ~ glides here, (D)P touches D first, . = breath. Every line is one taal of 8.
TUNE = """
.:8
P:1 D:1 ~S':3 .:1 D:.5 S':.5 R':1
S':1 N:.5 D:.5 (D)P:2 m:.5 P:.5 ~D:2 .:1
m:1 G:.5 R:.5 (R)S:2 .:1 S:.5 R:.5 m:1 P:1
P:1 D:1 ~S':3 .:1 S':.5 R':.5 (m')R':1
~m':2 G':.5 R':.5 ~S':2 .:1 D:1 S':1
S':.5 N:.5 D:1 (D)P:.5 m:.5 P:1 ~D:2.5 .:1.5
.:1 P:.5 D:.5 (R')S':1.5 .:.5 P:.5 D:.5 (R')S':1.5 .:.5 P:.5 D:.5
~S':4 .:4
"""
def semi(w): return SWARA[w[0]] + 12 * w.count("'") - 12 * w.count(',')
ph = []; cur = []; b = 0.0; grid = []
for w in TUNE.split():
    m = re.fullmatch(r"(~?)(?:\((.+?)\))?([^:]+):([\d.]+)", w); d = float(m[4])
    if m[3] == '.':
        if cur: a = cur[-1]; ph.append(cur); cur = []
    else:
        s = semi(m[3]); v = .8 + .02 * max(0, s - 7) + (.08 if b % 8 == 0 else 0); cur.append((b * q, d * q, s, v, .2 if m[1] else .035, semi(m[2]) if m[2] else None)); grid.append(b)
    b += d
if cur: ph.append(cur)
DR = """instrument: tabla
speed: 96
loud: 0.75
Dha---Ge- Na---Ti- Na---Ke- Dhin---Na- | Dha---Ge- Na-NaTi- Na---Ke- Dhin-NaNa-
loud: 0.85
Dha---Ge- Na---Ti- Na---Ke- Dhin---Na- | Ta---Ke- Na---Ti- Na---Ge- Dhin---Na-
Dha---Ge- Na---Ti- Na---Ke- Dhin---Na- | Ta---Ke- Na---Ti- Na-GeNa- Dhin-NaNa-
Dha---Ge- Na---Ti- Na---Ke- Dhin---Na- | Ta---Ke- Na---Ti- Na---Ge- TiRaKiTa
loud: 1
Dha-TeGe- Na-NaTi- Na-TeKe- Dhin-NaNa- | Dha-TeGe- Na-NaTi- Na-TeGe- Dhin-NaNa-
Dha-TeGe- Na-NaTi- Na-TeKe- Dhin-NaNa- | Dha-TeGe- Na-NaTi- Na-TeGe- TiRaKiTa
Dha-TeGe- Na-NaTi- Na-TeKe- Dhin-NaNa- | Ta-TeKe- Na-NaTi- Na-TeGe- Dhin-NaNa-
loud: 1.05
Ge- TeTeGeNa Dha!--- Ge- | TeTeGeNa Dha!--- Ge- TeTeGeNa
Dha!
"""
r = bols(DR.replace('Ge- TeTe', 'Ge--- TeTe').replace('Dha!--- Ge- ', 'Dha!--- Ge--- ')); n = 68 * q + 1
assert abs(b - 72) < 1e-9, b; print('tabla beats', r['beats'])
fl = flute.play(ph, n, SA * 2); tb = perform(r['events'], n)
rms = lambda x: np.sqrt((x ** 2).mean()); fl *= .1 / rms(fl[int(8 * q * SR):int(60 * q * SR)]); tb *= .062 / rms(tb[:, :int(60 * q * SR)])
np.save(f'{OUT}/flute_stem.npy', fl.astype(np.float32)); np.save(f'{OUT}/tabla_stem.npy', tb.astype(np.float32)); json.dump([[g * q for g in grid], [x[2] for p in ph for x in p], [('kan' if x[5] is not None else 'breath' if not i else 'glide' if x[4] > .1 else 'next') for p in ph for i, x in enumerate(p)], [x[5] for p in ph for x in p]], open(f'{OUT}/grid.json', 'w'))
ir = room_ir(); wet = lambda x, k: np.stack([fftconvolve(x if x.ndim == 1 else x[c], ir[c])[:int(n * SR)] for c in (0, 1)]) * k
mix = np.stack([fl * .72, fl * .69]) + wet(fl, .3) + tb + wet(tb, .08); finish(mix, f'{OUT}/angada_real.wav', fade=1.2); print(n)
