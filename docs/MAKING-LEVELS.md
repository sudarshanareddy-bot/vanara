# Making a level

A level is one text file. Nothing in the code belongs to one level, so a new
level is a new file and, if it tells a story, a second one.

Two ways to make one:

- **In the game** (no files, no code): title screen, **Level editor**.
- **By hand or by Claude**: write `slice/levels/<id>.json`. Best start: copy
  `slice/levels/mango_groves.json`, a small level made of data only.

They are the same file. A level made in the editor can be moved into the game,
and a level of the game can be opened in the editor (as a copy).

---

## Part 1. In the level builder

Main menu, **Level builder**. The small "?" at the foot opens and closes the controls (also H).

1. **A new level** asks for a name and gives a small piece of land with a start and a finish. Or pick one of the
   game's levels: you change a copy, the game keeps its own.
2. **Left**: a tree with six branches (Land, Nature, Buildings, Enemies, Friends, Goals and puzzles), a search, and what
   you used last. Click a thing, then click on the land. Small things stay in your hand until you right-click.
   Land, Shape and smooth: hold the left button and draw. **Smooth** takes the edge off anything: banks, roadsides, cliffs.
3. **Generate** (G): changes to the land wait as see-through shapes and coloured strokes until you press it. The button
   says how many wait. Play and Ready for Claude generate first.
4. **Click a sign on the land** to choose it. Arrows and the middle square move it, the ring turns it, the green knob
   makes it bigger. The **right** side opens only while something is chosen. Click the level's name for its own page.
5. **Many at once**: Ctrl and click, or drag a box over the land. A right click offers all of this kind (in this camp,
   nearby, on the map) and the whole camp; a double click takes all of the kind close by. What you set on the right is
   set for all of them.
