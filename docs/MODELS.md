# Story models: war, palace, sea, homes and animals

Numbers are levels of the story doc; ★ is the main path. Reddy approved every one of these on 24 Dec 2026. Temples: [TEMPLES.md](TEMPLES.md).

**Rule (Reddy): birds and animals must move well.** Film any new or changed animal, close by and from the game's camera, before it goes in: see the end.

## Things

Put one in a level like a temple: `"buildings": [["stilt_house", x, z, turn, size]]`, or in the level editor. Size 1 is the real size. A sixth number lifts it that many metres above the ground (or lays it on a table). Boats find the water by themselves; bridges, hanging lamp, honeycomb and Pushpaka hang a little up unless told otherwise. Big things are solid and can be climbed; small ones are only seen.

### Lanka's war

| Kind | What it is | Good for |
|---|---|---|
| `war_banner` | Torn war banner | ★ Rakshasa camps from Chapter 1 on, broken banner (84) |
| `red_banner` | Red standing banner | Lanka's walls, Prahasta's banners (73). I would swap the emblem |
| `war_drum` | Big drum on a stand | War drums (70, 75). Japanese shape, so I would re-dress it |
| `dhal` | Red and gold Indian shield | Rakshasa captains, palace walls (65) |
| `khanda` | Khanda sword | A sword for rakshasa captains, weapon racks |
| `spear_rack` | Rack of spears | ★ Every rakshasa camp, Lanka's gates (67, 87) |
| `spikes` | Wooden spikes | ★ Barricades round camps and before the gates (67, 71) |
| `siege_ladder` | Siege ladder | ★ Vanaras storming Lanka's walls (67) |
| `broken_cart` | Broken cart | Broken cart and well (10), wreckage after battles |
| `chariot_wheel` | Golden chariot wheel | ★ Wreck of Indrajit's chariot (67) |
| `broken_shields` | Whole, worn and broken shields | Battlefield clutter (67 to 87) |

### Lanka's palace

| Kind | What it is | Good for |
|---|---|---|
| `throne` | Dark spiked throne | ★ Ravana's throne (65). My pick, in black and gold |
| `crown` | Indian crown | ★ Ravana's crown, which Angada knocks off (65) |
| `oil_lamp` | Golden oil lamp | ★ The thousand lamps of Ravana's court (65), lamp-lit night (98, 99) |
| `hanging_lamp` | Hanging oil lamp | ★ Palace halls (65), temples in Kishkindha |
| `clay_lamps` | Clay lamps | ★ River pyre (9), villages (23), ★ homecoming (98, 99) |
| `fire_stands` | Stone fire stands | ★ Palace roof (66), Lanka's gates (87) |
| `carved_door` | Carved red door | ★ Ravana's court (65), Lanka's houses (64) |
| `golden_dome` | Golden dome | Lanka's golden roofs (64), ★ palace roof (66) |
| `treasure` | Treasure heap | ★ Ravana's treasury (94), ★ golden cave (26) |
| `golden_beast` | Golden winged beast | ★ Palace stairs and roof corners (65, 66) |
| `veena` | Veena | ★ Ravana's court (65). He was a master of it |

### Boats

| Kind | What it is | Good for |
|---|---|---|
| `warship` | Beast-headed warship | ★ Rakshasa boats (37), burning ships (40). My pick |
| `fishing_boat` | Small fishing boat | ★ The chained fishermen's boats (37) |
| `rowing_boat` | Rowing boat | ★ Boats adrift in the Makara fight (58) |
| `outrigger` | Outrigger boat | Fishing villages on the shore (34, 40) |
| `sailing_boat` | Old sailing boat | Harbour and far sea (34, 60) |
| `raft` | Log raft | ★ Crossing and bridge building (52 to 56) |

### Birds

| Kind | What it is | Good for |
|---|---|---|
| `garuda_statue` | Garuda statue | Shrine or prayer place for Garuda's gift (69) |
| `great_nest` | Great nest | ★ The eagle's nest (68), ★ Sampati's cliff (31) |
| `cage` | Iron cage | ★ Caged birds (14), prisoners in camps |

### The golden cave

