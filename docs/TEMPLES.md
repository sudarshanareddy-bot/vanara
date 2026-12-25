# Temple and ruin pieces

Put one in a level with `"buildings": [["mandapa", x, z, turn, size]]`, or pick it in the level editor under Temples or Lanka.
Numbers are levels of the story doc; ★ is the main path. Size 1 is the real size; the front looks along +z.

| Kind | What it is | Good for |
|---|---|---|
| `mandapa` | Pillared hall. Open stone hall in the Hampi style; walk in, climb the roof | ★ Kishkindha palace and city (1, 2, 12), Kishkindha games (100) |
| `mandapa_ruin` | Ruined hall. The same hall fallen in, half its roof gone | ★ Old temple in the valley (15), ★ Rishyamukha hill (6) |
| `hill_shrine` | Hill shrine. Small shrine with a stepped tower | Hilltops and lookouts all over Kishkindha, ★ Rishyamukha hill (6) |
| `lamp_tower` | Lamp tower. Tall stone pillar for temple lamps | ★ River pyre at dusk (9), temple courts, villages with lamps (23) |
| `well` | Well. Old village well with stone posts | Broken cart and well (10), ★ flood villages (11) |
| `balance_gate` | Tall gate. Two carved posts and a beam, as at Hampi | ★ Duel at the gates of Kishkindha (8), palace road |
| `steps` | River steps. Wide steps down to water | ★ River pyre (9), Pampa lake (5), ★ shore camp (34) |
| `tank` | Temple tank. Square stepped pool | Pampa lake (5), palace garden (1, 2) |
| `court_wall` | Temple wall. Wall that runs around a court | Kishkindha city and every large temple |
| `court_wall_broken` | Broken wall. The same wall, collapsed | ★ Old temple (15), ★ ruined shrine in the quarry (53) |
| `cave` | Cave shrine. Boulders over a pillared doorway | Rama's cave on Prasravana, caves of the search (18), ★ the dark cave (25) |
| `shrine_carved` | Carved shrine. Scan of a real 12th century shrine | ★ The first grove (prologue), ★ old temple (15) |
| `royal_platform` | Royal platform, Hampi. Huge carved platform to climb and fight on | Training ground (2), ★ duel (8), ★ games (100) |
| `temple_red` | Red stone temple. Tall ribbed red tower | Search to the south (17 to 23), seen on the horizon |
| `round_ruin` | Round ruin, Sri Lanka. The round relic house at Polonnaruwa | ★ Lanka's shore (60), the grove outside the city |
| `guardian` | Gate guardian. Fanged giant with a club | ★ Lanka's southern gate (87), either side of Ravana's doors (65) |
| `split_gate` | Split gateway. Two tall carved halves with a path between | ★ Lanka's shore road (60), ★ southern gate (87) |
| `stone_chariot` | Stone chariot, Hampi. The famous stone chariot. One special place only | Kishkindha palace court (1), ★ games (100) |
| `narasimha` | Narasimha, Hampi. Great seated lion-man | ★ Old temple in the valley (15), a prayer place for his gift |
| `tower_a` | Temple tower A. Sandstone tower | Skyline of Kishkindha and the southern road |
| `tower_b` | Temple tower B. Second shape | Skyline of Kishkindha and the southern road |
| `tower_c` | Temple tower C. Third shape | Skyline of Kishkindha and the southern road |
| `rock_peak` | Rocky hill. Climbable crag | ★ Rishyamukha hill (6), ★ Sampati's cliff (31) |
| `relief_wall` | Carved wall, Mahabalipuram. A long wall of carved figures | ★ The shore before Lanka (34), caves (18) |
| `pillar_carved` | Carved pillar. Single temple pillar | Halls and fallen ruins everywhere |
| `lanka_wall` | Lanka: city wall. Dark stone, gold trim | ★ Every level under Lanka's walls (60 to 87) |
| `lanka_gate` | Lanka: city gate. Two round towers and gold domes | ★ The four gates of Lanka (67, 71, 79, 87) |
| `lanka_tower` | Lanka: seven-storey palace. Ravana's palace, climbable | ★ Palace roof (66), Ravana's tower (62) |
| `lanka_hall` | Lanka: pillared hall. Gold-capped hall | ★ Ravana's court (65), city roofs (64) |
| `stone_temple` | Tall stone temple. Steep temple with a stair to its door | Skyline on the way south, ★ temple in the golden grove (26) |
| `terrace_ruin` | Ruined terrace. Low mossy platform | Clearings in the forest, ★ old temple (15) |
| `doorway` | Carved doorway. A doorway standing alone, open to walk through | ★ Golden cave entrance (26), ruins |
| `carved_base` | Carved temple base. Scan of a carved wall foot | Fallen temples, ★ quarry shrine (53) |
| `pillar_yali` | Lion-beast pillar. Pillar with rearing beasts | Kishkindha palace (1), ★ palace roofs (12) |
| `lion_seated` | Seated lion. Old stone lion | Temple steps in Kishkindha |
| `hero_stone` | Hero stone. Carved memorial to a fallen fighter | ★ River pyre (9), battlefields, lore leaves |
| `lion_guard` | Lion guard. Snarling stone lion | ★ Lanka's gates and palace stairs (65, 87) |
| `naga` | Serpent rail. Rearing stone serpent | ★ Lanka's bridges and stairs, ★ Indrajit's grove (86) |
| `palace_tower` | Palace tower. Slim domed palace tower | Lanka's city roofs (64), ★ palace roof (66) |
| `lanka_temple` | Lanka: great temple. Broad many-tiered temple | Lanka's skyline (60, 64) |

## Adding another

- Own pieces: add a function to `tools/make_temple_pieces.py`, then run it with Blender's Python.
- Downloads: add a line to SPECS in `tools/prepare_ruins.py`. It makes a light copy and `<kind>.blocks.json`, the solid boxes he stands on: `[x, z, half width, half depth, bottom, top]`. `way` keeps a doorway open.
- Give the kind a look in SCANS in `slice/buildings.gd`, a name in `slice/editor/things.gd` and a line in `CREDITS.md` and `slice/assets/credits.json`.
- Look at it: `-- --slice-pieces only=mandapa` saves `shots/pieces/mandapa.jpg`; add `blocks` to see the solid boxes in red.

### See it before anyone else does (no exceptions)

A scan was once taken in after one look from the front. From above, where the
player looks, its top was a heap of torn junk, and it stood in 64 places. So:

1. `-- --slice-crude above only=mandapa` draws the piece from above from four
   sides, in its game stone: `shots/crude/above_build_0.jpg`. `in=env/kish` does a
   whole folder of plants, rocks or props.
2. Look at the picture. Torn edges, holes, a missing or melted top, floor sheets
   that came along, smeared colours: mend it, make our own, or leave it out.
3. Then see it standing in a level, at the player's camera:
   `-- --slice-lush level=<id> tag=look at=x,z`.
4. Only now place it in more levels.

Free scans are photographed by people standing on the ground: nobody has seen
their tops. Distrust them all.
