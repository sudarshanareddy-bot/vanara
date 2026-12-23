#!/bin/bash
# Really closes and opens the game: plays, is killed, opens again, and checks
# that the journey went on. KEEP_AS=slice/tests/saves/vX.json keeps one for
# later games to try (one for each new FORMAT is enough).
# Run from the project folder.
fails=0
for s in save1 save2 save3 save4 save5; do
	keep=keep; [ $s = save1 ] && keep=
	out=$(timeout 300 godot --headless --fixed-fps 60 -- --slice-tests part=$s $keep 2>&1 | head -c 300000)
	echo "== $s"; echo "$out" | grep -E "ok  |FAIL|SAVED|SCRIPT ERROR|SLICE TESTS"
	[ -n "$KEEP_AS" ] && [ $s = save2 ] && cp ~/.local/share/godot/app_userdata/Vanara/test_saves/across/journey.json "$KEEP_AS"
	if [ $s = save1 ]; then echo "$out" | grep -q SAVED || fails=1
	else echo "$out" | grep -q "SLICE TESTS: PASS" || fails=1; fi
done
[ $fails = 0 ] && echo "SAVES: PASS" || { echo "SAVES: FAIL"; exit 1; }
