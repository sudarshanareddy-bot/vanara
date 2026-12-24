# Vanara Blocky Test

A look trial, apart from the real game: faceted low-poly people and a bridge scene, built in code
on the skeleton and clips of v0.25.0. Our own designs; nothing taken from any bought pack.

- `people/shape.gd` facets, `people/figure.gd` people (table LOOK), `people/pose_mod.gd` poses, `people/props.gd` things held
- `world/land.gd` shore, sea, sky, bridge; `world/shore.gd` play and pictures (table SHOTS)
- Picture: `godot --rendering-driver vulkan --fixed-fps 24 --quit-after 14 res://world/shore.tscn -- shot=two out=/tmp/x.png` (two, run, face)
- One person: `res://tools/studio.tscn -- who=angada,rama clip=Idle yaw=20 pose=carry close=1 out=/tmp/x.png`
- The playable part (lift, lay, fight three rakshasas) is written but has only been started for 60 frames, not played or tested. No Windows export yet.

## Second try (24 Dec, after "goofy")
`tools/sculpt/angada.py` starts from the MakeHuman base mesh (CC0; base.obj, default.mhskel, default_weights.mhw and three
targets from github.com/makehumancommunity/makehuman, folder in env MH), adds a vanara face, cuts armour and cloth out of the
body's own surface, reduces to about 4,500 flat triangles, poses it and writes `people/angada.json`.
Pictures: `shot=solo` and `shot=solo_near`. One frozen pose only: it does not move yet.

## Third try

Angada matched to the look of the reference pictures, with our own design: head and hands are
built in few planes in `tools/sculpt/angada.py` (`ROWS` is the face), the body is cut to about
1,000 triangles, bare skin, gold breastplate, collar, bands and crown. `shore.gd` `_solo()` and
`_boulders()` hold the light, lens, sea, sand and stones of the `solo` and `solo_near` pictures.
Still one frozen pose, never animated.

## The polygonal skin on the real game (trial, on v0.30.0)

- `slice/poly/poly_skin.gd`: `PolySkin.dress(level)` turns every mesh of a loaded level into flat
  planes (about 6 s for the prologue). The game never calls it by itself.
- `slice/poly/poly_angada.gd`: the new Angada on the game's own skeleton. His mesh is written by
  `RIG=<repo>/slice/poly/angada_poly.json python angada.py out.json`.
- Before and after: `-- --slice-poly [only=near,hall2,shrine,gate] [size=1920x1080]`; a fight that
  plays itself: `--fixed-fps 24 -- --slice-autoplay secs=7 poly`.
- Needs hand work: peacock and other small thin animals, carved temples, banana and fern leaves,
  traps, shields and cloth pictures. Still as before: water, fire, distant tree pictures, peacock fans.

## Two looks (24 Dec)

- `PolySkin.mode`: "mixed" (people, animals, things, buildings, far country) or "full" (all; round crowns, soft ground, hanging roots).
- One picture: `-- --slice-poly one [mixed] cast only=group,tree,far`; film through the real buttons: `--fixed-fps 24 -- --slice-poly show poly [mixed] [light]`; boss cut: `-- --slice-poly boss poly mixed level=c5_78_kumbha`. Run with --headless to read what he does instead of drawing it.
- People: `WHO=rama RIG=<repo>/slice/poly/cast/rama.json python angada.py out.json` (table CAST); `EMPTY=1` and `<name>_bare.json` for the game's own companions and bosses. Women need two more MakeHuman targets (CC0): caucasian-female-young, female-young-averagemuscle-averageweight-idealproportions; Kumbhakarna, Jambavan and Ravana universal-male-young-maxmuscle-maxweight.
- Line-up: `godot res://slice/tests/poly_cast.tscn -- [who=rama,sita] out=/tmp/x.png`.
- Open: a round crown can hide Angada; the peacock keeps his old shape; carved temples are plain.

## Scenes of the story

`slice/poly/scenes/`: `stage.gd` (light, sky, solid clouds, sea, speckled stones, people posed bone by
bone), `bridge.tscn` (the building of the bridge) `duel.tscn` (`who=ravana` or `who=kumbhakarna`) and
`grove.tscn` (Sita in the ashoka grove). `green.gd` makes the plants that move in the wind.

    godot --rendering-driver vulkan --windowed --resolution 1280x720 res://slice/poly/scenes/duel.tscn -- who=ravana out=/tmp/x.png

`at=2.5` picks the moment. `film=1 out=<folder> from=0 to=4` writes 24 pictures a second. `cut=` picks the
camera: bridge `wide|hanuman|left|brothers|far`, duel `wide|rama|giant|giant2`, grove `near`.
Arms and legs are solved each picture so that hands hold what they grip and feet stand on the ground;
a wrist bent past 62 degrees is reported as `WRIST`.

Heads and hands of people are cut from the MakeHuman sculpt (`tools/sculpt/human.py`; the face of each is
in `LOOK`). Besides the files above it needs the targets named there, from `makehuman/data/targets/`
(head, chin, cheek, eyes, eyebrows, nose, mouth, forehead, neck) in `/tmp/mh`.

People with both hands free or with a weapon of the scene's own are made with `EMPTY=1`
(`hanuman_empty.json`, `ravana_empty.json`, `kumbhakarna_empty.json`).
Light is kept to what play can carry: one sun with shadows, SSAO, 4x MSAA at full size, a few spots; no
SDFGI, SSIL, blur or thick fog. Triangles drawn, shadows included, before the plants were added: bridge 2.6 million, duels 0.3 million.
Speed on a real graphics card is not measured.

Cloth: `slice/poly/poly_cloth.gd`. `angada.py` writes which triangles are cloth and how firmly each corner
is held (`cloth` in the cast files); `PolyAngada.figure(who, clip, hands, true)` makes it move, `false`
leaves it on the bones (for a crowd). `live = true` lets it run in play. Skirts stay round both legs
together. `PolyCloth.wind` is the wind. `grove.tscn cut=walk` shows it best.
