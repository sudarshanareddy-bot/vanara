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
