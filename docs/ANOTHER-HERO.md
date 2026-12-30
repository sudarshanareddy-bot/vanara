# Somebody else as the player

Angada is the hero, but the player can be handed another body: for a part of a level, and one day for a game of his own (Reddy, 30 December: the same game with Hanuman, later).

## How a level uses it
- In the level's file: `"player": "hanuman"`. In a step (task): the same key; it holds from the moment that step is open until another step names somebody else.
- Only different here: `"player": {"who": "hanuman", "size": 0.5, "fights": false}`. With `"at": [x, z]` in a step he is also put there, behind a dark picture. `"player": "angada"` in a later step brings Angada back.
- Who can be played, and all that sets him apart (name, body, bird, size, weapons, gifts, own moves, speed, health, fights): `slice/players.json`, explained at the top of `slice/played.gd`. A new one is a line there and a card in `slice/characters` (docs/CHARACTERS.md).
- In talks and scenes his words are his: the speaker "hanuman" is then the player. In a scene's cast `"look": "player"` is whoever is played.
- Jatayu is a bird: he walks, beats his wings and glides. Steering in the air is the step "flight" (`tasks/flight.gd`). He has no blows made for a bird yet: what a level needs there has to be made.
- Check: `EXTRA="--blocky old-world" tools/check.sh played`.

## What a second game could take as it is
Movement (`mover.gd`), trees and perches, camera, weather, land, buildings, enemies, bosses, allies, gods' powers, puzzles pieces, traps, crafting, saving, menus, controller, the level editor, scenes and talks. All human shapes share one skeleton, so every movement fits everybody.

## What is still tied to Angada
- The blows are timed for his clips (`moveset.gd`). Hanuman stands and walks in his own way but strikes with Angada's blows.
- Words: the friends' calls in `allies/ally.gd`, the line under the title ("Angada's journey ..."), notes in the menu and the levels' own goals say "Angada".
- `chapters.gd`, the stories and the level files are Angada's journey. A second game brings its own.
- One saved journey for one hero (`progress.gd`, `save`); a second game would need its own place to save.
- Without the polygon people (`--blocky`) there is only Angada's old body.
