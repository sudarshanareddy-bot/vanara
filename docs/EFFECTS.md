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

## A gift comes, grows, goes home (`gifts/gift_light.gd`, `gifts/mace_lines.gd`)
Each god in his own way, as the script tells it; quiet, no signs in the air, no fanfare.
- In a scene: `[seconds, "god:come", place, 1, "vayu"]` (place = over his hands; for ocean and vishvakarma the ground), `"god:grow"`, `"god:home"` (place = where the gift goes to: the cloud, the lamp, the water). They last until the shot ends.
- In play: `lv.gifts.grow(id, step)` shows it by itself (not when a save is read). `lv.gifts.go_home(id, to)` takes the gift away and leaves its line.
- The nine lines in the mace: there by chapter, of themselves. `SliceMaceLines.of(hero).light("indra", 1.0)`, or `"all"`; 0.0 puts it out. For Nine fathers: one after the other.
- Film: `one=come_vayu,grow_indra,home_agni low`; `one=lines mace`.

## Bosses and sorcerers (`boss/dread.gd`)
Colour: `SliceStreak.of_boss(plan)`; sorcerers `SliceDread.HEX`. `quake` + `shake` (ring on the ground), `lane` (fire, water, snakes, lightning by boss), `drag` (pull; away: storm), `veil` (turns to smoke), `called` (helpers), `false_one`, `comet`, `gathers`; `SliceShadowHand.reach`; `SliceHexBolt`. Only looks: who is hit is decided in lord.gd, arts.gd, demon.gd.
Film: `one=quake,lanes,spout,snakes,lightning,pull,storm,seize,veil,called,falseone,comet,hex`; the world: `one=burst_dust` (any kind), `bhakti,struck,falls,impact,plunge`.

## A memory in dots of paint (`fx/paint_memory.gd`), a trial of 31 Dec, in no level
Somebody who is no longer there gathers out of dots of paint that rise from the grass, stands there for a
moment while the whole picture is painted in dabs, and drifts apart again. Works for anybody with a body.
- Code: `var m := SlicePaintMemory.of(figure)`, then `m.come(secs)`, `m.world(1.0, secs)`, `m.go(secs)`.
- In a scene: cast `"hidden": true`, and `"fx": [[1.2, "memory:come", "vali", 8.6], [9.6, "memory:world", "vali", 2.6, 1.0]]`, later `[0.8, "memory:go", "vali", 6.5], [1.6, "memory:world", "vali", 3.0, 0.0]`.
- Example: `slice/stories/scenes/memory_of_vali.json`. Pictures: `tools/stage/memory_look.sh 5` (6 minutes, sheet `/tmp/look_memory_of_vali.jpg`); film: `tools/stage/memory_film.sh`.
- To tune: in `paint_dot.gdshader` `broad`, `fleck`, `kept`, `left` (flecks on a face hide it: keep `left` low); in `paint_world.gdshader` `dots`, `shows`.
- Traps: he throws no shadow while remembered. Building reads his whole mesh once (about 0.2 s for Vali's 150,000 points): call `come` during a cut or a still moment. The painted world lies under words and bars but over nothing else; one at a time.
