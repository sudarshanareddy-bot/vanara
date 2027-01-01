#!/bin/bash
# Runs game checks side by side and says only what matters: one line for each
# that passes; for one that fails, its FAIL and SCRIPT ERROR lines.
#   tools/check.sh fight boss walk:mango_groves
# A word is a part of slice/tests/slice_tests.gd; ":<level id>" names the level.
# The whole output of each stays in /tmp/checks/<word>.log.
# JOBS=2 runs fewer at once, LIMIT=600 allows more seconds, EXTRA="..." adds options (none given: the look of the game, --blocky old-world).
cd "$(dirname "$0")/.." || exit 2
[ $# -gt 0 ] || { sed -n '2,8p' "$0"; exit 2; }
EXTRA="${EXTRA---blocky old-world}"
export LOGS=/tmp/checks EXTRA LIMIT="${LIMIT:-300}"
mkdir -p "$LOGS"
export DOORS=$LOGS/doors_levels # a level made with the builder, as Reddy's own folder has it
case " $* " in *" doors "*) mkdir -p "$DOORS" && cp tools/builder_levels/my_the_hall_of_two_doors.json "$DOORS/" ;; esac
one() {
	log="$LOGS/$1.log"; part="${1%%:*}"; level=
	case "$1" in *:*) level="level=${1#*:}" ;; # some parts only make sense in one level
		playground) level=level=playground ;; tasks) level=level=mango_groves ;; beasts) level=level=c4_57_sea_beasts ;;
		scene | floating) level=level=c1_16_directions ;; doors) level="levels=$DOORS" ;; esac
	[ "$part" = sights ] && { python3 tools/sights.py "${level#level=}"; return; } # at most three changes of view in a level
	how="godot --headless"
	[ "$part" = floating ] && how="xvfb-run -a godot --rendering-method gl_compatibility --rendering-driver opengl3 --resolution 320x200 --disable-render-loop" # the places of trees and boulders can only be read with a real picture
	tests="--slice-tests part=$part"
	[ "$part" = heavy ] && tests=--slice-heavy # its own test: docs/SPEED.md
	timeout "$LIMIT" $how --fixed-fps 60 -- $tests $level $EXTRA 2>&1 | awk '{ print } /SCRIPT ERROR/ && ++n > 200 { exit 9 }' >"$log" # a broken script fills the disk otherwise
	code=${PIPESTATUS[0]}
	if [ $code = 0 ] && grep -qE "(SLICE TESTS|HEAVY): PASS" "$log" && ! grep -q "SCRIPT ERROR" "$log"; then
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
