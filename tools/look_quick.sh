#!/bin/bash
# Pictures without waiting for the slow exit: tools/look_quick.sh name level "at" cams [size]; ends as soon as the last picture is there; MORE=done=<step id>: the steps up to it are over
cd "$(dirname "$0")/.." || exit 2; O=shots/look/$1; rm -rf $O; mkdir -p $O
n=$(( $(echo "$3" | tr -cd ';' | wc -c) + 1 )); n=$(( n * ($(echo "$4" | tr -cd ',' | wc -c) + 1) ))
export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
xvfb-run -a -s "-screen 0 1280x720x24" bash -c "timeout ${LIM:-300} godot --rendering-driver vulkan --resolution ${5:-480x270} --fixed-fps 30 -- --slice-look level=$2 'at=$3' cam=$4 size=${5:-480x270} wait=${WAIT:-20} to=$1 $MORE --blocky old-world > /tmp/look_$1.log 2>&1 & P=\$!
while kill -0 \$P 2>/dev/null; do sleep 1; [ \$(ls $O | wc -l) -ge $n ] && { sleep 1; kill -9 \$(pgrep -P \$P) \$P 2>/dev/null; }; done" 2>/dev/null
echo "$1: $(ls $O | wc -l) of $n pictures in ${SECONDS}s"; grep -A1 "SCRIPT ERROR" /tmp/look_$1.log | head -4
