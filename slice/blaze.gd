class_name SliceBlaze
extends MeshInstance3D
## The light of a great blow on the ground: one thin golden ring that runs out, and a
## circle of curved blades that rise and are gone in a third of a second.
##   SliceBlaze.at(level, where, 1.0)      false after it: the ring alone

const LASTS := 0.36

var _t := 0.0
static var _made := {}
static var _mat: ShaderMaterial


static func at(level: SliceLevel, where: Vector3, size: float, blades := true) -> void:
	var b := SliceBlaze.new()
	b.mesh = shape(blades)
	b.material_override = paint()
	b.cast_shadow = SHADOW_CASTING_SETTING_OFF
	level.add_child(b)
	var g := level.world.grad(where.x, where.z) if absf(level.height_at(where.x, where.z) - where.y) < 0.4 else Vector2.ZERO
	var up := Vector3(-g.x, 1.0, -g.y).normalized()
	b.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, randf() * TAU) * Basis.from_scale(Vector3.ONE * size), where + up * 0.07)
	b.set_instance_shader_parameter("age", 0.0)


func _process(dt: float) -> void:
	_t += dt / LASTS
	if _t >= 1.0:
		queue_free()
		return
	set_instance_shader_parameter("age", _t)


static func paint() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = preload("res://slice/blaze.gdshader")
		_mat.render_priority = -1
	return _mat


## UV.x across, UV.y along; COLOR.r 1 for a blade, 0 for the ring; COLOR.g its luck.
static func shape(blades := true) -> ArrayMesh:
	if _made.has(blades):
		return _made[blades]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quad := func(a: Array, b: Array, c: Color) -> void: # a, b: [left, right, along]
		for v in [[a, 0], [a, 1], [b, 1], [a, 0], [b, 1], [b, 0]]:
			st.set_color(c)
			st.set_uv(Vector2(v[1], v[0][2]))
			st.add_vertex(v[0][v[1]])
	for i in 56:
		var row := []
		for j in [i, i + 1]:
			var d := Vector3(cos(TAU * j / 56.0), 0, sin(TAU * j / 56.0))
			row.append([d * 0.9, d, j / 56.0])
		quad.call(row[0], row[1], Color(0, 0, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for k in (5 if blades else 0):
		var a0 := TAU * (k + rng.randf_range(-0.2, 0.2)) / 5.0
		var tall := rng.randf_range(0.8, 1.35)
		var turn := rng.randf_range(0.7, 1.0)
		var before := []
		for i in 13:
			var v := i / 12.0
			var a := a0 + turn * v
			var r := 0.95 + 0.5 * sin(v * PI * 0.55)
			var way := Vector3(cos(a), 0, sin(a))
			var mid := way * r + Vector3(0, tall * pow(v, 1.6), 0)
			var w := 0.15 * pow(sin(PI * clampf(v, 0.02, 0.98)), 0.8)
			var out := (way * 0.5 + Vector3.UP * 0.8).normalized() * w
			var row := [mid - out, mid + out, v]
			if i > 0:
				quad.call(before, row, Color(1, (k * 3 % 5) / 5.0, 0))
			before = row
	var made := st.commit()
	made.custom_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, 4, 8))
	_made[blades] = made
	return made
