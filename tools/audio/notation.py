"""Reads written Indian music and plays it: python3 tools/audio/notation.py piece.txt out.wav
How to write it: .claude/skills/indian-music/SKILL.md."""
import re, sys, numpy as np
from instruments import *
from tabla import perform, BOL
TAAL = {'teental': (4, 4, 4, 4), 'tintal': (4, 4, 4, 4), 'jhaptal': (2, 3, 2, 3), 'rupak': (3, 2, 2), 'ektal': (2,) * 6, 'keherwa': (4, 4), 'dadra': (3, 3), 'adi': (4, 2, 2)}
SWARA = {'S': 0, 'r': 1, 'R': 2, 'g': 3, 'G': 4, 'm': 5, 'M': 6, 'P': 7, 'd': 8, 'D': 9, 'n': 10, 'N': 11}
_syl = sorted(BOL, key=len, reverse=True)
class Mistake(Exception): pass
def split_bols(word):
    """'DhaTeTeDha' -> dha te te dha; '-' holds; '!' after a stroke makes it louder."""
    out = []; w = word.lower(); i = 0
    while i < len(w):
        if w[i] in '-s': out.append(['-', 1]); i += 1; continue
        if w[i] == '!' and out: out[-1][1] = 1.25; i += 1; continue
        b = next((b for b in _syl if w.startswith(b, i)), None)
        if not b: raise Mistake(f'I do not know the stroke at "{word[i:]}" in "{word}"')
        i += len(b); out.append([b, 1])
    for k in range(2, len(out)):   # the last stroke of tirakita is a closed one
        if out[k][0] == 'ta' and out[k - 1][0] in ('ki', 'ke'): out[k][0] = 'te'
    return out
KHALI = {'dha': 'ta', 'dhin': 'tin', 'dhi': 'tin', 'ge': 'ke', 'ga': 'ke', 'dhet': 'te'}
def split_swaras(word):
    """'PD' = two notes in one beat; S' high, S, low; (D)P = P touched from D; P~D = slide; '-' holds."""
    out = []; i = 0; kan = None; slide = False
    while i < len(word):
        c = word[i]
        if c == '-': out.append(['-', 0, None]); i += 1
        elif c == '~': slide = True; i += 1
        elif c == '(':
            j = word.index(')', i); kan = split_swaras(word[i + 1:j])[0][1]; i = j + 1
        elif c in SWARA:
            s = SWARA[c]; i += 1
            while i < len(word) and word[i] in "',": s += 12 if word[i] == "'" else -12; i += 1
            out.append(['~' if slide else 'n', s, kan]); kan = None; slide = False
        else: raise Mistake(f'I do not know the note "{c}" in "{word}"')
    return out
def read(text):
    """-> dict(instrument, taal, events, seconds, beats). events: strokes (t, bol, loud) or notes (t, length, semitone, loud; 0 = slide)."""
    head = {'instrument': 'tabla', 'taal': '', 'speed': '80', 'loud': '1'}; rows = []
    for raw_line in text.splitlines():
        l = raw_line.split('#')[0].strip()
        if not l or re.fullmatch(r'[xX+\d\s|]+', l): continue                     # the row of taal signs under a line
        k = re.fullmatch(r'(instrument|taal|speed|loud)\s*:\s*(.+)', l, re.I)
        if k: head[k[1].lower()] = k[2].strip().lower(); 
        else: rows.append((l, head['speed'], head['loud']))
    drum = head['instrument'] == 'tabla'; t = 0.0; beat = 0; ev = []; sections = {}
    # a speed "80>100" grows over all the lines that share it
    size = {}
    def beats(l):
        n = 1; m = re.search(r'\sx(\d+)$', l); 
        if m: n = int(m[1]); l = l[:m.start()]
        kh = l.lower().startswith('khali:'); l = l[6:] if kh else l
        return [w for w in l.replace('|', ' ').split()] * n, kh
    for l, sp, _ in rows: size[sp] = size.get(sp, 0) + len(beats(l)[0])
    done = {}
    for l, sp, lo in rows:
        ws, kh = beats(l); a, _, b = sp.partition('>'); a = float(a); b = float(b or a)
        la, _, lb = lo.partition('>'); la = float(la); lb = float(lb or la)
        for wi, w in enumerate(ws):
            k = done.get(sp, 0); done[sp] = k + 1; d = 60 / (a + (b - a) * k / max(1, size[sp] - 1)); v = la + (lb - la) * wi / max(1, len(ws) - 1)
            parts = split_bols(w) if drum else split_swaras(w); u = d / len(parts)
            for i, p in enumerate(parts):
                if drum:
                    if p[0] != '-': ev.append((t + i * u, KHALI.get(p[0], p[0]) if kh else p[0], v * p[1] * (1.0 if i == 0 else .86 if i * 2 == len(parts) else .74)))
                elif p[0] == '-':
                    if ev and t + i * u - (ev[-1][0] + ev[-1][1]) < .01: ev[-1][1] += u
                else:
                    if p[2] is not None: ev.append([t + i * u, min(.07, u * .3), p[2], v * .8]); ev.append([t + i * u + min(.07, u * .3), u - min(.07, u * .3), p[1], 0])
                    else: ev.append([t + i * u, u, p[1], 0 if p[0] == '~' else v * (1 if i == 0 else .85)])
            t += d; beat += 1
    if head['taal']:
        if head['taal'] not in TAAL: raise Mistake(f'I do not know the taal "{head["taal"]}"; I know ' + ', '.join(TAAL))
        n = sum(TAAL[head['taal']]); 
        if beat % n not in (0, 1): print(f'Note: {beat} beats are not whole rounds of {head["taal"]} ({n}); {beat % n} are left over.')
    return dict(head, events=ev, seconds=t, beats=beat)
def play_text(text, tail=2.5, base=None):
    r = read(text); n = r['seconds'] + tail
    if r['instrument'] == 'tabla': return perform(r['events'], n), r
    x = np.zeros((2, int(SR * n) + SR)); ev = r['events']
    if r['instrument'] == 'flute':
        y = bansuri([(a + .3, d, s, v or .75, .09 if v else min(.22, d * .5)) for a, d, s, v in ev], n + .3, base or SA * 2)[int(.3 * SR):]; x[:, :len(y)] = y
    elif r['instrument'] in ('strings', 'veena'):
        y, t0 = vina([(a, d, s, v * .7) for a, d, s, v in ev], tail, base or SA); i = int(t0 * SR); y = y[:x.shape[1] - i]; x[:, i:i + len(y)] = y
    else: raise Mistake('instrument must be tabla, flute or strings')
    return x, r
def room(x, wet=.2, name='out.wav', **k):
    ir = room_ir(); from scipy.signal import fftconvolve
    return finish(np.stack([x[c] + wet * fftconvolve(x[c], ir[c])[:x.shape[1]] for c in (0, 1)]), name, **k)
if __name__ == '__main__':
    try: x, r = play_text(open(sys.argv[1]).read())
    except Mistake as e: sys.exit(str(e))
    room(x, name=sys.argv[2]); print(r['instrument'], r['taal'], r['beats'], 'beats', len(r['events']), 'strokes or notes', round(r['seconds'], 1), 'seconds')
