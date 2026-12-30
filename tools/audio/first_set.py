"""First listening set: python3 tools/audio/first_set.py <out folder> [names]. See instruments.py."""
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
def flute():
    """Rest: one breath of Raga Bhupali over the drone, voices humming with closed mouths."""
    m = Mix(26); drone(m, 20)
    p = [(2, 1.9, 7, .75, 0), (3.9, .5, 9, .8, .2), (4.4, 2.6, 12, 1, .28), (7.6, .45, 9, .7, 0), (8.05, .4, 7, .7, .12), (8.45, 2.5, 4, .8, .3),
         (11.8, .5, 2, .65, 0), (12.3, .5, 4, .75, .12), (12.8, 1.5, 7, .85, .2), (14.3, .4, 4, .7, .12), (14.7, 1.0, 2, .7, .2), (15.7, 4.2, 0, .75, .35)]
    m.add('flute', bansuri(p, 21), 0, 1, .45)
    m.add('hum', voices(SA, 9, 'm', 6, 2.5, 3), 1); m.add('hum', voices(SA, 11, 'm', 6, 2.5, 4), 11.5); m.add('hum', voices(SA * 1.5, 9, 'm', 3, 3, 4), 12.5, .5)
    return finish(m.render({'flute': (-20, .6), 'hum': (-29, .7), 'tanpura': (-27, .4)}), f'{OUT}/flute.wav', fade=4)

