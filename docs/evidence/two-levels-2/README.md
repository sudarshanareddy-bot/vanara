# Vanara Two Levels 2 (version 0.60.0)

Built on Reddy's PC on 2 January 2027, 09:00, from commit f063e94d.
`C:\Home Projects\Vanara\Two Levels 2\Vanara Two Levels 2.exe`, 1,232,773,216 bytes,
sha256 `13d4eff98a87ca3079749de5ca741a9421b48761eb44a6389e7c89df44db25d8`.

| File | What it shows |
|---|---|
| 1-menu.jpg | The menu, taken from the running exe |
| 2-fire-grove-1 to 3 | Usual camera at 0,20; 0,26; -2,33 (`done=tree,t_meet`) |
| 3-two-doors-1 to 3 | Usual camera at 0,8; 2,60; 40,88 |
| 4-angada-close.jpg | Close camera at 0,8: the shadow starts at the soles |
| 5-first-minute.jpg | Fire in the Sacred Grove, after the opening scene |
| 6-road-fight.mp4 | 9.5 s, 12 pictures a second; the second band runs in about 3.4 s into the film |

All but the menu come from the finished exe's contents, run with the Godot program.
For the film the first hunters had 1 health and Angada's was kept full, so that the
second band comes in time. The real fight takes longer.

## Speed, 3440x1440, pictures a second

| Place | Setting | Two Levels 1 | Two Levels 2 average | lowest | card | drawings |
|---|---|---|---|---|---|---|
| Road fight | Medium | 69 | 64 | 61 | 14.4 ms | 783-818 |
| Road fight | High | 53 | 49 | 47.5 | 19.6 ms | 828-865 |
| Hall of Two Doors | Medium | 104 | 104 | 99.6 | | |
| Hall of Two Doors | High | 75 | 72 | 67.8 | | |

Two Levels 1's road fight on Medium: 13 ms on the card, 711 drawings.
Each reading is a 2-second average, measured with the editor program.

### What the lights of the three bonfires cost (finished exe's contents, run alone)

| Setting | Lights | Readings | Average | Card |
|---|---|---|---|---|
| Medium | on | 62.3, 65.7, 61.8, 67.2 | 64.3 | 14.3 ms |
| Medium | out | 63.2, 64.6, 63.0, 68.9 | 64.9 | 13.4 ms |
| High | on | 47.7, 50.4 | 49.1 | 19.5 ms |
| High | out | 50.2, 52.3 | 51.3 | 18.6 ms |

The lights cost about 1 ms on the card. Only the lights were put out: the fires,
logs and smoke were still drawn.

## Not shown

The golden twin with the god's sign: two tries, and in both the strip of moves was
still on screen, so the sign and its line were not drawn.
