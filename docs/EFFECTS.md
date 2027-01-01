# Effects: what is there and how to call it

Style (agreed 30 December): a pale heart, the full colour round it, a dark rim of the same colour, torn as it goes.
No smooth hoops, no white blots, no signs hanging in the air. Gold is Angada, red is danger, each boss his own colour
(`SliceStreak.BOSSES`). An effect never hides Angada or a warning, stays where it belongs and is gone cleanly.

## The gods' powers, step by step: `SliceWonder` (slice/gifts/wonder.gd)
They only show. What a power does stays in the level's extra. `lv` is the level, places are world positions.
What stays returns a node: move it, and call `end()` to let it go out. A callback at the end runs when it arrives.

| God | Step 1 | Step 2 | Step 3 |
|---|---|---|---|
| Ashvins | `twin_comes(lv, at, goes=false)` | `change_places(lv, a, b)` | `same_moment(lv, a, b)` |
| Indra | `bolt(lv, at, strength=1)` | `run(lv, [points], there)` along bronze or a channel; `live_water(lv, at, r, secs)` | `held_bolt(lv, on, where)` in the mace: `where` a place on the node or a Callable, e.g. `func(): return h.arsenal.hot_end()` |
| Vayu | `gust(lv, at, dir, far, arc=90)` | `lift(lv, at, high)` | `whirlwind(lv, at, r=2, high=6.5)` |
| Varuna | `cloud(lv, at, r=3.5, high=4.9, heavy=1)`; `.secs` = it rains out by itself | move that node | `cloud(..., r=9, high=12, heavy=1.6)` over the mountain |
| Surya | `SliceGlory.sun(lv, at, size, energy, far)`; `daybreak(lv, at, r)` where light lands | `SliceGlory.ray(lv, [points], secs)` from mirror to mirror | `truth(lv, at, r)`: light runs outward at 9 m a second; `untrue(lv, at, wide, high)` where something false comes apart |
| Agni | `fuse(lv, [points], speed=5, burns=1.6, there)`; `fireburst(lv, at, r)` | `call_fire(lv, from, hand, there)`, then `held_fire(lv, on, where, size)` | `fire_ring(lv, at, r=4, secs=6)`; it carries a light with shadows |
| Saagara | `splash(lv, at, size)`; the wave is in powers.gd | the tide is in powers.gd and bay.gd | `pillar(lv, at, r, high)`: `rise(y)`, `crown()` is the top; `drips(lv, at, wide, low)` under a stone that floats |
| Garuda | `warm_air(lv, at, r, high)` | `wing_beat(lv, at)` | `swoop(lv, from, to)`; `feathers(lv, at, many)` |
| Vishvakarma | `stone_rises(lv, at, wide, deep, yaw)` and the stone itself, `stone_block(lv, high, wide, deep)` with `set_glow(n, 1 to 0)` | the same, `stone_falls(lv, at, wide, high)` when it goes | the same with other sizes |

## The world answers a victory: `{"do": "world_answers", "id", "kind": "rain_returns", "when": ["done:<step>"], "at": [x, z], "r": 24}`
In a level's "extras" (`slice/extras/world_answers.gd`). "rain_returns" needs the sky to turn to rain with the same step (`"sky"`, `"changes"`).
One or two in a level, at the victory that matters, never at a small fight.

## Building new ones
- Brush strokes in the air or on the ground: `SliceFlow` (line, coil, lay). Many strokes are one draw call.
- Pieces: `SliceBits.of(node).throw(kind, n, at, {...})`. Soft kinds: `puff` (dust, smoke), `billow` (fire that ends as
  smoke), `flame` (a tongue); the colour of the last two is that of the fire. Hard ones: shard, leaf, drop, glow.
- Light or shadow that runs over the land: `SliceGround.spread(lv, at, r, colour, runs, stays)`.
- Lightning from a to b: `SliceBolt.strike`. A fire that stays: `SliceFx.fire`. All of them are prepared in slice/warm.gd.

## Looking at them
`xvfb-run godot --rendering-driver vulkan --resolution 480x270 --fixed-fps 24 -- --blocky old-world --slice-tests level=test_fx part=fx one=vayu,whirl step=3 night`
lays twelve pictures on one sheet in /tmp/fx. A name is a function `_do_<name>` in slice/tests/fx_film.gd.

## Meditation (`devotion/om_sign.gd`)
- The golden Om over his head: only while he meditates, of itself (`lv.devotion.calm`). Never place an Om on the ground or behind him. Picture from `tools/make_om.py`.
- Golden signs that belong with the Om (`slice/devotion/golden_sign.gd`, pictures from `tools/make_signs.py`): `SliceGoldenSign.appear(lv, kind, at, {ground, high})`, kind `lotus` (opens petal by petal, 6 s), `flame` (with a kolam that glows on the ground), `bell` (swings, a soft torn ripple), `conch` (a ring of light over the land). Rare by their own rule: three in a level at most, they wait while a fight is on (and give up after 20 s), and they move aside from Angada, the goal at the right and the words above and below. Of themselves: the flame at the first lamp he lights in a level and at one more (`SliceLamp.kindle`); the lotus when the level's great puzzle is solved, which is the task with `"sign": "lotus"` in the level's file or the one named in `GREAT`. Bell and conch are not placed anywhere yet. Prepared while loading (slice/warm.gd). The kolam and the ring are decals: they are not drawn by the simple renderer (gl_compatibility). To look at them: `look_studio.tscn -- show=signs [begin] [dark]`.

## A gift comes, grows, goes home (`gifts/gift_light.gd`, `gifts/mace_lines.gd`)
Each god in his own way, as the script tells it; quiet, no signs in the air, no fanfare.
- In a scene: `[seconds, "god:come", place, 1, "vayu"]` (place = over his hands; for ocean and vishvakarma the ground), `"god:grow"`, `"god:home"` (place = where the gift goes to: the cloud, the lamp, the water). They last until the shot ends.
- In play: `lv.gifts.grow(id, step)` shows it by itself (not when a save is read). `lv.gifts.go_home(id, to)` takes the gift away and leaves its line.
- The nine lines in the mace: there by chapter, of themselves. `SliceMaceLines.of(hero).light("indra", 1.0)`, or `"all"`; 0.0 puts it out. For Nine fathers: one after the other.
- Film: `one=come_vayu,grow_indra,home_agni low`; `one=lines mace`.

## Bosses and sorcerers (`boss/dread.gd`)
Colour: `SliceStreak.of_boss(plan)`; sorcerers `SliceDread.HEX`. `quake` + `shake` (ring on the ground), `lane` (fire, water, snakes, lightning by boss), `drag` (pull; away: storm), `veil` (turns to smoke), `called` (helpers), `false_one`, `comet`, `gathers`; `SliceShadowHand.reach`; `SliceHexBolt`. Only looks: who is hit is decided in lord.gd, arts.gd, demon.gd.
Film: `one=quake,lanes,spout,snakes,lightning,pull,storm,seize,veil,called,falseone,comet,hex`; the world: `one=burst_dust` (any kind), `bhakti,struck,falls,impact,plunge`.
