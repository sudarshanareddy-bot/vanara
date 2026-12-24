# Vanara Blocky Test

A look trial, apart from the real game: faceted low-poly people and a bridge scene, built in code
on the skeleton and clips of v0.25.0. Our own designs; nothing taken from any bought pack.

- `people/shape.gd` facets, `people/figure.gd` people (table LOOK), `people/pose_mod.gd` poses, `people/props.gd` things held
- `world/land.gd` shore, sea, sky, bridge; `world/shore.gd` play and pictures (table SHOTS)
- Picture: `godot --rendering-driver vulkan --fixed-fps 24 --quit-after 14 res://world/shore.tscn -- shot=two out=/tmp/x.png` (two, run, face)
- One person: `res://tools/studio.tscn -- who=angada,rama clip=Idle yaw=20 pose=carry close=1 out=/tmp/x.png`
- The playable part (lift, lay, fight three rakshasas) is written but has only been started for 60 frames, not played or tested. No Windows export yet.
