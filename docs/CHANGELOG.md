# What changed

Newest first. One entry for each round of work. "My choice" marks what Claude decided without asking; say the word and it changes.

## Two levels, second round, small build 0.60.0, 2 January (branch `claude/project-thread-a5sqw4`)
Found in the pictures of 0.59.0. Reddy: "Keep refining".
- SHADOWS: the land no longer shades itself (a copy 0.3 m deeper throws its shadow: `level.gd` `_lay_tile`), so the sun's shadow can begin at the sole without covering the ground with fine stripes. A soft dark mark under every sole that touches the ground (`anim/soles.gd` `_press`, `sole_mark.gdshader`). All levels.
- GREEN: the three files of these two levels have their own words in `lands.json`, between summer and monsoon.
- NIGHT: the fight on the burning road stays in the last of the night, with three great bonfires (`fires` takes a third number, the size). In the dark Angada's own light comes from the side of the picture, low and warm, and fire and moon draw a line round him (`weather.gd` `_his_line`, "line", "fire"). Ash lies in drifts (`ground.gdshader`).
- THE TWIN CAN BE SENT ANEW: from his second step on a press only changed places, and while a court is unsolved he never tired, so nobody could send him to the next place the signs name. Now a tap changes places, the button held chooses a new place (`powers.gd` `sends_anew`, mouse and pad, every level with the twin). Found when the robot had to do it with real buttons.
- The Hall of Two Doors is won from start to end by a robot with real buttons, nothing skipped (`part=honest`). With a controller, two powers that strike the ground stopped at an error when they hit (a shake pattern that did not exist).
- Home picture: new Angada at the Hall of Two Doors. The bird's hand that wasn't there no longer writes an error. Two fights of the Hall have truer names.

