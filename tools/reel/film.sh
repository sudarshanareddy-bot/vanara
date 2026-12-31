#!/bin/bash
## film.sh pc|cloud [shot ...]: films the shots of the hype reel, every frame a picture in shots/moves/<scene>_<shot>/.
## pc: 1920x1080, 60 a second, window off the screen (GODOT = the console exe). cloud: small, one picture in sixteen, to look at.
## One film at a time on the PC, and never while a game is open. Shots: the table below (name|starter|level|words).
cd "$(dirname "$0")/../.."; mode=$1; shift
SHOTS='
map|map||
jungle|hype|rw_harvest_lamp|scene=tidy,view secs=6
om|bhakti|mango_groves|scene=tidy,om close
c1|hype|rw_fire_grove|scene=tidy,land secs=5
c0|hype|rw_forbidden_hill|scene=tidy,land secs=5
c2|hype|rw_two_doors|scene=tidy,show,land god=ashvins secs=3
c3|hype|rw_four_months|scene=tidy,show,land god=indra secs=3
c4|hype|rw_river_sails|scene=tidy,show,land god=vayu secs=3 dir=225
c5|hype|c2_195_falling_water|scene=tidy,show,land god=varuna secs=3
c6|hype|rw_c2_25_cave|scene=tidy,show,land god=surya secs=3
c7|hype|rw_harvest_lamp|scene=tidy,show,land god=agni secs=3
c8|hype|test_ocean|scene=tidy,show,land god=ocean secs=3
c9|hype|rw_gates_of_lanka|scene=tidy,show,land god=garuda secs=3
sea|hype|playground|scene=tidy,show god=ocean at=-35,16 dir=270
stone|hype|playground|scene=tidy,show god=vishvakarma at=26,146
mace|hype|playground|scene=tidy,mace blows=four,over,turn,rise,rush,dive near at=90 solo
parry|hype|playground|scene=tidy,parry near
chain|hype|playground|scene=tidy,chain sky=night/clear fire
hunt|hype|playground|scene=tidy,hunt
craft|craft|playground|scene=tidy,trees,club near
nine|hype|playground|scene=tidy,gifts clip
court|hype|rw_ravanas_court|scene=tidy,story step=bends
court2|hype|rw_ravanas_court|scene=tidy,story step=friend
rama|hype|rw_forbidden_hill|scene=tidy,story step=epilogue first=19 last=29
'
[ -f tools/reel/shots.txt ] && SHOTS=$(cat tools/reel/shots.txt)
if [ "$mode" = pc ]; then
  G=${GODOT:-/c/Users/$USERNAME/Downloads/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe}
  pre=("$G" --path . --rendering-driver vulkan --position -4000,0 --fixed-fps 60); tail_="every=1 fps=60 size=1920x1080 medium"
else
  export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
  pre=(timeout ${LIM:-600} xvfb-run -a godot --rendering-driver vulkan --fixed-fps 60); tail_="every=${EV:-40} fps=60 size=640x360"
fi
echo "$SHOTS" | while IFS='|' read -r name how level words; do
  [ -z "$name" ] && continue
  [ $# -gt 0 ] && ! echo " $* " | grep -q " $name " && continue
  rm -rf shots/moves/*_$name; s=$(date +%s)
  if [ "$how" = map ]; then
    "${pre[@]}" -s slice/tests/hype_map.gd -- $tail_ out=$name > /tmp/reel_$name.log 2>&1 < /dev/null
  else
    "${pre[@]}" -- --blocky old-world --slice-$how level=$level $words bare $tail_ out=$name > /tmp/reel_$name.log 2>&1 < /dev/null
  fi
  echo "== $name: $(ls shots/moves/*_$name 2>/dev/null | grep -c jpg) pictures in $(( $(date +%s)-s )) s; $(grep -c 'SCRIPT ERROR' /tmp/reel_$name.log) errors; $(grep -E '^(LEG|STORY|frame [0-9]+: (parry|finish|strike))' /tmp/reel_$name.log | tr '\n' ';' | cut -c1-300)"
done
