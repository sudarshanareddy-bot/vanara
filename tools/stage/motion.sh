#!/bin/bash
# motion.sh <level> [steps] : the scenes of a level in motion, in their real place: a picture whenever somebody has moved enough to be seen.
#   steps: a,b,c as in the level's file, "end" = its epilogue; none = all of them. A step of type "scene" with "plays": give FILE=a,b AT=x,z,turn TAKE=<step>.
#   Out: /tmp/motion/<level>_<step>.jpg (picture number and second on each), and what scene_watch.gd measured. EXTRA="stir=0.2 rest=1" looks closer, "gap=0.8" fewer pictures, EXTRA="shot=3 last=5" only those.
#   Two at once at most (5 GB of memory each).
cd "$(dirname "$0")/../.." || exit 2
export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
L=$1; mkdir -p shots/scene /tmp/motion; O=$L${TAG:-}
takes=$(python3 - "$1" "$2" <<'P'
import json, sys
d = json.load(open("slice/levels/%s.json" % sys.argv[1]))
own = [m["id"] for m in d["tasks"] if m.get("shots") and m.get("cast") or m["type"] == "scene" and m.get("plays")] + (["end"] if (d.get("epilogue") or {}).get("shots") else [])
print(",".join(t for t in own if not sys.argv[2] or t in sys.argv[2].split(",")) or "-")
P
)
if [ -n "$FILE" ]; then how="take=${TAKE} file=$FILE ${AT:+at=$AT}"; names=$FILE; else how="takes=$takes"; names=$(python3 -c '
import json, sys
d = json.load(open("slice/levels/%s.json" % sys.argv[1])); of = {m["id"]: m.get("plays") or [m["id"]] for m in d["tasks"]}
print(",".join(n for t in sys.argv[2].split(",") for n in of.get(t, [t])))' $L "$takes"); fi
[ "$names" = "-" ] && { echo "no scenes of its own"; exit 1; }
for n in ${names//,/ }; do rm -f shots/scene/${L}_${n}_[0-9]*; done
s=$(date +%s); log=/tmp/motion/$O.$$.log
timeout ${MAX:-2400} xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver vulkan --fixed-fps 24 --resolution ${SIZE:-640x360} -- --blocky old-world --slice-tests part=scene level=$L $how motion watch ${Q-quick} $EXTRA > $log 2>&1 &
run=$!
while kill -0 $run 2>/dev/null && ! grep -q '^SLICE TESTS' $log; do sleep 1; done; sleep 1; kill $run 2>/dev/null; pkill -P $run 2>/dev/null
for n in ${names//,/ }; do python3 tools/stage/strip.py "shots/scene/${L}_${n}_" "/tmp/motion/${O}_$n" ${W:-320}; done
echo "== $L $(( $(date +%s)-s )) s"
sed -n '/^WATCH/,$p' $log | grep -v '^$\|  ok \|PASS\|godot-cpu\|SLOW\|WARNING\|   at:' | cut -c1-260 | head -${LINES_:-60}; grep -m3 -A1 'SCRIPT ERROR\|Parse Error' $log | cut -c1-240
