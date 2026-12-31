#!/bin/bash
# The newcomer in words: tools/newcomer.sh <seconds> <level id> ... : what the screen asked, from when to when, and which buttons it named.
# MORE=from=<step> begins at that step.
# In pictures (cloud: about 1 minute to the first): xvfb-run with --rendering-driver vulkan and the word "shots" before part=first; without "shots" loading alone takes over 10 minutes.
# *** HELPED: he did not get on alone for a minute (fights, flights and holding firm are beyond him; anything else is worth a look).
cd "$(dirname "$0")/.."; mkdir -p /tmp/t; S=$1; shift
export MORE; printf '%s\n' "$@" | xargs -P5 -I{} sh -c 'timeout 280 godot --headless --fixed-fps 30 -- --blocky old-world --slice-tests part=first level={} skip=0 secs='$S' $MORE > /tmp/t/{}.txt 2>&1'
for l in "$@"; do echo "== $l"; grep "SCRIPT ERR" /tmp/t/$l.txt | sort | uniq -c| head -3
python3 - /tmp/t/$l.txt <<'P'
import re,sys
last=None;n=0
G=None
for l in open(sys.argv[1]):
    m=re.match(r'\s*([\d.]+)\s+(.*?) \| (.*?) \| (\w+) \| (\d+)\s+(\(.*\))',l)
    if not m: continue
    t,g,tip,mode,talk,at=m.groups()
    if g.startswith('HELP'): tips.append('*** HELPED'); continue
    if g!=G:
        if G is not None: print(f"{t0:>6}-{t:>6} {at0:>10} {G or '(none)'}  || "+"; ".join(tips))
        G=g;t0=t;at0=at;tips=[]
    tip=tip.replace('[s_interact]','E')
    if tip and tip not in tips and not re.search('Lift|Break off|Cut |Shake|Pull|Set down',tip): tips.append(tip)
    end=(t,mode,at)
print(f"{t0:>6}-{end} {at0:>10} {G or '(none)'}  || "+"; ".join(tips))
P
done
