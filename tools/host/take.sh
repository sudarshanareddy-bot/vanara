#!/bin/bash
# take.sh name "words" [secs]
cd /home/user/vanara; export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json; mkdir -p shots/$1; rm -f shots/$1/*
timeout ${3:-400} xvfb-run -a godot --rendering-driver vulkan --fixed-fps 30 -- --blocky old-world --slice-take dir=$1 level=rw_gates_of_lanka "do=$2" size=${SIZE:-800x450} > /tmp/$1.log 2>&1
grep -A3 'SCRIPT ERROR\|SHADER ERROR\|Parse Error' /tmp/$1.log | sort | uniq -c | sort -rn | head -12; grep "TAKE" /tmp/$1.log | sed -n '1p;$p'
