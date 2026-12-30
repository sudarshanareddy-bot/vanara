#!/bin/bash
# Plays scenes without pictures, four side by side, and says what looks wrong in motion (slice/tests/scene_watch.gd). 15 s for four.
#   tools/stage/watch.sh <level> <x,z[,turn]> <scene> ...      e.g. c1_08_duel 0,0 garland_1 the_goodbye
cd "$(dirname "$0")/../.." || exit 2
L=$1; AT=$2; shift 2
for f in "$@"; do
	timeout 200 godot --headless --fixed-fps 24 -- --blocky old-world --slice-tests part=scene level=$L take=${TAKE:-words} file=$f at=$AT watch $EXTRA > /tmp/watch_$f.log 2>&1 &
	while [ "$(jobs -rp | wc -l)" -ge 4 ]; do sleep 0.3; done
done; wait
for f in "$@"; do sed -n '/^WATCH/,$p;/^HEADS/p' /tmp/watch_$f.log | grep -v '^$\|  ok \|PASS' | cut -c1-330; grep -m3 -A1 'SCRIPT ERROR\|Parse Error' /tmp/watch_$f.log; done
exit 0
