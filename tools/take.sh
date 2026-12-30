#!/bin/bash
# Quick pictures of a level or its scenes: take.sh <level> "<words of slice/tests/take_shots.gd>" [name] [size]; sheet in /tmp/<name>.jpg. LIM: seconds, Q: quality. About a minute a picture in the cloud, two runs at once at most.
cd "$(dirname "$0")/.."; out=${3:-take}; mkdir -p shots; mkdir -p shots/$out; rm -f shots/$out/*.jpg
timeout ${LIM:-110} xvfb-run -a godot --rendering-driver vulkan --fixed-fps 30 -- --blocky old-world --slice-take dir=$out level=$1 "do=$2" size=${4:-640x360} qual=${Q:-1} 2>&1 | grep --line-buffered -v "^ *\[" > /tmp/$out.log
grep -E -A2 'SCRIPT ERROR|Parse Error' /tmp/$out.log | head -6; grep TAKE /tmp/$out.log
n=$(ls shots/$out/*.jpg 2>/dev/null | wc -l); c=2; [ $n -gt 4 ] && c=3; r=$(( (n+c-1)/c ))
[ $n -gt 0 ] && ffmpeg -y -loglevel error -pattern_type glob -i 'shots/$out/*.jpg' -vf "scale=${W:-560}:-1,tile=${c}x${r}:padding=3" -frames:v 1 /tmp/$out.jpg
