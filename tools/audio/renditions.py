"""Indian classical renditions of two tracks Reddy sent as models (both free to use, see CREDITS.md). Only their speed, shape
and, for the second, the outline of the tune were measured; no sound of theirs is in here.
python3 tools/audio/renditions.py <out folder> [drums war]"""
import sys
from ragas import *
def strokes(m, pat, at, q, v=1.0, size=1.15, n=5, bus='great', gain=1.0, choke=.35):
    """War drums from a picture: X hard, o softer, . rest."""
    for i, c in enumerate(pat):
        if c != '.': x = nagada(v * (1 if c == 'X' else .65), size if c == 'X' else size * .85, n); m.add(bus, x * np.exp(-T(1.7)[:x.shape[1]] / choke), at + i * q + J(.003), gain)
def conch_call(m, at, d, semi=0, g=1.0, pan=.5): m.add('conch', horn(hz(semi, SA * 2), d, .95, .16, .5, .1, fall=.04), at, g, pan)
def steps(rows, q): return line([(s, n, v) for s, n, v in rows], 0, q)

def drums():
    """After 'Echoes of Battle Drums': 140 beats a minute, a piece of drums alone, with two sudden emptinesses before the last charge.
    Same shape and the same main stroke pattern on our drums; the veena and flute in Raga Hindolam (0 3 5 8 10) are added."""
    q = 60 / 140 / 4; B = 16 * q; m = Mix(56 * B + 9); at = lambda b, s=0: .3 + b * B + s * q; drone(m, 56 * B + 5)
    main = ('X..X..o.o.X.X...', 'X..Xo...X.o.X.oo'); last = ('X...X...X...X.o.', 'Xo..X...XoooX.oo'); thin = 'X.....X.....o...'
    g1 = 'Dha ti ti Dha ti ti ge ti Dhin ti Dha ge Dhin ti ta ke'; g2 = 'Dha ti+ti ta Dha ge ti+ti ta ke Dhin ti+ti Dha ge Dhin ta+ta ti+ti ta+ke'
    low = ([(0, 3, 1), (0, 5, .8), (3, 2, .9), (5, 2, 0), (3, 4, .8)], [(0, 3, 1), (0, 5, .8), (-2, 2, .9), (-4, 2, 0), (0, 4, .8)])
    full = list(range(19)) + list(range(24, 33)) + [40] + list(range(48, 56))
    for b in full:
        up = min(1, .55 + .06 * b); end = b >= 48
        strokes(m, (last if end else main)[b % 2], at(b), q, up * 1.05, 1.2 if end else 1.1, 6 if end else 5)
        if b >= 2: bols(m, 'tabla', g2 if b % 2 or end else g1, at(b), q, up)
        if b >= 4:
            for i in range(16): m.add('tili', tili((.8 if i in (0, 3, 8, 10, 12) else .35) * rng.uniform(.8, 1.1)), at(b, i) + J(.003), up, .66)
        if b >= 8 and b not in (40, 55):
            r = steps(low[b % 2] if b % 4 != 3 else [(0, 2, 1), (3, 2, 0), (5, 2, .8), (8, 2, 0), (10, 2, .9), (8, 2, 0), (5, 2, .8), (3, 2, 0)], q)
            play(m, r, at(b), 1, SA, tail=.4, dark=.4); play(m, r, at(b) + .006, .75, SA / 2, tail=.4, dark=.8)
        if b % 4 == 3: strokes(m, '........ooooXXXX', at(b), q, .8, .8, 3)
        if b % 8 == 0: m.add('ting', bell(SA, 5, 1), at(b))
        for s in (0, 8): m.add('ting', manjira(.6, closed=True), at(b, s), .6, .7)
    for b in range(19, 24): strokes(m, thin, at(b), q, .75); bols(m, 'mrid', 'Tham - - nam - - Dhim - nam - tham - Chap - nam -', at(b), q, .8)
    blow(m, steps([(12, 12, .8), (15, 4, 0), (12, 16, 0), (10, 8, .8), (8, 8, 0), (5, 24, 0)], q), at(19), .9)
    strokes(m, 'oooooooooXoXXXXX', at(23), q, .8, .8, 4)
    blow(m, steps([(12, 6, .9), (15, 2, 0), (17, 16, 0), (15, 8, .9), (12, 24, 0), (None, 8, 0), (17, 6, .95), (20, 2, 0), (22, 8, 0), (20, 8, .9), (17, 4, 0), (15, 4, 0), (12, 32, .95)], q), at(25), 1)
    for b in list(range(33, 40)) + list(range(41, 47)): strokes(m, 'X...............', at(b), q, .95 if b < 40 else .7, 1.4, 6, choke=.9)
    conch_call(m, at(33, 4), 2.6); conch_call(m, at(35, 4), 3.0, -5, .7, .75)
    fr = [(0, 8, .9), (3, 4, .7), (5, 20, 0), (8, 4, .7), (5, 4, 0), (3, 8, 0), (0, 16, .8)]
    play(m, steps(fr, q), at(36), 1, SA / 2, dark=1, shake=1.3); play(m, steps(fr, q), at(36) + .01, .5, SA, dark=.6)
    blow(m, steps([(12, 6, .8), (10, 2, 0), (8, 12, 0), (5, 4, .75), (8, 4, 0), (10, 4, 0), (12, 28, 0)], q), at(41), .8)
    for i in range(32): m.add('great', nagada(.2 + .025 * i, .85, 3), at(46, i) + J(.004)); m.add('tili', tili(.2 + .025 * i), at(46, i), 1, .6)
    conch_call(m, at(46), 2.9)
    for b in (48, 52):
        for f, g in ((.5, 1), (1, 1), (1.5, .7)): m.add('voices', voices(SA * f, 4 * B, 'a', 6, .15, .6, g), at(b) - .05)
    blow(m, steps([(24, 12, 1), (22, 4, 0), (20, 16, 0), (22, 4, .95), (20, 4, 0), (17, 8, 0), (15, 16, .95), (17, 6, .95), (20, 2, 0), (24, 8, 0), (22, 4, .95), (20, 4, 0), (17, 4, 0), (15, 4, 0), (12, 16, 1)], q), at(48), 1.2)
    m.add('great', nagada(1.3, 1.5, 8), at(56), 1.4); conch_call(m, at(56), 4.2, 0, 1.1); play(m, [(0, 4, 0, 1)], at(56), 1.2, SA / 2, tail=3, dark=1); m.add('ting', bell(SA, 7, 1), at(56), 1.2); bols(m, 'tabla', 'Dha', at(56), 1, 1.2)
    return finish(m.render({'great': (-13, .25), 'tabla': (-17, .1), 'tili': (-25, .15), 'mrid': (-20, .15), 'veena': (-18.5, .2), 'flute': (-20, .45), 'conch': (-20, .8), 'voices': (-25, .6), 'ting': (-34, .5), 'tanpura': (-32, .4)}), f'{OUT}/drums.wav', drive=1.9, peak=.9, fade=5)

