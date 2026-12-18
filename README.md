# Vanara

A 2D top-down action-adventure for PC. You play **Angada**, the young prince of
Kishkindha, through the Ramayana: from the Vanara kingdom, through the search
for Sita and the building of Rama Setu, to the war of Lanka and home again.
100 levels in 6 chapters. Made with the free [Godot](https://godotengine.org)
game engine, version 4.8.

The design doc is the source of truth for the story and systems:
<https://claude.ai/artifact/X2rMtmSnXQHphCvNmoR7jk>

## Just want to play?

Ready-made game files go on the **Releases** page of this repository, not in the code.

- **Windows:** double-click `Vanara.exe`. If Windows says "Windows protected your PC",
  click **More info**, then **Run anyway** (the game isn't signed yet).

Controls are in [HOW-TO-PLAY.txt](HOW-TO-PLAY.txt).

## Open and run the game from this code

1. Download **Godot 4.8** (the standard version, not ".NET") from
   <https://godotengine.org/download>. It is one file, no install needed.
2. Get this code: green **Code** button, **Download ZIP**, unzip it.
3. Open Godot, click **Import**, pick the `project.godot` file in that folder.
4. Press **F5** to play.

## Changing levels (the level editor)

The game has its own level editor, so levels can be changed without code.
Open it from the title screen (**Level editor**), or press **F2** while playing a level.
See [HOW-TO-EDIT-LEVELS.txt](HOW-TO-EDIT-LEVELS.txt).

- Every level is one file in `levels/` (for example `levels/chapter1/015_the_valley_trial.json`).
  The files are plain text, one thing per line, so GitHub shows exactly what changed.
- Every save keeps the old version in `levels/_history/`, so nothing is lost.
- When you run the finished game (`Vanara.exe`), edits are saved in a `levels`
  folder next to the .exe. Send those files back (or put them in this repo's
  `levels/` folder) to make them part of the game.

## Changing characters and art

Everything is drawn from simple shapes for now, and every drawing can be replaced:

- **Colours and shapes of characters** are in `data/characters/` (one small file each:
  head colour, clothes, crown, tail, weapon, size...). Change a value, save, restart.
- **Your own pictures:** put a PNG in the `art/` folder named after the thing it
  replaces, and the game uses it instead. See [art/README.txt](art/README.txt).
- **Enemies, bosses, trees, items and recipes** (health, speed, attacks, what trees give)
  are in `data/catalog.json`.
- **Cutscenes** (the illustrated story panels) are in `data/cutscenes.json`.

## What's in the folders

| Folder | What it holds |
| --- | --- |
| `scripts/` | The game's code (player, enemies, levels, menus, editor) |
| `levels/` | All 100 levels, one file each, plus `index.json` (the list) |
| `data/` | Characters, enemies, bosses, trees, items, recipes and cutscenes |
| `art/` | Drop-in pictures that replace the built-in drawings |
| `assets/` | The hand-drawn font and the game icon |
| `scenes/` | The main game scene |
| `tests/` | Automatic checks and screenshot maker |
| `tools/` | `gen_levels.py`, which made the first draft of the 100 levels |

## Run the automatic checks

```
godot --headless --path . --import
godot --headless --path . -- --run-tests
```

This loads all 100 levels, checks them for mistakes, has a robot finish every
level's story, tests the main moves on level 15 (mud slide, river leap, vine climb,
tail swing, double jump) and tests the editor (place, paint, undo, save).

To take screenshots of key screens into `shots/`: `godot --path . -- --screenshots`

## Make the Windows game

In Godot: **Project → Export…**, pick **Windows Desktop**, then **Export Project**.
Godot asks you to download its "export templates" the first time.
Put finished game files on the Releases page rather than in the code.

## Credits

Font: Patrick Hand by Patrick Wagesreiter (SIL Open Font License, `assets/fonts/OFL.txt`).
All drawings and sounds are made by the game's code.
