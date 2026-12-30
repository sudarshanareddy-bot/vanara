# Chapters 5 and 6: one page a level
30 December 2026, by "Rework chapters 5 and 6". For the threads, not for Reddy. "V" = in Valmiki's Ramayana (book, sarga), read in a translation today. "Ours" = our invention. Scenes and words: `/mnt/project-files/script/new/chapter-5.md` and `chapter-6.md`; the scene names below are the ones used there.

## The bar (Reddy, 30 Dec 06:53)
His example is the dragon chapter of Split Fiction (first rule in the-split.md): the level is built around one power, the power grows, and every solution makes one say "of course, that is what this power would do". So each chapter has ONE power that grows three times, each step opens a new kind of answer, and the boss needs all of them.

| | Varuna, chapter 5: water gives life | Surya, chapter 6: light shows the truth |
|---|---|---|
| Step 1 | **The breath of rain.** Rain stands in a hollow for 8 s before the cursed earth drinks it. Lotus leaves open on it and rise with it: they lift him, and whoever cannot climb. | **The small sun.** He carries it or leaves it; a second press calls it back to him. Stone lotuses open in its light and bear him. What lives in the dark stands still in it. |
| Step 2 | **What has roots wakes.** Water that runs down a dead wall wakes vines there: a way up, as long as it runs. | **The long ray.** Set into a bronze mirror, the sun becomes a ray that goes on from mirror to mirror. Lotuses open and creatures freeze along all of it. False walls cannot bear it. |
| Step 3 | **The rain walks.** Hold the button, and the cloud goes where he points. He leads a whole river home with it. | **Shadows.** What throws no shadow is not there. What throws a shadow is there, even if nobody can see it. |
| Boss | The Asura: hollows, vines and the walking rain in one fight | Maya's guardian: the sun left behind, the ray and the shadow in one fight |

The step is GIVEN at a moment of the story, tried at once in a safe place, and only then asked for. Older steps stay in use.

## What was wrong with the old levels (filmed today)
- The Falling Water: white dishes stand on bare terraces, joined by flat blue ribbons. Nothing says "waterfall". The pattern looks like a diagram. He can climb every cliff, so the vines are decoration. The puzzle is "wait, then click in the right order".
- Everywhere: the task text explains the answer; the pieces look like pieces and not like a place.
So: **no dishes, no ribbons, no plates, no 2D line.** Basins are bowls worn into the cliff, water falls as water, the way is read from the land.

## Rules for all six
1. **Measures** (from mover.gd): single jump 2.1 m up, double 3.9 m up, about 8.4 m far. So a step he must not jump is 5 m or more, a gap 11 m or more.
2. **Why he cannot simply climb.** Chapter 5: the curse has turned the cliffs to flaking shale; it breaks off in his hand and he slides down (dust, falling flakes, seen and tried in the first minute). Living roots hold rock together, so he climbs where something grows, and when the water is back he can climb everywhere. Chapter 6: wet black rock, then polished stone and gold. Code: `mover.tied`, set by the level's own script. Trees, vines and ledges always hold.
3. **A careless player** loses seconds, never a step. Nothing can be brought into a state from which it cannot be solved: water sinks, vines dry, the sun comes back when called.
4. **No text explains an answer.** The first use of each step is so small that it cannot be missed. After 60 s without progress somebody of the party says one natural line.
5. **Camera**: usual; "wall view" (looks straight at the fall, follows him up, he moves freely, nothing is cut open, no line); low behind him at the four great moments. No 2D.
6. Every fight stands on ground where the power has something to do, and can be won without it.

---
# CHAPTER 5, VARUNA

