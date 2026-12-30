#!/bin/bash
# Runs game checks side by side and says only what matters: one line for each
# that passes; for one that fails, its FAIL and SCRIPT ERROR lines.
#   tools/check.sh fight boss walk:mango_groves
# A word is a part of slice/tests/slice_tests.gd; ":<level id>" names the level.
# The whole output of each stays in /tmp/checks/<word>.log.
# JOBS=2 runs fewer at once, LIMIT=600 allows more seconds, EXTRA="..." adds options.
cd "$(dirname "$0")/.." || exit 2
[ $# -gt 0 ] || { sed -n '2,8p' "$0"; exit 2; }
export LOGS=/tmp/checks EXTRA LIMIT="${LIMIT:-300}"
mkdir -p "$LOGS"
one() {
	log="$LOGS/$1.log"; part="${1%%:*}"; level=
	case "$1" in *:*) level="level=${1#*:}" ;; esac
	how="godot --headless"
	[ "$part" = floating ] && how="xvfb-run -a godot --rendering-method gl_compatibility --rendering-driver opengl3 --resolution 320x200 --disable-render-loop" # the places of trees and boulders can only be read with a real picture
	timeout "$LIMIT" $how --fixed-fps 60 -- --slice-tests part="$part" $level $EXTRA 2>&1 | awk '{ print } /SCRIPT ERROR/ && ++n > 200 { exit 9 }' >"$log" # a broken script fills the disk otherwise
	code=${PIPESTATUS[0]}
	if [ $code = 0 ] && grep -q "SLICE TESTS: PASS" "$log" && ! grep -q "SCRIPT ERROR" "$log"; then
		echo "pass $1 ($(grep -c '^  ok ' "$log") checks)"
		return 0
	fi
	why="exit $code"; [ $code = 124 ] && why="stopped after $LIMIT s"
	echo "FAIL $1 ($why), all of it in $log
$(grep -E 'FAIL|SCRIPT ERROR' "$log" | grep -v 'SLICE TESTS' | sort | uniq -c | head -12 | cut -c1-220)"
	return 1
}
export -f one
printf '%s\0' "$@" | xargs -0 -P "${JOBS:-3}" -I{} bash -c 'one "$1"' _ {} || exit 1
