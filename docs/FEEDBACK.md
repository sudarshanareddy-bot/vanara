# Notes on a level, and the fun score

F8 (or "Add a note" in the pause menu) stops the game. A free camera looks round, a click sets a pin, Reddy's short words are tapped or typed, Enter saves, and the game goes on at once. The same in the level builder, seen from above; there the pins of earlier notes stand in the land (a copy shows those of the level it was made from). At the end of a level, and when somebody leaves one after 90 seconds of play, "How much fun was this level?" is asked: 1 to 10, or Skip. F9 keeps a picture without stopping.

Code: `slice/notes.gd` (when, files, score), `slice/ui/note_page.gd` (the page, pins), `slice/note_eye.gd` (camera, what was clicked), `slice/note_words.gd` (short words, "My notes.txt"). Check: `tools/check.sh notes`, and in the builder `EXTRA="builder --blocky old-world" tools/check.sh notes:rw_two_doors` (not both at once: they share a folder).

- **Where:** the folder `feedback` beside `Vanara.exe` (the player's own `user://feedback` if that folder may not be written to). Nothing is sent over the internet.
- **Files:** `My notes.txt` (all of them in plain words, level by level, written again after each change), and for each note `note_<date>_<time>.json` with `.jpg` (the land with the pin), `__game.jpg` (the screen before the pin) and `__wanted.jpg` (the camera as the player wants it). `player.txt` holds the name.
- **Pack my notes** (pause, More, My notes) makes `Vanara feedback <name> <date>.zip` there.
- **Merging:** `python3 tools/read_feedback.py <folder or zip>... > feedback.md` makes one list.

## The short words

`cam far spin! at the bridge, obj lost` = camera: too far, turns too much, at the bridge, this ruins the level; goal: no idea what to do. First what it is about, then one or more things that are wrong, `!` if it ruins the level, then free words. A comma and a new "what" begins the next point. `fun 4` is a score.

What: cam, cut, fi, boss, pow, puz, obj, map, char, env, snd. Wrong: + - far close high low block spin float clip lost bore easy hard small goofy ugly bug love. Full words: the top of `note_words.gd`.

## The fields of a note (format 2)

| Field | What it is |
|---|---|
| `id`, `when`, `version`, `format`, `player` | which note, when, which build, who |
| `typed`, `says` | the note in short words, and in full |
| `about` [{what, wrong, words}], `ruins`, `fun`, `words` | the same in parts |
| `pin` [x, height, z], `thing`, `part` | the spot clicked, what the level calls it ("near: ..." if only close), and the node |
| `camera` | the game's camera then: `at`, `turned`, `looks_down` (degrees), `angle_of_view`, and `away`, `above`, `side` [x, z] seen from Angada |
| `camera_wanted` | the same for "I want it like this", with its `picture` |
| `level`, `level_name`, `place`, `step`, `objective`, `stage`, `page` | where in the game; `stage` is "builder" in the builder and "score" for a fun score (`finished`: to the end or left) |
| `near`, `health`, `weapon`, `falls`, `minutes` | what was going on |
| `frames_per_second`, `slowest_frame_ms`, `graphics_card`, `graphics`, `screen`, `pad` | how it ran |
| `picture`, `picture_of_the_game` | the files |
| `verdict`, `area` | made from the short words, for lists that sort by them |
