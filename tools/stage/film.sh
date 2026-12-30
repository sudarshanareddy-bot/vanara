#!/bin/bash
## film.sh <level> <scene step id> [fps] [size] : one of a level's own scenes as a moving film, /tmp/film_<id>.mp4 (cloud: about 1 s a picture)
cd /home/user/vanara; export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
L=$1; f=$2; FPS=${3:-24}; SIZE=${4:-640x360}; log=/tmp/film_$f.log; rm -f /tmp/film_$f.avi; s=$(date +%s)
timeout ${MAX:-2400} xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver vulkan --fixed-fps $FPS --resolution $SIZE --write-movie /tmp/film_$f.avi -- --blocky old-world --slice-tests part=scene level=$L take=$f movie > $log 2>&1 &
run=$!
while kill -0 $run 2>/dev/null && ! grep -q '^SLICE TESTS' $log; do sleep 1; done; sleep 2; kill $run 2>/dev/null; sleep 2
at=$(grep -m1 -o 'SCENE begins at picture [0-9]*' $log | grep -o '[0-9]*$')
ffmpeg -v error -y -i /tmp/film_$f.avi -vf "select='gte(n\,${at:-0})',setpts=N/$FPS/TB" -r $FPS -an -c:v libx264 -crf 23 -pix_fmt yuv420p /tmp/film_$f.mp4
echo "== $f: film of $(ffprobe -v error -show_entries format=duration -of csv=p=0 /tmp/film_$f.mp4) s made in $(( $(date +%s)-s )) s"
