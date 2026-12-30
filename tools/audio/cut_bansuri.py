"""Cuts the bansuri recordings of sankalp (freesound.org 179693 to 179698, CC BY 4.0) into single notes:
python3 tools/audio/cut_bansuri.py <folder with s179693.wav ...>. Needs librosa. Writes samples/bansuri."""
import sys, os, json, numpy as np, librosa, soundfile as sf
SR = 44100; D = sys.argv[1]; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'samples/bansuri')
# name: (recording, from, to, steps over the lowest Sa); s = held notes, t = notes begun with the tongue
CUTS = {'s0': (179693, .72, 1.55, 0), 's0_long': (179695, .8, 9.8, 0), 's2': (179693, 1.72, 2.5, 2), 's4': (179693, 2.72, 3.5, 4), 's5': (179693, 3.68, 4.5, 5), 's7': (179693, 4.65, 5.45, 7),
        's9': (179693, 5.65, 6.45, 9), 's11': (179693, 6.62, 7.38, 11), 's12': (179693, 8.0, 9.2, 12), 's12_oct': (179694, 5.1, 8.8, 12), 's12_long': (179696, 1.0, 9.0, 12), 's19': (179694, 9.95, 14.7, 19),
        't0': (179695, .4, 1.1, 0), 't2': (179698, 1.15, 1.7, 2), 't4': (179698, 1.68, 2.2, 4), 't5': (179698, 2.2, 2.75, 5), 't7': (179698, 2.76, 3.3, 7), 't9': (179698, 3.3, 3.9, 9), 't11': (179698, 3.88, 4.45, 11), 't12': (179696, .55, 1.3, 12)}
src = {}; info = {}
for n, (f, a, b, k) in CUTS.items():
    if f not in src: src[f] = librosa.load(f'{D}/s{f}.wav', sr=SR)[0]
    x = src[f][int(a * SR):int(b * SR)]; f0, v, _ = librosa.pyin(x, fmin=250, fmax=1500, sr=SR, frame_length=2048, hop_length=256); e = librosa.feature.rms(y=x, frame_length=1024, hop_length=256)[0]
    ok = ~np.isnan(f0[:len(e)]) & (e > e.max() * .4); m = float(np.median(f0[:len(e)][ok])); p = float(e.max()); g = .1 / float(np.sqrt((e[ok] ** 2).mean()))
    info[n] = {'hz': round(m, 2), 'step': k, 'start': round(float(np.argmax(e > p * .5)) * 256 / SR, 4)}
    sf.write(f'{OUT}/{n}.flac', x * g, SR, subtype='PCM_16'); print(n, info[n], round(float(np.abs(x * g).max()), 2), 'wobble %.2f' % (12 * np.log2(np.percentile(f0[:len(e)][ok], 95) / np.percentile(f0[:len(e)][ok], 5))))
json.dump(info, open(f'{OUT}/notes.json', 'w'), indent=1)
