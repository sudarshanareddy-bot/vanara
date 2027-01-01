#!/bin/bash
# The strict robot falls once in every fight, defend step, sub boss and boss, then must win it (slice/tests/fall_once.gd).
#   tools/fall_once.sh <level id> ...    or "all". Two to five minutes a level, three at once. Good: every FELL has its WON AGAIN and the level ends PASS.
cd "$(dirname "$0")/.." || exit 2
[ -n "$1" ] || { sed -n 2,3p "$0"; exit 2; }
mkdir -p /tmp/fall; ids=("$@")
[ "$1" = all ] && ids=($(grep -o '"parts": \[[^]]*\]' slice/chapters.gd | grep -o '"[a-z][a-z0-9_]*"' | grep -v '"parts"' | tr -d '"'))
one() {
	log=/tmp/fall/$1.log
	timeout "${LIM:-500}" godot --headless --fixed-fps 60 -- --slice-tests part=honest level=$1 fallonce --blocky old-world >$log 2>&1
	f=$(grep -c '| FELL' $log); w=$(grep -c '| WON AGAIN' $log); n=$(grep -c 'NOTHING COMES' $log)
	echo "== $1: fell in $f, won again $w, nothing comes $n; $(grep 'SLICE TESTS' $log || echo 'stopped by the clock')"
	grep 'NOTHING COMES' $log | cut -c1-260
	comm -23 <(grep '| FELL' $log | sed 's/.*FELL in \([^ ]*\).*/\1/' | sort) <(grep 'WON AGAIN' $log | sed 's/.*AGAIN \([^,]*\),.*/\1/' | sort) | sed 's/^/   not won again: /'
}
export -f one
printf '%s\n' "${ids[@]}" | xargs -P "${JOBS:-3}" -I{} bash -c 'one {}'
