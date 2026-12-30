#!/bin/bash
# One sheet of small pictures for each scene, on a bare floor, two at a time: /tmp/look_<scene>.jpg. About 50 s a scene.
#   [W=360] [T=4x4] [LEVEL=c1_08_duel AT=0,0 LAND=1] tools/stage/look.sh <pictures for each shot> <scene> ...      LAND=1: in the level itself (TAKE=<step>: one of its scene steps); MORE="shot=3 last=5" only those
cd "$(dirname "$0")/../.." || exit 2
[ -f /opt/lavapipe/lvp_icd.json ] && export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
EACH=$1; shift; mkdir -p shots/scene; BARE=bare; [ -n "$LAND" ] && BARE=
for f in "$@"; do
	rm -f shots/scene/${f}_[0-9]*
	(log=/tmp/look_$f.log; : > $log
	timeout 280 xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver vulkan --fixed-fps 24 --resolution 640x360 -- --blocky old-world --slice-tests part=scene level=${LEVEL:-c1_08_duel} take=${TAKE:-words} file=$f each=$EACH at=${AT:-0,0} $BARE watch $MORE >> $log 2>&1 &
	run=$!
	while kill -0 $run 2>/dev/null && ! grep -q '^SLICE TESTS' $log; do sleep 1; done
	sleep 3; kill $run 2>/dev/null # it sometimes hangs when it should close
	ffmpeg -v error -y -pattern_type glob -i "shots/scene/${f}_[0-9]*.jpg" -vf "scale=${W:-360}:-1,tile=${T:-4x4}" -frames:v 1 /tmp/look_$f.jpg) &
	while [ "$(jobs -rp | wc -l)" -ge 2 ]; do sleep 0.5; done
done; wait
for f in "$@"; do sed -n '/^WATCH/,$p' /tmp/look_$f.log | grep -v '^$\|  ok \|PASS\|the scene comes to its end' | cut -c1-300; grep -m3 -A1 'SCRIPT ERROR\|Parse Error' /tmp/look_$f.log; done
exit 0