def jungle():
    """Jungle at peace: Raga Bhupali, slow eight-beat, 16 bars at 60. Loops without a seam."""
    b = 1.0; m = Mix(64, True); drone(m, 64, 4, 1)
    ch = [(0, 7, 16), (0, 7, 16), (-3, 4, 12), (-5, 2, 14), (0, 7, 16), (-3, 4, 12), (-5, 2, 14), (0, 7, 12)]
    for i, c in enumerate(ch):
        for s, g in zip(c, (1, .7, .4)): m.add('pad', bowed(hz(s), 9.2, 2.2, 2.6, 1, 4, .55), i * 8 - .6, g)
        m.add('low', bowed(hz(c[0], SA / 2), 8.8, 1.5, 2, 1, 2, .4), i * 8 - .3)
    ar = [[0, 7, 12, 16, 19, 16, 12, 7], [0, 7, 14, 16, 24, 19, 16, 12]]; arD = [[-3, 4, 9, 12, 16, 12, 9, 4]] * 2; arP = [[-5, 2, 7, 14, 19, 14, 7, 2], [-5, 2, 7, 12, 14, 19, 14, 7]]
    for bar in range(16):
        c = ch[bar // 2][0]; pt = (ar if c == 0 else arD if c == -3 else arP)[bar % 2]
        for k, s in enumerate(pt):
            if bar in (0, 15) and k % 2: continue
            m.add('santoor', santoor(hz(s, SA * 2), (.75 if k == 0 else .42 + .2 * rng.random()) * (.7 if bar < 2 or bar > 14 else 1)), bar * 4 + k * .5 + J(.012), 1, .3 + .4 * k / 7)
        if bar >= 4 and bar < 15:
            for at, f, v in ((0, ge, .8), (0, na, .5), (.5, na, .35), (1, lambda v: na(v, True), .5), (1.5, ka, .3), (2, na, .55), (2.5, ka, .25), (2.75, ge, .35), (3, lambda v: na(v, True), .45), (3.5, ge, .55)):
                if bar % 4 == 3 and at == 3.5: m.add('tabla', na(.4), bar * 4 + 3.25, 1, .56)
                m.add('tabla', f(v * rng.uniform(.8, 1.1)), bar * 4 + at + J(), 1, .42 if f is ge else .57)
            m.add('ting', manjira(.4), bar * 4 + J(), 1, .7); m.add('ting', manjira(.25, closed=True), bar * 4 + 2 + J(), 1, .7)
    p = [(8, 2.3, 4, .8, 0), (10.3, .4, 2, .7, .12), (10.7, 1.6, 0, .75, .2), (12.6, .4, 0, .6, 0), (13, .4, 2, .65, .1), (13.4, 2.8, -3, .8, .3),
         (17, .5, 0, .65, 0), (17.5, .5, 2, .7, .1), (18, 1.5, 4, .85, .15), (19.5, .5, 7, .9, .15), (20, 2.7, 4, .85, .25), (23.4, .4, 2, .65, 0), (23.8, .3, 4, .7, .1), (24.1, .4, 2, .7, .1), (24.5, 2.8, 2, .7, .1), (27.6, .4, 0, .6, .15), (28, 2.6, -5, .75, .35),
         (32, 1.4, 7, .85, 0), (33.4, .5, 9, .9, .14), (33.9, 3.3, 12, 1, .25), (37.6, .5, 14, .95, 0), (38.1, .5, 16, 1, .12), (38.6, 1.3, 14, .95, .18), (39.9, 2.2, 12, .9, .2),
         (42.5, .5, 12, .85, 0), (43, .5, 9, .85, .12), (43.5, .5, 7, .8, .12), (44, 2.6, 4, .85, .25), (47, .5, 4, .75, 0), (47.5, .5, 7, .8, .12), (48, 1.5, 9, .9, .16), (49.5, .5, 7, .8, .12), (50, .5, 4, .8, .12), (50.5, 2.6, 2, .8, .25),
         (54, .5, -5, .6, 0), (54.5, .5, -3, .65, .12), (55, .5, 0, .7, .12), (55.5, .5, 2, .75, .12), (56, 1.2, 4, .8, .2), (57.2, .6, 2, .7, .15), (57.8, 3.8, 0, .75, .3)]
    m.add('flute', bansuri(p, 63), J(), 1, .46)
    for i, (s, v) in enumerate(((0, 'o'), (-3, 'o'), (-5, 'u'), (0, 'm'))):
        for q in (s, s + 7 if s != -3 else 4): m.add('voices', voices(hz(q), 9.4, v, 6, 2.6, 2.8), 32 + i * 8 - .7)
    return finish(m.render({'tanpura': (-31, .35), 'pad': (-33, .7), 'low': (-32, .3), 'santoor': (-26, .5), 'tabla': (-27, .22), 'ting': (-40, .8), 'flute': (-22, .5), 'voices': (-32, .9)}), f'{OUT}/jungle.wav', loop=True)

def fight():
    """Battle: 132 beats a minute, accents 3+3+2, mode of Raga Adana (the brave one). Ends on a tihai, the same phrase
    three times so that the last blow is the first beat of the loop."""
    b = 60 / 132; q = b / 4; bars = 32; m = Mix(bars * 4 * b, True); at = lambda bar, st=0: (bar * 16 + st) * q
    root = [0, 0, -4, -2, 0, 0, -4, -2, 0, 0, -4, -4, -2, -2, 0, 0, 0, 0, 0, 0, 3, 3, -2, -2, 0, -4, -2, 0, 0, -4, -2, 0]
    fifth = {0: 7, -4: 3, -2: 5, 3: 10}
    for bar in range(bars):
        sec = bar // 8; r = root[bar]; last = bar >= 30
        for st in range(0, 16, 1):
            acc = st in (0, 3, 6, 8, 11, 14)
            if last: continue
            if sec != 2 or bar >= 20:
                if st % 2 == 0 or acc:
                    s = r + (12 if st in (6, 14) else fifth[r] if st in (4, 12) else 0); m.add('ostinato', bowed(hz(s, SA / 2), .24 if acc else .17, .012, .08, 1 if acc else .5, 4, 1.25), at(bar, st) + J(.004))
            if acc and sec != 2: m.add('dhol', dhol(.95 if st in (0, 8) else .7), at(bar, st) + J(), 1, .4)
            if not acc or sec == 2: m.add('tili', tili((.75 if st % 4 == 2 else .4) * rng.uniform(.8, 1.1)), at(bar, st) + J(.004), 1, .66)
        if not last:
            for st, v in ((0, 1), (6, .7), (10, .6)) if sec != 2 else ((0, .8),): m.add('nagada', nagada(v, n=5 if sec == 3 else 4), at(bar, st))
            if bar % 4 == 3:
                for i, st in enumerate((12, 13, 14, 15)): m.add('nagada', nagada(.5 + .13 * i, .8, 3), at(bar, st))
            if sec in (1, 3): 
                for st in (4, 12): m.add('bronze', manjira(.7, 1240, 1.2, True), at(bar, st) + J(), 1, .3)
        if bar % 8 == 0: m.add('bronze', bell(SA, 6, 1.1), at(bar), 1.2, .5)
    for rep in range(3):   # tihai
        for st, v in ((0, 1), (2, .7), (3, .7), (4, .9), (6, .8), (8, 1)):
            x = 30 * 16 + rep * 12 + st - 0
            if x >= bars * 16: break
            m.add('nagada', nagada(v, n=5), x * q); m.add('dhol', dhol(v), x * q + J(), 1, .4)
            m.add('ostinato', bowed(hz([0, 3, 5, 7, 5, 0][(0, 2, 3, 4, 6, 8).index(st)], SA / 2), .26, .01, .08, 1, 4, 1.3), x * q); m.add('ostinato', bowed(hz([0, 3, 5, 7, 5, 0][(0, 2, 3, 4, 6, 8).index(st)]), .26, .01, .08, .7, 4, 1.3), x * q)
    for i in range(0, 32):   # voices hold the ground
        if i % 2 == 0 and i < 30:
            r = root[i]; v = 'm' if i < 8 else 'o' if i < 24 else 'a'
            two = root[i + 1] == r; L = (2 if two else 1) * 4 * b
            for k, rr in enumerate([r] if two else [r, root[i + 1]]):
                for s, g in ((rr - 12, .9), (rr, 1), (rr + fifth[rr], .6 if i >= 8 else .2)): m.add('voices', voices(hz(s), L + .5, v, 5, .25, .5, g), at(i) + k * L - .08)
    def tune(rows, bus, up=0, inst='horn'):
        for bar, st, n, s, v in rows:
            d = n * q
            if inst == 'horn':
                for det, pan in ((-.05, .3), (.05, .7)): m.add(bus, horn(hz(s + det + up), d, v, .07, .14, .05), at(bar, st) + J(.008), 1, pan)
            else: m.add(bus, bowed(hz(s + up), d + .06, .05, .12, v, 5, 1.1), at(bar, st) - .02)
    A = [(8, 0, 12, 0, .8), (8, 12, 4, 2, .7), (9, 0, 14, 3, .9), (10, 0, 6, 3, .8), (10, 6, 6, 2, .75), (10, 12, 4, 0, .7), (11, 0, 14, -4, .8),
         (12, 0, 12, -2, .8), (12, 12, 4, 0, .75), (13, 0, 8, 2, .9), (13, 8, 6, 5, .9), (14, 0, 6, 3, .9), (14, 6, 6, 2, .8), (14, 12, 4, 3, .8), (15, 0, 14, 0, .9)]
    B = [(24, 0, 12, 7, 1), (24, 12, 4, 8, .9), (25, 0, 6, 8, 1), (25, 6, 6, 7, .9), (25, 12, 4, 5, .85), (26, 0, 8, 5, .95), (26, 8, 8, 10, 1), (27, 0, 14, 7, 1),
         (28, 0, 6, 12, 1), (28, 6, 6, 10, .95), (28, 12, 4, 8, .9), (29, 0, 6, 8, 1), (29, 6, 6, 7, .9), (29, 12, 4, 3, .9)]
    tune(A, 'horns'); tune(B, 'horns'); tune(A, 'tune', 12, 'b'); tune(B, 'tune', 12, 'b')
    riff = [(0, 0), (3, 0), (4, 3), (6, 2), (8, 0), (10, -2), (11, 0), (12, 3), (14, 5)]; riff2 = [(0, 7), (2, 8), (3, 7), (4, 5), (6, 3), (8, 5), (10, 3), (11, 2), (12, 3), (14, 0)]
    for bar in range(16, 24):
        for st, s in (riff if bar % 2 == 0 else riff2):
            m.add('veena', veena(hz(s + (3 if bar in (20, 21) else -2 if bar in (22, 23) else 0)), .9 if st in (0, 8) else .7, 1.1, -2 if st in (0, 12) else 0), at(bar, st) + J(.004), 1, .42)
    for st in range(0, 32): m.add('tili', tili(.25 + .6 * st / 32), at(22, st) + J(.003), 1, .6)
    return finish(m.render({'nagada': (-17, .24), 'dhol': (-20, .15), 'tili': (-23, .2), 'ostinato': (-19, .18), 'voices': (-26, .6), 'horns': (-20, .5), 'tune': (-21, .4), 'veena': (-19, .22), 'bronze': (-30, .5)}), f'{OUT}/fight.wav', loop=True, drive=1.9, peak=.9)

def guitar_theme():
    """Angada's theme. Said once alone on the guitar, then again with friends: flute, strings and hands on a drum."""
    b = 60 / 76; m = Mix(33 * 4 * b / 2 + 5)
    tune = [(0, 1, 7, 0), (1, .5, 9, 0), (1.5, 2.5, 12, -2), (4, 1, 10, 0), (5, .5, 9, 0), (5.5, 2.5, 7, 0), (8, 1, 5, 0), (9, .5, 4, 0), (9.5, .5, 5, 0), (10, 2, 7, -2), (12, 4, 2, 2),
            (16, 1, 7, 0), (17, .5, 9, 0), (17.5, 1.5, 12, -2), (19, 1, 14, 0), (20, 2, 16, -2), (22, 1, 14, 0), (23, 1, 12, 0), (24, 1, 10, 0), (25, .5, 9, 0), (25.5, .5, 7, 0), (26, 1, 5, 0), (27, .5, 4, 0), (27.5, .5, 2, 0), (28, 4, 0, 0)]
    chord = [(-12, 0, 4, 7), (-12, 0, 4, 7), (-7, 0, 5, 9), (-14, -2, 2, 5), (-12, 0, 4, 7), (-8, 0, 4, 7), (-14, -2, 2, 5), (-12, 0, 4, 7)]
    for rep in range(2):
        o = .3 + rep * 32 * b
        for st, d, s, sl in tune:
            f = hz(s, SA * 2); m.add('lead', guitar(f, .85 if d >= 1.5 else .7, max(1.2, d * b + .5), sl, 0, .4), o + st * b + J(.008), 1, .5)
            if d >= 2.5: m.add('lead', guitar(f / 2, .4, d * b + .5), o + st * b + .012, .5, .5)
        for bar, c in enumerate(chord):
            for st, i, v in ((0, 0, .8), (.5, 1, .4), (1, 2, .42), (1.5, 3, .45), (2, 1, .5), (2.5, 2, .4), (3, 3, .45), (3.5, 2, .35)):
                if rep == 1 and bar == 7 and st > 0: continue
                m.add('pick', guitar(hz(c[i]), v, 2.4), o + (bar * 4 + st) * b + J(.01), 1, .38 + .08 * i)
            if rep:
                for s, g in zip(c, (1, .8, .6, .5)): m.add('pad', bowed(hz(s), 4 * b + .9, .7, .9, g, 4, .7), o + bar * 4 * b - .2)
                if bar < 7:
                    for st, f, v in ((0, ge, .8), (1, na, .4), (1.5, ge, .4), (2, na, .5), (2.75, ka, .3), (3, na, .45), (3.5, ge, .5)): m.add('drum', f(v), o + (bar * 4 + st) * b + J(), 1, .45)
    fl = [(20, 2, 16, .8, 0), (22, 1, 14, .75, .15), (23, 1, 12, .75, .15), (24, 2, 14, .8, .2), (26, 2, 10, .7, .2), (28, 4, 12, .7, .3)]
    m.add('flute', bansuri([(x * b, d * b, s, v, g) for x, d, s, v, g in fl], 34 * b), .3 + 32 * b, 1, .7)
    return finish(m.render({'lead': (-19, .28), 'pick': (-25, .25), 'pad': (-31, .5), 'drum': (-29, .2), 'flute': (-29, .8)}), f'{OUT}/guitar.wav', fade=3)

def foot():
    """Nobody can lift Angada's foot. 80 beats a minute, heavy and slow. Every four bars one more rakshasa has failed and
    one more layer comes in; the last four carry Angada's theme in full, in its dark mode. Then nothing but the drone."""
    b = 60 / 80; o = 1.0; m = Mix(20 * 4 * b + 9); drone(m, 20 * 4 * b + 5); at = lambda bar, bt=0: o + (bar * 4 + bt) * b
    root = [0, 0, -4, -2] * 5; tri = {0: (0, 3, 7), -4: (-4, 0, 3), -2: (-2, 2, 5)}
    hook = [(0, 1.5, 0, 0), (1.5, .5, 0, 0), (2, .75, 3, 0), (2.75, .75, 2, 0), (3.5, .5, 0, 0), (4, 1.5, -2, 0), (5.5, .5, 0, 0), (6, 2, -5, 0)]
    for bar in range(20):
        ph = bar // 4; r = root[bar]
        up = (.55, .7, .8, .9, 1.05)[ph]; m.add('great', nagada(1.15, 1.35, 6), at(bar), up); m.add('sub', drum(hz(r, SA / 4) if r > -3 else hz(r + 12, SA / 4), 1, 2.6, .5, 1.5, 0, modes=((1, 1), (2, .25), (3, .08))), at(bar), up * .8)
        if ph >= 1:
            for st, v in ((1.5, .6), (2.75, .75)): m.add('great', nagada(v, 1.1, 4), at(bar, st), up)
            m.add('clap', dhol(1.1), at(bar, 2), 1, .45); m.add('clap', tili(1), at(bar, 2) + .008, 1, .6); m.add('bronze', manjira(.8, 1240, 1.6), at(bar, 2), 1, .35)
        if ph >= 2:
            for k in range(16):
                if ph >= 3 or k % 2 == 0: m.add('tili', tili((.8 if k % 4 == 2 else .4) * rng.uniform(.8, 1.1)), at(bar, k / 4) + J(.004), 1, .68)
            if bar % 2:
                for k in range(6): m.add('tili', tili(.4 + .1 * k), at(bar, 3 + k / 6), 1, .6)
            for s, g in zip((r - 12, r, r + 7 if r != -2 else 5, tri[r][1] + 12), (1, 1, .7, .5 if ph > 2 else .15)): m.add('voices', voices(hz(s), 4 * b + .7, 'o' if ph < 4 else 'a', 6, .35, .7, g), at(bar) - .1)
        if ph >= 3:
            for k in range(8): m.add('strings', bowed(hz(tri[r][(0, 1, 2, 1, 0, 1, 2, 1)[k]]), .34, .02, .1, 1 if k % 4 == 0 else .7, 5, 1.2), at(bar, k / 2) + J(.004))
            m.add('strings', bowed(hz(r, SA / 2), 4 * b, .05, .3, .8, 4, 1), at(bar))
        if ph < 3 and bar % 2 == 0:
            for st, d, s, sl in hook:
                for k, g in ((SA, 1), (SA / 2, .55)): m.add('hook', guitar(hz(s, k), g * (.9 if st in (0, 4) else .7), d * b + .5, sl, 0, .4, .9975), at(bar, st) + J(), 1, .5 if k == SA else .4)
    theme = [(0, 1, 7, 0), (1, .5, 10, 0), (1.5, 2.5, 12, -2), (4, 1, 10, 0), (5, .5, 8, 0), (5.5, 2.5, 7, 0), (8, 1, 5, 0), (9, .5, 3, 0), (9.5, .5, 5, 0), (10, 2, 7, -2), (12, 3.5, 2, 3),
             (16, 1, 7, 0), (17, .5, 10, 0), (17.5, 1.5, 12, -2), (19, 1, 14, 0), (20, 2, 15, -1), (22, 1, 14, 0), (23, 1, 12, 0), (24, 1, 10, 0), (25, .5, 8, 0), (25.5, .5, 7, 0), (26, 1, 5, 0), (27, .5, 3, 0), (27.5, .5, 2, 0), (28, 4, 0, 0)]
    for st, d, s, sl in theme:
        for k, g, p in ((SA * 2, 1, .55), (SA, .7, .4)): m.add('theme', guitar(hz(s, k), g * .95, max(1.1, d * b + .5), sl, 0, .4, .9975), at(12, st) + J(.005), 1, p)
        if d >= 1:
            for det, p in ((-.06, .25), (.06, .75)): m.add('horns', horn(hz(s + det), d * b, .8 if st < 16 else 1, .08, .16, .05), at(12, st), 1 if st >= 16 else .5, p)
    for k, st in enumerate((0, .5, 1, 1.75, 2.25, 2.75, 3.5)): m.add('great', nagada(1, 1, 5), at(19, st))
    m.add('great', nagada(1.3, 1.5, 8), at(20)); m.add('theme', guitar(SA, 1, 5, 0, 0, .4, .998), at(20))
    x = m.render({'tanpura': (-31, .4), 'great': (-16, .4), 'sub': (-20, .05), 'clap': (-23, .4), 'bronze': (-38, .7), 'tili': (-27, .2), 'voices': (-23, .7), 'strings': (-22, .3), 'hook': (-23, .3), 'theme': (-15.5, .35), 'horns': (-21, .5)})
    return finish(x, f'{OUT}/foot.wav', drive=1.7, fade=5)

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
ALL = dict(conch=conch, bells=bells, flute=flute, jungle=jungle, fight=fight, guitar=guitar_theme, foot=foot, rakshasas=rakshasas)
if __name__ == '__main__':
    import time
    for k in sys.argv[2:] or ALL: t0 = time.time(); ALL[k](); print(k, round(time.time() - t0), 's')
