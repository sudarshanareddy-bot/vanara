extends SliceExtra
## Things that stand about in a glad city, each made here: "things": [[kind, x, z, turn, size], ...]
##   well     a round stone well with a carved rim, two posts, a roller and a jar on its rope
##   oven     a cook's oven of bricks, built rather high, with embers in its mouth and a pot beside it
##   flag     a tall pole with the saffron cloth of Rama's house
##   throne   a broad seat for two on a low step, a lotus wheel behind it, an umbrella over it
##   sweets   a low table with trays, garlands and jars

var _glow: Array[MeshInstance3D] = []


func first() -> Dictionary:
	return {"things": []}


func begin() -> void:
	for q in d.things:
		var n := Node3D.new()
		add_child(n)
		var up: float = lv.world.floor_at(Vector3(q[1], lv.height_at(q[1], q[2]) + 1.2, q[2]), 0.3, false).get("y", lv.height_at(q[1], q[2]))
		n.position = Vector3(q[1], up, q[2])
		n.rotation.y = deg_to_rad(q[3])
		var k: float = q[4] if q.size() > 4 else 1.0
		n.scale = Vector3.ONE * k
		var m := SliceMason.new()
		match q[0]:
			"well": _well(m); _solid(n, k, Vector3(0, 0, 0), Vector2(0.95, 0.95), 0.85)
			"oven": _oven(m, n); _solid(n, k, Vector3(0, 0, 0), Vector2(0.72, 0.72), 1.75)
			"flag": _flag(m, n, q); _solid(n, k, Vector3(0, 0, 0), Vector2(0.24, 0.24), 6.0)
			"throne":
				_throne(m)
				_solid(n, k, Vector3(0, 0, 0.15), Vector2(1.75, 1.15), 0.16)
				_solid(n, k, Vector3(0, 0, 0.25), Vector2(1.15, 0.45), 0.61)
			"sweets": _sweets(m, n); _solid(n, k, Vector3(0, 0, 0), Vector2(0.95, 0.42), 0.72)
		m.put(n)


func _solid(n: Node3D, k: float, mid: Vector3, half: Vector2, high: float) -> void:
	var p := n.transform * mid
	lv.world.add_box(Vector2(p.x, p.z), half * k, n.rotation.y, n.position.y - 0.4, n.position.y + high * k)


func _well(m: SliceMason) -> void:
	m.turned("pale", Vector3.ZERO, [[1.12, 0.0], [1.12, 0.12], [0.98, 0.16], [0.94, 0.62], [1.06, 0.68], [1.10, 0.76], [1.04, 0.84], [0.74, 0.84], [0.72, 0.30], [0.0, 0.30]], 20)
	m.ring("deep", Vector3(0, 0.40, 0), 0.97, 0.05)
	for s in [-1.0, 1.0]:
		m.turned("pale", Vector3(s * 0.98, 0.0, 0), [[0.17, 0.0], [0.17, 0.95], [0.12, 1.0], [0.11, 1.7], [0.18, 1.78], [0.18, 1.95], [0.06, 2.06], [0.0, 2.14]], 8)
	m.bar("wood", Vector3(-1.0, 1.72, 0), Vector3(1.0, 1.72, 0), 0.07, 8)
	m.bar("wood", Vector3(-0.22, 1.72, 0), Vector3(0.22, 1.72, 0), 0.12, 10)
	m.bar("wood", Vector3(0.0, 1.70, 0.11), Vector3(0.0, 1.0, 0.11), 0.014, 5)
	m.turned("bronze", Vector3(0, 0.72, 0.11), [[0.0, 0.0], [0.09, 0.01], [0.15, 0.09], [0.14, 0.17], [0.07, 0.23], [0.10, 0.28]], 12)


func _oven(m: SliceMason, n: Node3D) -> void:
	for i in 11: # courses of brick, each a little turned; the cook went on after he should have stopped
		var y := i * 0.15
		var r := 0.70 - 0.012 * i * i * 0.35
		for j in 11:
			var a := TAU * (j + 0.5 * (i % 2)) / 11.0
			if i < 4 and absf(wrapf(a - PI * 1.5, -PI, PI)) < 0.42: # its mouth, towards -z
				continue
			m.box("brick" if (i * 7 + j * 3) % 5 else "deep", Vector3(cos(a) * r, y, sin(a) * r), Vector3(0.36, 0.14, 0.17), 0.0, -a + PI * 0.5)
	m.turned("shade", Vector3.ZERO, [[0.60, 0.02], [0.52, 1.0], [0.28, 1.62], [0.0, 1.62]], 14)
	m.box("glow", Vector3(0, 0.05, -0.52), Vector3(0.34, 0.10, 0.12))
	m.box("wood", Vector3(0, 0.60, -0.70), Vector3(0.66, 0.09, 0.16))
	m.turned("bronze", Vector3(0.98, 0.0, -0.35), [[0.0, 0.0], [0.20, 0.02], [0.31, 0.16], [0.30, 0.30], [0.20, 0.38], [0.25, 0.43]], 14)
	for i in 5: # bricks he has not used yet
		m.box("brick", Vector3(-1.0 + 0.05 * (i % 2), 0.13 * (i / 2), -0.45 + 0.2 * (i % 2)), Vector3(0.36, 0.13, 0.17), 0.0, 0.2 * i)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.50, 0.18)
	l.light_energy = 0.9
	l.omni_range = 3.2
	l.position = Vector3(0, 0.45, -1.0)
	n.add_child(l)


