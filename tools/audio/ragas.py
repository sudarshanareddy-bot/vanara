"""Classical pieces, veena and flute leading: python3 tools/audio/ragas.py <out folder> [names]. Each mood has its own raga;
a free opening over the tanpura comes first, then the drum in a real tala. All melodies are our own.
Semitones over Sa. Mohanam 0 2 4 7 9 | Arabhi up 0 2 5 7 9 12, down 12 11 9 7 5 4 2 0 | Nattai up 0 3 4 5 7 10 11 12, down 12 11 7 5 3 0"""
import sys, os
import first_set
from instruments import *
from first_set import drone, J, OUT

def line(seq, start=0.0, b=1.0):
    """[(semitone, beats, loudness; 0 = slide)] one after the other -> timed notes. semitone None = rest."""
    out = []; x = start
    for s, d, v in seq:
        if s is not None: out.append((x * b, d * b, s, v))
        x += d
    return out
def play(m, notes, at, gain=1.0, base=SA, bus='veena', pan=.45, tail=2.2, **k):
    x, t0 = vina(notes, tail, base, **k); m.add(bus, x, at + t0, gain, pan)
def blow(m, notes, at, gain=1.0, base=SA * 2, pan=.6, bus='flute'):
    n = [(st + .3, d * .97 if d > 1.2 else d, s, v or .75, .1 if v else min(.22, d * .5)) for st, d, s, v in notes]
    m.add(bus, bansuri(n, n[-1][0] + n[-1][1] + .8, base), at - .3, gain, pan)
def tanam(seq, unit=.5):
    """The same tune with long notes struck again in pulses."""
    out = []
    for s, d, v in seq:
        k = int(d / unit) if d >= 1 else 1
        out += [(s, d / k, v if i == 0 else .5 + .12 * (i % 2 == 0)) for i in range(k)]
    return out

def rest():
    """Rest: the veena asks, the flute answers. Raga Mohanam (S R2 G3 P D2) over the drone, voices humming with closed mouths."""
    m = Mix(38); drone(m, 31)
    q = [[(1.2, 1.5, 0, .8), (2.7, .45, 2, 0), (3.15, 2.4, 4, 0)], [(5.8, .5, 2, .6), (6.3, .5, 4, .65), (6.8, .6, 7, .8), (7.4, .4, 9, 0), (7.8, 3, 7, 0)],
         [(16.6, .5, 7, .7), (17.1, .5, 9, .7), (17.6, 1.6, 12, .9), (19.2, .5, 14, 0), (19.7, 2.2, 12, 0)], [(22.2, .5, 9, .7), (22.7, .5, 7, 0), (23.2, 1.5, 4, .75), (24.7, .5, 2, 0), (25.2, .5, 4, .6), (25.7, 1.2, 2, 0), (26.9, 4.5, 0, .8)]]
    for g in q:
        x, t0 = vina(g); m.add('veena', x, t0, 1, .42)
    for at in (5.2, 11, 16.1, 21.8, 28.6): m.add('veena', side_strings(SA * 2, .28), at, 1, .3)
    p = [(11.2, .5, 7, .7, 0), (11.7, .5, 9, .75, .2), (12.2, 2.3, 12, .95, .28), (14.7, .4, 9, .7, 0), (15.1, .4, 7, .7, .12), (15.5, 2.0, 4, .75, .3),
         (28.2, .5, 7, .6, 0), (28.7, .5, 4, .65, .15), (29.2, .6, 2, .65, .2), (29.8, 3.6, 0, .7, .35)]
    m.add('flute', bansuri(p, 35), 0, 1, .6)
    m.add('hum', voices(SA, 10, 'm', 6, 2.5, 3), 6); m.add('hum', voices(SA, 14, 'm', 6, 2.5, 5), 20); m.add('hum', voices(SA * 1.5, 11, 'm', 3, 3, 4), 22, .5)
    return finish(m.render({'veena': (-20, .38), 'flute': (-23, .65), 'hum': (-30, .7), 'tanpura': (-30, .4)}), f'{OUT}/rest.wav', fade=5)

