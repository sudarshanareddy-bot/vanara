#!/bin/bash
# tools/road_pics.sh <every secs> <from> <to> : pictures of real play, Vulkan by lavapipe
cd "$(dirname "$0")/.."; mkdir -p shots/road; rm -f shots/road/$2_*
export VK_ICD_FILENAMES=$(ls /usr/share/vulkan/icd.d/lvp*.json | head -1)
timeout ${LIMIT:-280} xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver vulkan --fixed-fps 60 --resolution ${RES:-640x360} -- shots grade=0 --slice-tests part=road level=${LEVEL:-rw_road_2} --blocky old-world log pics=$1 from=$2 to=$3 $MORE > /tmp/pics_$2.log 2>&1
[ -n "$GL" ] ; grep '  ok \|FAIL' /tmp/pics_$2.log; ls shots/road/$2_* | wc -l
ffmpeg -v error -y -pattern_type glob -i "shots/road/$2_*.jpg" -vf "scale=${W:-480}:-1,tile=${T:-3x4}" -frames:v 1 /tmp/pics_$2.jpg
