# LEARNED DESIGN RULES (the living rulebook)

Read this before changing any level. Kept by the thread "Refine every level in order".
Every level goes through: **audit, fix, write the lesson here, upgrade the next level with it**.

Where a rule comes from:
**[Reddy]** decided, never overruled. **[Book]** The Level Design Book (book.leveldesignbook.com), in our words.
**[Measured]** taken from our own code or pictures. **[Try]** Claude's proposal, true only once Reddy has played it.

The book has no numbers for melee spacing, arena size, raised cameras, climbing or checkpoints. Those are ours to find.
Exceptions are allowed if the level file or the changelog says why.

## 0. What wins over everything [Reddy]

1. The Ramayana wins over any design rule. Pivotal moments stay close to the source, epic, never goofy.
2. Angada does not loot. Rewards are devotion, a tale, a view, a rescued person, a gift of the gods.
3. He can climb and go anywhere. No closed fight circles; only a boss confines him, for a story reason.
4. Crouch only on the button. No rings on the ground. No hint, marker or name that breaks words-and-menus rules.
5. The world is lush. It fades only where rakshasas are.

## 1. Our metrics [Measured]

| What | Number |
|---|---|
| Angada runs / crouches | 5.6 / 2.8 m/s |
| Usual camera | 12.1 m away, 49 degrees down |
| What it shows of the ground from Angada | 9 m up the screen, 13 m along a path to the upper right or upper left, 7 m to the side, 4 m toward the player |
| Before a camp that has not noticed him (new) | about 17 m away, 44 degrees, leaning up to 4 m toward the guards |
| Guards see him standing | warrior 13 m, brute 10, scout and sorcerer 16, archer 18 |
| Guards see him crouching | 4.5 to 8 m |
| They need to be sure | 0.55 s close by, 2.5 s at the limit of their sight, at normal quickness |
| Archer shoots from / sorcerer | 15 m / 11 m |
| Warning before a blow | scout 0.5 s, sorcerer 0.6, warrior 0.62, boss-size brute 0.7, brute 0.95, archer 1.05 |
| Striking at the same time | 2, in an alarmed mission 3 |

## 2. Seeing

- **R1. He sees them before they can see him.** [Book: door problem; Measured] The usual picture shows less ground than a guard sees, so a camp must be shown on the way in: the camera does it by itself from 27 m (`_look_ahead` in level.gd). Check: standing where the road enters, at least half the guards are in the picture.
- **R2. Nobody shoots from outside the picture.** [Measured] Archers and sorcerers walk into view first (`in_picture`). An archer may be posted anywhere, but he is no danger until he is seen.
- **R3. Lay roads along +z or +x.** [Measured] That is the diagonal of the screen, where he sees 13 m. A road toward the player (-x and -z together) shows 4 m: no enemy, pit or trap may be met on one.
- **R4. No leading lines and no landmark high in the sky.** [Book, Measured] This camera sees ground. Guide with fire, smoke, light on the ground, movement, enemies, a path.
- **R5. Dark guards never stand on dark or shadowed ash.** [Measured, open] In Fire in the Sacred Grove they are hard to find beneath trees. Post them in sun or by a fire.
- **R6. No big crown over the place from which a camp is first seen.** [Measured, open]

## 3. Fights

- **R7. Kinds in one fight:** 1 to teach, 2 usual, 3 for a hard one. More only for two sides in battle. [Book]
- **R8. The first fight of a kind of enemy has that kind and warriors, nothing else new.** [Try]
- **R9. Default camp:** guards visible and unaware, in posts 5 to 7 m apart, one or two walking; help arrives later from a side he can see, never behind him. [Book for the shape; the metres are ours]
- **R10. Small fight that always works:** 2 near, 1 archer who stays, 1 who comes late, flat ground to fall back on, and a way to climb up to the archer. [Book, from Undead Burg]
- **R11. A fight lasts 1 to 2 minutes** for a person, bosses 2 to 4. One or two falls are fine. [Book for the camps; bosses Try]
- **R12. Three ways to every camp, each with a price:** the road (fast, seen), leaves (slow, with open gaps), height (climb, exposed while climbing). [Book: circulation and stealth layout]
- **R13. Every weapon must work somewhere in the level:** open ground for the mace, a line for the spear, a high place for the sling, leaves for the silent way. If one always wins, change the ground, not the weapon. [Book]
- **R14. Things to throw lie at the edge of the fight,** 3 to 8 m from the middle, 4 to 6 a camp. [Try]

## 4. Teaching and rhythm

- **R15. Teach, test, twist, in different levels.** One new thing safely, then with a prompt under light pressure, then changed. [Book]
- **R16. At most three new things a level.** [Try] Fire in the Sacred Grove taught about a dozen and the levels after it hardly used them again.
- **R17. A thing taught comes back within three levels,** or it is not worth teaching. [Try]
- **R18. A trap is seen harmless before it is met hidden,** and never lies at the mouth of a fight. At most three kinds of trap a level. [Book for the first half]
- **R19. Loud, quiet, loud.** Never three loud steps in a row unless he starts the third himself. [Book]
- **R20. The hardest moment comes before the end of the game,** not in the last level. [Book]
- **R21. No walk of more than 10 seconds with nothing to see, find or decide.** [Try]

## 5. Ground

- **R22. One line says the shape of a level,** and two levels in a row never share one. [Book: parti]
- **R23. At most three heights in one place:** ground, ledge, crown or tower. [Book]
- **R24. A drop he cannot climb back quickly commits him** and saves walking back. [Book]
- **R25. Walls do not hold a climber,** so what holds him is a task, an alarm or a person, never a fence. [Our reading of the book]
- **R26. Hiding leaves always hide, other plants never pretend to.** Things between 0.5 and 1 m high look like cover and are not: avoid them near guards. [Book]
- **R27. A place off the road is seen from the road** (fire, stone, bird) and gives one thing worth the walk. [Book, Try]
- **R28. A lamp before anything hard,** at most 5 seconds from where he would fall. Fire in the Sacred Grove has it right: 4 s from lamp to boss. [Measured]

- **R29. What the words name is on the screen.** [Measured, studio review of all levels] No city, sea, crowd or person is spoken of that he cannot see. Check it by walking the level, not only by the scene test.

## Log: which level taught what

| Level | Lesson | Rules |
|---|---|---|
| 1, from file, robot and pictures; **Reddy has not played this version** | first camp not visible on arrival; two kinds in the very first fight; hidden pit at its mouth; five kinds of trap; four kinds in camp two | R1, R2, R7, R8, R16, R18 |
| all 46, studio review | the words speak of things that are not there | R29 |
