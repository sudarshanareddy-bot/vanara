# Ordinary enemies: kinds, growth, camps under trees

Code: `slice/ranks.gd` (kinds, growth, turns), `slice/treewatch.gd` (who looks up), `slice/senses.gd` (what each sees and hears), `slice/rakshasa.gd` KINDS (numbers). Checks: `tools/check.sh ranks treewatch fight stealth`.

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
By chapter, without a word in the level file: health from 1.6 to 2 times and blows from 1.1 to 1.45 times their number in `rakshasa.gd`; pauses get shorter. At the same time strike: 2 in chapters 1 and 2, 3 from chapter 3, 4 from chapter 8; a captain adds one; Easy one fewer, Hard one more (never under 2 or over 5). Two blows never begin in the same moment. Do not add "health" or "damage" for growth again; use them only for somebody special.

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
Share of his health one fight costs, Easy / Normal / Hard: four in chapter 1: 2 / 6 / 0 to 5 %; five with captain and shield in the middle: 25 / 55 / 83 %; six of all kinds at the end: 25 / 45 / 67 %. So after a big fight a level needs healing (petals, a lamp) before the next. Measure again: `--slice-tests part=trial seeds=3`.
