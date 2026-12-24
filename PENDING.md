# What's still to do (as of 18 Dec 2026)

A plain list of everything not done yet in Vanara. Ticked items are done.

## First build (v0.1.0)
- [x] Engine picked: Godot 4.8. Desktop (Windows) build.
- [x] Core moves: 360° movement, jump, double jump, gada combo, roll, ground slam, mud slide, river auto-leap, vine climb, tail swing, hide in trees and pounce, pick up and throw stones.
- [x] Trees that give fruit, medicine and wood (14 species); workbench crafting; Bhakti levels; 11 powers.
- [x] 20+ enemy types and 14 bosses, each boss with its own attack pattern and colour style.
- [x] Traps: spike pits, snares, rolling logs, poison darts, fire lines, illusion floors.
- [x] All 100 levels as files, with story steps, lore cards and sources. Level 15 hand-built from the browser prototype.
- [x] 12 illustrated cutscenes with narration.
- [x] Level editor in the game: paint ground, place things, story steps, undo, save with history, playtest, level check.
- [x] Characters and art replaceable via data files and drop-in PNGs.
- [ ] Reddy play-tests v0.1.0 and sends feedback.
- [ ] Put the v0.1.0 game on the GitHub Releases page (Reddy uploads; the robot can't).

## Levels to polish (drafts made by tools/gen_levels.py)
- [ ] Every level except 15 is a first draft from a template. Each needs a hand pass in the editor to match its story beat (special set pieces like the stand-firm mini-game in level 65, the sound-only level 29, the Pushpaka flight in level 96 are simple versions for now).
- [ ] Bosses: Kumbhakarna (climb his body), Makara whirlpools on the bridge, Indrajit's clouds need their full special mechanics.
- [ ] Tail grab, Kama-rupa grow, teak shield blocking, bait fruit and your own traps (vine snare, boulder drop) are listed in the design doc but not fully playable yet.

## Art and sound
- [ ] Real character art (hand-drawn, scanned) to replace the stick figures: drop PNGs into art/.
- [ ] Each boss's full traditional art style (today: its colours and line style only).
- [ ] Music: flute, mridangam, veena. Today only simple made-up sound effects.

## Later
- [ ] Steam release, controller testing, console versions (through Godot console partners).

## v0.2.0 (18 Dec playtest fixes)
- Done: main menu, chapter select, options (master/music/effects volume, full screen, screen shake), background music (placeholder, `tools/make_music.py`), no more shaking lines, solid 3D characters (`scripts/art/figure3d.gd`, drop-in `art/models/char_<id>.glb`), weapon bar and switching, sling and bamboo bow, teak shield blocks arrows, levels rebuilt room by room (`tools/gen_levels.py`, `build2`).
- Still rough: 3D models are built from simple shapes (good for swapping in artist models later); levels other than 15 are generated drafts to polish in the editor.

## v0.6.0 (22 Dec wildlife trial)
- Done: dholes (red wild dogs) and brahminy kites in the jungle (`slice/wildlife.gd`), from the free Mesh2Motion library. Rebuild the models with `tools/build_wildlife.mjs`; add or move animals in the `WILDLIFE` list in `slice/level.gd`.
- [ ] Reddy decides if the look and behaviour are right before more animals are added.
- Fixed: leaves lost their cut-outs in v0.5.1 (dark cards behind every leaf); `tools/restore_leaf_alpha.mjs`.
- [ ] Animal sounds (kite cry, dhole whistle).

## v0.8.0 (23 Dec, free movement: step 1 of the five-step build order)
- [x] Real upward jump, double jump, separate dodge; climb any tree, cliff or ruin, no stamina limit.
- [x] No invisible walls: river and mountains are the edges. Open rakshasa camps; only Vikata's smoke ring confines.
- [x] Reddy's playtest: movement feels right, but he sank into trees and trees dissolved round him.

## v0.8.1 (23 Dec, clean contact with trees)
- [x] Solid shape of every tree measured from its drawn bark; head, body, hands and feet rest on it.
- [x] Trunks always solid; leaves before the camera fold aside whole; an outline shows Angada behind wood or stone.
- [x] Rocks, stumps and roots on the ground are solid (done in v0.9.0).

## v0.7.0 (22 Dec, Angada's new look)
- Done: Angada is Reddy's Meshy model, rigged by `tools/rig_angada.py` (slow: about 5 minutes), with fur, tail and cloth in `slice/angada_look.gd` and the two `slice/angada_*.gdshader` files. Closer, lower camera.
- An artist will remake him later. Known limits of the stand-in: one fused mesh (the dhoti stretches at full stride), no back armour.

## v0.9.1 (23 Dec, trunks that hold)
- [x] Banyan, old banyan, peepal and mango: the wood is cast anew as one closed
      skin (simplifying had torn it into shards), limbs run through its heart,
      and hanging roots and side branches fold aside in front of Angada.

## v0.9.0 (23 Dec, the lush jungle of Kishkindha)
- Done: living grass (`slice/meadow.gd`), 24 models chosen by Reddy: trees by region (`_tree_for` in `slice/level.gd`), temple pieces (`PLACES` in `slice/buildings.gd`), animals (`WILDLIFE` in `slice/level.gd`, movement in `slice/animal.gdshader`).
- To add a model: put it in its own folder as `src.glb`, add a line to `SPECS` in `tools/prepare_plants.py`, `prepare_props.py` or `prepare_animals.py`, and run it.
- Angada's shadow uses a light copy of his body (`tools/make_shadow_body.py`): run it again when his model changes.
- [ ] Elephants stand and feed; they do not walk yet. Monkeys stay on the ground.
- [ ] Animal sounds. Teak, sal, neem, ashoka and the other trees on the design doc's list.
- [ ] The mood switch when rakshasas are near.

## v0.10.0 (23 Dec, richer combat)
- Done: gada, spear, sling and torn-up young palms, each with its own light, heavy, charged and running blows (`slice/moveset.gd`, one line per blow: tune feel there); weapon models and hands (`slice/arsenal.gd`); enemies stagger, fly, fall, get pinned and stand dazed (`slice/demon.gd`); finishers; last-moment dodge.
- Done: hang by the tail, swing, silent takedown (`hang` in `slice/mover.gd`, `_begin_takedown` in `slice/hero.gd`). `OVER_BEAT` in `slice/level.gd` grows a tree with a fitting bough over a guard's beat, whatever the tree model looks like.
- Checks: `godot --headless --fixed-fps 60 -- --slice-tests part=fight`. Films: `-- --slice-fight scene=gada,heavy,spear,sling,tree,finish,hang,swing,drop,beat near every=3 size=480x360`; add `tell every=9999` under `--headless` for words instead of pictures. The first picture takes a minute or two.
- New clips: add names to `CLIPS` in `tools/build_moves.gd`; look at them first with `slice/tests/clip_sheet.tscn`.
- Build: export, then `tools/pack_build.sh <version> <folder>`.
- [ ] New sounds for the new blows (sound is held off for now).
- v0.10.1: the camera drops under the crown while he hangs (`_duck` in `slice/level.gd`), grunts wait in a ring around him, a blow does 55 % to those beside its target, stars round a dazed head. Film with `quick` to see what the player sees, `clip` for footage to show.
- v0.10.2: the tree climbing fix taken in; the dead char and crumble (`burn` in `slice/demon.gd`); the ducking camera steps round a bough in the way (`_clear_view` in `slice/level.gd`).

## v0.12.0 (23 Dec, controls and menus)
- Done: new menus in the look of a palm-leaf book (`slice/ui/`): title, journey (start at the ruins, the stealth mission, the shrine or Vikata), moves, settings, credits, pause. Weapon wheel on Tab / LB. Every button can be changed, gamepads work in every menu, signs show Xbox or PlayStation buttons. Thirteen short lessons teach the moves in play. Larger text setting.
- Fixed: a camp guard who had paced out of earshot stood idle while the rest fought. The whole camp now hears the alarm.
- Tests: `godot --headless --fixed-fps 60 -- --slice-tests part=ui`. Pictures: `--slice-ui scene=title,play,wheel`.
- [ ] Try it with a real gamepad (only pretend presses were tested) and measure the speed on Reddy's PC.
- [ ] Chapters 1 to 6 are listed on the journey page but not built. The journey does not remember progress between visits yet.

## v0.13.0 (23 Dec, new rakshasas)
- Done: six rakshasas, each with his own body, weapon and way of fighting. One line each in `KINDS` in `slice/rakshasa.gd` (health, speed, blows); what they see is in `slice/senses.gd`; who stands where is `kinds` in `CAMPS` in `slice/level.gd`. Going back: start with `-- --old-enemies`.
- To change a body: edit `tools/rakshasa/designs.py`, then `python build.py warrior` (Blender's bpy and the MakeHuman data from the PyPI wheel `anny`; see `tools/rakshasa/body.py`).
- Pictures: `slice/tests/rakshasa_studio.tscn`; in the jungle `--slice-fight scene=lineup near medium` and `scene=foes foe=scout near`.
- [ ] Tune their strength after a playtest. Measure the frame rate on Reddy's PC.
- [ ] The archer's bowstring does not bend, and skirts are stiff cloth, not simulated.

## v0.14.0 (23 Dec, saving and lamp shrines)
- [x] The journey is saved by itself (`slice/save.gd` the file, `slice/progress.gd` what is in it): a torn file falls back to the one before, a save from an older or newer game still opens.
- [x] Diya shrines beside the trail (`slice/lamp.gd`): heal, save, and shelter him where he wakes.
- [x] Continue, New journey (asks first) and Chapters in the menu; best time and lit lamps remembered.
- [x] Checks: `part=save`, and `tools/test_saves.sh`, which really kills and reopens the game.
- To save something new (wood, herbs, powers): `SliceSave.part("bag", {"wood": 0})`, change it, then `level.progress.want()`. Read the rules at the top of `slice/save.gd`.
- [ ] Places not reached yet can still be chosen under Chapters, for testing. Lock them when the chapters are real.
- [ ] One journey at a time; more than one player on a PC would need slots.

## v0.15.0 (23 Dec, Vikata and the boss kit)
- [x] The boss kit: `slice/boss/boss.gd` (its heading lists the rules every boss keeps), `mark.gd` (warnings on the ground), `arena.gd` (ring, stones, floor smoke, entrance film, camera). A boss is a file of numbers, `slice/boss/<name>.json`, plus a small script for a power of his own.
- [x] Vikata: `slice/boss/vikata.json` (tune him here) and `vikata.gd` (smoke body, smoke step, hunt, flood).
- To make the next boss: copy both files, change them, and start him the way `_start_boss` in `slice/level.gd` does.
- Checks: `part=boss` (or `half=1` and `half=2` side by side). Robot players: `godot --headless --fixed-fps 24 -- --slice-boss scene=play skill=novice|usual|sharp seeds=1-3 every=9999`; the PLAY lines are the result. Films: `--slice-boss scene=intro,cleave,slam,step,rush,flood,hunt,finish,coals quick every=5 size=640x360`.
- [ ] Tune after a playtest: robots know the moves, a person has to learn them.
- [ ] No sounds of his own yet, and his roar and axe use the common ones.

## v0.17.0 (23 Dec, the story in the game)
- [x] `slice/story.gd`: people, talks, short calls, lore leaves and cutscenes of a level, all from one file, `slice/stories/<level>.json`. A next level is a new file; its names are listed at the top of story.gd. People are in `people.json`, leaves of lore for the whole game in `cards.json`, paintings in `pictures.json`.
- [x] Chapala, captain of Angada's scouts, and her little brother Laghu. Bodies: `tools/rakshasa/vanaras.py` (`build.py chapala` or `runner`), in the game `slice/vanara.gd`.
- Checks: `part=tale`. Pictures: `-- --slice-story scene=opening,ending,leaf,leaves,meet,shrinetalk,freedtalk,gatetalk,bundle quick size=1600x900` (one land scene can take several minutes on the build machine).
- [ ] Reddy to confirm the story choices listed in the design doc.
- [ ] No voices and no sound for scenes yet (on hold).

## v0.18.0 (23 Dec, gathering and crafting)
- [x] Ten kinds of trees, plants and rocks give goods, each gathered in its own way; everything flies to Angada by itself. `slice/craft/grove.gd`.
- [x] Satchel page (B): three weapons to make, four improvements, one medicine; mango and coconut water come straight from the trees. All numbers and words are in `slice/craft/craft.json`: new trees, goods, medicines and improvements need no code.
- [x] Medicine wheel (hold F), weapons 4 to 6 on the weapon wheel, arrows that come back by themselves.
- [ ] Neem is in the book but not in the land yet: as soon as a tree model `k_neem` is planted, its leaves and the salve recipe show up.
- [ ] Bow, hammer, club and all goods are simple built shapes (`slice/craft/goods.gd`) for the artist to replace.
- [ ] Sounds of chopping, fruit falling and the bowstring (sound is held off for now).

## v0.19.0 (23 Dec, levels as files, kinds of missions, the level editor)
- [x] A level is one file in `slice/levels` (read only by `slice/plan.gd`). The Burned Grove stands in it exactly as before: `--slice-print` of both versions is the same, line by line.
- [x] Steps in `slice/tasks`: sneak, reach, fight, marks (timed run or gathering), chase, escort, defend.
- [x] The Mango Groves (`mango_groves.json`), a small second level made of data only; Chapters, Chapter One.
- [x] The level editor (`slice/editor`), and `docs/MAKING-LEVELS.md`.
- [ ] In the editor: people who talk, leaves of lore and films; a mission's drum and reinforcements; pictures of what one is about to place.
- [ ] No gamepad in the editor.
- Checks: `part=plan`, `part=tasks half=1|2 level=mango_groves`, `part=editor`, `part=trial`.

## v0.20.0 (23 Dec, Bhakti, blessings and powers)
- [x] Good deeds, seven levels with lasting blessings, the Bhakti page, saved (`slice/devotion/`, all numbers in `path.json`).
- [x] Name stones to chant at, rakshasas who give up and can be spared, the Rama Nama shield, great palms to uproot. All can be placed in the level editor.
- [ ] Nine more powers stand on the page as "still to come"; each needs its own move when its chapter is built.
- [ ] No sounds of their own yet (sound is held off). Points and costs are first guesses.
- Checks: `part=bhakti`. Films: `--slice-bhakti scene=stone,mercy,shield,tree,page`.

## v0.21.0 (23 Dec, traps, and lifting, carrying, throwing)
- [x] Six rakshasa traps (`slice/traps`): pit, net snare, rolling log, dart face, fire line, hanging rocks. Each can be spotted, avoided, made harmless, or sprung on rakshasas.
- [x] Four traps of Angada's own, made in the satchel: vine snare, bamboo spikes, rockfall, mango bait. T sets one.
- [x] Stones, boulders, logs, pots, fire pots and silent bodies to lift, carry and throw (`slice/loose`, all numbers in `loose.json`).
- [x] Guards find bodies; dazed heads from pots; rakshasas drown in the river.
- [x] Both are lists in a level's file ("traps", "loose"), and tools in the level editor.
- [ ] Illusion floors (the seventh trap of the design doc) and shaking a tree to drop things on heads.
- [ ] No sounds of their own yet (sound is held off). Numbers are first guesses, judged by robots only.
- Checks: `part=traps [only=lift,throws,body,pit,snare,log,darts,fire,rocks,own,saved,placed]`. Films: `--slice-traps scene=lift,throw,bodies,sign,pit,snare,netted,log,darts,fire,rocks,own,bait quick`.

## v0.22.0 (23 Dec, companions)
- [x] The ally kit (`slice/allies`): companions follow, leap after him, keep low, fight, take orders (G / hold D-pad right), go down and are helped up. Who there is: `KINDS` in `ally.gd`. Who comes along: "allies" in a level's file.
- [x] Chapala (spear) and Laghu (sling) in The Burned Grove. Hanuman (gada) and Jambavan (claws, roar) have bodies and moves, for later levels and the level editor.
- [ ] Companions do not climb trees to stay there; they wait below and leap when he moves on. They stay out of The Eight Watchers and of Vikata's smoke.
- [ ] No sounds or voices of their own yet. Strength is a first guess.
- Checks: `part=allies`. Films: `--slice-allies scene=stand,follow,fight,call,down who=chapala|laghu|hanuman|jambavan [near|quick]`.

## v0.23.0 (23 Dec, weather and night)
- [x] Hours (day, morning, evening, dusk, night) and weathers (clear, clouds, mist, rain, monsoon) for any level: "sky" in its file, explained in docs/MAKING-LEVELS.md and set in the level editor. Code and numbers: `slice/weather`.
- [x] Rain wets the land and leaves puddles, storms bring wind and lightning (can be switched off), nights have a moon, stars and fireflies. Rain drowns steps, mist and night shorten sight, firelight gives Angada away.
- [x] The Burned Grove: mango shower at The Eight Watchers, mist after it, evening after the second camp, a storm for Vikata. The Mango Groves: evening, dusk, night.
- [ ] No sound of rain or thunder yet (sound is held off).
- [ ] The speed on a real graphics card is not measured. If rain is slow: DROPS and RINGS in `slice/weather/rain.gd`.
- [ ] Kites still circle at night, and rain does not make rock or bark slippery (on purpose: he can go anywhere).
- Checks: `part=sky`. Pictures: `--slice-sky skies=night/clear,day/rain at=x,z`.
- `part=fight` fails now and then at "nobody noticed" (so did v0.21.0): one guard near the takedown trees sometimes wakes.

## v0.24.0 (23 Dec, clear objectives)

- [x] One main step at a time and at most one other (`slice/objectives.gd`, `journey` in the level's file); same colour and shape in the list, the world, the small map and the large map (M).
- [x] A mission does not begin while another fight is still on him.
- [x] Camera 15% farther back (`CAM_DIST` in `slice/level.gd`).
- [ ] No map button of its own on a pad (pause menu only).
- [x] The second camp and The Eight Watchers moved apart in v0.25.0.

## v0.25.0 (24 Dec, Kishkindha is inland)

- [x] River on one side only; granite hills, thorn forest and a far country all round the rest (`slice/country.gd`, `far.gd`, `boulders.gd`).
- [x] Painted map with the land beyond (`slice/ui/painting.gd`); lookouts that name it (`slice/lookouts.gd`).
- [x] Second camp, gate and Vikata 14 m farther on; The Eight Watchers by the river, with a trail of its own. Places of a boss's pillars now count from the middle of his ground.
- [x] Silent takedown: the "nobody noticed" failure was another guard who happened to look that way, or a patrol finding the body later. Witnesses now use the same eyes as the light fans, the fans show while he hangs or sits on a bough, the prompt warns when somebody looks, and the message says so when he was seen.
- [ ] The speed on a real graphics card is not measured (here: 1.6 to 3.4 million triangles, 350 to 1100 draw calls a picture).
- [ ] `part=traps` hung once in some twenty runs, cause not found; it did not come back in nine more.
- [ ] Far temples are the same models as the near ones; Kishkindha deserves its own.

## v0.30.0 (24 Dec, the main story from beginning to end)

- [x] 44 levels of the main path, six chapters, 14 bosses; one level leads to the next.
- [x] Ten gifts of the gods; three lasting powers; giants to climb; battle lines; flight; carrying; look-alikes; standing firm.
- [x] Map to drag and zoom, with what was found and nothing else.
- [x] 40 new temple and ruin pieces; Lanka in white stone; paved roads; meadows.
- [x] Mynas, deer and monkeys move believably.
- [x] F8 notes (`docs/FEEDBACK.md`), feedback checklist page (`tools/feedback/checklist.py`).
- [ ] Reddy's feedback, then the 54 side levels. Do not add side levels before it.
- [ ] The power of changing size (Kama-rupa) is shown as still to come.
- [ ] No real music or voices; the models of the story's people are stand-ins.
- [ ] Section numbers on some lore cards are from memory: only those marked as checked were checked.
- [ ] Speed on a real graphics card is not measured in the new levels.

## v0.31.0 (24 Dec, Reddy's first playtest of the whole story)

- [x] Every line of dialogue rewritten in a grave epic voice, close to Valmiki.
- [x] Ravana's court: ten heads in the picture, Angada's foot, the four who seize him, the leap through the roof.
- [x] Giants are climbed hand over hand on their real skin, with a close camera, a wound to strike and a hand to dodge.
- [x] Every boss is tougher and less predictable; Vikata vanishes in smoke and comes back suddenly.
- [x] The last fight: Rama and Ravana duel in chariots above it; then the arrow of Brahma, played by the people themselves (`slice/theatre`).
- [x] The coronation and the homecoming end in scenes of their own.
- [x] No tall plant hides anybody the player must see, in any level.
- [ ] Reddy's verdict, then side levels. The 74 approved story models (branch claude/project-thread-t4m9ot) are not in yet.
- [ ] People's faces are plain when the camera comes close; new models would help most there.
