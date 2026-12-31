# Camera changes and Reddy's rule for walls, all levels (31 Dec)

Read when a level's camera areas or buildings are changed. Counted along the drawn way through the level data (a robot is often set down, so it sees fewer); a change = another direction, tilt or distance. "Walls" = Reddy's rule in MAKING-LEVELS.md, measured with `tools/check.sh lie:<level id>`: tall built pieces within 14 m of the way, from south to east of it. The measure reckons with the usual camera and counts pieces, it has not looked at each; streets have houses on both sides.

| Level | Before | Now | What is left, and why | Walls follow the rule? |
|---|---|---|---|---|
| Fire in the Sacred Grove | 4 | 2 | the burning trees and their water (puzzle) | no: ruins at -36, 103 to 132 |
| The First Lamp of Harvest | 2 | 2 | the lamp (great moment) | yes |
| The Forbidden Hill | 6 | 4 | stepwell, gorge (puzzles) | yes |
| The Hall of Two Doors | 15 | 8 | three courts, galleries (puzzles); a solved court no longer changes the picture | no: court walls at -24, 12 and -48, 72 to 96 |
| Brother Against Brother | 0 | 0 | one low picture along the street | no: the street has houses on both sides |
| Farewell to Vali | 3 | 1 | the pyre (great moment) | no: the same street |
| Four Months of Rain | 0 | 0 | | no: 144, 144 to 156 |
| The Drowned Fort | 0 | 0 | | no: walls along x -12, z 12 to 108 |
| A Stranger in the Palace | 4 | 2 | the corridor at 3, 145: its roofs and walls hide him from the usual camera | no: seven single pieces |
| The March of the Bears | 8 | 2 | the beacon (great moment) | no: the cut bridge at 48, 96 |
| The River of Sails | 0 | 0 | | one piece at 96, 444 |
| The Smoke Captain | 2 | 0 | | yes |
| The Sage's Curse | 3 | 2 | canyon, river stair (puzzle) | one piece at 84, 120 |
| The Falling Water | 5 | 3 | the fall (one picture from foot to edge), the river ride | yes |
| The Sleeping Asura (old) | 0 | 0 | | yes |
| The Lightless Cave | 2 | 0 | | one piece at 0, 24 |
| The House of the Sun | 2 | 0 | | no: four pieces |
| The Palace of Maya | 3 | 1 | the sleeping door (puzzle) | no: 36, 60 and two more |
| Hanuman's Leap | 0 | 0 | | one piece at 0, 120 |
| The Waiting Fires 1 / 2 / 3 / 4 | 8 / 1 / 0 / 6 | 0 / 1 / 0 / 0 | each part has one picture throughout | 1 yes; 2, 3 camp houses on both sides; 4 no: huts at 0, 96 to 108 |
| The Stolen Shadows | 3 | 3 | the lookout over the sea, the Seizer's rocks | yes, but the lookout rock stands on the right and turns the picture |
| The Honey Grove (old) | 0 | 0 | | no: -24 to 0, 48 to 72 |
| Rama and the Ocean (old) | 0 | 0 | | one piece at -12, 36 |
| The Smallest Builder | 1 | 7 | three gaps seen from above (puzzles). They had been lost: the picture for the whole level kept them from ever showing | yes |
| The Chained Sea Beasts | 12 | 11 | the parted ways: from the usual camera the wall of water hides him; the Makara | yes, but the Makara lies below the picture's edge, so the camera turns to him |
| The Far Shore (old) | 0 | 0 | | yes |
| Ravana's Court | 8 | 8 | street, hall, ledges, two courtyards. Not cut: high walls, no picture could be made to prove it | no: street and roofs, 27 pieces |
| The Gates of Lanka | 0 | 0 | one picture throughout | no: the tower at 48, 24 |
| The Serpent Towers | flying | flying | his own flight, 8 turns | yes |
| The Stealer of Faces, The Road of the Wounded (old) | 0 | 0 | | yes |
| The Waking Giant 1 / 2 | 2 / 0 | 2 / 0 | only nearer and farther, no turn | 1 no: 0, 216; 2 yes |
| Indrajit's Last Rite 1 / 2 | 1 / 0 | 0 / 0 | | yes |
| Rama and Ravana (old) | 0 | 0 | | two pieces at -24, 60, one at -12, 24 |
| The Lamps of Ayodhya (old) | 0 | 0 | | no: streets on both sides |

Also: the picture no longer sinks low by itself on every hill and roof, only on a lookout that a level names (`lookouts.gd`); no level names one today.

## Looked at from the play camera (31 Dec, after the measuring)

The window in walls now grows when he is hidden (`slice/veil.gd`), so a wall on the wrong side no longer hides him, foes or a puzzle. Pictures were made at the measured places.
- Moved: the pavilion of The Hall of Two Doors, from the right of the road to the upper left (20, 13).
- Hid him before, open now: the four cross walls of The Drowned Fort; roofs and pillars of A Stranger in the Palace; the temple gate at 18, 42 in The House of the Sun; Ravana's Court (rampart, street, roofs, both courtyards); the huts of The Waiting Fires 4.
- Nothing hidden: Fire in the Sacred Grove, Farewell to Vali, Four Months of Rain (only inside the cave's rock, off the way), The March of the Bears, The Palace of Maya, The Waking Giant 1, The Gates of Lanka.
- Still stand on the wrong side by the rule (they open, they were not turned): The Drowned Fort's cross walls, A Stranger in the Palace, Ravana's Court roofs, the streets of Farewell to Vali and Brother Against Brother.
- Also looked at, nothing hidden: Brother Against Brother, The Waiting Fires 2, The Honey Grove (old).
- The Waiting Fires 3: he is seen, the houses open (the black pictures were the tool's: it cut a scene in its fade; `MORE=done=cool tools/look_quick.sh ...`). Not touched: The Lamps of Ayodhya.
