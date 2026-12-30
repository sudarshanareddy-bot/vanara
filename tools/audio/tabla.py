"""A real tabla: single strokes recorded by dio_333 (freesound.org, CC0), put together stroke by stroke as a player would.
Each hand has one drum, so a new stroke on a drum stops the ringing of the one before it."""
import os, subprocess, numpy as np
from instruments import SR, SA, rng, low
HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'samples', 'tabla')
TUNE = 272.2 / 279.2          # the recorded right-hand drum rings on 279 Hz; ours on Sa
_raw = {}
def raw(n, speed=1.0):
    k = (n, round(speed, 3))
    if k not in _raw:
        b = subprocess.run(['ffmpeg', '-v', 'error', '-i', f'{HERE}/tabla_{n}.flac', '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True, check=True).stdout
        x = np.frombuffer(b, np.float32).astype(float); on = max(0, int(np.argmax(np.abs(x) > .06 * np.abs(x).max())) - 30); x = x[on:]
        x = np.interp(np.arange(0, len(x) - 1, speed), np.arange(len(x)), x); x[:20] *= np.linspace(0, 1, 20); _raw[k] = x / np.abs(x).max()
    return _raw[k]
# right hand (dayan), left hand (bayan): name -> (recordings, loudness)
R = {'na': (('na', 'na', 'na_s'), .95), 'ta': (('tas2', 'tas3', 'tas1'), .9), 'tin': (('na_o',), .7), 'tun': (('tun1', 'tun2', 'tun3'), .75), 'te': (('te1', 'te_m'), .5), 'ti': (('te2',), .5), 're': (('re', 'te_ne'), .5)}
L = {'ge': (None, .5), 'ke': (('ke1', 'ke2', 'ke3'), .45), 'kat': (('ke3', 'dhec'), .7)}
LONG, MID, SHORT = ('ghe5', 'ghe6', 'ghe2', 'ghe7', 'ghe3'), ('ghe3', 'ghe7', 'ghe2', 'ghe4'), ('ghe4', 'ghe1', 'ghe4', 'ghe8')   # by how long the bass may ring and glide
BOL = {'dha': ('na', 'ge'), 'dhin': ('tin', 'ge'), 'dhi': ('tin', 'ge'), 'na': ('na', None), 'ta': ('ta', None), 'tin': ('tin', None), 'tun': ('tun', None), 'tu': ('tun', None), 'te': ('te', None), 'ti': ('ti', None),
       'ra': ('re', None), 're': ('re', None), 'ge': (None, 'ge'), 'ga': (None, 'ge'), 'ke': (None, 'ke'), 'ki': (None, 'ke'), 'ka': (None, 'ke'), 'kat': (None, 'kat'), 'dhet': ('ti', 'ge')}
def perform(strokes, total, speed=TUNE, bass=1.0, swing=.0025):
    """strokes: (second, bol, loudness 0..1.3). Returns left/right sound of `total` seconds."""
    out = np.zeros((2, int(SR * total) + SR)); last = {}
    for hand, tab, pan in ((0, R, .62), (1, L, .36)):
        ev = [(t, BOL[b][hand], v) for t, b, v in strokes if BOL[b][hand]]
        for i, (t, s, v) in enumerate(ev):
            gap = (ev[i + 1][0] if i + 1 < len(ev) else total) - t; names, g = tab[s]
            if s == 'ge': names = LONG if gap > .55 else MID if gap > .22 else SHORT
            pick = [n for n in names if n != last.get(s)] or names; n = last[s] = pick[rng.integers(len(pick))]
            x = raw(n, speed * (1 + rng.normal(0, .004))); m = min(len(x), int(SR * (gap + .012))); x = x[:m].copy(); f = min(m, int(SR * .012)); x[-f:] *= np.linspace(1, 0, f)
            if v < .7: x = low(x, 2500 + 7000 * v, 1)
            a = max(0, int(SR * (t + rng.normal(0, swing)))); x *= g * v * rng.uniform(.9, 1.06) * (bass if hand else 1); e = min(len(x), out.shape[1] - a)
            out[0, a:a + e] += x[:e] * np.cos(pan * np.pi / 2); out[1, a:a + e] += x[:e] * np.sin(pan * np.pi / 2)
    return out[:, :int(SR * total)]