6. **Rakshasas**: Easy, Normal, Hard, Very hard, or health, damage, speed and how far he notices you, for one, many, a
   whole camp, or the whole level (on the level's page). Turn him, or let him walk a round.
7. **Boss battle** (Enemies, Bosses): who he is, health, damage, speed, warning time; for each phase when it begins, how
   often he does what, his rests, helpers, and "I want him to..."; what the place looks like. "Fight now" (F7) goes
   straight to him. "Back to his normal numbers" undoes it. The game's own bosses never change.
8. **The land's edge** is the light line. Put something past it and the land grows, up to 180 by 220 metres.
9. **Note on the map**: whatever the builder cannot do. **Notebook** (at the top): your ideas in words, a few questions
   on each page, all of them optional, and pages of your own.
10. **Play** (F5), and F5 again to come back. While playing: 1 to 9 choose a god's power, F6 hides or shows what the
   rakshasas notice and think, F7 begins the boss again, N hides the notes. Your real journey is never touched.
11. **Ready for Claude**: puts everything in one folder. Then tell Claude: work on my level, and its name.

**Levels save by themselves**, finished or not; the top bar says when. Undo still works after closing the game (300
changes). More, **History** lists every change in words: click a line to go back to it. Ctrl S keeps a copy to go back
to; one is also kept every five minutes (History, Older copies; the last 60). Levels are files in
`C:\Home Projects\Vanara\My levels\`, so every new version of the game finds them. On a computer without that folder:
`Documents\Vanara levels\`.

| Key | Does |
|---|---|
| Drag with the right button, or W A S D | move the view |
| Drag with the wheel pressed, or Q and E | turn the view (Home: straight again) |
| Wheel | nearer, farther |
| Ctrl and click, or drag a box | choose many |
| F | go to what is chosen |
| G | generate |
| R, Shift R | turn it |
| + and - | bigger, smaller |
| Ctrl D | another one like it |
| Delete | take it away |
| Ctrl Z, Ctrl Y | undo, do again |
| Shift while dragging | whole metres, 15 degrees |
| Esc | put the tool away, let go, leave |

For Claude: `might` (level) and `health`, `damage`, `speed` on a guard are times the normal; `smooth` is a kind of
stroke in `shape`; `history/<id>.undo` holds the undo steps. Tests: `tools/check.sh hands editor builder`.

Not in the builder: people who talk, films, scripted events, new boss moves. Kumbhakarna and Makara are missing from
the bosses: they are beaten only by what stands in their own levels.

### A level from the builder (for Claude)

"Work on my level X": look in `C:\Home Projects\Vanara\My levels\Ready for Claude\<id>\`. The id is `my_` and the name
in small letters with `_`.

| File | What it is |
|---|---|
| `summary.md` | Read this first: notes with their places and what is near, boss changes and wishes, everything placed, what the check says |
| `notebook.md` | The notebook, and which questions were not answered. "You decide" means decide, and say what you chose |
| `from above.png` | Up is along (+z), left is across (+x), a line every 10 m |
| `as it looks.png` | The view the person had |
| `level.json` | The level as it was handed over, in the format of part 3 |

- Never write into `My levels`: the person may still be changing the level there. Copy `level.json` to
  `slice/levels/<id>.json` without the `my_`, and work on that.
- The folder is made anew each time the button is pressed; older copies are in `My levels\history\<id>\`.
- Keys only the builder writes: `shape` (strokes: `do`, `wide`, `high`, `way`; drawn in order, `slice/shape.gd`), `jots`
  (notes: `at`, `says`), `notebook` (`idea`, `feeling`, ... and `pages`; the questions are in `slice/editor/notebook.gd`),
  `lines` (roads and rivers along points: `do` path, stone or river, `wide` from side to side, `deep`, `way`: x, z,
  percent of the width at that point; `slice/lines.gd`; a road counts as a path and crosses a river by a ford),
  `own` in `sky` (what the level changes in every sky: `strength`, `mist`, `wind`, `light`, `warm`, `colour`, `wither`;
  `slice/surround.gd`; `wither` also writes the look of the land into `land_look`), `plants` (strokes of the plant brush: `mix`, `wide`, `thick` in percent, `seed`, `way`, or `all` for the whole land; a
  later one lies on top; `clear` means bare; the mixes are in `slice/plants.gd`; where nothing is painted the jungle
  grows by itself), `sees` on a guard (metres), `land_look` (`level`, `bed`: water), and in `boss`: `own` (his changed hp, speed, stages,
  moves), `begins`, `helpers`, `helper`, `ground`, `pillars`, `wishes` (phase counted from 0: words). All but
  `jots`, `notebook` and `wishes` work in the game as they are.
- Checks: `--slice-tests part=builder` and `part=builder who=vikata,guards` (a boss, or the guards); `part=editor`.

---

## Part 2. What makes a level good

Learned from building the first two. Worth reading before the first click. The full
rules, with numbers and where they come from: [DESIGN_RULES.md](DESIGN_RULES.md); how the
levels follow one another: [PACING.md](PACING.md).

- **One idea a level.** The Mango Groves is "one evening in the orchards". Say it
  in one sentence first; every step serves it.
- **Loud, quiet, loud.** After a fight give half a minute of walking, climbing or
  finding something. Two fights in a row feel like one long one.
- **Show the goal early.** A tower, a great tree or smoke that can be seen from
  the start and is reached at the end.
- **Paths are 3.5 to 4 m wide, places to fight 7 to 9 m.** Bigger bare ground
  looks empty. For more room to fight, use a step's `clear`: grass still grows.
- **Something to climb near every fight,** and leaves to hide in (2 m from where
  a guard walks, not farther).
- **A lamp before anything hard,** and about one a minute and a half of play.
- **A step is 1 to 3 minutes.** Four or five steps make a level of 8 to 12.
- **No model goes in unseen.** Every building, statue, plant and prop is looked at
  from the player's camera, from above and from all sides before it is placed;
  `docs/TEMPLES.md`, "See it before anyone else does", says how. After placing,
  walk the level with your eyes: `--slice-lush level=<id> tag=tour at=x,z_x,z`.
- **Say where the story comes from.** `source` is "Valmiki", "Later tradition" or
  "Side story", and nobody from the Ramayana does what they never would.

Numbers that work: Angada runs 5.6 m/s. A runner at pace 4.9 can be caught in
10 to 20 s. Whoever is escorted walks 2.7 m/s. First waves: two enemies; last
wave of a defence: four, one of them a brute.

---

## Part 3. The file

`x` goes to the upper left of the screen, `z` to the upper right, in metres.
Everything may be left out except `name`; what it is then stands in `FIRST` in
`slice/plan.gd`, the only place that reads these files.

| Key | What | Written as |
|---|---|---|
| `name`, `kicker`, `intro` | the title, the small line over it, the first words | text |
| `goal` | what the player reads when nothing else is asked of them | text |
| `chapter` | 1 to 11, set by `slice/chapters.gd` (the list there wins over the file); -1: only in the editor's list | number |
| `source` | Valmiki, Later tradition or Side story | text |
| `land` | middle and half size. The river runs along the `-x` side; everywhere else granite hills rise, with a thorn forest behind them | `{"middle":[x,z],"half":[w,l]}` |
| `country` | what lies beyond, seen from high ground and painted on the map (below) | `{"hills":1,"places":[...]}` |
| `lookouts` | high places with a flag: the view opens and places get their names on the map; put one on top of a hill, with a narrow trail to its foot | `{id, name, at, says, shows: [place names]}` |
| `boulders` | great rocks that must stand just there; others lie about by themselves, never on a path or on anything placed | `[x,z, size]` |
| `seed` | another number, another jungle | number |
| `start` | where Angada wakes | `[x,z]` |
| `trail` | paths; both ends the same: a clearing | `[x,z, x,z, half width]` |
| `hills`, `ponds` | | `[x,z, radius, height or depth]` |
| `burnt`, `burning` | scorched ground, burning trees | `[x,z,radius]`, `[x,z]` |
| `groves` | which trees grow wild, in belts along z | `{"below": z, "trees": [["k_mango",0.7], ...]}` |
| `trees` | trees that must stand just there | `[kind, x,z, height]` |
| `boughs` | a tree whose bough hangs over a guard's way | `[kind, x,z, toward x,z]` |
| `hides` | ferns to hide in | `[x,z,radius]` |
| `buildings` | temples, ruins, huts; the kinds are listed in [TEMPLES.md](TEMPLES.md) | `[kind, x,z, turn, size]` |
| `palms`, `stakes`, `fallen`, `rocks`, `ruins` | | see prologue.json |
| `lamps` | shrines; **never change an `id` once players have it** | `{id, name, at, wake, great}` |
| `stones` | name stones, where Angada chants; **never change an `id`** | `{id, at}` |
| `great` | tall palms he can uproot once he has that power; give them open sky | `[x, z]` |
| `traps` | what rakshasas have laid; they catch rakshasas too. A turn of 0 looks along +z | below |
| `loose` | what he can lift and throw: stone, boulder, log, pot, firepot (`slice/loose/loose.json`) | `[kind, x,z]` |
| `allies` | who comes along and fights beside Angada: chapala, laghu, hanuman, jambavan | below |
| `camps` | guards who are home there | `{id, at, burnt, guards, more, beaten, returns}` |
| `tasks` | the steps, below; or the name of a file in `slice/missions` | list |
| `boss` | | `{file, at, ring, lamp, goal, ...}`; `file` is in `slice/boss` |
| `animals` | `up`: -1 in the air or in a tree | `{kind, at, up}` |
| `journey` | what the screen asks for, one step after the other; left out: the main tasks, the camps, the boss | below |
| `sky` | the hour of the day and the weather, and when they change | below |
| `story` | a file in `slice/stories` (the top of `slice/story.gd` explains it). A shout in `barks` waits until no enemy is near; `"now": true` lets it be heard in a chase or a fight | text |
| `ending` | the last page | `{page, kicker, says}`; `"quiet": true` leaves out the count of time and kills |
| `places` | where Chapters lets one begin | `{id, name, what, lamp or task}` |

A guard is `{"kind": "warrior", "at": [x,z]}`, with `"beat": [[x,z],[x,z]]` if he
walks a round, or `"looks": [degrees]` if he stands and looks. Kinds: warrior,
scout, archer, brute, sorcerer.

### The country beyond (`country`)

A place is `{"name", "kind", "at": [x,z], "r": radius, "h": height, "note"}`.
Kinds: `hill`, `lake`, `city`, `hermitage`. `builds` puts temples on it
(`[kind, dx,dz, turn, size]`). `map` says where on the painting it is drawn when
it lies too far off: fractions from the middle, `[right, down]`, 0 to 0.6.
`hills` makes the ring of hills higher or lower. Keep places 200 to 450 m away
and towards `+x`, `+z`: that is where the camera looks. Ledges of rock appear by
themselves away from paths, camps and missions. Code: `slice/country.gd` (shape),
`boulders.gd`, `far.gd`, `lookouts.gd`, `ui/painting.gd` (the map).
Pictures: `--slice-lush look=all`, `at=x,z`, `over=x,z,height`.

### What grows there (`slice/lands.json`)

Every level names its place and season under "levels" (`"as": ["garden", "summer"]`, later ones win, then its own
words); "lands" says what each kind of land grows: `sow` (what stands instead of each jungle plant, and how much
of it), `trees`, `edge`, `soil_much` (open earth), `litter`, `far_trees`. It is laid over `realm` and `land_look`.
A new level needs one line there, or it gets the plain jungle. Trees and hides in the level's own file always stay.

### The journey (`journey`)

`{"do": "camp:a1", "goal": "Break the first camp"}`: a fact of the story that is
true once the step is done (`said:`, `camp:`, `lamp:`, `done:`, `stage:won`) and the
words on the screen. `at`: where to point, needed for `said:`. `"if": "start"`: only
when that fact holds. The first step after the last one done is shown, so nobody is
sent back to what he walked past. A task that is not `main` stands beside it once
its `"opens": ["said:shrine"]` hold; without `opens`, from the start. Colours and
shapes: `KINDS` in `slice/objectives.gd`, the only place that decides what is shown.

### Where the goal's sign stands
`slice/objectives.gd` works the place out once ("marks"); the sign in the world, the arrow at the edge and both maps only read it. The place is,
in this order: the ring on the ground (`lv.guide.spot`), the line he is at in `how.json`, the step's own `goals()`. What a level's maker can do:
- A mechanic of its own says where to go: `sign_at()`, or `leads(flag)` when a `flag` opens the step. One that says nothing and has no `at` has no sign; the step's `entry`, then its `area`, is shown.
- A line of `how.json` sends him elsewhere than the mechanic it waits for (`its('...')`): `"go": [x, z]` or a sum.
- A "solve" step: `"sign": [x, z]` settles it. `"search": true`: he must find it himself; inside the area no sign, the maps show a golden round.
- A level with `journey`: a main step that is not named there is shown with its own goal.
- CHECK, half a minute a level: `tools/check.sh marks:<level id>` names every step whose sign is missing, under ground, in the air, outside its place or at 0, 0, and a map that is turned. `part=honest` and `part=walk` print `SIGN` for each step (how far from the sign it ended) and `WRONG`.
- PICTURES of play and map in the middle of a robot's game: `part=honest level=<id> pics=<step>,<step>` with a real picture, into `shots/marks/`.

### The sky (`sky`)

```
"sky": {"time": "day", "weather": "clear", "changes": [
	{"at": "watchers", "weather": "rain"},
	{"after": "a2", "time": "evening", "weather": "clear"}]}
```

Hours: day, morning, evening, dusk, night. Weathers: clear, clouds, mist, rain,
monsoon (rain with wind and lightning). `at`: while that step is under way.
`after`: once that step or camp is over. `boss` works for both. Every change that
holds is laid over those before it, so the later line wins, and a line without
`time` leaves the hour alone. Nothing has to be saved: the sky follows from what
has been done. Each turn takes 16 seconds. No `sky`: a clear day, as before.

What it does in play: in rain guards hear less, in mist they see less, at night
they see less except where firelight falls on Angada. So give a night camp fires
and dark ways round them. Numbers and colours: `slice/weather/skies.json`; a new
hour or weather is one more entry there. A new shader that paints something
outdoors should include `mood.gdshaderinc` and use `soaked(colour, weather.y)`.
Night is dark (since 30 Dec): the moon only shows shapes and edges, and fires
are the light. Every torch, lamp and camp fire made with `SliceFx.fire` or
`FlickerLight` shines farther at night, and the nearest few to Angada throw
soft, moving shadows (Low 1, Medium 3, High 5; weather.gd `casters`,
level.gd `apply_quality`). So a night level NEEDS fires along its way and
where it fights; a light made as a plain OmniLight3D takes no part in this.
Film a fight by a fire: `-- --slice-fight scene=chain sky=night/clear fire`.

Look at a place under any sky: `-- --slice-sky skies=night/clear,day/rain at=x,z`.

Seasons: the prologue is in spring, before Vali's fall, so its rain is a mango
shower, the short thunder rain of the last weeks before the harvest. The monsoon
proper comes after Vali's fall, when Rama waits out the rains on Prasravana hill
(Valmiki's Ramayana, Kishkindha Kanda 27 and 28). A level set then may rain from first to last.

### Companions (`allies`)

Laghu is a child of about ten (`"child": true` in `slice/allies/ally.gd`): in a fight he stays behind Angada, watches, warns and now and then uses his sling; no enemy and no arrow goes for him. Never plan a fight that needs him.

`{"who": "chapala", "when": ["said:meet"]}` joins as soon as the story has got
that far (the same facts as in a story file; several lines for one companion:
whichever comes first). With `"at": [x,z]` and `"yaw"` they stand there and wait
until Angada walks up. Once joined they stay, also after a fall and in a saved
journey. Whoever is a figure of the story just then goes on from where it stands.

They follow on foot, leap where he climbs, keep low when he does, keep out of a
quiet errand and of a boss's ring, and never strike the last blow: that is left to
Angada. Hurt too badly they go down, get up by themselves after a
while, or at once when he helps. G calls: each has one great deed of their own.
A new companion is one entry in `KINDS` at the top of `slice/allies/ally.gd`, a
name in `slice/stories/people.json` and a body (`tools/rakshasa/vanaras.py`).
Who may be where: Hanuman stays with Sugriva in exile and Jambavan is not met
before Sugriva gathers his army, after Vali's fall; Chapala and Laghu are ours. One or two are company, more
are a crowd: give the camps a guard more for each.

### Traps (`traps`)

| `kind` | Its keys |
|---|---|
| `pit` | `at`, `open` (true: no leaves over it; use one of these first, as a lesson) |
| `snare` | `at`, `turn`: a net that pulls whoever steps in it into the air |
| `log` | `from`, `to`: its way down; `wire` `[[x,z],[x,z]]`: the trip line. No wire: only a blow or a stone lets it go |
| `darts` | `at`: the stone face, `plate`: the loose stone that wakes it |
| `fire` | `at`, `to`: a line of oil that burns, dies down, burns again |
| `rocks` | `at`: what they fall on, `peg`: where the rope is tied, `turn` |

Every number a trap goes by (how hard it hits, how long it holds) stands in
`first()` of its script in `slice/traps`, and one trap can have its own: write the
key beside `kind`. Good traps: show one openly before you hide one; leave a way
round; put one where guards walk, so that a player who looks can use it; give him
stones nearby. Never one where he wakes, or in the middle of a talk.

### A chapter built around its god's power (first rule)
The land asks for the power, the power grows in three steps through the chapter (same button, larger effect), each step opens a new way to solve things, and the biggest puzzle and the boss need all three. The player should think "of course, that fits". One god's power at a time. The steps for every chapter: /mnt/project-files/rework/the-split.md.
In the file: `"grown": {"vayu": 2}`; in code `lv.gifts.grown("vayu")` tells the step and `lv.gifts.grow("vayu", 3)` raises it. What a step does beyond the usual power lives in the level's extras (`gifted(...)`).

Things that move, two or three kinds for each power, met alone, then together, then in the main puzzle: /mnt/project-files/rework/movable-things.md (Reddy, 30 December).

### Side goals (Reddy, 30 December: "more combat, crafting and fun stuff mixed into the levels, sub objectives")
Any step of `tasks` that is not `main` becomes a side goal with `"side": {"offer": [x, z], "asks": one sentence, "reward": the words for what it gives, "gives": {"petals": 1}, "bag": {"balm": 2}, "heals": 1.0, "near": 9, "when": [], "mark": true}` (`slice/side.gd`). A waystone with a violet cloth stands at `offer`; when he comes to it the goal appears, small, under the main goal and stays there; it may be left undone; done, it gives what `gives` (for good, as `find`), `bag` (into the satchel) and `heals` (share of health) say. `"when"` inside `side` (facts, `["done:altar"]`) says from when it is offered. In a recipe: `L.side("fight", "thieves", "The Bell Thieves", (x, z), "Drive off the bell thieves", offer=(x, z), asks=..., reward=..., heals=1.0, guards=[...])` (rework/base.py). Robot: `tools/one_test.sh side test_side`.
- Per level one fight, one thing made and used on the spot (`remedy`), one puzzle or test of skill (`marks` with `secs`). The plans for seven levels: /mnt/project-files/rework/side-goals.md.
- Reddy, 30 December: fights, tree hopping and small side missions lie to the RIGHT of the screen (the road goes on to the upper right, they lie to its lower right, towards -x), on open ground, and never need a camera twist. Anything with walls stands on the upper left and opens to the lower right.
- A run through the crowns: `marks` with `"perched": true` puts each garland on the perch of the tree nearest to its place (he lands in the ring); the stone within 5 m of the first crown, each crown within 11.5 m of the last. Built: The Forbidden Hill, From Crown to Crown. Lotus for a `remedy` may stand in a pond (`ponds` + `["k_lotus", x, z, tall]` in `plants`): Fire in the Sacred Grove, Cool Hands.
- Picture of the offer card and the small line: `--slice-ui scene=side level=test_side size=3440x1440` (VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json; about a minute).
- A side goal never opens a gate and lies outside every puzzle's ground. A side fight has no more foes at once than the level's largest fight; nothing is looted.

### What teaches him new moves (`slice/styles/tree.json`)
Lessons (Veera, Dhanvin) come by themselves from: a level won, a camp broken (four guards or more count double), a boss, a side goal, a lookout, a `find`. Each counts once in his life. Flowers (Bhakta) come from devotion, so from good deeds. Something new that deserves a lesson: `lv.styles.feat("find", "<its own name>")`. A level needs no entry for any of this; give it camps, side goals and finds.

### More fights, lamps and keys for finished levels (tools/levels/fights.py; Reddy, 31 December: "place checkpoints and difficult enemies along the way, with some collectibles that unlock the next areas")
All of them stand in one list, `tools/levels/fights_list.py`; `python3 tools/levels/fights.py [level ids]` writes them into the level files. RUN IT AGAIN after a level's own recipe, and after a merge that took the other side's level file.
- `fight(...)`: a step put in before another; that other step then waits for it. `key(...)`: the bronze key their leader dropped (`marks`, `what` bronze_key); a gate with `"when": ["done:<key's id>"]` opens by it. The key's list on the screen is written along.
- A gate in open country needs a wall of `block` pieces up to the rock on both sides and `limits` that take climbing there. Extra `mounts` close a rock shoulder beside the wall. A wide river cannot be walled off: then leave out `keeps`; the next step waits for the key all the same.
- No archer with his back to a gorge or a river; whoever falls into a `chasm` is out of the fight (tasks/fight.gd).

- `fight(..., top=13.2)`: they stand on a roof so many metres above the plain, in the places given; whoever is thrown off it is out of the fight. Test: `part=play level=<id> from=<step> secs=170`.
- `siege(...)`: waves against a place or people (task `defend`, `what` hut). `beside="step"`: lies on the way of that step and holds nothing up. `gold=True`: statues come alive. `ledge`: who falls so many metres below his ledge is out. `party(band(...))`: dozens of the search party as a crowd; with `foes=True` they fight.
- Every fight has a reason that he can know at that moment, said in its `intro` in one or two sentences.

### A wrestling match with somebody who must not be hurt (step `bout`, slice/tasks/bout.gd)
`{"type": "bout", "call": the goal before it begins, "goal", "area", "from": [x, z] where he comes from, "falls": 3, "who", "name", "rounds": [["stick"], ["arms", "stick"], ["twice", "arms"]], "says": {"begin", "blow", "fall": [...]}}`. Angada lays his mace down. Stick with a white flash: parry. Open arms with a red flash: step aside. Then he stands open: hold E and he is thrown. It cannot be lost. Example: rw_honey_grove, Dadhimukha. Robot: `EXTRA="--blocky old-world from=bout" tools/check.sh walk:rw_honey_grove` (add `clumsy`).

### Things worth finding off the road (extra `find`)
`{"do": "find", "id": "swing", "at": [x, z], "what": "swing" | "mace" | a prop, "tip": "Touch the swing", "says": his words, "tells": a quiet line, "smoke": true, "up": metres over the plain, "gives": {"petals": 1}}`. No arrow points to it: put something odd where he sees it from a treetop. What it gives stays with him for good (petals, dive, mend ...: `value()` in slice/devotion/devotion.gd). One or two a level, each says something about him or his people.

### Mountains (`mounts`, `climbs`)
`mounts`: `{"at": [x, z], "to": [x, z] (a ridge; leave out for a single peak), "wide": metres from the middle to the foot, "high": up to about 60, "flat": radius of the top, "step": height of one terrace (0 = a smooth slope), "rough"}`.
`climbs`: ways cut into it, `{"way": [[x, z, height, half width], ...], "bank": 2.5}`. On a climb the ground has exactly the height written there, counted from the plain. Beside it the mountain is what it is: a cliff above him, a drop below.
- Draw the same way as `trail` too, so that the path is seen and nothing grows on it. Keep it flatter than 0.9 m up per metre; about 0.4 feels good.
- He can climb any face he can reach. A step of 5 to 7 m is a cliff for rakshasas and a shortcut for him. If a shortcut must not exist, it needs a reason in the level (see "Gates").
- A negative `high` digs: a gorge (with `to`) or a shaft, its bed `flat` wide. Dig into raised ground, below the water line it fills. Rivers cut through every mount; `"land_look": {"water": "none"}` for land without one.
- The usual camera looks towards +x +z. A way that climbs in that direction shows the mountain; one that leads back down hides him behind the rock, and the camera then rises steeply. Let long ways lead up the picture.
- From the usual camera nobody sees a mountain. Give the first sight of it a camera area with `"look": "behind"`.
- Check: `tools/check.sh mountain:<level id>` (heights, slope, a way for rakshasas to the top). Pictures: `godot --rendering-driver vulkan -- --slice-look level=<id> "at=0,0;20,44" cam=usual,low,far` saves to shots/look. Example: slice/levels/test_mountain.json.

### The shortest way to a level (Reddy, 30 December: use the level builder, save tokens)
The builder and the game read the same file: from one short plan in JSON the game makes the land, roads, water, jungle, camps and steps by itself. So write no code for them.
1. A recipe of 60 to 150 lines, `tools/levels/rework/<name>.py` (`from kit import *`: tree_road, ring, trail, away, write), makes `slice/levels/rw_<name>.json`. Worked example: forbidden_hill.py.
2. What the plan gives for nothing: `mounts`, `climbs`, `shape` (ground), `lines` (roads and rivers along points), `ponds`, `plants` (one stroke `{"mix": "jungle|light|river|mango|open|clear", "all": true}` or along a `way`), `buildings`, tasks with `guards`, `pieces`, `views`, `lamps`, `sky`, `animals`. Every key and example values: `slice/plan.gd` FIRST; what the builder puts there: `slice/editor/things.gd` add().
3. `tools/try.sh <name>` runs recipe and checks in one step and (plan: can it be reached; shut: no way round; floating: nothing hangs or is buried) prints a few lines; with `"at=x,z;x,z"` also a sheet of pictures. Look at one sheet per round, not at single pictures.
4. Hand-made on top, and only these: the great buildings, the main puzzle, the boss, the scenes (extras and their files). Do not build with plain "block" pieces what a visitor sees.
5. Enemies: read docs/ENEMIES.md first. A fight thought out by hand: `"mix": false`. No health or damage numbers for growth.
6. No two levels alike: other land, other light, another first picture. Do not copy a neighbour's recipe and move numbers. Do not redo what is already good.

### Leaves and wind
The leaves of mango, banyan and peepal are painted clusters (`slice/leaves.gd`, `tools/paint_leaves.py`); every plant sways by `slice/wind.gdshaderinc`, limbs and perches stand still. In a fight whole trees between camera and fighters open, wood too, down to the trunk. Trees inside a boss's ground: `"leafy": true` in `boss` keeps the leaves of all but those in front of the two. Judge a tree in half a minute: `slice/tests/tree_studio.tscn`.

### He and his enemies must be seen (Reddy, 30 December: "too many trees on the way up and the monsters were tough to spot")
The camera looks from the south-west and from above, so a tree up to 8 m south-west of a path or a guard stands in front of them. Wild trees no longer grow there (`_covers_the_way` in level.gd); the trees a file names are yours to place: beside the path on its far side, a guard on the camera's side of his tree, never behind it. `tools/check.sh sight:<level id>` walks the path and visits every guard's post, names each tree that covers something, and fails above 12% of the path or one hidden guard.

### Treetops in the play (Reddy, 30 December: "use that tree hopping mechanic smartly")
- A crossing from crown to crown (The Forbidden Hill, the gorge): 4 or 5 crowns 4 to 6 m apart, in a zigzag, each a little higher, the first within 4 m of the edge, the last within 4.5 m of the far edge. Place them by their PERCH, not their trunk (`part=hill` prints both; a tree's fifth number turns it). A tree for whoever falls stands under the first crown.
Trees are a road and a way of fighting that only a vanara has. Only where it suits the place, each time with another twist.
- A camp from above: 5 to 8 crowns in a ring 8 to 11 m apart, one of them over the guard who walks alone. He looks down, waits, drops, is up again unseen. A guard who looks up on his round and an archer who shoots him off his perch are the answer to it; a camp that has felled its trees must be taken another way.
- Goals: follow somebody through the crowns without being seen, cross above a patrol, reach a prisoner from above.
- The best finds lie on ways only a vanara can take: a crown that stands a little too high, reached from one certain tree.
- Example: The Forbidden Hill, the woodcutters. Six trees stand in the camp (extra `grove`, `"axes": ["cutters"]`). Sitting is safe for two seconds, then a brute comes and cuts his tree in four blows; it falls away from the axe, onto whoever stands there. So he lures them under it.
- No trunk is climbed: a crown too high for one jump (24 m) needs a lower tree beside it. A guard can be dropped on only right underneath: his place or his round must pass within 2.7 m of a bough or 3 m of the trunk.
- Perches: reach from the ground 5 m, from crown to crown 12 m, up to 9 m higher. Where a leap must not lead past a gate, no tree within 14 m of it (`tools/check.sh shut:`).

### Pace: is something going on? (Reddy, 30 December: "Bored on forbidden hills")
`tools/check.sh pace:<level id>` plays the level at Angada's real speed, fights with the real buttons and writes the time line, second by second, to /tmp/checks/pace:<level id>.log. It fails when one of these is broken:
- Danger, or something he can already do, within 30 seconds.
- Nothing empty for over 20 seconds: no foe, chase, puzzle, find, race or talk near him.
- Something new at least every 2 minutes. No talk over 90 seconds.
What it cannot play counts with a guess: write `"takes": seconds` on a puzzle's step and on `boss` (without it 60 and 120). An extra says what it offers with `offers()` ("race with the fire"), or it counts as empty. The robot fights faster than a person: a real player needs about half as long again. It does not say whether a thing is FUN. For that:
- One idea at a time: shown, turned round, then used under pressure (The Forbidden Hill: ground that turns to stone, first while hunting, then in a camp, then while his trees are cut down).
- A rule of the place is felt in his hands, never only told, and it never takes the hands away: slower, heavier, yes; put back, held, never. `tools/check.sh thrown:<level id>` must pass: nothing may move him unless he falls or dies.
- What he likes best (treetops, drops from above) comes in the first two minutes and returns in another shape.
- Step `chase` with `"rests"`: somebody runs a round under the trees and stops for breath; one drop from above ends it.
- Step `fight` with `"late": true, "awake": true`: a second wave that comes for him at once. Extra `grove`: `"drops"` (a tree falls for all to see), `"when"` (its crowns are barred until then).
- Every place he can fall into has a way up again.

### Gates and fights that cannot be passed by (`tall`, `when`, `slick`)
- Gate and door: `"tall": 7` (a double jump rises 3.9 m; from 4 on it gives no hold and no tree grows near) and `"when": ["camp:bones"]`, facts that open it besides levers. `"keeps": [x, z]`: a place behind it, for the check.
- `"slick": true` on a mount, or `"slick": [{"at", "to", "wide", "until": [facts]}]`: loose rock that breaks off in his hand. Ledges, trees and perches still hold. Show why (shale, polished stone, thorns). An extra can say it per place: `rock_holds(p)` -1 breaks, 1 holds in spite of all (a vine), 0 as always.
- Close a way with land, not with invisible walls: a throat between two slick ridges that run on into the hills behind the land's edge.
- `tools/check.sh shut:<level id>`: searches with run, double jump, climbing and perches what he reaches while all is shut, prints the way round if there is one, checks that every step can be reached when all is open, and lists what stands in the air. God's powers are not tried: think of those yourself.
- `lift`: a pillar that rises (`wide deep high secs stay when`) with whoever stands on it; opened like a gate, or by his weight if nothing opens it.
- Pieces with an `id` are kept in the save: levers, mirrors, water, gates.

### Raised stones (`"grown": {"vishvakarma": 1..3}`, `"stone_heights": [0.5, 1.0, 1.5]`)
1: one stone, a new one takes the old away. 2: five. 3: the blow's button held while aiming makes a wall (5.7 x 2.6 m, across the way he points), which costs two of the five. The stone that goes for the next one shimmers while he aims. Without `grown`: four stones, no wall.
An extra can rule a place: `stone_level(p)` (over a gap: the height a stone's foot counts from, so that it stands level with the road), `stone_spot(p, wall)` (it clicks into its place, or `"no"`: why not), `stands_on(stone)` (somebody stands on it, so it stays). `lv.gifts.stone_between(a, b)`: what stands between two points. Arrows stop at stones, enemies do not see through them. Example: slice/extras/stone_gap.gd; check: `tools/check.sh stone:test_stone`.

### A road and the people who walk on it (extra `wounded_road`, The Road of the Wounded)
Eight wounded walk one behind the other by themselves; he only makes the way. Everything is told in metres along the road (`s`): `way`, `parts` [from, to, up] (gaps n x 1.9 m), `slabs` (a loose block, level on a Middle stone), `chutes` (boulders; a wall set aslant turns one along the road into the barrier at `wall`), `fire` (archers `at`; walls stand beside the road), `roofs`, `halts`, `torrents`, `grows`, `rest` (thanks), `people`. Recipe: tools/levels/rework/road_wounded.py; its `at(s, l, y)` gives the place. Extra `road_mark` (`s`, `who` back|front) is done when the last or first has passed a place: for scenes and `solve` steps.
Measures that must hold: closed up they stand on exactly four stones (0.85 m apart), so a gap of any length is crossed with five; under arrows they press together (0.70 m) so that all fit behind one wall of 5.7 m; landings are at least 8.5 m; over a gap a stone counts from the near bank, so the far bank is never lower.
`yards` = level ground to fight on beside the road; `raids` {fight step: how many rakshasas go for the wounded at once}: struck ones lie down until he holds [s_interact] beside them, the row waits; nobody struck = healing. An arrow parried back kills its bowman. `parapets`, `ramparts` = low walls on the valley side, Lanka's wall on the hill.
Robot with real buttons, the whole level in one go: `tools/check.sh road:rw_road_2` (about 4 minutes; `road:rw_road_1` = Hanuman's flight). Pieces: `EXTRA="--blocky old-world log from=raid_3 to=raid_4"`. Pictures of real play (needs mesa-vulkan-drivers from apt): `tools/road_pics.sh 8 raid_3 raid_4`, about 20 s a picture. It is quick because 3D is switched off between two pictures (`disable_3d`).

### Which moves he has here (`limits`): no puzzle can be passed by (Reddy, 30 December)
Reddy: "Make sure player can't circumvent the levels using Angada's movement or treehopping or climbing or dashing." In open country everything is free. In a puzzle, a gate's throat or a side view the place takes what would spoil it.
- `"limits": [{"at": [x, z], "wide": 14 (or "half": [across, deep], "yaw"; or no place: the whole level), "off": ["double", "dash", "climb", "trees", "power"], "why": "The rock is wet and smooth here", "when": [facts], "until": [facts]}]`. A camera area can carry `"off"` and `"why"` itself; it always takes climbing unless it says `"climb": true`.
- The strip at the foot of the screen shows by itself which moves he has, with the right buttons, while he crosses the first tenth of the place, and again for a moment when he tries one that is off. Nothing to write for it but `why`: one short, plain sentence.
- Every limit needs a reason one can see in the place: wet smooth stone, no trees, a low roof, a load in his arms. Take as little as possible, never two reasons at once, and solve it with the land first. A dash is never taken in a fight.
- Say with `"keeps": [{"id": "dam", "at": [x, z]}]` which places nobody may reach before the puzzle is solved. `tools/check.sh shut:<level id>` tries run, jump, double jump, dash, climbing, treetops and the power of the level (its rough reach; a raised stone and a double jump make 7.5 m) and prints the way round. A level is finished only when it finds none.
- In code: `lv.limits.has("double")`, `lv.limits.off_at(place)`. slice/limits.gd.

### The way, its borders and who leads on (Reddy, 1 January: "limit angada in just randomly going off the path ... open world magic where it makes more sense"; "it should still direct the player to go in a particular direction")
- `slice/wayside.gd` reads the way out of the level's own file: trail, climbs, steps, camps, lamps, finds, extras (words with places: `SPOTS`). A new fight or find is inside by itself if it has an `"at"` (or area, marks, path...). Nobody draws a border.
- `slice/wayside.json`, one line for each level: `kind` led, both or open (a note only), `wide` = free metres beside the way (led 10, both 12, open 22; 0: no border, closed by its own walls), `open`: [[x, z, radius]] more free land, `also`: [[x, z, r]] a place it did not find, `look`: thorn, garden, rock, shore, dead (else from the realm), `leads`: false = nobody goes ahead, `river`: true = the drawn river is the way.
- `slice/border.gd` draws it: granite, thorns, driftwood, dead wood; low on the south to east side. `held` stops him softly in it; treetops past it are closed, except trees that the file names within 20 m of the way.
- He is held only where something one can see stands (`SliceWayside.bars`, filled by `bar()`): in a strip of about three metres stone stands by stone or bush by bush, a reef goes on in the shallows, behind a house the line goes round it. Where nothing can stand he walks through. Never put a stop there without a thing to see.
- `slice/leader.gd`: on the way to the goal on the screen the first companion goes ahead and waits; where Angada is alone a golden bird does. Not in fights, scenes, hiding, near the goal (15 m).
- Checks: `tools/check.sh stray:<level id>` (empty land he can reach, and steps outside the border), `shut:<level id>`. The option `--no-border` of the game plays without it, to compare.

### By the sea: Saagara's wave, floating stones, a road that grows (chapter 8; example: rw_smallest_builder)
- `"land_look": {"water": "sea", "side": "z", "back": 237}`: the shore lies that many metres inside the land; what lies beyond is sea. Extra `shoals` raises sandbanks out of it (`list` `[[x, z, half wide, half long, metres above the water]]`, `free` keeps places bare).
- Extra `ocean` is the power (its `floats` may be of `kind` stone, raft, wreck, shell). Extra `stones` is a stretch of bridge as a puzzle on a grid (`map`, letters at the top of slice/extras/stones.gd); make and prove maps with tools/levels/stones/find.cpp. An extra must not have the same id as the step it opens.
- Extra `long_road`: a bridge builds itself before his feet. `slow_walk`: somebody slow walks beside him and talks. `builders`: carriers, teams with a sledge, stacks of blocks, a quarry's face, rubble, shades. `names`, `quarry`.
- For Rama and the Ocean (example: rw_rama_ocean): `shore_land` dunes and a flat sea floor; `bird_posts` a bird that flies on until friends stand at its next places; `grass_bed` Rama lying, Lakshmana sitting by him; `shared_prayer` hold the button, others join one after another; `clear_beach` the sea draws back and comes again, people are led, carried in the arms or on the back to safe ground.
- For The Far Shore (example: rw_far_shore): `lanka_beach` sea floor, beach and a cliff with stairs, a dune and a crack; `on_shoulders` somebody rides on his shoulders and talks, waves to stand still in; `last_stones` a builder lays rows while he keeps arrows and swimmers off; `three_ways` he chooses one way, friends take the others. A boss without a ring: `"look": "open"` in tools/levels/bosses.py.
- Play a whole level with real buttons: `godot --headless --fixed-fps 60 -- --slice-tests part=play level=<id> --blocky old-world log`; `via=x,z@<step>` sends the robot elsewhere first; with `from=<step>` it proves nothing about the way there.
- A scene on a bridge needs `"floor": true`. Checks: `tools/check.sh stones:<id>` (add `EXTRA=rush` for one who only runs).

### A boss in the middle of a level, ledges on a wall
- `"boss": {..., "when": [facts]}`: he comes once these are true and Angada is near, and the level goes on when he falls; from then on `"camp:boss"` is true and a step may say `"after": "boss"`. His own moves: docs/BOSSES.md.
- Extra `gate_tower`: a temple front climbed from ledge to ledge in the side view (`ledges` `[u, floor, half width, "" | "cracked" | "head"]`, `throws`). Extra `fire_climb`: a fire that climbs behind him. An extra with `steps()` (places to stand) is climbed by the search robot too.

### The side view (`"look": "stage"`, use this one, never "side")
`{"look": "stage", "at": [x, z], "half": [length / 2, 3], "yaw": the way the camera looks, "shows": 20, "tall": 8}`. He and all who fight there stand on one line. One comes in and out only at its two ends; crossing it does not turn the picture. The picture goes along with him. Nothing tall grows between it and the camera. No free climbing.
- It needs a reason he can see: a ledge along a palace front, a gallery in a cliff, a bridge. Close both long sides with the building itself or a drop, so that the line is the only way there is. Its background is the finest thing in the level.
- Everything in it is a thing of that world: ledges are carved cornices, steps are broken pillars. No plain blocks. Each gap below 7 m across, each step below 3.5 m up; what only a power solves is clearly more.
- A pit seen from the side (the stepwell of The Forbidden Hill): `"cut": true`, `"between": [low, high]` with high a little under its rim, `"ends"` as large as its half length. Then the side view is on only while he is down in it, and the cut earth ends at its floor.
- `"look": "wall"`: square to a cliff or a tall front and up it with him, no line, climbing allowed.
- Example: slice/levels/test_parts.json; check: `tools/check.sh parts:test_parts`.

### Telling the player what to do (`lv.guide`, slice/guide.gd)

Say these every frame while they hold; they go away by themselves two frames later. Never explain a control only once.
- `lv.guide.hold("s_interact", "Keep holding", filled)`: a big button in a ring, for a button that must stay down. Show it from the first moment to the last. `press(button, words)` is the same for one push: only when it is time.
- `lv.guide.steps(["Hide", "Wait for the light", "Run"], now)`: a short list under the goal, the present step lit. The first time something new comes: every step. The second time: only what is new. The third: nearly nothing (`"help": 3, 2, 1` in the sun bastions).
- FOR A STEP OF A LEVEL WRITE NO CODE: its list stands in `slice/how.json`, `{level id: {step id: [lines]}}`, and is shown while the step is the present one (tasks/task.gd, `show_how`). A list that an extra shows itself comes first. A line is `{"say": words with [s_interact] and so on, ...}` with what ticks it (nothing: it stays to the end):
  `"when"`: facts; `"is"`: a sum asked of the level, `"its('pyre').stage >= 1"` (its = the extra with that id; also `by([x, z], r)`, `fact('done:first')`, `lv.hero...`); `"left"`: only so many pieces of a `solve` still wait. These may also become false again, and the list goes back. `"at": [x, z, r]` he was there, `"high": y` he stands above it, `"did": "s_gift"` pressed: these stay ticked, as does anything with `"once": true`. A line that is done ticks all before it.
  `"part": 1`: only the lines of the present part are on the screen; keep a part to four lines. `"if": sum`: a line that comes only while that is true, and is then the lit one. A god's power is always written "[s_gift], then [s_attack]" (or "then hold [s_attack]"): for a pad it is changed by itself.
  Shown only while the line is the lit one: `"spot": [[x, z] or a sum that gives a place, radius, words]`, the ring to stand in; `"ask": [button, words, "hold" or "press", sum when]`, the big button.
- `"teach": ["parry"]` in a level: its first fight teaches the parry by the hand to whoever has never parried (`ui/parry_lesson.gd`).
- `lv.guide.spot(place, radius, "Stand here")`: a marked ring on the ground; true while he stands in it.
- A mechanic with many places on the way gives `leads(flag)` or `next_on(step)` (see extras/roofs.gd), and the goal's sign goes ahead of him, one ledge at a time.
- A camera area with a `"behind"` view switches climbing OFF unless it says `"climb": True`. A level whose goal is up a wall needs it.
- Try it: `tools/newcomer.sh`, with `MORE="from=<step> patience=130"` for one step. It cannot leap over roofs. `walk` fails if the picture stays black for over 1.5 s.

**Does a line tick at the right moment?** Add `howlog` to any robot run (`EXTRA="--blocky old-world howlog" tools/check.sh walk:<level id>`): the log then has a `HOW <step>` line with the second each line ticked. `python3 tools/how_odd.py <logs>` names the odd ones; `howfrom=<step>` starts later.

**Can a player get to the end, and has he the power he needs?** `tools/check.sh honest:<level id>` (slice/tests/honest_tests.gd): the walk robot without its help, own health, real fights, nobody set down; it names every step it could not do (UNPROVEN) and goes on. Its hands for puzzles: slice/tests/robots/<level id>.gd, `STEPS` and `solve(robot, step)`. `tools/check.sh gifts:<level id>`: does the level itself give the god's power each step needs, also after a save is read? A robot must never grant itself a power.

**Can a player really do it?** The walk robot prints `NOT PLAYED` where it only calls a step solved. Each of those needs a robot that presses the real buttons until the step ends by itself: `part=own file=real_tests level=<id>` (`slice/tests/real_tests.gd`). In an extra, `other("x")` finds by KIND (`do`), never by `id`.

## Nothing floats, nothing sinks in (Reddy, 30 December: "pay attention to detail, everywhere in the game")
Nothing hangs above the ground or sinks into it, no pieces pass through each other, people stand on what they stand on and hold what they hold. Look at every place close up from the play camera before handing over: feet, hands, the foot of each wall on a slope, where roof meets pillar. On a slope carry foundations down (`up` negative on a block, or a plinth).

### Mechanics of one level (`extras`)
What only one level needs goes into its own file `slice/extras/<name>.gd`, which begins with `extends SliceExtra`; nobody edits level.gd for it. The level names it: `"extras": [{"do": "<name>", "id": "...", "at": [x, z], "opens": ["gate_1"], ...}]`, and all its lines are in `d`.
Order of calls: `first()` (defaults), `shape(world)` (change the ground), `plant()` and `keeps_clear(x, z)` (before the jungle grows), `begin()` (build), `tick(dt)`, `gifted(what, from, dir, reach)` (a god's power was used), `struck(hero, move)`, `again()` (he woke at a lamp), `memory()` and `recall()` (the save).
`finish()` says its part is done: what it `opens` hears of it (gates, doors, a step `solve` with that id), and `"extra:<id>"` is a fact for any `when`. Examples: slice/extras/stone_feet.gd.

### Great fires far away (extra `far_fires`; Reddy, 30 December: "epic fires but in the distance", like the beacons of Gondor)
Where he walks and fights the land stays green and easy to read; only the few fires the play needs are near. The great fire is far off.
One line: `{"do": "far_fires", "gap": 1.6, "fires": [{"at": [x, z], "size": 1.0, "lit": "tree:5", "out": "rows"}, ...]}`. The list is the
order in which they flare up, `gap` seconds apart. `lit` and `out`: "" (from the start; never), a step, camp or extra that is done, "boss"
(he is beaten), or a scene step and its picture ("tree:5" = from the sixth picture of step `tree` on). A fire takes the highest ground within
`seek` metres (90); `high` draws a ridge of that height under it, `y` sets its foot exactly. A dead fire leaves pale smoke (`dawn`, 0 to 1).
It costs little: flat pictures, one weak light from the fires' side (`light`), a few embers round him (`embers`). Keep fires 350 to 700 m out
(the country is drawn 720 m far, the camera sees 1100 m) and small: scale comes from layers, not from size. They are seen from low camera
areas, lookouts and scenes, hardly from the usual camera: so show them once from a height, in a slow scene picture turned away from the sun,
and let what he does put them out one by one. Pictures with all of them lit: add `far_fires=lit` to the arguments.
What makes them epic (31 December): a dark sky, hour `last_dark` ("Last of the night", in skies.json) for the picture that shows them, a lighter
hour only when the scene is over; each fire is a line of small fires along its ridge that spreads from the top to both sides; the smoke is a
wide torn cloud lit from below, and all smoke leans with one wind (`"wind": [x, z]`); the ridges are dark outlines against the glow. For
depth give the far fires a much higher ridge (`high` 125 to 165, `wide` 700) than the near ones (30 to 55), so that they stand behind and
above them, and make the nearest fire the biggest. Trap: an unlit colour of 0.1 already shows pale grey at night, so the ridge's colours
are a tenth of that; and the fires' one light must not light the air (`light_volumetric_fog_energy` 0).
### Carvings that wake in the light (`waking_carvings`, The Palace of Maya)
- `slice/extras/waking_carvings.gd`: people of stone asleep in niches. Light on one wakes it: it lifts its head, turns to gold, raises its flag (`opens`) and opens its own stone lotuses (`rows`). Without `"stays": true` it sleeps again when the light leaves, and its lotuses shut. `"by": "sun"`: the small sun within 6.5 m is enough; else the long ray must END on it (a ray that passes by does nothing).
- A niche is solid and stops the ray. Stand it 0.4 m inside the edge of the room, on the +x wall, `yaw` 270 (Reddy's rule on walls). Recipe that uses it: `tools/levels/rework/rw_c2_27_maya.py` (written in the level's own x, z); robot `_c2_27_maya` in `slice/tests/golden_tests.gd`: `tools/golden/par.sh rw_c2_27_maya ""`.
- `slice/extras/rock_temple.gd` (`"do": "rock_temple"`, `at`, `area`, `sky`): the temple cut from one rock in the open court. Its front looks to -x. While he stands inside `area` [x, z, half x, half z] the weather HOLDS the sky `sky` (daylight); outside, the level's own sky comes back. Ornament `rock` (size, seed, tint, `solid` false when it hangs overhead or lies past the floor): raw rock the masons left. Keep carved niches out of the last 20 m of a tunnel that ends in a low-camera view: the camera stands there.
- A step that is the LAST of a level ends the level the moment its flag goes up: keep a walking step after the last puzzle.
- `slice/extras/shadow_truth.gd` (`"do": "shadow_truth"`, `things`, `lamps`): only shadows tell the truth. Golden screens and trees that look alike; `"real": false` ones throw no shadow, have no body, let the long ray through, and melt when he or the ray touches them (`opens` raises a flag). Under the earth put a `lamp` BEHIND a row of screens: the shadows then fall towards him. Show one alone first (the screen across the way into the garden).
- A court under the open sky in a cave level: `"open_sky": [[x, z, half x, half z]]` in the level cuts the cave's roof and its hanging stones away there (`slice/vault.gd`).
- `bench` with `"opens": flag`: the flag goes up when he gets up again (the rest before "No hurry").
- Scenes of this level: `tools/stage/ch6_maya.py` (run it, then the recipe). The closing scene is the level's `epilogue`; it plays by itself when the guardian falls, because the boss is the last thing to do.

### The long ray, mirrors on wheels, false walls (`long_ray`, chapter 6)
- `slice/extras/long_ray.gd`, with `small_sun` in the same level. Its head lists every key: bronze `hands` he lays the sun into, `mirrors` (on a foot, or with `rail` and `stops`: he pushes them by walking against them, E turns them), sun `wheels` (`stay` seconds, `opens` a flag), false `walls`, black `pools`. The light's way is worked out from what stands there: land and solid boxes stop it, so check each ray with `do=still` (prints its corners as u, v, height).
- A light that comes along u or v turns by a quarter on a mirror whose normal is 0, 90, 180 or 270. Slanting ones: `{"from": [x, z, y], "to": [x, z, y]}`. The ray runs 1.85 m above the floor.
- Rows of lotuses with `"strong": true` open in the ray only; else he simply carries the small sun across.
- `dark_ones` has `walkers` (a round, a plate his stone body holds down, mirrors he turns away); `shades`: rakshasas who can be struck only where light falls; `bench`; `great_hall`: Laghu at his mirror, called from above.
- Try: `tools/golden/par.sh rw_c2_26_sun "from=s_court upto=s_aisle"`; pictures `tools/golden/pic.sh rw_c2_26_sun still "at=u,v;u,v" h=<hand number> m=<mirror>:<turn>:<place> flags=...` (4 GB each: two at a time at most).

### A city at peace (`rw_home_4`, Ayodhya; recipe `tools/levels/rework/home_4.py`)
- `"at_rest": true`: the mace stays on his back and no button draws it. `"town": true` with `courts`: no grass between the slabs, no plants in the river's bed. Hour `lamplight` (`sky`): dark enough for lamps, light enough to see faces.
- `city_ground`: even ground (`flat`) and a bank dug away under river steps (`river_steps`); give the building `ghat` its `"y"`, or the land is levelled over it.
- `free_lamps`: lamps to light or leave, far ones that wake, their mirror in the river; seven real lights, all else glows. `more`: `[x, metres up, z]` for buildings without lamps of their own.
- `street_life`: people with one common beat, strollers, chats heard once, two who walk ahead of him, food, a child, a dance, and `rest` (the night goes by). At most 26 bodies at once.
- `city_things`: well, oven, flag, throne, sweets.
- A scene on a floor above the ground takes `"up"`; `"room"`: so many metres round it the people of the street step aside. See it in its place: `--slice-tests part=scene level=rw_home_4 take=<step> each=1 watch`.
The Sage's Curse (tools/levels/rework/sages_curse.py) brought: `canyon` (a maze of beds between shale walls, from a list of ways; the signs water left), `river_stairs` (locks that rain fills: doors shut, leaves rise and lift him and `riders`, trunks drift), `dry_well`, `cistern`, `toy_boat`, `last_sip`, `dead_giant`, `dead_ring`. `SliceRiverStairs.dry("granite", lv)`: carved stone without moss, for dead land.

The Sleeping Asura (tools/levels/rework/sleeping_asura.py) brought: `ravine` (cliffs along a line; `sheer` in degrees keeps them too steep to climb; `prints` with "man" = a rim somebody can lie in), `sleeper` (a giant as hills that breathe), `giants_bed` (his shape pressed into the ground, fills with water during the fight), `last_walk` (he carries somebody home, lines by distance). Scene steps: `rest` = seconds after he could begin; a scene's `ask` is one button as a word, or a list of choices.

The Falling Water (tools/levels/rework/falling_water.py) brought: `living_wall` (bowls, lips, vines that wake; `bare` keeps plants off ground where a scene is played), `water_wheel` (falling or running water turns it; it winds a lift, with `landing` a fixed bridge at its upper stop, or a river gate, and roots can lift a `block` out of it), `river_home` (`weirs` hold the river until a gate is up, trunks from the dams swim, can be ridden and knock rakshasas over; every pool he reaches is where he goes on after a fall), `fish_stone` (a find that lives again later). Plants and tufts grow nowhere an extra says `no_grass`; an extra lists in `held` what rests on wood, not on the ground. Scenes know the `fx` "splash" and "rings"; a place `[x, y, z]` with y other than 0 is measured from the middle of the scene, with 0 he stands on the ground.

### Sita's ashoka grove (one place, used in chapters 3, 7, 8, 9 and 10)
- In a scene: `"set": "ashoka_grove:<hour>"`, hour day, evening, night, first_light or morning. It is a room of its own with its own sky, so it can be shown from the middle of any level. Places are metres from the foot of the great simshapa tree.
- In a level he walks through: `"extras": [{"do": "ashoka_grove", "id": "grove", "at": [x, z], "turn": 0, "lamps": 1, "room": 37}]` in realm `garden`; 72 m square, real trees to sit in, walls and gate. `lv.extras` ... `.grove.lit = 0..1` dims the lamps.
- Where things are (`PLACES` in `slice/theatre/ashoka_grove.gd`): Sita's seat `[1.5, 0, -1.9]`, the bark to lean on `[0.55, 0, -1.25]`, whoever speaks with her `[0, 0, -5]`, gate `[0, 0, -31]`, lotus tank `[14, 0, 3]`, pavilion `[0, 0, 23]`. Everything within 6 m of the tree is free. Good cameras: from `[-3, 1.5, -6]` to Sita; the first sight of the place from `[2, 2.6, -19]` to `[0, 3.2, 0]`.

### How every level begins and ends (Reddy, 30 Dec: "the level exit and entries are rough and poorly managed")

One piece does it for all levels, `slice/passage.gd`; a level needs nothing in its file.
- In: the picture opens from black in about a second while he walks the last 6 metres to `start`. The buttons are his from the first moment, and the stick takes him over at once. The picture is set once, under the black, and only draws back a little.
- Out: the last goal is done (the last task or the boss's fall). After a closing scene the picture stays closed: the scene goes dark, the closing words stand on black, and the land is not shown again. The closing words and the Om come, health, map and buttons go, he walks on, the picture closes ONCE in 1.6 s, and only on black come the closing film, the page with "Next", or the loading page. About 5 seconds in all.
- A level whose first task is a scene around the start has no walk in: the scene tells his coming.
- Where he comes from and goes to: in from the side away from his first goal, out the way he was going from the start. The ground is tried first: no wall, step, drop, water or edge of the land. Without room he stands, and the rest is the same.
- To say it yourself, in the level's file: `"passage": {"in": [x, z], "out": [x, z]}`, or `"walk": false` where walking makes no sense (a boat, a cell).
- A level must not end or begin any other way: no fade, card or `finished` of its own. `_end_card()` in level.gd is the one door out.
- Check: `tools/check.sh passage:<level id>` (says "NO ROOM" where he only stands). Film of several levels in a row through the real menus: `tools/passage_film.sh a,b,c`, pictures in shots/passage.
- Playing time: each stretch of play writes one line to `playing_time.csv` beside the folder "feedback": when, level, name, minutes played (no pause, menu or loading), finished or left, difficulty. Nothing is sent anywhere.

### A calm camera (Reddy, 30 Dec: "the camera movement was pretty nauseating ... breaks perspective too often")

A picture that turns often, fast or by itself makes people sick, and then they stop playing. What is known (Xbox Accessibility Guideline 117 and the comfort options of It Takes Two and Split Fiction): the player must be able to switch shake and automatic camera moves down; a turn nobody asked for is the worst kind; slow and eased is bearable, a short cut through black is better than a fast sweep; the horizon stays level; turning, tilting and zooming together is worse than any one of them.

Rules for every level. `tools/check.sh camera:<level id>` plays the level with the robot, lists every move of the picture and fails where a rule is broken; `python3 tools/camera_plan.py` lists the directions of all levels without starting the game.

1. One direction for a whole level, the usual one (`"yaw": 45`), wherever possible. An area that looks another way needs a reason one can name (a wall he climbs, a gallery seen from the side), and there are at most three turns in a level and one in two minutes.
   **Reddy, 31 Dec: "Camera angle switches at every place not necessary. They need to be peppered in where relevant only."** So a camera area (`views`) is only for a main puzzle that cannot be read or solved without it, or for one great moment of the level. Ordinary walks, small puzzles, fights and side places have the usual picture. A puzzle's area ends with it (`"when": ["!done:<step>"]`). If a level needs another picture in many places, give it ONE area for the whole level (The Waiting Fires, The Smallest Builder) and mark a puzzle inside it `"over": true`. After taking an area out: `tools/check.sh hidden:<level id>` (does stone hide him in the usual picture?).
   **Reddy, 1 Jan: "Don't do too many camera view transitions. Should be max 2/3 per level. We don't want to break immersion."** One view for the whole level; at most three others, for the greatest moments (the boss comes, the widest sight). Sub bosses, camps, stunned bosses, last blows, gates, tree drops and talks have none: the picture only comes nearer or goes back. An area that keeps the usual direction (`"yaw": 45, "lies": <its own>, "tilt": 46`) costs nothing. `tools/check.sh sights:<level id>` plays the level, counts, and fails at more than three; `views.gd` lets areas turn to three directions at most.
2. Areas beside each other look the same way. A road that runs north is still seen in the usual direction: `"yaw": 45, "lies": 0` (the area lies north to south, the camera looks as always). Let the areas touch, so the picture goes straight from one into the next.
3. Eight seconds of quiet between two turns, and never straight back. `views.gd` holds a change for 4 s (`SURE`).
4. No snapping. The game paces every flight by its size (`SliceViews.span`: 28 degrees a second of turn, 20 of tilt, eased at both ends), so `"secs"` can only make it slower. The check allows 50 degrees a second of turn and 40 of tilt at the fastest.
5. A turn of more than 100 degrees, a shot of something far away (the great door when a bar falls) and the way back from a talk that looked the other way are not flown with "Calm camera" on: the picture closes for a fifth of a second and opens on the new one.
6. Never a turn, a tilt and a zoom all at once at speed.
7. An ordinary blow never shakes or zooms the picture (`level.kick` below 0.2 only shakes the pad).
8. News from far away (a gate opens, a bar slides back) comes as words and a sound, not as a trip of the picture. The check says how often the picture closed to black, and why: rarely.
9. He never leaves the picture (`views.gd _keep`), and no roof stands between him and the camera on the way he takes: a hall belongs behind the road, not between road and camera (south-west of it).
10. In a boss's great moment the picture cuts there and comes back through black; it never swings round the two (`level.gd _lean_shot`, `_free_eye`).
11. The stick keeps its meaning until he lets go of it (`views.gd _keys`; `tools/check.sh views`).

"Calm camera" (settings, Comfort; on unless the player turns it off; `SliceViews.calm`) adds: no shake at all, no leaning in for a finisher, flights a quarter slower, the usual camera tilts at most 32 degrees a second for a cliff (34 for the picture as a whole, `level.gd _calm_aim`: in a leap he may slip from the middle for a moment), talks and lookouts give the picture back slowly. A boss's entrance and last blow have cameras of their own; there the check allows single cuts, but no swing and no two jumps within half a second.

### Nothing hides him, and the player's own small turn (Reddy, 30 Dec: "the flat 2d wall blocks angada completely ... give camera control to player")
- **Where a wall with rooms or a puzzle stands (Reddy, 30 Dec, after getting stuck in The Hall of Two Doors).** Take the top of the screen in the usual play view as north. Such a wall runs from west to north, behind the action, and its open face looks south-east, at the camera. Nothing tall stands on the line from south to east (between him and the camera, lower right): there it hides Angada, the way in and the way out. In the level's own directions (the usual camera stands in the south-west and looks north-east): the wall stands on the north side and opens to the south, and the south side stays low. Ways that run from north-east to south-east on the screen carry fights, tree hopping and small side finds, nothing that needs the camera to turn.
- A wide view from a high place (`slice/lookouts.gd`) opens only on a lookout the level names (`lookouts`; since 31 Dec no longer on every hill and roof), only while he stands or strolls (under 3 m a second), never where the usual camera looks down steeply beside a wall, and with "Calm camera" on the picture closes for a moment when he drops over an edge out of it or when the way back would tilt more than 58 degrees: it never flies after him there.
- A long talk at the start of a level: the first lines that give the task stay a talk, the rest are spoken on the way (extra `overheard`, `"when": ["done:t_<id>"]`), as in The Drowned Fort. No word of the script is cut.
- A building's open side faces the usual camera (it looks north-east, so fronts look west or south), and its way in is seen from where he comes: broad lit steps, paving that leads to them, the marker at their foot (a step `solve` with `"lead": true` points at `entry` until he has been there, then at the pieces).
- Whatever is built and stands between camera and him opens in a soft round window (`slice/veil.gd`, `veil_window.gdshaderinc`; in temple.gdshader, ornate.gdshader and all carved stone of `SliceMason`). A new shader for buildings includes it and calls `veil_open()`. Since 31 Dec it grows to 5.5 m when a wall, roof or lintel really stands before him: the wall sinks to a low stump and the whole room or court shows, foes too. Also in dressed stone (`SliceBronze.stone`), carved temple gates (`Carved`) and the mud huts. It is a help, no excuse: new walls still follow the rule below. Test: `tools/check.sh veil:rw_drowned_fort`; look at it with `tools/look_quick.sh` (it cuts short scenes that begin by themselves).
- The right stick (mouse: middle button held) turns the picture up to 30 degrees to each side and it drifts back (`slice/gaze.gd`). Off while a power is aimed, a foe is marked, in a fight, in a side view, in a scene; setting "Turn the camera a little" (Comfort). Test: `tools/one_test.sh twin rw_two_doors court=turn`.
- `limits` `"off": ["climb"]` now really stops climbing (before 30 Dec it was only shown on the strip). `"ledges"`: he does not pull himself up on an edge either, unless he is in a side view. A camera area may have `"between": [low, high]` and a stage `"ends"`: how far from its ends it takes him.
- WHERE A PUZZLE'S WALL STANDS (Reddy, 31 Dec, after he had to quit the old galleries): seen in the usual picture, with up as north, a long building or wall runs from WEST to NORTH (the upper left) and its open face looks SOUTH-EAST, at the camera. Never from south to east with the face to the north-west: then it stands between camera and him. In the level's own numbers (`screen(u, v)` in base.py: up is +x +z, right is -x +z) that is: the building lies on the +x side of the way, along z, front to -x. The right side of the picture, from north-east to south-east, is for fights, tree hopping and small side missions, without a camera twist.
- Nobody is shut in: `tools/one_test.sh twin rw_two_doors court=stuck` sets him down in tight places round the galleries and on both sides of all bars, before and after the galleries, and he must get 14 m away. Copy `_stuck()` for a new level with bars or a long building.
- Passing a puzzle by is tried with the real Angada: `tools/one_test.sh twin rw_two_doors court=by` (from 24 places round the galleries). `court=film shots` with a picture films the way in.
- `twin_gallery`: `"flip": true` is its mirror image (beginning at the other end), `"base"` its ground, a gate with `"back": false` gives way to nobody from behind.
### Ravana's hall (one place, used in chapters 7, 9 and 10)
- In a scene: `"set": "ravanas_hall:<hour>"`, night (torches and the moon) or day; `"ravanas_hall:night:empty"` leaves out the court along the pillars. Cues `doors` open its doors. Throne at +z, doors at -z; places (`PLACES` in `slice/theatre/ravanas_hall.gd`), metres from the middle of the floor: guest `[0, 0, 3]`, the king on his throne `[0, 2.71, 17]` with clip `Sitting_Idle`, the king come down `[0, 0, 7.4]`, his son and general `[3.4, 0, 8]` and `[-3.4, 0, 8]`, doors `[0, 0, -20]`. The seven steps begin at z 9.4 (0.25 m up, 0.55 m deep each). Free floor: x -5 to 5, z -20 to 9. Good cameras: from `[0, 2, -17]` to `[0, 5, 16]` (fov 62), from `[1.5, 3.6, 12.6]` to the throne `[0, 4.2, 17]`, from `[5.5, 4.5, 14.5]` over the whole court. Example: `slice/stories/scenes/ravanas_hall_look.json`.
- In a level he walks through: extra `throne_hall` (chapter 9, Ravana's Court).
- Ways over roofs: extra `roofs` (houses, ledges, sinking lamps, archers' windows, `garden` for what stands on a roof), bells: extra `alarm_bell`; all values at the top of the files. An extra stands at `ground(at)`: one that reckons in the land's own metres sets `position = Vector3.ZERO` in `begin()`.
The Sage's Curse (tools/levels/rework/sages_curse.py) brought: `canyon` (a maze of beds between shale walls, from a list of ways; the signs water left), `river_stairs` (locks that rain fills: doors shut, leaves rise and lift him and `riders`, trunks drift), `dry_well`, `cistern`, `toy_boat`, `last_sip`, `dead_giant`, `dead_ring`. `SliceRiverStairs.dry("granite", lv)`: carved stone without moss, for dead land.

The Falling Water (tools/levels/rework/falling_water.py) brought: `living_wall` (bowls, lips, vines that wake; `bare` keeps plants off ground where a scene is played), `water_wheel` (falling or running water turns it; it winds a lift, with `landing` a fixed bridge at its upper stop, or a river gate, and roots can lift a `block` out of it), `river_home` (`weirs` hold the river until a gate is up, trunks from the dams swim, can be ridden and knock rakshasas over; every pool he reaches is where he goes on after a fall), `fish_stone` (a find that lives again later). Plants and tufts grow nowhere an extra says `no_grass`; an extra lists in `held` what rests on wood, not on the ground. Scenes know the `fx` "splash" and "rings"; a place `[x, y, z]` with y other than 0 is measured from the middle of the scene, with 0 he stands on the ground.
### Carrying somebody, clefts, breaking stones, the great leap (made for Hanuman's Leap)
All keys stand at the top of each file in `slice/extras/`. Example with everything: `tools/levels/rework/hanumans_leap.py` and `leap_scenes.py`.
- `bearer`: people who cannot walk are carried in both arms. With them he walks, never over an edge (`mover.careful`, `SliceMover.sure`), and has only the moves the strip shows. `heavy: false` leaves one jump. `"sits": "still:<clip>"` holds the first picture of a clip.
- `clefts`: gaps in a way with slabs of rock: `stand` falls over when struck from behind, `slide` is drawn from one gap to the next. Alone he leaps over; with somebody in his arms he needs the slab. `rim`: no teeth of rock at the land's end by the sea.
- `breaking_stones`: rocks in the surf that crack and sink behind him; whoever falls is washed back.
- `great_leap`: a flight over the sea with a mountain that rises and a serpent mother; whoever the player is flies it. `sea_wonders.gd` builds what he meets, `rockwork.gd` slabs, stacks and columns of rock.
- Small ones: `giant` (somebody in his great size on a peak), `bird_on_ledge`, `feather` (a find that is given to somebody who is carried), `seat` (a stone to sit on).
- Checks: `tools/check.sh leap:rw_hanumans_leap` floods the land with every step that is possible with somebody in his arms, without and with the slabs. Pictures while the robot plays a puzzle: `--fixed-fps 60 -- --blocky old-world --slice-tests part=leap level=<id> film=<step> every=200` (shots/leap).
- A robot for the `solve` steps of one level: `slice/tests/robots/<level id>.gd`; `walk:<id>` calls it.

### Puzzle pieces (`pieces`) and camera areas (`views`)
`{"kind": "plate", "id": "piece1", "at": [x, z], "yaw": 180, "opens": ["piece2"], "stay": 0}`. Kinds and what each has besides, with the
usual values: `FIRST` in `slice/pieces.gd`.
- They set something off: plate, lever, sunstone (Surya), pillar (Indra, also through water), mill (Vayu), fire (Agni), spring, basin (`pours` clouds, `secs` each) and bed (`pace`) (Varuna; `thirsty`: rain alone is lost). A camp or any
  step can have `opens` too. They can be opened: gate, door, basin (fills), bed (a dry stream that runs; `to`, `wide`), root (grows to `to`, `high` metres up there), fire, spring (then a lid lies on it), chest, a camp (it is roused), a step of type `solve`.
- `needs`: "all" (usual) or "one" of what leads to it. `stay`: seconds it holds on, -1 for good. Gates and doors have their own `stay`.
- The Ocean: bay (`at` the middle of its shore, `yaw` from the sea to the land, `far`, `wide`, `low` how deep the water sinks, `secs`) and beast (`size`, `rings`, `blows`; on the sea floor inside a bay; on when the wave has freed it). How: `slice/bay.gd`; an example: `tools/builder_levels/sea_beasts.py`.
- Only looks or ground: mirror (`yaw`: where the light leaves, `step`), veil, smoke, block (`wide deep high up`: also hanging; `roof` true: not drawn while he is under it), boat (`to`), sign, dark, cave.
- Chest: `holds` {material: how many}. `gift` of the level: a god's name, and in the trial he has only that power ("" = all nine).
- `views`: `{"look": "side", "at", "half": [across, deep], "yaw": where the camera looks, "shows", "tilt", "high", "line", "follow", "cut", "secs", "when": facts, "over": it wins against a wider area around it, "lies": degrees the area itself is turned when the camera looks another way}`; `slice/views.gd`.
  side = 2D, still, he keeps to the line through `at`; above = like a map; behind = low, moves along. `cut`: all before the area is cut away, like a room cut open.
- In code: `lv.pieces.of(id)`, `.is_on(id)`, `.asked(id)`; `lv.views.right()` and `.ahead()` say what the keys mean. Check: `tools/check.sh pieces`.

### Ornate buildings (`slice/ornate*.gd`)
Great buildings are seen from everywhere: never set `visibility_range_end` on a building by hand, call `SliceGreat.stand(node, size, near)`; cut whole buildings with `great_mesh()`, not `mesh()`.
Never a plain block. `"buildings": [[kind, x, z, turn, size, {options}]]`; the front looks to -z at turn 0. Options for all: `stone` (sandstone, pale, granite, red, lanka = white marble and gold, marble, dark, cave, bronze, gold, wood), `up` (metres above the ground), `y` (exact height), `solid` false (looks only: you set the boxes).

| kind | options (usual value) | what it is |
|---|---|---|
| `pillared_hall` | bays [3, 2] of 4 m, high 5, floors 1, roof, open (no front pillars) | hall of carved pillars |
| `tower_front` | wide 18, door 6, floors 6, gaps | gate tower to climb from the front: ledges 3 m apart on one line (z = 0), a gap left and right in turn, figures under parasols between; the top at 24 m |
| `stepwell` | wide 26, deep 6, floors 6, shaft 6, missing [[floor, -1 or 1]], spouts [[floor, side]], crown | cut open towards -z; y = 0 is the basin, 3.2 m a floor. Dig the hole yourself |
| `rock_front` | wide 16, high 10, door [4, 5] | temple front against a cliff; the way in is 3 m deep |
| `carved_wall`, `rail`, `stair` | long 4 / long 4 / wide 4, high 2 | walls, balustrades, steps up towards +z |
| `town_house` | wide 8, deep 8, floors 2, high 3.4, seed 1..n | house with hanging balconies, lattices, parapet |
| `palace_front` | wide 34, deep 9, floors 3 | the king's house |
| `ghat` | long 8, steps 10, rise 0.28, run 0.62 | river steps down towards -z from y = 0, no seam side by side |
| `river_pavilion` | wide 3.6, high 3 | small domed roof on pillars |
| `statue` | high 3, who guardian, guardian2, maiden, maiden2, vanara, king | figure under a parasol he can stand on |
| `bronze_hands` | high 2.6 | bronze woman who holds out open hands, rays behind her; `.lamps[0]` = where the small sun lies |
| `mirror_foot` + `mirror_tall` | wide 1.7, high 2.7 (the same for both) | tall bronze mirror; put the second as a node of its own and turn it. Its face: `SliceOrnateSun.mirror_face(options)` with `SliceOrnateSun.glass()`; `.lamps[0]` = where the ray strikes; it looks to -z |
| `golden_tree` | high 5, seed 1..n, leaves 12 | tree of gold, 15,000 triangles: few seeds, many places |
| `floor_slab` | wide 2, thick 0.35, stone marble | slab with a gilt lotus, top at 0; 2.02 m apart |
| `pillar_tall`, `lotus_open`, `lotus_bud` | high 5 / wide 2 | |

- In code: `SliceOrnate.cut(kind, options)` gives the carver: `.mesh()`, `.solids`, `.lamps` (places for small lamps), `.perches`, `.mouths` (where a spout spits). Material: `SliceOrnate.stone(stone, lv)`.
- The figures of a building are nodes of their own in the group `stone_figure`, metas `top` and `cracked`, so that a level can let the cracked ones fall.
- New shapes: SliceCarver (`ring` a moulding round a rectangle, `turned` a pillar, `strip`, `face`, `put` turns any mesh to stone) with the carved bands figures, elephants, geese, vine, kudu, petals, diamonds, jali, beads, dentils. Look at them alone: `slice/tests/look_studio.tscn -- show=tower`.

### An open field for a boss, ground that splits (made for Rama and Ravana)
`"low": true` in `slice/boss/grounds.json`: a knee-high edge instead of a ring with pillars. Extra `torn_field`: arrows that fall where a ring shows (they hurt both), and `cracks` ([[x, z], ...] each) that open at stage 5 and flare in turn; keys at the top of the file. For scenes: `litter`, `great_pyre`, `small_pyre`, `ring_fire`, `low_fire`, `broken_step` (`slice/theatre/field_things.gd`), and `"of_light": True` in the cast for somebody made of light.

### Falls, pools, bowls (`slice/water.gd`)
- `SliceWater.fall(lip, way, high, wide)`: a node; `lip` on the very edge of the cliff, `run` 0 to 1 turns it on and off. It brings spray, a boil at its foot and wet rock.
  ALWAYS give it the cliff's stone as fifth argument (`SliceBoulders.material(lv.ground_mask)`): then it brings its own mouth, a bed worn into the rock `back` (5) metres long with banks, rocks that part the water and a round worn edge; `open` true when a brook joins from behind, else it rises in a rock pool. `lip` = the edge at water height, about 0.3 m under the land around; the land may be flat there, the rock covers the join and can be walked on. Without the stone the top looks cut off.
- `SliceWater.pool(wide)`: a level sheet the ground cuts; move it up and down. `SliceWater.bowl(wide, rock_material, seed)`: a rock bowl with `level` 0 to 1.
- `SliceWater.stream(points, wide)` with `mat("stream.gdshader", "spring")` (set `long` and `full`): a brook along points; `over_land(lv, from, to)` finds them.
- Living and dead rock: `rock_alive` on any granite material or the ground: 0 dead grey shale, 1 as usual, 2 wet and mossy; `rock_life` (x, z, radius) makes it live inside a circle only.

### The sea, moving water, dangers, goods
- Sea in any kind of land: `land_look` with `water` sea or isle, `level`, `bed`, `sand` 0.35 (beach) or `cliff` true, `side` "-x", "x", "z", "-z"
  (`SliceSurround.sea()`). `stacks` `[x,z, radius, metres above the water]`: rocks in it.
- `tides` `{"when": [facts], "level", "secs"}` and `hazards` `{"kind": rocks|lightning|arrows|fire, "when", "area", "every", "dmg"}`. A fact `piece:<id>` is true
  while that puzzle piece is on, besides those at the end of `slice/story.gd` `_fact()`.
- `props` `[name from tasks/props.gd, x,z, turn in degrees, size]`; `garlands` also `{"at", "to", "up"}`; `courts` (paved, the first 4 show); `meadows`.
- Step `surge` with `"digs": true` digs its own arms of the sea across the whole land. Check: `tools/check.sh sea editor`.

### Steps (`tasks`)

All have `type`, `id`, `title`, `kicker`, `intro`, `goal`, `area` `[x,z,radius]`,
`entry` `[x,z]` (he wakes there after a fall), `main` (must be done to finish),
`after` (id of the step or camp before it), `done` `{title, lore}`, `gift`, and may
bring their own `guards`, `trees`, `rocks`, `hides`, `clear`, `fires`, `stakes`.

| `type` | He must | Its own keys |
|---|---|---|
| `reach` | get there | `up`: metres above the ground |
| `fight` | drive the guards out | `guards`, `more` `[[how few are left, [[kind,x,z],...], what is told], ...]`: others who come then (place them at a gate or behind a rise), `late` true: they appear only once the step before is done (use it when a quiet talk stands on the same ground) |
| `marks` | touch every mark | `marks` `[x,z,height]`, `what` garland, mango, scared, sleepers, dolphin (caught in a net in shallow water) or a prop; the full list is at the top of `slice/tasks/marks.gd`; `secs` (0: no hurry) |
| `chase` | bring the runner down | `kind`, `at`, `path`, `pace`, `blows`, `ambush` `[path point, kind, x,z]`, `says` |
| `escort` | bring somebody home | `name`, `look`, `at`, `path`, `hp`, `waves` `{at: path point, guards: [[kind,x,z]]}`, `asks`, `thanks` |
| `defend` | keep a thing whole | `what` lamp, campfire, banner, stone or hut (put a hut there yourself), `at`, `hp`, `every`, `waves` `[[[kind,x,z], ...], ...]` |
| `alike` | find the real one among false ones | `rounds` `[{at, sign, foes}]`, `look`; sign is `shadow`, `smoke` or `eyes` |
| `carry` | carry things to their places | `items`, `to` `[x,z,height]`, `what`, `makes` (pyre, steps, boat, fire, sea: living things that swim away, or nothing), `raised` (metres: each waits on a stone above the water), `fades`, `more`, `in_order`, `pace` |
| `gift` | pray, and be lent a god's power | `gives`: a name in `slice/gifts/gifts.json` |
| `line` | push a battle line forward | `from`, `to`, `kinds`, `most`, `need` |
| `flight` | fly through rings on wings | `rings` `[x,z,height]`, `foe`, `bolts` |
| `stand` | stand firm against strong men | `tries`, `who` `[[name, body, words]]` |
| `talk` | listen | `say` (id of a talk) or `lines` `[[who, words, seconds]]` |
| `sneak` | free captives unseen | `captives`, `guards`, `hides`, `drum`, `reinforce`, `cry`, `fury`: see `slice/missions/eight_watchers.json` |

Whoever fails may always try again at once. A step never ends the game.

---

## Part 4. For Claude (or any programmer)

**Making a level, start to finish**

1. Copy `mango_groves.json`; decide path, places, steps on paper.
2. `godot --headless -- --slice-map level=<id> from=x,z to=x,z scale=8` draws a
   plan in `shots/map.png`. Look at it before anything else.
3. `godot --headless -- --slice-tests part=plan level=<id>` reads it like the
   editor's Check. Mend everything that fails.
4. `godot --headless -- level=<id> --slice-story scene=spots box=x0,z0,x1,z1`
   finds flat, open spots for people who talk.
5. Let a robot play it: `slice/tests/task_tests.gd` (part=tasks) shows how;
   films: `--slice-tasks`, `--slice-editor`.
6. `level=<id>` on any command, or in the game's own start line, opens it.

**A new kind of thing to place:** an empty default in `SlicePlan.FIRST`, code that
reads `level.plan.d.<key>`, and in `slice/editor/things.gd` a line in `TOOLS`, in
`things()` and in `add()`. If the player must be able to reach it, a line in
`slice/plan_check.gd`.

**A new kind of step:** a script beside the others in `slice/tasks` that extends
`SliceTask`; its keys with defaults in `first()`; its name in `kinds()` in
`task.gd`. Then `_step()` and `_new_step()` in `things.gd`, `_task()` in
`plan_check.gd`, and a line in the table above. What must survive a save goes in
`memory()` and `recall()`.

**Rules that keep old levels and saves alive**

- Never reuse a key for another meaning. New keys get a default that changes
  nothing.
- Never rename the `id` of a lamp, camp or step in a level that was given out.
- The jungle is drawn from one line of luck: anything that draws a random number
  while it is planted moves every tree after it. After touching `level.gd`,
  compare: `godot --headless -- --slice-print to=/tmp/a.txt` before and after;
  the two files must be the same.

## Nothing floats, nothing sinks
Run `tools/check.sh floating:<level id>` (20 seconds) after every change to a level's things, and mend every line it prints:
- `HANGS`: a piece touches neither the ground nor anything that does. `BURIED`: a whole thing lies under the earth. `FEET`: somebody's soles are not on the floor.
- `NO FLOOR` (told, never a failure): he can stand there, but nothing fitting is drawn. Look at those inside your level, not at the far hills.
- What is meant to hang (a god's light, a floating stone of a story) gets `set_meta("hangs", true)` on itself or on what holds it.
- Feet: `SliceSoles` sets everybody's soles on what is drawn, from 0.35 m above to 1.1 m below the solid floor (`drawn.gd`). A solid block should still end where its picture ends; for the models in `slice/assets/build` run `godot --headless -s tools/fit_blocks.gd -- only=<kind>`.

## Bhakti, blessings and powers

`slice/devotion/path.json` holds the good deeds, the seven levels and every power of the
game, for all levels. A new deed or a changed number is a line there; `"built": false`
marks a power that is shown on the Bhakti page as still to come. Code tells it that a deed
was done with `level.devotion.deed(kind, what)`; the same `what` counts only once. A camp's
`"yields"` is how many of its last rakshasas may give up (2 unless said otherwise, 0: none).
Never change the names (ids) in that file: saved journeys use them.

## The levels of the main story (`tools/levels`)

The levels of the main path were written by short Python recipes, one file per chapter
(`ch1.py` ... `ch6.py`), with `kit.py` for everything they share and `bosses.py` for the
numbers of every boss. `python3 tools/levels/make.py [c5_ ...]` writes them to
`slice/levels` and `slice/stories`. A level changed by hand must be listed in `KEEP` in
`make.py`, or the next run overwrites it.

- `realm` picks the country: names in `slice/realms.json` (jungle, hills, garden, shore,
  isle, quarry, golden, lanka, field, bridge, cave). There: `paved` (1 paths of stone slabs,
  2 the whole ground), `slab` its colour, `dread` how strongly rakshasas change the light.
- `meadows` `[x, z, radius, bare]`: open ground with flowers in drifts.
- `gift`: the power he begins with.
- `number` is the place in the journey (1 to 100). A side level only needs a free number and
  joins the journey by itself (`slice/campaign.gd`).
- Temples: `L.temples((station, kind, size), ...)` finds room for them; all kinds are in
  `docs/TEMPLES.md`.
- A road across the sea (realm `bridge`, `slice/causeway.gd`): `land.road` `[[x, z, half width], ...]`
  is the only dry ground; blocks lie along both sides by themselves. `landfall`: beyond this z no
  blocks, there the coast begins. `land.grows` `{"from": [x, z], "to": z, "half": m, "while": step id}`:
  while that step is played, stones fly in and the road grows; keep fights off that piece.
- A flood (`tides`, read by `slice/events.gd`): each has `when`, `level`, `secs`, and `then`
  `[level, seconds]` for the way back. `silt` true: brown water that carries leaves and timber by.
- Bosses: `slice/boss/lord.gd` explains every key at its top. In a stage: `wears` gives him another
  body and weapons, `stays_him` holds Angada's hand for a moment (he faces somebody dear to him).
  `end` "hollow": the face breaks and nobody was behind it.
- Effects that appear in play must be known to `slice/warm.gd` or `slice/rehearsal.gd`, or the game
  stops for a moment when they first show. Never write a file in play: `SliceScribe.later()`. `bare`: he fights with his
  hands. `lends`: the one gift he holds in that stage. `slice/boss/giant.gd`: giants to climb.

Checks for one level: `-- --slice-tests part=plan level=<id>` (can everything be reached),
`part=walk level=<id>` (a robot plays it), `part=journey from=<id>` (from there to the end).
Is a boss fair: `-- --slice-boss level=<id> scene=fair skill=novice|usual|sharp seeds=1-3
every=9999 quick`; the last line says how it went.

## Great moments played by the people themselves

`"epilogue": {...}` closes a level after its boss or last step; a step of type
`scene` does the same in the middle. Both hold `at`, `turn`, a `cast` and a list
of `shots` (camera, who does what, words, sound, sky). Every key is explained at
the top of `slice/theatre/scene.gd`; `final()` in `tools/levels/ch5.py` is a full
example. `"duel": [x, z]` lets Rama and Ravana fight in chariots above that place.
To see one at once: `-- --slice-tests part=scene level=<id> [take=<step>]`; with a
screen it leaves pictures in `shots/scene`. `takes=a,b,c each=1 leap` with `--fixed-fps 24` draws only
what is kept: ten scenes in about ten minutes in the cloud.
New in a shot: `"waits": "Take his hand"` (the picture stays until the player does it), `"on_land": true`
(on a slope: heights counted from the ground looked at), `fx` `"splash"`, `do` ... `"arc": 5` (a leap that high).
The player's own figure can sit, kneel, give and speak in scenes too (`SliceManners.lend`). Name first in the
cast whoever another one's `"face"` means.

A closing film tells its moment FIRST and ONCE. No talk, done text, lore card,
end card or painted page of the same level may give it away or tell it again:
end the play just before it, and hand the lore card over with
`when=["stage:won"]`.

### What the Ashvins' twin can work (chapter 2; example tools/levels/rework/two_doors.py)
- extra `twin_works` (plate, shrine, wheel, gong, stand, great door), `twin_gallery` (two storeys for a side view), `twin_cart` (needs two to push), `twin_court` (carved walls round a court), `twin_grows` (his three steps). `SliceMason` (slice/extras/mason.gd) makes carved stone for any of them: box, turned, pillar, eave, tower, screen, lotus.
- One court at a time (Reddy got lost in a later court, 30 December): extra `twin_bars` `{"at": the gate, "runs": [[x0, z0, x1, z1]], "when": facts, "why": one plain sentence}` stands bronze bars round what is not yet his turn; they sink for good and the picture shows the gate. Nobody climbs, jumps or sends the twin through. Robot: `tools/one_test.sh twin rw_two_doors court=b`.
- WHEN A POWER GROWS AND A BUTTON CHANGES (Reddy, 30 Dec: it "should be made visible to the player"): `lv.gifts.grow(id, step, true, news)` shows a calm card low in the picture, `news = {"kicker", "button": an action of keys.gd, "does", "was" (struck out), "how": one sentence, "first": the word that ends it}` (`slice/gifts/gift_news.gd`). It stays 14 s or until he has done it once; until then the god's sign keeps a slow ring. Whoever makes the new deed happen calls `lv.gifts.news.used(word)` (powers.gd: "change_places", "twin_strike"; without "first" the power's own id, said whenever it is sent). Every god's power that grows inside a level uses this; `twin_grows` steps carry it as `"news"`. The strip of allowed moves goes above the god's sign when the two would meet (limits.gd, `hud.gift_edge`). Test: `court=news`.
- THE OCEAN LEADS HIM: `SliceOcean.lead(step id, goal, where, tip, metres)` changes the goal line of a step and shows the button close to the place; `asks = "wave"` says which of its three forms is meant, where pointing alone cannot tell. Examples: `_lead()` in chained.gd and makara.gd. `long_road` with `"alone": true` closes by itself, a row at a time.
- The screen says what the button does while the twin stands (powers.gd `label()`). `twin_grows` `"hints"`: for somebody who gets no further in a place, one plain hint after a minute, a clearer one 45 s later. A shrine draws a line of gold in the floor to each plate or wheel that holds its door; it glows while that holds. The twin does not tire while he waits in an unsolved court.
- A camera area "above" or "behind" needs `"line": false`, or he can only walk to the left and right in it; base.py `view` writes it.
- Robot with the real power: `tools/one_test.sh twin rw_two_doors court=1` (1, g, 2, 3, 4, or nothing for all). Pictures: `WAIT=75 tools/look_quick.sh <folder> <level> "x,z;x,z,height" usual,low 640x360`, then `tools/sheet.py`. A stage picture must begin at one of its ends.

## Music
A level gets its music by itself: calm by its `realm`, drums when it comes to a fight, more drums for the boss, the Om at every lamp. Only if a level needs something else, add its id to `levels` in `slice/music.json` (`calm`, `fight`, `boss`; `""` = silence, only the land is heard). While a great scene is played there is silence. Making or changing a piece: the skill `indian-music`.

## A river with a sailing boat
Example: `tools/levels/rework/river_sails.py` (The River of Sails). Everything on the river is placed by s (metres down it) and l (metres right of its middle): `river_way.py` in the recipe, `slice/river_way.gd` in the game. In the boat itself +x is LEFT, +z the bow.
- `river_boat`: the boat with sail, rowers and passengers. Wind on the sail drives it, wind from the side pushes it sideways. `rocks` [s, l, r], `fast` [[from, to, speed]] rapids, `berths` where it can lie, `oars_at` + `oars_by` the gate one passes only by calling the rowers. Whoever falls in is fished out.
- `river_gate`: a chain between stone drums, held down by the wheels in `by`. `hold` and `rise` seconds decide what haste can do; `eddy` and `back` push the boat away, so that speed alone does not carry it over.
- `river_quay`: `quays` (masonry, also weirs) and `isles`. `river_fog`: `banks`; a wind clears it, but not through a sail. `river_mark`: a condition is met when the boat passes s.
- Tests: `file=river_tests only=begin|chain|isle|weir|fog|lower|narrows|alone|rail|play`; `alone` = what must NOT work. Pictures: `only=shots "spots=60:sail,341:look"` with `--fixed-fps 20 --disable-render-loop`.
### A line that people hold (`hold_line`) and stones for ropes (`rope_stones`)

Both explained at the top of their files in `slice/extras/`; used in `tools/levels/rework/waking_1.py` and `waking_2.py`.
`hold_line`: a host runs, he takes one by the arm, a man holds only with his arms at rock or at another who holds.
`rope_stones` kind "wagon" is the small lesson, kind "giant" the fight. `looms` places take a third number: how much
higher he stands there (behind a wall). In a scene Angada who sits or bows is `{"look": "runner"}` under the id
`angada` (his double knows all movements; `"look": "angada"` is the player himself, who cannot sit; no look at all
leaves him out of the picture). One scene in pictures: `part=scene level=<id> take=<step> each=1 leap`.
A scene written in `tools/stage/ch<n>.py` comes into a level with `scene("rite_uncle", at=[x, z], turn=0, id=..., after=...)` from
`tools/levels/rework/scenes.py`; without a step's keys it is the epilogue (`"after"`: seconds until it begins). A picture with `ask` lets the
player choose a question, `back` leads to it again. `"extra:<id>:<word>"` as an effect calls `cue(word)` of an extra. In the real place:
`TAKE=<step> LAND=1 AT=x,z LEVEL=<id> tools/stage/look.sh 1 <scene>`.

### The great banyan of Nikumbhila (extra `great_banyan`)
Trunk, roots as pillars, black altar, leaves on the ground that move where somebody walks (`stir(at)`). `cue`: out, light, shake, shape, drop.
The unseen boss under it: `slice/boss/leaf_stalker.gd`, `tools/check.sh leaves:rw_rite_2`.

### Things that feed each other (extra `fed_posts`, chapter 10)
Posts, threads of smoke (`feeds`), a rolling fire wagon (`wagon`): a struck post stays dark only if nothing feeds it. A raised wall (step 3) clicks across a thread and cuts it, any stone holds the wagon. Example: tools/levels/rework/rite_2.py, whose `solve()` proves how many walls each ring needs. Check: `tools/check.sh posts:rw_rite_2`; in real time with the rakshasas on, time and lost life for each ring: `rings_live:rw_rite_2`.
## The two Kishkindha levels (Brother Against Brother, Farewell to Vali)

- One land for both: `tools/levels/rework/kishkindha.py` (`land`, `streets`; FIELD, ISLE, STEPS). Change it there, then run `brothers.py` and `farewell.py`.
- A scene step may play several files in a row: `"plays": ["gate_hall_1", "gate_hall_ask", ...]`. A shot with `"waits"` belongs to the player: `{"hold": words, "breaks": share}` is a button that is broken off, `{"walk": id, "way": [...]}` goes only while he walks (`slice/theatre/scene.gd`).
- `escort`: `"stops": [{"at": point of the path, "by": extra}]`: she waits there until that extra lets her go (`leads`, `holds_on`); `"child": true` a child on her arm.
- `allies`: `"until": facts`: goes home once nobody looks.
- Extras: `brothers`, `fallen_beam`, `shelter_cart`, `street_gate`, `wedged_rock` (all for the twin); `long_log` (two bearers), `kings_pyre`, `river_lamps`, `flower_place`. While something else holds his hands an extra sets `lv.loose.yoke` (his pace, under 1) and must set it back to 1.
- Robots: `tools/one_test.sh streets rw_brothers court=beam` (hall, beam, cart, gate, rock, twin, field), `tools/one_test.sh farewell rw_farewell court=log` (flowers, log, fire, lamps, scenes).

### A bay held at night, shadows, a boss of the sea (The Stolen Shadows, chapter 7)
- `landings` (keys at the top of slice/extras/landings.gd): he carries thorns, rock nets and oil from the camp to stakes on the way from the shore to the fire; boats land at night; then chains and burning boats. Each part is a `solve` step opened by a `flag` "f_<part>". The defences lie on the straight line from the landing place to the fire, on open ground, so nothing hides him.
- `shadows`: `teach` ("throw", "carry", "ring") shows the buttons and puts the sign on the next fire; `solve` is the robot's list; `who` in a watchman's line names his body.
- `seizer_reef`: a boss without a ring. Rocks out in the sea (`rocks`: `way`, `sea` = how far the water has risen when he stands there, `seats` where she rises), three steps, each with its own question. A fight that asks for more than blows sets `lv.hud.boss_goal = true`: the goal line stays beside the health bar.
- In a scene `"even": "land"` puts everybody on the height of the land in the middle: needed under a roof, else they stand on it.
- Test one part only: `EXTRA="--blocky old-world from=reef" tools/check.sh walk:<level id>`; the newcomer takes `from=` too. A camera area's `half` counts across and into the picture (with `yaw` 90: z first, then x); say `"climb": true` where he must pull himself up on something.

### Honey from crown to crown, bears who bend trees, a friendly pushing match (The Honey Grove, chapter 7)
Example `tools/levels/rework/honey_grove.py`; all keys at the top of `slice/extras/honey_grove.gd`.
- **Its `"at"` must be [0, 0]**, otherwise everything it draws stands elsewhere than it works. A crown's place is where he SITS; 7 to 11.5 m from one to the next.
- `parts`: one step each, in order, with the crowns that count, the mat where friends wait and `helps` (how much the screen explains). `store` = endless small combs for the bears; `leans` = a young tree that bends while its bear eats; `only` = a crown reached from that bent tree alone. A store tree stands to the side of the bend, so that the young tree can be reached upright and bent.
- In the great tree a small comb in his hand goes back by itself: his hands must be free for the great one.
- The recipe copies the scenes into the level: after `tools/stage/ch7_grove.py` run `honey_grove.py` again, or the old pictures stay.
- `clear`: circles without wild trees, for scenes and rings. A honey tree right on the straight way hides him: set it a step aside (`sight` tells).
- `stand` with `"merry": True` for a match among friends; the fourth entry of a `who` is `{"with", "with_id", "feint", "id"}`.
- A shot's `asks` with four entries has two buttons: the first goes on, the second plays the shot's `stays` and asks again.

## The Lamps of Ayodhya: quiet levels, the chariot, the end of the game
Five parts, `rw_home_1` to `_5`; recipes `tools/levels/rework/home_*.py`, scenes `tools/stage/ch11.py` (after changing a scene run it AND the level's recipe).
- **A quiet level:** `"at_rest": true` leaves the mace on his back and hides the blows on the screen. People, small talks, somebody who walks ahead, a place to sit: `extras/street_life.gd`; its rest with `"ends": true` lets him sit as long as he likes and then ends the part.
- **Flying over the land:** `extras/sky_deck.gd`. The deck is the level's ground, the small world lies 60 m below; each stop opens a "solve" step, sights are heard when he looks down there.
- **A country of lamps:** `extras/lamps_answer.gd` ("at", "yaw", "first": the hill that answers first, "rim": a row of small lamps at their feet); a scene begins it with fx `extra:<id>:go`. Any small flames: `extras/lamp_lights.gd`, all in one draw call.
- **A wide view from one place:** `"country": {"opens": {"at": [x, z], "yaw", "wide", "far"}}` keeps the hills low and nearly treeless there and sinks the ground to the river.
- **Things of the way home** (table, terrace, small house, standing chariot): `extras/home_things.gd`. The lamp a scene lights: `extras/great_lamp.gd` (`"opens_view"` keeps trees out of the view; `sees_over()` of any extra does that for the forest at the land's end).
- **The end of the game:** when the last file of the campaign is finished, `ui/last_words.gd` shows the names, then the home screen. Check: `godot --headless --fixed-fps 60 -- --slice-chain chain passage loading from=rw_home_5 count=1 last_words --blocky old-world` (add `skip` for an impatient hand).
- **Stills:** the robots in `slice/tests/robots/rw_home_*.gd` keep pictures of every shot when run with a screen and `part=walk level=<id> pics only=<step>`: shots/home/.


## A whole army

`slice/extras/host.gd`, an extra: thousands of soldiers drawn by the graphics card alone, only to be seen (they hit nobody, stop nobody,
and step aside for Angada and whoever fights him). Example: `tools/levels/rework/gates_of_lanka.py`, `HOST`. In the level's file:

    {"do": "host", "id": "host", "at": [0, 0], "plain": [x0, z0, x1, z1],   <- no trees there, also beyond the land's edge
     "troops": [{"id": "m1", "at": [-27, 2], "yaw": 0, "files": 16, "rows": 8, "gap": 1.45, "loose": 0.1, "flags": 1, "does": "stand",
                 "then": [{"when": ["done:pickets"], "at": [-27, 30], "does": "fight"}]}],
     "flights": [{"from": [x, z, height], "to": [x, z, height], "wide": 30, "over": 30, "n": 30, "what": "rock"}]}

- `at` is the middle of the front rank; the others stand behind it. `yaw` 0 looks to +z. A `then` whose facts hold sends them there, running.
- `does`: stand, ready, cheer, run, walk, fight, throw, shoot, lose. `who` / `foes`: bodies in `slice/assets/host`; with `foes` each has an
  enemy before him. `up`: the floor of a wall. `stream`: so many metres run again and again (people who pour past, or out of a gate).
- From code: `(lv.extras of class SliceHost).send("m1", {"at": [..], "does": "cheer"})`. In scenes they stay and go on moving.
- Ranks: `loose` 0.1, a crowd: 1. Blocks are 8 by 8 with two kinds each, so 64 men cost 2 drawing calls; use `files` and `rows` of 8, 16, 24.
- `opens` in `country` lowers the hills beyond the edge, so that the plain goes on. Low shows 50 % of them, Medium 85 %, High all.
- Everybody runs his own straight way with legs as fast as the ground goes by; who falls lies a while and gets up. Nobody appears or vanishes
  in the picture: give a troop `"comes": [x, z]` / `"leaves": [x, z]` (pairs also `foes_come`, `foes_leave`; `"foes_gone": true` when only the
  enemies run off). Without these it waits until nobody looks, or until a cut in a scene. A straight way must not lead through a wall or a moat.
- On a wall: `"up": "top"`, one troop for each length of wall. A `stream` must have both ends out of sight.
- ALWAYS run `tools/check.sh crowd:<level id>` afterwards (25 s): feet, slides, walls, jumps, who comes or goes in the picture.
- After a change of a person's body: `tools/host/make.sh`, then `godot --headless --import`.
- Pictures: `slice/tests/take_shots.gd`, words `eye x,y,z tx,ty,tz fov` and `bare`.
