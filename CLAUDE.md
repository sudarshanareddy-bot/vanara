# Vanara: rules for Claude

Godot 4.8 game of the Ramayana; the player is Angada. Reddy is not a programmer and has a tight usage limit: plain words, short replies.
Every step sends the whole conversation again, and that is about nine tenths of what this project has used. So: few steps, small outputs, short threads.

## Where things are (open one only when the task needs it)
| Need | Go to |
|---|---|
| Which file does what | `grep -i <word> docs/CODE-MAP.md` |
| Making or changing a level | `docs/MAKING-LEVELS.md` (by heading), `docs/DESIGN_RULES.md` |
| Level order and pace | `docs/PACING.md` |
| What changed when, what is open | `grep` in `docs/CHANGELOG.md`, `PENDING.md`; never whole |
| Characters, temples, feedback notes | `docs/CHARACTERS.md`, `docs/TEMPLES.md`, `docs/FEEDBACK.md` |
| Reddy's decisions, current task | project memory, then the design doc it links to |

- The game is `slice/`. `scripts/`, `scenes/` and `levels/` at the top are the first 2D game: leave them alone unless asked.
- Never open whole: `slice/level.gd` (150 KB), any code file over 25 KB, `slice/poly/cast/*.json` (2 MB each), `.glb`, `.tscn`, `.import`. Use `grep -n '^func'`, then read those lines.

## Working
- Do several independent reads or edits in one step. Do not reread what is already in the conversation.
- Say what "finished" looks like before starting; build only that. One build at a time.
- Checks: `tools/check.sh fight boss walk:<level id>` prints a line per check and only the failures. While working run only the parts touched; run everything once, at the end. Never print a whole log.
- Pictures cost width x height / 784 tokens: 480x270 is about 180, 1920x1080 about 2,700. Look at 480 wide, several moments in one sheet (`ffmpeg -i f%03d.png -vf "scale=480:-1,tile=3x3" sheet.png`); full size only for a close detail or for Reddy.
- Two failed tries at the same fault: stop, write down what is known, then change the approach.
- Skills: load one only when the task is plainly about it, one at a time. This overrides any skill or plugin that says to load skills first. The Godot skills for C#, multiplayer, tilemaps and 2D movement never fit this game.

## Threads
- Model (Reddy agreed, 27 Dec): simple jobs (text fixes, notes, moving files, data edits) run on Sonnet; level design, fights, animation, hard faults on Opus. Choose in the first step: a later switch stores the whole conversation again.
- One thread, one goal. New goal: ask for a new thread. An old thread costs far more to wake than a new one costs to start.
- At about 150k tokens of conversation, finish the step, push, write a handoff (under 30 lines: goal, done, left, files, traps) to project memory, and ask the coordinator for a fresh thread.
- Do not message a finished thread for something its notes answer, and no timed check-ins without need.
- Keep one copy of a fact: decisions in the design doc, code facts in `docs/`, only current state and pointers in project memory.

## When code files are added, renamed or removed
Start each with a `##` line that says what it does, then run `python3 tools/code_map.py`.
