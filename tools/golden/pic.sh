#!/bin/bash
# pic.sh <level> <do or ""> [extra args]  -> shots/golden/*.jpg
cd "$(git rev-parse --show-toplevel)"
export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
L=$1; D=$2; shift 2
LP_NUM_THREADS=${THR:-4} timeout ${LIMIT:-500} xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver vulkan --audio-driver Dummy --fixed-fps 60 --resolution ${SIZE:-960x540} -- --blocky old-world --slice-tests part=golden level=$L ${D:+do=$D} shot=1 "$@" > /tmp/pic_$L$D$TAG.log 2>&1
grep -E 'ok  |FAIL|SCRIPT ERROR|stuck' /tmp/pic_$L$D$TAG.log | head -${LINES_MAX:-20} | cut -c1-180
