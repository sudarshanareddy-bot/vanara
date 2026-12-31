#!/usr/bin/env python3
"""tools/how_odd.py [log files]: reads HOW lines (EXTRA="--blocky old-world howlog" tools/check.sh ...) and names lists that tick too early, too late, never or out of order."""
import glob, re, sys
for f in sys.argv[1:] or sorted(glob.glob('/tmp/checks/*.log')):
    rows = re.findall(r'^HOW (\S+) ([\d.]+) \| (.*?) \| lit (.*)$', open(f, errors='replace').read(), re.M)
    if not rows: continue
    print('==', f.split('/')[-1][:-4], len(rows), 'steps')
    for step, end, lines, lit in rows:
        end = float(end); odd = []; last = 0.0
        for q in lines.split():
            i, v = q.split(':')
            if v == '-': continue
            if v in ('never', 'late'): odd.append(i + ' ' + v); continue
            t = float(v.rstrip('~'))
            if t < 0.05 and end > 0.5: odd.append(i + ' at the start')
            elif t < last - 0.05: odd.append(i + ' before the one above it')
            last = max(last, t)
        seq = [int(x.split('@')[0]) for x in lit.split()]
        if sum(b < a for a, b in zip(seq, seq[1:])) > 1: odd.append('goes back often')
        if odd: print(f'  {step} ({end} s): ' + '; '.join(odd) + f'   [{lines} | {lit[:120]}]')