| Kind | What it is | Good for |
|---|---|---|
| `golden_tree` | Golden-leaved tree | ★ Golden trees of the hidden grove (26) |
| `crystals` | Crystal cluster | ★ Walls and floor of the cave (25, 26) |
| `glow_crystals` | Glowing crystals | ★ Lights in the dark cave (25) |
| `cave_rocks` | Hanging and standing cave rocks | ★ The dark cave (25), other caves (18) |
| `golden_deer` | Golden deer | ★ Statue in the golden grove (26), the deer that fooled Rama |

### Camps and villages

| Kind | What it is | Good for |
|---|---|---|
| `clay_house` | Red clay thatched house | ★ Flood villages (11), southern villages (23) |
| `stilt_house` | Bamboo house on stilts | ★ Shore camp (34), fishing villages |
| `pole_hut` | Open pole hut | ★ Shore camp shelters (34), ★ sage's home (19) |
| `village_house` | Village house with veranda | Southern villages (23) |
| `tent` | Large tent | ★ Shore camp (34), army camp at Lanka (60 on) |
| `awning` | Striped cloth shelter | Markets, camps, luggage (97) |
| `campfire` | Campfire with a pot | ★ Shore camp (34), kitchens (48) |
| `clay_stove` | Clay stove and pot | ★ Sage's hearth (19), kitchens (48) |
| `clay_pots` | Old clay pots | Villages, ★ honey grove jars (43 to 45) |
| `baskets` | Woven baskets | Kitchens (48), villages, baggage (17) |
| `fruit_basket` | Basket of fruit | Kitchens (48), ★ honey grove (43) |
| `honeycomb` | Honeycomb | ★ The honey grove (43 to 45) |
| `bullock_cart` | Bullock cart | Baggage carts (17), roads and villages |
| `scroll` | Old scroll | Scrolls to find (27, 35) |
| `bamboo_bridge` | Bamboo bridge | Gorges in the south (21), ★ Kishkindha rivers |
| `rope_bridge` | Rope bridge | ★ Sampati's cliff (31), Rishyamukha (6) |

### Built for the game

| Kind | What it is | Good for |
|---|---|---|
| `pushpaka` | The flying palace, about 14 m long, with a deck to stand on | ★ The flight home (97) |
| `conch` | War conch | Start of each battle day (67 on) |
| `royal_umbrella` | White royal umbrella | ★ Ravana's court (65), ★ coronation (99) |
| `howdah`, `elephant_brow` | Seat and forehead plate; the war elephant wears them by itself | - |

## Animals

Living by themselves in a level: `"animals": [{"kind": "horse", "at": [x, z], "up": 0}]` (slice/roamer.gd: they wander, graze, fly and glide, swim, leap, and keep out of cliffs, walls and the wrong side of the shore). `up` = metres above ground for a bird's seat, or metres below the surface for a swimmer.

For a boss, a ride or a scene use `SliceCreature.make(kind)` (slice/creature.gd): `go(metres a second)` matches the feet to the speed (you move it), `fly(true)` mixes wing beats and glides, `play("strike")` does one movement and `played` tells when it is over, `recover()` gets up again.

