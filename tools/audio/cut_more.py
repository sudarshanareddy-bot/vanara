"""Cuts the sitar, tanpura, djembe, conch and bell recordings into samples: python3 tools/audio/cut_more.py <folder with the freesound previews>
Kept so that anyone can see where every sample comes from (CREDITS.md names the people)."""
import sys, os, json, subprocess, numpy as np
SR = 44100; SRC = sys.argv[1]; D = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'samples')
def load(n):
    p = [f for f in os.listdir(SRC) if f.startswith(n + '_')][0]
    return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f'{SRC}/{p}', '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True, check=True, stdin=subprocess.DEVNULL).stdout, np.float32).astype(float)
def save(kind, name, x):
    os.makedirs(f'{D}/{kind}', exist_ok=True); x = x / np.abs(x).max() * .9
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '1', '-i', '-', '-sample_fmt', 's16', f'{D}/{kind}/{name}.flac'], input=x.astype(np.float32).tobytes(), check=True)
def cut(x, at, secs, before=.02, out=.05):
    """From just before the stroke; begins and ends in silence."""
    i = int((at - before) * SR); y = x[i:i + int((secs + before) * SR)].copy(); a = int(.004 * SR); y[:a] *= np.linspace(0, 1, a); b = int(out * SR); y[-b:] *= np.linspace(1, 0, b); return y
def start(x, near):
    """Where the stroke near `near` really begins: a tenth of its strongest moment."""
    i = int((near - .06) * SR); y = np.convolve(np.abs(x[i:i + int(.3 * SR)]), np.ones(60) / 60, 'same'); return near - .06 + np.argmax(y > y.max() * .15) / SR
def hz(y, lo, hi):
    X = np.abs(np.fft.rfft(y * np.hanning(len(y)), 2 ** 20)); q = np.fft.rfftfreq(2 ** 20, 1 / SR); k = (q > lo) & (q < hi); return float(q[k][X[k].argmax()])
info = {}
x = load('42268')
for k, t in enumerate([1.57, 6.66, 11.46, 15.36, 24.86, 29.38, 33.79, 38.41]):
    s = start(x, t); y = cut(x, s, 2.5 if k == 1 else 3.9, out=.5); save('sitar', f'd{k}', y); info[f'sitar/d{k}'] = hz(y[int(.4 * SR):int(1.9 * SR)], 280, 305)
x = load('153262'); a, n, f = 1.5, 40.0, 4.0 # a bed that goes round: its end is laid over its beginning
y = x[int(a * SR):int((a + n + f) * SR)].copy(); m = int(n * SR); g = int(f * SR); w = np.linspace(0, np.pi / 2, g); z = y[:m].copy(); z[:g] = y[:g] * np.sin(w) + y[m:m + g] * np.cos(w); save('tanpura', 'bed', z); info['tanpura/bed'] = hz(y, 132, 146)
x = load('651232')
for kind, ts in dict(bass=[2.859, 3.357, 3.896, 31.319, 34.107], bump=[27.168, 28.131, 29.493, 30.571], tone=[.673, 6.575, 17.021, 17.525], slap=[6.086, 13.544, 20.039, 28.909], ring=[.160, 1.711, 2.205, 14.632, 16.507], tip=[7.548, 15.689, 24.395, 33.519]).items():
    for k, t in enumerate(ts): save('djembe', f'{kind}{k}', cut(x, start(x, t), .47 if kind in ('bass', 'bump') else .4, before=.004))
json.dump(info, open(f'{D}/more.json', 'w'), indent=1); print(info)
x = load('466652'); s = start(x, .584); y = cut(x, s, 4.2, before=.004, out=3.0) # strikes of a temple's bell, people far behind it
X = np.fft.rfft(y); q = np.fft.rfftfreq(len(y), 1 / SR); save('bell', 'strike', np.fft.irfft(X * np.clip((q - 300) / 200, 0, 1), len(y))); info['bell/strike'] = hz(y[int(.1 * SR):int(2 * SR)], 900, 1100)
x = load('78974'); y = cut(x, .3, 5.9, before=.0, out=.35); y[:int(.25 * SR)] *= np.linspace(0, 1, int(.25 * SR)); save('conch', 'blow', y)
json.dump(info, open(f'{D}/more.json', 'w'), indent=1)
