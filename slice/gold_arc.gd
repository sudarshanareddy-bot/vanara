class_name SliceGoldArc
extends RefCounted
## The paint of the broad golden band behind Angada's gada: pale in its heart, gold,
## a dark amber rim (so that it shows on bright grass), and it tears into thin curved
## lines as it fades. The band itself is drawn by slice/arsenal.gd.
## Mesh: UV.x 0 at the fist, 1 at the head; UV.y metres along the way; COLOR.a its life, 1 to 0.

static var _mat: ShaderMaterial


static func paint() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = preload("res://slice/gold_arc.gdshader")
		_mat.render_priority = -1 # a foe's white warning is drawn over it
	return _mat