## 1. The Sage's Curse
**Feeling** thirst and guilt. **Idea** a grief that made everything around it die. **Land** a dry river canyon among grey hills, 25 m deep, terraces of old river steps (ghats); at its end a giant dead banyan, seen from the first step on. Clouds that never rain. No bird, no insect, no wind (V Kish. 48: no animals, no leaves, dry streams).
**Places**
1. The rim. "Twenty knots". The party walks with bent heads. He tries the shale, it breaks.
2. The river bed. **Reading the land, without a power**: water has left signs. Round stones lie where it ran, sharp ones where it never did; roots reach toward old water; a pale line on the rock shows how high it stood. Three forks, each fork read by one more sign than the last. A wrong arm ends after 15 s at something worth seeing (a boat on dry ground; a ring of dead trees that all lean one way), never at a wall.
3. "Nobody will thank him": the green shoot, his last mouthful.
4. The last cistern, held by rakshasas who sell nothing and share nothing. **Fight**: 2 warriors, 1 scout; then a brute and an archer on the steps. The cistern breaks in the fight: the water is gone in one breath, and the player sees how fast this earth drinks.
5. The banyan and "The boy's hut". The well is full of stones: four he lifts, the last he strikes. Varuna. **STEP 1 is given**: the first drop.
6. **The river steps.** The canyon's old locks: hollows between stone sills. Jambavan and two who are too weak to climb must get up to the head of the canyon.
**Puzzle: the breath of rain.** Water stands 8 s, then sinks in 3 s. Leaves rise with it, and carry.
- a. He himself: a hollow with walls of 5 m. Rain on his own feet: the leaf lifts him out. (One hollow, one answer.)
- b. Jambavan stands in the hollow, Angada above. Rain, Jambavan rises and steps off. (It works for others.)
- c. Two hollows, one 5 m above the other, the sill between them 1.5 m wide. The leaf can slide over a sill only if there is water on both sides. Rain on the UPPER one first, then on the lower one: 8 s are enough, 3.6 s of rain and 2 s of rising. The other order: the leaf comes up to a dry hollow and sinks again. Nothing is lost.
- d. Three hollows, and the middle one is cracked (4 s). Order top, bottom, middle: when the middle fills, both neighbours still stand. Times on paper: top at 0, holds until 11.6 with its rain; bottom at 2.5, until 14; middle at 5, until 12.5. The passage takes 3 s, from 7 to 10. Spare: 1.6 s. Widen the top one to 10 s if a tester fails three times.
**Why it cannot be skipped** the task ends when the three OLD ones are up. He may run ahead; the camera stays with him.
**Find** the toy boat (place 2, wrong arm). It is the boy's. If he brings it, Laghu sets it on the water of hollow d. The first thing that has floated here in years.
**Fight 2** at the head of the canyon: 5 rakshasas in the sage's terraces. Rain makes mud, mud holds them. Easy, joyful: the first time that something works.
**End** above the canyon stands a dry wall, 40 m high.
**Length** 15 to 20 min (guess).

## 2. The Falling Water
**Feeling** relief. **Idea** one mended bowl feeds the next. **Land** one great dry fall: four faces of 9 to 11 m, between them ledges 8 to 12 m deep, hollowed bowls in the rock, dead roots hanging like hair. On top a dry plateau with the old river bed. Wall view on the way up.
**Places** 1. The foot: "A leader drinks last". 2. First face. 3. The bowl of "Stand still". 4. The fouled ledge (fight). 5. The third face. 6. The plateau: STEP 3 and the river. 7. The run down. 8. "They drink".
**STEP 2 is given** at the foot: his rain is lost on the ground, but one drop runs down the wall, and a dead root there turns green. No voice, no text.
**Puzzle: the water chooses where life is.** A bowl holds rain for good. It runs over its lowest lip, down the face below it, and there vines wake within 2 s. A stone in the lip (he pushes it, from the ledge) sends the water to the other lip. Vines whose water stops dry up after 20 s.
- a. One bowl, one lip. Rain, vines, up. 9 m.
- b. A bowl with two lips. The water runs left, and there the vines lead to a ledge with a loose boulder but not on. Push the boulder down: it falls into the left lip. Now the water runs right, and the right face leads on. (To go up, the water must be sent where he is not.)
- c. The cracked bowl: it holds for 25 s. Its vines are the only way to the ledge above. Climb time 11 m at 3.6 m/s = 3 to 5 s, so nobody is in a hurry, but he learns: it dries behind him. Up there, a second bowl whose overflow runs into the cracked one: fill that, and the lower one stays full for good.
- d. Two bowls far apart feed one lip in the middle; only with both does the water reach over the bulge of the rock to the last roots. The left one is cracked (25 s), the right one is sound, but dead roots choke its lip. So: rain on the right bowl; it wakes the roots, they grow aside, it runs. Then the left. (Rain as key: the plant itself opens the way.)
**Fight, the fouled ledge** 2 brutes, 2 warriors, 1 archer stand in the bowl and throw their bones into it. Mud holds heavy feet long and light feet briefly. If he sends the bowl's water over the ledge first, they all stand in it.
**STEP 3 is given** on the plateau: the clouds that have hung over the forest since the first minute begin to turn, and follow his hand. **The rain walks.**
**The great task: lead the river home.** 180 m of dry bed from the old spring to the edge. A flood head runs under his cloud. On stone it keeps for 10 s, on cursed earth for 3 s. Two forks: the straight arm is earth, the winding one is stone. Two rakshasa dams: rain wakes the dead trunks in them, roots push the dam apart (his step 2). Raiders come from the sides, 3 waves of 2 to 4; mud from his own cloud holds them. If the water stops he goes back to it and leads on from there.
**The turn** the river goes over the edge. Low camera. He runs down beside it, ledge by ledge; all bowls fill, the whole wall turns green, and for the first time he can climb and slide anywhere he likes.
**Find** in a side cave of face 2, fish bones pressed in stone. When the river is back: living fish in the pool below it.
**Why it cannot be skipped** each face is 9 m or more, shale without roots does not hold him, and the river needs the walk.
**Length** 20 min (guess).

