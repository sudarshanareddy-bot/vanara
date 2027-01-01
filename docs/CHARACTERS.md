# Giving a character a new model

One character is two files in `slice/characters`:

| File | What it is |
|---|---|
| `hanuman.glb` | The artist's model. Not there? Then the game uses the body it has now. |
| `hanuman.json` | His card: how tall he is, how he stands, where his fists close. |

To swap somebody: **put in the `.glb` with the right name. That is all.** Every walk,
blow, fall, weapon and scene goes on as before. To go back: take the file out again.

## For the artist

New files from the 3D project: run `python3 tools/mend_noses.py slice/characters/*.glb` before the import. It closes the daylight between nose and face where a model has it, and leaves the others alone.

1. **Any person-shaped body.** Any size, thin or broad, long arms or short. The game
   measures it and scales it to the height on the card.
2. **Arms down or straight out** (A-pose or T-pose), standing straight, legs a little
   apart, hands empty and open, mouth closed.
3. **Bones with the usual names.** Mixamo's free automatic bones work as they come. So do
   names from Blender's Rigify, Unreal and Godot. Needed: hips, three for the spine, neck,
   head, and on each side shoulder, upper arm, lower arm, hand, thigh, shin, foot, toe.
4. **Good to have:** three bones in each finger (hands then really close round a weapon);
   `tail.01` to `tail.10`; for a dhoti or skirt `cloth_f.01` to `03` down the front and
   `cloth_b.01` to `03` down the back: they swing by themselves. A model to copy the bones
   from: `slice/assets/angada/angada.glb`.
5. **Crown, jewels, armour, clothes** are part of the model and tied to the bones
   beneath them (a crown to the head alone). **No weapon in the hand:** the game gives it.
6. **Colours** as pictures inside the file, or painted on the points. Up to 60,000
   triangles, 25,000 for those who come in groups.
7. Reddy's rules for all of them: dignified, fully dressed, no staring white eyes, no grins.

## Putting it in

1. Save it as `slice/characters/<name>.glb`. The names are those of the cards; the
   rakshasas begin with `r_` (`r_warrior`, `r_archer`).
2. `godot --headless --import`
3. `godot --headless -s res://slice/characters/check.gd -- <name>` says in plain words what
   is missing.
4. **Look at him from all sides, moving and holding something, before he goes into the
   game:** `godot res://slice/tests/rak_row.tscn -- who=<name>:gada,<name>:khadga,<name>:bow clip=Idle,Jog_Fwd:0.3,Overhead_Slam:0.35 turn=0,90,180 out=/tmp/look.png`
5. Play a fight and a talk with him: `godot -- --blocky old-world level=c1_06_border`.

## Weapons

