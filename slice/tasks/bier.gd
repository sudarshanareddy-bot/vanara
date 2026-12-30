class_name SliceBier
extends Node3D
## A king's pyre: sandalwood laid crosswise in even courses and, when it stands,
## he himself upon it, wrapped from head to foot in white with a golden hem, a garland
## of marigolds on his breast and the flowers his son gathered strewn over him.

const LOG := 0.11 ## half as thick as a piece of the wood
const COURSES := 5
const WHITE := Color(0.90, 0.87, 0.80)
const GOLD := Color(0.86, 0.60, 0.18)
const PETALS := [Color(0.98, 0.50, 0.06), Color(1.0, 0.72, 0.12), Color(0.95, 0.90, 0.80), Color(0.72, 0.10, 0.14)]

var _king: Node3D


## Lays the wood up to this share of the whole (0 to 1).
func build_up(share: float) -> void:
	for c in get_children():
		if c != _king:
			c.queue_free()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var up := ceili(COURSES * share)
	for k in COURSES:
		var along := k % 2 == 0 # the lowest and the highest lie the way he lies
		var many := 6 if along else 10
		for i in many:
			var cross := lerpf(-0.55, 0.55, i / float(many - 1)) if along else lerpf(-1.05, 1.05, i / float(many - 1))
			var thick := LOG * rng.randf_range(0.86, 1.08)
			var tone := rng.randf_range(0.75, 1.12)
			var slip := rng.randf_range(-0.06, 0.06)
			if k >= up:
				continue
			var m := MeshInstance3D.new()
			var cy := CylinderMesh.new()
			cy.top_radius = thick
			cy.bottom_radius = thick * 1.06
			cy.height = 2.5 if along else 1.45
			cy.radial_segments = 9
			m.mesh = cy
			m.material_override = _cloth(Color(0.42, 0.24, 0.13) * tone, 0.85)
			m.rotation = Vector3(0, 0, PI / 2) if along else Vector3(PI / 2, 0, 0)
			m.position = Vector3(slip, LOG + k * LOG * 1.9, cross) if along else Vector3(cross, LOG + k * LOG * 1.9, slip)
			add_child(m)


## He is laid on it. `quiet`: he already lies there when the journey goes on.
func lay_king(quiet := false) -> void:
	if _king:
		return
	_king = Node3D.new()
	add_child(_king)
	_king.position.y = LOG * 1.9 * COURSES + 0.02
	_king.add_child(_shroud())
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	# the garland lies round his neck and down to his waist
	for i in 46:
		var a := TAU * i / 46.0
		_flower(Vector3(0.42 - cos(a) * 0.40, 0.0, sin(a) * 0.20), 0.052, PETALS[i % 2], true)
	for i in 70:
		var x := rng.randf_range(-1.0, 1.0)
		_flower(Vector3(x, 0.0, rng.randf_range(-1.0, 1.0) * _half(x).x * 0.9), rng.randf_range(0.025, 0.045), PETALS[rng.randi() % 4], false)
	if not quiet:
		_king.scale = Vector3(1, 0.02, 1)
		_king.visible = false
		var t := create_tween()
		t.tween_interval(0.5)
		t.tween_callback(func() -> void: _king.visible = true)
		t.tween_property(_king, "scale", Vector3.ONE, 0.01)


## Half as wide and as high as he is, x metres from his middle; his head lies towards +x.
static func _half(x: float) -> Vector2:
	const AT := [[-1.10, 0.02, 0.03], [-1.08, 0.09, 0.09], [-1.04, 0.125, 0.135], [-0.98, 0.14, 0.155], [-0.88, 0.145, 0.13], [-0.55, 0.17, 0.125], [-0.42, 0.185, 0.135], [0.0, 0.225, 0.15],
		[0.12, 0.235, 0.155], [0.42, 0.29, 0.18], [0.62, 0.30, 0.17], [0.72, 0.20, 0.135], [0.79, 0.155, 0.125], [0.86, 0.155, 0.135], [0.94, 0.16, 0.142], [1.02, 0.152, 0.135], [1.08, 0.125, 0.112], [1.12, 0.085, 0.075], [1.14, 0.02, 0.03]]
	for i in AT.size() - 1:
		if x <= AT[i + 1][0]:
			var k := inverse_lerp(AT[i][0], AT[i + 1][0], maxf(x, AT[0][0]))
			return Vector2(lerpf(AT[i][1], AT[i + 1][1], k), lerpf(AT[i][2], AT[i + 1][2], k))
	return Vector2(0.02, 0.03)


func _flower(at: Vector3, r: float, c: Color, ball: bool) -> void:
	var h := _half(at.x)
	var side := clampf(at.z / maxf(h.x, 0.01), -1.0, 1.0)
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * (1.7 if ball else 0.8)
	s.radial_segments = 7
	s.rings = 4
	m.mesh = s
	m.material_override = _cloth(c, 0.9)
	m.position = Vector3(at.x, h.y * (1.0 + sqrt(1.0 - side * side)) + r * 0.3, at.z)
	_king.add_child(m)


## The cloth round him: folds run across, it is bound in three places, its hem is gold.
func _shroud() -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const LONG := 130
	const ROUND := 26
	var at := func(i: int, j: int) -> Vector3:
		var x := lerpf(-1.10, 1.14, i / float(LONG))
		var h := _half(x)
		var a := TAU * j / ROUND
		var fold := 1.0 + 0.030 * sin(x * 34.0 + 1.6 * sin(a * 2.0) + a) + 0.018 * sin(x * 71.0 - a * 3.0)
		for bound: float in [-0.72, -0.1, 0.72]:
			fold -= 0.10 * exp(-pow((x - bound) * 26.0, 2.0))
		return Vector3(x, maxf(0.0, h.y + h.y * sin(a) * fold), h.x * cos(a) * fold * (1.12 if sin(a) < -0.3 else 1.0))
	for i in LONG:
		for j in ROUND:
			var x := lerpf(-1.10, 1.14, (i + 0.5) / LONG)
			var gold := absf(x + 0.72) < 0.03 or absf(x + 0.1) < 0.03 or absf(x - 0.72) < 0.03 or absf(sin(TAU * (j + 0.5) / ROUND) - 0.05) < 0.13
			for q: Array in [[i, j], [i, j + 1], [i + 1, j], [i, j + 1], [i + 1, j + 1], [i + 1, j]]:
				st.set_color(GOLD if gold else WHITE)
				st.set_smooth_group(0)
				st.add_vertex(at.call(q[0], q[1]))
	st.index()
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mat := _cloth(Color.WHITE, 0.95)
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = mat
	return m


static func _cloth(c: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m