## 3. The Sleeping Asura
**Feeling** held breath, then horror at himself. **Idea** the wrong enemy. **Land** a ravine in the evening. Its hills rise and sink slowly, 1.5 m, every 7 s. They are his ribs and shoulders under earth and dead trees; his hair is a slope of roots in which old empty nests hang (no living bird: V says that none are left).
**Places** 1. "The tracks": Laghu lies in a footprint. 2. The uprooted trees. 3. Across the sleeper. 4. "The giant". 5. "One blow too many". 6. "Carrying him". 7. "The night after".
**Puzzle: he breathes.** Everything known, on ground that moves.
- a. The hollow of his collar bone: when he breathes out the hollow is deep, when he breathes in it is flat and the water runs off. Rain on the out-breath, and the leaf lifts Angada onto the shoulder.
- b. Dead roots on his flank: they wake in rain and hold only as long as he does not notice. Climb on the out-breath, hang still on the in-breath. Whoever climbs then is shaken off (2 m, no harm), and one eyelid moves. (Fear without a guard.)
- c. The palm of his hand is a hollow over the last gap. Fill it: he closes it in his sleep, and the closed fist is the bridge.
The player has woken roots in THREE places: at the arm, the flank, the throat. He does not know yet what for.
**Fight before** ghouls feeding in the footprints, 5 of them; rain fills a footprint and they cannot get out.
**The Asura** (body: slice/boss/giant.gd). Low camera when he rises.
- Part 1, *hollows*. His steps leave deep prints. Rain on the print he is about to step into: he sinks to the knee, his hand comes down to hold him, and it can be struck. Three times.
- Part 2, *roots*. He tears out trees and fills his prints with earth. But the roots that the player woke are still in him: walking rain on the one at the arm, then the flank: they grow into the ground and hold the arm. Climb it.
- Part 3, *the walking rain*. He tears loose and stamps after Angada. Lead the cloud ahead of him in a ring; the ground behind it is soft for 9 s. When the ring closes, he sinks to the chest. The way up to his throat is green. V Kish. 48: one blow with the open hand.
Swings can be parried, stamps cannot (thread "Add a satisfying parry to combat").
**After it** exactly as in the script. The strike button stays, alone. No music. Reaching Laghu is not a choice. The walk back takes 60 to 80 s, only walking, no goal text, no counting page. The mace lies where it fell.
**The green shoot** of level 1 is a small tree on the way back, if he gave his water.
**Length** 20 min (guess).

---
# CHAPTER 6, SURYA

