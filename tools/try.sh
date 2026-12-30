#!/bin/bash
# One step for a reworked level: runs its recipe, then the quick checks side by side, then pictures if asked.
#   tools/try.sh forbidden_hill                      recipe and checks (plan, shut, floating)
#   tools/try.sh forbidden_hill "at=0,0;34,62"       and pictures of these places, in shots/look/sheet.jpg
#   CHECKS="plan shut walk" tools/try.sh ...         other checks (usual: plan shut floating). Prints a few lines only.
cd "$(dirname "$0")/.." || exit 2
id="rw_$1"
(cd tools/levels/rework && python3 "$1.py") || exit 1
godot --headless --import 2>&1 | grep -A2 "SCRIPT ERROR" | head -9
if [ -n "$2" ]; then
	rm -f shots/look/*.jpg
	(xvfb-run -a -s '-screen 0 1280x720x24' timeout 280 godot --rendering-driver vulkan --fixed-fps 60 -- --blocky old-world --slice-look level="$id" "$2" cam="${CAM:-usual}" size="${SIZE:-640x360}" >/tmp/look.log 2>&1
	grep -A2 "SCRIPT ERROR" /tmp/look.log | head -6
	n=$(ls shots/look/*_*.jpg 2>/dev/null | wc -l); cols=2; [ "$n" = 1 ] && cols=1
	ffmpeg -v error -y -pattern_type glob -i 'shots/look/*_*.jpg' -vf "scale=640:-1,tile=${cols}x$(((n + cols - 1) / cols))" -frames:v 1 shots/look/sheet.jpg && echo "pictures: shots/look/sheet.jpg") &
fi
words=(); for c in ${CHECKS:-plan shut floating}; do words+=("$c:$id"); done
LIMIT="${LIMIT:-110}" tools/check.sh "${words[@]}"
grep -h -A1 "way round\|in the air\|out of reach" /tmp/checks/shut:"$id".log 2>/dev/null | cut -c1-420 | head -14
wait
