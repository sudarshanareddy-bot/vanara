class_name SliceBuildings
extends Node3D
## Temples and other built things: the model that is drawn, and the plain
## blocks that make it solid. Every block can be stood on and climbed.

const DIR := "res://slice/assets/build/"

## Solid blocks: [x, z, half width, half depth, bottom, top] in the model's own metres.
const KINDS := {
	"gopuram": {"tint": Color(0.95, 0.97, 0.97), "flat": Vector2(6.0, 5.0), "blocks": [
		[-2.4, -0.54, 1.66, 2.36, -2, 3.0], [2.47, -0.54, 1.57, 2.36, -2, 3.0], [0, -0.54, 4.04, 2.3, 3.0, 5.0],
		[0, -0.54, 3.7, 2.18, 5.0, 6.3], [0, -0.55, 3.4, 1.84, 6.3, 7.8], [0, -0.56, 3.06, 1.52, 7.8, 9.3],
		[0, -0.55, 2.63, 1.18, 9.3, 10.8], [0, -0.55, 2.2, 0.88, 10.8, 12.3], [-0.02, -0.54, 1.82, 0.52, 12.3, 13.6],
	]},
	"hall": {"tint": Color(0.95, 0.97, 0.97), "flat": Vector2(14.0, 7.5), "blocks": [
		[0, -0.1, 11.9, 5.5, -2, 0.5],
		[-9.7, -4.33, 0.45, 0.45, 0.5, 3.92], [-2.9, -4.33, 0.45, 0.45, 0.5, 3.92], [4.3, -4.33, 0.45, 0.45, 0.5, 3.92], [9.7, -4.33, 0.45, 0.45, 0.5, 3.92],
		[-9.7, 4.35, 0.45, 0.45, 0.5, 3.92], [-2.9, 4.35, 0.45, 0.45, 0.5, 3.92], [4.3, 4.35, 0.45, 0.45, 0.5, 3.92], [9.7, 4.35, 0.45, 0.45, 0.5, 3.92],
		[-9.7, 0.08, 0.45, 0.45, 0.5, 3.92], [9.7, 0.08, 0.45, 0.45, 0.5, 3.92],
		[0.1, -0.13, 3.8, 1.9, 0.5, 3.92], [0, 0.02, 10.65, 4.83, 3.92, 5.66],
		[0.19, -0.14, 3.85, 2.18, 5.66, 7.0], [0.19, -0.13, 3.5, 1.8, 7.0, 8.6], [0.19, -0.14, 3.0, 1.45, 8.6, 10.0],
		[0.19, -0.14, 2.5, 1.1, 10.0, 11.5], [0.2, -0.14, 2.05, 0.75, 11.5, 13.6],
	]},
}

## What stands where: kind, x, z, turn, size.
const PLACES := [
	["hall", 25.5, 27.0, 0.12, 0.9],
	["gopuram", 19.0, 60.0, -0.95, 0.95],
]

static var _mats := {}


## The ground is levelled for them before anything is built: [x, z, half width, half depth, turn].
static func footings() -> Array:
	var out := []
	for p in PLACES:
		var f: Vector2 = KINDS[p[0]].flat * float(p[4])
		out.append([p[1], p[2], f.x, f.y, p[3]])
	return out


func build(lv: SliceLevel) -> void:
	for p in PLACES:
		_raise(lv, p[0], Vector2(p[1], p[2]), p[3], p[4])


func _raise(lv: SliceLevel, kind: String, at: Vector2, turn: float, size: float) -> void:
	var y := lv.height_at(at.x, at.y)
	var n := (load(DIR + kind + ".glb") as PackedScene).instantiate() as Node3D
	n.position = Vector3(at.x, y, at.y)
	n.rotation.y = turn
	n.scale = Vector3.ONE * size
	add_child(n)
	for m: MeshInstance3D in SliceActor._all(n, "MeshInstance3D", []):
		m.visibility_range_end = 110.0
		for i in m.mesh.get_surface_count():
			m.set_surface_override_material(i, _stone(lv, m.mesh.surface_get_material(i), KINDS[kind]))
	for b in KINDS[kind].blocks:
		var c := at + Vector2(b[0], b[1]).rotated(-turn) * size
		lv.world.add_box(c, Vector2(b[2], b[3]) * size, turn, y + b[4] * size, y + b[5] * size)


func _stone(lv: SliceLevel, src: BaseMaterial3D, spec: Dictionary) -> ShaderMaterial:
	if _mats.has(src):
		return _mats[src]
	var m := ShaderMaterial.new()
	m.shader = load("res://slice/temple.gdshader")
	m.set_shader_parameter("albedo_tex", src.albedo_texture)
	if src.normal_texture:
		m.set_shader_parameter("normal_tex", src.normal_texture)
	m.set_shader_parameter("moss", lv._tex("mossy_rock/mossy_rock_diff_1k.jpg"))
	m.set_shader_parameter("patches", lv.ground_mask)
	m.set_shader_parameter("tint", spec.get("tint", Color.WHITE))
	m.set_shader_parameter("age", spec.get("age", 1.0))
	_mats[src] = m
	return m
