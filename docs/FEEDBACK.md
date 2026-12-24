# Feedback notes

F8 in the game stops it, keeps a picture and asks for a verdict and an area. The code is `slice/notes.gd`.

- **Where:** the folder `feedback` beside `Vanara.exe` (the player's own `user://feedback` if that folder may not be written to). Nothing is sent over the internet.
- **Files:** `note_<date>_<time>.json` and a `.jpg` of the same name; `player.txt` holds the name, asked once.
- **Pack my feedback** (pause menu, Feedback) makes `Vanara feedback <name> <date>.zip` in the same folder.
- **Merging:** unpack the zips of several players into one folder each. `python3 tools/read_feedback.py <folder or zip>… > feedback.md` makes one list, sorted by area, with player, level and place.

## The fields of a note (format 1)

| Field | What it is |
|---|---|
| `id`, `when`, `version`, `format` | which note, when, of which build |
| `player` | the name the player gave |
| `verdict` | Good, Bad, Broken or Idea |
| `area` | Models and textures, Animation, Movement and camera, Fighting and bosses, Objectives and map, Story and text, Difficulty, Speed, Sound, Menus and controls, Other; or empty |
| `words` | what the player wrote; may be empty |
| `level`, `level_name`, `place` [x, height, z], `stage`, `page`, `objective` | where in the game; `page` is an open menu |
| `near`, `health` (0 to 1), `weapon`, `falls`, `minutes` | what was going on |
| `frames_per_second`, `slowest_frame_ms`, `graphics_card`, `graphics`, `screen`, `pad` | how it ran |
| `picture` | the file with the picture |
