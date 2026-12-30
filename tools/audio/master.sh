#!/bin/bash
# Turns the raw .wav files of a folder into even, listenable .mp3: master.sh <wav folder> <mp3 folder>
# name|title|loudness (LUFS)|treble (dB above 1800 Hz)
mkdir -p "$2"
while IFS='|' read -r n title lufs air; do
  [ -f "$1/$n.wav" ] || continue
  eq="treble=g=$air:f=1800"
  i=$(ffmpeg -nostats -hide_banner -i "$1/$n.wav" -af "$eq,ebur128" -f null - 2>&1 < /dev/null | awk '/^ +I:/{v=$2} END{print v}')
  g=$(python3 -c "print($lufs-($i))")
  ffmpeg -v error -y -i "$1/$n.wav" -af "$eq,volume=${g}dB,alimiter=limit=0.89:level=false" -b:a 192k "$2/$title.mp3" < /dev/null
  echo "$title: $(ffmpeg -nostats -hide_banner -i "$2/$title.mp3" -af ebur128=peak=true -f null - 2>&1 < /dev/null | grep -E '^ +(I|Peak):' | tr -s ' ' | tr '\n' ' ') $(ffprobe -v error -show_entries format=duration -of csv=p=0 "$2/$title.mp3")s"
done <<L
tabla|1 Tabla solo|-15|0
drums|2 Drums of battle (after Echoes of Battle Drums)|-14|3
war|3 War (after War Epic)|-13|2
battle|4 Battle|-13|3
foot_whole|5 Nobody can lift his foot|-14|1
angada|6 Angada|-18|0
jungle|7 Kishkindha jungle|-19|0
beach|8 Calm sea|-19|0
rest|9 Rest at a lamp|-20|0
rama|10 Rama|-21|0
grief|11 Grief|-20|0
ravana|12 Ravana|-19|0
near|13 Rakshasas near|-19|0
L
