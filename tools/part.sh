#!/bin/bash
# One part of the level tests, stops at the first broken script: part.sh <part> <level> [seconds] [extra words]
cd "$(dirname "$0")/.."; log=/tmp/checks/$1_$2_$4.log; mkdir -p /tmp/checks; : > "$log"
timeout ${3:-90} godot --headless --fixed-fps 60 -- --slice-tests part=$1 level=$2 $4 $5 > "$log" 2>&1 & p=$!
while kill -0 $p 2>/dev/null; do sleep 0.5; if grep -q 'Parse Error\|Compile Error\|SCRIPT ERROR' "$log"; then sleep 1; kill $p 2>/dev/null; break; fi; done
wait $p 2>/dev/null
grep -E -A2 'SCRIPT ERROR|Parse Error|FAIL' "$log" | grep -v '^--' | sort -u | head -${LINES_MAX:-16} | cut -c1-230; echo "$1 $2: ok $(grep -c '^  ok ' "$log")  $(grep 'SLICE TESTS' "$log" | tail -1)"
