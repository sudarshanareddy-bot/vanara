#!/bin/bash
# Plays a level with the honest robot, really closes the game after every N steps and goes on from the save.
#   tools/quit_and_go_on.sh <level id> [N] [log folder]     prints one line for each part; whole logs in the folder
id=$1; n=${2:-1}; out=${3:-/tmp/quits}; mkdir -p "$out"; export XDG_DATA_HOME=$out/data_$id; keep=
for i in $(seq 40); do
	log=$out/${id}_$i.log
	timeout 900 godot --headless --fixed-fps 60 -- --slice-tests part=honest level="$id" --blocky old-world quit_after="$n" $keep > "$log" 2>&1 || true
	echo "$id part $i: $(grep -hE 'QUIT|HONEST' "$log" | cut -c1-260) $(grep -c 'SCRIPT ERROR' "$log") errors"
	grep -q QUIT "$log" || break
	keep=keep
done
