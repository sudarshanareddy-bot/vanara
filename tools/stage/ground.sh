#!/bin/bash
# ground.sh [level [steps]] : does everybody in the scenes stand on something that is drawn? (slice/tests/scene_ground.gd, no pictures.)
#   No level: all of them, three at once; logs in /tmp/ground/.
cd "$(dirname "$0")/../.." || exit 2
mkdir -p /tmp/ground
one() {
	python3 - "$1" "$2" <<'P' > /tmp/ground/$1.jobs
import json, sys, os
d = json.load(open("slice/levels/%s.json" % sys.argv[1]))
want = [w for w in sys.argv[2].split(",") if w]
own = [m["id"] for m in d["tasks"] if m.get("shots") and m.get("cast") or m["type"] == "scene" and m.get("plays")] + (["end"] if (d.get("epilogue") or {}).get("shots") else [])
own = [o for o in own if not want or o in want]
if own: print("takes=" + ",".join(own))
P
	: > /tmp/ground/$1.log
	while read -r how; do
		timeout "${LIMIT:-1500}" godot --headless --fixed-fps 12 -- --blocky old-world --slice-tests part=scene "level=$1" $how ground >> "/tmp/ground/$1.log" 2>&1 < /dev/null
	done < /tmp/ground/$1.jobs
	echo "== $1 ($(grep -c '^GROUND' "/tmp/ground/$1.log") scenes)"
	sed -n '/^GROUND/p;/: \(AIR\|IN\) /p' "/tmp/ground/$1.log" | grep -v 'all stand'
	grep -m3 -A1 'SCRIPT ERROR\|Parse Error' "/tmp/ground/$1.log" | cut -c1-240
}
export -f one
if [ $# -gt 0 ]; then one "$1" "$2"; exit 0; fi
for f in slice/levels/rw_*.json; do b=$(basename "$f" .json); [ "$b" = rw_test_wind ] || echo "$b"; done | xargs -P "${JOBS:-3}" -I{} bash -c 'one {} ""'
