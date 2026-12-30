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
conch|1 Conch|-16|2
bells|2 Temple bells|-18|4
rest|3 Veena and flute at rest|-18|0
battle|5 Battle|-13|3
drums|9 Drums of battle (after Echoes of Battle Drums)|-14|3
war|10 War (after War Epic)|-13|2
angada|6 Angada's theme|-16|0
foot|7 Nobody can lift his foot|-14|1
rakshasas|8 Rakshasas - small, big, boss|-15|0
L
