# QA: is a level good enough for Reddy?

Robots answer "can it be finished?". They never asked "is it any good, and does it make sense?".
Everything Reddy found on 1 January (an army that looks like a search party, low towers, signs that
point elsewhere than the map) passed every robot. This page is the second question. The skill
`level-review` runs it.

## The three gates, in order
| Gate | Who | Passes when |
|---|---|---|
| 1 It works | the building thread | `part=honest` wins it with nothing unproven; plan, shut, floating pass; `tools/fall_once.sh` (he falls once in every fight, then wins it) |
| 2 It is good | a reviewer who did NOT build it | scorecard below: no 0, story, goal and action at least 2, average 2.0, fun to play 8 or more |
| 3 Reddy | Reddy | only Reddy gives the AAA badge |

A score is given for what is ON THE PICTURES, never for what the notes, the code or the builder say is there.
No picture of it: the score is "not seen", and that is not a pass.

## How to review (about 15 minutes a level)
1. Read only the level's story lines: what should the player feel, and what is the biggest thing that happens here? Write it in one sentence BEFORE looking.
2. `tools/strip.sh <level id>`: a whole real run, one picture each 10 seconds of play. Scenes: the same with the word `pics`.
3. At EACH picture write what a player thinks, answering three questions: **What is my goal right now? Where do I go, and do sign, map and place agree? Why do I care?** "I don't know" is the finding.
4. Score. Every score under 3 names the picture that shows why.
5. Findings, worst first, to the thread that owns the level: picture, what a player thinks, what good would look like. Not how to code it.
6. After the mend: a new strip of the mended part. Only the reviewer closes a finding.

## Fun to play, 1 to 10 (Reddy, 1 January): the headline of every level
Given last, after the card, with one sentence of reason and THE ONE CHANGE that would raise it most.
Seven questions: variety? a surprise? does he feel strong? a real choice? tension, then rest? a payoff? or was I bored, and at which picture?
| 1 to 2 | 3 to 4 | 5 to 6 | 7 to 8 | 9 to 10 |
|---|---|---|---|---|
| broken or annoying | a chore: walk, press, walk | fine once, forgotten | I want the next level | I tell a friend about one moment |

- It is an ESTIMATE from pictures and facts by a reviewer who did not build it. Write "estimate" beside it. Feel of the controls, sound and speed are not in it.
- Reddy's own score replaces it, and moves the others: if Reddy's is two lower than ours, ours were too kind everywhere.
- Ceilings: any stop rule open = 4 at most; goal clarity 1 = 5 at most; action 1 in a level meant for fighting = 5 at most.
- The bar is 8 for every level (Reddy, 1 January). Under 8 it goes back to its thread, lowest first. Never raise a number to please.
- Yardstick: The Gates of Lanka in Night Build 2 = 2 (Reddy): no army, low towers, little action, few friends fighting, sign, map and place disagree.

## Combat and puzzle: 60 to 40 (Reddy, 1 January)
Of the time he plays, scenes not counted, about 60 percent is combat and 40 percent puzzle and climbing. `tools/mix.sh <level id> ...` (or `all`) measures it with a robot, a minute a level.
Combat = a foe awake within 18 m, a boss, a hunt, a fight step. Under 45 percent combat: fun to play is 6 at most, whatever else is good. Over 75: where is the puzzle?
Walking counts against both; over 30 s with nothing to fight, see or hear is a fault.
Quiet on purpose: Farewell to Vali, the last parts of The Lamps of Ayodhya; they still need something to do and a payoff.
Limits: the robot knows every answer and fights plainly, so a person's share can differ by ten points or so.

**A finding in one level is a question to all 35** (Reddy: "apply learnings from my feedback to every part of the game"): look for the same fault everywhere the same day, mend the cause in shared code if there is one. The short checklist for builders is /every-level.md in project memory.

## Scorecard (0 to 3)
| | 0 never reaches Reddy | 1 weak | 2 good | 3 the bar |
|---|---|---|---|---|
| Story and scale | contradicts the tale, or the size is absurd (an army of 50) | told in words only, the picture does not show it | the picture shows who, why and how big | one look tells it without a word |
| Goal clarity | sign, map and words point to different places, or no goal | goal named, place or button must be guessed | goal, place, button agree at every picture | he would know even with the signs off |
| Action | under 20 percent combat (not in a quiet level) | the same small fight again and again | 3 kinds of fight, foes of different kinds, allies really fight | each fight asks something new, grows to a peak |
| Boss and sub boss | cannot be beaten, or none where the tale has one | a circle, the same moves | own place, moves, answer; changes halfway | the boss is what people tell friends about |
| God's power | broken, or never used in its chapter | used once as a key | taught, tested, twisted, used in the fight | grows, and the finale needs all of it |
| Puzzle | can be walked round, or cannot be understood | one step, no thought | safe try, harder, twist | the "aha" comes from the world itself |
| Cutscenes | somebody floats, clips, is missing, black or empty picture | stiff, looks past the other, badly framed | people stand, look and act rightly | a face makes you feel it |
| Camera | Angada hidden, or the wall on the wrong side | turns quickly, goal behind him | calm, he and the danger in view | the picture is composed |
| Pace | over 60 s of nothing | flat: all the same strength | rises and rests | builds, rests, peak, breath |
| Payoff | ends without anything changing | a card says well done | the world visibly changes | the tale turns, he wants the next level |
| Look | boxes, bare ground, holes | thin, empty middle distance | full near, middle and far | he stops to look |

