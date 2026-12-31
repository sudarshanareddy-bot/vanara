#!/bin/bash
# Pictures of the trial scene "A memory of Vali" (slice/fx/paint_memory.gd) on a real spot: /tmp/look_memory_of_vali.jpg
#   [W=480] [T=3x3] [LEVEL=mango_groves] [AT=0,-4,0] [RES=960x540] tools/stage/memory_look.sh <pictures for each shot> [more words: shot=1 last=1]
cd "$(dirname "$0")/../.." || exit 2
[ -f /opt/lavapipe/lvp_icd.json ] && export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
f=memory_of_vali; EACH=$1; shift; mkdir -p shots/scene; rm -f shots/scene/${f}_[0-9]*; log=/tmp/look_$f.log; : > $log
timeout ${LIM:-900} xvfb-run -a -s "-screen 0 1920x1080x24" godot --rendering-driver vulkan --fixed-fps 24 --resolution ${RES:-960x540} -- --blocky old-world --slice-tests part=scene level=${LEVEL:-mango_groves} file=$f each=$EACH at=${AT:-0,-4,0} "$@" >> $log 2>&1 &
run=$!
while kill -0 $run 2>/dev/null && ! grep -q '^SLICE TESTS' $log; do sleep 1; done
sleep 3; kill $run 2>/dev/null
ffmpeg -v error -y -pattern_type glob -i "shots/scene/${f}_[0-9]*.jpg" -vf "scale=${W:-480}:-1,tile=${T:-3x3}" -frames:v 1 /tmp/look_$f.jpg
grep -m5 -A2 'SCRIPT ERROR\|Parse Error\|SHADER ERROR' $log | cut -c1-300; ls shots/scene/${f}_[0-9]* | wc -l
