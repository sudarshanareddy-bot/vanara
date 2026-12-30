"""The music of the game: python3 tools/audio/pieces.py <out folder> [names]. Reddy's rules (30 Dec): Indian classical; drums lead the
action, with flute, conch and horn for the tune and no plucked strings; light strings and flute only in serene places.
Each mood has its raga (semitones over Sa): Mohanam 0 2 4 7 9 jungle, rest | Hamsadhwani 0 2 4 7 11 beach | Arabhi 0 2 5 7 9 12 / 12 11 9 7 5 4 2 0 Angada |
Nattai 0 3 4 5 7 10 11 the planted foot | Kharaharapriya 0 2 3 5 7 9 10 war | Hindolam 0 3 5 8 10 battle | Madhyamavati 0 2 5 7 10 Rama |
Shivaranjani 0 2 3 7 9 grief | Shubhapantuvarali 0 1 3 6 7 8 11 Ravana | Pantuvarali 0 1 4 6 7 8 11 rakshasas near."""
import sys, os, json
from instruments import *
from first_set import drone, J, OUT
from tabla import perform, raw, TUNE
MODEL = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'model_strokes.json')))

def line(seq, start=0.0, b=1.0):
    """[(semitone, beats, loudness; 0 = slide)] one after the other -> timed notes. semitone None = rest."""
    out = []; x = start
    for s, d, v in seq:
        if s is not None: out.append((x * b, d * b, s, v))
        x += d
    return out
def strings(m, seq, at, b, g=1.0, base=SA, pan=.4, bus='strings'):
    x, t0 = vina(line(seq, 0, b), 2.4, base, soft=.85, shake=.6); m.add(bus, x, at + t0, g, pan)
def blow(m, seq, at, b, gain=1.0, base=SA * 2, pan=.6, bus='flute'):
    n = [(st + .3, d * .97 if d > .8 else d, s, v or .75, .1 if v else min(.24, d * .5)) for st, d, s, v in line(seq, 0, b)]
    m.add(bus, bansuri(n, n[-1][0] + n[-1][1] + .8, base), at - .3, gain, pan)
def call(m, at, d, semi=0, g=1.0, pan=.5): m.add('conch', horn(hz(semi, SA * 2), d, .95, .16, .5, .1, fall=.04), at, g, pan)
def horns(m, seq, at, b, g=1.0, base=SA, dark=False):
    for st, d, s, v in line(seq, 0, b):
        for det, pan in ((-.06, .28), (.06, .72)): m.add('horns', horn(hz(s + det, base), d, v or .85, .07 if not dark else .15, .16, .05, ((420, 180, 1.), (900, 400, .5)) if dark else ((620, 260, 1.), (1250, 500, .5))), at + st + J(.006), g, pan)
_big = {}
def big(v=1.0, size=1.0, choke=.6):
    """War drum: our kettle drums with the skin of a real drum, slowed down, on top. Four versions of each, so none repeats at once."""
    k = (round(size, 1), choke, int(rng.integers(4)))
    if k not in _big:
        x = nagada(1, 1.15 * size, 5); r = raw(('ghe4', 'ghe1', 'ghe7', 'ghe3')[k[2]], .62 / size ** .5); n = min(len(r), x.shape[1]); x[:, :n] += .9 * r[:n] * np.abs(x).max()
        sl = raw('dhec', .55); x[:, :min(len(sl), x.shape[1])] += .5 * sl[:x.shape[1]] * np.abs(x).max(); _big[k] = x * np.exp(-T(3)[:x.shape[1]] / choke)
    return _big[k] * v ** 1.3
def dhol_hit(low_, v=1.0):
    return v * (raw('ghe1', .8) if low_ else raw(('na_s', 'te2')[int(rng.integers(2))], .72))
