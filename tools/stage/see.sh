#!/bin/bash
# see.sh <level> <each> <scene step ids...> : stills of a level's own scenes ("end" = its epilogue), one after the other: /tmp/stills_<level>_<id>/, sheet /tmp/see_<level>_<id>.jpg
#   About 100 s a scene and 5 GB of memory: two at once at most. MORE="quick" is sooner (rougher light), MORE="shot=3 last=5" only those pictures, W=480 T=4x6 the sheet.
cd "$(dirname "$0")/../.." || exit 2
export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
L=$1; EACH=$2; shift 2; mkdir -p shots/scene
for f in "$@"; do
 k=${L}_$f; log=/tmp/see_$k.log; rm -f "$log" shots/scene/${k}_[0-9]*; s=$(date +%s)
 timeout ${MAX:-600} xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver vulkan --fixed-fps 24 --resolution ${SIZE:-640x360} -- --blocky old-world --slice-tests part=scene level=$L take=$f each=$EACH watch ${LEAP-leap} $MORE > $log 2>&1 &
 run=$!
 while kill -0 $run 2>/dev/null && ! grep -q '^SLICE TESTS' $log; do sleep 1; done; sleep 1; kill $run 2>/dev/null
 n=$(ls shots/scene/${k}_[0-9]* 2>/dev/null | wc -l)
 [ $n -gt 0 ] && ffmpeg -v error -y -pattern_type glob -i "shots/scene/${k}_[0-9]*.jpg" -vf "crop=iw:iw*0.5:0:iw*0.0390,scale=${W:-320}:-1,tile=${T:-5x5}" -frames:v 1 /tmp/see_$k.jpg
 mkdir -p /tmp/stills_$k; rm -f /tmp/stills_$k/*; mv shots/scene/${k}_[0-9]* /tmp/stills_$k/ 2>/dev/null
 echo "== $k: $n pictures, $(( $(date +%s)-s )) s"
 sed -n '/^WATCH/,$p;/^HEADS/p' $log | grep -v '^$\|  ok \|PASS\|godot-cpu\|SLOW\|WARNING\|   at:' | cut -c1-300 | head -25; grep -m3 -A1 'SCRIPT ERROR\|Parse Error' $log | cut -c1-240
done