func _flag(m: SliceMason, n: Node3D, q: Array) -> void:
	m.turned("pale", Vector3.ZERO, [[0.34, 0.0], [0.34, 0.16], [0.24, 0.20], [0.26, 0.42], [0.14, 0.50]], 8)
	m.turned("wood", Vector3(0, 0.4, 0), [[0.075, 0.0], [0.045, 6.6]], 8)
	m.turned("gold", Vector3(0, 7.0, 0), [[0.05, 0.0], [0.13, 0.08], [0.14, 0.20], [0.05, 0.30], [0.03, 0.42], [0.0, 0.56]], 10)
	var p := PlaneMesh.new()
	p.orientation = PlaneMesh.FACE_Z
	p.size = Vector2(2.2, 1.15)
	p.subdivide_width = 14
	p.subdivide_depth = 4
	var c := MeshInstance3D.new()
	c.mesh = p
	c.position = Vector3(1.12, 6.2, 0)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://slice/war_banner.gdshader")
	mat.set_shader_parameter("wide", 1.9)
	mat.set_shader_parameter("own", float(q[1]) * 1.7 + float(q[2]))
	c.material_override = mat
	c.extra_cull_margin = 1.0
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(c)


## Looks towards -z. The seat is 0.61 m above the floor, 0.45 above the step.
func _throne(m: SliceMason) -> void:
	m.box("pale", Vector3(0, 0, 0.15), Vector3(3.5, 0.10, 2.3))
	m.box("pale", Vector3(0, 0.10, 0.15), Vector3(3.3, 0.06, 2.1))
	m.box("gold", Vector3(0, 0.16, 0.25), Vector3(2.36, 0.08, 0.96), 0.04)
	m.box("wood", Vector3(0, 0.24, 0.25), Vector3(2.16, 0.24, 0.80))
	for i in 7:
		m.turned("gold", Vector3(-0.96 + i * 0.32, 0.24, -0.16), [[0.05, 0.0], [0.035, 0.05], [0.055, 0.12], [0.03, 0.18], [0.05, 0.24]], 8)
	m.box("gold", Vector3(0, 0.48, 0.25), Vector3(2.34, 0.05, 0.94))
	m.box("red", Vector3(0, 0.53, 0.25), Vector3(2.14, 0.08, 0.80), 0.05)
	for s in [-1.0, 1.0]: # sides
		m.box("gold", Vector3(s * 1.13, 0.53, 0.25), Vector3(0.10, 0.26, 0.86))
		m.turned("gold", Vector3(s * 1.13, 0.53, -0.18), [[0.07, 0.0], [0.05, 0.08], [0.08, 0.2], [0.10, 0.30], [0.05, 0.38], [0.0, 0.42]], 10)
		m.turned("gold", Vector3(s * 1.13, 0.53, 0.68), [[0.07, 0.0], [0.05, 0.4], [0.08, 0.9], [0.10, 1.02], [0.04, 1.12], [0.0, 1.24]], 10)
	m.box("wood", Vector3(0, 0.53, 0.70), Vector3(2.16, 0.72, 0.09))
	m.box("gold", Vector3(0, 1.25, 0.70), Vector3(2.30, 0.08, 0.13))
	m.at = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 1.62, 0.70)) # the sun of his house
	m.lotus("gold", Vector3.ZERO, 0.52, 16)
	m.at = Transform3D()
	m.bar("gold", Vector3(0, 0.5, 0.86), Vector3(0, 3.1, 0.86), 0.035, 8)
	m.turned("pale", Vector3(0, 2.95, 0.55), [[1.05, 0.0], [1.0, 0.10], [0.72, 0.30], [0.30, 0.42], [0.06, 0.46], [0.05, 0.60], [0.0, 0.66]], 20, 0.0, 0.0)
	m.ring("gold", Vector3(0, 2.96, 0.55), 1.05, 0.035, 24)
	m.bar("gold", Vector3(0, 3.0, 0.86), Vector3(0, 3.1, 0.55), 0.03, 6)


func _sweets(m: SliceMason, n: Node3D) -> void:
	m.box("wood", Vector3(0, 0.62, 0), Vector3(1.9, 0.07, 0.84))
	for x in [-0.82, 0.82]:
		for z in [-0.32, 0.32]:
			m.turned("wood", Vector3(x, 0, z), [[0.06, 0.0], [0.04, 0.1], [0.06, 0.5], [0.05, 0.62]], 8)
	m.box("red", Vector3(0, 0.40, -0.41), Vector3(1.86, 0.26, 0.02))
	for i in 3:
		m.turned("bronze", Vector3(-0.60 + i * 0.6, 0.69, 0.0), [[0.0, 0.0], [0.20, 0.0], [0.25, 0.035], [0.24, 0.045], [0.0, 0.03]], 16)
	var ball := SphereMesh.new()
	ball.radius = 0.038
	ball.height = 0.07
	ball.radial_segments = 8
	ball.rings = 4
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = ball
	mm.instance_count = 3 * 19
	var i := 0
	for t in 3: # a heap on each tray
		for layer in 3:
			var many: int = [11, 6, 2][layer]
			for j in many:
				var a := TAU * j / many + layer
				var r: float = [0.15, 0.085, 0.036][layer]
				mm.set_instance_transform(i, Transform3D(Basis(), Vector3(-0.60 + t * 0.6 + cos(a) * r, 0.755 + layer * 0.055, sin(a) * r)))
				mm.set_instance_color(i, [Color(0.93, 0.60, 0.18), Color(0.90, 0.84, 0.70), Color(0.70, 0.36, 0.14)][t])
				i += 1
	var o := MultiMeshInstance3D.new()
	o.multimesh = mm
	var c := StandardMaterial3D.new()
	c.vertex_color_use_as_albedo = true
	c.roughness = 0.6
	o.material_override = c
	n.add_child(o)
