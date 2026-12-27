# Working on Vanara together

Vanara is a 3D action-adventure of the Ramayana, made in Godot; you play Angada. It is Reddy's game: **Reddy plays it and decides**. Much of the code is written by Claude (Anthropic's AI) at Reddy's request.

## Set up
1. Install **Godot 4.8**, the standard version (not ".NET"): <https://godotengine.org/download>.
2. Fork this repository on GitHub, then clone your fork. Expect about 500 MB of download and well over 1 GB on disk.
3. Switch to the newest game branch. Today that is `claude/new-characters`; `main` is one version behind. Ask Reddy if unsure.
4. In Godot: **Import**, pick `project.godot`, wait for the first import (a few minutes), press **F5**.

The powers playground and the level editor are on the title screen. Controls: `HOW-TO-PLAY.txt`.

## Where the code is
The game is in **`slice/`**. The top-level `scripts/`, `scenes/`, `levels/` and most of `README.md` belong to an older 2D version: leave them alone.

| For | Look at |
|---|---|
| Angada, movement, blows | `slice/hero.gd`, `slice/mover.gd`, `slice/moveset.gd` |
| Enemies and what they notice | `slice/demon.gd`, `slice/rakshasa.gd`, `slice/senses.gd` |
| Bosses, companions, gods' powers | `slice/boss/`, `slice/allies/`, `slice/gifts/` |
| Levels | `slice/level.gd` builds them from `slice/levels/*.json` |
| Talks and tasks | `slice/story.gd`, `slice/mission.gd`, `slice/stealth_view.gd` |
| Any other file | [docs/CODE-MAP.md](docs/CODE-MAP.md), one line each |

## Quick checks
Have `godot` on your PATH and run `godot --headless --import` once. On Windows use Git Bash.

    tools/check.sh fight boss walk:mango_groves

A word is a part of `slice/tests/slice_tests.gd` (`fight`, `boss`, `stealth`, `ui`, `save` and so on). Run the parts you touched. Some story-level checks already failed before you arrived (see the design doc's pending list), so compare with the branch you started from. Say in your pull request what you ran and what you played.

## How we work
- One task, one branch of your own, one **small** pull request, aimed at the newest game branch.
- Never push to `main` or to a `claude/...` branch.
- Reddy plays it and decides what goes in.
- If you add, rename or remove a code file: give it a first line starting `##` that says what it does, and run `python3 tools/code_map.py`.

## Staying out of each other's way
- Before you start, tell Reddy the task and the files you expect to change (a GitHub issue is a good place), so Claude is kept off them until you are done.
- `level.gd`, `hero.gd`, `demon.gd` and `hud.gd` are large and busy. Change as little in them as you can; put new behaviour in a new file where possible.
- Level files (`slice/levels/`) and story text are Reddy's: ask before editing.
- Leave `CLAUDE.md`, `docs/CHANGELOG.md`, `PENDING.md` and `docs/CODE-MAP.md` out of your edits (the map only through its script).
- Before opening your pull request, merge the newest game branch into yours.

## Design rules to know
- The Ramayana wins over any design rule or reference game. Big moments are epic, never goofy.
- Angada does not loot.
- He climbs anything, with no stamina limit. No closed fight circles; only bosses hold him in, for a story reason.
- Feel: Titan Quest 2. The world is lush; it fades only where rakshasas are.
- Gods' gifts come one at a time and are never combined.
- Free assets only, and every one is listed in `CREDITS.md` and `slice/assets/credits.json`.
- New words on screen need Reddy's yes.

Full rules: [docs/DESIGN_RULES.md](docs/DESIGN_RULES.md) and [docs/MAKING-LEVELS.md](docs/MAKING-LEVELS.md). The [design doc](https://claude.ai/artifact/X2rMtmSnXQHphCvNmoR7jk) is the source of truth; ask Reddy for access.

## Good first tasks
Suggestions only. **Ask Reddy before starting one.**

1. **Controller buttons for the gods' powers.** `slice/gifts/`, `slice/ui/`.
2. **Companions fight in "protect" tasks** instead of standing around. `slice/allies/`.
3. **Stronger enemies in later levels**, and more than two attacking at once where it fits. `slice/demon.gd`, `at_once` in `slice/level.gd`.
4. **Give one boss moves of its own**; most share the same slam. `slice/boss/`.
5. **Leaping from tree to tree.** `slice/mover.gd`.
6. **A dash in the air to cross gorges.** `slice/mover.gd`. Reddy has not yet decided on this.
7. **Speech cards over the right person**, and people looking at whoever speaks. `slice/story.gd`.
8. **Find out why some story-level checks fail.** `slice/tests/`.

## Licences
There is no licence on the code yet, so ask Reddy what you may do with it beyond contributing here. Third-party assets keep their own licences (`CREDITS.md`); some are non-commercial.
