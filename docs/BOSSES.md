# Making a boss
Rule: each boss asks ONE question that no other boss asks, and a power chapter's boss is the last test of that power, fully grown. Only Vikata slams.

## The parts
| What | Where |
|---|---|
| Numbers of every boss (never edit slice/boss/*.json by hand) | `tools/levels/bosses.py`, then `python3 tools/levels/bosses.py` |
| Choosing moves, swings, parry, openings, stages, falls | `slice/boss/boss.gd` |
| Volley, hurl, quake, lanes, copies, pull, summon, guard, looks | `slice/boss/lord.gd` (heading lists them) |
| Moves with a question: uproot, seize, ride, gallop, stance, spikes, unseen, hew, yields | `slice/boss/arts.gd` (heading lists them), `script="arts"` |
| Unseen, but leaves move under him; a raised wall catches his arrow; the last blow goes to a tree | `slice/boss/leaf_stalker.gd` (kind `leaves`) |
| The Ten-Faced Guard: shield, pools, smoke, flames, thorns, weight, and the tenth face that no blow ends | `slice/boss/ten.gd` (heading lists what a stage may say); a guard's `wants` tells the robot which gift helps; a stage with `hush` begins without a roar |
| Giants that are climbed | `slice/boss/giant.gd` (Kumbhakarna), `beast.gd` (Makara) |
| Marks on the ground | `slice/boss/mark.gd`: `_mark("ring" / "fan" / "lane", at, yaw, {"far", "arc", "wide"})` |

## A boss of your own
1. In `bosses.py`: `boss(id, name, intro, hp, [stage(...)], {moves}, look=..., script="arts")`.
2. A power of his own: `slice/boss/<name>.gd`, `extends SliceArts`, `script="<name>"`. One new move = one line of numbers `{"kind": "x", "near", "far", "every", ...}`, `func _go_x()` starts it and sets a state, `func _on_<state>(dt, to, dist)` runs each frame. End it with `_over()` (no opening) or `open_up(secs, why)` (opening).
3. In the level: `"boss": {"file": id, ...}`; `"own": {...}` there changes numbers for that level only.

## Sub bosses: as many as a level wants (step "champion", slice/tasks/champion.gd)
Numbers in `bosses.py`, "sub bosses" (`sub(...)`, files `s_*.json`); placed with `champ(...)` in tools/levels/fights_list.py. The step is written like any other, with `"boss": {file, at, ring, wake, lamp, own}`; while they fight he is `lv.boss`, `lv.plan.boss` and `lv.arena`, then the level's own boss comes back. One step = one foe; saving, guidance and the order of steps work by themselves. A god's power breaks his `guard` (`by`: the gift's name); always give "heavy" too. No pillars. Ground: `ring` + 1 m open and fairly flat. NO CLOSED RING (Reddy, 1 January): he fights in the open, his name comes over the running fight, no film and no camera of his own; he follows Angada `ring` + 10 m, then goes home and mends 1.2% a second; 45 m away the fight is over until Angada returns. Companions strike him, guards of a camp may join (arena.gd, "free").
Test one: `part=honest level=<id> from=<step> to=<next step>` (a level that begins with a long scene: from= the step before). Pictures: `part=play shots from=<step> secs=26 pics=6`.

## What a level or a power may call on him (arts.gd)
- `give_way(secs, words)`: the ground swallows him to the thigh, he stands open.
- `caught(secs, words)`: something holds him (roots, chains), he stands open.
- `seen(secs)`: light fell on him while he was unseen.
- A giant (giant.gd): signals `foot_comes(at, secs)` and `foot_fell(at)`; `sink_in("knee" or "chest", secs)` and `hold_arm(secs)`: his hand comes down, it can be struck and climbed. Signal `knelt`: he is beaten.
- `break_guard()`, `open_up(secs, why)`, `stage`, `state`. Signals: `hero.parry.met(foe, clean)`, `gifts.used(id, at, dir, r)`.
- By themselves he feels `gifts.used`: rain fills pits, fire lights bowls, lightning in a pool, sunlight on the unseen. A power of your own that makes rain, fire or light only has to emit it.

## Rules every boss keeps
- No blow warns less than 0.6 s (part=boss checks every file).
- White flash = parry (swings only). Red flash and a mark on the ground = get out. Every blow of a swing parried = open 2.2 s.
- After at most 3 moves comes one that leaves him open: give each stage a move with `open`.
- There is a second, slower way to win if the player does not find the answer (a guard that heavy blows wear down), never a dead end.
- Say the question once, in one toast (`_once(id, words)`), as something Angada sees, not as a manual.
- Easy, Normal, Hard: `slice/difficulty.gd` does it, no numbers of your own.

A boss who is a man has no wall of smoke, no glow and never turns see-through. `"wall": "stakes"` closes the ring with sharpened stakes; with `"bars": [[x, z, yaw], ...]` and `"hold": metres` only the ways out are barred and the place's own walls hold the fight (`slice/boss/stakes.gd`).

## Checking
`tools/check.sh arts boss` (one art: `EXTRA=only=pits tools/check.sh arts`). Fairness: `--slice-boss scene=fair level=<id> skill=usual seeds=1-3 every=9999 quick` headless. Film: `--slice-boss level=<id> scene=moves only=<move> quick every=2`.

## Kumbhakarna of ropes and stones ("kumbha")

`slice/boss/kumbha.gd` with `slice/extras/rope_stones.gd` (kind "giant"). He is climbed only while he kneels. A rope is
wound round a standing foot, then laid round a stone that stands; hands alone are dragged along. Stage 1: one leg.
Stage 2: both (he holds Sugriva). Stage 3: a stone holds for 2 s only, a war tower has to come down. Stones he treads
on fall and can be heaved up again, and a used tower is pulled upright: no dead end. The talk on his shoulder is `TALK`.
Test: `tools/check.sh waking:rw_waking_2`; `EXTRA="--blocky old-world last"` plays the third stage only.

## The Stealer of Faces ("face_thief"): a yard instead of a ring

`slice/boss/facetaker.gd` with `slice/extras/mirror_shrine.gd`. In the level's boss: `"yard": [11, 15]` (half x, half z; its +x side is a real
wall, smoke on the other three) and `ring` a little more than the longer half. A move of kind `mask` changes the body (`wears`: poly, right, tall).
Pools: `yard.wet(p)`, `yard.steam(at)`, `yard.flood(true, secs)`. Test: `tools/fair.sh rw_stealer_of_faces usual 200` (its seconds count at 24
pictures: divide by 2.5).
## A road instead of a ring ("lane"), and the horseman

`"boss": {"lane": {"yaw", "long", "wide"}}` in a level: no ring, no pillars; he is kept on a straight piece of road (half lengths). Narantaka
(`slice/boss/horseman.gd`): he rides to the far end and lowers his lance; a stone wall raised AFTER that fells the horse, three times, then
both fight with bare fists. His last blow makes everything dark until [s_attack]. Test: `EXTRA="--blocky old-world log from=boss to=boss" tools/check.sh road:rw_road_2`.
A boss may list what to do with `level.guide.steps`: it stands under the small map.
The Ten-Faced Guard: `EXTRA="--blocky old-world only=ten" tools/check.sh arts`; film `--slice-boss level=rw_last_2 scene=ten_faces only=4,10 every=12 size=480x270 quick [close]`, pictures in shots/moves/face_<n>.