## Two levels polished, small build 0.59.0, 2 January (branch `claude/project-thread-a5sqw4`)
Reddy: "Make a build with just 1 or 2 levels ... Refine them based on the feedback I've given you so far". The levels: Fire in the Sacred Grove, The Hall of Two Doors.
- `slice/small_build.json` names the levels of a small build; delete it for the whole game (or start with `whole`). Playground and level builder stay in.
- NEW ANGADA whole, with his own clips and his new gada (`characters/weapons/angada_gada.glb`, the gods' marks are pieces `mark_<god>`, lit by `gifts/mace_lines.gd`). Hair, beard, knot, beads and tassels swing in the wind (`trial_swing.gd`). The torn hair was the old body's fur, shown again by mistake (`angada_look.gd set_fur`).
- Blows: he runs up, then strikes standing; planted feet hold. A quick light, light, heavy press no longer loses a blow (`hero.gd`, "_then").
- LIGHT: numbers in `weather.gd` "look". My choice: brighter and warmer than option A as measured, for that looked flat and dark in the levels; no rim light, calmer colours. Shadows begin at the sole.
- Trees and things stay solid; he shows through in gold, hunting enemies in red. His devotion lights the diya after he has sat down.
- People and guards are at work (`tools/levels/rework/people_at_work.py`, `extras/doings.gd`). The Hall goes from morning to dusk.
- HOW ENEMIES COME (Reddy: they "appear" out of the ground, "it looks messed up"): nobody rises or pops up any more, in every level. Who is called begins on foot out of the picture and runs in (`slice/arrive.gd`); only where no way leads there on foot (a roof) he jumps down. Check: `arrive:<level id>`.
- Harder fights joined; tests of ranks, styles and fight follow the new numbers.

## Small mends after Full Game 1 (1 January, branch claude/project-thread-4up0kk)
- A GOD'S POWER IN EVERY LEVEL: The Stealer of Faces (Garuda) and the three parts of Rama and Ravana (Vishvakarma) named no "gift" in their files. They do now. The chapter map says of each level which power he has, or that it comes later (`SliceChapters.power_words`); `tools/check.sh powers` holds both.
- THE OIL TRAIL (The First Lamp of Harvest): the drops were measured from the extra's own place and lay 53 m beside their street. Now right, larger, golden (`extras/oil_drops.gdshader`), no grass over them, a light runs along the right way, and the golden sign goes from bend to bend. The step has no "search" any more.
- Burnt trees open where they would hide him, like the living ones (`foliage.gdshader`, "dead").
- A large level title gives way when a fight begins (`hud.gd _tick_top`). Battle line: both standards on the side away from the camera (`tasks/line.gd`).
- The golden bird waits in the air over a gorge instead of flying down into it, is larger and leaves a thin gold trail (`leader.gd`).

## The playground's combat in every level, 1 January (branch `claude/project-thread-m01k3d`, on `m75opb` 2f79afca)
Reddy: "I love the feel of the game and combat in the playground. This needs to show in the levels"; "not all enemies are dangerous". `docs/ENEMIES.md`, first section.
- Two kinds of foe, bands filled up by themselves. My choice: gifts ready again in 0.6 of the time; lessons for moves come about twice as fast (`styles/tree.json`, need).
- The first parry in Fire in the Sacred Grove is taught on the leader in the second fight, for he is the first who warns.
- Checks changed on purpose: fight and parry run with everybody dangerous (`SliceRanks.two_kinds = false`); ranks has new ones for the many; one shield blow instead of two; whirlwind against a dangerous foe.

## The world answers a victory, 1 January (branch `claude/project-thread-iicvms`, on `m75opb` 2f79afca)
Reddy loves the returning greenery and said yes to eight such moments. The first is built: THE RAIN RETURNS, in The Falling Water, when the Baked One falls.
- One line in a level's file: `slice/extras/world_answers.gd`. Stillness, single heavy drops with dark spots, lightning, then rain, and green runs out from his feet. His hands stay free, the camera stays as it is.
- My choice: the monsoon there begins with the captain's fall, no longer when he reaches the plateau.
- To look at such a moment: `--slice-look ... done=<steps> then=<step> film=2,4,7` (`slice/tests/look_shots.gd`); use a first spot as a dummy.
## Goal sign, map and play space agree, 1 January (branch `claude/project-thread-r2r9wd`, on `uj955f` e9bc1a38)
Reddy: "The tagging of the location where the objective is vs how it's on the map vs how it's shown in the play space" does not match, "its disorienting". Measured in all 48 level files: 183 faults; signs at the middle of the map, left at an earlier place, or several at once; maps turned 45 to 164 degrees away from the screen.
- One source, `slice/objectives.gd` "marks" (docs/MAKING-LEVELS.md, "Where the goal's sign stands"). Both maps turn with the camera; their trees are drawn anew, upright.
- My choices: one golden sign for the main goal, a small violet dot for side goals; metres (and a small arrow up or down from 3 m) only at the sign; golden dots for the way on foot, and the arrow at the edge points along it; a goal done gets a green tick for 1.7 seconds, then the sign glides to the next; the main goal stays first while he does something else; later goals no longer stand on the large map.
- In fights no sign stands about; the nearest foe is shown only when nobody is near.
- Check: `marks:<level id>`, and `SIGN` / `WRONG` lines of the honest robot.
## Notes in any level, and a fun score, 1 January (branch `claude/project-thread-c5h0wt`, on `uj955f` e9bc1a38)
Reddy: "implement the level editor where I could easily give you notes on how to improve the level", "each level should get a fun to play score", and a shorthand, "Build this into the feedback tool".
- F8, or "Add a note" in the pause menu: the game stops, a free camera, a click sets a pin, the short words are tapped or typed ("cam far spin!"), Enter, and the game goes on. "I want it like this" keeps the camera as it was moved. Keyboard and mouse or controller. How it works: `docs/FEEDBACK.md`.
- "How much fun was this level?" 1 to 10 at the end of a level, and when he leaves one after 90 seconds of play; can be skipped.
- Pause, More, My notes: read, change, delete. In the level builder F8 does the same from above, and earlier notes stand there as pins.
- The level builder could not read 13 of the game's own levels (plants over the whole land without a way, lifts, steps with other rounds). Mended; `godot --headless -s res://slice/tests/open_all.gd` opens all of them.
- My choices: the words of the page, the 90 seconds, the score asked once per level and version when leaving.
## Great buildings never vanish, 31 December (branch `claude/project-thread-1w9n0f`, on `xbb33k` 83592176)
Reddy: "the great buildings don't render in the distance. Especially Lanka or maybe Ayodhya". Each building was switched off beyond 90 to 170 m.
- On the way to Full Game 1: a boss beaten in the middle of a level stays beaten after the game was closed (`progress.gd`); the answering fires really burn at the end of The First Lamp of Harvest, with a free view over the valley; the mountain of herbs has real stone and trees; Rama's cave has a floor of earth; lamps on Lanka's towers; no "Hunted" sign in a fight, no story notice in a fight or lesson, gathered things stand below the goals.
- `slice/great.gd` is the one place that says how far a piece of a building is seen: 4 m tall or 9 m long = always; small ornaments fade at 90 times their size. Meshes made in code get simpler far forms (`SliceCarver.great_mesh`).
- The Gates of Lanka: the city on its hill stands behind the wall (`country`, `places`). My choice. Hanuman's Leap shows no Lanka: it lies a hundred leagues away.
## The Stealer of Faces, 31 December (branch `claude/project-thread-s3lxgb`, holds `xbb33k` 2c697985)
`rw_stealer_of_faces` replaces `c5_71_vajra` (the file stays). Recipe `tools/levels/rework/stealer_of_faces.py`, scenes `tools/stage/ch9_faces.py`, words from the script.
- Fights lead: the gap in the camp, a trench from both ends, a barricade, an ambush in the smoke, a guarded shelter with trees to drop from, the open field beside the real Nila, two captains before the shrine. Each comes in two to three waves; captains, shields and pairs ask for the parry. One riddle: which of two Laghus. One camera direction throughout.
- The false Nila fights beside him first, with cold green fires and polite words (`allies/ally.gd`, "nila" and "false_nila", fires `allies/ember.tres`).
- Boss `face_thief` (`boss/facetaker.gd`): the flooded yard of a shrine, longer than wide, no pillars. Nila's face throws fire (stand in a pool: it dies, the steam blinds him), Chapala's makes copies (the real one leaves diamond light), Angada's own waits for his blow; halfway he breaks the wall and the yard is flooded; without a face he is diamond, and parried blows crack it.
- New for any level: a boss ground that is not round (`"yard": [half x, half z]`), extras `mirror_shrine`, `two_laghus`, `stakes` (sharpened logs along a trench), `far_lamps` (a city's lamps at night), the hour `moon_night`, `"parched": false` in `land_look` (dry plants without cracked ground), trenches as mounts with negative `high`.
- Off the path: the left wing's fallen standard (side fight), Chapala's charm (two copies fewer in the boss fight), a drum camp with a chest.
- My choices: who stands in which wave, all sizes and times, the wrong Laghu costs 30 health at most and never blocks the way.
- `walk:rw_stealer_of_faces` plays all of it in one go with the real buttons and his own health (`tests/faces_tests.gd`; words: side, finds, wrong). A picture tool that draws only every hundredth frame shows false thick mist here: add `drawn`.
## More fights in between, chapters 7 to 9, 31 December (branch `claude/project-thread-xjy0e5`, not in a build yet)
Reddy: "I told you more combat in between pls". Each fight has a reason that he can know at that moment. All of them stand in `tools/levels/fights_list.py`.
- The Honey Grove: a wrestling bout with Dadhimukha, three falls, nobody hurt (new step `bout`). In Valmiki's Ramayana (Sundara Kanda 62) Angada throws the old keeper down and hurts him badly; ours: he knows him and takes care. My choice.
- Rama and the Ocean: those who came with Shuka are no side goal any more, they stand on the way. The Smallest Builder: they come for Nala. The Chained Sea Beasts: the smiths must be beaten, and the master of the chains stands before the Makara.
- Ravana's Court: the palace guard on the roof after he has called out his name, and the keepers of the second bell. The Serpent Towers: those who come out because the army shouted for joy (Yuddha Kanda 50, 51).
- Something to win that opens the way: the key of the cages (The March of the Bears), the oil for the last two bowls (The Waiting Fires, first part). The Smoke Captain's wall cannot be walked round at its ends any more. Open: the gate in Fire in the Sacred Grove can still be passed by swimming.
## The story as one whole (31 December)
- New closing scene of Fire in the Sacred Grove: Vali and Angada, the same evening (`tools/stage/seal_evening.py`, then the "epilogue" of the level). New: `thing:bench`, clips Push_Son (Vali), Moved (Angada).
- Leaves of lore: `slice/stories/cards.json`, "from": [level, facts] says where a leaf is found; "order" is the book in the order of the journey. The check `tale` fails if a leaf of the book can't be found in today's levels.
- Leaders of the added fights call out why they stand there: `CALLS` in `tools/levels/fights_list.py`.
- `python3 tools/read_game.py /tmp/st` prints the whole game as one story, a file for each chapter.

## 0.58.0 "Full Game 1", 1 January (claude/project-thread-vuwlur)
Joined on 0.57.0: The Chained Sea Beasts, The Stolen Shadows, The Honey Grove, Rama and the Ocean, The Sleeping Asura, The Far Shore, The Lamps of Ayodhya, The Road of the Wounded, repairs of Ravana's Court and The Gates of Lanka, guidance lists, "Parry timing", "Your way", hunters in chapters 1 to 4, common-sense mends, calmer camera. All entries below that say "not in a build yet" with the date 31 December are in it.
- Bosses: most took the test player 8 to 15 minutes; their health is less than half now (`FAIR` in `tools/levels/bosses.py`), 3 to 6 minutes, 0 to 2 falls. My choice.
- The Serpent Towers: on the ground after the flight the wings tried to bring him back for ever and kept the picture black (`wings.gd`). The Sage's Curse: nobody stands in the doorway of the river stairs any more.
- The walk robot leaps and climbs with real buttons and prints SKIP for all it does not do by hand.


## The last pictures of the game, 31 December (branch `claude/project-thread-ygbepv`, not joined)
Three pictures of The Lamps of Ayodhya made anew.
- Kishkindha from the air is a carved round city (`extras/small_city.gd`): palace, temple towers, houses with kiosks, wall, river steps. My choice: before it the chariot comes down from 60 to 38 m.
- The last hill: a valley with a shining river and about 1,700 lamps that answer from hill to hill (`extras/lamps_answer.gd`, `extras/lamp_lights.gd`), a night of its own ("night_of_lamps"). My choice: in this part Rishyamukha stands farther off and lower, and the last shot is 2 s longer, the one before 1.5 s.
- The dinner: long slabs of stone, a woven mat, lamps on the wall and on stands, a longer table with 1.25 m from seat to seat.
- Found and left alone: in every level with a river, `country.gd` wet() forgets the river past its bend, so none is seen there. Mended only where a level "opens" a valley, because all other land was made with it.
- The picture robot (`pics`) no longer skips shots of a scene.
## The Lamps of Ayodhya, whole, 31 December (branch `claude/project-thread-xm7xov`, not joined)
The last level of the game, chapter 11, in five parts `rw_home_1` to `_5`. Quiet, no fight.
- The lane in Lanka, the flying chariot over the whole way back (he looks down at every place of the game), the truth to Tara, a street and the river in Ayodhya, the last hill of Kishkindha one year later.
- Things to do by hand: help in the lane, look down from the rail, bring flowers, carry the dishes, look for the pearls, sit as long as one likes. My choice, marked in the stories as ours: the dinner, the rock with the marks, the girl who lights the lamp.
- After it the names over black and the home screen (`ui/last_words.gd`). My choice: the words in it.
- For all levels: hidden weapons and blows where nobody fights (`at_rest`), an extra can keep the forest at the land's end out of a view (`sees_over`).
## Every power is given in the new game (31 December)
- Five powers hung on levels that are no longer in the journey: Boulder hurl now comes with The Palace of Maya, Vali's grip with The Honey Grove, Unmoving stance with Ravana's Court, Garuda's feather with The Serpent Towers, Rally cry with the first part of The Waking Giant. `"once"` in `devotion/path.json` names the old level, so an old save gets the power too.
- Mighty leap is switched off (`"built": false`): the new levels were made and checked without it, and it could carry him past their puzzles.
- Steps of the type fight, sneak and defend now count for lessons (`SliceStyles.step_over`); before, only the camps of old levels did. The seven flowers are spread from chapter 1 to 6 (they all came in chapter 1).
- `tools/check.sh powers`: goes through the whole journey and fails when a power hangs on a level or step that is gone. `part=walk level=<id> earn` prints what a level really gives.

## Ways to play, second round (31 December)
- Every move has an icon of its own: `tools/style_icons.py` draws them. Before chapter 8 the signs with Rama's name are changed for `stillness` and `silentstone` in one place, `SliceUi.icon()`.
- Lights of Devotion do 17 harm instead of 14, and the lotus fills by 4 a second instead of 3: with the old numbers the robot lost half of its fights with Vikata.
- Robots: `tests/styles_player.gd`; a whole level with `part=walk level=<id> way=veera|dhanvin|bhakta many=3`; a boss with `--slice-boss scene=fair level=<id> way=...`. `scene=fair` does not work in The Smoke Captain: the level's smoke hurts him all the time, because the pits are not closed there.

## Ways to play: Veera, Dhanvin, Bhakta, 31 December (claude/project-thread-1f284o, for the build after Full Game 1)
Reddy: "a build and unlock powers/special moves tree". The names Dhanvin and Bhakta, all moves and all numbers are my choice.
- **Pause, Your way**: three trees of six moves. Everything about them (names, words, prices, what follows what) is in `slice/styles/tree.json`; `"mix": false` there binds a player to one way.
- **Lessons** open Veera and Dhanvin: from camps, bosses, finished levels, side goals, lookouts and finds, each once. **Flowers** open Bhakta: only from devotion. Forgetting is free outside a fight. An old save gets lessons for the levels it has finished. Nothing that existed before was taken away.
- **Veera** (`veera.gd`): Whirlwind, Shockwave, Answering Blow, Elephant's Charge, Warrior's Fire, No Escape. **Dhanvin** (`dhanvin.gd`): Perfect Release, Three at Once, Make Room, Vine Spear, Easy Prey, Rain of Arrows. **Bhakta** (`bhakta.gd`): Lights of Devotion, Gathering Wave, The Shield Answers, Circle of Light, Tree of Light, The Great Wave.
- With Lights of Devotion the Wave goes out when its button is let go. On a controller whose shield button was taken away, the held Wave button stays the shield.
- `level.bhakti_wave` is now `level.wave_out` (the blast alone); `hero.bhakti_wave` is still what the button does.
- Checks: `tools/check.sh styles`, or one part with `EXTRA="--blocky old-world only=dhanvin"`. A robot wins a camp of five with each way (`only=camp_bhakta`); without the moves it loses with the bow and with devotion alone.

## Not in a build yet, 31 December: hunters and outlaws in Kishkindha, no rakshasas (chapters 1 to 4)
Reddy: "Doesn't make sense to have rakshasas in Kishkinda. They should be hunters or other bad characters ... They should encounter rakshasas when they head south."
- Nine men with their own bodies and weapons (`slice/characters/o_*`, built by `tools/outlaws/build.py`). `slice/outlaws.gd` puts them in the place of every ordinary enemy in chapters 1 to 4, also of levels made later. They run or give up like men, and leave no smoke.
- Karkasha, the hunters' leader, is fought twice: in the burning grove (smoke pots; he gets away) and at the palace by night (black with soot, over the wall on a rope). The Tree-Feller is a man of 2.5 m. All three are spared. No magic round them: his men bar the palace stairs, and the Tree-Feller's clearing, with sharpened stakes.
- My choice, not Valmiki's: Vikata pays them in secret, Shuka spies. Vikata is the only rakshasa before chapter 5.
- The Sage's Curse: the first band of rakshasas is seen from the cistern before it is fought; Jambavan says how they differ from hunters.
- Reasons added: Tara hears that Vali did not believe the seal; the men on the ridge look for Rama's cave; from the old gate he looks for a dry way; Vikata hides in the smoke of his pits.

## Not in a build yet, 31 December: common sense, story and "why does he do this"
Reddy: fix whatever makes no sense while building.
- The Drowned Fort: bronze in the floor runs from every pillar to its gate (`fort_water` "bands"), torn masts lie about ("torn"). The Stolen Shadows: a ship behind the reef (`landings` "ship") until its boats burn. The Chained Sea Beasts: the keepers hold a real beast at their horn (`chained` "pulls"); it swims away when they are gone.
- Reasons in words: The Forbidden Hill (weeks have passed), The Hall of Two Doors (two scouts, but the bars are outside), The House of the Sun, The Palace of Maya (he looks for Sita there), The Smallest Builder (four days, 77 leagues), The Serpent Towers, Ravana's Court, Rama and the Ocean.
- Nothing too early: notes of lore open by chapter (`devotion.gd` TOLD), the map calls a name stone "Old standing stone" before chapter 8, spared rakshasas' words fit the chapter (`path.json` thanks "from", "to"), story leaves on Shuka, the jewels and Dadhimukha.


## Not in a build yet, 31 December: The Far Shore (chapter 8), new, playable from start to end
- The level (`tools/levels/rework/far_shore.py`, scenes `tools/stage/ch8_shore.py`): Lakshmana on Angada's shoulders over the last of the bridge; the last stones under arrows; a fight for the beach in four waves; the toy boat; three ways up the cliff, one to choose; the camp of the watch in three waves; the Warden of the Tide; the Ocean goes home; Rama stands in Lanka; the false news. It takes the place of c4_60_shore.
- Fights lead, there is no puzzle. Each way up is held differently: shields on the stairs, room and fire pots on the dune, a climb through the crack.
- New boss, the Warden of the Tide (`boss/tide_warden.gd`), on the open shore, no ring: spear and shield first, from 55% two swords and a rising tide; his wave is to be leapt over, or turned on him with the Ocean's gift.
- New extras: `lanka_beach`, `on_shoulders`, `last_stones`, `three_ways` (MAKING-LEVELS.md, "By the sea"). New robot `part=play` (`tests/play_tests.gd`): plays any level with real buttons and his own health.
- One steady camera; only the ride along the bridge looks from behind.
- My choice, ours and not from the epic: the fights at the landing, the Warden, the waves on the bridge, the three ways, the side fight at the boat sheds, the finds.
## Not in a build yet, 31 December: Rama and the Ocean (chapter 8), new, playable from start to end
- The level (`tools/levels/rework/rama_ocean.py`, scenes `tools/stage/ch8.py`): the last dune, Vibhishana comes over the sea, Shuka as a green bird is caught, three evenings beside Rama on the grass, a fight in the dark in three waves, the shared prayer, the bow, the rescue on the beach, the Ocean. It takes the place of c4_50_message and c4_52_anger.
- New extras: `shore_land`, `bird_posts`, `grass_bed`, `shared_prayer`, `clear_beach` (MAKING-LEVELS.md, "By the sea"). In scenes nobody who holds a pose fidgets any more (`theatre/scene.gd`).
- Reddy, 31 December: more fighting and parrying. The night fight has three waves (a captain to parry in the second, water from the watch before the third), the later ones come for him instead of waiting far off (`tasks/fight.gd` "more", with a share of health as fourth word). New side fight "The Others Who Came": spies in the palms.
- Reddy, 31 December: one steady camera; only the rescue on the beach has its own angle. Two more finds off the path (a drum on the western dune, water on the eastern one).
- My choice, ours and not from the epic: driftwood for the camp fire, the bird hunt in three rounds, both fights, the prayer held for 15 seconds, the three groups of people on the beach.
- Checked: walk, plan, shut, floating, camera, sight, passage, fight, tasks, and a robot that knows only the screen, start to end. `side` fails one point: its robot cannot carry water (the other robot did it). Not checked: a person, a controller, the PC, how hard the fights are for a person.
## Not in a build yet, 31 December: "Rama and Ravana", the last battle, whole
Three parts, `rw_last_1` to `rw_last_3`, stand in the list of levels; the four old files (c5_87, c5_90, c6_94, c6_95) stay in the folder but are not called.
- Part 1: the fight on the causeway has a second group, the gate comes in three groups with a quarter of his health back between them; then Laghu's fall and the walk home with him.
- Part 2: a longer field on the way to the two chariots (one fight against the king's own guard in three groups, one side fight against the drummers, two finds), then the Ten-Faced Guard at Rama's back, while Rama himself fights and defeats Ravana. No ring and no pillars, only a knee-high broken edge (`"low": true` in `slice/boss/grounds.json`).
- The ground takes part: from the second face on stray arrows fall where a ring shows on the ground, and they hurt the guard too. From the fifth face the earth splits and the cracks flare one after the other; if he stands in one he is caught (`slice/extras/torn_field.gd`). At the tenth face all is quiet.
- Parrying decides it: blows turned aside break a face (`turned_aside` in `slice/boss/ten.gd`; a clean one counts double). His men come once a face, few at a time. A third of Angada's health comes back at each new face.
- Part 3, after Ravana's fall: nine scenes in the words of `script/new/chapter-10.md` (`tools/stage/ch10_after.py`), wood for the king's fire, the walk back to Laghu, the street in Lanka.
- My choice, ours and not in the epic: the drummers' side fight, the two finds, the stones for the doorway.
- The robot of `boss:` that knows the fight at middling skill beat the Ten-Faced Guard in 456 s with 4 falls, Mahaparshva in 119 to 251 s. Easy: 212 s, no fall. Hard: 576 s, 8 falls (one run each).
- Not mended: when Mahaparshva dies within three seconds of coming up (only a robot does that) the picture swings fast for 0.1 s; `camera:rw_last_1` fails by it.
## Not in a build yet, 31 December: the first parry is taught in Fire in the Sacred Grove
- New lesson, first in the list (`ui/coach.gd`, "parry"): "[s_parry]  Parry when his weapon flashes white, then strike". Every level shows it to whoever has never parried.
- Led by the hand the first time (`ui/parry_lesson.gd`), in any level that says `"teach": ["parry"]` (now only `rw_fire_grove`): one hunter strikes alone, half a second slower, at 40% strength; at the flash time nearly stands still for about a second, whatever "Parry timing" says, and the large button "Parry now" appears. Until the first parry he neither reels nor falls, so that whoever only strikes sees it too. After 5 blows (or 60 seconds) without a parry it lets go with a kind word.
- My choices: the numbers at the top of `ui/parry_lesson.gd`. With "Teach me the moves" off there is no lesson.
- Check: `part=own file=parry_lesson_tests level=rw_fire_grove who=kb|pad|never|strikes timing=1..10`.

## Not in a build yet, 31 December: "Parry timing", 1 to 10
Reddy: the parry is too easy; tougher, or a slider to find the number with.
- Settings, Help and comfort, under Difficulty: a slider from 1 (easy) to 10 (very hard). It moves the room to parry, the room for a clean one and the late press together, at once, also in the middle of a fight. All numbers: `slice/difficulty.gd` (`TIMING`).
- Choosing a difficulty sets it: Easy 1, Normal 5, Hard 7; then it can be moved. Normal was 3 until now (0.5 s, now 0.38 s); Easy and Hard are as they were. Reddy's own number goes into `KINDS`, "Normal", "timing".
- The white flash follows, 0.08 s inside the room, for enemies and bosses: about 0.67 s before the blow at 1, 0.30 at 5, 0.20 at 7, 0.08 at 10. From 7 on he must read the swing, the flash is too late to answer.
- Hammering the button is no parry any more (coordinator's decision): after a press that met nothing, the next one only blocks for a moment (`TIMING`, "empty": nothing at 1, 0.3 s from 5 up; each such press starts it anew). A robot hammering turned aside 1 of 24 blows at 5, before it was 20 of 20. One honest press too early does not cost him the next blow of a chain.
- Arrows and stones follow the slider too, and flash white on their way instead of at the bow. A guard that is only held blocks them, it no longer sends them back. Not changed: the stones of Vikarala on the wall, any raised guard returns them.
- `SliceRow` "slider" takes whole numbers with options [least, most]. Check: `tools/check.sh fight boss ui`.

## The Sleeping Asura, 31 December (branch `claude/project-thread-dfxgwi`, not joined)
`rw_sleeping_asura` replaces the old level (`c2_20_asura` has number 0). Recipe `tools/levels/rework/sleeping_asura.py`, scenes `tools/stage/ch5.py`.
- A ravine up to hills that breathe: rain in the hollow of his shoulder, dead roots up his side (hold still while he breathes out), the hand that must fill with water. Then he opens his eyes.
- The fight (`boss/asura.gd`, `extras/giants_bed.gd`) is in the bed he slept in: lopsided, pressed into the ground in his own shape, no pillars, no drawn circle. Three stages ask three things of him: strike the hand caught in its own print, wet the dead roots on his arm, lead the rain in a ring round him. From the third stage on his bed fills with water.
- The blow on Laghu, and the walk back with him in his arms (`extras/last_walk.gd`): slow, no fighting, four lines by distance.
- Mended for all levels: the picture could close to black and never open again (`views.gd` `snap()` forgot that it was closing; `level.gd` left it closed when a scene began meanwhile; `hud.gd` `fade_to`: only the newest wish counts). `camera:<level id>` fails now if the picture stays black over 2.5 s.
- `boss/giant.gd`: a giant one can climb turns at most 1.5 radians a second (Kumbhakarna too: not looked at with him).
- My choices: all sizes and times; the shape of the bed; a loose stone never lies in a footprint somebody will lie in; one camera for the level, other directions only on the two climbs and on the last walk.
- Checked by robot: start to end in one go; plan, walk, shut, floating, camera, sight. Not checked: a person or controller, speed on Reddy's PC, saving in the middle.

## Fewer camera angles, 31 December (branch `d8dm3y`)
Reddy: "Camera angle switches at every place not necessary. They need to be peppered in where relevant only." 16 level parts keep a camera area only for a main puzzle or one great moment; every level with what is left and why: `docs/CAMERA-TABLE.md`.
- No wide view by itself on every hill and roof any more (`lookouts.gd`). My choice.
- The Smallest Builder shows its three gaps from above again: the picture for the whole level had kept them from showing (`"over"` in `views.gd`).
- New checks: `hidden:<level>` (does stone hide him in the usual picture? it does not know walls of water), `lie:<level>` (Reddy's rule for walls).



## 0.57.0 "End to End", 31 December: the whole journey can be played from the first level to the last page
Joined on `claude/project-thread-0fca55` from `2nwl5o` 1e3b193: Brother Against Brother and Farewell to Vali (`w79nxz`), The Sage's Curse (`h4kdnh`), The Falling Water (`2v9uch`), The House of the Sun and The Palace of Maya (`td2kyb`, holds `ek2l4k`), Hanuman's Leap (`9t8a84`), The Waiting Fires (`glxd30`), The Smallest Builder (`orceu5`), The Serpent Towers (`qig6h8`), The Waking Giant (`kybp5q`), Indrajit's Last Rite (`hmsxbb`), the frame rate work (`8arnqc`).
- Still in their old version: The Sleeping Asura, The Stolen Shadows, The Honey Grove, Rama and the Ocean, The Chained Sea Beasts, The Far Shore, The Stealer of Faces, The Road of the Wounded, Rama and Ravana, The Lamps of Ayodhya.
- Nothing told twice: `c5_68_serpents` is out (The Gates of Lanka tells the binding). My choice: `c3_34_camp` is out too (first night on the shore and Agni's gift: The Waiting Fires has both).
- The Waiting Fires, part 2: the third roof was out of reach for Hanuman's leap; the roof before it is wider, the third a little lower.
- The Serpent Towers: the picture follows the wings at 42 degrees a second at most (it whirled at 194 and jumped 16 times) and stands still while he circles in warm air; he turns a little wider (`wings.gd`).
- Menus at rest draw at most 120 pictures a second (`ui/still.gd`).
- One scene file knows two forms of `ask` and of `waits` now, both kept (`theatre/scene.gd`). `thing:ring` is the small ring, `thing:seal_ring` Rama's with his name.
- New check `tools/chain.sh`: opens every level in order, calls it done, presses "Next", to the last page.


## Not in a build yet, 31 December: Rama and the Ocean (chapter 8), new, playable from start to end
- The level (`tools/levels/rework/rama_ocean.py`, scenes `tools/stage/ch8.py`): the last dune, Vibhishana comes over the sea, Shuka as a green bird is caught, three evenings beside Rama on the grass, a fight in the dark in three waves, the shared prayer, the bow, the rescue on the beach, the Ocean. It takes the place of c4_50_message and c4_52_anger.
- New extras: `shore_land`, `bird_posts`, `grass_bed`, `shared_prayer`, `clear_beach` (MAKING-LEVELS.md, "By the sea"). In scenes nobody who holds a pose fidgets any more (`theatre/scene.gd`).
- Reddy, 31 December: more fighting and parrying. The night fight has three waves (a captain to parry in the second, water from the watch before the third), the later ones come for him instead of waiting far off (`tasks/fight.gd` "more", with a share of health as fourth word). New side fight "The Others Who Came": spies in the palms.
- Reddy, 31 December: one steady camera; only the rescue on the beach has its own angle. Two more finds off the path (a drum on the western dune, water on the eastern one).
- My choice, ours and not from the epic: driftwood for the camp fire, the bird hunt in three rounds, both fights, the prayer held for 15 seconds, the three groups of people on the beach.
- Checked: walk, plan, shut, floating, camera, sight, passage, fight, tasks, and a robot that knows only the screen, start to end. `side` fails one point: its robot cannot carry water (the other robot did it). Not checked: a person, a controller, the PC, how hard the fights are for a person.


## Not in a build yet, 31 December: The Chained Sea Beasts (chapter 8), playable from start to end
- The goal line, the sign and the button at the foot of the screen now follow every step of the four puzzles (`extras/ocean.gd` `lead`, `extras/chained.gd` and `extras/makara.gd` `_lead`). While he aims, the screen says what the water will do, or why it will not.
- The mouse wheel now changes the ocean's form while he aims; before, only the pad could. At the Makara's last ring pointing at him sends the wave by itself; with a mouse he got the pillar again there. The wheel itself was not tried in a run.
- Both scenes mended: Angada was missing from most of the first one, the Makara from the last. The first bridge begins on the beach, the last one closes by itself and reaches the third sandbank; nobody runs through the closing scene.
- My choice: no deer on the sandbanks. Weak still: the great wave and the pillar look like glass or ice.
- Checked: one robot run from start to end (`EXTRA="--blocky old-world leg=0" tools/check.sh chained:rw_chained_beasts`), walk, shut, floating, plan, passage, ocean, save. Not checked: a person, a controller, the PC.




## The Honey Grove built anew (31 December, branch claude/project-thread-dx646i, not joined yet)
- New level `rw_honey_grove` in place of `c3_44_feast`: honey combs carried from crown to crown over the heads of the keepers, bears whose weight bends a young tree into a way up, a pushing match among friends (hold, breathe, feints, two at once), the old keeper at the fence, the hill with the rain cave, Rama and the jewel, home to Sugriva. Side goal "First Up the Hill". Five scenes (`tools/stage/ch7_grove.py`), words from the final script. My choice: all numbers, the puzzles, the short calls on the screen and the name of the side goal.
- `stand` steps can be `merry` (large button, no percent, the picture hardly turns); a shot can ask with two buttons; the newcomer (`tools/newcomer.sh`) leaps from tree to tree and presses the button a scene waits for.

## The Stolen Shadows built anew (31 December, branch claude/project-thread-i2u9tm, not joined yet)
- New level `rw_stolen_shadows` in place of three old files: two nights by the signal fire with defences he places himself, the ring of light, the frozen watchmen, five scenes (`tools/stage/ch7.py`).
- The Shadow Seizer (Reddy: no more circles with four pillars, no more same moves): a chain of rocks in the sea that drown one after another. First she reaches for his shadow, then the shadows she stole stand up and only light sends them home, at last her arms and the great fire. My choice, all numbers too. The old ring fight stays in `slice/boss/seizer.json` for the arena.
- From The Waiting Fires (glxd30): `fires.gd`, `widow_hut.gd`, `rework/stage.py`, the thing "splinter".



## After First Feel 5, 31 December: Ravana's Court and The Gates of Lanka, Reddy's playtest, first part
- Black screen after the court scene: a leaning shot closed the picture and never opened it when the next scene had already begun (`level.gd` `_lean_shot`). Any level could do it. It always opens now, `hud.gd` opens a picture that stays shut over 2.5 s, and `walk` fails on it.
- New shared guidance, `guide.gd`: big held button, steps under the goal, marked place (MAKING-LEVELS.md, "Telling the player what to do").
- The foot: hold the button all the way, no word of striking; striking slips and that round starts again. Two men at the foot, the others pull behind them. My choice: the foot costs no breath.
- The golden peak breaks by three stamps in a marked ring. Windows have a fixed rhythm: 1.2 s of warning, a lane of light where the arrows fly, ledges are safe. The goal's sign goes from ledge to ledge.
- The Gates of Lanka: the towers could not be climbed at all with real buttons (the camera area switched climbing off). Now vines on a face without light; the beam ends above his head; tower one is led step by step, two and three with less help.
- Goals (`objectives.gd`): beating a side camp made the goal jump to the boss in every level without a written journey.



## The Stolen Shadows built anew (31 December, branch claude/project-thread-i2u9tm, not joined yet)
- New level `rw_stolen_shadows` in place of three old files: two nights by the signal fire with defences he places himself, the ring of light, the frozen watchmen, five scenes (`tools/stage/ch7.py`).
- The Shadow Seizer (Reddy: no more circles with four pillars, no more same moves): a chain of rocks in the sea that drown one after another. First she reaches for his shadow, then the shadows she stole stand up and only light sends them home, at last her arms and the great fire. My choice, all numbers too. The old ring fight stays in `slice/boss/seizer.json` for the arena.
- From The Waiting Fires (glxd30): `fires.gd`, `widow_hut.gd`, `rework/stage.py`, the thing "splinter".



## 0.56.1 "First Feel 5", 31 December: faults seen in the exported game
- After "Play" the loading page stood half faded over the menu while the first level was built. It appears whole at once now (`ui/menu.gd` `_open`: no fade for the page "wait") and stays, with no black frames, until the level is ready (`slice_main.gd` `begin_from`, and the page is put up again right after the reload). The old picture cards before the first level told what Fire in the Sacred Grove now plays, so there are none.
- White glowing dots in Sita's garden ("The blade of grass"): the level's rain fell through the scene's own room, 160 m above the land, close to the camera. A scene in a room of its own shuts the land's rain, rings and fireflies out (`weather/rain.gd` `shut`, `theatre/scene.gd` `_build_room`, `_clear`): every level with a room in rain.
- The tree felled by lightning was one glowing orange strip. It chars to dark wood and only the bark's furrows glow, for 14 s, flames for the first 7 (`extras/leaning_tree.gd`, new `char_cracks.png` made from the bark picture). The missing sound "heavy" is no longer asked for.
- Too dark to play: A Stranger in the Palace has a brighter moon behind the rain (`"sky"` `"own"`: light 2.8, shade 2.1; no new fires, he follows the guests unseen). Ravana's Court: light 2.0, shade 1.5, and eight fire baskets down the cliff road to the wall. My choice, both; the numbers are in the level files and their recipes.
- Second round, after the trial on the PC: the white dots were NOT the rain (that mend stays, it is right anyway). They were the ashoka flowers: `ashoka_bloom.gdshader` raised the petal colour to a power; with smoothed edges (High) the colour is read a little outside a petal, its blue goes below 0, the result is no number at all and the glow spreads it as a white ball. Now `max(c, 0)` first; the same in `boss/mask.gdshader`. TRAP for every shader: never `pow` a colour that comes from the mesh without `max(..., 0.0)`.
- The tree's cracks glow less (1.4 at most, falling from the strike on).
- Checked: walk of the three levels, plan and floating of the court, passage of the first level. Not seen in the cloud: the garden scene and the tree (pictures there take too long); looked at in the exported game on the PC.


## The Palace of Maya, first part, 31 December (branch `claude/project-thread-wzhwot`, not joined)
New from scratch as a cave temple (Reddy, 30 Dec 23:56: cave temples like Ajanta and Ellora): `rw_c2_27_maya`, recipe `tools/levels/rework/rw_c2_27_maya.py`. The House of the Sun (`ek2l4k` eec327f) joined into the base first.
- The front: he walks straight at it under a low camera; five great pillars, a door between two keepers of stone who wake in the small sun.
- The hall of the sower: a shaft right across, the carved wall on the +x side (Reddy's rule on walls). The ray on the sower opens her lotuses over the shaft; the ray sent on to the porter opens the gate; both at once is not possible, so the far mirror is turned first.
- New piece `slice/extras/waking_carvings.gd`. Robot `_c2_27_maya` plays it start to end; floating passes.
- My choices: the carvings (keepers, sower, porter), all sizes and the camera of the approach. Not checked: a person playing, controller, save in the middle, speed on the PC. Left: everything after the first hall.

## 0.56.0 "First Feel 5", 31 December: the joined build of the night
Joined on `claude/project-thread-ew6u0v` from `14sdb9` b2013dc (Four Months of Rain, The Drowned Fort, The March of the Bears, The River of Sails on First Feel 4), each with its own entry below:
- side goals and the notice of a grown power (`moys0f` a0a6137), Fire in the Sacred Grove (`w5pw4e` aa371fe), The First Lamp of Harvest (`gmw538` fc938e1, polish `y38g5l` 23086ba), The Gates of Lanka (`xr25ob` f790d15), characters (`pdzeqd` fa47b74, a7c7704), speed (`nepzxh` 0318c36b, fcbe4226), one way in and out of every level (`c7dv16` 084dded), The Smoke Captain (`dpo40v` 244c587), A Stranger in the Palace (`op1gql` 03c1a81), The Forbidden Hill's gorge, well and side goals (`lqazf9` 1495b6b, `b9oazr` 83f719e), golden signs (`o083rg` 1062809d), looks prepared while a level loads (`t76k8x` 234db5a).
- Chapter list: `rw_harvest_lamp`, `rw_stranger`, `rw_smoke_captain`, `rw_c2_25_cave`, `rw_ravanas_court`, `rw_gates_of_lanka` (its second part is still `c5_68_serpents`). The Serpent Towers keeps its old file: the new one fails the camera check (16 jumps of the picture).
- Name clash: The First Lamp of Harvest had an extra `far_fires` of its own; it is `answering_fires` now.
- Ravana's Court: no camera area of its own on the cliff (it turned the picture 45 degrees and back within 6 s); when he leaps out of the four men's hands the picture stays on them and then cuts to the roof (`tasks/seized.gd`; it tilted after him at 105 degrees a second). Camera check passes.
- The Forbidden Hill: "From Crown to Crown" gives 28 s (was 18); `side_tests.gd` allows a crown run up to 2.5 times the plain pace.
- Checks mended, not the game: the fight test keeps its scout a scout (`tier` 0), the dying test leaves the won state first. `mango_groves` is in no chapter any more and stays as a test level.
- Camera, small points left: Two Doors and The March of the Bears (two gentle turns 5 s apart), The Forbidden Hill (one turn too soon), The First Lamp of Harvest (tilt 41 of 40 degrees a second), A Stranger in the Palace (a boss cut).
- PLAY and NEW GAME begin with the first level of the chapter list (`SliceCampaign.first()`; `menu.gd` named the old `prologue`, which Fire in the Sacred Grove has replaced). Old files that left the list have `"number": 0`, the new ones a number (`ui` counts by it). `prologue` and `mango_groves` stay as the checks' ground and count as chapter one for the mix of foes (`ranks.gd` `tier`); with tier 0.3 scouts became stalkers and shields, and fight, craft, bhakti, allies failed for that alone.
- PC, trial export, The Forbidden Hill's heavy fight on High at 3440x1440: day 39, night 36, worst second 32 to 34 (before the joins 39, 38, 36).

## Not in a build yet, 31 December: the joined levels mended (first part)
- JOINED: Ravana's Court, the staged scenes and the scene.gd mend (7ti1fb 853fda4), the slow-fights work and the heavy test (nepzxh 18ee9b5). `slice/extras/flag.gd` is now ONE piece for both branches' uses (`when` or `from`, `near` with 3 or 4 numbers, `raise()` and `of()`). The scenes of A Stranger in the Palace are in `tools/stage/ch3_palace.py` (two branches had a `ch3.py`).
- Only levels of the chapter list carry a number above 0 (check "ui"): rw_march 14, rw_river_sails 13; rw_ravanas_court, rw_serpent_towers and the old c1_11_monsoon, c1_14_armies 0.
- LOOKOUTS (Four Months of Rain, The Drowned Fort: the picture tilted up to 85 degrees at 54 a second and lost Angada): the cause was the wide view opening while he ran over a high bank or stood beside a wall, and then flying back when he dropped over the edge. Now it opens only while he stands or strolls, not where the usual camera is steep, and a calm camera closes for a moment instead of flying after a drop. My choice.
- THE DROWNED FORT: the opening talk keeps its first three lines; the other four are spoken while he walks on (38 s of standing became about 15). No word cut. My choice.
- docs/MAKING-LEVELS.md: Reddy's rule on where walls with rooms stand.

## Not in a build yet, 30 December: chapter 4, The River of Sails
- LEVEL `rw_river_sails` (recipe `tools/levels/rework/river_sails.py`): one sails the grandmother's boat down a gorge to the camp. Vayu's second step is given on the water. Chain and mill, an island with an old oar, two mills at once, fog, one wind for mill and sail, and a last gate that wind alone cannot pass: he has to ask the people behind him to row.
- PARTS: `river_boat`, `river_gate`, `river_quay`, `river_fog`, `river_mark`, `old_oar`; `river_way.gd`, `river_hull.gd`, `boat_folk.gd`. How: MAKING-LEVELS.md, "A river with a sailing boat".
- My choices: numbers of boat and wind; two fights on the weirs; the boat cannot sink.
- Checks: `-- --slice-tests part=own level=rw_river_sails file=river_tests`, `tools/check.sh plan shut floating` with the level.

## Not in a build yet, 30 December: chapter 4, Vayu's wind and The March of the Bears
- WIND in three steps (`extras/wind.gd`, first among a level's extras): gust; held on, a steady wind; let go, a whirlwind that stays 12 s. `extras/wind_speaks.gd`: the god's gift without altar, leaves and a voice, he opens his hand.
- PARTS that wind moves: `wind_wheel`, `windfall` (leaning pine, trunk on a rope), `drawbridge`; `chasm` cuts a gorge ("back": who falls in stands on the edge again); `bears` are too heavy to fly, wait before each gap, cross one by one; `overheard` small lines; `carved` stone, wood, bronze, cloth.
- LEVEL `rw_march` (recipe `tools/levels/rework/march.py`): snare wood from the treetops, cages, three gaps to be bridged for the bears, ambush in the pass, the forgotten guard (small stair), fires at night. Not yet staged: Rama and Sugriva at the start.
- Checks: `-- --slice-tests part=own level=rw_march file=march_tests` (plays all of it), `level=rw_test_wind file=wind_tests`, `tools/check.sh shut:rw_march floating:rw_march`.
- Mended on the way: a "behind" camera area pulled him along a line.

## Side goals in two more levels (31 December)
- Fire in the Sacred Grove: The Torch Bearers (fight, right of the road before the rows) and Cool Hands (lotus cooler for the keeper's son, small lotus pond right of the road past the shrine).
- The Forbidden Hill: The Snare Setters (three under a mango tree at the foot of the hill, dropped on from the bough) and From Crown to Crown (five garlands in a ring of crowns, 18 s). Both grounds are free of the curse.
- The waystone's cloth is a folded band of deep violet with a knot and two loose ends. `marks` knows `perched`; lotus may stand in water for a remedy.

## 31 Dec: a power that grows says so, and nobody is shut in at the Hall of Two Doors (Reddy on First Feel 4)
- New: slice/gifts/gift_news.gd. When the twin learns to change places, a card low in the picture shows the button, "Call him back" struck out and "Change places", and stays until he has done it once; the god's sign keeps a ring until then. Shared: any power, by `gifts.grow(..., news)`.
- The strip of allowed moves lay over the words beside the god's sign: it now goes above them.
- Reddy's rule for a puzzle's long wall (west to north, open face to the south-east) is in MAKING-LEVELS.md; the galleries of 30 Dec already follow it. New robot check `court=stuck`.

## 31 Dec: The Forbidden Hill, gorge crossing and dark rooms readable
- Gorge: the crossing read as one wall of leaves. Now four banyans with perches 8 to 9 m apart (CROSS in `tools/levels/rework/forbidden_hill.py`), each crown cut to 2.9 m round the landing place with nothing above his feet: a grove's `"stones": metres` sets `stone` in `foliage.gdshader` per tree (`grove.gd _stone`). The land's own trees keep 13 m away (`SliceExtra.no_trees`, asked in `level.gd` where trees are scattered).
- Well: the dark rooms were flat boards with hard edges. Now a box per room with `slice/gloom.gdshader`: it darkens by how far the eye looks through the room (scene depth), so it fills the room, is thin at the open front and the shaft side, and has no edge. A lit lamp clears it outwards (`reach`, 12 m a second). The top storey shows no dark because a carved wall stands in its front.
- Not seen in motion or on a real graphics card (gloom reads the depth picture; stills were made with the Compatibility renderer, the PC uses Forward+).


## 31 Dec: The Forbidden Hill after First Feel 4 (Reddy: stuck in the well, bone bridge wrong for this place, boulder before the scene)
- Stepwell: the cut earth hid the lower floors and Angada with them (the tilted cut left the pit through its near wall): `views.gd` `earth()` now ends at a pit's floor. The side view is on only while he is down in it (`"between"`, `"ends": 15`: he comes in through its mouth). A border of stone round the mouth instead of the black slit, darker clear water, and whoever gets under the floor is set on it again.
- New in the well: its rooms are dark; each has a standing lamp he lights (`[s_interact]`, `stepwell.gd` `ROOMS`, `light()`), then its niche lamps burn and the dark lifts. Ordinary fire, no power. Nothing in the puzzle needs the light.
- The bone bridge is gone (extra `bones` no longer used in the level; the file stays). The gorge is crossed from crown to crown: the banyan, then three more in a zigzag, each about a metre higher, 4 to 6 m apart, then a leap to the far edge (`CROSS` in forbidden_hill.py; a tree's fifth number is its turn, and a peepal's perch lies 4.5 m from its trunk). Whoever falls comes up by the same banyan. Flame-red blossom marks each bough he lands on (`grove` `"bloom": true`).
- Closing scene: the first shot looked past Angada's rock, which filled half the picture: now from higher and from the side, he, the rock and the four on the peak all seen. Four shots where the speaker could not be seen are taken from another side (Rama with the jewels; Sugriva twice, the trees shown first, then his face; Angada's "Father.", with his rock behind him). Words unchanged.
- New check `tools/one_test.sh end <level id>` (`slice/tests/end_tests.gd`): plays a level's closing scene on its real place to the title and the end; with `shots` (and `only=0,6`) a picture of each shot in shots/end/.
- Checks: well, hill, end, walk, pace, thrown, plan, shut, camera pass. Open: nobody has played it by hand; the lamps' light was seen in stills only; the way out of the level ends rightly for the robot, what failed for Reddy there is not found (the far end of the bones is gone with the bridge).

## 30 Dec, late: the Galleries of the Twins are easy to enter (Reddy: the wall hid him, the stair was hard to find)
- The galleries stand on the east side of the road at (12, 67.5), front to the west: seen whole from the road, the picture turns 45 degrees instead of 135 (no cut to black). Broad steps with three lamps at the south end, paving from the road, marker at their foot. Way out before the gate of the second court.
- New: slice/veil.gd (a window in whatever is built between camera and him, all levels), slice/gaze.gd (right stick or middle mouse button turns the picture 30 degrees; setting in Comfort).
- Game faults mended: `limits` "climb" was never enforced; a tower's foot could be climbed where climbing is tied; a robot found both by getting onto the roof.
- Robots: twin court=by (passing by), court=turn (the player's turn), court=film.
- Open: the bare back wall beside the stair in the side view; nobody has tried the turn with a real pad or mouse; the old flood check `shut:` still reports galleries and now "changing" (it sees one storey; the real-hero robots court=by and court=b pass).

## The far fires of Fire in the Sacred Grove, 31 December (not in a build yet)
Branch `claude/project-thread-w5pw4e`, from the far fires (`culg4c` 5aec6b6) with First Feel 4 joined in.
- The opening is the last of the night (new hour `last_dark`); before dawn when the scene ends, sunrise after the road fight.
- Far fires (`slice/extras/far_fires.gd`): a line of fires along each ridge, dark ridges, wide torn smoke lit from below, one wind; two far mountains stand behind the near ridges.
- Three guards stood behind a tree for the play camera: two trees and one guard moved. The low camera at the giant tree keeps the usual side (no turn there and back).
- The water puzzle gives two hints to a player who gets no further. Opening words: "at the end of that night" (my choice; part one ends in the evening).
- Picture tool and the scene film are fast in the cloud (3D switched off while waiting).


## 31 Dec: The Gates of Lanka as a battle (claude/project-thread-xr25ob)
- Joined with First Feel 4 (olkydo 2f37868). `slice/extras/flag.gd` now serves both uses ("when"/"from", "near" with 3 or 4 numbers, `of`, `raise`).
- New steps: "pickets" (first fight, Chapala joins), "hold" (defend Rama's standard in three companies, at most four at once), then the line to the gate (most 4, need 14).
- One picture direction for the whole level (`YAW = -45` in the recipe): the great wall runs from the left of the picture to its top and nothing tall stands between him and the camera.
- Trap: a defend wave set down near the moat ends in it (an archer backs off) and the step never finishes.

## Not in a build yet, 30 December: Ravana's Court (branch `claude/project-thread-ncqqy8`)
Chapter 9's first level, made from nothing: `tools/levels/rework/ravanas_court.py`, played as `rw_ravanas_court`.
- THE HALL (`theatre/ravanas_hall.gd`): the one throne hall of the game, for scenes and to walk through (`extras/throne_hall.gd`), by night and by day.
- THE STREET (`extras/gatekeepers.gd`): an envoy between guards; three captains, a wrong word costs ground, never a dead end.
- THE FOOT (`tasks/foot.gd`, `still`): he wins by doing nothing; striking is the temptation.
- THE ROOFS (`extras/roofs.gd`): roofs, ledges, hanging lamps that sink, archers in windows, flowers and pavilions; who falls stands on the last roof again. THE BELLS (`extras/alarm_bell.gd`): the rope's peg, and the bell on whoever stands beneath.
- My choices: the captains' order, the three bells, the clay army on the palace roof, where the fights are.

## Not in a build yet, 30 December: Brother Against Brother and Farewell to Vali (branch `claude/project-thread-7ybsj8`)
- Both built from nothing on one land (`tools/levels/rework/kishkindha.py`). BROTHER AGAINST BROTHER: the hall, a mother and her child under the brothers' fight (beam, roofed cart, grating, wedged rock, each for two), the twin's parting, the field. FAREWELL: three places he loved, a log for two bearers, the pyre, four lamps, the plate, first rain. No fight in it.
- The twin and people in Angada's care walk round what stands in their line.
- My choice: no climbing, double jump or trees in the streets while the brothers fight. Not checked: most pictures, a human hand, speed on Reddy's PC.

## Not in a build yet, 30 December: scenes of chapters 3 and 4 (branch `claude/project-thread-gunebm`)

- A STRANGER IN THE PALACE: nine scenes, CHAPTER 4: ten, written by `tools/stage/ch3.py` and `ch4.py`. The March of the Bears plays its opening, the old bear and the forgotten guard as scenes; `kit.py staged()` puts a scene into a level.
- Everybody in a scene turns with weight, no jerk of the head; feet stop when the walk is over; animals near a scene step aside.
- Sita, carried off by Ravana, reaches for the forest and calls.

## 31 December: one way into every level and one way out (branch `claude/project-thread-c7dv16`)
Reddy on First Feel 4: "the level exit and entries are rough and poorly managed". Before: he stood at the start with the title over a slow fade; at the end the card stood for 7 seconds while nothing happened, then the buttons died and a page jumped onto the standing picture.
- `slice/passage.gd`: he walks in while the picture opens; at the end words and Om, he walks on, one fade, then the page or the next level. Rules and keys: MAKING-LEVELS.md, "How every level begins and ends". My choice: 6 metres in, about 5 seconds out, the stick takes him over at once on the way in.
- Playing time is written to `playing_time.csv` beside the folder "feedback" (Reddy, 30 Dec: track the whole playthrough; at 25 hours stop adding).
- Checks: `tools/check.sh passage:<level id>`; film: `tools/passage_film.sh`.

## The First Lamp of Harvest, 31 December: the hill stair and a green orchard
- `pilgrim_steps` with `"landing": 1.8` is a built stair: even treads set into the slope, an unbroken kerb, a round landing with a lotus at every turn. The climb must be level that far on both sides of a turn (`with_rests` in `tools/levels/rework/harvest_lamp.py`). Without "landing" it is the old loose stair.
- A level's own sky (`"sky": {"own": {...}}`) knows two more words: `shade` (brightness where the sun does not reach, 1 = as everywhere) and `dread` (how far the grey shadow of rakshasas lies round camps, tasks with guards and hunters). My choice for this level: shade 1.7, warm -0.3, dread 0.25, because thieves in an orchard have no camp and a guarded task of 26 m turned the whole orchard grey.
- Checked: walk, plan, floating of rw_harvest_lamp; mood; sky.



## 0.55.0 "First Feel 4", 30 December: the joined build after Reddy's third play
Joined on `claude/project-thread-olkydo` from First Feel 3 (957788ab), each with its own entry below or in its branch's notes:
- the remade bodies, 69 people and both bows (`mrpd9g` a241c90); Rama, Lakshmana and Rama as king keep First Feel 3's bodies.
- soft, moving leaves (`13pbbw` 8bb8f8ae); meditation with the Om (`m5bau5` 25bec32); The Hall of Two Doors made clear (`7c2t4a` cba6b2e); dark nights with firelight and shadows (`l0tbwy` cae605b).
- HOW-TO-PLAY.txt: meditation and a short "New in First Feel 4".
- F9 (Reddy, 30 Dec: "make some other key the shortcut for screenshot"): `notes.gd` `snap()` keeps a note with picture and place but no words at once; the game does not stop. F8 as before. Check: `ui`.
- From the PC film: High graphics draws fire shadows as Medium does; the twin's hint says what the button does at that moment (`gifts.gd` `does()`); its word gives way to the strip of moves; no hint while the talk camera flies back; a lesson told twice stays away (`coach.gd`).

## In 0.55.0: meditation with the Om (branch `claude/project-thread-m5bau5`)
Reddy: focus builds by meditation and heals him; "just an animated icon over his head", torso size, its light on the surroundings.
- ONE PIECE for every level: `devotion/meditation.gd` (`lv.devotion.calm`). Hold the medicine button (`s_heal`): he sits cross-legged. Quiet: lotus +10 and health +12 a second. Enemies near: only the focus he has becomes health (1.25 focus for 1 health), from 5 focus up; a blow ends it; whole again, he gets up by himself. Numbers at the top of the file.
- THE OM: `devotion/om_sign.gd`, drawn by `tools/make_om.py` from the Om of the game's font Eczar as carved gold. Faces the camera always (never mirrored), never on the ground, brighter as the lotus fills, with a warm light on him and the land.
- BUTTON: a short press is medicine as before. Held 0.55 s without pointing: meditation. Held and pointed (stick or mouse): the medicine wheel as before (`ui/wheel.gd` holds(), long_hold()). My choice: he need not keep holding; stick, jump, dodge, a blow or the button again ends it.
- LAMPS (`lamp.gd`): resting at a diya seats him before it; health and focus fill in about three seconds, the journey is saved, the Om sound is heard as wired before. The first lighting still heals at once.
- RAMA IS NOT YET HIS GOD before chapter 8: `SliceDevotion.rama_known`, `plain()`, `lore_of()`. Before it: no name on the standing stones ("Sit in silence"), no letters in the shield ("Shield of stillness"), no name under "fallen", and the lore lines about praying his name are hidden.
- After the coordinator's look: bolder strokes; the light is a sixth by day and full at night and in caves (sky value "night"); the camera comes nearer and lower while he sits (`level.om_view`); his weapon lies farther from his knee (`arsenal.gd` lay_down). The model has no eyelids: his head is lowered. The Bhakti step "The Name" reads "Stillness" before chapter 8; lore notes that name Rama open from chapter 2.
- Checks: `tools/check.sh bhakti save fight`. Films: `--slice-bhakti scene=om,omnight quick`.

## In 0.55.0: dark nights, firelight and shadows (branch `claude/project-thread-l0tbwy`)
Reddy, 30 Dec, playing First Feel 3: "the night needs to be much darker and there should be fire and shadows ray traced".
- NIGHT is about four times darker (`skies.json`, "night"): moon 1.45 to 0.42, sky light 1.4 to 0.42, the haze nearly black, Angada's own glow 2.2 to 1.3. The moon on the edges of people (`weather.gd` EDGE) stays. Other hours are unchanged.
- FIRE is the light of the night (`flicker_light.gd`): every flame turns orange-gold at night, shines more than twice as bright and 85% farther. The nearest fires to Angada throw soft shadows, and the light wanders with the flame so the shadows move; they fade in and out, never pop (`weather.gd` `_shade_fires`).
- GRAPHICS (`level.gd` `apply_quality`): Low 1 fire with shadows, still; Medium 3, moving; High 3, drawn as on Medium (measured on the RTX 2060 among five fires: five finer, softer shadows 46 fps, three 37 against First Feel 3's 58; as Medium about 60); before that: finer, softer far from the foot.
- RAY TRACING: Godot 4.8 has none ready for shadows or light (its own class list names it only in `RenderingDevice`, raw building blocks). My choice: ordinary real-time shadows, softened.
- Check `sky`: night may be dark now ("dark but never black"); "lightless" is left out like the caves (it failed before).
- NOT MEASURED: speed on Reddy's card. Not seen: night in rain, the other night levels, a controller.

## Calm camera (30 Dec, after First Feel 3; not in a build yet)
- Reddy: the camera was nauseating. Every flight of the picture is now paced by its size and eased; big turns and far shots are a short cut through black; no shake on ordinary blows; setting "Calm camera" (on). The Hall of Two Doors keeps one direction on road and courts (9 turns became 1). Rules: MAKING-LEVELS.md "A calm camera"; check `camera:<level id>`; `tools/camera_plan.py`.
- Mended: a side-view stage dragged Angada back when he was set down elsewhere while the picture closed (`views.gd hold`). My choice: in The Hall of Two Doors the gates and the bars of the great door are told by words and sound. About 10 black cuts became 2. A boss's great moment cuts and never swings; Angada never leaves the picture; the hall beside the road moved to the other side, where its roof hides nobody.

## After 0.54.0: stone legs and whole crowns (branch `claude/project-thread-syscd7`, on muyp7r 37c692e)
- The curse on The Forbidden Hill (`slice/extras/stone_feet.gd`): the stone on his legs was a light grey that came out white, like cloth. Now grey-brown rock in pieces with dark cracks, a little moss and a jagged edge; it leaves piece by piece with falling shards. Colours in that shader are linear: keep them dark. The pattern is measured from him and turned with him ("here", "turn").
- Tree crowns that open before the camera (`slice/foliage.gdshader`): wood is no longer pulled to its middle (limbs half inside the opening became grey torn shreds). Limbs, bark and branches keep their shape and thin out as fine points; they reach wider than leaves ("wide"), and when the stem just above the part that stays is in the opening, all wood of that tree goes (function `opened`). Dead stems (`_dead_tree`) have no leaf data and never fold.

## After 0.54.0: plants that answer (branch `claude/project-thread-muyp7r`, on 13pbbw 8bb8f8ae)
Reddy, 30 Dec: "same treatment for vegetation and also its interactions with the physics with the objects in the game", and: the bending once caused the "fish lens".
- THE RULE, kept: a plant moves only when something really touches it, the way that thing moves, and each plant in its own time. Nothing is pushed away round anybody, nothing travels with him, the ground and the picture are never bent. Checked on film (walking, stopping, turning in the grass of The Forbidden Hill, play camera and long lens): no disc, no ring.
- GRASS: broader, softer blades (`meadow.gd`), and it moves in the same gusts as the trees (`grass.gdshader` uses `gust_at`), each clump a little late.
- BUSHES, FERNS, low plants: lit as one round soft thing, dark at the heart (`foliage.gdshader`, the `bows` part). TALL plants (banana, monstera, shrubs) now give a little at a touch too (`stiff`).
- WHO TOUCHES (`level.gd _tick_brush`): Angada, rakshasas, companions, animals. A landing from a height treads the grass flat under his feet only.
- BLOWS (`level.gd _blow_in_plants`): a swing sweeps the plants along with the stroke, a blow on the ground presses them flat, a line blow parts them; a few leaves fly where there is green.
- WHAT LASTS (`brush.gd press`, `scorch`; second small map, half-metre squares, 15 m round him): under a thrown or rolling stone, a fallen rakshasa, a felled tree, plants lie flat and pale, then rise in 14 s; where fire burnt they are black and shrunk for some 40 s. Rain weighs grass and leaves down. Vayu's wind bent them already.
- LOW graphics: every plant asks one square of the map instead of five (`brush.plain`).
- Film it: `--slice-plants level=<id> at=x,z scene=walk,blow,stone,gust,fire [close]` (`slice/tests/plant_shots.gd`).
- My choices: grass height unchanged, so enemies and warnings on the ground stay as easy to see as before; no ring in the grass at a landing.
- Not done: creepers and reeds have no shapes of their own in the game yet (they are drawn as other low plants); palms move as trees. Speed on Reddy's PC not measured.

## 0.54.0 "First Feel 3", 30 December: everything from Reddy's second play
- RUN: the hand-made run `Bound_Run` is out again, Angada runs with `Jog_Fwd` as in v0.51 (`hero.gd`). JUMP: arms nearly straight in the air (`forge.gd` AIR, AIR_FOLD).
- **The remade characters of 30 December are in**: 69 bodies (clean jewellery that follows one bone, folded shoulder cloths, firm elbows, the bear in Jambavan's style) and both new bows, whose string now runs 17.5 cm behind the grip. Rama, Lakshmana and Rama as king keep the bodies of First Feel 3. Bharata, Trijata, the old rakshasa mother and a human child have bodies and cards (joined from 8t5gml). Everybody's movements were made again.
- THE FORBIDDEN HILL: reworked, and nothing throws him back (`stone_feet.gd`; check `thrown:<level id>`). While somebody speaks the curse waits, and the strip of moves is hidden (`limits.gd`).
- Joined: trees and takedowns (5bfrj3 e8422811), the hill (sjblej 8856c375), Mahaparshva and the Tree-Feller (vo1vp1 cd6872e3). Their own entries follow.

## In 0.54.0: trees and takedowns made simple (branch `claude/project-thread-5bfrj3`)
Reddy: no climbing of trees, only jumping on, from tree to tree, and hanging for takedowns; the takedown is offered only when an enemy is underneath.
- NO TREE IS CLIMBED. The dead stems and banyans in two boss rings were still climbed as walls: now one jump puts him on top (`Box.seat`, Perch kind "stump"). A leap at a trunk no longer gets round `"limits": ["trees"]`, nor works with a load in his arms.
- UNDERNEATH (`hero.gd` UNDER): 2.7 m aside from a bough, up to 4 m under a wide crown (before: 6 m). Only then the red lotus, his shape through the leaves (`prey_outline.gdshader`), a window in the crown, and the words, which name both buttons.
- THE DROP: the camera goes down under the leaves with him (`level.gd` _drop_spot) and there is less dust.
- [Hang] from a perch takes the bough on the side of the nearest guard who has not seen him.
- Checks: `trunks:<level id>` (runs and leaps at up to 60 trees), `drops:mango_groves`. Film: `--slice-moves scene=hunt level=playground fps=60 every=9`.

## 0.53.0 "First Feel 2", 30 December: Angada's arms, and controls to try out
Reddy, in the first minute of First Feel 1: "the animations are broken ... angadas arms are messed up".
- WHAT IT WAS: the tool that makes our movements (`slice/anim/forge.gd`) put the fist where a pose asked and let the elbow go anywhere. In a run the chest leans, so "elbow back" became "elbow up": at ear height, folded shut. Nearly everybody ran so (257 faults in 50 characters).
- Now an elbow has limits (`SliceForge.ARMS`): how far it folds, how high it stands over the shoulder while the hand hangs; walking and running stricter. Angada's folds less, because his stiff gold guards swallowed the elbow. All movements made again; the run's hands swing lower.
- Angada's arms and weapon are kept out of his body in blows, as everybody else's already were (`SliceClear`).
- The heavy blow is lifted a little farther from the shoulder, so that both hands stay on the mace.
- Checks: `tools/arms_check.gd` (every clip, also in a finished game), `tools/check.sh arms:playground` (in play).
- With it: the layouts for keys and controller, below.

## Part of 0.53.0: trying out controls (branch `claude/project-thread-f5swpd`)
Reddy: "make the controls remappable ... i want to be able to test out controls". Changing buttons existed; new is what makes trying quick.
- LAYOUTS, top of Settings, Buttons (the controller's also on its own page): keyboard Standard, Keys strike (J, K, L), My own; controller Standard, Face buttons strike, Triggers strike, My own. Each remembers what is changed in it. Data: `LAYOUTS` in `slice/ui/keys.gd`.
- A button that is taken: the row says whose it is, pressing it again swaps the two; one that cannot be had says why. Moves that share a button (standing, crouched) move together when they must.
- Right stick: speed when aiming a god's power, and up and down turned over.
- With a controller in hand a row changes the controller's button at once, not the key.
- Checks: `tools/check.sh ui pad aim:playground` (every button on every move in every layout).
## Not in a build yet, 30 December: The House of the Sun, new from scratch
- Level `rw_c2_26_sun` (recipe `tools/levels/rework/rw_c2_26_sun.py`): a ring from the black spring up to the sun and back to where it began. One idea, light wants to go on: bronze servants hold the small sun and make a long ray, mirrors on wheels send it on, sun wheels open doors, false walls come apart, black water clears. Laghu waits below at the last mirror and turns it when he is called.
- New extras: `long_ray` (how to use it: MAKING-LEVELS.md), `shades` (rakshasas without a body until light falls on them; it lasts 7 s after the light is gone), `great_hall`, `bench`, `ray_given`; `dark_ones` can walk a round and stand on plates; ornaments know a golden `tree`. New sky `sun_house`.
- Two staged talks: `black_water`, `clear_water`.
- Tried by robots: whole way, careless player, the last fight (`part=golden level=rw_c2_26_sun from=shadows upto=shadows fight=2`: parries and stays near the ray, wins 2 of 3; `fight=1` only hits, loses).

## Not in a build yet, 30 December: The Lightless Cave, new from scratch
Reddy: "build it all"; no way round, nothing floats, the power is the puzzle.
- One light, five people: carry the small sun, leave it, call it back. Stone lotuses open in it, creatures turn to stone in it and serve as stairs and weights, the others walk only where it shines. Level `rw_c2_25_cave`, recipe `tools/levels/rework/rw_c2_25_cave.py`, parts in `slice/extras/` (halls, small_sun, stone_lotus, dark_ones, party, temple_door, last_water, flag, ornaments, carved).
- My choices: a fall costs 4 life and puts him back at the edge; the rock cannot be climbed here; seven ghouls in the long hall.
- Checks: `tools/check.sh plan:rw_c2_25_cave shut:rw_c2_25_cave floating:rw_c2_25_cave`; a robot plays it: `tools/golden/par.sh rw_c2_25_cave "" "do=careless stage=0 seed=1"` (stages 0 to 4). Pictures: `tools/golden/tour.sh rw_c2_25_cave "u,v;u,v"`.
## Not in a build yet, 30 December: a richer world
Reddy: "suck low fidelity and unpleasing to look at visuals. everything need to change ... build it all".
- WATER (`water.gd`, shaders river, stream, fall, boil, pool, dry_bed, sea): clear water with depth, foam lace, falls that tear and turn white.
- TOP OF THE FALLS (Reddy: "looks weird"): the water comes out of a pool in a worn bed of rock, is parted by boulders and bends over a round edge.
- ORNATE BUILDINGS (`carver.gd`, `ornate*.gd`, `ornate.gdshader`): gate tower, stepwell, halls, rock temple, houses, palace, river steps; all puzzle pieces and plain blocks are carved stone now. How to use: MAKING-LEVELS.md.
- ROCK AND EARTH (`granite.gdshaderinc`, `ground.gdshader`, taken out of level.gd): cracks and shelves, uneven stains, pebbles, fallen leaves.
- My choices: all colours and sizes; stone figures are our own people turned to stone (never Rama, Sita, Lakshmana or Hanuman).


## Not in a build yet, 30 December: Ravana's Court (branch `claude/project-thread-ncqqy8`)
Chapter 9's first level, made from nothing: `tools/levels/rework/ravanas_court.py`, played as `rw_ravanas_court`.
- THE HALL (`theatre/ravanas_hall.gd`): the one throne hall of the game, for scenes and to walk through (`extras/throne_hall.gd`), by night and by day.
- THE STREET (`extras/gatekeepers.gd`): an envoy between guards; three captains, a wrong word costs ground, never a dead end.
- THE FOOT (`tasks/foot.gd`, `still`): he wins by doing nothing; striking is the temptation.
- THE ROOFS (`extras/roofs.gd`): roofs, ledges, hanging lamps that sink, archers in windows, flowers and pavilions; who falls stands on the last roof again. THE BELLS (`extras/alarm_bell.gd`): the rope's peg, and the bell on whoever stands beneath.
- My choices: the captains' order, the three bells, the clay army on the palace roof, where the fights are.
## Not in a build yet, 30 December: scenes of chapters 3 and 4 (branch `claude/project-thread-gunebm`)

- A STRANGER IN THE PALACE: nine scenes, CHAPTER 4: ten, written by `tools/stage/ch3.py` and `ch4.py`. The March of the Bears plays its opening, the old bear and the forgotten guard as scenes; `kit.py staged()` puts a scene into a level.
- Everybody in a scene turns with weight, no jerk of the head; feet stop when the walk is over; animals near a scene step aside.
- Sita, carried off by Ravana, reaches for the forest and calls.



## Not in a build yet, 30 December: effects (branch `claude/project-thread-thobwz`)
Reddy, 30 Dec: "pay attention to effects animations (not just for angada) throughout the game". How and with what calls: `docs/EFFECTS.md`; film any of them with `part=fx`.
- POWERS of the nine gods drawn new in three steps each (`gifts/wonder.gd`): one style, no hoops, no white blots.
- GIFTS come, grow and go home each in the god's own way (`gifts/gift_light.gd`), no fanfare. NINE LINES stay in the mace (`gifts/mace_lines.gd`).
- BOSSES (`boss/dread.gd`, `boss/shadow_hand.gd`): the shock ring is torn earth, not an orange hoop; fire lanes, pull, storm, the shadow that is drawn away, false ones, helpers called: each boss in his own colour. The warning on the ground stays charcoal and ember for everybody.
- SORCERERS: the spell gathers in the hands, flies as a knot of cold fire (`boss/hex_bolt.gd`), breaks on what it meets.
- WORLD: leaves, chips, stones, ash, embers can be seen from the play camera; a blow shows which way it went; who falls into water throws up a crown.
- Not checked: speed on Reddy's card (no graphics card in the cloud).


## Not in a build yet, 30 December: chapter 5, The Sage's Curse
- A dead canyon with three forks (stones, roots and drift show where the river ran), a cistern that breaks in the fight, the boy's well, Varuna's first gift, then the river stair: rain fills a lock, its doors shut, lotus leaves rise and carry. Trunks jam doors and drift out; cracked locks stay full only under water from above. Finds: a toy boat, a green shoot.
- Recipe `tools/levels/rework/sages_curse.py`; parts in `slice/extras/`: canyon, river_stairs, dry_well, cistern, toy_boat, last_sip, dead_giant, dead_ring.
- Shared mends: `ornate.gdshader` failed to compile together with the living land (two things called "alive"; now `mossy`); a talk with a companion points to where he tells it, not to him.
- My choices: river locks with doors instead of leaves sliding over sills, all numbers.
- Checks: `tools/check.sh plan:rw_sages_curse shut:rw_sages_curse floating:rw_sages_curse`.

## Not in a build yet, 30 December: chapter 5, The Falling Water
Reddy: rain, vines as the way up and the puzzle stay, all else new.
- Four dry faces, each a puzzle of where the water runs (`extras/living_wall.gd`, `vines.gd`, `terraces.gd`), then he leads the river home with a cloud that follows his hand (`extras/river_home.gd`, step 3 of Varuna in `powers.gd`). Green comes back wherever water is (`life.gd`), at the end the whole valley.
- Shared: `extras/grows.gd` (any god's power grows inside a level), `extras/goes_up.gd` (somebody climbs before his eyes), `part=script` (plays any level by a list of orders), water is no longer black on machines without Vulkan.
- My choices: all numbers; dead branches break until the river is home, so no trees as a way round; dry golden morning, green evening.
- Finished 30 December: water wheel with a lift to a hidden shelf (fish pressed in stone; living fish once the river is home), a weir whose gate a second wheel lifts after roots have pulled a stone out of it, trunks that swim down the river; pools set into the rock. Scenes "A leader drinks last", "Stand still", "They drink" staged (`tools/levels/rework/falling_water_scenes.py`, movements in `slice/anim/water_stagings.gd`). A robot played it from start to end in one go; saved and opened again half way down the river.
- Checks: `tools/check.sh plan:rw_falling_water shut:rw_falling_water floating:rw_falling_water`.

## Not in a build yet, 30 December: a richer world
Reddy: "suck low fidelity and unpleasing to look at visuals. everything need to change ... build it all".
- WATER (`water.gd`, shaders river, stream, fall, boil, pool, dry_bed, sea): clear water with depth, foam lace, falls that tear and turn white.
- TOP OF THE FALLS (Reddy: "looks weird"): the water comes out of a pool in a worn bed of rock, is parted by boulders and bends over a round edge.
- ORNATE BUILDINGS (`carver.gd`, `ornate*.gd`, `ornate.gdshader`): gate tower, stepwell, halls, rock temple, houses, palace, river steps; all puzzle pieces and plain blocks are carved stone now. How to use: MAKING-LEVELS.md.
- ROCK AND EARTH (`granite.gdshaderinc`, `ground.gdshader`, taken out of level.gd): cracks and shelves, uneven stains, pebbles, fallen leaves.
- My choices: all colours and sizes; stone figures are our own people turned to stone (never Rama, Sita, Lakshmana or Hanuman).
## Not in a build yet, 30 December: scenes of chapters 3 and 4 (branch `claude/project-thread-gunebm`)

## Not in a build yet, 30 December: Hanuman's Leap, new
Chapter 7, first level, from nothing: ten scenes of the new script, Sampati carried down his cliff (the way has to be made with slabs of rock), the breaking stones in the surf, the hermit and the child on the cracking mountain, and the leap as Hanuman: Mainaka, Surasa, the golden city.
- Shared: carrying (`hero.bears`, `mover.careful`), limits "jump" and "strike", walls that change their size are listed anew (`world.moved`), scenes that wait for the player, Jambavan can sit.
- My choices: no enemy but one small band on the beach; Surasa's jaws give 7 seconds, and she opens again if he is late.
- Not yet: `slice/chapters.gd` still names the old parts; put `rw_hanumans_leap` there when the levels are joined.

## Not in a build yet, 30 December: enemies and bosses with questions of their own

## Not in a build yet, 30 December: The Smallest Builder, chapter 8 (branch `claude/project-thread-orceu5`)
Reddy, 30 Dec: levels designed round a power that grows, movable things for every power, no way round a puzzle, nothing that floats or clips.
- LEVEL `rw_smallest_builder`: the quarry and the old shrine, the first stone, three stretches of bridge as puzzles with Saagara's wave, the evening walk with Laghu, the raid at dusk, the squirrel, the road of five days. Two finds: the names, the squirrel's store.
- SEA: rafts, wrecks and giant shells that waves carry and he can ride; a living sea floor where the sea opens.
- My choices: Angada pushes the first stone in instead of carrying it; three new lines for Laghu when he pours out his basket; the last stone has four strokes and rocks until sand lies in the crack.

## Not in a build yet, 30 December: old mistakes mended (branch `claude/project-thread-308zk7`)
Reddy, 30 Dec: clipping and floating are to be looked after everywhere in the game; in "protect" tasks the others must not stand and watch; the funeral and Hanuman's kneeling must be dignified.
- FEET (`drawn.gd`, `anim/soles.gd`): everybody's soles stand on what is really drawn: stairs, roofs, boulders, slopes; the hips sink with the lower foot. Only the picture changes, never where he stands for the game.
- CHECK `floating:<level id>` finds pieces in the air, buried things and people off the floor. `tools/fit_blocks.gd` fitted the solid shapes of the buildings to their models.
- The camera never ends inside a hill (the "torn rock" was the hill seen from inside). He no longer runs on the spot against a wall.
- FRIENDS (`allies/helper.gd`): people of the story, townsfolk and those he escorts fight if they can and step behind him if they cannot; Rama and Lakshmana shoot, and nobody strikes them. `"fights": false` on an escort turns it off.
- HANUMAN kneels with his hands joined before his face. At a funeral (`level.solemn()`) Angada walks with the fire and carries no mace.
- WORDS stand over the speaker's head while he is in the picture (`hud.gd _words_over`), else at the top.
- NIGHT: moonlight along the edges of rakshasas (`weather.gd _edge`).
- KUBERA'S gift is gone; his chariot stays in the story of the raiders.
- AFTER A TALK people walk until head, feet and shadow are out of the picture (`story.gd _go_off`). Before, they were gone while the feet were still seen.
- NO SPOILERS on the powers page: a gift the story has not brought yet reads "Not found yet", without name or lore (`ui/devotion_page.gd`); what is not in the game is not listed.
- No tall dark band for one picture when somebody begins to speak (`hud.gd`).
- `tools/check.sh` knows by itself which level ui, tasks, scene, beasts, doors, playground need; those all pass.
- My choices: the distances at which friends fight, the edge light, the walk at the funeral.

## 0.52.0 "First Feel 1", 30 December: an in-between build for Reddy
Reddy, 07:43 UTC: "is there an intermediate build you can drop for me?" Everything joined so far; the place to play is the powers playground, the other levels are the old ones.
- PERCH (`roost.gd`): every tree has a real bough with a fork in its crown; the balls of his feet and his left hand lie on the bark (measured on 12 kinds: 1 to 4 cm). New squat like a langur's. The somersault is gone: one stretched leap ("he's doing a loop de loop ... goofy").
- DROP (`hero.gd` _silent_prey, `mover.gd` way_home): from a seat he reaches a guard up to 6 m to the side; a red lotus lies round the feet of the one he would take; big ones only reel for 2.4 s; for 4 s one jump brings him back up. A hard blow or an arrow throws him out of the tree (`thrown_off`).
- PLAYGROUND: key G (or the pause menu): a camp under eight trees, with a lookout and a captain; shield bearer, stalker and captain in the meadow.
- Joined: new Angada, Hanuman and Vali (e59f76b), arcs and effects (73c8460), enemies (09fc924), mountains, limits, carved buildings (706c54a), bosses (5a509dd), any hero (`played.gd`).
- Checks: `tools/check.sh drops:mango_groves crowns:mango_groves playground:playground`.

## Not in a build yet, 30 December: chapter 4, Vayu's wind and The March of the Bears
- WIND in three steps (`extras/wind.gd`, first among a level's extras): gust; held on, a steady wind; let go, a whirlwind that stays 12 s. `extras/wind_speaks.gd`: the god's gift without altar, leaves and a voice, he opens his hand.
- PARTS that wind moves: `wind_wheel`, `windfall` (leaning pine, trunk on a rope), `drawbridge`; `chasm` cuts a gorge ("back": who falls in stands on the edge again); `bears` are too heavy to fly, wait before each gap, cross one by one; `overheard` small lines; `carved` stone, wood, bronze, cloth.
- LEVEL `rw_march` (recipe `tools/levels/rework/march.py`): snare wood from the treetops, cages, three gaps to be bridged for the bears, ambush in the pass, the forgotten guard (small stair), fires at night. Not yet staged: Rama and Sugriva at the start.
- Checks: `-- --slice-tests part=own level=rw_march file=march_tests` (plays all of it), `level=rw_test_wind file=wind_tests`, `tools/check.sh shut:rw_march floating:rw_march`.
- Mended on the way: a "behind" camera area pulled him along a line.

## 30 December: enemies and bosses with questions of their own
Reddy: "build it all"; enemies a real challenge, more than two at once; every boss his own question; "use that tree hopping mechanic smartly in the game for enemy camp takeouts".
- ENEMIES (`ranks.gd`, `docs/ENEMIES.md`): shield bearer, captain, stalker, a sorcerer's ward; all grow by chapter; 2 to 4 strike at once, never in the same moment; on Normal and Hard a light blow no longer stops a blow that is on its way.
- CAMPS AND TREES (`treewatch.gd`): nobody looks up but a lookout with torch and beam; sitting still hides; landing rustles; one strolls off alone now and then; arrows throw him down.
- BOSSES (`boss/arts.gd`, `docs/BOSSES.md`): eleven bosses lose the shared slam and get moves of their own. Vikata is unchanged.
- My choices: all numbers; kinds are mixed into old levels by themselves unless a level says `"mix": false`.
- Checks: `tools/check.sh ranks treewatch arts fight`. How hard: `godot --headless --fixed-fps 60 -- --slice-tests part=trial`. Films: `--slice-fight scene=ranks|watch`.



## Not in a build yet, 30 December: a richer world
Reddy: "suck low fidelity and unpleasing to look at visuals. everything need to change ... build it all".
- WATER (`water.gd`, shaders river, stream, fall, boil, pool, dry_bed, sea): clear water with depth, foam lace, falls that tear and turn white.
- ORNATE BUILDINGS (`carver.gd`, `ornate*.gd`, `ornate.gdshader`): gate tower, stepwell, halls, rock temple, houses, palace, river steps; all puzzle pieces and plain blocks are carved stone now. How to use: MAKING-LEVELS.md.
- ROCK AND EARTH (`granite.gdshaderinc`, `ground.gdshader`, taken out of level.gd): cracks and shelves, uneven stains, pebbles, fallen leaves.
- My choices: all colours and sizes; stone figures are our own people turned to stone (never Rama, Sita, Lakshmana or Hanuman).

## 30 December: trees, camera areas, his movement


## Not in a build yet, 30 December: the mace, and an arc for every weapon
Reddy: better attack animations for the mace, and the arc behind it as in the Hanuman trailer; effects for everybody, not only Angada.
- THE SWINGS (`slice/anim/blows.gd`, Gada_*): deeper wind-up, hips first and the mace last, a follow-through that goes past its end and settles. The third blow is a full turn with the mace (it was a kick; my choice), the fourth he leaps into the air for, the charged one goes higher. A leaping strike has poses of its own (Gada_Dive, Gada_Crash). When each blow lands, its reach and damage are as before.
- THE ARC (`gold_arc.gd`, drawn by `arsenal.gd`): pale heart, gold, dark rim; it tears into thin lines and is gone in about a quarter of a second. `glow` in moveset.gd says how great it is. Seen edge on, it turns a little towards the eye.
- GREAT BLOWS (`blaze.gd`): a thin torn ring and five rising blades of light. A struck foe flashes for an instant, sparks fly the way of the weapon.
- EVERYBODY (`streak.gd`): spear pale and narrow, palm green with leaves, hammer dusty, kicks small. Foes red, each boss his own colour (`BOSSES`), Hanuman orange.
- Wisps of air at a dodge and a double jump; tapered tails on arrows and stones; a ring and a conch for the Rally Cry; Garuda's feather shows when it turns poison away; thinner smoke round Vikata. With much Bhakti the arc sheds gold.
- Film: `--slice-fight scene=mace blows=four,over,turn,rise,rush,dive [near at=90] solo`, `scene=extras`. Check: `EXTRA="--blocky old-world" tools/check.sh fight allies`.



## Not in a build yet, 30 December: trees, camera areas, his movement

## 30 December: trees, camera areas, his movement

Reddy: jump straight onto a tree and from perch to perch like Monkey King; no flicker at a camera border; no climbing while the camera is switched; trees must not look goofy; animations need care.
- TREES (`world.gd` Perch, `mover.gd` "vault", `canopy.gd`): one jump at a tree puts him on its top, the next jump on the marked tree (12 m). Climbing up trunks is gone; cliffs and ruins stay climbable. [Hang] hangs him by the tail under the crown and brings him back up, an attack dives, a dodge drops him.
- The marker is a pale, see-through lotus. The crown bends under his weight, its leaves stay whole under him; none fill the screen when he swings back up.
- CAMERA AREAS (`views.gd`): the border has a width, so standing on it changes nothing; the camera flies as one movement; keys keep their meaning until let go. Inside an area he climbs no walls; ledges and perches still work.
- MOVEMENT (`anim/blows.gd`): new run with the mace, sling and bow, a stop with weight, a somersault for the second jump, he leans into bends.
- "Valmiki's Ramayana" wherever the epic is meant.
- My choices: distances (5 m from the ground, 12 m between trees), [Hang] for the tail.
- Checks: `tools/check.sh moves1 moves2 views`. Films: `--slice-moves scene=perch|ways -- --blocky old-world`.
- Fail the same way before this round, not mended: the robot cannot finish c1_12_spy, blocky_kishkindha, c2_27, c2_195 (its own check passes), c3_37 and c5_86, nor c5_85 without the polygon people.

## 30 December: the parry, and difficulty
Reddy: a parry with the satisfaction of Sekiro's but easy to time, chained attacks, and a difficulty setting.
- PARRY (`slice/parry.gd`): Z or the side mouse button, LB on the controller. A rakshasa's weapon flashes white; any press from the flash until the blow lands turns it aside. Pressed close to the blow it is a clean one: he sinks on one knee and can be finished at once with [Interact]. After any parry the next light blow hits 1.7 times as hard and carries the combo on; the heavy one throws him into the air.
- Forgiving: a press a tenth of a second too late still counts; held, the button blocks three quarters of a blow. A slam (ring on the ground) and spells cannot be parried, only blocked or dodged.
- CHAINS: once a foe is dead, in the air or on the ground, the next blow reaches 2.6 m further, to the next foe. A finisher asked for in the middle of a blow comes right after it; before, the press was lost. He may parry or strike on as soon as the last blow of a finisher has landed.
- DIFFICULTY (`slice/difficulty.gd`): Settings, Help and comfort: Easy, Normal, Hard; time to parry, how hard they hit, how much they endure.
- `parry.met(foe, clean)` is a signal a level can listen to. The camera no longer jumps when it leans in at a blow.
- EACH ENEMY ANSWERS DIFFERENTLY: a scout is thrown on his back; a warrior sometimes (3 in 10, `SliceDemon.doubles`) strikes twice, and opens after the second parry; a big one's weapon flies into whoever stands beside him; arrows and stones fly back at whoever sent them. A sorcerer's fire cannot be parried.
- BOSSES: every swing flashes white and can be parried; turn aside all the blows of one swing and he stands open for 2.2 seconds. A red glint means: get out of the way. Giants (Kumbhakarna, the Makara) have no such blows.
- Not yet: a sound of its own.
- Check: `tools/check.sh fight boss`. Film: `--slice-fight scene=chain|parry|kinds`, `--slice-boss scene=parry`.

## Controller and vibration, 30 December (on `claude/project-thread-oy39zt`, for the next build)
- Reddy: the controller was "bad and broken", powers "janky, would lock to certain distances". Cause: with a pad the aim was a direction only, always 7 m away (3 m in story levels). Now `gifts/pad_aim.gd`: hold LT, the right stick moves a spot freely within reach, it stays; let go (or RB, RT) to send; B puts it away. A tap goes to the nearest foe or unfinished puzzle piece, what he faces first.
- Layout: LT god's power, LB parry (its own button), D-pad right weapons, R3 lock on (a toggle), L3 crouch or tail hang on a tree, View map, held: satchel. Unchanged: Reddy's A, B, X, Y, RB, RT, L3, D-pad up, left, down. Buttons that share: `SliceKeys.may_share`.
- With several gifts the pad could not change them where powers are aimed (playground, puzzle levels): D-pad left and right while LT is held; D-pad up and down set the height of a stone. The playground's keys T, Y, N, P are in its pause menu.
- Mended: a knock of the mouse took the pad's signs away; pressing the right stick by accident opened the satchel; A that ended a talk also jumped; every small screen shake made the pad hum.
- Vibration: `SliceKeys.feel(name)`, patterns in `SliceKeys.FEEL`; strength off, gentle, normal, strong. Only the "quake" follows `level.kick`, and only from 0.1 up.
- My choices: release sends the power; the tail hang left LT; when a locked foe falls the next is taken.
- Not checkable by machine: how vibration feels. Checks: `tools/check.sh pad aim:playground aim:prologue`.

## 0.51.0, "Falling Water 1", 29 December: The Falling Water
- NEW LEVEL, The Falling Water (chapter 5, Varuna's rain), between The Sage's Curse and The Sleeping Asura. A dead waterfall in six steps; Angada mends the way of the water from below, and at the end the whole river comes down to the search party. Written by `tools/builder_levels/falling_water.py`.
- He can climb everything, so every task asks for the water, never for him. Rain on the search party itself is lost: the cursed ground drinks it (`thirsty` on a basin or bed; the game says so).
- Aimed powers have no waiting time. So that an order can matter: only one cloud at a time. A new cloud ends the last one on basins that leak or need several clouds (`pieces.gd rained`). New keys: basin `pours`, `secs`, `thirsty`; bed `pace`, `thirsty`; a camera area may have `when` (facts). `pours`, `pace` and `thirsty` are in the level builder.
- A basin that does not stay full shows cracks, more the faster it leaks, and one sees the water sink. Streams fall before a cliff, not through it.
- My choices: no water wheels (a full basin does their work); Jambavan, Hanuman, Laghu and Chapala are the thirsty party; the great basin needs four clouds during three waves; nobody dies of thirst, there is no clock.
- On the map, Rameswaram, The Bridge of Rama, Mahendra and Lanka are hidden until the story comes there.
- After the build "Falling Water 1" (not in it): finer cracks and wet spots on leaking basins; streams keep a little farther from the rock at a cliff's edge. Still open: hard corners where dry streams meet, a cut line in the foam where two streams join.
- Check: `EXTRA=leg=2 tools/check.sh falling:c2_195_falling_water` (4 legs).

## 0.50.0, "Sea Beasts 2", 29 December: The Chained Sea Beasts
- NEW LEVEL, The Chained Sea Beasts (chapter 8, the Ocean), played before the fight with the Makara, which now grows out of it. Four bays: the first beast seen from the side; rakshasas who follow onto the sea floor and are taken by the wave; two beasts on two heights, from above; the largest, four rings in two tides, low behind him.
- `slice/bay.gd`: Saagara empties a whole bay. Pressed once, the sea draws back and stands as a wall at its mouth; pressed again, or when the time is over, it comes in as one wave. Broken rings stay broken. New builder pieces: "Bay the sea can leave" and "Chained sea beast".
- `slice/captive.gd`: the beast, a timingila, the great fish of the old books. No picture of it was approved by Reddy yet.
- THE MAP (Reddy, 29 Dec). No more static while zooming: the patterns of sea, ash and rain grew with the zoom, so they raced over the land; now two sizes lie still and melt into each other, and the glowing cracks of the ash no longer run over the sea (`india_land.gdshader`, `india_sky.gdshader`). Chapters 1 to 4 and their levels stand far apart over all of Kishkindha, each with a seal of its own from afar. Chapters 1 to 4 are free of cloud and named from the start; 5 to 11 are "?" and "Not discovered yet" until the story comes there; every level keeps its name, its text and its lore back until it is reached. The small rakshasas that walked on the map are gone (Reddy: "they look bad"). All can still be opened (`SliceChapters.known`, `level_page.gd _told`).
- My choices: four beasts, not three as in the plan, because choosing which comes first needs two in one bay; whoever is caught by the wave loses some health and is not killed; the chains are our invention.
- Written by `tools/builder_levels/sea_beasts.py`. Check: `tools/check.sh beasts:c4_57_sea_beasts`.

## 0.49.0, "Camera Distance", 29 December: the player chooses how close the camera stands
Reddy: "the camera angle remains the same, just how close or far the camera is should be changeable in the settings".
- Settings, Picture: a slider "Camera distance"; 50 is the usual one. It is kept, and the land behind the pause menu shows it at once.
- `slice/level.gd` `own_dist`, `usual_dist()`: 0.7 to 1.5 times the usual 12.1 m. Farther back, shadows, rain, haze and (on Low) plants reach farther too, so that nothing appears at the edge of the picture.
- My choices: the range; in a boss fight never nearer than 0.85, so that the blow is seen coming; camera areas (2D, from above, behind) and lookouts stay as they are. Not on the mouse wheel: that changes weapons.
- Check: `part=zoom`; with a screen and "look" it takes pictures and measures speed.

## 0.48.0, "Varuna's Rain", 28 December: rain, and no ice anywhere
Reddy: "no ice i was skeptical about it from the beginning".
- `slice/gifts/downpour.gd`: how the rain looks: cloud, drops, mud, grass and flowers that come up and stay, lotus leaves, water. `gifts.gd rain_on`: what it does: mud holds the feet of foes (they can still strike; a heavy blow lands 1.9 times), whoever walks in later sinks in once, leaves on water bear him for 18 s, fire goes out. The same in the story levels and in the playground.
- `slice/pieces.gd`: dry basin (runs over into what it leads to), dry stream, dry root (grows into a way up). All three are in the level builder under "Puzzle pieces", and in the playground at the dry springs.
- The Sage's Curse: a buried well, Varuna's prayer, three dry springs. The Sleeping Asura: pits he tore, filled with rain; mud opens his guard. The Stolen Shadows: Agni comes at the watch fire; the boats and her pools burn; fire opens the Shadow Seizer.
- Varuna's face in the last fight: rain puts his fire out. Indrajit's Last Rite still gives Surya.
- NEW LEVEL, The Hall of Two Doors (chapter 2, the Ashvins): one plate and one door; a shaft only Angada can climb; two halves; a court of guards; the great door with two fires. Written by `tools/builder_levels/two_doors.py`, as a chapter level and as a level builder file; solved by `slice/tests/doors_tests.gd`. Left out of the design: the split picture (one picture from above shows both halves), living statues (brutes stand there).
- Mended: in a story level with puzzle pieces the power could not be aimed and did not reach them, so The House of the Sun could not be solved from the map in 0.47.0. Now the aimed powers are used there.
- My choices: the words of these steps; the sage's well is our invention.
- Known, and older than this: the robot cannot free the fishermen unseen (`walk:c3_37_boats`, step "oars"), and the playground's boss needs more than the robot's twelve blows (`half=spots`).

## 0.47.0, "Chapter Map 2", 28 December: one living map, 35 named levels, no numbers
Reddy: "more rustic, historic, ornate"; "i should be able to hold the zoom level at any place"; "undiscovered chapters are under cloud cover"; "zoom in much closer too"; "i dont want any artifact or game to be with random level numbers".
- `slice/ui/india.gd`: one map without steps, from all of India down to a level's own place; dragged, zoomed, stays where it is left. `india_view.gd`: its pictures (a whole one and sixteen near pieces for each land) and what lives on it. `india_frame.gd`: the stone frame that fills with gold.
- The land is photographed from the game's own trees, rocks and temples: `tools/india_map/ground.py` (real data), `land3d.gd`, `render_all.sh` (on a PC with a graphics card).
- `slice/chapters.gd`: 11 chapters, 35 levels, each with a name, its files ("parts") and its place. Files under one name are played one after the other, without the end page between them. `campaign.gd` takes its order from there; "number" in a file no longer orders anything. Old journeys go on where they stood.
- The House of the Sun is in chapter 6 (`c2_27_house_of_the_sun`), a copy.
- Gifts: Ashvins in Brother Against Brother, Surya from The Lightless Cave on, Saagara in The Smallest Builder, Garuda up to The Stealer of Faces, Vishvakarma in chapter 10, all nine in Rama and Ravana. The Forbidden Hill works without a gift.
- STILL THE OLD GIFT, because their tasks need it: The Sage's Curse and The Sleeping Asura (Agni), The Stolen Shadows (Varuna's ice), Indrajit's Last Rite (Surya).
- `tools/levels`: the changed levels are in KEEP; write no level again from there without looking at the difference first.

## 0.46.0, "Chapter Map 1", 28 December: eleven chapters on a map of old India and Lanka
Reddy: "10 chapters ... or 1st chapter no power ups and 9 with power ups and last where angada returns home"; "make the chapter select screen a map of india + lanka".
- `slice/chapters.gd`: the eleven chapters, their real places, gods, and which level belongs where. It wins over "chapter" in a level's file; "CHAPTER ONE" above a level is mended when the level is opened (`SliceChapters.mark`). A level written as words is still to come: put its id there when it is made. Level ids are as before, so old saves go on.
- `slice/ui/india.gd`: the map; it glides between four pictures (India, the south, Hampi, the bridge). `slice/ui/level_page.gd`: the leaf beside it.
- `tools/india_map/paint.py` paints the pictures from real data (Natural Earth, AWS terrain tiles, ESA WorldCover; CREDITS.md).
- Pictures of the page in a minute: `slice/tests/chapter_shots.gd`.
- My choices: no borders of today; the stones of the bridge are pale until chapter 8 is finished; each chapter says how sure its place is.
- Not done: the nine power levels ("still to come"), and the gifts inside today's levels still come in the old order.

## 0.45.0, "Level Builder 4", 28 December: puzzles, cameras, the sea, eleven more story steps
- `slice/pieces.gd` (was `playground_spots.gd`): the playground's pieces stand anywhere, many times, and open each other; new: lever, bronze pillar, fires, stone door, block, chest, dark place, lid on a spring. The playground uses them too.
- `slice/views.gd`: camera areas (2D from the side, from above, low behind him). `tasks/solve.gd`: a step that waits for a puzzle.
- Builder: Puzzle pieces, Camera areas, Chests, Fires, Boats; "Opens…" links two things; "Look through it"; one god's power for a level.
- My choices: light stops at walls and at 4 m of height; a chest without a link opens at once; a stone lid lies on a spring that waits for something.
- Eleven more story steps, the sea on any side, water that rises and falls, goods, battle remains, Lanka houses, dangers.
- Mended while the steps were played through: a step's herbs could land outside the map; Vayu's wind did not carry him over a broken bridge in a trial (in the air over a bridge the button now works at once, without aiming); a picture from above shows all of its area.
- Next build: a boat along a bent river, water channels, fire roots, tunnels.
- Pieces are not kept in a saved journey yet (a level from the builder is always played as a trial).

## 0.44.0, "Level Builder 3", 28 December: easy to work with
Design doc: https://claude.ai/artifact/32F4YrbdXRnvkTezirvTtH (first of three builds; next: everything to place, then tunnels).
- The land is made only on Generate (G) or Play; until then changes show as shapes and strokes (`editor/waiting.gd`).
- Many at once: Ctrl click, box, right-click menu, batch settings (`SliceThings.together`). Handles: `editor/grips.gd`.
- Tree with 6 branches, search, used last; right side closed until needed; controls behind "?".
- Smooth brush (`shape.gd soften`). Visible edge, land grows by itself. Strength of rakshasas (`level.gd fit`).
- Undo kept on disk (`desk.gd keep_steps`), history in words (`editor/history.gd`). Guards of story steps now heed "sees".
- Tests: part=hands. Not tried on Windows by a person yet.

## 0.43.0, "Level Builder 2", 27 December: plants, roads, rivers, surroundings, and safe saving
**A level of Reddy's was lost on 27 December**: its file in "My levels" held only its own name. The text of the level in memory had been damaged and was saved unchecked (inferred from the times of the files; the damage itself was not caught in the act).
- Every save is now checked: the text must be a whole level, it is read back from the disk, and only then takes the place of the old file. A damaged text in memory is replaced by a second copy that is kept beside it.
- From the first save on there are two copies on the disk; an older one is laid aside at the first change of every session and every five minutes.
- A damaged file opens as its newest whole copy, and the builder says so. When a save fails it says that the level was NOT saved, and what was not saved is kept for the next time.
**Reddy: "For the vegetation make an option to draw it procedurally".** Branch `claude/level-builder`.
- **Paint plants**, on the left: deep jungle, light forest, riverside, mango grove, open grass, and a brush that clears. How wide and how thick, the whole land at once, or all of it grown differently. The level keeps the strokes, and the same plants grow from them each time (`slice/plants.gd`).
- They keep off water, steep ground, paths, the start and whatever was placed, and grow anew when the ground is shaped.
- My choice: where nothing is painted the jungle grows by itself, as before. "Plants" is now called "Single plants".
**Reddy: "for roads and rivers add splines".**
- **Roads and rivers**, on the left (`slice/lines.gd`): click points, and a smooth curve runs through them. Earth road, stone road, river. Points can be dragged, added and taken away; width for all of it and at each point; depth of a river.
- A road evens out the ground under it and never gets too steep to walk, also up a cliff. **My choice: where it meets a river it crosses by a ford**, shallow enough to wade. There are no bridges yet. The great river and the sea it does not cross.
- My choice: the old tool "Path" is gone from the list, since "Earth road" does more. Older levels keep their paths, and rivers drawn by hand.
**Reddy: "add environment settings that I can set per level".**
- **Surroundings**, at the top (`slice/surround.gd`): eight ready-made ones, hour, weather and how strong it is, mist, wind, light (strength, colder or warmer), colours, withered land, height of the water, kind of land. Seen in the land while the page is open. "Name, sky, water" is now "Name, size".
- What the game cannot do yet: snow, hail, sandstorm, a wind with a direction, moon phases, another skyline apart from the kind of land.
- Mended: trees could not find their place in a level with a rolling log trap.

## 0.42.0, "Level Builder 1", 27 December: moves, screens, light, cave
**Fighting movements and small faults, for every character at once.** Branch `claude/moves-and-screens`.
- **Bows** (`slice/poly/poly_archer.gd`): the arrow lies on the string, the hand draws it to the jaw, he stands side-on and aims at his target, and the arrow leaves along that line. Rama's and Lakshmana's files may be `bow_royal.glb` and `arrow_royal.glb`; until they are there the other bow is used.
- **Legs walk** while he shoots or strikes and moves (`slice/stride.gd`).
- **Arms, clubs, axes and staffs stay out of the body** in blows, measured from each body (`slice/clear.gd`). Of 420 blows 85 still touch for a moment, mostly the giants.
- **Esc, main menu**: the title comes at once over the paused land. Before, the whole level was built again behind the picture.
- **Title and loading picture** with the new bodies: `slice/ui/art/home.jpg`, any 16:9 picture may take its place, the left third quiet. `tries=x,z,yaw_...` in `slice/tests/group_shot.gd` shows several places at once.
- Rain rings stay where they fell; the flame stays in its bowl; rock has no gaps between patches of land; carried things stay before the belly or above the crown, by their own size; stiff arms after medicine let go; whoever looks at somebody lifts his head; Hanuman's hands are before his face when he kneels.
- **Graphics: Low, Medium, High** (Settings, Display). They were there under the name "Quality"; Low is now far lighter: drawn at 0.6 of the size and sharpened, no mist or glow, shorter shadows, less grass and leaves, nearer. Changes at once, only the number of plants waits for the next level. Medium is unchanged. Measure with `slice/tests/speed_shot.gd`.
- **Light** (`slice/weather/weather.gd`, `skies.json`, all levels): more from the sun, less from the sky, cool shade, softer shadow edges; fires count for more in caves (`FlickerLight.deep`).
- **A cave near the start of the playground** (`slice/cave_mouth.gd`, "cave" and "signs" under "spots" in the level's file): the hill melts away as he steps in, the camera sinks before the mouth (`level.mouth_view`). The old dark camp has a sign too.
- **29 characters and the royal bow and arrow** from "for the game - next". Not taken: angada (and its two lighter ones), khadga, parashu.
- "Finish her" where the boss is a woman; companions run as fast as he does; people walk away after a talk (`story.gd`, `_go_off`), only scouts still leap.
- Known: Rama's and Lakshmana's quiver hangs a little off the back; r_sorcerer's sash stands off when he runs. Told the model project.
- My choice: Jambavan stands without his staff in the title picture, it hid Rama's bow.
- To repeat: `slice/tests/strike_row.tscn`, `slice/tests/clear_sweep.tscn`, `--slice-model scene=carrying,bowwalk,slingwalk,spearwalk,bowstill,leaving`.

- The finished build can go round by itself: `"Vanara Level Builder 1.exe" -- round=make|again|playground out=C:/tmp` (`slice/round.gd`); it leaves "Round check" in My levels, delete it afterwards.
- Known: the program may end with an error (0xc0000005) while it closes, after everything is saved. Earlier builds have such entries in Windows' log too. Not looked into.
- Not measured: the speed of Low, Medium and High; the graphics card was busy.

## 0.42.0, "Level Builder 1", 27 December: the level builder
**The level editor became a level builder**, on the main menu. How to use it: `docs/MAKING-LEVELS.md`, part 1.
- New: shaping the ground, rivers and gorges, a view that turns, friends, notes, how far guards notice, editing boss battles, all nine powers while playing, a notebook, saving by itself, "Ready for Claude", cave entrances, copy and delete.
- The land answers about four times faster after a change (4 to 5 seconds before, about 1 now).
- My choices: levels live in `My levels` beside the builds; notes and what guards notice are shown while playing until switched off; F5 goes back at once; a deleted level is only laid aside in `history/deleted`; Kumbhakarna and Makara are left out.
- Looked at in Ashfall: its brushes raise the ground a little at a time under the mouse. Ours are strokes that can be chosen and changed afterwards; its way of redrawing only the touched ground was taken over as an idea. Cogwright's level builder places ready-made ground pieces and has no brushes, so nothing was taken from it.

## 0.41.0, "New Characters 1", 27 December
**Every character made new by the other project, in the whole game.** 68 bodies and 10 weapons as files; Angada, his friends, the townspeople, the rakshasas, Ravana and Kumbhakarna.
- **They all stand in the playground**, in six rows at their true height with their names. P goes there, O makes them stand, run or strike, I looks at the nearest one from close by. They do no harm.
- **Surya**: the sun is gone after a moment. Only in the dark, with nobody where it lands, a smaller light stays 40 seconds.
- **Saagara's wave** strikes every foe in the water, also those thrown down, the heavy and the frozen, and carries them along. Before, whoever was already in the air was passed over.
- **Garuda's wings** sit on his back and move with it.
- **Varuna is the god of rain, Saagara is the ocean**, wherever it can be read. Varuna's power is still ice, until Reddy decides.
- Not played through again with the new bodies: the story levels, the fight with Kumbhakarna, the riders, the talks.
- My choices: the 40 seconds, the order in the rows; the names on the ground.
- For the artist: shine, metal and glowing eyes are read from the picture in the file; a bow file is turned by the code (`docs/CHARACTERS.md`). Checks: `half=wave | sun | wings | gallery`.


## 0.40.0, "Powers Playground 2", 27 December
**The nine powers made new, in the playground only.** The story levels still have the older ones, until these are judged.
- **X shows, a click does.** The ground shows the area, rings mark whom it will meet, a line shows how far it reaches, and the mouse pointer becomes the god's sign (grey when it cannot be done there). Right button or X puts it away. Garuda's wings need no click. One power at a time.
- **Surya**: a ray and a burst of sunlight that light the dark, blind, clear a false wall and a foul spring, and go from mirror to mirror. No damage.
- **Indra**: a bolt where he points; it leaps between the wet, and one stroke into shallow water fells all who stand in it unseen.
- **Vayu**: a gale that clears smoke, turns a windmill, fills a sail and carries foes and arrows off. No more jump.
- **Agni**: a ball of fire that bursts and sets foes alight. Hold the click and the weapon burns.
- **The Ashvins**: the twin fights, foes and the boss go for him, X changes places, a star is always over whom you lead, and a ring round it shows his 20 seconds.
- **Varuna**: the same circle on land and water. Who is frozen stays where he stands. The boss is held by his feet.
- **Vishvakarma**: point, mouse wheel for the height (three heights), four stones, the oldest falls. A stone under his feet lifts him; point at your own stone to take it back.
- **The Ocean**: only by the sea. The tide draws back, then comes in over the beach.
- **Kubera** is gone from the playground.
- Places to try them: a dark cave, a pool with guards, smoke with a windmill and a gate, a boat, two plates with a gate, garlands out of reach, a band on the beach, and one boss (Mahaparshva).
- My choices: T goes to the place for the chosen power, Y to the boss, N day or night; the numbers for damage, reach and time.
- For levels: `spots` (mirrors, veil, spring, sunstone, smoke, mill, gate, boat, plates, door), the hour `dark`. Checks: `part=playground half=powers | spots | things | look | film`.


## 0.39.0, "Powers Playground", 27 December
- **A playground for the powers of the gods** (title screen, Powers playground). All ten powers at once, no waiting, and what lasts does not run out. 1 to 0 choose, X uses, Backspace starts everything afresh. Nine kinds of ground: meadow, forest, beach, sea inlet, gorge, stone hall, burnt ground, cave, city. Beaten enemies and used things come back after six seconds. The powers and their effects are as they were in Combo Test 8.
- My choices: Angada is healed when he is badly hurt; nothing done there is saved to the journey.
- For levels: `playground`, `courts` (stone floors or bare earth without plants), and `near` for the step `surge`.


## 0.38.0, "Combo Test 8", 26 December
The studio's list of 117 points, worked through. It contains everything below down to 0.37.0.

## Title cards that came too late, all levels (26 December, for the build after Combo Test 8)
- **A step's opening card goes when the step is over** (review point 117). In level 2 "The Oil Thief" came up while Angada was already leading Dadhimukha to the lamp, and came again through the whole fight on the road. Now it is dropped if it still waits, and fades if it is up.
- **A card that was interrupted does not come back while somebody is after him.**

## Level 13, The Lightless Cave: a roof of rock (26 December, for the next build)
- **No stars under the earth** (review point 37). In the prayer to the Ashvins a night sky stood over low hills. Now there is rock overhead, with stones hanging from it, and high walls all round. It shows only where the camera looks up or level (prayers, talks, scenes); from above it is never in the way, and nothing collides with it. The gods' golden light still comes down. Code: slice/vault.gd; "stars" in slice/weather/skies.json.

## The last review points, levels 5 and 19 (26 December, for the next build)
- **Level 5, Farewell to Vali** (point 33): two walks with sandalwood instead of three (four at first). At the first Sugriva asks to help and Angada answers; at the second Sugriva answers him. That answer was written before but never heard, because there was one log too few for it. A trodden path leads from the wood to the river, and no tree trunk stands before the camera on it any more. The line about four days on his shoulders is gone.
- **Level 19, Waiting for Hanuman** (point 63): measured again. Five fetching walks, about 240 metres, instead of ten and about 730 before nightfall (made in b62b41a).
- A carrying step can hold an answer: `each=[[who, words, who answers, words]]`.

## Level by level: old news (26 December, own branch, for the build after Combo Test 7)
- When the next step has begun, a waiting card that tells how the last one ended is dropped. In level 2 "Take it back to Dadhimukha" came while he already walked beside Angada. All levels (review point 117).

## For the build after Combo Test 7 (26 December)
- **The squirrel (level 27):** when the bear speaks, the picture shows the bear, turned to Rama. In a story file "to" beside a person's place says whom he turns to in a talk.
- Indrajit's grove (level 40): the smooth posts are banyans now, many strands grown together, with roots that became stems. Their boughs rise steeply, so they do not hide the fight from above.
- The cave of the prayer (level 13) has a roof of rock.
- **The houses of Kishkindha, Ayodhya and Lanka are built again.** They were flat colour with gold knobs, like toys. Now: limewashed walls worn by rain, a foot of red earth with a white rice-paste border, carved timber sills, doors and brackets, dressed stone pillars, tiled terraces with a railing all round, ribbed gold domes, and windows at the back too. In Lanka the same houses are black stone and gold.
- A card that tells how the last step ended no longer appears after the next step has begun.
- **The First Stone (level 26):** the bridge is a narrow road with waves on both sides, and it is broken off twice. Every stone of the first and of the second pier goes into the sea and makes the road one row longer. My choice: the stone stair of the second pier gives way to this.
- **Rain on paving (level 7):** a clear skin of water that mirrors the sky, no more black blotches.
## 26 December, evening: points of the review (for the next build)
- **The First Stone (level 26):** a stone set down in the sea plunges, comes up again and rocks on the waves before it lies still.
- **All prayers and great scenes:** nobody hunts, strikes or shoots while a scene plays. Strikes already begun are called off, and Angada has a moment to look round afterwards. Drops of life left by fallen foes are out of the picture until it is over.
- **Each prayer** now has one fixed place beside the lamp, with open ground before the camera, no ferns round it, and the whole of Angada in the picture. With Garuda, both he and Angada stay in view.
- **On the bridge and on Lanka's shore** no foam lies on dry land any more, neither on the paving nor on the sand far from the water. On a beach the waves still run up.

## Round 35, 26 December: friends give Angada room

The last round: Reddy ended the refining at 13:42.
- **Friends no longer crowd round Angada.** Each looks for a foe of his own, and stands where he hides neither Angada nor the foe.
- **Nobody stands with his legs in a carrying stone** any more, Angada included.
- **Rakshasas' weapons leave a dull red streak** in the air, so that a quick blow can be followed. Watched in motion; the club's streak, first only a scrap, now runs its whole way.

## Round 34, 26 December: the friends fight like warriors

Seen from close by, one friend after the other.
- **A fighting stance.** Between two blows Hanuman, Jambavan and Chapala stood like dolls with their arms hanging. Now their knees are bent, the weapon is up and they breathe. Angada does the same while somebody is at him, and lowers his weapon a moment after the fight.
- **Jambavan uses his staff.** He clawed and boxed as if his hands were empty. Now he sweeps, lifts, thrusts and strikes down with it.
- **Their blows can be seen.** Each leaves a streak (Hanuman's is orange), a flash where it lands, and dust where it meets the ground. Always a little less than Angada's own.
- **More room.** They step farther out of Angada's place in a fight.
- **The one you walk with** has a bar of strength at his feet as soon as he is hurt, instead of a small percentage in the goal.

## 0.37.0, "Combo Test 7", 26 December
- Everything below down to Combo Test 6: rounds 26 to 33 of the fights, new buildings and places, and the end titles.
- **The Gates of Lanka Open (level 32):** the healer's banyan stands clear of the great line, and what he needs is within reach.

## Round 33, 26 December, 13:05 (in Combo Test 7)
- What Angada defends (harvest lamp, banner, hearth, keystone) shows a bar at its foot. It flares when it is struck, and calls from the edge of the picture when he is too far away to see it.
- The bar over a hunted enemy loses a third with each blow that counts; before, it stayed full. "He is gone" disappears when the chase begins again, and the spy gets out of breath once the roofs are behind him.
- The hint "Jump" no longer shows while Angada flies. "Hunted" is no longer written over the sign of the god's gift.

## Round 32, 26 December, 12:45 (in Combo Test 7)
- The roof chase, second pass: the spy looks back at each roof's edge until Angada is near, the camera shows both, no guards stand along the way (the ambush comes after the chase), and no hint about hiding appears while Angada hunts. A blow makes the spy stumble, then he tears himself loose; before, a quick player could end the chase before the first roof.

## Round 31, 26 December, 12:25 (in Combo Test 7)
- **The green bird of level 23 flies.** Shuka fluttered at knee height and fell to three blows in three seconds. Now he hovers above Angada's reach, as in Valmiki, where the vanaras leap up to seize him: Angada has to leap at him, or wait for the moment when he swoops low. Each blow makes him tumble in a burst of green feathers, then he shoots up again. The goal says so: "Leap up and bring the green bird down".

## Round 30, 26 December, 12:15 (in Combo Test 7)
- **The chase after the spy (level 7) really goes over the roofs.** It was a run along a garden path. Now he springs onto a house, runs from roof to roof in the rain, down across the street, up over two more houses and back along the road. Angada can follow over the roofs or run below and cut him off. The camera leans towards the spy, and Angada's friends leave the catch to him. My choice: five houses, three blows to bring him down.
- Level 6: in Indra's prayer the camera no longer stands behind a slope of grass, and the shallow edge of the flood is mud, not pale marble.
- Level 1: a tree trunk could stand on a guard's path and hold him fast. No trunk is set on a guard's path now.

## Round 29, 26 December, 11:50 (in Combo Test 7)
- The Ocean's Hold looks like sea: the wave that lifts the enemies was so covered in foam that it read as a white dome; now deep blue-green water with foam only on the crest and the edge.
- Vayu's gust filmed again in a fight: it throws the whole group back, nothing changed.
- Angada can climb the three new temple towers. Their foot is too narrow to stand on, and he slid along it instead of taking hold; now he reaches over it.

## Round 28, 26 December, 11:35 (in Combo Test 7)
- The ground slam of a club bearer is announced by the same charcoal and embers as a boss's, as wide as the shock runs, instead of a neon pink hoop.
- When Angada is hit only the edges of the picture redden; before, the whole fight turned pink at every blow.
- A robot pressing buttons at random played 45 levels, 40 seconds each: no script error; one place left where Angada is wedged for a moment behind a statue (level 15).

## Round 27, 26 December, 11:10 (in Combo Test 7)
- Rakshasas no longer strike while Angada is in the middle of a finishing move or a takedown, when nothing can touch him: their blows passed through him like air. They prowl and strike the moment he is done. In a filmed camp fight four of them did not hurt him once in seven seconds; now their blows land.
- The unarmed ghoul has a second blow.
## Places and people, 26 December, 11:30 (in Combo Test 7)
- **Three temple towers of our own** instead of the red gate tower, the melted old gate and the bare block tower: a gate tower with a barrel roof and five pots, an old temple whose crown has fallen, a slim tower with an eight-sided dome. Carved granite in the southern way (pilasters, niches, rows of small shrines), can be climbed as before. They stand in 20 levels. The slim one, in black stone and gold, also replaces the pink palace tower in Lanka.
- **Ravana's court**: roofs of Lanka as far as one can see, no more crags behind the curtains. After his leap Angada no longer hangs in the air: he shakes the four off, comes down on the palace roof and stands there before the golden dome, as Valmiki tells it.
- **Battle lines** in the war of Lanka: no tree and no bush between the camera and the fighters; flames burn on charred beams.
- **The Lightless Cave** is dark now: bare rock, dripstone in 47 places, still pools, and the light he carries matters. Before, it was a blue field.
- **New huts** in every village: whitewashed mud walls with a red painted band, posts, layered straw. **New great temple of Lanka** in dark stone and gold. Five more scanned buildings that looked coarse are replaced by carved ones; Lanka's ruins are weathered stone, no longer bright orange.
- **Beaches:** goat's foot creeper with pink flowers, shells, ripples in the sand.
- **Rock walls** at the edge of the land look like rock in every level, no longer like a pleated curtain.
- **Waiting for Hanuman (level 19):** five fetching walks instead of eight.
- **Kishkindha is a city (Brother Against Brother):** paved streets, houses with porches, squares and a city wall among the rocks. Before, it was a meadow with four pillars.
- **Vali's last words:** Sugriva walks to his brother and kneels; Angada is seen from the side as he bends over his father; Rama's hand no longer rests on his hip.
- **The First Stone (level 26):** the bridge really ends in the sea. Each stone he lays makes it one row longer, while the host throws the stones beside his. Before, the bridge was finished already and his stones lay on top of it.
- **The quarry's shrine** grows with each stone: foot, walls, roof, tower. Before, four slabs lay on the ground.
- No clay pots on wild mountains and battlefields; nobody stands in ferns during a scene.

## Round 26, 26 December, 08:40 (in Combo Test 7)
- Two new blows for every boss who swings a weapon: a cut from below (Boss_Rise) and a long, narrow lunge (Boss_Lunge). When he repeats a swing, it opens with one of them. In the first third of nearly every boss fight he had only one or two blows to choose from up close.
- The spear bearer and the big club bearer knew one blow each, now three; the swordsman has a fourth. Nobody strikes the same blow twice running if he knows another.
- The flood, seen steeply from above, is brown first; the sky in it is only a thin glint.

## End titles, 26 December (in Combo Test 7)
- Level 31 ended with the single word "No", which read like a mistake: now "One Against Lanka". Level 13: "A Golden Light" instead of "Gold".

## 0.36.0, "Combo Test 6", 26 December
- **Levels 30 and 31, Lanka is a city**: streets and squares between dark houses with gold bands and lamps in their windows, fire baskets at the corners, stone underfoot everywhere. Before, there were grass, ferns and logs. The colours are my choice.
- **Level 32**: Angada fights under the wall of Lanka from the first step, past siege ladders, fires and broken carts.
- **Talks in all levels**: whoever speaks fills the picture and nobody stands before them. Angada turns to the one he answers and keeps his head up. Kites stay out of the picture and circle higher.
- **Level 22**: honeycombs hang in the trees; the glowing balls on the lawn are gone. **Level 19**: clear water rises in the spring when the last stone is gone.
- **Race gates** are strings of marigolds on bamboo poles.
- **Shuka** at the end is an old hermit in bark cloth (level 46), and so is the hermit of Mahendra (level 20). He stands among the young trees he has planted. Nala's three stones stand on one another.
- **Level 37**: thick ropes round Kumbhakarna's ankles; the companies that hold them are in the picture. **Level 40**: Indrajit's altars are black, with horns and coals.
- **Level 39**: the enemy comes from the field, not into the circle of mourners.
- Burnt ground is pale ash, not black. The sea is on the map. Temples are less red in the evening sun.

## Round 25, 26 December, 08:12 (in Combo Test 6)
- The monsoon flood (level 6) looks like brown water: threads of froth in the current, the clouds in it, a rim of scum on the bank. Puddles mirror the sky and shiver in the rain (all wet levels).
- Friends who wrestle with Angada (levels 22 and 46) run at him over a soft shadow; the embers on the ground are for foes only.
- "Angada falls" stands above him, so he is seen sinking to his knees; no other title stands beside it.
- Golden sparks and the sparks of a fire are gold and orange, not white flakes.
- What is offered at a god's stone is set down before it, not inside it (the bowl in level 3, the child in level 6).
- The walking robot holds a button for seconds, not pictures: at 60 pictures a second it let go too early and reported a fault that was none.

## Round 24, 26 December, 07:50 (in Combo Test 6)
- A robot that presses buttons without any plan played all 46 levels, 45 seconds each. What it found:
- **The alarm drum of the fishermen's camp and of the outer ring at Nikumbhila brought nobody**: their second wave was written down wrongly in the level files, and the game dropped it. Those rakshasas come now.
- A scout leapt through the steps of a shrine. Whoever leaps goes over what stands in the way now.

## Round 23, 26 December, 07:35 (in Combo Test 6)
- **Stops in play, all 46 levels**: a robot played every level and wrote down each thing the graphics card met for the first time in the middle of play. There were up to 11 a level (the flame of a lamp, iron on the ground, the marks on a giant, the smoke of the false friends, the tree in a boss's hand). They are prepared behind the loading page now.
- The tree and the stone a boss lifts look the same in his hand as in the air: they changed their look when he threw them.
- **Dust on scorched ground** is pale brown like the ground, not black.
- **Level 26**: the keystone stands nearer the end of the bridge, so the growing bridge is in the picture while Angada fights.
- The check of the heavy blow failed by chance when the plain blow was a lucky one. Mended in the check.

## Level by level, round 1: levels 1 and 2 (26 December, in Combo Test 6)
- **docs/DESIGN_RULES.md** (the living rulebook) and **docs/PACING.md** (one line for each of the 46 levels).
- **Before a camp the camera steps back and leans toward the guards**, until one of them notices Angada. On the road into the first camp 3 of 4 guards are in the picture now. All levels. My choice.
- **Archers and sorcerers no longer shoot from outside the picture**; they come into view first. All levels. My choice.
- **Level 1**: the first camp has four warriors, all of one kind (were three warriors and two scouts); no hidden pit at its mouth; the dart face and the log at the shrine are gone; the camp before the gate has three kinds of rakshasa instead of four. My choice.
- **Level 2**: a small rakshasa camp off the road, seen from it, round a stone with the name of Rama; stones, pots and logs to throw. My choice.
- `--slice-lush live=x,z`: a picture with the game running, and how many guards it shows.

## 0.35.0, "Combo Test 5", 26 December, morning
- **Level 6**: the child in Angada's arms is a child, sits in his arms, and is called one.
- **Level 35**: Nila stands there in his own red.
- **Level 36**: Kumbhakarna rises behind the wall of Lanka and comes nearer; the host runs, and turns. At the end he bends down to Angada.
- **Level 37**: three companies of vanaras take the ropes. They run with Angada to the giant's ground, and hold him by the ankles whenever he lies on his hand or is climbed. Kumbhakarna's brow lies on his face, his trousers have no holes.
- **Level 39**: the bier stands on the ground, the heads are free.
- **Level 45**: Ayodhya has a street: thirteen houses with balconies, marigold strings, citizens before their doors. A lamp before each door that Angada sees; with every lamp more windows shine. Rama sits on his throne.
- **Double jump** ("when i double jump the game just stops for .5 seconds"). Cause: at the very first double jump the hint "Jump. Press it again in the air" counts as learned, and the game wrote that to the disk in the same picture. On a slow disk, or with a virus scanner looking on, the picture waited. All files (settings, journey, list of slow moments) are now written by a helper beside the game. Checked with a disk made half a second slow: the picture stood 506 thousandths of a second at the second jump before, now 21 at the longest.
- **The same fault elsewhere:** the list of slow moments from Reddy's PC showed stops of 0.4 to 3.9 seconds where the graphics card met something new, such as the petals after the first freed camp. These are now prepared behind the loading page, the whole way through a level is looked at once there, and what was prepared is kept. Checked in level 1: nothing new is left to prepare in play.
- Loading takes a little longer for this. The loading page with the name of the level now stays until all is ready, instead of a dark screen.
- The sharpness of the picture no longer changes during play, only behind the loading page.
- Loading takes a little longer for this.
- **Level 26**: the bridge grows: while Angada guards the keystone, stone after stone flies over and settles at its far end.
- The rounds below are part of this build too.
### Real animals in the cages (26 December, for the build after Combo Test 5)
- Level 18, "Free the caged deer": a spotted deer stands in each cage, watches Angada and runs off when the cage breaks. Level 8: two mynas in each cage, they fly up. Before, two coloured balls lay in them.
- Cages are open above, stand as the ground slopes, stop Angada while they are whole, and lie broken afterwards.

### Every opening, and two walks that were too long (26 December, for the build after Combo Test 5)
- Level 12 says what an asura is: one of the giants who once made war on the gods.
- Level 5: three loads of sandalwood instead of four. Level 45: the second jar of sacred water stands on the way, not behind the houses.

### All 46 levels in pictures (26 December, for the build after Combo Test 5)
- Battle lines (levels 33, 35, 36, 41, 42): no tree and no hill stands on the way of the banner. In level 41 it hung inside a dead tree. The bare number is now "Ground won 42%".
- Level 45: two walks with the sacred water instead of three (each about 45 metres). Level 46: a race garland hung inside a lamp stand; level 36: frightened vanaras stood in one.
- Level 31 ends in the air above the roofs of Lanka. After the great leap he stood back in the hall beside Ravana for seven seconds.
- Texts: "Defeat the serpents near the nest" (there were no rocks), "Drive the rakshasas back to the wall", "Catch Shuka in the sky", "Drive in the mooring posts", "Bring the wounded soldier to safety".

### The thing and its word (levels 14 to 46)
- The dark pools of level 21 were golden pots, the threads of shadow and the lances were banners (Rama's own!), Maya's seals were clay jars, the golden leaves were plates, wedges and mooring posts lay flat on the ground. Each has its own shape now; pools freeze over, wedges and posts go deeper with every blow and stay.
- The sleeping vanaras lie asleep until he wakes them. Frightened people no longer vanish when he reaches them: they look at him, then run off. The young raiders are rakshasas.
- Texts: great stones are carried, the child is taken down the mountain, "Sampati" instead of "Sampati's rock". Level 19 asks for 3 logs and 2 jars (was 4 and 3).
- No lesson while his hands are full.
- The Foot of Angada (level 31) and the leap that follows it: the line that names the button was hidden with the rest of the signs, so nobody was told to hold it. It is shown now, also after every slip.
- Level 26: a sledge that fills with the stones; with the fourth stone a small temple stands again and its lamp burns.
- Beside a thing the step asks for, no clay pot or log offers itself to be lifted. No "0 left" before a fight begins.

## The walk in pictures, levels 1 to 13 (25 December, to be merged into the next build)
- Lessons ("Jump", "Throw it") no longer appear on the black picture after a level is won, and never tell him to throw what a step asks him to carry.
- The sign for a broken bridge leads to the foot of its steps, then up, then to the next part. It stood 8 metres in front of it.
- Thorns and dead trees burn under every blow while the weapon burns, and the button says so. Before, each heap waited 14 seconds for the gift.
- "The Ring of Rama": Mainda and Dvivida come for their bout when it is time, no longer in the middle of the race.
- An objective sign at the edge of the picture keeps clear of spoken words. "0 left" is gone. A child in the flood no longer asks for what is already done.
- Names in large letters are written properly: "The Asura of the Dead Forest", not "Of The".

## A newcomer walks the whole game (25 December, to be merged into the next build)
- All 46 levels played by a test player who knows nothing and only follows the signs (`part=first level=<id>`; without a window it writes down what the screen asks, in about a minute a level). What it stumbled over is mended:
  - Beside a cage, drum, post, banner or altar the button is named, and a blow turns to the thing even if the mouse points elsewhere. A thing far from the middle of its step counts at once (the trapped animals of Mahendra did not).
  - The sign no longer goes back to the start of a step before the last leaf, basket or honey pot is found.
  - What the step asks for comes before a log beside it, and things of a later step cannot be taken yet.
  - What he sets down before its place counts, also when it rolls a step short of it (the contest stones at home did not).
  - Riddles: the hint no longer hides the button; the rakshasas a wrong choice calls have signs.
  - Whoever is guarded calls when he is struck, and the sign turns to him.
  - After a fall the goal names the boss he has met. In a camp the nearest rakshasa has a sign when none is near.
  - The healer speaks before the signs lead to his plants; in the first level the sign leads to the captive scouts right after the promise to free them.

## 0.34.0, "Combo Test 4", 25 December, evening
- **Frame rate.** Measured without a graphics card, the thinking time per picture is about half of Combo Test 3 (opening level 8.9 to 4.7 ms, The Border 8.4 to 3.1 ms). Rakshasas and animals far away and out of the picture rest; walls are looked up by place; the signs are drawn anew every other picture.
- **No more jerks at an entrance.** Everybody and everything a level needs (people, bosses, weapons, masks, gifts, sounds) is prepared behind the loading page. In The Border the longest pause fell from 240 to 26 ms, at the first day of the war from 306 to 33 ms.
- **If the graphics card cannot keep up**, the land is drawn up to a fifth coarser until there is room again. Signs and words stay sharp.
- **slow_moments.txt** beside the game: every moment under 40 pictures a second, with place and cause. Nothing is sent by itself.
- **Garuda** is a model of his own: crowned, golden, red wings that beat and glide. He comes out of the sun, heals Rama and Lakshmana, and goes. The serpents are real serpents: on the brothers, round the captains, on the rocks and in the air.
- **The sea** rises, breaks and runs up the beach (slice/sea.gd). Turtles and dolphins.
- **Bosses**: ten masks for the Ten-Faced Guard, true shapes for Shuka, Narantaka's horse falls under him.
- **Coasts and dawns**: Mahendra's cliffs, rocks in the surf and the leap over them, a ravine, real hours before dawn and at sunrise, Sampati, a green parrot.
- **Words**: the opening says who Rama, Sita and the vanaras are; every order has its reason; the closing films tell their moment once.
- Mended: in The Border the healer did not speak to one who stood right at the sign.
- Mended: with an uprooted tree in his arms he could not lift anything, and nothing said why. Now he lets the tree fall and lifts it.

## Round 20, 25 December, 21:35
Frame rate (after "frame rate drops")
- **Nothing is prepared in the middle of a fight any more** (slice/warm.gd). A boss's body, enemies who come later, dust, sparks, marks on the ground, the gods' gifts and the sounds used to be fetched at the moment they first appeared, and the picture stood still. Now that happens while the level loads. Measured on Claude's machine without a graphics card: Narantaka's arrival 324 thousandths of a second, now 2; first day of the war 306, now 33; border level 219, now 16.
- **Crouching near a camp stuttered** about ten times a second, because the field of view of every guard was worked out in one go. Now only the one you see, a few rays at a time: 8.4 thousandths, now 0.8.

Bosses
- **Ten new masks for the Ten-Faced Guard**, stern and cut in flat planes, each after the power it stole: smoke, liar, dead wood, bull, fire, earth, mountain, serpent, iron, and Vali with closed eyes. The one he fights with comes forward on to his face; the beaten ones hang dark and cracked. At the end the last face breaks, the body is gone, and masks and ring fall to the ground: nobody was behind them (my choice).
- His fire lanes give a little more time and wider gaps (my choice).
- **Narantaka's horse** stays under him, and falls when he loses it. **Shuka** really wears the body of each shape he takes: the Shadow Seizer, Indrajit, Vali.
- The film after a last blow stands beside the fallen boss, not over him. No pillar stands before the camera in these pictures.
- The great banyan round Indrajit has real heads of leaves instead of dark balls, and they fold away before the camera.

The sea (levels 16 to 28)
- A sea that moves, with surf and wet sand; the Ocean opens it before Angada and closes it behind him; the Ocean's gift is a wave that rises and holds. Dolphins leap, turtles swim off. When the sea has closed, the words what to do come at once.

Smaller
- Falling stones throw a shadow that grows darker and sharper, with pebbles first, instead of a glowing disc. Fallen arrows stand in the earth for a while.
- Flames that somebody wears leave no tongues hanging in the air.
- The dust of a heavy blow is one cloud, not separate balls.
- When Angada falls, the words stand on a dark band, and the picture is dark while he is set back at the lamp.
- The sign of a god's gift no longer covers the last petals of strength.
- In the prayer scenes the whole figure of Angada is in the picture (not yet seen on film).

## Round 21, 25 December, 22:40
Frame rate (after "frame rate drops")
- **People outside the picture rest** until the camera comes near them. In the army's camp that halves the work (4.3 thousandths of a second a picture, now 2.1).
- **Stones, spears and arrows are copied, not built anew** at every shot: 6 to 8 thousandths, now under 3.

Mended
- With two pits open, falling into one dragged Angada across the whole map to the other. Found by the robot that presses buttons at random.
- Rakshasas who leap after Angada no longer land inside a wall.
- **No boss gives the same blow three times running.** If nothing else fits from where he stands, he changes his ground first. Diamond Tusk could strike the same spot six times.
- **Level 34**: the rakshasas come only after the talk with Rama, who has just risen from death. Before, they fought round him while he spoke.
- Ash and embers at a boss's end are half as big, and glow deep orange instead of cream.
- Wet ground no longer turns white like snow when the sun stands low in the rain (Vikata's end, level 15).

The sea (levels 16 to 28)
- **The bridge to Lanka (levels 26 to 28)** was a wide paved square from which one hardly saw the sea. Now it is a road of stones, narrow between the piers and wider where there is fighting, with rough blocks along both sides, surf breaking on them, and the sea left and right. In level 28 it ends on the red sand of Lanka.
- **Makara (level 28)** no longer stands on whole paving like a pillar. It breaks up through the bridge: slabs stand on end round its neck, and the sea boils in the hole.
- **Boats Without Lamps (level 20)**: the boats lay on dry sand. Now they ride at anchor and rock with the waves. Varuna's water breaks the sea into plates of ice round them, and they lie fast in it. One can stand on the ice and in the boats.

Smaller
- In the prayer scenes the whole of Angada is seen in all three pictures, and no wall stands before the camera (filmed at Indra's stone).
- Ash, splinters and leaves never grow huge before the camera; the ash at a boss's end is small flakes.
- Vikata's smoke parts round Angada as he moves, so he is never lost in it. The burning wall of a boss's ground is clear on the side where the camera stands.
- Leaves close to the camera fold away, so a crown no longer covers half the picture. Thick branches stay.
- Companions keep two steps away from Angada, also in a fight.

## Round 19, 25 December, 16:40
- **The Sun's gift shows where it goes**: a warm fan of light runs out over the ground from Angada's feet, so you see how far it reaches (seen on film).
- **With something in his arms he no longer climbs by himself.** Brushing a tree or a steep bank with a log used to make him climb it and drop the log. If you jump at the tree he still climbs, and drops it.
- Looked at again: the fight at the cliff in water. Angada stood on a boulder at the water's edge and his blows still landed on the rakshasa below, so nothing was changed.

## Words, menus and signs (25 December)
- Read as a newcomer, all levels: the opening says who Rama, Sita and the vanaras are, and 32 steps that gave an order without a reason now have one line of why.
- With many blessings the row of petals no longer runs into the power button, and the action prompt stands clear of it.
- Riddles ("find the real one"): the false servant is the one who will not look at you, as the words say (before, it was the other way round). After a while, or a wrong choice, a hint says what to look for.
- Closing films tell their moment first and once. "Rama and the Ocean" ends when the shore is empty, and only the film shows the Ocean rising; its last dune now stands over the open sea. Talks, cards and end pages that repeated or gave away a film are gone in nine more levels (the ring, the leap, the jewel, Kumbhakarna, Indrajit, Ravana and others).
- A long goal stands in two rows, clear of the card in the middle.
- Every level has a new name, and the player counts them 1 to 46 with no gaps. The number comes from the order of play (SliceCampaign.count); "number" in a level file is only its place in the plan.
- The page "Levels" is new (slice/ui/level_page.gd): chapters, levels, what each is about, what is done, and one button: Play, Continue or Play again.
- The sign of an objective floats over the top of the person, thing or building it means (slice/tops.gd), and moves with it. Of many alike out of the picture only the nearest has an arrow.
- Titles of steps are small cards at the top of the picture, one after the other. Only levels and their bosses have the large title.
- Goals, step titles, hints, menus and blessings are rewritten in plain English.
- One thing at a time at the top of the picture (hud.gd, top_free): first what somebody says, then a title, then a notice. The goals at the right wait for a large title. A card that waited more than 12 seconds is dropped.
- After the review of Combo Test 3: speech stands at the very top, so that three lines end above the goals; in the great moments the words stand whole on the black bar, which is a little taller; in a chase the distance is told once, and the name of a speaker out of sight keeps clear of the map.
- A warning or an answer to a button ("Jump the log!", "Not enough Bhakti") never waits: whoever speaks goes on after it.
- A step has a card only when it has words of its own to tell; its goal stands at the right.
- A hint goes once it has been followed, and after 10 seconds in any case.
- The gods sign their own words when they give a gift (they were signed "Angada").
- After Vali's death, the farewell to him and Laghu's fall the last page holds only words, no count ("quiet" in the level's ending).
- A level without enemies gives no hints for hiding, and the levels of mourning show no signs of reward for a deed (the deed still counts). The funeral gives no lessons either.
- Sparing is taught in plain words instead of "This is not the way of Rama". "Speak with the elder of the hills" has its "the".
- Seen as a newcomer: in a net one sign says what to press and no other hint stands beside it; the hint for sparing comes only close to the one who gave up; goals name people shortly ("Speak with Nala").
- Mended in the story: on the first day Nala has built fourteen yojanas, as Valmiki says (his words said one); Rama no longer calls a bear Nila; the hermit of Mahendra is called a hermit.
- The button "Next: ..." shows the whole name of the next level.
- Fixed: two marks of the last race lay in the river; a fallen rakshasa could spoil the check for a fight nearby.

## Round 18, 25 December, 16:05
What the studio review and my own films showed. Each line below was seen on film unless it says otherwise.
- **A struck boss keeps his own colours.** Only his edges flash. Before, his whole body turned to pale glass, and with quick blows he stayed so.
- **What guards see** is one soft field with a thin edge that fills as he notices you, and only for the guard who matters. Four guards no longer cover the screen with red and yellow stripes. A guard on the hunt paints no slab of red any more.
- **Vikata** has an entrance of his own: twice out of the smoke in a new place, then the axe into the ground and a roar. His smoke rolls like a sea; it was a flat whirl. The camera follows Angada while Vikata hides in it.
- **The great rakshasas stand like fighters.** They waited with a hand on the hip. Now the heavy ones are bent forward with the club on the ground, the lords square with the blade held low.
- **When a god gives a gift** there is a short scene, in all twelve places: Angada kneels and prays, light falls on him, the god answers, and the light comes into his hands. Any key goes on. In eleven places the god's own words were being spoken by Angada; that is mended.
- **Fights under great trees**: the crown opens and the camera comes down under the boughs.
- **Damage numbers** are small, quick and one size.
- **Fire and embers**: torn flakes and real tongues of flame. The red ball left by the slain is a small flame of life that flies to Angada when he is hurt.
- **The Sun's gift** is a warm light that runs along the ground. The rakshasa it hits keeps his colours (he turned white), and the sun sign is a soft glow.
- **Hollow ice, crystals and stone blocks** are solid. They were built inside out and seemed to hover.

Still wrong, and known:
- Kumbhakarna: seen from very near while climbing, thin gaps show between the facets of his trousers. (The robot player climbed and beat him in all seven fights on this version.)
- Not checked: speed on a real graphics card, and a person playing it.

## Round 17, 25 December, 13:45
The rough half of the night's list, each watched on film from the player's own camera.
- **Dust and smoke are back.** Since round 9 every puff in the game was invisible, by a mistake of mine: running, landing, slams, boss smoke. They are soft clouds now. A slam sends a skirt of dust and clods outward; the grey hoop on the ground is gone.
- **Weapon trails** are thin, soft and curved, and fade at the tail; hardly there for the sling. A kick's trail now follows the foot that kicks (it followed the other one).
- **Hanging by the tail**: the picture shows all of him, the bough and the guard below. The view turns if a trunk is in the way, and the keys turn with it.
- **Swimming**: his body under water keeps its colours (it was a white ghost), and the water round him stays as dark as it is deep.
- **Nobody stands on an enemy's head**: he slides off beside him.
- **A blow finds the enemy beside him** when he points at nobody, unless he is walking away.
- **Two more Ayurvedic medicines** (my choice): the lotus cooler ends poison and brings back Bhakti, made from lotus petals; mango-bark paste makes blows hurt a third less for 25 seconds. Lotus in ponds and rivers can be gathered.
- The view reaches him faster when he climbs Kumbhakarna.
- The bare white pillars in ruins are carved ones now.

## Round 16, 25 December, 12:15
Reddy's three notes from playing v0.32.0.
- **The "fisheye lens" under Angada is gone.** Two things made it. Every plant within 1.7 m was pressed flat, away from him, so a disc slid along with him; and near guards every footstep sent a glassy ring over the ground. Now a plant bends only when a body touches it, all of it at once, its own way, and swings back. Rakshasas stir the plants too. The rings on ponds no longer follow him either; only his steps make them.
- **He crouches only when you press crouch.** Nothing makes him do it any more, not walking into leaves, a fall, or a silent takedown. After a fall nobody notices him until he stirs.
- **Hiding places have a purpose.** At every place with guards they form a way in: it begins beside the path, goes a dash at a time along trees, rocks and walls, and ends behind each guard. They grow as natural clumps with red flowers on one side; red flowers grow nowhere else. Wild plants near paths stay low.

## Round 15, 25 December, 11:40
**Every boss has a ground of his own.** All of them stood on the same grey earth, between the same four pillars, behind the same grey smoke. Now (my choice, each from the story):
- The asura: the forest that a sage cursed. Dead trees, roots in the earth, green smoke. You climb the broken trunks.
- The Golden Guardian: Maya's hall. A golden lotus on the floor, golden pillars.
- The Shadow Seizer: wet sand with foam, rocks cut by the sea.
- Indrajit on the first day: blue storm smoke, his black standards, spears and arrows left behind.
- Vajradamshtra, he of the diamond teeth: white crystals break out of the earth.
- Indrajit at Nikumbhila: old banyans, and the plan of his fire altar on the ground.
- Narantaka and Kumbhakarna: dust, spears, fallen shields. Mahaparshva and the last battle: black pillars with the red banners of Lanka.
- Shuka: violet smoke, as the curse is on him.
- Vikata keeps his ruins and his smoke.
**The camera keeps his head below his bar of health** and Angada's feet in the picture.
**A new test for physics.** A monkey at the buttons runs, jumps, climbs, throws and strikes without a plan in all 48 levels, and the test looks after every frame whether something is where nothing can be. It found, and these are mended:
- Climbing or jumping into a ceiling threw Angada up to 5 m aside. Now he swings round the edge of a roof, or his head stops him.
- Leaping from a trunk onto a bough moved him 1.4 m at once.
- Letting go of a swing deep in a thick trunk threw him aside.
- A pot or stone let go in the air stayed hanging there. Now it falls.
- Scouts leapt through the top of a hill.
- After a kill during a tail hang he could no longer choose an enemy to look at.

## Round 14, 25 December, 06:10
- When a pillar, a trunk or a wall stands before Angada, his shape glows through it in gold. The new blocky Angada had lost this. In talks and scenes the glow stays off.
- Joined with the other thread's newest work: a boss never runs out of moves when you stand close, and children, chicks and lamps are carried in his arms.

## Round 13, 25 December, 06:00
**An ordinary camp fight, filmed through your camera.**
- Tall ferns bend down and aside round Angada while he stands and fights. When he crouches they rise again and hide him.
- Leaves above open wider while an enemy is close, so both fighters are seen.
- The ring under a heavy blow has the colour of dust. It was nearly black.

## Round 12, 25 December, 05:45
**A boss stands like a rock.** Angada could push any boss across the field just by running at him, and so spoil his blow. Now he runs into him as into a wall. A brute gives way a little, a scout easily.
- While a scene is played nobody else calls out, walks in or leaves.
- "New power" and "New leaf of lore" signs wait until a scene is over.
- Small faults mended: a talk that breaks off, opening another level from the menu.
- Every level was walked by the test player from its beginning to its end.

## Round 11, 25 December, 05:20
**Two farewells at the end of the war.**
- Laghu lies on the earth where he fell. He floated a hand's breadth above it. The same is now true of everyone who lies in a scene.
- When Rama thanks Angada you see both their faces. Rama's bow and arm stood in front of them.
- The work of the other thread on characters, crowds and scenes is joined with this one.

## Round 10, 25 December, 05:00
**The moment a boss grows angry** was filmed for four of them. The ground jumps under his feet and sparks rise round him. Before, dark lumps flew before his face.
- When a boss stands far from Angada the camera steps back and looks up a little, so his head is never behind his own bar of health.
- Kumbhakarna's edges no longer stay lit while Angada climbs him: light along the edges means a blow is coming, and nothing else.

## Round 9, 25 December, 04:55
**Boss fights, seen through the player's own camera.** Five fights were filmed the way you see them, and corrected.
- The camera stands lower and closer before a boss, so he looks as tall as he is. My choice: 42 degrees instead of 49.
- When a boss stands between Angada and the camera, the picture goes with him. He could fall off the lower edge.
- No tree crown hangs over the fight any more: leaves in front of a boss's ground fold away whole.
- A struck enemy lights up along his edges and keeps his shape. Before, all of him turned pale for a moment.
- The ground breaks in sharp cracks. The old ones looked like spiders.
- Vikata's smoke is warmer and torn into wisps.

**Lighter to draw.** Every rakshasa was drawn twice, all the time, only to be able to flash when struck. Now only while he is struck. This helps most in full camps.

## Round 8, 25 December, 04:45
**Those who are not slain have an ending too.** Until now they simply were not there any more.
- *Indrajit* (first day of battle) stands and laughs at Angada, and is gone in smoke: "Now fight what no eye has ever seen."
- *The Makara*: the last chain is off, its great head comes down to Angada and looks at him, and it sinks back into the sea.
- *Shuka* kneels before Angada and begs for the blow.
- *Kumbhakarna* speaks his last words on his knees, and the scene of his fall follows at once, without a pause.

**Mended**
- One who is spared or slips away no longer bleeds or burns.
- Only Vikata and Indrajit leave smoke. The Seizer, the golden guardian and others left it too.

## Round 7, 25 December, 04:35
**The end of a boss is a moment of its own.** When Angada finishes him, the picture goes low beside the two of them, slows at the blow, watches him fall, and then looks up past the fallen one to Angada. A few seconds; any button ends it. Before, all of it was seen from far above. My choice: the last words of a boss now stand below the picture, not over him.
- The slain burn to flakes and embers that rise with the heat, no longer to dark balls.
- Vikata's smoke is a cloud of many small wisps.

**Mended**
- Climbing Kumbhakarna: his long front cloth swings out of the way, and the climb keeps to the outside of his legs, so Angada is always seen.
- The gift of the Ashvins: the twin is a golden Angada who steps out to the side and strikes the same blow. Before, a pale double stood inside Angada.
- A robot walked every one of the 47 levels to its end in the polygon look.

## Round 6, 25 December, 04:00
**Seven great moments of the story are now played by the people themselves**, in the manner of Ravana's court, close to Valmiki. Each closes its level, and any button skips it.
- *The Four Directions*: Rama gives Hanuman the ring (Kishkindha Kanda 44).
- *Mahendra*: Hanuman grows, the mountain groans, and he leaps (Sundara Kanda 1).
- *The Honey Grove*: "Seen is Sita", and the jewel of her hair, a pearl in a small gold lotus (Sundara Kanda 64 to 66).
- *The Anger at the Ocean*: three nights, one arrow, and the Ocean comes with folded hands (Yuddha Kanda 21 and 22).
- *Kumbhakarna*: he falls like a mountain, nobody cheers, and Vibhishana kneels at his brother's shoulder (Yuddha Kanda 67).
- *Nikumbhila*: Lakshmana lays Rama's truth on the string (Yuddha Kanda 90).
- *Narantaka*: the night of Brahma's weapon, and Hanuman brings the whole mountain with all its trees (Yuddha Kanda 74).

My choice: some lines are ours, not Valmiki's, to join the verses: Vibhishana's "He carried me on that shoulder", Lakshmana's "You held him for one breath".

**Mended**
- The bows of Rama, Lakshmana and Indrajit were half invisible in the polygon look: only the grip and the gold rings showed. They have whole bows now, and the string goes back with the fingers.
- Bows of the polygon look (the rakshasa archers' too) were held turned sideways. They bend towards the archer now.
- Those who fall or rise do it with the whole body, no longer stiff as a board, and a sash lies on the legs of one who lies down.
- The spoken words stand below the picture and never over a face.

## Round 5, 25 December, 03:45
**Medicine you can see.** Sushena, the healer of the vanaras (Valmiki, Yuddha Kanda), kneels at a grinding stone in three levels: Rishyamukha Border, the first day of battle and the test level. He names the herbs, the marker leads to the neem tree and the banana plant, Angada kneels and grinds the salve, and lays it on the wounded, who stand up again.

**Simpler menus.** The first page has Play (or Continue), Levels, Settings, More and Quit. Beside each line stands in plain words what it is for. The pause page shows what you were doing. Every level is one line.

**Every boss has an entrance of his own.** Vikarala walks in with his club and breaks the ground. The asura climbs out of the earth. The golden guardian wakes from stone. Indrajit comes down from the sky, and later laughs unseen from three sides. Kumbhakarna's foot fills the picture before he does. Narantaka rides in. The Makara rises from the sea. Any button skips it.

**Mended**
- The Makara had no neck in the polygon look, and a man with an axe stood inside it. Both gone.
- Vikarala could get stuck on a slope at the edge of his ring. The ring is level now, and nobody is held by a steep bank any more.
- The small lesson leaf no longer lies over somebody's words.

## The people and the polygon look (combo build)

### 25 December 2026, 16:40, version 0.33.0 (Combo Test 3)
- **The broken pose from your picture is gone.** The jump had been taken from a ninja's leap with a body bent double. He has a leap of his own now. Afterwards every movement was filmed with the mace while he guides the pilgrim, talks and fights.
- **The yellow streak that stayed on the ground** is gone. The trails of a blow are thin, clear and fade at once.
- **The people in a talk are not covered** by the band with the words, by leaves or by the edge of the picture.
- **Seven scanned ruins looked melted.** They are replaced by our own carved granite: walls, pillars, steps, the round ruin and the shrine with the great lamp and twelve little lamps that light with it.
- **Cliffs are split granite** and whole. For some hours today they had holes and splinters; that never reached you, but every cliff was made anew.
- **Angada is found at a glance**: a warm light of his own and an edge of light. The common rakshasas are duller than he is.
- **Tara's Grief**: Vali lies on the pyre in white cloth and flowers. There is a pond, and the four lamps drift out on it.
- Pits have walls of earth. Burnt trees look like trees with stumps. The bark of the mango trees is brown.
- The dholes and one of the fallen no longer lie or stand in the picture while somebody speaks.
- Two walls and two pillars in the first level could not be climbed. Now they can.
- For later artists: a character is one model file and one small card. Put a new model in the folder and it is fitted to the game's movements by itself. See docs/CHARACTERS.md.
- What the fights got today is under "Round 15" to "Round 18"; names, menus and signs are under "Words, menus and signs".

### 25 December 2026, 05:45
- Clearer light in the polygon look: less haze by day and night, and a boss fight is no longer lost in fog. My choice.
- When somebody speaks from more than 6 metres away the picture goes to him, so you see who is speaking.
- Cards such as "Uprooted tree" and small notes no longer lie over a played scene or over a boss's last words. They wait until it is over.
- In "Rama's Anger" the question to Nala is asked by Angada, no longer by Nala himself.
- "Test level" is gone from the first page of the whole-journey build: Play, Levels, Settings, More, Quit.
- Children, eagle chicks, sea turtles, lamps, water and honey are carried in Angada's arms and set down. Before, he held them over his head and could throw them like a stone. The child in the flood was a sack; now it is a small vanara wrapped in a blanket. The chicks have a real nest.
- Whoever speaks while you gather or carry is named properly ("Little vanara", not "child").
- **Narantaka and Indrajit could stop fighting.** When Angada stood close to them they ran out of moves they were allowed to use, and stood there until he walked off. Now a boss always has an answer, or gives ground. The test player checks it in every boss fight.
- In the honey feast Nila said words that belong to Dadhimukha. He has his own now, my choice: "Now a son of Fire, my prince!"
- Maya's golden weights are golden. They were blocks of grey stone.
- In the dark cave the flame Angada carries lights the ground round him, and the light shrinks as the flame dies. It gave almost none.
- Kumbhakarna's fall: his long front cloth lies down on his legs. It could stand stiffly in the air. The same holds for everyone who lies on his back.
- A new guide comes with the build, with what to look at first.

### 25 December 2026, 05:05
- Vali's last words (level 8) are a played scene now: Vali on the ground, Tara at his head, Angada holding his hand, Rama's answer, the golden garland, the four counsels. Until now they were captions under the play camera, seen from far above.
- The same for three more moments of chapter 1: Angada sees his uncle Sugriva across the rocks; Rama calls Angada by his name and lays a hand on his shoulder; Shuka the spy, who leaves as a green bird.
- Laghu's fall (level 87) is played by the people themselves instead of a painted picture (My choice; the words are the old ones and a few new).
- Crowds: ten new bodies, people of Ayodhya and more vanaras. Before, most of a crowd wore the bodies of Lakshmana, Sita, Chapala or Jambavan; at Vali's death Rama himself looked like Lakshmana.
- Sampati, Lakshmana and Vibhishana no longer stand there twice when they come along with Angada. The vulture king is seen when he speaks, and does not leap into a tree with his burnt wings.
- Rakshasas stand still while a scene is played; before, they could strike Angada in the middle of it.
- Long lines in a talk no longer run over the edge of the paper.
- Coronation: Rama's head is in the picture while he gives the armlets.

### 25 December 2026, 04:15
- Clearer light in the combo look: less amber and less haze in the evening and in the golden cave, so that people and rakshasas keep their own colours (My choice).
- Ravana's court: the camera stands beside the king, no longer behind his back, and the gold face above the throne is gone (it sat like an eleventh head).
- Vikata as smoke is dark smoke with embers at its edge; he looked like white plaster.
- To pray, Angada lays his weapon on the ground beside him. The light of the god is a thin shaft and no longer fills the picture with white.
- Rings on the water are soft swells.
- No skin shows any more between the cloths of those who bend low, Kumbhakarna above all.
- The Makara rises without a stop of half a second.
- A robot walked through all 45 levels in the combo look: every step can be done.

### 25 December 2026, 03:45
- All twelve bosses filmed move by move in the new look, and what looked wrong was mended:
  - Narantaka sat in the air above his horse; now he sits in the saddle through every blow.
  - Vajradamshtra's diamond skin was big loose bars; now it is cut crystals growing from shoulders, back, forearms and shins (My choice).
  - A boss who tears up a stone or a tree carries it on his hand; it used to swallow his whole body.
  - Smoke and dust are soft again; they looked like black rocks hanging in the air.
  - Hema's guardian is old gold with dark teal cloth, so that he stands out in the golden cave (My choice).
  - The game says "she" of Chhayagrahi.
- The two guards, Prahasta and the champions who pull at Angada's foot, and the ranks in the battles, wear the new bodies; they still had the old ones.
- Two causes of stutter are gone: a new kind of character took 0.2 to 0.5 seconds to appear the first time (now 0.005), and a battle line 0.4 seconds.

### 25 December 2026, 03:15
- To pray, Angada sits on the ground with crossed legs, back straight, his hands open on his knees and his weapon put away. This is how he prays at the altars of the gods, under the peepal and at the name stones.
- The home and loading screens show Rama, Sita, Lakshmana, Hanuman, Angada, Jambavan and Sugriva, all from our own figures in our own land. To swap the picture, replace `slice/ui/art/home.jpg` (16:9, left third quiet). A `loading.jpg` beside it gives the loading screen its own.
- Every line of the story's 76 talks can now be photographed by itself to check it.
- Cheap cloth: skirts and tails of everyone hang on springs. The legs push them, a run streams them back, a turn swings them. It costs 0.008 milliseconds for each figure, measured, and nothing for those out of sight.

### 25 December 2026, 02:45
- The combo look now plays the whole journey from the first level, not one test level.
- The last fight, the coronation and the homecoming were filmed shot by shot and corrected: nobody's head is cut off, Rama and Angada no longer stand inside each other, lamps and the arrow of Brahma shine softly instead of as flat discs.
- Rama has a body of his own as crowned king. Matali, Indra's driver, has one too. The children at the river are children, not small men.
- The skull on Ravana's banner is weathered bone (it looked comic).

### 25 December 2026, 00:45
- Vanaras: shorter chins. A muzzle that is half a ball and ends just past the nose. Beards are thick locks of hair, clearly not a chin. Brows stand out about 40% less.
- Crowns are fitted to each measured head (Vibhishana, Ravana, the generals), and earrings hang from the ears.
- Every hand has its own finger joints. A fist closes round what it holds, and an empty hand moves with the animation.
- Eleven more people have bodies of their own: Mainda, Dvivida, Gandhamadana, the honey keeper, Svayamprabha, Indra, the Ocean, a mother, a child, a pilgrim and an elder.
- Kumbhakarna is 11 m, the largest enemy in the game.
- Everyone in the story has a true height in metres.
- My choice: young vanaras (soldiers, scouts, messengers, children) have no beards, so that Angada and the elders stand out.

## 25 December 2026, the night build

### Round 4 (01:07): things have weight
- Slain rakshasas fall by their own weight: they fold over steps, slide off edges and lie the way the ground lies, before they burn to ash.
- Pots, stones, logs, fire pots and boulders lie about in every level. Run into a pot and it rolls off and breaks on the next one. A blow, a boss's slam or Vayu's wind sends them flying. A boulder makes you walk round it.
- Arrows and spears stay where they land and quiver. A blow against stone strikes sparks, against wood it strikes chips.

### Round 3 (00:54): the gifts teach themselves
- **Vayu.** Right after the prayer an old granite bridge stands in the way, its slabs fallen. Leaves stream across the gap. Two jumps fall short; two jumps and the wind carry him over. In The Valley Trial the bridge has two gaps, and Vikata's men stand near the far edge, so that the wind can throw them off.
- **The Ocean.** In The Squirrel the sea stands across the way like a wall and opens where Angada holds up his hand. Then waves come running, and he parts them. After that comes the fight with foes held up in the water.
- Rakshasas who are thrown off a height are hurt by the fall.
- The button of the gift shows the sign of its god.
- My choice: falling off the bridge costs nothing, the standing sea only turns him back, a wave takes one small bite of health.

### Round 2 (00:37): the gifts have shapes of their own
- Each god's power looks like what it does: wind that rolls out, a pillar of sea that holds foes up, jagged lightning, ice that grows out of the ground. The god's sign appears over Angada.
- Bosses tear up the tree or the stone they are going to throw, and hold it in the hand first.

### Round 1 (evening of the 24th)
- Thirteen new heavy moves for all bosses, with planted feet, a streak behind the weapon, and blows that throw Angada off his feet.
- Nineteen new attack moves for Angada's weapons.
- Kumbhakarna is 11 m tall, and he can be climbed from every side.
- New tail hang. Xbox controller. Tall fern round every camp, and a clear look when Angada is hidden.
- Dust, torn grass, footprints, splashes and rings on water; he swims where it is deep.

## Great fires far away (30 December, after Reddy: "epic fires but in the distance", Gondor's beacons)
- New extra `far_fires` (slice/extras/far_fires.gd): fires on far hill tops and drawn ridges that flare up one after the other, tall smoke lit from below, glow in the haze, embers round the hero, one weak warm light from their side. Flat pictures only. How: docs/MAKING-LEVELS.md, "Great fires far away".
- Fire in the Sacred Grove (new version, now named in slice/chapters.gd as two parts): opens at first light; a new slow picture from high over the boy's tree shows ten hills catching fire; the sun rises when the scene ends; the fires die two or three at a time after the road, the rows, the camp, the gate and Vikata. The two scorched patches on the road are smaller.
- slice/music.json: the new files play what the old one played.
