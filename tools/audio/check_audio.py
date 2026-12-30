"""Measures sounds nobody has listened to yet: tuning of single notes, loop seams, share of low/mid/high, and a picture."""
import sys, numpy as np
from scipy.io import wavfile
from scipy.signal import stft
import instruments as I
def pitch(x, f):
    X = np.abs(np.fft.rfft(x[6000:6000 + 32768] * np.hanning(32768), 2 ** 19)); q = np.fft.rfftfreq(2 ** 19, 1 / I.SR); k = (q > f * .94) & (q < f * 1.06); return 1200 * np.log2(q[k][X[k].argmax()] / f)
if sys.argv[1] == 'notes':
    for n, g in dict(guitar=lambda f: I.guitar(f), santoor=I.santoor, veena=lambda f: I.vina([(0, 2, 0, 1)], 1, f)[0], horn=lambda f: I.horn(f, 2), bowed=lambda f: I.bowed(f, 2)[0], voices=lambda f: I.voices(f, 3)[0], bansuri=lambda f: I.bansuri([(0, 2, 0, 1, 0)], 2, f)).items():
        print(n, 'cents off:', [round(pitch(g(I.hz(s)), I.hz(s)), 1) for s in (-12, 0, 7, 12, 19, 24)])
else:
    for p in sys.argv[1:]:
        sr, x = wavfile.read(p); x = x.mean(1) / 32768; X = np.abs(np.fft.rfft(x)) ** 2; q = np.fft.rfftfreq(len(x), 1 / sr); e = [0, 80, 200, 500, 1000, 2000, 4000, 8000, 16000]
        s = [10 * np.log10(X[(q >= a) & (q < b)].sum() / X.sum() + 1e-12) for a, b in zip(e, e[1:])]
        k = len(x) // sr // 4; r = [round(20 * np.log10(np.sqrt((x[i * 4 * sr:(i + 1) * 4 * sr] ** 2).mean()) + 1e-6)) for i in range(k)]
        print(p.split('/')[-1], 'bands dB', dict(zip(e[1:], np.round(s).astype(int).tolist())), '| level per 4 s', r, '| seam', round(abs(x[0] - x[-1]), 4), 'biggest step', round(abs(np.diff(x)).max(), 3))
def attacks(p):
    """Strokes a second in each 4 s, counted in the band where hands on skin are heard."""
    sr, x = wavfile.read(p); x = I.high(x.mean(1) / 32768, 2000); h = 220; r = np.sqrt((x[:len(x) // h * h].reshape(-1, h) ** 2).mean(1)); w = 200
    return [int(sum(1 for k in range(6, len(s) - 1) if s[k] == s[k - 5:k + 6].max() and s[k] > 1.25 * s[k - 6:k].min()) / (len(s) * h / sr)) for s in (r[i:i + 4 * w] for i in range(0, len(r) - 4 * w + 1, 4 * w))]
if sys.argv[1] != 'notes':
    for p in sys.argv[1:]: print(p.split('/')[-1], 'strokes/s', attacks(p))
