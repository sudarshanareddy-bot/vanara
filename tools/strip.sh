#!/bin/bash
# The reviewer's eyes (docs/QA.md): a robot plays a level with real buttons, one picture every ten seconds of play, as the player sees it.
#   tools/strip.sh <level id> [words]      part=honest unless PART=walk, road ...; "pics": scenes in full; every=5; from=<step>
#   WORDS=1 tools/strip.sh <level id>      only the lines of facts, no pictures: a minute instead of ten
# Gives /tmp/strip/<id>.txt (facts), /tmp/strip/<id>_1.jpg, _2.jpg ... (sheets of 12, three across). Two at once at most.
cd "$(dirname "$0")/.." || exit 2
[ -n "$1" ] || { sed -n 2,6p "$0"; exit 2; }
id=$1; shift; o=/tmp/strip; mkdir -p $o; rm -rf "shots/strip/$id" $o/${id}_*.jpg; log=$o/$id.log
args="--fixed-fps 30 -- --slice-tests part=${PART:-honest} level=$id strip $* --blocky old-world"
if [ -n "$WORDS" ]; then timeout "${LIM:-400}" godot --headless $args >$log 2>&1
else
	export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
	xvfb-run -a -s "-screen 0 1280x720x24" timeout "${LIM:-1500}" godot --rendering-driver vulkan --resolution "${SIZE:-960x540}" $args >$log 2>&1
fi
grep '^STRIP' $log >$o/$id.txt
echo "$id: $(wc -l <$o/$id.txt) moments; $(grep -E 'UNPROVEN|SLICE TESTS' $log | tail -2 | tr '\n' ' ' | cut -c1-300)"
grep -A1 'SCRIPT ERROR' $log | grep -v '^--' | sort | uniq -c | sort -rn | head -4 | cut -c1-200
awk -F'|' '/STRIP/ && $3 !~ /scene/ { n++; split($8,a," "); f=a[3]+0; if (f>0 || $3 ~ /boss/) { c++; e=0 } else { e++; if (e>m) m=e } } END { if (n) printf "fighting in %d of %d moments of play; longest stretch without a foe near: %d moments\n", c, n, m }' $o/$id.txt
i=0; p=0; for f in $(ls shots/strip/$id/*.jpg 2>/dev/null); do [ $((i % 12)) = 0 ] && { p=$((p+1)); mkdir -p $o/s/$id/$p; rm -f $o/s/$id/$p/*; }; cp "$f" $o/s/$id/$p/; i=$((i+1)); done
for q in $(seq 1 $p); do ffmpeg -v error -y -pattern_type glob -i "$o/s/$id/$q/*.jpg" -vf "scale=${W:-480}:-1,tile=3x4:padding=4" -frames:v 1 $o/${id}_$q.jpg && echo "$o/${id}_$q.jpg"; done