"Not in this level" is allowed for boss, power and puzzle, only if the plan of the level says so.

### Scale, measured (war levels)
An army is three layers in the SAME picture: near (10 to 20 who really fight), middle (ranks that move, 100 and more), far (banners, dust, fires to the horizon).
Count them in the picture. A wall or tower is at least 6 times a man's height, and its foot and top are both seen once. Friends outnumber foes near him when the tale says an army came.

## Stop rules: never reaches Reddy
1. Crash, black picture, a step that cannot be ended, lost save.
2. Anybody floating, clipping through another, missing, or standing in a T pose, in any scene.
3. Sign, map and place disagree, or the button needed is not on the screen.
4. Angada hidden by a building while he must act.
5. Rama, Sita, Lakshmana or Hanuman shown without dignity.
6. The picture contradicts the tale (size, place, who is there).
7. Any 0 on the scorecard.
An open stop: mend it, cut the part, or tell Reddy BEFORE the build that it is in there. Never silently.

Classes: **A** = a stop above. **B** = a player notices and it hurts. **C** = polish. In the last two hours only A is mended, and every mend gets its own new picture.

## Why each rule is here
Claims are the source's, the last column is our conclusion.

| Source | What it says | What we took |
|---|---|---|
| [Halo 3, NPR](https://www.npr.org/transcripts/14649338) | Testers were asked "what is your goal right now"; players often did not know; each new objective was then flashed on the screen | the first of the three questions |
| [Halo 3, Wired (a copy)](https://wirednews.pages.dev/2007/08/ff-halo-2) | about 600 players, 3,000 hours; where players were after half an hour showed "People were lost" | look at a whole run, not single places |
| [Valve, GDC 2006](https://cdn.fastly.steamstatic.com/apps/valve/2006/GDC2006_HL2DesignProcess.pdf) | no hints to testers; watch what they do NOT experience; worst problems first; stop when it is "no longer painful to watch"; at alpha only cut or use what exists | the reviewer gets no explanation; worst first; late rule |
| [Half-Life's design process](https://www.jmeiners.com/shamans/papers/art/half_life_design.pdf) | within a few seconds something happens; over 200 sessions; stretches without encounters were graphed; about 100 points from one session | the count of empty moments in `strip.sh` |
| [Valve, Faliszek](https://www.gamedeveloper.com/game-platforms/valve-s-faliszek-playtesters-aren-t-idiots-it-s-you) | "it's not their fault, it's our fault"; loved parts that fail are cut | the builder does not argue with a picture |
| [Naughty Dog, Uncharted 2](https://gamedeveloper.com/game-platforms/in-depth-how-planning-derailed-playtesting-redeemed-i-uncharted-2-i-) | 15 formal playtests in the last ten months; numbers coloured above or below target, then the films of the bad spots watched | numbers say where to look, pictures say why |
| [Guerrilla, Horizon Forbidden West](https://www.gamedeveloper.com/marketing/take-a-peek-inside-the-level-design-process-of-horizon-forbidden-west) | beat sheet from the story first; a section players rated poorly was largely cut | one sentence on the story before looking |
| [Remedy, Control](https://www.gamedeveloper.com/design/the-last-days-of-control) | players got lost with signs alone, so a map was added; obscure goals were reworded late | sign, map and place are one check |
| [Santa Monica, Valkyries](https://blog.playstation.com/2019/02/01/how-santa-monica-studio-created-god-of-wars-greatest-challenge/) | ask "What can this enemy make the player do?"; each boss has one theme; every attack has an answer | the Action and Boss rows |
| [Sucker Punch, landmarks](https://gamedeveloper.com/design/a-taxonomy-of-weenies-the-landmarks-that-define-i-ghost-of-tsushima-i-) | something calls the player every 30 seconds or less; tall landmarks over the skyline; trees cut away for the view | the Pace row, tall towers |
| [Nintendo, four steps](https://www.nintendolife.com/news/2015/03/video_nintendos_four_step_stage_design_is_why_you_love_super_mario_games_so_much) | safe try, danger, twist, conclusion | the Puzzle and Power rows |
| [Uncharted 2's pace, an outside analysis](https://gamedeveloper.com/design/charting-through-pacing-of-uncharted-2-part-1---pacing-principles) | strength 1 to 5 per chapter, up and down like a heartbeat | the Pace row |
| [Torn Banner, Chivalry 2](https://www.unrealengine.com/en-US/developer-interviews/chivalry-2-is-designed-to-make-you-feel-like-you-re-in-a-medieval-war) | a siege in stages (ram, village, castle), opened by a commander's speech | war levels move forward through stages |
| [Schnitzer, ex LucasArts and Pixar](https://gamedeveloper.com/art/how-to-build-a-better-cutscene) | look for confusing cuts, broken screen direction, continuity, the jump into and out of play | the Cutscenes row |
| [Microsoft's survey method](https://gamestudies.org/0501/davis_steury_pagulayan) | a score means something only beside another score | every level on the same card; the best of ours is the yardstick |

The numbers in "Scale, measured" and the pass marks are OURS, not from a source.
What this cannot do: no reviewer here is a person, and stills do not show feel, sound, speed or a jerk in a movement. Reddy's play beats any score; when Reddy finds what a score missed, the card is mended the same day.