def war():
    """After 'War Epic': 110 beats a minute, a tune of four bars that comes back ever fuller over the ground Sa, Ga, Ma, Sa in accents
    of 6+6+4, a held breath of one bar before each new wave, then a slow walk away. Raga Kharaharapriya (0 2 3 5 7 9 10)."""
    q = 60 / 110 / 4; B = 16 * q; m = Mix(52 * B + 8); at = lambda b, s=0: .3 + b * B + s * q; drone(m, 52 * B + 3)
    t1 = [(7, 6, .85), (10, 2, .7), (7, 4, 0), (12, 4, .8), (10, 12, 0), (7, 2, .7), (10, 2, .7), (7, 2, .75), (12, 6, 0), (9, 4, .8), (12, 4, 0), (12, 4, .8), (15, 2, 0), (17, 2, 0), (14, 8, 0)]
    t2 = [(7, 4, 1), (15, 6, .95), (7, 4, .8), (12, 2, .8), (7, 2, .8), (12, 6, .9), (17, 8, 1), (7, 2, .8), (15, 12, 1), (14, 2, 0), (12, 2, .85), (15, 8, .95), (14, 6, 0)]
    t3 = [(7, 2, .9), (15, 8, 1), (7, 4, .8), (12, 2, .8), (7, 10, .9), (12, 6, .9), (9, 14, .95), (17, 2, .9), (15, 10, 1), (14, 6, 0)]
    form = [(0, t1, 1), (4, t1, 1), (9, t1, 2), (13, t1, 2), (17, t1, 3), (21, t1, 3), (26, t2, 4), (30, t3, 4), (34, t2, 5), (38, t3, 5), (43, t1, 1), (47, t1, 0)]
    runs = {4: ([0, 2, 3, 5], [7, 5, 3, 2]), 5: ([0, 2, 3, 5], [7, 9, 10, 12])}
    for b0, tune, k in form:
        g = (.8, .85, .95, 1, 1.05, 1.15)[k]
        play(m, steps(tune if k < 5 else tanam(tune, 4), q), at(b0), g, SA); 
        if k in (3, 4, 5): play(m, steps(tune, q), at(b0) + .01, .45, SA * 2, shake=.6)
        if k == 2 or k >= 4 or b0 == 47: blow(m, steps(tune, q), at(b0), {2: .7, 0: .7, 4: 1, 5: 1.2}[k], SA * 2 if k != 0 else SA * 2)
        for i, r in enumerate((0, 3, 5, 0)):
            b = b0 + i; strong = i in (0, 2) or k >= 2
            if k:   # the ground: low veena in 6+6+4
                gr = [(r, 6, .9), (r, 6, .75), (r if i < 3 else -2, 4, .75)] if k < 4 else [(r, 2, 1), (r, 2, .6), (r, 2, .6), (r, 2, .9), (r, 2, .6), (r, 2, .6), (r if i < 3 else -2, 2, .9), (r if i < 3 else -2, 2, .7)]
                play(m, steps(gr, q), at(b), .85, SA / 2, 'ground', dark=.7, tail=.5)
                if k >= 4: play(m, steps(gr, q), at(b) + .005, .5, SA, 'ground', tail=.4)
            if strong and k: strokes(m, ('X..............', 'X.....X.....X...', 'X.....X...X.X.oo', 'X..o..X..oo.X.oo', 'X..X..X.o.X.X.oo', 'X..X..X.o.X.XoXo')[k], at(b), q, .7 + .08 * k, 1.25, 5 + (k > 3))
            if k == 0: strokes(m, 'X...............' if i % 2 == 0 else '.' * 16, at(b), q, .7, 1.4, choke=.9)
            if k in (2, 3): bols(m, 'mrid', ('Tham - nam nam - nam Dhim - nam tham - nam Chap - nam nam', 'Tham - nam dhim - nam Tham nam - nam tham nam Chap nam+nam tham nam')[i % 2], at(b), q, .75 + .1 * (k == 3))
            if k == 3: bols(m, 'tabla', 'Dha - ti ti dha ge Dhin - ta ti ke ti Dha - ti ti', at(b), q, .7)
            if k >= 4: bols(m, 'tabla', ('Dha ti+ti dha ge ti+ti ta Dha ti+ti dha ge Dhin ta Dha ti+ti ta+ke ti+ti', 'Dha ti+ti ta+ke dha ti+ti ge Dhin ti+ti dha ge ti+ti ta Dha+dha ti+ti dha+ge dhin+ta')[i % 2], at(b), q, 1 + .1 * (k == 5))
            if k >= 4:
                for s in range(0, 16, 2): m.add('tili', tili(.8 if s in (0, 6, 12) else .4), at(b, s) + J(.003), 1, .66)
                for f, gg in ((hz(r - 12), 1), (hz(r), .9), (hz(r + 7 if r != 5 else 12), .7)): m.add('voices', voices(f, B + .35, 'o' if k == 4 else 'a', 5, .15, .4, gg), at(b) - .06, 1 if k == 5 else .75)
            if k >= 2: m.add('ting', manjira(.6, closed=k < 4), at(b), 1, .7)
        if k >= 2: strokes(m, '........oooXoXXX', at(b0 + 3), q, .55 + .08 * k, .85, 3)
        if k >= 4: m.add('ting', bell(SA, 5, 1), at(b0), 1.2)
    for b, d in ((8, 1.7), (25, 2.0), (42, 2.0)):   # the held breath
        strokes(m, 'X...............', at(b), q, 1.1, 1.45, 7, choke=.8); conch_call(m, at(b, 1), d, 0, .9 if b != 42 else .6)
        if b == 25: strokes(m, '........oooooooo', at(b), q, .7, .85, 3); play(m, steps([(None, 8, 0), (0, 1, .8), (2, 1, .8), (3, 1, .8), (5, 1, .85), (7, 1, .85), (9, 1, .9), (10, 1, .9), (12, 1, 1)], q), at(b), 1)
    play(m, [(0, 5, 0, .9)], at(51), 1, SA / 2, tail=3, dark=.8); play(m, [(0, .8, 7, .7), (.8, 3, 0, 0)], at(51), .8, SA, tail=3); m.add('great', nagada(1, 1.5, 6), at(51), .8)
    return finish(m.render({'veena': (-15.5, .25), 'ground': (-20, .15), 'flute': (-19.5, .45), 'great': (-15.5, .25), 'tabla': (-17.5, .1), 'mrid': (-21, .15), 'tili': (-27, .15), 'voices': (-23.5, .6), 'conch': (-20, .8), 'ting': (-36, .5), 'tanpura': (-31, .4)}), f'{OUT}/war.wav', drive=1.8, peak=.9, fade=4)
ALL = dict(drums=drums, war=war)
if __name__ == '__main__':
    for k in sys.argv[2:] or ALL: ALL[k](); print(k, 'done')
