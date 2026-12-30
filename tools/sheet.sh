#!/bin/bash
# One sheet from the pictures of a film: tools/sheet.sh <folder> <across> [width of one, 160] [first picture] [how many]
d=$1; n=$2; w=${3:-160}; from=${4:-0}; many=${5:-$(ls "$d"/[0-9]*.png | wc -l)}
rows=$(( (many + n - 1) / n ))
ffmpeg -v error -y -start_number "$from" -i "$d/%04d.png" -vf "scale=$w:-1,tile=${n}x${rows}" -frames:v 1 "$d/sheet.png" && echo "$d/sheet.png ${n}x${rows}"