The same way: `slice/characters/weapons/<name>.glb` takes the place of the weapon built in code
(`slice/poly/poly_arms.gd`), in every hand that carries it; without the file nothing changes.
Names: `mace` (Angada's), `gada`, `khadga`, `spear`, `trident`, `parashu`, `club`, `staff`, `shield`,
`sapling`, `sling`, `arrow`, `bow`, `kodanda`, `unstrung`, `bow_royal` and `arrow_royal` (Rama and Lakshmana). Real size in metres, the middle of the fist at the
origin, the shaft along +Y, the edge along +X. `bow` is also used for `kodanda` and `unstrung` when they have no
file; the code puts in the string. The arrow points up in its file and is turned in the fist and in flight.

To see a new Angada in the real game, every movement from close by:
`godot --fixed-fps 24 -- --blocky old-world --slice-model scene=running,air,roll,climb,swim,hanging,sitting,mace,heavy,spear,sling,close,bends out=/tmp`
(a sheet of pictures each). For the others `rak_row.tscn` with `sway=1.2`, or their clothes hang stiff.

## The card

| Key | Meaning |
|---|---|
| `tall` | Metres to the top of the head, without the crown. For rakshasas the kind says it (`slice/rakshasa.gd`, `slice/boss`). In a fight; in a scene the card says it, and a card without it turns into a vanara of the crowd. |
| `model`, `without` | Borrows another's model and leaves out one thing he wears (`sugriva_exile`: Sugriva without the crown). |
| `bearing` | How he stands when he is at ease: a name from `slice/poly/poly_stance.gd`. |
| `body` | The body he has as long as there is no `.glb` (`slice/poly/cast`). |
| `size` | 1.05 makes the new model 5 % larger, if a big head or hood fooled the measure. |
| `held` | `{"R": [x, y, z], "L": [x, y, z]}` metres from the wrist to the middle of the closed fist. Only if a weapon does not sit right; otherwise the game measures the hand. |
| (from `held`) | Thick hands: joined palms keep further apart by themselves (`SliceManners.palm`). After changing `held`, run `forge_manners.gd` for that name. |
| `bow_turn` | Degrees a bow (not a shield) is turned about its own length in his fist. Rama and Lakshmana: -40, so that the string passes in front of the wrist. |
| `cloth_clear` | For a great belly: how far a thigh may rise before it lifts the cloth. |

`_roles.json` says who in the stories wears whose body, and who stands in a crowd.

## Tried

25 December 2026: Angada was given a broader body made with his arms straight out and no
tail, a warrior a thin long-armed one with pictures for colours, a third had Mixamo's bone
names, a hundred times the size and its back to us. All three walked, fought, held their
weapons and fell in the game without a line of code. Import and check take under a minute;
looking at him properly takes ten more. The work is in `slice/characters/book.gd`.

## How each one moves

Everybody shares one set of clips. Who has a set of his own is in `slice/anim/manners.gd`: how he
stands, what he does now and then, how he speaks with his hands and listens, his walk, run and blows.
A clip there with a common name ("Idle", "Walk") takes that one's place for him everywhere.

1. Give him a file of his own, `slice/anim/people/<who>.gd`, with `static func clips()`, `const LIFE`, `const BLOWS` (patterns: Hanuman and Jambavan in `slice/anim/manners.gd`). Channels: `slice/anim/forge.gd`; walks and runs from a few measures: `slice/anim/gait.gd`. A leaning chest carries the hands down with it: measure, or aim about 0.14 m higher.
2. `godot --headless -s res://tools/forge_manners.gd -- <name>` makes the clips on his own body. **Again after his model changes.**
3. Look: `slice/tests/cast_film.tscn` (its first lines say how; `old` shows the common clips). A talk in a real level: `--slice-story scene=heard`.

4. Elbows: `godot --headless -s res://tools/arms_check.gd -- who=<name>` must end with "arms ok".
5. Check: `godot --headless -s res://tools/pose_check.gd -- <name>` finds feet in the ground or in the air, feet that slide and hands inside the body (`all`: sitting and kneeling too).
   One picture of many moments: `slice/tests/pose_sheet.tscn`. A companion in a level: `--slice-allies scene=follow,fight who=<name> near` (`lame` for Laghu's limp).

**What is already made.** Look here before making a movement:
- `slice/anim/gestures.gd`: about 30 gestures (give, shrug, ask, count, chin, hips, Wave, Cheer ...); `SliceGestures.fill` gives a person those that suit him.
- `slice/anim/shared.gd`: everybody can do these (point, kneel, hug, sit, bench, hold out and take, wounded, carry).
- `slice/anim/festive.gd`: lamps, clapping, dancing, flute, drum, table, rail, a child that looks up, tugs, listens. `WHO` there says who has which. Flute and drum appear by themselves (`"prop"`).
- `slice/anim/giving.gd`: an armlet fastened, a garland or pearls from neck to neck, sandals, a cloth unwrapped, a ring, a rope hauled, a hand laid on a head at the rock, the veena, bread, the mace to the sky. Its first lines list them; add a name to `WHO` and make that person's clips again.
- The same file, for chapters 3 and 4: Sugriva lolls on his couch, talks from it, falls asleep, rises (`Loll*`); Angada takes, holds and puts down a cup, kneels and lays something down, holds out his palm; Jambavan dozes and wakes (`Doze*`); Laghu ties a knot; Lakshmana lowers bow and arrow, ashamed (`people/lakshmana.gd`). Shuka has his own body and movements: `who: "shuka"`. SITA CARRIED OFF: `Carried` (on Ravana's arm, in the air) and `Car_Call` (in the chariot, a hand at the rail): she reaches for the forest and calls.
- Turning: `turns` in a scene is how fast (2.5 slow, 5 usual, 11 startled; above 30 at once). A body gathers way before it turns (`_turned` in `theatre/scene.gd`).
- **People of a crowd** need no file: `SliceManners.SETS` gives each card one of young, young_2, woman, woman_2, guard, elder (_2 is the mirror image); children have `child`.
- **Sticks** (`SliceManners.STICKS`): Laghu's and the elder's cane, Dadhimukha's goad. For what needs both hands (`DOWN`, all of festive.gd) the stick lies on the ground meanwhile.
- **Laghu's limp**: from chapter 6 on by itself (`slice/level.gd`). In the scene where he is hurt: `SliceManners.hurt(laghu)`, and he limps from then on.

- **With a child** (Laghu is 1.25 m): `Shoulder_Low`, `Give_Low`, `Bless` (hand on his head), `Hug_Low`, all 0.55 to 0.6 m apart.
- **Carrying somebody**: `carrier.carry(laghu)`, the carrier in `Bear` or `Bear_Walk`; Laghu then lies across his arms (`Borne`). `carrier.put_down()` ends it. In a scene file: `"bears": "laghu"` with the carrier, `"clip": "Borne"` with Laghu.

Heights and distances in a clip are those of a man of 1.8 m; the clip shrinks with the body.
Empty hands are kept out of chest and belly by themselves (`slice/anim/trunk.gd` measures each body).

Hands belong above the chest in a talk: the text covers everything below.

**Rakshasas and bosses.** One file each, `slice/anim/people/r_*.gd`, `kumbhakarna.gd`, `ravana.gd`, built with `slice/anim/brood.gd`
(how he stands and waits, walk, sidesteps, being struck, falling, blows from the windup to the follow-through).
- A trade on a body of another kind has `const BODY` in its file and `"ways"` in `slice/rakshasa.gd` (shield bearer, stalker).
- A blow's `hit` is the moment it lands. The game stretches the clip so that this falls on the end of the windup: the parry hangs on it, so change the movement, not the seconds.
- Clips for one moment: `Notice`, `Lookout_Idle`, `Ward_Hold`, `Shield_Jolt`, `Bow_Ride`, `Bow_Loose`, `Mirror_Still`, `Ground_Reach`, `Tear_Tree`, `In_Mud`, `Stamp_L`, `Stamp_R`. Without one of his own he does the common one (`own_or` in `slice/demon.gd`).
- Make and measure: `tools/brood.sh [names]` (feet, weapon, arms, jumps; `/tmp/brood.log`). `tools/brood_check.gd -- <name> live` measures what the game shows after `slice/clear.gd`; what counts is that this one is clean.
- Look: `slice/tests/brood_film.tscn` on a plain floor (`who= do=Idle:3,Walk:3 out= fps=`), then `tools/sheet.sh`; in a fight `--slice-fight scene=foes foe=brute struck near quick every=4`, `scene=ranks who=captain`, `--slice-boss scene=moves boss=x level=<id> only=club far=2.4 turn=60`.
- **Wrists, back, neck**: `"joints": true` in `LIFE` gives a body limits there (`SliceForge.JOINTS`) and a calmer `slice/clear.gd`. Measure: `godot --headless --fixed-fps 60 -s res://tools/joints_check.gd -- who=r_mahaparshva`. So far Mahaparshva and Vikata (also the Tree-Feller's body); the other bosses need it, then a look at a film strip.
- A broad body does not hold a weapon in both hands before its belly: the arms are pressed into it. One hand, the other open at his side (`SliceBrood.broad`, `axe_lunge`).
- Compare with an older version: `brood_film.tscn -- ... clips=/tmp/old.res` (that .res from git), `old` for the common clips.
- What a fallen one held drops from his hand: `slice/let_go.gd`.
- `r_mother` (chapter 11) wears the vanara mother's body until a rakshasa woman exists: then change `BODY` and make the clips again.

**A face that moves.** A model may bring the shapes `blink`, `open` and `brows` (0 to 1). `slice/characters/book.gd`
carries them over, `slice/anim/face.gd` plays them: he blinks by himself, his mouth speaks the line in every talk and
scene, `mood` in a scene draws his brows. Nothing has to be set up; a model without the shapes simply has none.

**A scene of the script** (`slice/theatre/scene.gd`, its first lines list everything): data in
`slice/stories/scenes/<name>.json`, the example is `kings_hall.json`. Movements made for one scene: `slice/anim/stagings.gd`.
- `"set": "kings_hall"` plays it in a room of its own; without it, on the land.
- `steps` with `go`: he walks there and his feet keep pace. `then`: what he does after. `soft: [0, 0]`: he is already walking when the picture begins.
- **By itself, unless the scene says otherwise** (`slice/theatre/heed.gd`): whoever listens looks at the one who speaks, a moment later than he begins; whoever speaks looks at the one he faces or answers, and his hands speak when he only stands ("Idle") and the line is long enough. `"eyes": null` = he looks at nobody (grief, guilt). Who mourns, prays, sleeps, fights or carries is left alone (`BUSY` there).
- **After a cut** everybody is already at what he does, looks where he shall look, and his hands are where they belong. Within a picture head and hands travel ("gaze" and "reach" change how fast). Two shots with the same camera count as one picture.
- Who goes over the ground walks, also without `steps`; Angada (the player himself) looks and steps like everybody else.
- **A thing in his hands** (`in_hands`): who only stands, walks or talks carries it before himself (`_bears` in scene.gd), unless the scene gives `hands`. A thing with a height under -0.1 hangs from the arm.
- **Somebody who walks off** turns on his feet first and then goes; a step back under 0.9 m is walked backwards. Heads look up at most 17 degrees, the eyes do the rest: more folds the throat. Who has a stick (`STICKS`) uses his own talk instead of "Idle_Talking".
- **Out of breath**: `SliceBreath.of(skel).spent` 0 to 1 (`slice/anim/breath.gd`). Angada tires in fights by himself (`hero.gd tire`), and it is seen in the scene that follows.
- `cues` change what somebody does, or who speaks, in the middle of a picture.
- `hands` with `at: ["vali", "DEF-forearm.L", x, up, z]`, `skin`, `along`, `pole`: a hand on somebody's arm or shoulder.
- See it: `-- --blocky old-world --slice-tests part=scene level=c1_08_duel take=words file=res://slice/stories/scenes/kings_hall.json each=3` (stills in `shots/scene`, 2 minutes); with `movie` and godot's `--write-movie <file.avi>` a film (14 minutes).

- **Hands on somebody**, by name: `"hands": "bless:angada"` (his right hand on that head), `shoulder:`, `arm:`, `hug:` (round the shoulders), `hug_low:` (round the waist). `{}` lets go. Two who hug stand 0.6 m apart, clip `Hug` for both.
- **Things** (`thing:<name>`, `slice/theatre/things.gd`): `in_hands: ["rama", "both", x, up, z]` carries it, `worn: ["vali", "DEF-spine.003", x, up, z, turn, tip]` puts it on a body, `in_arms` carries a person. A cue may hand it on or `show` it.
- Sizes of cloth and garlands follow the body: measure the new chest when a model changes (`garland` is Vali's, `garland_slim` Sugriva's).
- `heads: [ids]`: whose heads must be whole in the picture. `eyes`: a person, a place, or null; it follows a seated head too.
- An arrow or anything that flies past its aim needs a `face` far beyond it, or it turns round at the end.
- **Write a scene** in `tools/stage/ch<n>.py` (helpers: `tools/stage/stage.py`, example `ch11.py`): it knows where everybody stands and how tall he is, so a camera is `over("angada", "rama")` or `two("sita", "hanuman")`, and a walk is `"walk": (x, z)`. The older scenes were written by hand.
- **Watch it move without pictures**: `tools/stage/watch.sh c1_08_duel 0,0 garland_1 the_goodbye` (15 seconds) names feet that slide, float or sink, jerks, people inside each other, somebody who kneels and gets up again. Pictures: `tools/stage/look.sh 2 <scene>` (50 seconds). `heads` prints eye heights. `at=x,z,turn` plays it on another spot of the level.
- **Look at a scene in its real level without pictures**: `tools/stage/places.sh rw_last_2 [spear,gold]` names movements a person does not have (they silently keep the last pose), a camera inside a wall, a person or leaves, hidden speakers, heads out of the picture, people on roofs or in the ground. No arguments: every level, about 40 minutes, logs in `/tmp/places/`. Then `tools/stage/see.sh <level> <moments per picture> <step>` for the stills.
- **Who hangs in the air?** `tools/stage/ground.sh <level> [steps]` (no pictures, about a minute a level) measures feet, hands and hips against what is really drawn under them. "IN" is often only a knee against something; birds and riders are named too.
- **A scene in motion, in its real level**: `tools/stage/motion.sh <level> <step>` (about a minute, two at once at most), sheet `/tmp/motion/<level>_<step>.jpg`, a picture whenever somebody has moved. `EXTRA="shot=3 last=5 stir=0.9 rest=3"`; larger with `W=640 SIZE=960x540`. One step at a time: with several in one run, people of the level who lie there (Rama and Lakshmana bound) are missing.
- **Many scenes, few tokens**: `tools/stage/queue.sh <list>` draws them two at a time, `sheet_small.py` puts several scenes on one small sheet, `scene_text.py <level> <step> [pictures]` prints a scene shortly, `mends.py` writes mends from a short script. `part=scene ... heights=x0,z0,x1,z1,step last=-1` prints how high the ground is over the water.
- A height over 1.5 m in `at`, `from` counts from the middle of the scene, a smaller one from what is under the person.
- **Put a changed scene into its level with `tools/stage/put_in.py`**, never by running the level's recipe again: fights, lamps and keys were added to finished levels afterwards and the recipe drops them. A small mend of one picture goes into `tools/stage/mends.json` (`tools/stage/mend.py` puts them on).
- Feet take steps by themselves when somebody turns or stops in a scene (`slice/anim/steps.gd`), and who walks looks where he goes; `face` counts again when he is there.
- A clip that is over is not played twice: he goes on to what follows it, a gesture ends in the way he stands, kneels or sits. Only Talk and Hear go round.
- A small thing in the fist: `fist: [id, "R"]`. An armlet: `on: [id, "L", 0.5]`. Somebody without a body of his own: `who` in the cast (Bharata has Lakshmana's until his comes).
- Try scenes on a bare floor, several in one run, nothing drawn between two pictures: `part=scene level=c1_08_duel take=words file=garland_1,garland_2 each=2 bare`; `shot=8 last=10` only those, `drawn` when sparks and dust matter.
- **Chapters 1 and 2**, in order: boy_in_the_tree, boys_are_back, golden_bundle, the_arrow, gate_hall_1, gate_hall_2, the_reason, garland_1, garland_2, the_goodbye, morning, four_months. Each file's `about` says what ground it needs.

What works without a moving face: people from behind or in profile, over a shoulder, dark against a bright door; one big movement
to a line; a silence with the eyes on the floor; somebody who walks on while the other speaks. What does not: a long look at a
closed mouth, hands close to the chest (they go into the armour), two people nearer than 0.95 m who do not hold each other, somebody small behind somebody big.