## 4. The Lightless Cave
**Feeling** fear of the dark. **Idea** one light, and more than one person who needs it. **Land** shafts downward, 5 halls, each 8 to 12 m lower; wet black rock; far below a sound of water. (V Kish. 50: wet birds come out, they hold on to one another, they walk a long way in the dark until they despair, then they see light. V calls the place the Bear's Hole.)
**Places** 1. "Wet birds". 2. "The last water": **STEP 1 is given** at sunrise. 3. The first dark. 4. The stone lotuses. 5. The shaft of eyes. 6. "Who brought him here", talk while climbing. 7. "The handprints". 8. The long hall. 9. A golden light that is not his.
**The rule** light reaches 7 m round the small sun. In his hand he can climb, but strike only with one arm (light blows). Left behind, it hangs where he let go. Called, it flies to him in a straight line. The party walks only where there is light: one hears the stick stop at its edge.
**Puzzle: carry it, or leave it.**
- a. A row of stone lotuses over a gap of 14 m. He walks with the sun, they open before him and close behind him. (Carry.)
- b. The party has to follow. Leave the sun in the middle of the row: its 7 m reach both banks. He himself crosses in the light, they come after him. On the far side: call it. (Leave, call.)
- c. A shaft with a creature that clings to the wall over the only ledge. In light it turns to stone. Its back is a step, 2 m above what he can jump. Leave the sun so that it freezes BELOW the ledge: let it come down after him first, then leave the sun and jump onto it. (The danger is the stair.)
- d. Two rows of lotuses that cross, one creature, the party on the far side. Leave the sun at the crossing: both rows open, but the creature sits on the second one. Wake it by taking the light away, lure it off, call the sun, set it at the crossing again. Four moves; no clock.
**Fight, the long hall** the dark ones (ghoul kind): what is lit stands still and cannot be HURT either, stone is stone. So a light that is left behind splits the pack: he fights two in the half-dark while four stand frozen. Then he calls the sun, and it flies through them: whoever it touches is dazed.
**Find** the wall of hands. Seen only if the sun is left low at one place; the light then falls along the wall.
**Low camera** once: the whole party as a chain of hands behind one small light.
**Why it cannot be skipped** the party must come along; gaps are 14 m.
**Length** 15 to 20 min (guess).

## 5. The House of the Sun
**Feeling** clarity. **Idea** light wants to go on; somebody has turned it to the wall. (Ours.) **Land** a pillared temple hall cut into the hill: court of the black pool, stair shaft, side aisles, great hall three storeys high, spring chamber. Carved wheels and horses of the sun. **No plain blocks**: pieces from slice/ornate.gd.
**Places** 1. "Black water". 2. The court. 3. The aisle of false walls. 4. The turning hall. 5. The great hall, with Laghu below. 6. The spring, "Clear water". 7. The hidden garden.
**STEP 2 is given** when he lays the small sun into the open hands of a bronze figure before the first mirror: the ray leaps out.
**Puzzle: the long ray.** The sun can lie in any pair of bronze hands. Mirrors turn in quarters. The ray stops at stone.
- a. One hand, one mirror, the black pool: where light falls, it clears.
- b. The aisle: the ray must go on where a wall stands. The wall does not move, but it has no joints and no dust. Light on it: it was never there. (After that, he looks at walls.)
- c. The ray as a floor: lotuses over the shaft open along the ray, 18 m long. The mirror that sends it there stands on the near side, and he has to turn it away again to light the lock on the far side. So: cross, then call the sun, and lay it into the hands over there; the same mirrors carry it the other way round. (Step 1 inside step 2.)
- d. The ray as a fence: what is touched by it stands still. A mirror breaker walks the gallery and turns mirrors back. Freeze him with the ray itself just when he stands beside the lever that holds the gate; his stone body keeps it down.
- e. The great hall: three storeys, five mirrors, two locks. The last mirror stands below, where Laghu is. He calls, Laghu turns it. "Not yet! There's somebody walking about down here!": first the ray must have passed over the lower aisle and frozen what walks there. Solved on paper: hands A, mirrors 1, 2 (down the well), Laghu's 3 on "aisle" = walker frozen; call; 3 on "up" = mirrors 4, 5, lock left; turn 5 = lock right. Locks stay lit for 40 s.
**Fight** shadow rakshasas: they can be struck only when lit. The ray goes across the hall and he turns the mirror between blows. 6 of them, two at a time.
**Find** a window high in the great hall that is dark from everywhere except from the third storey: a garden with one bench. Nothing happens there. That is the reward.
**Length** 20 min (guess).

## 6. The Palace of Maya
**Feeling** temptation. **Idea** here everything lies except shadows. **Land** a golden garden under the earth, courts, floors like water and water like floors, soft light without a sun. V Kish. 50: the golden trees; the translation calls it "a shadowless woodland". So the place itself gives the idea. V 51: Maya built it, Svayamprabha keeps it for Hema.
**Places** 1. "The golden apple". 2. The court of floors. 3. The hall of mirrors, "The mirror that does not lie". 4. The false garden. 5. Svayamprabha's table. 6. "No hurry". 7. The guardian. 8. "Close your eyes".
**STEP 3 is given** when he takes out the small sun in the golden light: suddenly there are shadows, but not under everything.
**Puzzle: what throws a shadow is there.**
- a. Five golden trees in a passage, two throw no shadow: he walks through them. Behind one a door.
- b. A floor of slabs over water. The slabs without a shadow on the water below are not there. The water is 1 m deep: a wet joke, not a fall.
- c. The turn: a gap with nothing over it, but on the ground below lies the shadow of a bridge. He walks out onto nothing. (He must trust what he cannot see.)
- d. The bridge's shadow moves when the light moves. Leave the sun at the right place: the shadow of the invisible bridge falls on the two marks where it touches the banks. Only then does he know where to step off; it has a gap in the middle that is seen only in the shadow.
- e. Three Laghus with one voice. All limp. One limps on the other leg, one has no shadow. The third holds the stick in the hand that Angada knows. (He has to have looked at him.)
**"No hurry"** as in the script: the one place of the game without a goal. Nobody presses "Get up" but the player.
**The guardian** (passed five times; his head is turned a little further each time).
- Part 1: he does what Angada does, half a second later. So: strike at a spot, step aside, and let him strike there. His own blows break his ground. Parry works, he parries too.
- Part 2: four of him. Leave the sun in the middle: one shadow. Whoever strikes a false one hears gold.
- Part 3: he stands in the hall of mirrors, invisible, only his shadow is there. The shadow says where he is; the ray, sent there over a mirror, breaks on his own polished armour and comes back from it: Angada turns the last mirror so that it strikes him in the back. Light, shadow, mirror: all three steps.
- He falls with Angada's face. Angada lowers the mace at once and steps back. Laghu has seen it. (No strike button after it. That is the answer to chapter 5.)
**End** black screen, steps and one stick, then the sea. V 52, 53: eyes covered with their hands; the ocean; the month is over.
**Find** Svayamprabha's place of prayer: the only spot in the palace where a real tree throws a real shadow.
**Length** 20 to 25 min (guess).

---
## What we build ourselves (slice/extras/, group C)
| File | What | Used in |
|---|---|---|
| `breath_rain.gd` | hollows that fill and drain, lotus leaves that carry him and others, sliding over sills | 1, 3 |
| `living_wall.gd` | rock bowls, lips, water down a face, vines that wake and dry, climbing only where it lives | 2, 3 |
| `walking_rain.gd` | the cloud that follows the aim while the button is held; the flood head in a bed | 2, 3 |
| `small_sun.gd` | carry, leave, call; stone lotuses; creatures that stand still in light | 4, 5, 6 |
| `long_ray.gd` | bronze hands, quarter mirrors, ray, false walls | 5, 6 |
| `shadow_truth.gd` | things without a shadow, shadows without a thing (engine: cast_shadow off / shadows only) | 6 |

## What we need from others
- Shared parts: hook, mountains and growing powers are there (branch claude/project-thread-zfwaip, 7a9c8b2; docs/MAKING-LEVELS.md). Still wanted: mountain terrain down into the earth too (canyon 25 m, shafts); a level may set `mover.tied`; whoever stands on something that rises is carried with it.
- "Make the whole game look richer": falling water on a face, a rock bowl in a cliff, shale and living rock as two states of one surface, bronze hands and mirrors, the pillared hall with three storeys. We do the rain itself (downpour.gd).
- "Add a satisfying parry to combat": the Asura and the guardian after the steps above.
- "Bring the characters to life": Laghu's limp and stick, carrying a child, a chain of hands.

## Not certain
All lengths are guesses until somebody plays. All numbers for water, light and times are first values. The level names and the finds are ours.

## Order of building
Chapter 5 and chapter 6 share no mechanic, so two threads can build them side by side. In each: first the mechanic alone on a small test ground (one hollow, one face, one sun), filmed and judged; then the level around it. The mechanic that carries the chapter comes first: `living_wall.gd` for 5, `small_sun.gd` for 6. A power steps up inside a level: `lv.gifts.grow("varuna", 2)`.