def angada():
    """Angada's theme. Raga Arabhi, one of the five weighty ragas, known for courage. Free opening, then Adi tala (8 beats)."""
    b = 60 / 84; o = 21.5; p = 60 / 108; e = o + 64 * b + 32 * p; m = Mix(e + 8 * p + 7); drone(m, e + 8 * p + 2)
    for at, s in ((1.0, [(0, 1.5, .8), (2, .4, .6), (5, .5, .65), (7, 2.6, 0)]), (6.3, [(7, .4, .6), (9, 1.3, 0), (7, .5, 0), (5, .4, .6), (4, .3, 0), (2, 1.6, 0)]),
                  (11.2, [(5, .4, .6), (7, .4, .65), (9, .6, .75), (12, 2.4, 0)]), (15.2, [(14, .5, .85), (12, .4, 0), (11, .3, .6), (9, .8, 0), (7, .5, .65), (5, .4, 0), (4, .3, .6), (2, .7, 0), (0, 1.8, .8)])):
        play(m, line(s), at)
    for at in (5.6, 10.6, 14.6, 20.2): m.add('side', side_strings(SA * 2, .4), at, 1, .3)
    A = [(7, 1, .9), (9, .5, 0), (12, 2.5, 0), (11, .5, .7), (9, .5, 0), (7, 3, 0), (5, 1, .75), (7, .5, .65), (9, .5, 0), (7, 1, 0), (5, .5, .7), (4, .5, 0), (2, 2, 0), (0, .5, .65), (2, .5, .65), (5, 1, 0)]
    B = [(7, 1, .9), (9, .5, 0), (12, 1.5, .85), (14, 1, .8), (17, 1.5, .95), (16, .5, 0), (14, 2, 0), (12, 1, .8), (11, .5, 0), (9, .5, 0), (7, 1, .75), (5, .5, .65), (4, .5, 0), (2, 1, 0), (0, 3, .85)]
    play(m, line(A + B, 0, b), o)
    play(m, line(tanam(A + B), 0, b), o + 32 * b, 1); blow(m, line(A + B, 0, b), o + 32 * b)
    # third time: he has found his courage, the tabla takes the pace
    o3 = o + 64 * b; play(m, line(tanam(A + B), 0, p), o3, 1.1); play(m, line(A + B, 0, p), o3 + .01, .6, SA / 2, dark=.4); blow(m, line(A + B, 0, p), o3, 1.1)
    m.add('conch', horn(SA * 2, 2.8, .95, .16, .5, .1, fall=.04), o3)
    for h in range(8):
        bols(m, 'tabla', ('Dha ti ti dha ge ti Dhin ti ta ke Dha ge ti ti dhin ta', 'Dha ti+ti dha ge Dhin ti ta ke Dha ti+ti dha ge Dhin dha ti+ti ta')[h % 2], o3 + h * 4 * p, p / 4, .9 + .03 * h)
        for x, v in ((0, 1), (1.5, .6), (2.5, .7)): m.add('great', nagada(v, 1.2, 5), o3 + (h * 4 + x) * p)
    run = [(14, .5, .9), (12, .5, 0), (11, .25, .7), (9, .25, .7), (7, .5, .75), (5, .25, .7), (4, .25, .65)] + ([(5, .25, .75), (7, .25, .75), (9, .25, .8), (12, .75, .95), (None, .5, 0)] * 3)[:-1] + [(12, 1.6, 1), (0, 4, 0)]
    play(m, line(run, 0, p), e, 1.1, tail=4); blow(m, line(run[:-1], 0, p), e, 1)
    soft = 'Tham - - nam - - dhim - - - nam - tham - nam -'; full = ('Tham - nam nam dhim - nam tham - nam Chap - dhim nam tham nam', 'Tham - nam dhim - nam tham nam Chap - nam nam tham dhim nam+nam nam')
    for h in range(16):
        bols(m, 'drum', soft if h < 8 else full[h % 2], o + h * 4 * b, b / 4, .6 if h < 8 else .9)
        m.add('ting', manjira(.4), o + h * 4 * b, 1, .7)
    q = e; bols(m, 'tabla', 'Dha ti ti ta Dhin ti ta ke dha ge', q, p / 4)
    for r in range(3): bols(m, 'tabla', 'dha dha dhin Dha - -', q + (2.5 + r * 2) * p, p / 4, 1.15)
    bols(m, 'tabla', 'Dha', q + 8 * p, 1, 1.3); m.add('great', nagada(1.1, 1.4, 6), q + 8 * p)
    return finish(m.render({'veena': (-17, .3), 'side': (-30, .5), 'flute': (-18, .45), 'drum': (-23, .22), 'tabla': (-19, .15), 'great': (-20, .3), 'conch': (-24, .8), 'ting': (-42, .8), 'tanpura': (-29, .4)}), f'{OUT}/angada.wav', fade=4)