def beat(m, name, bars, at, q, loud=1.0, tabla='tabla', light=.3, follow=.5, only=None):
    """Plays bars of a model track on our drums, stroke by stroke. Three rows of digits a bar: low, middle and high strokes."""
    M = MODEL[name]; st = []; n = 16 * q
    for i, b in enumerate(bars):
        lo, mi, hi = ([int(c) for c in r] for r in M['strokes'][b]); g = loud * 10 ** (M['level'][b] * follow / 20)
        for s in range(16):
            t = i * n + s * q; hard = mi[s] >= 5
            if only and s not in only: continue
            if hard and lo[s] >= 5 or lo[s] >= 9: m.add('big', big(g * (.55 + .05 * max(lo[s], mi[s])), 1.25 if s == 0 else 1.0, .7 if s == 0 else .35), at + t + J(.003), 1)
            elif lo[s] >= 7: m.add('big', big(g * .45, .8, .25), at + t + J(.004), 1)
            if hard: m.add('dhol', dhol_hit(lo[s] >= 5, g * mi[s] / 9), at + t + J(.003), 1, .36); m.add('dhol', dhol_hit(False, g * mi[s] / 11), at + t + J(.003), 1, .66)
            if hi[s] >= 5: m.add('clap', manjira(g * hi[s] / 9, 1240, .5, True), at + t, 1, .3)
            if hard: st.append((t, ('dhin' if s % 8 == 0 else 'dha') if lo[s] >= 5 else ('ta' if s % 4 else 'na'), g * (.7 + mi[s] / 20)))
            elif mi[s] + hi[s] >= 3 or lo[s] >= 6: st.append((t, 'ge' if lo[s] >= 8 else ('te', 'ti')[s % 2], g * (light + mi[s] / 14)))
    if tabla: m.add(tabla, perform(sorted(st), len(bars) * n + 1), at)
def roll(m, at, n, q, a=.2, z=1.0, size=.85):
    for i in range(n): m.add('big', big(a + (z - a) * i / n, size, .18), at + i * q + J(.003))
def tab(m, words, at, matra, v=1.0, bus='tabla', speed=TUNE):
    """Tabla from notation (see notation.py), one word a beat."""
    from notation import read
    r = read(f'speed: {60 / matra}\nloud: {v}\n{words}'); m.add(bus, perform(r['events'], r['seconds'] + .8, speed), at)
def chant(m, semis, at, d, vowel='o', g=1.0, a=.2, r=.6, n=5):
    for s, k in semis: m.add('voices', voices(hz(s), d, vowel, n, a, r, k), at, g)
def layers(m, levels, name, groups, loop=True, **k):
    """Writes the whole piece and, for the game, one file for each group of instruments, all of one length and in step."""
    x = m.render(levels); top = np.abs(x).max()
    for g, buses in groups.items():
        y = sum(m.stem[b] for b in buses if b in m.stem); y = high(np.concatenate([y, y], 1), 34)[:, y.shape[1]:] if loop else high(y, 34)
        y = np.tanh(y / top * 1.7) * .8; wavfile.write(f'{OUT}/{name}_{g}.wav', SR, (y.T * 32767).astype(np.int16))
    return finish(x, f'{OUT}/{name}.wav', loop=loop, drive=1.7, peak=.9, **k)

# ================================================================ action
def drums():
    """After 'Echoes of Battle Drums', bar for bar: 140 beats a minute, its strokes, its two emptinesses, its last charge. Drums and a conch, no more."""
    q = 60 / 140 / 4; B = 16 * q; m = Mix(61 * B + 4); beat(m, 'echoes', range(61), .2, q, 1, follow=.8)
    for b, d, s, g in ((33, 3.0, 0, 1), (36, 3.2, -5, .7), (42, 3.0, 0, .9), (46, 2.8, 0, 1), (56, 4.5, 0, 1)): call(m, .2 + b * B + 4 * q, d, s, g)
    roll(m, .2 + 47 * B, 16, q); m.add('big', big(1.3, 1.6, 1.5), .2 + 56 * B, 1.3)
    return finish(m.render({'big': (-14, .28), 'dhol': (-19, .15), 'tabla': (-16, .12), 'clap': (-34, .4), 'conch': (-21, .9)}), f'{OUT}/drums.wav', drive=2.0, peak=.9, fade=3)
