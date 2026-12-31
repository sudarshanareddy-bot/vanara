#!/bin/bash
# The whole journey, level after level, in four pieces of which three run side by side (tests/chain.gd): tools/chain.sh
# One piece: tools/chain.sh <level id> <how many files>. Whole outputs in /tmp/checks/chain_*.log
cd "$(dirname "$0")/.." || exit 2; mkdir -p /tmp/checks
one() {
	log=/tmp/checks/chain_$1.log
	timeout "${LIMIT:-1500}" godot --headless --fixed-fps 60 -- --slice-chain chain passage loading from=$1 count=$2 --blocky old-world >"$log" 2>&1
	echo "== from $1: $(grep 'CHAIN DONE' "$log" || echo "did not come to its end, last: $(grep CHAIN "$log" | tail -1)")"
	grep -E 'CHAIN FAIL|SCRIPT ERROR' -A1 "$log" | grep -v '^--' | sort | uniq -c | sort -rn | head -12 | cut -c1-230
}
export -f one
if [ -n "$1" ]; then one "$1" "${2:-3}"; exit; fi
ids=($(grep -o '"parts": \[[^]]*\]' slice/chapters.gd | grep -o '"[a-z][a-z0-9_]*"' | grep -v '"parts"' | tr -d '"'))
n=${#ids[@]}; step=$(( (n + 3) / 4 ))
for ((i = 0; i < n; i += step)); do echo "${ids[$i]} $((step + 1))"; done | xargs -P "${JOBS:-3}" -L1 bash -c 'one $0 $1'
