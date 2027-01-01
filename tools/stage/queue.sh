#!/bin/bash
# queue.sh <file> : many motion.sh runs, two at a time. Lines: "level step,step [stir=.. rest=..]"; what is ready stands in /tmp/motion/done.txt
cd "$(dirname "$0")/../.."
one(){ read -r l s x <<< "$1"; EXTRA="${x:-stir=1.6 rest=6}" MAX=1500 tools/stage/motion.sh $l $s > /tmp/motion/$l.${s//,/+}.txt 2>&1; echo "$l $s $(date +%T)" >> /tmp/motion/done.txt; }
export -f one
while pgrep -f 'part=scene level=' >/dev/null && [ "$2" = wait ]; do sleep 1; done
xargs -P2 -I{} bash -c 'one "{}"' < $1
