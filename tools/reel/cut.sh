#!/bin/bash
## cut.sh full|board [out folder]: cuts the hype reel from the filmed pictures (shots/moves/*_<shot>/NNNN.jpg, 60 a second)
## by the list tools/reel/cuts.txt, lays tools/reel/music.m4a under it and adds the title. FFMPEG = the program to use.
## full: 1920x1080, 60 a second -> reel.mp4, reel-small.mp4 (under 50 MB), reel-sheet.jpg (a picture every 2 s).
## board: from the few pictures filmed in the cloud, each cut shown as one still, small: to check order and beat.
## cuts.txt, one cut a line:  seconds | shot folder | first frame | words   (words: in=<s> out=<s> fades, slow=<times>, zoom=<times> nearer)
cd "$(dirname "$0")/../.."; mode=${1:-full}; out=${2:-shots/reel}; F=${FFMPEG:-ffmpeg}; mkdir -p "$out/parts"; rm -f "$out"/parts/*
W=1920; H=1080; Q=15; [ $mode = board ] && { W=640; H=360; Q=24; }
i=0; t=0; : > "$out/list.txt"; : > "$out/times.txt"
grep -v '^#' tools/reel/cuts.txt | grep '|' | while IFS='|' read -r secs shot first words; do
  secs=$(echo $secs); shot=$(echo $shot); first=$(echo $first); i=$((i+1)); p=$(printf "%s/parts/%03d.mp4" "$out" $i)
  n=$(awk "BEGIN{printf \"%d\", $secs*60+0.5}"); vf="scale=$W:$H:flags=lanczos:in_range=pc:out_range=tv,format=yuv420p"; slow=1
  for w in $words; do case $w in
    in=*) vf="$vf,fade=t=in:st=0:d=${w#in=}";;
    out=*) vf="$vf,fade=t=out:st=$(awk "BEGIN{print $secs-${w#out=}}"):d=${w#out=}";;
    slow=*) slow=${w#slow=};;
    zoom=*) z=${w#zoom=}; vf="crop=iw/$z:ih/$z:(iw-iw/$z)/2:(ih-ih/$z)*0.6,$vf";;
  esac; done
  if [ "$shot" = black ]; then
    "$F" -nostdin -y -loglevel error -f lavfi -i "color=black:s=${W}x$H:r=60" -frames:v $n -c:v libx264 -crf $Q -pix_fmt yuv420p "$p"
  elif [ "$shot" = title ]; then
    k=$(awk "BEGIN{print $H/1080}"); a="if(lt(t,0.6),0,if(lt(t,2.0),(t-0.6)/1.4,if(lt(t,$secs-1.2),1,max(0,($secs-t)/1.2))))"; b="if(lt(t,3.4),0,if(lt(t,4.4),(t-3.4),if(lt(t,$secs-1.2),1,max(0,($secs-t)/1.2))))"
    "$F" -nostdin -y -loglevel error -f lavfi -i "color=black:s=${W}x$H:r=60" -frames:v $n -vf "drawtext=fontfile=slice/assets/fonts/Cinzel.ttf:text='VANARA':fontsize=$(awk "BEGIN{printf \"%d\", 190*$k}"):fontcolor=0xFFD27A:alpha='$a':x=(w-text_w)/2:y=h*0.36,drawtext=fontfile=slice/assets/fonts/Mukta-SemiBold.ttf:text='A game of the Ramayana. Work in progress.':fontsize=$(awk "BEGIN{printf \"%d\", 44*$k}"):fontcolor=0xFFF4DC:alpha='$b':x=(w-text_w)/2:y=h*0.60,drawtext=fontfile=slice/assets/fonts/Mukta-SemiBold.ttf:text='Flute samples by sankalp (freesound.org), CC BY 4.0':fontsize=$(awk "BEGIN{printf \"%d\", 26*$k}"):fontcolor=0xB8AE98:alpha='$b':x=(w-text_w)/2:y=h*0.90,format=yuv420p" -c:v libx264 -crf $Q "$p"
  elif [ $mode = board ]; then # the kept picture nearest to the middle of the cut
    d="shots/moves/$shot"; mid=$(awk "BEGIN{printf \"%d\", $first+$n*$slow/2}")
    pic=$(ls $d/*.jpg | awk -F/ -v m=$mid '{f=$NF; sub(/\.jpg/,"",f); x=f+0-m; if(x<0)x=-x; if(b==""||x<b){b=x;p=$0}} END{print p}')
    "$F" -nostdin -y -loglevel error -loop 1 -framerate 60 -i "$pic" -frames:v $n -vf "$vf" -c:v libx264 -crf $Q "$p"
  else
    rate=$(awk "BEGIN{print 60*$slow}"); [ "$slow" != 1 ] && vf="$vf,fps=60"
    "$F" -nostdin -y -loglevel error -framerate $rate -start_number $first -i "shots/moves/$shot/%04d.jpg" -t $secs -vf "$vf" -r 60 -frames:v $n -c:v libx264 -preset medium -crf $Q -color_range tv -colorspace bt709 -color_primaries bt709 -color_trc bt709 "$p"
  fi
  [ -s "$p" ] || echo "!! cut $i ($shot) made no film"
  echo "file 'parts/$(basename "$p")'" >> "$out/list.txt"; echo "$secs $shot" >> "$out/times.txt"
done
echo "cuts: $(wc -l < "$out/list.txt"), seconds: $(awk '{s+=$1} END{print s}' "$out/times.txt")"
"$F" -nostdin -y -loglevel error -f concat -safe 0 -i "$out/list.txt" -i tools/reel/music.m4a -map 0:v -map 1:a -c:v copy -c:a aac -b:a 256k -t 120 -movflags +faststart "$out/reel.mp4"
if [ $mode = full ]; then
  "$F" -nostdin -y -loglevel error -i "$out/reel.mp4" -vf "fps=30" -c:v libx264 -preset slow -b:v 2700k -maxrate 3400k -bufsize 6800k -pix_fmt yuv420p -c:a aac -b:a 160k -movflags +faststart "$out/reel-small.mp4"
fi
"$F" -nostdin -y -loglevel error -i "$out/reel.mp4" -vf "fps=1/2,scale=320:-1,tile=6x10:padding=2" -frames:v 1 -q:v 3 "$out/reel-sheet.jpg"
ls -la "$out" | grep -E "reel" | awk '{print $5, $9}'