def battle():
    """Fights. 32 bars of the same model, put together to loop: attack, thinning, attack, charge; one dead stop in the middle. Hindolam.
    Layer 'fight' = the drums. Layer 'boss' = conch, war horns, voices, flute and a second row of war drums."""
    q = 60 / 140 / 4; B = 16 * q; m = Mix(32 * B, True); at = lambda b, s=0: b * B + s * q
    seq = list(range(4, 19)) + [23] + list(range(24, 32)) + list(range(48, 56))
    beat(m, 'echoes', seq[:15], 0, q, 1, follow=.3); beat(m, 'echoes', seq[16:], at(16), q, 1, follow=.3)
    m.add('big', big(1.2, 1.2, .12), at(15)); m.add('dhol', dhol_hit(True, 1), at(15)); tab(m, '---- ---- TeTeDhaTe DhaDhaDhaDha', at(15), 4 * q, 1.2)
    for b in (0, 8, 16, 24): m.add('big2', big(1.2, 1.7, 1.2), at(b), 1.2); call(m, at(b), 2.6, 0 if b % 16 == 0 else 7, .9)
    for b in range(32):
        if b == 15: continue
        for s in (0, 3, 8, 10, 12) if b < 24 else (0, 4, 8, 12, 14): m.add('big2', big(.8, 1.35, .4), at(b, s) + J(.003))
        if b % 4 == 3:
            for s in range(8): m.add('big2', big(.4 + .07 * s, .8, .15), at(b, 8 + s))
    low = [(0, 8, 1), (3, 4, .8), (0, 4, .8), (-2, 8, .9), (-4, 4, .85), (0, 4, .9)]
    for b in (0, 2, 4, 6, 16, 18, 20, 22): horns(m, low, at(b), q, .8, SA, True)
    top = [(12, 12, 1), (10, 4, .8), (8, 8, .9), (10, 8, .9), (12, 24, 1), (None, 8, 0), (15, 12, 1), (12, 4, .8), (10, 8, .9), (8, 8, .9), (5, 24, .95), (None, 8, 0)]
    horns(m, top, at(24), q, .8, SA); blow(m, top, at(24), q, 1.2)
    blow(m, [(12, 12, .9), (15, 4, 0), (17, 16, 0), (15, 8, .9), (12, 24, 0), (10, 4, .85), (8, 4, 0), (10, 8, .85), (12, 32, 0)], at(8), q)
    for b in (0, 4, 8, 16, 20, 24, 28): chant(m, ((-12, 1), (0, 1), (7 if b < 24 else 12, .6)), at(b) - .05, 4 * B + .3, 'o' if b < 24 else 'a', 1)
    return layers(m, {'big': (-14.5, .22), 'dhol': (-19, .12), 'tabla': (-15, .1), 'clap': (-33, .4), 'big2': (-18, .3), 'conch': (-23, .8), 'horns': (-23, .5), 'flute': (-20, .45), 'voices': (-24, .6)}, 'battle',
                  {'fight': ('big', 'dhol', 'tabla', 'clap'), 'boss': ('big2', 'conch', 'horns', 'flute', 'voices')})
T1 = [(None, 4, 0), (7, 2, .8), (9, 1, 0), (7, 5, 0), (7, 4, .75), (None, 6, 0), (10, 6, .85), (7, 4, 0), (12, 6, .9), (10, 2, 0), (9, 4, .8), (12, 4, 0), (12, 4, .85), (15, 6, 0), (14, 6, 0)]
T2 = [(15, 14, 1), (7, 2, .8), (7, 2, .8), (12, 7, .95), (17, 7, 1), (15, 14, .95), (12, 2, .8), (7, 4, .8), (12, 1, .8), (17, 5, .95), (15, 4, 0), (14, 2, 0)]
T3 = [(15, 14, 1), (12, 2, .8), (7, 10, .9), (12, 6, .95), (9, 13, .95), (17, 3, .9), (15, 11, 1), (14, 5, 0)]
GROUND = (0, 3, 5, 0)
def _wave(m, at, q, tune, k):
    """Four bars of the tune: k 1 = flute, 2 = flute and voices, 3 = flute, horns and full voices."""
    blow(m, tune, at, q, (0, .8, .9, 1.2)[k])
    if k == 3: horns(m, tune, at, q, .9, SA)
    for i, r in enumerate(GROUND):
        if k >= 2: chant(m, ((r - 12, 1), (r, .9), (r + 7 if r != 5 else 12, .6 if k == 3 else .3)), at + i * 16 * q - .06, 16 * q + .35, 'm' if k == 2 else 'a', 1 if k == 3 else .7, .15, .4)
