#!/bin/bash
# Joins another branch into this one: tools/join.sh <commit> "<title>"; with a third word "go" it finishes a join mended by hand.
# The change log keeps both sides, CODE-MAP and baked movements (.res) come from theirs: bake again afterwards. What is left is listed: BY HAND.
cd "$(dirname "$0")/.." || exit 2; h=$1; [ -z "$3" ] && git merge --no-commit --no-ff $h 2>&1 | grep CONFLICT
git ls-files -u | cut -f2 | sort -u >/tmp/u
if grep -q CHANGELOG /tmp/u; then python3 - <<'P'
import re
f='docs/CHANGELOG.md';s=open(f).read()
def u(m):
    a,b=m[1],m[2]
    la=a.rstrip('\n').split('\n')[-1]; lb=b.rstrip('\n').split('\n')[-1]
    if la.startswith('## ') and lb.startswith('## '): a=a.rstrip('\n')[:-len(la)]
    return b.rstrip('\n')[:-len(lb)]+a+ (la if la.startswith('## ') else lb)+'\n' if la.startswith('## ') and lb.startswith('## ') else a+'\n'+b
s=re.sub(r'<<<<<<< [^\n]*\n(.*?)=======\n(.*?)>>>>>>> [^\n]*\n',u,s,flags=re.S);open(f,'w').write(s)
P
git add docs/CHANGELOG.md; git ls-files -u | cut -f2 | sort -u >/tmp/u; fi
if grep -vE 'CODE-MAP.md$|\.res$' /tmp/u >/tmp/hard; then echo "BY HAND:"; cat /tmp/hard; exit 1; fi
for f in $(cat /tmp/u); do git checkout -q --theirs $f; done; python3 tools/code_map.py >/dev/null; git add -A
git commit -qm "Merge $2 ($h)

Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_019sANZXvufnzBy9H4MYEuHq"; echo joined $h
