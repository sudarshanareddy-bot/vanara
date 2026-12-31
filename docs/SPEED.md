# Speed: what is measured, and how

Goal (Reddy, 30 Dec): at his own screen, 3440x1440 on High, 60 pictures a second on average in the
heaviest fight, and no second below 30. His PC: RTX 2060 6 GB, i5-10400F, 16 GB.

## The heavy test, for every build
The densest wood of a real level, 14 foes of all kinds (no step sends more than 7 at once: two crowds
run together), two companions, a blow, burst, crack or stain five times a second; then the same at night among five fires.

    On the PC, nothing else open:   godot -- --blocky old-world --slice-heavy level=rw_forbidden_hill grade=2
    Any computer, script time only: tools/check.sh heavy:rw_forbidden_hill

- `parts` takes one thing after another away while all stands still, and says what each costs the card.
- `scale=0.7` draws as the game does by itself on a slow card. `size=1920x1080`, `secs=20`, `out=<folder>` (a picture of each part) are possible.
- It fails below 60 on average or 30 in the worst second; without a picture above 9 ms of script on average or 30 ms once.

## Results on Reddy's PC, 31 Dec, 3440x1440, before the cheaper drawing
| | wood | 14 foes, day | 14 foes, night, 5 fires |
|---|---|---|---|
| High, full size | 41 a second | 34 | 31 |
| Medium | 67 | 35 | 35 |

On Medium the card needs only 14 ms of the 29: the processor holds the picture back (script of the level 7 ms, bodies, bones and
physics the rest). On High, at 0.8 of the size, 19.5 ms: sun's shadows 6, crowns in them 4.6, contact shade 2.5, edges 1.
What was done: sun's shadows in two sheets to 45 m, edges 2x when drawn smaller, down to 0.7 of the size above 1200 lines;
foes look for the way out of their own bodies (clear.gd) and for the ground under their soles in every other picture.

After it (commit 9aba5f28, as the game draws by itself: High at 0.7 of the size):
| | wood | 14 foes, day | 14 foes, night, 5 fires |
|---|---|---|---|
| High | 61 a second, worst second 59 | 40, worst 37 | 39, worst 37 |
| Medium | 69 | 40 | 38 |

60 is not reached in the heavy fight, about double any real one. By day the card needs 15 ms of the 25: the processor is the brake.
Its work: level's script 7 ms, drawing 2, and what no counter showed: bodies set right after their movements (`clear.gd`, `soles.gd`,
fingers, shoulder pieces; about 5 ms in the cloud for 25 figures) and the movements themselves (2.5).
Since then: rakshasas outside the picture rest their fine work and, on their rounds, their limbs (`_fine()` in level.gd): 11.45 -> 10.55 ms in the cloud.
On the PC (fcbe4226, 12 turns with and 12 without): 25.5 -> 24.1 ms. The runs as a whole still say 39 to 41 by day, 38 at night.
OPEN: of the 25 ms of a day picture there, nodes take 9 and about 15 are "the rest": bodies, drawing, waiting for the card, not split yet.
Only `clear.gd` stands out (about 2.4 ms). Next to try: the 15,000 separate plant pieces (MultiMeshInstance3D), and the cost of skinning.
The word `nodes` after the heavy test lists what each kind of work on a body costs.
In the logs of docs/evidence/speed/after the lines of F1 after "drawn at 0.8" are at full size (a fault of the test, mended); night at 0.7 is F3.

## Home screen and menus
Until v0.56.1 the whole level was drawn behind the painting of the home screen and in every pause: 47 pictures a second
on High, 72 on Medium (3440x1369, card at 100%). Now `slice/ui/still.gd` lets the land rest there: not drawn on the home
screen, one picture of it in a pause. Check and measure: `slice/tests/still_tests.gd` (top of the file).
High on a very wide screen starts at 0.7 of the size and remembers what the card managed (`SlicePace.fit`, setting `eased`);
before, the first level of every sitting ran at full size.
Reddy's PC, 31 Dec, The Gates of Lanka, a second, one run each: High before 95 home, 87 level, 80 pause; after 599, 126 (at 0.7), 661;
Medium after 620, 122, 648. (The 47 above is the finished exe, with whatever level the saved journey stands in behind it.)

## Single jerks
`tools/check.sh` with `EXTRA=watch`, or the word `watch` after any robot, lists every picture in which one
part of the level took more than 15 ms, and every look the card has to prepare during play (only with a real picture).
`part=speed level=<id>` finds places where one step of a body is dear.

## Looks prepared in mid-play (stops of 0.1 to 3 s)
The word `looks` after any robot (`part=walk`, `twin`, `hill` ... with `level=<id>`, no picture needed) lists each kind of
paint and shape that is drawn for the first time after loading: `FRESH LOOK`. None may be listed. The cure is a line in
`slice/warm.gd`, or, for something that stands in the level hidden, nothing: `_hidden()` prepares it if it has a mesh and a paint.
A thing in somebody's hand is painted differently from the same thing on the ground.
Found 31 Dec: the cracked stone that creeps over Angada's legs on the hill (2.5 to 3.2 s on Reddy's PC: its shader looks at 27 cells
for every point, which the driver takes seconds to prepare), the water of the altar (1.2 s), the torch runner's torch.
Coats laid over a body (`material_overlay`) are prepared in `_skins()`.
Since 31 Dec `warm.gd` prepares by itself: everything hidden in the level, whatever it is (`_hidden()`: meshes, MultiMesh such as rain and
footprints, bodies with bones, particles), one animal of each kind the file names (`_animals()`), every room of a scene (`_rooms()`),
hill fires, flower rain, serpent bonds, a boss's chariot (`_later()`, `_things()`). `rehearsal.gd` adds the things of scenes (`thing:`),
what somebody holds, who lies bound. A part of the level in `slice/extras` that makes something only when its moment comes gives it
in `show_early(on)` (roofs, sun_bastions, water_rows). The word `paths` beside `looks` prints where a fresh thing hangs.
All 13 levels of First Feel 5 list none. Open: one in The Serpent Towers (30.9 s, a mesh hero.gd makes). Not proved on the PC yet.

`parts cheaper [pictures]` after the heavy test tries cheaper ways to draw the same picture.

## Notes from play
The game writes `slow_moments.txt` beside the .exe: when, where, which part, how long the card took.
Card time that jumps tenfold at the same place with the same draw calls is another program on the card.

## Rules learned
- Nothing that searches a whole tree, a whole level or all limbs may run in every picture, not even for a hint.
- `lv.world.drop_limb(l)` takes wood out of the world. Never look for it in every square.
- Whoever appears during play is made once behind the loading page: `rehearsal.gd` finds him by the level's
  file, by the story's cast and by the folk. A new way for people to appear must be added there.
- Never let one of our own jobs (import, export, film, Blender) run on the PC while Reddy plays.
