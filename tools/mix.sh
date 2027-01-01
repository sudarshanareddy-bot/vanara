#!/bin/bash
# How much of a level is combat, how much puzzle and climbing? Goal 60 to 40, scenes not counted (docs/QA.md, slice/tests/mix.gd).
#   tools/mix.sh <level id> ...   one line for each, about a minute a level, three at once     tools/mix.sh all
# The percentages are for a person (40 s at least for each puzzle); "robot" are the seconds the robot really needed.
cd "$(dirname "$0")/.." || exit 2
[ -n "$1" ] || { sed -n 2,4p "$0"; exit 2; }
mkdir -p /tmp/mix
ids=("$@"); [ "$1" = all ] && ids=($(grep -o '"parts": \[[^]]*\]' slice/chapters.gd | grep -o '"[a-z][a-z0-9_]*"' | grep -v '"parts"' | tr -d '"'))
one() {
	log=/tmp/mix/$1.log; part=honest
	case $1 in rw_road_2) part=road ;; rw_sleeping_asura | rw_river_sails | rw_far_shore | rw_c2_2* ) part=walk ;; esac
	timeout "${LIM:-420}" godot --headless --fixed-fps 60 -- --slice-tests part=${PART:-$part} level=$1 mix --blocky old-world >$log 2>&1
	how="robot got through"; grep -q 'UNPROVEN' $log && how="robot needed help"; grep -q 'SLICE TESTS' $log || how="robot stopped on the way"
	grep '^MIX' $log | tail -1 | sed "s/, [a-z ]*finished.*$/, $how/; s/, whole$/, $how/" | grep . || echo "MIX $1 | no answer, see $log"
}
export -f one
printf '%s\n' "${ids[@]}" | xargs -P "${JOBS:-3}" -I{} bash -c 'one {}'