def war():
    """After 'War Epic', bar for bar: 110 beats a minute, its strokes on our drums, its three waves with a held bar between, the outline of its tune on
    flute, then horns. Kharaharapriya. Also written: war_loop, the full wave alone, sixteen bars that repeat."""
    q = 60 / 110 / 4; B = 16 * q; m = Mix(53 * B + 3); at = lambda b, s=0: .2 + b * B + s * q
    beat(m, 'war', range(53), .2, q, 1, follow=.9)
    for b, tune, k in ((0, T1, 1), (4, T1, 1), (9, T1, 1), (13, T1, 2), (17, T1, 2), (21, T1, 2), (26, T2, 3), (30, T3, 3), (34, T2, 3), (38, T3, 3), (43, T1, 1), (47, T1, 1)): _wave(m, at(b), q, tune, k)
    for b in (8, 25, 42, 51): m.add('big', big(1.2, 1.6, 1.3), at(b), 1.1); call(m, at(b, 1), 2.0, 0, .9)
    roll(m, at(25, 4), 12, q)
    lv = {'big': (-14.5, .25), 'dhol': (-19, .13), 'tabla': (-16, .1), 'clap': (-34, .4), 'flute': (-19, .5), 'horns': (-22, .5), 'voices': (-23.5, .6), 'conch': (-21, .8)}
    finish(m.render(lv), f'{OUT}/war.wav', drive=1.9, peak=.9, fade=3)
    m = Mix(16 * B, True); beat(m, 'war', [26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41], 0, q, 1, follow=.3)
    for i, t in enumerate((T2, T3, T2, T3)): _wave(m, i * 4 * B, q, t, 2 if i < 2 else 3)
    roll(m, 15 * B + 8 * q, 8, q); call(m, 0, 2.2)
    return finish(m.render(lv), f'{OUT}/war_loop.wav', loop=True, drive=1.9, peak=.9)
