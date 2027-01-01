---
name: indian-music
description: Reads and writes Indian notation (tabla bols, sargam) and turns it into sound for Vanara, and says which music plays where in the game. Use when making or changing music, a tabla pattern, a melody or a rakshasa's voice. Not for buses, volume or engine errors (`godot-audio`).
---
# Indian music for Vanara

Reddy's taste (30 Dec), before anything else:
- The Om is perfect: never change it. It is the rest between levels and at lamps.
- ACTION = drums lead. Flute, conch, horn and voices only now and then, over them.
- Plucked strings (sitar, veena) only in serene scenes, light and soft.
- Rama: near silence, soft flute over tanpura, never a drum under his words. Nothing may make a sacred moment comic.
- NO SYNTHESIZER (30 Dec, the newest word): only recorded instruments may be heard; the Om alone stays. Tunes: the real bansuri, Krishna's flute. Everybody plays in the time the tabla sets: notes begin on the beat, glides arrive on it. The pieces of `pieces.py` are computed: never put them in the game.
- Nobody here can hear. Measure, say so, and let Reddy judge. Nothing is ever called "good" unheard.

## Write it down, hear it
`cd tools/audio && python3 notation.py notation/teental.txt /tmp/teental.wav` (needs numpy, scipy). Examples: `notation/teental.txt`, `notation/tabla-solo.txt`.

Lines at the top or anywhere between: `instrument: tabla | flute | strings`, `taal: teental`, `speed: 80` (beats a minute) or `speed: 76>92` (quickens over the next line), `loud: 0.8`. `#` begins a remark.

**One word = one beat (matra).** What stands inside the word shares the beat evenly: `Dha` one stroke, `TeTe` two, `Dha-Te` three parts with the middle one empty, `TiRaKiTa` four.

| Sign | Meaning |
|---|---|
| `-` | hold, or an empty part of the beat |
| `!` after a stroke | accent |
| `\|` | border of a section, only for the eye |
| `x2` at the end | the line is played twice |
| `khali:` before a line | the open (empty) half: Dha becomes Ta, Dhin becomes Tin, Ge becomes Ke |
| a row with only `X 2 0 3` | clap signs, not played |

Tabla: right hand Na/Ta (rim, clear), Tin (soft, open), Tun (middle, open), Te/Ti, Ra (closed); left hand Ge (deep, bends), Ke/Ki (closed); both: Dha = Na + Ge, Dhin = Tin + Ge. An unknown stroke stops with a message that names it. `BOL` in `tabla.py` is the full list.

Sargam (one letter a note; Sa = 136.1 Hz, as in the Om): `S r R g G m M P d D n N`, small = the lower form (komal), but `M` = the raised Ma. `S'` high octave, `P,` low octave, `P~D` slide, `(D)P` = P touched from D.

    instrument: flute
    speed: 60
    P D | S' - | (D)P~G R | S -

Taals (claps): teental 4+4+4+4, jhaptal 2+3+2+3, rupak 3+2+2, ektal 2x6, keherwa 4+4, dadra 3+3, adi 4+2+2. A solo goes theme, variations (each closed by its khali half), a thinner place, then a tihai: the same phrase three times, its last stroke on beat one.

Ragas in use, as steps above Sa:
| Raga | Steps | For |
|---|---|---|
| Mohanam | 0 2 4 7 9 | jungle, rest |
| Hamsadhwani | 0 2 4 7 11 | beach |
| Arabhi | up 0 2 5 7 9, down all but in the scale | Angada: Pa Dha Sa' |
| Nattai | 0 3 4 5 7 10 11 | the planted foot |
| Kharaharapriya | 0 2 3 5 7 9 10 | war |
| Hindolam | 0 3 5 8 10 | battle |
| Madhyamavati | 0 2 5 7 10 | Rama |
| Shivaranjani | 0 2 3 7 9 | grief |
| Shubhapantuvarali | 0 1 3 6 7 8 11 | Ravana |

## Whole pieces
- `drums.py <out folder>`: battle, foot scene and rakshasas near, from recorded tabla alone, also tuned down like great drums.
- `calm.py <out folder> [names]`: flute with light tabla (jungle, beach, rest). Title = `test_angada.py`.
- `world.py <out folder> [names]`: garden (sitar), cave, rama, grief, ravana, the jungle drums `wild` and `wild_near`, `war`, the conch. Sitar, tanpura, djembe, bell, conch come from `more.py`, cut by `cut_more.py`.
- `pieces.py <out folder> [names]` (computed, not in the game): every piece, one function each. `Mix(n, True)` wraps round, so loops have no seam. Render several names side by side, each under a minute.
- `tabla.py`: real strokes (CC0, `samples/tabla`); every hand stops its own last ring. `instruments.py`: the computed instruments and the room.
- `check_audio.py <wav>`: tuning, bands, loudness over time, seam, strokes a second.
- `noises.py slice/assets/audio`: rakshasas and conch. Another take of a sound is `<name>_b.wav`, `<name>_c.wav`; the game picks by chance.

## Into the game
1. `python3 tools/audio/to_game.py <folder with .wav>` evens the loudness and writes `slice/assets/music/*.ogg`.
2. `slice/music.json` says which piece plays where: calm, fight, boss for all, a realm or one level. `slice/score.gd` listens to the level and changes softly.
3. `godot --headless --import`, then `tools/check.sh music:mango_groves music:c5_65_court`.
4. Anything taken from outside: a line in `CREDITS.md` and `slice/assets/credits.json`.
