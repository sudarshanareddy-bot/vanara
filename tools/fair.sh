#!/bin/bash
# A robot fights the boss of a level, three fights side by side. tools/fair.sh <level id> [usual|novice|sharp] [seconds] [more words]
for s in 1 2 3; do timeout ${3:-170} godot --headless --fixed-fps 60 -- --blocky old-world --slice-boss scene=fair level=$1 skill=${2:-usual} seeds=$s-$s every=9999 quick $4 $5 >/tmp/fair$s.log 2>&1 & done; wait
grep -hE "^PLAY|SCRIPT ERROR|Parse" /tmp/fair[123].log | sort | uniq | cut -c1-430
