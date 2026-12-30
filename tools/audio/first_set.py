"""Conch, temple bells and a first try at rakshasa voices: python3 tools/audio/first_set.py <out folder> [names]. See instruments.py."""
import sys, os
from instruments import *
OUT = sys.argv[1] if len(sys.argv) > 1 else "."; os.makedirs(OUT, exist_ok=True)
J = lambda x=.006: rng.normal(0, x)
def drone(m, end, gap=3.6, step=.9, base=SA, gain=1):
    c = 0.0
    while c < end - .01:
        for i, (q, p) in enumerate([(.75, .35), (1, .6), (1.002, .42), (.5, .5)]): m.add('tanpura', tanpura(base * q), c + i * step, gain, p)
        c += gap

def conch():
    m = Mix(13); drone(m, 7)
    for at, d, v in ((.4, 5.6, 1.0),):
        m.add('conch', horn(SA * 2, d, v, .55, .8, .11, fall=.05), at)
        m.add('far', horn(SA * 1.5, d - 1.2, .55, .7, .9, .1, fall=.04), at + 1.6, 1, .8)
    return finish(m.render({'conch': (-14, .8), 'far': (-28, 1.6), 'tanpura': (-33, .5)}), f'{OUT}/conch.wav', fade=3)
def bells():
    m = Mix(17); drone(m, 11)
    for at, v in ((.2, 1), (4.7, .8), (9.2, .9)): m.add('bell', bell(SA * 2, 8.5, v), at, 1, .48)
    for i in range(9): m.add('hand', manjira(.35 + .5 * np.sin(np.pi * i / 9)), 2.6 + .46 * i + J(.012), 1, .7)
    for i in range(5): m.add('hand', manjira(.5 - .08 * i), 11.4 + .52 * i + J(.012), 1, .28)
    return finish(m.render({'bell': (-20, .55), 'hand': (-36, .9), 'tanpura': (-34, .5)}), f'{OUT}/bells.wav', fade=4)
def rakshasas():
    """A small one notices you, a big one attacks, a boss roars."""
    m = Mix(17.5); far = Mix(17.5)
    # small: indrawn hiss, clicking throat, then a snarl
    m.add('small', creature(.55, [(0, 210), (.55, 260)], [(0, (500, 1900, 3200)), (.55, (380, 2300, 3400))], [(0, 0), (.35, .5), (.55, 0)], .3, 45, 3.0, .85, 1.5, .1), .3, .6)
    m.add('small', rattle(.7, 14, 34, .5, 1300), .75, 1.2)
    m.add('small', creature(.8, [(0, 150), (.12, 290), (.5, 210), (.8, 120)], [(0, (350, 1400, 2700)), (.15, (800, 1700, 2900)), (.8, (420, 1200, 2600))], [(0, 0), (.06, 1), (.45, .8), (.8, 0)], .75, 38, .9, .85, 4, .5), 1.4)
    # big: wet growl that opens into a bellow
    m.add('big', creature(2.9, [(0, 58), (.9, 66), (1.15, 118), (1.9, 105), (2.9, 52)], [(0, (300, 750, 2000)), (.9, (330, 800, 2100)), (1.2, (760, 1250, 2500)), (2.0, (680, 1100, 2400)), (2.9, (320, 700, 2000))],
          [(0, 0), (.25, .35), (.9, .45), (1.15, 1), (2, .9), (2.9, 0)], .7, 26, .7, 1.35, 5, .7), 4.2)
    # boss: two throats an uneasy step apart, a deep one under them, and the ground answering
    pit = [(0, 38), (1, 44), (1.5, 82), (3.2, 74), (4.6, 36)]; mo = [(0, (260, 620, 1900)), (1, (300, 700, 1900)), (1.6, (720, 1050, 2300)), (3.3, (600, 950, 2200)), (4.6, (260, 600, 1800))]; lo = [(0, 0), (.4, .4), (1, .5), (1.55, 1), (3.2, .9), (4.6, 0)]
    for k, sz, pan, g in ((1, 1.7, .4, 1), (1.06, 1.55, .6, .8), (2.12, 1.3, .5, .35)):
        m.add('boss', creature(4.7, [(a, p * k) for a, p in pit], mo, lo, .75, 21, .7, sz, 6, .8), 9 + .03 * k, g, pan)
    m.add('boss', nagada(1.1, 1.5, 3), 10.45, 3); m.add('boss', rattle(1.6, 9, 4, .5, 420), 12.6, 1.5)
    return finish(m.render({'small': (-19, .12), 'big': (-16, .25), 'boss': (-14.5, .5)}), f'{OUT}/rakshasas.wav', fade=2, drive=1.6)
ALL = dict(conch=conch, bells=bells, rakshasas=rakshasas)
if __name__ == '__main__':
    for k in sys.argv[2:] or ALL: ALL[k](); print(k, 'done')
