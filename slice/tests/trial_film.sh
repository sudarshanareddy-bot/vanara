#!/bin/bash
# film.sh out mode scenes views size every
cd /home/user/vanara; export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
exec xvfb-run -a -s "-screen 0 1280x720x24" timeout 3000 godot --rendering-driver vulkan --resolution $5 --fixed-fps 24 -- --blocky old-world --slice-trial scene=$3 views=$4 size=$5 every=$6 out=/tmp/$1 $7 $2 > /tmp/$1.log 2>&1 </dev/null
