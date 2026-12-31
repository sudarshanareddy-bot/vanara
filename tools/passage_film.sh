#!/bin/bash
# Films the start and end of levels in a row, the way the menus go: tools/passage_film.sh a,b,c [ends=0]
# Pictures in shots/passage, what he did in /tmp/passage.log (lines with PASSAGE).
cd "$(dirname "$0")/.." || exit 2
[ -f /opt/lavapipe/lvp_icd.json ] && export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
rm -rf shots/passage
xvfb-run -a -s "-screen 0 1280x720x24" timeout "${LIMIT:-560}" godot --rendering-driver vulkan --resolution 480x270 --fixed-fps 30 -- --slice-passage levels="$1" passage loading $2 --blocky old-world > /tmp/passage.log 2>&1
echo "exit $?"; grep -E 'SCRIPT ERROR' -A1 /tmp/passage.log | sort | uniq -c | head -8 | cut -c1-200
grep -c PASSAGE /tmp/passage.log; ls shots/passage 2>/dev/null | wc -l
