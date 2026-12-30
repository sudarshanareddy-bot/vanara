# tour.sh <level> "<u,v;..>" "<u,v;..>" ... : pictures side by side (3 at most) into /tmp/sheet.png
cd "$(git rev-parse --show-toplevel)"; L=$1; shift; python3 tools/levels/rework/$L.py; rm -f shots/golden/*; i=0
for t in "$@"; do g=$(printf "\\$(printf %o $((97+i)))"); (TAG=$g LIMIT=${LIMIT:-200} THR=1 tools/golden/pic.sh $L ${DO:-tour} "at=$t" tag=$g $MORE 2>&1| grep -E 'SCRIPT|ERR') & i=$((i+1)); done; wait
cd shots/golden; n=$(ls|wc -l); ffmpeg -v error -y -pattern_type glob -i '*.jpg' -vf "scale=${W:-560}:-1,tile=2x$(((n+1)/2))" -frames:v 1 /tmp/sheet.png; echo $n
