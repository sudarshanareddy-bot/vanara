#!/bin/bash
# Photographs every land of the chapter map. On a PC with a graphics card, from the game's folder:
#   bash tools/india_map/render_all.sh <godot> <folder with the lands of ground.py> <folder for the pictures> [view ...]
# <view>.jpg is the whole land, near_<view>_0.jpg to _15.jpg are its sixteen pieces for the nearest zoom.
godot="$1"; land="$2"; out="$3"; shift 3
mkdir -p "$out"
for v in ${@:-kishkindha forest tip lanka bridge ayodhya south india}; do
	if [ $v = south ] || [ $v = india ]; then how="wide=5120 size=5120x2880 tiles=0"; else how="wide=3840 size=7680x4320 tiles=4"; fi
	"$godot" --path . --resolution 64x64 -s tools/india_map/land3d.gd -- view=$v from=0,0 $how piece=1920x1080 rise=1 "land=$land" "out=$out/near_$v.jpg" || echo "FAILED $v"
	mv -f "$out/near_$v.jpg" "$out/$v.jpg"
done
