class_name SliceGoldArc
extends RefCounted
## The paint of the band a swung weapon leaves: pale in its heart, its own colour around
## that, a dark rim (so that it shows on bright grass), and it tears into thin curved
## lines as it fades. The band itself is drawn by slice/arsenal.gd for Angada and by slice/streak.gd for everybody else.
## Gold is Angada, red is danger. Mesh: tint its colour; UV.x 0 at the fist, 1 at the head; UV.y metres along the way; COLOR.a its life, 1 to 0.

static var _mats := {}


## heart: how much of it is pale light, 0 to 1. Only the gada has it all.
static func paint(heart := 1.0, tint := SliceArsenal.GOLD) -> ShaderMaterial:
	var key := [heart, tint]
	if not _mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = preload("res://slice/gold_arc.gdshader")
		m.set_shader_parameter("heart_", heart)
		m.render_priority = -1 # a foe's white warning is drawn over it
		m.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b)) # not in the mesh: there a colour ends at 1
		_mats[key] = m
	return _mats[key]