def foot():
    """Nobody can lift Angada's foot. Raga Nattai, the raga of courage that opens a concert. A slow, free veena; then with every
    16 beats one more rakshasa has failed and more joins in; the tabla takes over the pace, and all end together on a tihai."""
    b = 60 / 80; o = 11.5; m = Mix(o + 80 * b + 9); drone(m, o + 80 * b + 5); at = lambda c, x=0: o + (c * 8 + x) * b
    for t, s in ((1.0, [(0, 1.7, 1), (5, .4, .7), (3, 1.7, 0), (0, 1.6, 0)]), (6.6, [(-5, .4, .7), (-1, .5, .75), (0, .8, 0), (4, .3, .7), (5, .4, 0), (3, .9, 0), (0, 1.6, .9)])):
        play(m, line(s), t, 1, SA, dark=.6, shake=1.3); play(m, line(s), t + .01, .6, SA / 2, dark=1)
    for t in (1.0, 6.4): m.add('great', nagada(1, 1.4, 6), t, .6)
    hook = [(0, 1.5, 1), (0, .5, .7), (5, .5, .9), (3, 1.5, 0), (0, 1, 0), (-1, .5, .8), (0, .5, 0), (-5, .5, .75), (-1, .5, .8), (0, 1, 0)]
    A = [(7, 1, 1), (11, .5, 0), (12, 2.5, 0), (11, .5, .85), (7, 3.5, 0), (5, 1, .85), (7, .5, .75), (11, .5, 0), (7, 1, 0), (5, .5, .8), (4, .5, 0), (5, .5, 0), (3, 1.5, 0), (0, .5, .75), (3, .5, .75), (5, 1, 0)]
    B = [(7, 1, 1), (11, .5, 0), (12, 1.5, .95), (15, 1, .9), (17, 1.5, 1), (16, .5, 0), (17, .5, 0), (15, 1.5, 0), (12, 1, .95), (11, .5, .8), (7, 1, 0), (5, .5, .8), (4, .5, 0), (5, .5, 0), (3, 1, 0)]
    T3 = [(7, .25, .9), (11, .25, .9), (12, .5, 1)] * 3
    for c in range(4):   # the low veena alone, then with its octave and the flute's answer
        play(m, line(hook, 0, b), at(c), 1 if c < 2 else 1.15, SA, dark=.5, shake=1.3); play(m, line(hook, 0, b), at(c) + .01, .7, SA / 2, dark=1)
    blow(m, line([(-1, .5, .7), (0, .5, 0), (-5, .5, .7), (-1, .5, .75), (0, 1, 0)], 5, b), at(2), .7); blow(m, line(hook, 0, b), at(3), .8)
    play(m, line(A, 0, b), at(4), 1.2); play(m, line(A, 0, b), at(4) + .01, .6, SA / 2); blow(m, line(A[5:], 8, b), at(4), .8)
    # the whole hall: theme again at full height, before the end
    full = [n for n in A]; play(m, line(tanam(full), 0, b), at(6), 1.35); play(m, line(full, 0, b), at(6) + .01, .7, SA / 2, dark=.6); play(m, line(full, 0, b), at(6) + .012, .4, SA * 2, shake=.6); blow(m, line(full, 0, b), at(6), 1)
    for x, d, s_, g in ((at(4), 3, 0, .6), (at(6), 3.4, 0, .9), (at(8), 3.4, 0, 1), (at(10), 5, 0, 1.1)): m.add('conch', horn(hz(s_, SA * 2), d, .95, .16, .5, .1, fall=.04), x, g, .55)
    play(m, line(tanam(B) + T3 + [(12, 1.2, 1), (0, 5, 0)], 0, b), at(8), 1.4, tail=4); play(m, line(B + T3 + [(0, 6, 1)], 0, b), at(8) + .01, .8, SA / 2, dark=.6, tail=4)
    blow(m, line(B + T3, 0, b), at(8), 1.15)
    for c in range(10):   # drums: war drums mark the ground, mridangam walks, tabla sets the pace
        m.add('great', nagada(1.1, 1.35, 6), at(c), .6 + .06 * c); m.add('great', nagada(.8, 1.2, 5), at(c, 4 if c > 1 else 5), .55 + .06 * c)
        if c >= 4:
            for x in ((2.75, 6.75) if c < 6 else (.75, 1.5, 2.5, 3, 4.75, 5.5, 6.5, 7)):
                if not (c == 9 and x > 4.9): m.add('great', nagada(.8, 1.1, 4), at(c, x), .8)
        for h in (0, 4):
            if c in (2, 3): bols(m, 'drum', 'Tham - nam - dhim - nam tham - nam Chap - dhim - nam nam', at(c, h), b / 4, .8)
            if c in (4, 5): bols(m, 'tabla', ('Dha - ti ti dha ge tin - Ta ke ti ti dha ge dhin -', 'Dha ti ti dha ge ti dhin - Ta ti ti dha ge ge+ge dhin na+ke'.replace('na', 'ta'))[h // 4], at(c, h), b / 4, .9)
            if c >= 6 and not (c == 9 and h == 4): bols(m, 'tabla', ('Dha ti+ti dha+ge ti+ti Dhin ge+ti ta+ke ti+ti Dha ti+ti ta+ke dha+ti Dhin dha+ge ti+ti ta+ke', 'Ta+ti ti+dha ti+ti dha+ge Dhin ti+ti dha+ge tin+ta Dha+dha ti+ti dha+ge dhin+ta Dhin+ge ti+ti ta+ge ge+ge')[h // 4], at(c, h), b / 4, 1.05)
            if c >= 2: m.add('ting', manjira(.5, closed=c >= 4), at(c, h), 1, .7)
        if c >= 2:
            for q, g in ((.5, 1), (1, .9), (1.5, .6 if c < 6 else .9)) + (((2, .6),) if c >= 6 else ()): m.add('voices', voices(SA * q, 8 * b + .8, 'm' if c < 4 else 'o' if c < 6 else 'a', 6, .8, .9, g * (.5 + .08 * c)), at(c) - .2)
    bols(m, 'tabla', 'Dha+ti ti+ti Dhin+ta ke+ge', at(9, 4), b / 4, 1.05)
    for r in range(3):
        bols(m, 'tabla', 'Dha+ti Dha+ti Dha -', at(9, 5 + r), b / 4, 1.2)
        for x, v in ((0, .7), (.25, .75), (.5, 1)): m.add('great', nagada(v, 1.15, 5), at(9, 5 + r + x))
    m.add('great', nagada(1.3, 1.5, 8), at(10), 1.3); bols(m, 'tabla', 'Dha', at(10), 1, 1.3); m.add('ting', bell(SA, 7, 1), at(10), .5)
    return finish(m.render({'veena': (-15, .32), 'flute': (-20, .5), 'great': (-19, .4), 'drum': (-23, .2), 'tabla': (-19.5, .16), 'ting': (-36, .7), 'voices': (-25, .8), 'conch': (-22, .8), 'tanpura': (-29, .4)}), f'{OUT}/foot.wav', drive=1.6, fade=5)

def battle():
    """Battle. Raga Shanmukhapriya (0 2 3 6 7 8 10), 150 beats a minute, tabla in running sixteenths from the first instant.
    1 attack | 2 flute rides over it | 3 question and answer, veena against tabla, faster and faster | 4 a held breath: conch, one drum, a roll that swells | 5 all together, tihai. Loops."""
    q = 60 / 150 / 4; bars = 40; m = Mix(bars * 16 * q, True); at = lambda bar, st=0: (bar * 16 + st) * q
    def run(bar, notes, st=0, v=.8, g=1.0, high=False, lowg=.55):
        n = [(i * q, q, s, v * (1.25 if i % 4 == 0 else .85)) for i, s in enumerate(notes) if s is not None]
        # a rest lets the string before it ring on
        n = [(a, (n[i + 1][0] if i + 1 < len(n) else len(notes) * q) - a, s, x) for i, (a, d, s, x) in enumerate(n)]
        play(m, n, at(bar, st), g, SA, tail=.25)
        play(m, n, at(bar, st) + .004, lowg * (1.3 if high else 1), SA * 2 if high else SA / 2, 'veena', .55, tail=.25, dark=0 if high else .5)
    _ = None
    a1 = [0, _, 0, 3, 0, _, 6, 7, _, 6, 3, _, 2, 3, 0, -2]; a2 = [0, _, 0, 3, 0, _, 7, 8, _, 7, 6, _, 3, 2, 3, 2]
    a3 = [0, 2, 3, 6, 7, 8, 10, 12, 10, 8, 7, 6, 3, 2, 0, -2]; a4 = [12, 10, 12, 8, 10, 7, 8, 6, 7, 3, 6, 2, 3, 0, 2, -2]
    c1 = [7, _, 7, 8, 7, _, 10, 12, _, 10, 8, _, 7, 8, 7, 6]; c2 = [12, 12, 10, 12, 14, 12, 10, 8, 10, 10, 8, 10, 8, 7, 6, 3]
    c3 = [12, 14, 15, 14, 12, 14, 12, 10, 12, 10, 8, 10, 8, 7, 8, 6]; c4 = [0, 2, 3, 2, 3, 6, 7, 6, 7, 8, 10, 8, 10, 12, 14, 15]
    stop = {7: 8, 15: 8}     # bar: step from which everybody is silent and one veena run leaps back in
    plan = {**dict(enumerate([a1, a2, a1, a3, a1, a2, a4, a3])), **{8 + i: x for i, x in enumerate([a1, a2, c1, a2, a1, c1, c2, a4])}, **{28 + i: x for i, x in enumerate([c1, c2, c1, c4, c3, c2, c3, c4, c2, a4])}}
    for bar, n in plan.items():
        if bar in stop: run(bar, n[:stop[bar]]); run(bar, [_, _, _, _, 3, 6, 8, 10] if bar == 7 else [_, _, _, _, 8, 7, 3, 2], 8, 1, 1.1, True)
        else: run(bar, n, v=.9, high=bar >= 28, lowg=.6)
    # question and answer: whole bars, half bars, quarter bars
    ask = [(16, 0, a3), (18, 0, a4), (20, 0, a3[:8]), (21, 0, c2[:8]), (22, 0, c3[:4]), (22, 8, c3[4:8]), (23, 0, a4[:4]), (23, 8, [6, 7, 8, 10])]
    for bar, st, n in ask:
        run(bar, n, st, 1, 1.1, True, .7); m.add('great', nagada(1.1, 1.25, 6), at(bar, st)); m.add('great', nagada(1, 1.2, 5), at(bar, st + len(n)), .8)
    r16 = 'Dha+ti ti+ti Dha+ti ti+ta Dha+ge ti+ti ta+ke ti+ti Dhin+ti ti+ti dha+ge dha+ti Dha+ti dha+ge dhin+ta ke+ge'.split()
    for bar, st, n in ((17, 0, r16), (19, 0, r16[8:] + r16[:8]), (20, 8, r16[:8]), (21, 8, r16[8:]), (22, 4, r16[:4]), (22, 12, r16[4:8]), (23, 4, r16[8:12]), (23, 12, 'Dha+ti Dha+ti Dha+dha Dha+dha'.split())): bols(m, 'tabla', ' '.join(n), at(bar, st), q, 1.25)
    g1 = 'Dha ti ti dha ti ti Dha ge Ta ti ti dha ge dha dhin ta'; g2 = 'Dha ti dha ge Dhin ti ta ke Dha ti+ti dha ge Dhin ta ti+ti ta+ke'; g3 = 'Dha ti+ti dha ge dhin ti+ti Dha ge Dha ti+ti dha ti+ti Dhin ge+ge dha+ti ti+ta'
    for bar in list(range(16)) + list(range(28, 38)):
        end = stop.get(bar, 16); S4 = bar >= 28
        bols(m, 'tabla', ' '.join((g3 if S4 or bar % 4 == 3 else (g1, g2)[bar % 2]).split()[:end]), at(bar), q, 1.1)
        for st, v in ((0, 1.1), (3, .7), (6, .85), (8, .95), (11, .7), (14, .85)):
            if st < end:
                x = nagada(v, 1.05 if st else 1.25, 5); x = x * np.exp(-T(1.7)[:x.shape[1]] / .22); m.add('great', x, at(bar, st)); m.add('dhol', dhol(v), at(bar, st) + J(.003), 1, .4)
        if bar % 4 == 3 or bar == 37:
            for i in range(8): 
                if 8 + i < end: m.add('great', nagada(.5 + .07 * i, .8, 3), at(bar, 8 + i))
        for st in (4, 12):
            if st < end: m.add('ting', manjira(.8, closed=True), at(bar, st), 1, .7); m.add('dhol', chapu(.9), at(bar, st), 1, .6)
        if bar in stop: x = nagada(1.3, 1.2, 7); m.add('great', x * np.exp(-T(1.7)[:x.shape[1]] / .07), at(bar, end), 1.5); m.add('dhol', dhol(1.2), at(bar, end))   # a hand on the skin: dead stop
        if bar % 8 == 0: m.add('ting', bell(SA, 5, 1), at(bar), 1.1)
    fl = [(7, 6, .9), (8, 2, 0), (10, 4, .95), (8, 2, 0), (7, 2, 0), (6, 6, .85), (7, 2, 0), (3, 8, .85), (7, 6, .9), (10, 2, 0), (12, 6, 1), (14, 2, 0), (15, 4, 1), (14, 2, 0), (12, 2, 0), (10, 6, .95), (8, 2, 0), (7, 8, .9),
          (12, 4, 1), (10, 2, 0), (8, 2, 0), (10, 4, .95), (8, 2, 0), (7, 2, 0), (6, 2, .9), (7, 2, 0), (8, 2, 0), (10, 2, 0), (12, 8, 1), (15, 6, 1), (14, 2, 0), (12, 8, .95), (None, 8, 0)]
    blow(m, line(fl, 0, q), at(8))
    fh = [(12, 6, 1), (14, 2, 0), (15, 6, 1), (14, 2, 0), (12, 4, .95), (10, 4, 0), (12, 8, 1), (7, 4, .9), (8, 4, 0), (10, 4, .95), (12, 4, 0), (14, 6, 1), (15, 2, 0), (14, 8, 0), (19, 8, 1), (18, 4, .95), (15, 4, 0), (14, 8, 1), (12, 8, 0)]
    blow(m, line(fh + fh[:-5], 0, q), at(28), 1.15)
    for bar in (28, 30, 32, 34, 36):
        for f, g in ((.5, 1), (1, 1), (1.5, .8), (2, .4)): m.add('voices', voices(SA * f, 32 * q + .4, 'a', 6, .2, .4, g), at(bar) - .05)
    # the held breath
    hold = [(0, q * 6, 0, 1), (6 * q, q * 6, 0, .8), (12 * q, q * 4, -2, .8)]
    for k in range(4):
        x = nagada(1.2, 1.45, 7); m.add('great', x, at(24 + k), 1.2)
        for ba, g in ((SA / 2, 1), (SA, .6)): play(m, hold if k % 2 == 0 else [(0, q * 6, 3, 1), (6 * q, q * 6, 2, .8), (12 * q, q * 4, 0, .8)], at(24 + k), g, ba, dark=.8, tail=.3)
    for at_, d, s, g in ((at(24, 2), 2.4, 0, 1), (at(26, 0), 2.9, 7, .8), (at(0), 1.5, 0, .7), (at(28), 2.2, 0, .9)): m.add('conch', horn(hz(s, SA * 2), d, .95, .12, .45, .1, fall=.04), at_, g, .5)
    for i in range(32):
        m.add('great', nagada(.15 + .028 * i, .85, 3), at(26, i) + J(.003)); bols(m, 'tabla', 'ti+ti' if i % 4 else 'Dha+ti', at(26, i), q, .3 + .028 * i)
    for r in range(3):   # tihai: the last stroke of the third time is the first beat of the loop
        for st, s, v in ((0, 0, 1), (1, 2, .7), (2, 3, .8), (3, 6, .8), (4, 7, 1), (6, 10, .9), (8, 12, 1.1)):
            x = 38 * 16 + r * 12 + st
            if x >= bars * 16: continue
            for ba, g in ((SA, 1), (SA / 2, .6), (SA * 2, .5)): play(m, [(0, (4 if st == 8 else 1.5) * q, s, v)], x * q, g, ba, tail=.2)
            m.add('great', nagada(v * 1.1, 1.15, 6), x * q); m.add('dhol', dhol(v), x * q); bols(m, 'tabla', 'Dha+ti' if st % 2 == 0 else 'ti+ti', x * q, q, 1.2)
            m.add('flute', bansuri([(.05, (4 if st == 8 else 1.2) * q, s, .9, 0)], 1), x * q - .05, 1, .6) if st in (0, 4, 8) else None
    return finish(m.render({'veena': (-15.5, .1), 'tabla': (-14.5, .08), 'great': (-16, .14), 'dhol': (-22, .12), 'ting': (-32, .4), 'flute': (-18.5, .3), 'voices': (-25, .5), 'conch': (-21, .7)}), f'{OUT}/battle.wav', loop=True, drive=2.0, peak=.9)

def jungle():
    """Kishkindha at peace. Raga Mohanam (0 2 4 7 9), Adi tala, 72 beats a minute. Flute and veena take turns, then play together. Loops."""
    b = 60 / 72; n = 80 * b; m = Mix(n, True); drone(m, n, n / 18, n / 72); at = lambda c, x=0: (c * 8 + x) * b
    f0 = [(4, 1.5, .85), (7, .5, 0), (9, 1, 0), (12, 3, 0), (9, 1, .8), (7, 1, 0)]; f1 = [(9, .5, .75), (7, .5, 0), (4, 2, 0), (2, 1, .7), (4, 1, 0)]
    f4 = [(7, .5, .85), (9, .5, 0), (12, 1.5, 0), (14, .5, .85), (16, 3, 0), (14, 1, .85), (12, 1, 0)]; f5 = [(14, .5, .85), (12, .5, 0), (9, 1, 0), (7, .5, .75), (9, .5, 0), (12, 4, 0)]
    v2 = [(0, .5, .8), (2, .5, .65), (4, 1.5, 0), (7, .5, .75), (9, 1, 0), (7, 3, 0)]; v3 = [(4, .5, .7), (2, .5, 0), (0, 1, 0), (-3, 1, .75), (0, .5, .65), (2, .5, 0), (0, 3, 0)]
    v6 = [(x, .5, .8 if i % 2 == 0 else .55) for i, x in enumerate((12, 9, 7, 9, 7, 4, 2, 4, 2, 0, 2, 4, 7, 4, 2, 4))]; v7 = [(x, .5, .8 if i % 2 == 0 else .55) for i, x in enumerate((0, 2, 4, 7, 4, 7, 9, 12))] + [(9, 1, .8), (7, 3, 0)]
    f9 = [(9, .5, .8), (7, .5, 0), (4, 1, 0), (2, 1, .75), (4, .5, 0), (2, .5, 0), (0, 3, 0)]
    for c, x in ((0, f0), (1, f1), (4, f4), (5, f5), (8, f0), (9, f9)): blow(m, line(x, 0, b), at(c), 1, pan=.62)
    for c, x in ((2, v2), (3, v3), (6, v6), (7, v7), (8, f0), (9, f9)): play(m, line(x, 0, b), at(c), 1, pan=.38)
    for c in (1, 5): play(m, line([(0, .5, .5), (4, .5, .5), (7, 1.5, .6)], 5.5, b), at(c), .7, pan=.38)
    for c in (0, 1, 3, 4, 5, 7, 9): m.add('side', side_strings(SA * 2, .4), at(c, 7), 1, .3)
    for c in range(2, 10):
        bols(m, 'drum', ('Tham - - nam - - dhim - - nam - - tham - nam -', 'Tham - nam - - nam dhim - - - nam - tham nam nam -')[c % 2], at(c), b / 2, .7 if c < 4 else .85)
        m.add('ting', manjira(.4), at(c), 1, .7); m.add('ting', manjira(.3, closed=True), at(c, 4), 1, .7)
    return finish(m.render({'flute': (-18, .5), 'veena': (-19, .3), 'side': (-30, .5), 'drum': (-27, .22), 'ting': (-42, .8), 'tanpura': (-29, .4)}), f'{OUT}/jungle.wav', loop=True)

def beach():
    """Calm sea. Raga Hamsadhwani (0 2 4 7 11), an easy eight-stroke tabla at 92 beats a minute; the santoor glitters like water. Loops."""
    b = 60 / 92; n = 96 * b; m = Mix(n, True); drone(m, n, n / 17, n / 68); at = lambda c, x=0: (c * 8 + x) * b
    g = [(0, 1, .85), (4, .5, .6), (7, 1, .75), (4, .5, 0), (2, 1, .7), (0, 1, .7), (-1, .5, .6), (0, 1, 0), (2, .5, .6), (4, 1, 0)]; g2 = [(0, 1, .85), (4, .5, .6), (7, 1, .75), (11, .5, 0), (12, 1.5, 0), (11, .5, .7), (7, 1, 0), (4, .5, .65), (2, .5, 0), (4, 1, 0)]
    for c in range(12):
        play(m, line(g2 if c % 4 == 3 else g, 0, b), at(c), 1 if c not in (6, 7) else .8, pan=.4); play(m, line([(0, 2.5, .8), (0, 1.5, .6), (-5, 2.5, .75), (-5, 1.5, .6)], 0, b), at(c), .6, SA / 2, dark=.3)
        pat = (0, 4, 7, 11, 12, 11, 7, 4) if c % 2 == 0 else (0, 4, 7, 12, 14, 12, 11, 7)
        for r in range(2 if c in (2, 3, 6, 7, 10, 11) else 1):
            for k, x in enumerate(pat): m.add('santoor', santoor(hz(x, SA * 4), .45 + .3 * (k == 0)), at(c, (4 if r == 0 else 0) + k * .5 + (.08 if k % 2 else 0)) + J(), 1, .2 + .08 * k)
        if c >= 2:
            for h in (0, 4):
                for i, t in enumerate(('Dha', 'ge', 'ta', 'ti', 'ta', 'ke', 'Dhin', 'ta')): bols(m, 'tabla', t, at(c, h + i * .5 + (.08 if i % 2 else 0)), b, .6 if c < 4 else .75)
            m.add('ting', manjira(.4), at(c, 2), 1, .7); m.add('ting', manjira(.4, closed=True), at(c, 6), 1, .7)
    fl = {4: [(12, 2, .85), (14, .5, 0), (16, 2.5, 0), (14, 1, .8), (12, 1, 0), (11, 1, 0)], 5: [(12, 1, .8), (11, .5, 0), (7, 3.5, 0), (4, .5, .75), (7, .5, 0), (11, 1, 0)],
          6: [(12, 3, .85), (11, .5, .8), (7, .5, 0), (4, 1, 0), (2, 2, 0)], 7: [(4, .5, .75), (7, .5, 0), (11, .5, 0), (12, 4.5, 0)], 8: [(16, 1.5, .9), (19, .5, 0), (16, 1, 0), (14, 1, .85), (16, .5, 0), (14, .5, 0), (12, 2, 0)],
          9: [(11, 1, .8), (12, .5, 0), (14, 3.5, 0), (12, 1, .8), (11, 1, 0)], 10: [(7, 1.5, .8), (11, .5, 0), (12, 2, 0), (11, .5, .8), (7, .5, 0), (4, 2, 0)], 11: [(2, .5, .7), (4, .5, 0), (2, 1, 0), (0, 4, 0)]}
    for c, x in fl.items(): blow(m, line(x, 0, b), at(c), 1, pan=.64)
    return finish(m.render({'veena': (-19, .25), 'flute': (-18, .5), 'santoor': (-26, .5), 'tabla': (-23.5, .15), 'ting': (-40, .7), 'tanpura': (-31, .4)}), f'{OUT}/beach.wav', loop=True)

def rakshasa():
    """The rakshasas are near. Raga Pantuvarali (0 1 4 6 7 8 11) in a limping seven, 3+2+2. Low veena, war horn, deep drums. Loops."""
    u = .27; n = 28 * 7 * u; m = Mix(n, True); at = lambda c, x=0: (c * 7 + x) * u
    fig = [[(0, 3, 1), (1, 2, .85), (0, 2, 0)], [(4, 3, .95), (1, 2, .8), (0, 2, 0)], [(-1, 3, .9), (0, 2, .8), (1, 2, 0)], [(0, 3, .95), (-4, 2, .8), (-1, 2, 0)]]
    hi = [[(6, 3, 1), (7, 2, .85), (6, 2, 0)], [(4, 3, .95), (6, 1, .8), (4, 1, 0), (1, 2, 0)], [(0, 1, .9), (1, 1, .8), (4, 1, .8), (6, 1, .85), (7, 1, .85), (8, 2, .95)], [(7, 3, .95), (4, 2, .8), (1, 2, 0)]]
    for c in range(28):
        f = (hi if 12 <= c < 16 or c >= 20 else fig)[c % 4]
        play(m, line(f, 0, u), at(c), 1, SA / 2, dark=1, shake=1.4, tail=.8); play(m, line(f, 0, u), at(c) + .008, .55, SA, dark=.6, shake=1.4, tail=.8)
        full = c >= 8 and c not in (16, 17, 18, 19)
        for x, v in ((0, 1), (3, .7), (5, .75)) if c >= 4 else ((0, .9),): m.add('great', nagada(v, 1.35, 5), at(c, x))
        if full: bols(m, 'tabla', ('Dha ti ti Dhin ti ta ke', 'Dha ti+ti ge Dhin ti+ti Ta ke')[c % 2], at(c), u, .9)
        if full and c % 4 == 3:
            for i in range(8): m.add('great', nagada(.35 + .07 * i, .8, 3), at(c, 3 + i / 2))
        if c >= 4: m.add('skin', chapu(.8), at(c, 3), 1, .62); m.add('skin', dhol(.7), at(c, 5), 1, .4)
    for c, s, d in ((8, 0, 7), (10, 1, 5), (12, -1, 6), (14, 0, 9), (20, 7, 7), (22, 8, 6), (24, 6, 6), (26, 1, 4), (27, 0, 6)):
        for det, pan in ((-.07, .3), (.07, .7)): m.add('horns', horn(hz(s + det), d * u, .95, .12, .3, .08, ((420, 180, 1.), (900, 400, .5)), fall=.02), at(c), 1, pan)
    for c in (0, 4, 8, 12, 16, 20, 24):
        for f, g in ((.5, 1), (hz(1, .5) if c % 8 == 4 else .75, .5)): m.add('voices', voices(SA * f, 28 * u + .5, 'm' if c < 8 or c == 16 else 'o', 6, .5, .8, g), at(c) - .1)
    return finish(m.render({'veena': (-16, .25), 'great': (-16, .35), 'tabla': (-20, .12), 'skin': (-26, .3), 'horns': (-21, .6), 'voices': (-23, .7)}), f'{OUT}/rakshasa.wav', loop=True, drive=1.6)

def ravana():
    """Ravana alone with his veena. Raga Shubhapantuvarali (0 1 3 6 7 8 11), grave and proud. No beat; one far drum. He is a master, never a clown."""
    m = Mix(66); drone(m, 58, 4, 1, SA / 2)
    ph = [(1, [(0, 2.2, 1), (-1, .6, .7), (1, .5, 0), (0, 2.6, 0)]), (8, [(-5, .5, .75), (-4, .7, 0), (-1, 1.6, 0), (0, .5, .8), (1, 1.8, 0), (0, 1.6, 0)]), (16, [(0, .4, .8), (1, .4, .75), (3, 2.0, 0), (1, .5, .75), (0, 2, 0)]),
          (22.5, [(3, .4, .8), (6, .6, 0), (7, 2.6, 0), (8, .6, .85), (7, .5, 0), (6, 1.6, 0), (3, .5, .75), (1, .7, 0), (0, 1.6, 0)])]
    for t, s in ph: play(m, line(s), t, 1, SA / 2, dark=1, shake=1.3, tail=4); play(m, line(s), t + .012, .5, SA, dark=.7, shake=1.3, tail=3)
    # tanam: pulses without a drum, climbing, then the long way down
    pulse = [0, 0, 1, 0, 0, 3, 1, 0, 3, 3, 6, 3, 6, 6, 7, 6, 7, 7, 8, 7, 8, 11, 8, 7, 11, 11, 12, 11, 12, 12, 13, 12]; t = 32.5; seq = []
    for i, x in enumerate(pulse): seq.append((x, .27 - .0025 * i, .95 if i % 4 == 0 else .65))
    seq += [(15, 1.8, 1), (13, .6, 0), (12, 1.4, 0), (11, .3, .8), (8, .3, .75), (7, .9, .8), (6, .3, .75), (3, .3, .7), (1, 1.2, .8), (0, 5, 0)]
    play(m, line(seq), t, 1, SA / 2, dark=.9, tail=4); play(m, line(seq), t + .01, .7, SA, dark=.4, tail=3)
    for t in (1, 8, 16, 22.5, 40.1, 48.3): m.add('great', nagada(.8, 1.6, 6), t, .8); m.add('side', side_strings(SA, .5, 5), t + 5.4 if t < 40 else t + .1, 1, .6)
    m.add('voices', voices(SA / 2, 14, 'm', 6, 4, 5), 30); m.add('voices', voices(SA / 2, 14, 'm', 6, 4, 6), 44)
    return finish(m.render({'veena': (-16, .5), 'side': (-29, .6), 'great': (-27, .9), 'voices': (-29, .8), 'tanpura': (-30, .5)}), f'{OUT}/ravana.wav', fade=6)

ALL = dict(jungle=jungle, beach=beach, rakshasa=rakshasa, ravana=ravana, battle=battle, rest=rest, angada=angada, foot=foot)
if __name__ == '__main__':
    for k in sys.argv[2:] or ALL: ALL[k](); print(k, 'done')
