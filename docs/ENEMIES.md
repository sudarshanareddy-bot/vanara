# Ordinary enemies: kinds, growth, camps under trees

Code: `slice/ranks.gd` (kinds, growth, turns), `slice/treewatch.gd` (who looks up), `slice/senses.gd` (what each sees and hears), `slice/rakshasa.gd` KINDS (numbers). Checks: `tools/check.sh ranks treewatch fight stealth`.

## Ordinary and dangerous (Reddy, 1 Jan: the playground's combat in every level)
Every foe is one or the other (`SliceDemon.grave`, decided in `ranks.gd` `is_grave`, numbers in `MANY`).
- **Ordinary**: warrior, scout, shield, stalker, ghoul, archer, sorcerer. No flash, no glowing eyes, no mark, no "!", short windup. A blow costs 4 to 7 of 100, he falls to one to three light blows, a hard blow throws him. A parry still works, 0.12 s easier, without slow motion.
- **Dangerous**: captain, brute, anyone with a `look` of his own, every boss, and any guard with `"danger": true`. They announce great blows; one great blow at a time, and then only one ordinary foe strikes beside it.
- A sorcerer wards dangerous ones only. An ordinary shield breaks at one heavy blow (or the third of a combo).
- Steps of type `fight`, and every wave, are filled up by themselves with warriors and scouts to 5 (first chapter) to 8 (last). `"fellows": false` in the step or the level keeps the numbers of the file. Camps to sneak into are never filled up.
So a level file only names the few that matter: one captain or brute, one or two others; the rest comes by itself.

## The kinds, by the word used in a level file
| Word | What he does | What answers him |
|---|---|---|
| warrior | strikes, sometimes twice | parry; anything |
| scout | quick, light | a parry throws him on his back |
| shield | blows from the front glance off | parry, two heavy blows, or from behind |
| captain | three blows running; one more enemy strikes at once and all are quicker while he lives | parry all three, or take him first: he falls, the others falter 1.7 s |
| stalker | a ring on the ground, then he leaps into it | step out of the ring; he is stuck for a moment |
| archer | arrows from afar | parry sends them back; into the trees |
| sorcerer | violet fire; a thread of light protects one of the others (from chapter 4) | strike the sorcerer, the ward breaks for 5 s |
| brute | slam (no parry), wide swing | dodge the slam; a parried swing hits his neighbour |
| ghoul | many, weak | sweeps |

A good fight mixes two or three kinds that ask for different answers. One captain to a fight, one or two sorcerers.

## Chapters 1 to 4: men, not rakshasas
Write the same words in the level file. `slice/outlaws.gd` turns each kind into a hunter or outlaw by the chapter (grunt axeman, scout trapper, archer hunter, stalker knife man, captain leader, bruiser brute). A boss who is a man has `"man": true` in his `look`. Texts there say hunters, outlaws, looters or robbers, never rakshasas (only Vikata is one). Rakshasa bands start in The Sage's Curse.

## Growth
By chapter, without a word in the level file: dangerous ones get 1.6 to 2 times the health and 1.1 to 1.45 times the blows in `rakshasa.gd`; ordinary ones see `MANY`. At the same time strike: 2, from the middle of the game 3; a captain or Hard adds one, Easy takes one, never over 3. Two blows never begin in the same moment. Do not add "health" or "damage" for growth again; use them only for somebody special.

In a level file, at the top:
- `"tier": 0.5` sets the place in the growth by hand (0 first chapter, 1 last).
- `"mix": false` gives exactly the kinds named. Without it some warriors become shield bearers (chapter 2 on) or captains (chapter 4 on), some scouts stalkers (chapter 3 on), and a camp of four or more gets a lookout (chapter 2 on). A level with a fight thought out by hand should say `false` and name them.

## Camps under trees (Reddy, 30 Dec: "use that tree hopping mechanic smartly ... for enemy camp takeouts")
- On his round a guard does not look up. Who sits still in a tree for a second is seen by nobody but a lookout.
- The **lookout** carries a torch; a pale beam shows which treetops he watches. Moving through the beam he notices soon, sitting still slowly. Take him first, or go round, or wait till the beam has passed.
- Landing in a tree rustles: about twice close to the same guard and he comes to look, and then he looks up.
- Every 16 to 28 seconds one of a camp of three or more strolls off alone and stands under a tree for 9 seconds: the moment to drop on him.
- Once they hunt him: archers shoot him off his perch, the others throw stones up; out of sight and still, they search, give up and go back, more watchful for a while.
- Per guard: `"lookout": true` or `false`, `"strolls": false`.

To lay out a camp for this: trees with a perch 4 to 13 m from a guard's place, so that one can stroll there; a chain of trees round the camp, not only on one side; the lookout where his beam crosses the shortest chain; the prize (captive, drum, captain) under the tree that is hardest to reach. Give one way in that needs no fight and one mistake that can still be mended (hide, wait, begin again).

## How hard it is (robot of middling skill, 30 Dec: parries half of what it sees, steps aside from a quarter)
Share of his health one fight costs, Easy / Normal / Hard, 1 Jan, two fights each, so rough: four in chapter 1: 4 / 2 / 0 %; five with captain and shield in the middle: 6 / 11 / 20 %; six with captain and brute at the end: 32 / 11 / over 100 % (Hard lost both). Measure again: `--slice-tests part=trial seeds=3`.