| Kind | Good for | Size (wide, high, long) | Movements |
|---|---|---|---|
| `bear` | ★ Jambavan's bears (14 on) | 0.7 x 1.4 x 2.0 m | eat, breathe, idle, strike, hit, sleep, sit, tall, angry, charge, die, run, sneak, trot, walk, rise |
| `bee` | ★ Swarms in the honey grove (44) | 0.1 x 0.0 x 0.1 m | idle, fly |
| `blue_whale` | ★ One giant passing below the bridge (52) | 13.6 x 6.5 x 26.0 m | swim |
| `boar` | The great boar (4). It has no colours yet, I would paint it | 0.5 x 1.0 x 1.8 m | strike, alert, graze, idle, sniff, run, sprint, trot, walk, die, hit |
| `cobra` | ★ Indrajit's serpent arrows (68), ★ dark grove (86) | 2.1 x 1.5 x 3.1 m | idle, watch, rear |
| `crab` | Giant crabs on the shore (35) | 3.0 x 1.5 x 1.6 m | forward, walk, flip, eat, die, beaten, jab, slam, snap, claw |
| `crocodile` | River crocodiles (22), and the head of the ★ Makara boss (58) | 1.6 x 0.8 x 4.6 m | idle, rest, walk, swim, bite, roll |
| `crow` | Battlefields, burnt groves | 0.1 x 0.3 x 0.5 m | idle, peck, look, rise, fly, glide |
| `dolphin` | ★ Bridge building (56), open sea (40) | 0.8 x 0.9 x 2.6 m | swim |
| `garuda` | ★ Garuda driving off the serpents (69), in red and gold | 9.0 x 7.1 x 10.6 m | fly, glide |
| `gold_fish` | ★ Fish in the golden pools (26) | 0.1 x 0.2 x 0.5 m | swim |
| `golden_guardian` | ★ The Golden Guardian (28), covered in gold | 8.9 x 7.0 x 5.7 m | idle, rise, fall |
| `great_eagle` | ★ The eagle's nest (68), sky over Lanka | 2.2 x 0.5 x 1.0 m | fly, glide |
| `horse` | ★ Narantaka's white war horse (79) | 0.6 x 2.1 x 2.6 m | idle, walk, trot, run, paw, graze, look, rear, jump |
| `horse_chariot` | ★ Indrajit's chariot (67), ★ Vajradamshtra's (71), Ravana's (74). In gold for Indra's (89) | 3.1 x 2.6 x 5.6 m | run, idle |
| `humpback` | ★ Whales (52), and small as ★ the baby whale (56) | 8.7 x 3.8 x 13.0 m | swim |
| `jackal` | Battlefield at night (81) | 0.2 x 0.6 x 0.9 m | walk, trot, run, idle, look, sniff, howl, sit, dig |
| `parrot` | ★ Shuka in bird shape (50). His name means parrot | 0.2 x 0.4 x 0.7 m | preen, look, idle, rise, land, hover, fly, attack |
| `sea_reptile` | ★ Body and swim of the Makara boss (58), with the crocodile's head and an elephant trunk added by me | 5.1 x 2.7 x 16.0 m | swim, hunt, turn, dive |
| `sea_serpent` | ★ Sea serpents (52), captives with collars (55) | 2.8 x 8.9 x 4.2 m | idle, strike |
| `turtle` | ★ Turtles who help the bridge (56) | 1.2 x 0.4 x 1.5 m | swim, drift |
| `vulture` | ★ Sampati on his cliff (31), made huge. It stands still, so I must add the movement | 2.2 x 3.2 x 3.6 m | idle |
| `war_elephant` | ★ War elephants of Lanka (71 to 79), with seat | 2.3 x 3.3 x 5.2 m | strike, trample, lying, idle, look, walk, die, lie, get_up, run |

Notes for whoever builds the levels:
- The vulture is Sampati: he sits, breathes, turns his head and shifts his scorched wings. He has no flight, which suits the story.
- `horse_chariot` can stand and gallop, nothing in between; give it at least 5 m/s.
- The game's Makara was already resculpted by the game build; `crocodile` and `sea_reptile` are extra beasts, not a replacement.
- The crab feeds instead of standing. The cobra and golden guardian stay on their spot.
- The spares (grey horse, bronze shield, winged sea monster and so on) were not added.

## Adding or changing a model

1. Put its settings in `tools/models.json`; the words are explained at the top of `tools/prepare_models.mjs`, `move_models.mjs` and `paint_models.mjs`.
2. `node tools/prepare_models.mjs <downloads> slice/assets <name>` (downloads: one folder per id with `src.glb`; the packages it needs are named at its top), then `python3 tools/thing_blocks.py` for solid blocks, then open the project once so Godot imports it. Pictures must be imported VRAM-compressed (`compress/mode=2`).
3. Look at it: `-s res://slice/tests/thing_sheet.gd -- only=<name>` (alone), `-- --slice-pieces only=<name> blocks` (with its solid blocks), `-s res://slice/tests/creature_sheet.gd -- only=<name>` (every movement as a film strip).
4. Animals: `-- --slice-roam only=<name> secs=12 level=<id>` films it living in a real level, near and from the game's camera, and prints how much its feet slide (under 20% looks right; the crab's many feet read higher). Add `quiet` and `--headless` for the numbers alone.
5. Credit the maker in CREDITS.md and slice/assets/credits.json.
