# Angada's arms in First Feel 1 (v0.52.0, 127588b3), seen 30 Dec 2026

**The fault is real and is in the exe.** It is not an export slip: the files in the build folder are those of the commit.

## What I saw
Numbers = pictures in close-up.jpg. play-camera.jpg shows the same poses at Reddy's camera distance.
- **Elbows (worst):** when an arm bends, the elbow disappears. The stiff gold forearm guard reaches up to the elbow and pushes into the upper-arm band, so the arm looks folded shut (2, 3, 5, 6).
- **Run:** the free arm swings out sideways until the elbow is at ear height, hand hanging down (3, 4). Plain at the play camera too, in the first level and the playground. This is what one sees within seconds.
- **Shoulders:** in the light blow the upper arm sinks into chest and belt, and a loose splinter shows at the shoulder (7, 8). In the heavy blow the shoulder is a ball in front of the chest, the armpit tears into shards, and the chest plate tilts away from the belly (10, 11).
- **Hands:** they grip the mace; both are on the shaft in the heavy blow (11). I saw no broken fingers. The free hand stays half open in the run.
- **Looks right:** standing (1), and climbing seen from behind (15). In the wall, hands and a knee go into the stone.
- **Squat (16):** arms fine; a white patch shows at the hip.

## What the game uses
- New game: level `prologue`; body `slice/characters/angada.glb` on the bones of `slice/assets/angada/angada.glb`.
- Movements: `slice/assets/anim/` UAL1.glb, UAL2.glb, moves.res, forged.res. Clips seen: Idle, Bound_Run, Leap_Up, Leap_Fall, Gada_1, Gada_Over, Gada_Guard, Climb_Wall, Perch.
- Reddy's settings: graphics High (quality=2), camera distance 1.0 (farthest).
- The mace stays in the hand when standing and running; I saw it on the back only when climbing.
- The keyboard has no slow walk: walking (2) plays the run clip slowly.

## Build inputs (map-work/treejump)
- HEAD 127588b3. `git diff --ignore-cr-at-eol --numstat`: nothing. `git status`: 912 `.import` files, line endings only.
- No .res, .glb or .import of Angada differs. `.godot/imported` is newer than every source, checksums match.

## Logs
- Reddy's own session logs are gone: only 5 are kept, and automatic Godot runs on this PC replaced them every 10 s or so.
- Left there: `WARNING: 2D MSAA is enabled while there is no 2D content.` My own exe runs: no ERROR; "invalid UID, using text path" for k_banana, rock_moss_set_01, hillman1, r_sorcerer; none for Angada.

## A lead, not proven
angada.glb last changed in 061c2e3 (10:28 UTC). Whether that body or the clips cause it is untested. The exe accepts `-- old-bodies` for a comparison.

## How it was filmed
- play-camera.jpg: the exe itself, real key presses, Reddy's settings, throw-away data folder.
- close-up.jpg: Godot 4.8 playing the exe's own packed files, with two added cameras; real game actions, High. Climb and squat only this way.
- Not filmed: tree-trunk climbing (a temple wall instead); climb and squat in the playground.
