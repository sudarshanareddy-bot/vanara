"""Fight music from recorded tabla strokes alone, small and tuned down like great drums: python3 tools/audio/drums.py <out folder>"""
import sys, numpy as np
from scipy.signal import fftconvolve
from scipy.io import wavfile
from instruments import SR, high, low, room_ir
from notation import read
from tabla import perform, TUNE
OUT = sys.argv[1] if len(sys.argv) > 1 else '.'
def part(speed, lines, size=1.0, loud=1.0, wet=.12, bass=1.0, beats=None, tail=3.0, loop=True, dark=0):
    r = read(f'instrument: tabla\nspeed: {speed}\n' + lines); n = r['seconds']; x = perform(r['events'], n + tail, TUNE * size, bass)
    if dark: x = np.stack([low(c, dark, 1) for c in x])
    ir = room_ir(); x = np.stack([x[c] + wet * fftconvolve(x[c], ir[c])[:x.shape[1]] for c in (0, 1)]); x = high(x, 34) * loud; m = int(round(n * SR))
    if loop: y = x[:, :m].copy(); t = x[:, m:]; y[:, :t.shape[1]] += t[:, :m]; return y
    return x * np.clip((n + tail - np.arange(x.shape[1]) / SR) / 1.5, 0, 1)
def save(group, whole=None):
    k = .8 / max(np.abs(sum(group.values())).max(), 1e-9)
    for n, x in group.items(): x = np.tanh(x * k * 1.3) / 1.3 * 1.1; wavfile.write(f'{OUT}/{n}.wav', SR, (x.T * 32767).clip(-32767, 32767).astype(np.int16)); print(n, round(x.shape[1] / SR, 2), 's')
    if whole: wavfile.write(f'{OUT}/{whole}.wav', SR, ((np.tanh(sum(group.values()) * k)).T * 32767 * .95).astype(np.int16))
A = 'Dha!TeTeDha! TeTeGeTe Na!TeDha!Te Dhin!TeTaKe '; B = 'DhaTeTeDha TeTeDhaTe TeDhaGeNa TunNaKeTe '; C = 'Dha!-TiRaKiTaDha- TiRaKiTaGe-TiRa KiTaDha-TiRaKiTa Dhin-NaGeTiRaKiTa '
D = 'Ta!TeTeTa! TeTeKeTe Na!TeTa!Te Tin!TeTaKe '; T = 'Dha!TeTeDha! TeTeGeNa Dha!--Dha! TeTeGeNa '
def battle():
    top = part(144, '\n'.join([A + A + B + A, A + D + B + C, A + A + B + C, B + D + C + T]))
    low_ = part(144, '\n'.join(['Ge!--Ge --Ge- Ge!--- Tun--- Ge!--Ge --Ge- Ge!-Ge- Tun-GeGe ' * 2] * 4), .56, .8, .22, 1.25)
    boss = part(144, '\n'.join(['Dha!--Ge Ge-Dha!- --Ge- Dhin!-GeGe Dha!--Ge Ge-Dha!- Ge-Ge- Dha!GeGeGe ' * 2] * 4), .47, 1.0, .3, 1.3) + part(144, '\n'.join(['TeTeTeTe TeTeTeTe TeTeTeTe TiRaKiTaTiRaKiTa ' * 4] * 4), 1.25, .35, .15)
    save({'battle_fight': top + low_, 'battle_boss': boss}, 'battle')
def foot():
    s = 96
    a = part(s, '\n'.join(['Ge!--- ---- --Ge- ---- Ge!--- ---- Ge-Ge- ---- ' * 2] * 4), .47, 1.0, .35, 1.3)
    b = part(s, '\n'.join(['Dha--- --Ge- Na--- Dhin--- Dha--- --Ge- Na-Na- Tun--- ' * 2] * 4), .75, .75, .2)
    c = part(s, '\n'.join([B + B + D + B] * 4), 1, .75)
    d = part(s, '\n'.join([C + C + C + 'DhaTeTeTeDhaTeTeTe DhaTeTeDhaTeTeDhaTe TeTeDhaTeTeTeDhaTe Dhin!TeTaKeTiRaKiTa '] * 4), 1.12, .6) + part(s, '\n'.join(['Dha!-Ge- Ge-Dha!- Ge-Ge- Dha!-GeGe ' * 4] * 4), .5, .9, .3, 1.3)
    save({'foot_0': a, 'foot_1': b, 'foot_2': c, 'foot_3': d}, 'foot')
    e = '\n'.join(['Dha!TeTeDha! TeTeGeNa Dha!--- Dha!TeTeDha! TeTeGeNa Dha!--- Dha!TeTeDha! TeTeGeNa', 'Dha!']); x = part(120, e, 1, .9, .2, loop=False) + part(120, e.replace('TeTe', 'Ge-').replace('Na', '-'), .5, .9, .35, 1.3, loop=False); save({'foot_end': x})
def near(): save({'near': part(66, '\n'.join(['Ge--- ---- ---- --Ke- Ge--- ---- --Te- ---- Ge--- ---- ---- Ge-Ke- Ge--- ---- Te-Te- ---- '] * 2), .5, 1, .4, 1.2, dark=1800)})
if __name__ == '__main__': battle(); foot(); near()