def foot():
    """Nobody can lift Angada's foot. Nattai, 80 beats a minute. Four layers of 24 seconds that run in step; the game opens one more with every
    rakshasa who fails: 0 voices and a heartbeat, 1 walking drums, 2 racing tabla and dark horns, 3 Angada's theme. Then foot_end, the last blow."""
    b = 60 / 80; C = 8 * b; n = 4 * C; m = Mix(n, True); q = b / 4
    A = [(7, 1, 1), (11, .5, 0), (12, 2.5, 0), (11, .5, .85), (7, 3.5, 0), (5, 1, .85), (7, .5, .75), (11, .5, 0), (7, 1, 0), (5, .5, .8), (4, .5, 0), (5, .5, 0), (3, 1.5, 0), (0, .5, .75), (3, .5, .75), (5, 1, 0)]
    Z = [(7, 1, 1), (11, .5, 0), (12, 1.5, .95), (15, 1, .9), (17, 1.5, 1), (16, .5, 0), (17, .5, 0), (15, 1.5, 0), (12, 1, .95), (11, .5, .8), (7, 1, 0), (5, .5, .8), (4, .5, 0), (5, .5, 0), (3, 1, 0), (7, .5, .9), (11, .5, .9), (12, 2, 1)]
    for c in range(4):
        m.add('heart', big(1.1, 1.7, 1.3), c * C); m.add('heart', big(.7, 1.6, 1), c * C + 4.5 * b); chant(m, ((-12, 1), (-5, .5)), c * C - .3, C + 1.2, 'm', 1, .9, 1)
        for h in (0, 1):
            tab(m, 'Dha--- Ge-Na- Tun--- Ge-TeTe', c * C + h * 4 * b, b, .8, 'walk', TUNE * .84) if h == 0 else tab(m, 'Ta--- Ge-Na- Dhin-Na- DhaGeTeTe', c * C + 4 * b, b, .85, 'walk', TUNE * .84)
            for x in (0, 1.5, 2.75): m.add('walk', big(.7, 1.1, .4)[0], c * C + (h * 4 + x) * b, .5)
            tab(m, ('Dha!TeTeDhaTeTeGeTe Dha!TeDhaGeNaTeTeTe Dha!TiRaKiTaDhaTeTe Dhin!TeTeDhaTiRaKiTa', 'Ta!TeTeDhaTeTeGeTe Dha!GeTeTeDhaTeTeTe Dha!TiRaKiTaDhaTeTe Dhin!DhaTeTeDhaGeNaGe')[h], c * C + h * 4 * b, b, 1.1)
            for x in (0, .75, 1.5, 2.5, 3): m.add('race', big(.85, 1.0, .3), c * C + (h * 4 + x) * b); m.add('race', dhol_hit(x in (0, 1.5), .8), c * C + (h * 4 + x) * b, .5)
        horns(m, [(0, 1.5, 1), (0, .5, .7), (5, .5, .9), (3, 2.5, .95), (-1, .5, .8), (0, .5, .8), (-5, .5, .75), (-1, .5, .8), (0, 1, .9)], c * C, b, .8, SA, True)
    blow(m, A + Z, 0, b, 1.2); m.bus['theme'] = m.bus.pop('flute')
    h0 = m.bus.pop('horns'); horns(m, A + Z, 0, b, .8, SA); m.bus['tune_horns'] = m.bus.pop('horns'); m.bus['horns'] = h0; call(m, 0, 4, 0, 1); call(m, 2 * C, 4, 0, 1)
    v0 = m.bus.pop('voices'); 
    for c in (0, 2): chant(m, ((-12, 1), (0, 1), (7, .7), (12, .4)), c * C - .1, 2 * C + .4, 'a', 1, .3, .6)
    m.bus['full'] = m.bus.pop('voices'); m.bus['voices'] = v0
    lv = {'heart': (-19, .5), 'voices': (-24, .8), 'walk': (-20, .2), 'tabla': (-16, .12), 'race': (-17, .25), 'horns': (-23, .5), 'theme': (-18, .5), 'tune_horns': (-22, .5), 'full': (-23, .7), 'conch': (-23, .9)}
    G = {'0': ('heart', 'voices'), '1': ('walk',), '2': ('tabla', 'race', 'horns'), '3': ('theme', 'tune_horns', 'full', 'conch')}
    layers(m, lv, 'foot', G); stems = {k: sum(m.stem[x] for x in v) for k, v in G.items()}
    e = Mix(9); 
    for r in range(3): tab(e, 'Dha!TeTeDhaTeTeGeNa Dha!---', r * 2 * b * .75, b * .75, 1.2) if r < 2 else tab(e, 'Dha!TeTeDhaTeTeGeNa', r * 2 * b * .75, b * .75, 1.2)
    for r in range(3): e.add('big', big(1, 1.1, .3), r * 1.5 * b); e.add('big', big(1.1, 1.2, .3), (r * 1.5 + .75) * b)
    z = 3.75 * b; e.add('big', big(1.4, 1.9, 2.2), z, 1.6); call(e, z, 4.2, 0, 1); chant(e, ((-12, 1), (0, 1), (7, .6)), z, 5, 'a', 1, .05, 3.5); e.add('bell', bell(SA, 5, 1), z)
    end = e.render({'big': (-14, .5), 'tabla': (-15, .15), 'conch': (-19, .9), 'voices': (-24, .8), 'bell': (-30, .6)}); finish(end, f'{OUT}/foot_end.wav', drive=1.7, peak=.9, fade=3)
    # to listen to: the whole scene in one go
    N = m.n; w = np.zeros((2, 3 * N + end.shape[1]))
    for k, st in (('0', 0), ('1', N // 2), ('2', N), ('3', 2 * N)): w[:, st:3 * N] += np.tile(stems[k], 3)[:, st:3 * N]
    w[:, 3 * N:] += end; return finish(w, f'{OUT}/foot_whole.wav', drive=1.7, peak=.9, fade=3)
def near():
    """The rakshasas are near. Pantuvarali in a limping seven, 3+2+2: low drums, dark horns, closed voices. Loops."""
    u = .29; C = 7 * u; m = Mix(24 * C, True)
    fig = [[(0, 3, .9), (1, 4, .8)], [(4, 3, .9), (1, 2, .8), (0, 2, .8)], [(-1, 7, .85)], [(0, 7, .8)]]
    for c in range(24):
        for x, v in ((0, 1), (3, .6), (5, .65)): m.add('big', big(v, 1.5, .8), (c * 7 + x) * u)
        tab(m, 'Ge--Ge-Te' if c % 2 else 'Ge--Tun-Ge', c * C, C, .75, 'walk', TUNE * .8)
        if c >= 8: horns(m, fig[c % 4], c * C, u, 1 if c < 20 else .7, SA / 2 if c % 8 < 4 else SA, True)
    for c in (0, 4, 8, 12, 16, 20): chant(m, ((-12, 1), (-11 if c % 8 == 4 else -5, .4)), c * C - .3, 4 * C + 1, 'm', 1, 1, 1)
    return finish(m.render({'big': (-20, .5), 'walk': (-23, .3), 'horns': (-23, .7), 'voices': (-23, .8)}), f'{OUT}/near.wav', loop=True)

# ================================================================ serene
def _drone(m, n, k): drone(m, n - .01, n / k, n / k / 4)
def jungle():
    """Kishkindha at peace. Mohanam, 72 beats a minute, flute; a few light strings answer; hardly any drum. Loops."""
    b = 60 / 72; n = 80 * b; m = Mix(n, True); _drone(m, n, 18); at = lambda c, x=0: (c * 8 + x) * b
    f0 = [(4, 1.5, .85), (7, .5, 0), (9, 1, 0), (12, 3, 0), (9, 1, .8), (7, 1, 0)]; f1 = [(9, .5, .75), (7, .5, 0), (4, 2, 0), (2, 1, .7), (4, 2, 0)]
    f4 = [(7, .5, .85), (9, .5, 0), (12, 1.5, 0), (14, .5, .85), (16, 3, 0), (14, 1, .85), (12, 1, 0)]; f5 = [(14, .5, .85), (12, .5, 0), (9, 1, 0), (7, .5, .75), (9, .5, 0), (12, 4, 0)]
    f9 = [(9, .5, .8), (7, .5, 0), (4, 1, 0), (2, 1, .75), (4, .5, 0), (2, .5, 0), (0, 3, 0)]; f7 = [(0, .5, .7), (2, .5, 0), (4, 1, 0), (7, 1, .75), (4, .5, 0), (7, .5, 0), (9, 3, 0)]
    for c, x in ((0, f0), (1, f1), (4, f4), (5, f5), (7, f7), (8, f0), (9, f9)): blow(m, x, at(c), b, pan=.6)
    for c, x in ((2, [(4, 1, .7), (7, 1, .6), (9, 4, 0)]), (3, [(7, 1, .65), (4, 1, 0), (2, 1, .6), (0, 4, 0)]), (6, [(12, 1, .7), (9, 1, .6), (7, 1, 0), (4, 1, .6), (7, 3, 0)])): strings(m, x, at(c), b)
    for c in (1, 5, 9): m.add('side', side_strings(SA * 2, .4), at(c, 7), 1, .3)
    for c in range(4, 10): tab(m, 'Tun- -- Te- Na- Ge- -- Tin- --', at(c), b, .55); m.add('ting', manjira(.35), at(c), 1, .7)
    return finish(m.render({'flute': (-18, .6), 'strings': (-25, .4), 'side': (-34, .5), 'tabla': (-31, .3), 'ting': (-44, .8), 'tanpura': (-30, .4)}), f'{OUT}/jungle.wav', loop=True)
def beach():
    """Calm sea. Hamsadhwani, 92 beats a minute, an easy light tabla; the santoor glitters like water, the flute strolls. Loops."""
    b = 60 / 92; n = 96 * b; m = Mix(n, True); _drone(m, n, 17); at = lambda c, x=0: (c * 8 + x) * b
    for c in range(12):
        for k, x in enumerate((0, 4, 7, 11, 12, 11, 7, 4) if c % 2 == 0 else (0, 4, 7, 12, 14, 12, 11, 7)): m.add('santoor', santoor(hz(x, SA * 4), .4 + .25 * (k == 0)), at(c, 4 * (c % 2) + k * .5 + (.08 if k % 2 else 0)) + J(), 1, .2 + .08 * k)
        if c % 2 == 0: strings(m, [(0, 1, .7), (4, .5, .5), (7, 2.5, .6)], at(c), b)
        if c >= 2:
            for h in (0, 4): tab(m, 'Dha-Ge Na-Te Na-Ke Dhin-Na', at(c, h), b, .7)
            m.add('ting', manjira(.4), at(c, 2), 1, .7)
    fl = {3: [(None, 4, 0), (7, 1, .75), (11, 1, 0), (12, 2, 0)], 4: [(12, 2, .85), (14, .5, 0), (16, 2.5, 0), (14, 1, .8), (12, 1, 0), (11, 1, 0)], 5: [(12, 1, .8), (11, .5, 0), (7, 3.5, 0), (4, .5, .75), (7, .5, 0), (11, 1, 0)],
          6: [(12, 3, .85), (11, .5, .8), (7, .5, 0), (4, 1, 0), (2, 2, 0)], 7: [(4, .5, .75), (7, .5, 0), (11, .5, 0), (12, 4.5, 0)], 8: [(16, 1.5, .9), (19, .5, 0), (16, 1, 0), (14, 1, .85), (16, .5, 0), (14, .5, 0), (12, 2, 0)],
          9: [(11, 1, .8), (12, .5, 0), (14, 3.5, 0), (12, 1, .8), (11, 1, 0)], 10: [(7, 1.5, .8), (11, .5, 0), (12, 2, 0), (11, .5, .8), (7, .5, 0), (4, 2, 0)], 11: [(2, .5, .7), (4, .5, 0), (2, 1, 0), (0, 4, 0)]}
    for c, x in fl.items(): blow(m, x, at(c), b, pan=.62)
    return finish(m.render({'flute': (-18, .5), 'strings': (-26, .3), 'santoor': (-27, .5), 'tabla': (-25, .2), 'ting': (-41, .7), 'tanpura': (-32, .4)}), f'{OUT}/beach.wav', loop=True)
ARABHI = [(7, 1, .9), (9, .5, 0), (12, 2.5, 0), (11, .5, .7), (9, .5, 0), (7, 3, 0), (5, 1, .75), (7, .5, .65), (9, .5, 0), (7, 1, 0), (5, .5, .7), (4, .5, 0), (2, 2, 0), (0, .5, .65), (2, .5, .65), (5, 1, 0),
          (7, 1, .9), (9, .5, 0), (12, 1.5, .85), (14, 1, .8), (17, 1.5, .95), (16, .5, 0), (14, 2, 0), (12, 1, .8), (11, .5, 0), (9, .5, 0), (7, 1, .75), (5, .5, .65), (4, .5, 0), (2, 1, 0), (0, 3, .85)]
def angada():
    """Angada's theme: Pa Dha Sa'. Arabhi, Adi tala, 84 beats a minute. The flute alone, then with a walking drum. Loops."""
    b = 60 / 84; n = 72 * b; m = Mix(n, True); _drone(m, n, 14)
    blow(m, ARABHI, 0, b); blow(m, ARABHI, 36 * b, b, 1.1)
    for c in range(4): tab(m, 'Dha--- ---- Na--- Ge--Te Tun--- ---- Na--Te Ge-Na-', (36 + c * 8) * b, b, .75, 'tabla', TUNE * .84)
    for x in (15, 32, 68): m.add('side', side_strings(SA * 2, .4), x * b, 1, .35)
    return finish(m.render({'flute': (-18, .55), 'side': (-33, .5), 'tabla': (-27, .25), 'tanpura': (-29, .4)}), f'{OUT}/angada.wav', loop=True)
def rest():
    """A resting place, after the Om. Mohanam without a beat: flute, two light string answers, closed voices far away. Loops with a long silence."""
    n = 44; m = Mix(n, True); _drone(m, n, 12)
    blow(m, [(0, 1.2, .7), (2, .5, 0), (4, 2.8, 0), (None, .8, 0), (2, .5, .7), (4, .5, 0), (7, .7, 0), (9, .5, 0), (7, 3.2, 0)], 1, 1); strings(m, [(7, .6, .6), (9, .6, .55), (12, 3, 0)], 12.5, 1)
    blow(m, [(7, .6, .75), (9, .6, 0), (12, 2.6, 0), (9, .5, .7), (7, .5, 0), (4, 2.6, 0)], 17, 1); strings(m, [(4, .6, .55), (2, .6, 0), (0, 3, 0)], 25, 1)
    blow(m, [(7, .6, .6), (4, .6, 0), (2, .8, 0), (0, 4.5, 0)], 29.5, 1); chant(m, ((0, 1), (7, .4)), 6, 12, 'm', 1, 3, 4, 6); chant(m, ((0, 1), (7, .4)), 23, 13, 'm', 1, 3, 5, 6)
    return finish(m.render({'flute': (-20, .7), 'strings': (-27, .5), 'voices': (-31, .8), 'tanpura': (-30, .4)}), f'{OUT}/rest.wav', loop=True)
def rama():
    """Rama. Near silence: one low flute over the tanpura, Madhyamavati, the raga that ends a concert with a blessing. No drum. Loops."""
    n = 48; m = Mix(n, True); _drone(m, n, 12)
    blow(m, [(0, 3, .6), (2, 1, 0), (5, 3.5, 0), (2, 1, .55), (0, 3, 0)], 3, 1, base=SA * 2, pan=.5); blow(m, [(5, 1.2, .6), (7, 4, 0), (10, 1.2, .6), (7, 1.2, 0), (5, 3.5, 0)], 17.5, 1, pan=.5); blow(m, [(7, 1, .55), (5, 1, 0), (2, 2.5, 0), (0, 5.5, .55)], 33, 1, pan=.5)
    return finish(m.render({'flute': (-23, .8), 'tanpura': (-28, .45)}), f'{OUT}/rama.wav', loop=True)
def grief():
    """Mourning. Shivaranjani, no beat: the flute, closed voices, long silences. Loops."""
    n = 50; m = Mix(n, True); _drone(m, n, 12)
    blow(m, [(7, 2, .7), (9, .5, 0), (7, 1, 0), (3, 3.5, 0), (2, .8, .6), (0, 3, 0)], 2, 1); blow(m, [(0, .8, .6), (2, .8, 0), (3, 1.2, 0), (7, 3.5, 0), (9, .6, .65), (12, 3, 0)], 16, 1); blow(m, [(12, 1, .7), (9, .8, 0), (7, 1.6, 0), (3, 2, 0), (2, 1.2, 0), (0, 5, 0)], 29.5, 1)
    chant(m, ((-12, .7), (0, 1), (3, .35)), 9, 14, 'm', 1, 4, 5, 6); chant(m, ((-12, .7), (0, 1), (7, .3)), 28, 16, 'm', 1, 4, 6, 6)
    return finish(m.render({'flute': (-20, .8), 'voices': (-27, .9), 'tanpura': (-32, .4)}), f'{OUT}/grief.wav', loop=True)
def ravana():
    """Ravana. Shubhapantuvarali, low and proud: a deep flute, closed voices, one far drum. No beat, no strings. Loops."""
    n = 52; m = Mix(n, True); _drone(m, n, 11)
    for t, s in ((2, [(0, 2.5, .9), (-1, .8, 0), (1, .6, 0), (0, 3, 0)]), (13, [(3, .6, .8), (6, .8, 0), (7, 3.2, 0), (8, .7, .85), (7, .6, 0), (6, 2, 0)]), (26, [(7, .8, .9), (8, .6, 0), (11, 1, 0), (12, 3.4, 0), (11, .6, .85), (8, .6, 0), (7, 2, 0)]), (38, [(6, .8, .8), (3, 1.2, 0), (1, 1.8, 0), (0, 5, 0)])):
        blow(m, s, t, 1, base=SA, pan=.5); m.add('big', big(1, 1.9, 1.8), t); horns(m, [s[-1][:1] + (4, .7)], t + sum(x[1] for x in s) - s[-1][1], 1, 1, SA / 2, True)
    for t in (0, 13, 26, 39): chant(m, ((-12, 1), (-11 if t == 13 else -5, .4)), t, 14, 'm', 1, 3, 3, 6)
    return finish(m.render({'flute': (-18, .7), 'horns': (-26, .8), 'big': (-24, .9), 'voices': (-23, .8), 'tanpura': (-34, .5)}), f'{OUT}/ravana.wav', loop=True)
ALL = dict(drums=drums, battle=battle, war=war, foot=foot, near=near, jungle=jungle, beach=beach, angada=angada, rest=rest, rama=rama, grief=grief, ravana=ravana)
if __name__ == '__main__':
    for k in sys.argv[2:] or ALL: ALL[k](); print(k, 'done')
