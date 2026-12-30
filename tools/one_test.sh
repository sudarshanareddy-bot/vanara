#!/bin/bash
# One headless test, stopped at the first script error: tools/one_test.sh part level [extra]: runs one test, quits at the first script error
cd "$(dirname "$0")/.." || exit 2; L=/tmp/t_$2_${3//[^a-z0-9]/}.log
timeout ${LIM:-90} godot --headless --fixed-fps 60 -- --slice-tests part=$1 level=$2 --blocky old-world $3 2>&1 | awk '{print; fflush()} /SCRIPT ERROR/{e=1} e&&++n>12{exit 9}' | grep -v "GDScript backtrace\|^ *\[[0-9]\]\|generate_lod" >$L
grep -v "^  ok\|WARN\|Godot Eng\|^Vanara\|^$" $L | cut -c1-190 | tail -${N:-40}
echo "$(grep -c '^  ok' $L) ok"
