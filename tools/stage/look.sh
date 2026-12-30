#!/bin/bash
# One sheet of small pictures for each scene, on a bare floor, two at a time: /tmp/look_<scene>.jpg. One minute to load, then 2 to 3 s a picture; give it all scenes at once.
#   [W=360] [T=4x4] [LEVEL=c1_08_duel AT=0,0 LAND=1] tools/stage/look.sh <pictures for each shot> <scene> ...      LAND=1: in the level itself; MORE="shot=3 last=5" only those
cd "$(dirname "$0")/../.." || exit 2
[ -f /opt/lavapipe/lvp_icd.json ] && export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
rm -f /tmp/look_run[12].log; EACH=$1; shift; mkdir -p shots/scene; BARE=bare; [ -n "$LAND" ] && BARE=
A=(); B=(); for f in "$@"; do rm -f shots/scene/${f}_[0-9]*; [ ${#A[@]} -le ${#B[@]} ] && A+=($f) || B+=($f); done
for run_ in 1 2; do # loading is most of the time: two runs share all the scenes
	[ $run_ = 1 ] && S=("${A[@]}") || S=("${B[@]}"); [ ${#S[@]} = 0 ] && continue
	(log=/tmp/look_run$run_.log; : > $log
	timeout ${MAX:-280} xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver vulkan --fixed-fps 24 --resolution 640x360 -- --blocky old-world --slice-tests part=scene level=${LEVEL:-c1_08_duel} take=${TAKE:-words} file=$(IFS=,; echo "${S[*]}") each=$EACH at=${AT:-0,0} $BARE watch $MORE >> $log 2>&1 &
	run=$!
	while kill -0 $run 2>/dev/null && ! grep -q '^SLICE TESTS' $log; do sleep 1; done
	sleep 1; kill $run 2>/dev/null # it sometimes hangs when it should close
	for f in "${S[@]}"; do ffmpeg -v error -y -pattern_type glob -i "shots/scene/${f}_[0-9]*.jpg" -vf "crop=iw:iw*0.5:0:iw*0.0390,scale=${W:-360}:-1,tile=${T:-4x4}" -frames:v 1 /tmp/look_$f.jpg; done) &
done; wait
for r in 1 2; do sed -n '/^WATCH/,$p' /tmp/look_run$r.log | grep -v '^$\|  ok \|PASS\|the scene comes to its end' | cut -c1-300; grep -m3 -A1 'SCRIPT ERROR\|Parse Error' /tmp/look_run$r.log; done
exit 0
