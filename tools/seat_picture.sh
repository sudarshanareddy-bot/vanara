#!/bin/bash
# A close picture of Angada on a tree in about 75 seconds, in the cloud too: tools/seat_picture.sh [sit]
# Run it in a second checkout with its own .godot, not where files are being edited. Result: shots/seat.jpg
cd "$(dirname "$0")/.." || exit 2
rm -rf shots/moves/seat
timeout 280 xvfb-run -a godot --rendering-driver vulkan --fixed-fps 60 -- --slice-moves scene=seat level=mango_groves fps=60 bare size=480x480 --blocky old-world "$@" > /tmp/film.txt 2>&1
montage shots/moves/seat/*.jpg -tile 5x -geometry 380x380+2+2 shots/seat.jpg && echo shots/seat.jpg
