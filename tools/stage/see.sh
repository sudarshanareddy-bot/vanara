#!/bin/bash
# see.sh <level> <each> <scene step ids...> : stills of a level's own scenes, serially; sheet /tmp/see_<id>.jpg
cd /home/user/vanara; export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
L=$1; EACH=$2; shift 2; mkdir -p shots/scene
for f in "$@"; do
 log=/tmp/see_$f.log; rm -f shots/scene/${L}_[0-9]*; s=$(date +%s)
 timeout ${MAX:-600} xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver vulkan --fixed-fps 24 --resolution 640x360 -- --blocky old-world --slice-tests part=scene level=$L take=$f each=$EACH watch ${LEAP-leap} $MORE > $log 2>&1 &
 run=$!
 while kill -0 $run 2>/dev/null && ! grep -q '^SLICE TESTS' $log; do sleep 1; done; sleep 1; kill $run 2>/dev/null
 n=$(ls shots/scene/${L}_[0-9]* 2>/dev/null | wc -l)
 ffmpeg -v error -y -pattern_type glob -i "shots/scene/${L}_[0-9]*.jpg" -vf "crop=iw:iw*0.5:0:iw*0.0390,scale=${W:-320}:-1,tile=${T:-5x5}" -frames:v 1 /tmp/see_$f.jpg
 mkdir -p /tmp/stills_$f; rm -f /tmp/stills_$f/*; mv shots/scene/${L}_[0-9]* /tmp/stills_$f/ 2>/dev/null
 echo "== $f: $n pictures, $(( $(date +%s)-s )) s"
 sed -n '/^WATCH/,$p;/^HEADS/p' $log | grep -v '^$\|  ok \|PASS\|godot-cpu' | cut -c1-300 | head -25; grep -m3 -A1 'SCRIPT ERROR\|Parse Error' $log | cut -c1-240
done
