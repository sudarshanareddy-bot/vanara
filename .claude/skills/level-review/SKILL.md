---
name: level-review
description: Scores a Vanara level as a player sees it, before it may reach Reddy. Use when a level, scene or build is finished or mended and somebody asks whether it is good enough, or to find what robots miss (story, scale, goals that mislead, empty stretches, floating people).
---

# Level review

Only for a level you did NOT build. Card, stop rules and reasons: `docs/QA.md` (read "How to review", "Fun to play", "Scorecard" and "Stop rules").

1. One sentence, before looking: what is the biggest thing that happens here in the tale, and what should the player feel?
2. `tools/mix.sh <id>`: combat and puzzle, goal 60 to 40. Then `WORDS=1 tools/strip.sh <id>` (about a minute): the facts of each moment. Look for the same task for many moments, the goal off screen, no foe near for 6 moments (60 s), few friends where an army should be.
3. `tools/strip.sh <id>`: the pictures, sheets of 12. Scenes: `tools/strip.sh <id> pics every=999`. Two runs at once at most.
4. At each picture: What is my goal right now? Where do I go, and do sign, map and place agree? Why do I care?
5. Score from the pictures only. Not on a picture = "not seen", never a pass.
6. "Fun to play" 1 to 10, an estimate: one sentence why, and the one change that would raise it most. Under 8 goes back. Reddy's own score replaces ours.
7. Worst first to the thread that owns the level: picture number, what a player thinks, what good looks like.
8. Mended? A new strip with `from=<step>`. You close it, not the builder.

Report: one line per level, `name | fun (estimate) | 11 scores | stops | the one thing to do next`.

Traps: the honest robot does not stumble like a person, so a good run is no proof of a clear goal. Some levels need their own robot (`PART=`, see project memory, prove-levels). Stills say nothing about movement, sound or speed: say so.
