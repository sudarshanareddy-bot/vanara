## Prints the whole game as one story, in the order of play: what every level says, scene by scene.
## python3 tools/read_game.py [folder]   one text per chapter (default /tmp/read_game)
import json, os, re, sys
S = 'slice/'
out = sys.argv[1] if len(sys.argv) > 1 else '/tmp/read_game'
os.makedirs(out, exist_ok=True)
src = open(S + 'chapters.gd').read()
people = json.load(open(S + 'stories/people.json'))
WORDS = {'says', 'lines', 'cues', 'text', 'why', 'what', 'asks', 'calls', 'cries', 'shouts', 'thanks', 'call', 'intro', 'answer', 'home', 'there', 'rest', 'lift', 'slow', 'lost', 'scolds', 'named', 'clay', 'through', 'right', 'waits', 'late', 'shows', 'days', 'begin', 'more', 'note', 'fails', 'learns', 'lore'}


def name(w):
    p = people.get(w) if isinstance(w, str) else None
    return p.get('name', w) if isinstance(p, dict) else str(w)


def said(o, key='', who=''):
    r = []
    if isinstance(o, dict):
        if key == 'shots' or 'secs' in o:
            s = o.get('says')
            if isinstance(s, list) and len(s) == 2 and all(isinstance(x, str) for x in s):
                r.append('  %s: %s' % (name(s[0]), s[1]))
            elif isinstance(s, str) and s:
                r.append('  %s: %s' % (name(o.get('speaker', '?')), s))
            for k, v in o.items():
                if k not in ('says', 'do', 'speaker'):
                    r += said(v, k)
            return r
        for f in o.get('plays', []) if isinstance(o.get('plays'), list) else []:
            r += said(json.load(open(S + 'stories/scenes/%s.json' % f)).get('shots', []), 'shots')
        for k, v in o.items():
            if k in ('title', 'goal', 'id', 'type', 'about', 'cast', 'do'):
                continue
            r += said(v, k, o.get('who', ''))
    elif isinstance(o, list):
        if len(o) >= 4 and o[1] == 'says' and isinstance(o[3], str):
            r.append('  %s: %s' % (name(o[2]), o[3]))
        elif len(o) >= 2 and all(isinstance(x, str) for x in o[:2]) and ' ' in o[1] and ' ' not in o[0]:
            r.append('  %s: %s' % (name(o[0]), o[1]))
        else:
            for v in o:
                r += said(v, key, who)
    elif isinstance(o, str) and ' ' in o and (key in WORDS or key.isdigit()) and not re.match(r'(done|said|camp|stage):', o):
        r.append('  (%s) %s%s' % (key, name(who) + ': ' if who else '', o))
    return r


def level(p):
    d = json.load(open(S + 'levels/%s.json' % p))
    f = S + 'stories/%s.json' % d.get('story', p)
    st = json.load(open(f)) if os.path.exists(f) else {}
    r = ['', '#### file ' + p, 'INTRO: ' + d.get('intro', ''), 'LEVEL GOAL: ' + d.get('goal', '')]
    tasks = d.get('tasks', []) + ([dict(d['boss'], id='boss', type='boss')] if isinstance(d.get('boss'), dict) and d['boss'] else [])
    ids = {t.get('id'): i for i, t in enumerate(tasks)}
    places = {}
    loose = [('talk', t) for t in st.get('talks', [])] + [('call', b) for b in st.get('barks', [])] + [('card', c) for c in st.get('earned', [])]
    where = {}
    for _ in range(4):
        for kind, t in loose:
            at = [where.get(id(t), -1)]
            for w in t.get('when', []):
                m = re.match(r'(done|camp|stage|said|step|at|in|near):(\w+)', w)
                if m:
                    at.append(ids.get(m[2], -1))
                    at += [where.get(id(x), -1) for k, x in loose if x.get('id') == m[2] and m[1] == 'said']
            where[id(t)] = max(at)
    for i, t in enumerate(tasks):
        if t.get('say') and t['type'] == 'talk':
            for k, x in loose:
                if x.get('id') == t['say']:
                    where[id(x)] = i
    for kind, t in loose:
        places.setdefault(where[id(t)], []).append((kind, t))

    def put(i):
        for kind, t in places.get(i, []):
            r.append(' <%s %s when %s>' % (kind, t.get('id', t.get('card')), ','.join(t.get('when', []))))
            if kind == 'call':
                r.append('  %s: %s' % (name(t.get('who')), t.get('says')))
            else:
                r.extend(said({k: v for k, v in t.items() if k != 'when'}))
    put(-1)
    for i, t in enumerate(tasks):
        r.append('[%s %s%s] %s | %s%s' % (t.get('type'), t.get('id'), '' if t.get('main') or t['type'] == 'boss' else ', side', t.get('title', ''), t.get('goal', ''), ' (after %s)' % t['after'] if t.get('after') else ''))
        r += said(t)
        put(i)
    for k in d:
        if k not in ('tasks', 'boss', 'ending', 'intro', 'goal', 'name', 'source'):
            x = said(d[k], k)
            if x:
                r += ['OTHER ' + k] + x
    for k in st:
        if k not in ('talks', 'barks', 'earned', 'about', 'cast'):
            x = said(st[k], k)
            if x:
                r += ['STORY ' + k] + x
    r.append('ENDING: ' + json.dumps({k: v for k, v in d.get('ending', {}).items() if v}, ensure_ascii=False))
    return r


for n, ch in enumerate(re.split(r'\n\t\{"name": ', src)[1:], 1):
    r = ['# Chapter %d %s' % (n, ch.split('"')[1])]
    r += ['TALE: ' + re.search(r'"tale": "(.*?)",\n', ch)[1]]
    for l, ps in re.findall(r'\{"name": "([^"]+)", "parts": \[(.*?)\]', ch):
        r += ['', '## ' + l]
        for p in re.findall(r'"(\w+)"', ps):
            r += level(p)
    open('%s/ch%02d.txt' % (out, n), 'w').write('\n'.join(r) + '\n')
    print('ch%02d' % n, len(' '.join(r).split()), 'words')
