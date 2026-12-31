#!/bin/bash
# Films the trial scene "A memory of Vali" as pictures /tmp/memory_film/f########.png (1920x1080, 30 a second). About 2 hours without a graphics card.
#   [LEVEL=mango_groves] [AT=0,-4,0] [FPS=30] tools/stage/memory_film.sh      then: ffmpeg -framerate 30 -start_number <first> -i /tmp/memory_film/f%08d.png ...
cd "$(dirname "$0")/../.." || exit 2
[ -f /opt/lavapipe/lvp_icd.json ] && export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
rm -rf /tmp/memory_film; mkdir -p /tmp/memory_film; log=/tmp/memory_film.log; : > $log
timeout ${LIM:-7000} xvfb-run -a -s "-screen 0 1920x1080x24" godot --rendering-driver vulkan --fixed-fps ${FPS:-30} --resolution 1920x1080 --write-movie /tmp/memory_film/f.png -- --blocky old-world --slice-tests part=scene level=${LEVEL:-mango_groves} file=memory_of_vali at=${AT:-0,-4,0} movie >> $log 2>&1 &
run=$!
while kill -0 $run 2>/dev/null && ! grep -q '^SLICE TESTS' $log; do sleep 2; done
sleep 3; kill $run 2>/dev/null
grep 'SCENE begins\|SCRIPT ERROR' $log; ls /tmp/memory_film | wc -l
