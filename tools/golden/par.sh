# par.sh <level> <args1> <args2> ... : golden runs side by side, 4 at once
cd "$(git rev-parse --show-toplevel)"; L=$1; shift; i=0
for a in "$@"; do (timeout ${LIMIT:-150} godot --headless --fixed-fps 60 -- --blocky old-world --slice-tests part=golden level=$L $a > /tmp/p_$i.log 2>&1; echo "== $a"; grep -E 'ok  |FAIL|SCRIPT ERR|stuck|stage|light|left:|stands' /tmp/p_$i.log|cut -c1-260|sort|uniq -c|sort -rn|head -${N:-9}; grep -A2 'SCRIPT ERR' /tmp/p_$i.log | head -3) & i=$((i+1)); [ $((i%4)) = 0 ] && wait; done; wait
