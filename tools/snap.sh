#!/bin/bash
# Pictures while a robot plays: tools/snap.sh <part> <level> <court>, e.g. farewell rw_farewell lamps. Into shots/streets, the first after about 2.5 minutes, one at a time.
cd "$(dirname "$0")/.." || exit 2
export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
xvfb-run -a -s "-screen 0 1280x720x24" timeout ${LIM:-900} godot --rendering-driver vulkan --resolution 480x270 --fixed-fps 24 -- --slice-tests part=$1 level=$2 court=$3 snap --blocky old-world > /tmp/snap_$3.log 2>&1
