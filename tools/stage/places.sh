#!/bin/bash
# Plays scenes in their real levels, without pictures, and names what spoils a picture (slice/tests/scene_places.gd): movements that are
# not baked for that person, the camera inside somebody or in leaves, a hidden speaker, people on roofs, in trees or in the ground.
#   tools/stage/places.sh                      every scene of every level (rw_*), three levels at once; all of it stays in /tmp/places/<level>.log
#   tools/stage/places.sh rw_last_2 [spear,gold]    one level, or some of its scenes ("end" = its epilogue)
cd "$(dirname "$0")/../.." || exit 2
mkdir -p /tmp/places
one() {
	takes=$(python3 - "$1" "$2" <<'P'
import json, sys
d = json.load(open("slice/levels/%s.json" % sys.argv[1]))
own = [m["id"] for m in d["tasks"] if m.get("shots") and m.get("cast")] + (["end"] if (d.get("epilogue") or {}).get("shots") else [])
print(",".join(t for t in own if not sys.argv[2] or t in sys.argv[2].split(",")) or "-")
P
)
	[ "$takes" = "-" ] && return
	timeout "${LIMIT:-1500}" godot --headless --fixed-fps 8 -- --blocky old-world --slice-tests part=scene "level=$1" "takes=$takes" places > "/tmp/places/$1.log" 2>&1
	echo "== $1 ($(grep -c '^PLACES' "/tmp/places/$1.log") scenes)"
	sed -n '/^PLACES/p;/^  picture/p' "/tmp/places/$1.log" | grep -v 'nothing wrong'
	grep -m3 -A1 'SCRIPT ERROR\|Parse Error' "/tmp/places/$1.log" | cut -c1-240
}
export -f one
if [ $# -gt 0 ]; then one "$1" "$2"; exit 0; fi
for f in slice/levels/rw_*.json; do b=$(basename "$f" .json); [ "$b" = rw_test_wind ] || echo "$b"; done | xargs -P "${JOBS:-3}" -I{} bash -c 'one {} ""'
