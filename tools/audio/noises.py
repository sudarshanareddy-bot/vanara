"""Voices of the rakshasas and the conch, written straight into the game: python3 tools/audio/noises.py slice/assets/audio.
Small ones hiss, click and snarl; big ones bellow. The game plays them lower for bosses. '_b', '_c' = other takes of the same."""
import sys
from first_set import *
D = sys.argv[1]
def put(n, parts, sec, wet=.1, peak=.85):
    x = np.zeros(int(SR * sec))
    for at, y, g in parts: i = int(at * SR); y = y[:len(x) - i]; x[i:i + len(y)] += g * y / np.abs(y).max()
    ir = room_ir()[0][:SR]; w = np.convolve(x, [1]) if wet == 0 else np.fft.irfft(np.fft.rfft(x, 2 ** 18) * np.fft.rfft(ir, 2 ** 18))[:len(x)]
    x = high(x + wet * w, 45) * np.clip((sec - T(sec)[:len(x)]) / .08, 0, 1); x = np.tanh(1.4 * x / np.abs(x).max()); x *= peak / np.abs(x).max()
    wavfile.write(f'{D}/{n}.wav', 22050, (sosfilt(butter(6, 10000, fs=SR, output='sos'), x)[::2] * 32767).clip(-32767, 32767).astype(np.int16)); print(n, sec)
hiss = lambda d, k=1: creature(d, [(0, 200 * k), (d, 250 * k)], [(0, (500, 1900, 3200)), (d, (380, 2300, 3400))], [(0, 0), (d * .6, .5), (d, 0)], .3, 45, 3.0, .85, 1.5, .1)
snarl = lambda d, p, sz=.9: creature(d, [(0, .6 * p), (.1, 1.25 * p), (d * .6, .9 * p), (d, .5 * p)], [(0, (350, 1400, 2700)), (.12, (820, 1650, 2900)), (d, (420, 1200, 2600))], [(0, 0), (.05, 1), (d * .55, .8), (d, 0)], .75, 36, .9, sz, 4, .5)
def bellow(d, p, sz): return creature(d, [(0, .55 * p), (.25, 1.1 * p), (d * .6, p), (d, .45 * p)], [(0, (300, 750, 2000)), (.28, (760, 1250, 2500)), (d * .65, (660, 1100, 2400)), (d, (320, 700, 2000))], [(0, 0), (.12, .5), (.28, 1), (d * .6, .85), (d, 0)], .7, 25, .7, sz, 5, .7)
put('notice', [(0, hiss(.35), 1), (.22, rattle(.4, 12, 30, 1, 1300), .6)], .65)
put('notice_b', [(0, rattle(.5, 26, 9, 1, 1000), .8), (.1, hiss(.45, 1.2), .7)], .65)
put('spotted', [(0, snarl(.5, 240), 1), (0, rattle(.2, 30, 40, 1, 1500), .35)], .6)
put('spotted_b', [(0, snarl(.22, 280), .8), (.2, snarl(.42, 230), 1)], .7)
put('growl0', [(0, snarl(.75, 150, 1.05), 1)], .85); put('growl0_b', [(0, snarl(.6, 175, 1.0), 1), (.4, rattle(.35, 30, 12, 1, 800), .4)], .85); put('growl0_c', [(0, snarl(.9, 130, 1.1), 1)], .95)
put('growl1', [(0, snarl(.5, 200, .95), 1)], .6); put('growl1_b', [(0, hiss(.2), .5), (.12, snarl(.45, 220, .9), 1)], .65)
put('roar', [(0, bellow(1.7, 112, 1.35), 1), (.05, bellow(1.6, 119, 1.5), .5)], 1.9, .25); put('roar_b', [(0, bellow(1.4, 126, 1.3), 1), (.5, bellow(1.2, 98, 1.5), .6)], 1.9, .25)
fall = lambda d, p: creature(d, [(0, p), (.12, 1.2 * p), (d, .35 * p)], [(0, (700, 1500, 2700)), (d * .5, (560, 1100, 2400)), (d, (300, 800, 2100))], [(0, 0), (.04, 1), (d * .4, .6), (d, 0)], .6, 30, 1.0, 1.0, 3, .5)
put('death', [(0, fall(.95, 190), 1), (.6, rattle(.6, 22, 5, 1, 700), .45)], 1.3, .15); put('death_b', [(0, fall(.7, 230), 1), (.45, hiss(.6, .7), .4)], 1.2, .15)
put('conch', [(0, horn(SA * 2, 2.6, 1, .2, .5, .11, fall=.04), 1)], 4.2, .7, .8)
