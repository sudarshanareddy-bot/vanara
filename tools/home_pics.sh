#!/bin/bash
# Stills of a level of The Lamps of Ayodhya, one of every shot, by its robot: tools/home_pics.sh rw_home_5 only=dinner,both_hills
# 3 to 6 minutes, 5 to 7 GB, ONE at a time; pictures in shots/home/, log /tmp/pics_<id>.log. Needs lavapipe (VK_DRIVER_FILES).
cd "$(dirname "$0")/.." || exit 2
export VK_DRIVER_FILES=${VK_DRIVER_FILES:-/opt/lavapipe/lvp_icd.json}
xvfb-run -a -s '-screen 0 640x360x24' timeout 560 godot --rendering-driver vulkan --resolution 640x360 --fixed-fps 60 -- --blocky old-world --slice-tests part=walk level="$1" pics grade=0 $2 >"/tmp/pics_$1.log" 2>&1
