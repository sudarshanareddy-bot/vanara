# The hype reel (two minutes, 1920x1080, 60 a second)

1. `tools/reel/film.sh pc` films every shot of the table inside it as numbered pictures in `shots/moves/<scene>_<shot>/` (about 9 GB). One shot again: `tools/reel/film.sh pc sea`. In the cloud `film.sh cloud` keeps one picture in forty, small, to look at.
2. `tools/reel/cut.sh full <folder>` cuts them by `tools/reel/cuts.txt` (seconds | folder | first frame | words), lays `music.m4a` under it and writes `reel.mp4`, `reel-small.mp4` (under 50 MB) and `reel-sheet.jpg` (a picture every 2 s). It needs ffmpeg (`FFMPEG=<path>`). `cut.sh board` makes a storyboard from the cloud's few pictures.
3. Beat: 96 a minute until 70 s (bar 2.5 s), 144 after (bar 1.6667 s). Every line of cuts.txt must end on a beat; the sum is 120.

Music: the Om, "Angada with real flute and tabla" and "battle from real tabla" of the project's audio folder; flute samples by sankalp (freesound.org, CC BY 4.0), named on the last picture.
Not in it, because the code of First Feel 5 does not have them: Indrajit's chariot, The Palace of Maya, the golden Om sign over a name stone, the twin's puzzles (only his power is shown).
