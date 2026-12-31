class_name SliceOpenShore
extends SliceAshokaGrove
## The shore of the southern ocean where the bears and vanaras come out of Maya's cave: a room of the theatre under its own
## bright sky ("set": "open_shore", slice/theatre/scene.gd). +z is the sea, without another side; the waves run up to z = SEA.
## Behind them (-z) rock, and the trees that were not in flower when they went in.

const SEA := 7.0
const LAND := 46.0
const FLOWERING := [[-6.5, -8.0, 7.6], [-1.2, -10.5, 8.8], [4.6, -8.6, 7.4], [-12.5, -9.5, 8.6], [10.5, -10.0, 8.4], [-8.0, -15.5, 9.4], [2.0, -16.5, 9.8], [15.5, -13.0, 9.0], [-18.5, -13.5, 9.2], [8.0, -17.5, 9.6]]


func build_set(level: SliceLevel, _hour: String) -> void:
	lv = level
	free = true
	_sand()
	_ocean()
	for t in FLOWERING:
		_tree(["k_mango", t[0], t[1], t[2]])
	_rocks()
	_growth()
	_sky(HOURS.day.merged({"high": 44, "from": 205, "top": [0.20, 0.46, 0.84], "edge": [0.72, 0.86, 0.95], "air": 0.0008}, true))
	env.volumetric_fog_enabled = false
	env.fog_density = 0.0009


func _tree(t: Array) -> void:
	var turn := _turn_of(t)
	lv._mm_load(t[0])
	var e: Dictionary = lv._mm[t[0]][0]
	var xf := _stand(t, turn)
	for part in e.parts:
		var m := MeshInstance3D.new()
		m.mesh = _still(part[0], t[0])
		m.transform = Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * (t[3] / e.h)), xf.origin) * part[1]
		m.set_meta("dressed", true)
		add_child(m)
	_flowers(t, turn)


## How high the sand lies: flat where they stand, down to the water, up to the trees.
static func _lies(x: float, z: float) -> float:
	var h := -smoothstep(4.5, 16.0, z) * 1.5
	h += smoothstep(-5.0, -14.0, z) * 0.9 + maxf(-z - 14.0, 0.0) * 0.16
	if absf(x) > 9.0 or z < -5.0:
		h += sin(x * 0.7 + z * 0.3) * 0.08 + sin(z * 1.1 - x * 0.4) * 0.06
	return h


func up(x: float, z: float) -> float:
	return _lies(x, z)


func _sand() -> void:
	for part in [[Color(0.80, 0.69, 0.50), -7.0, 30.0], [Color(0.24, 0.36, 0.13), -LAND, -7.0]]: # sand, and grass under the trees
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var x := -LAND * 1.6
		while x < LAND * 1.6:
			var z: float = part[1]
			while z < part[2]:
				var p := func(a: float, b: float) -> Vector3:
					var c := b
					if is_equal_approx(b, -7.0): # the grass ends in tongues, not in a line
						c += sin(a * 0.9) * 0.7 + sin(a * 2.3) * 0.3
					return Vector3(a, _lies(a, c), c)
				var q := [p.call(x, z), p.call(x + 1.0, z), p.call(x, z + 1.0), p.call(x + 1.0, z + 1.0)]
				for i in [0, 1, 2, 1, 3, 2]:
					st.add_vertex(q[i])
				z += 1.0
			x += 1.0
		st.generate_normals()
		st.set_material(SliceArsenal._mat(part[0], 0.95, 0.0))
		var m := MeshInstance3D.new()
		m.mesh = st.commit()
		m.set_meta("dressed", true)
		add_child(m)


func _ocean() -> void:
	var m := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2(420.0, 160.0)
	p.subdivide_width = 180
	p.subdivide_depth = 110
	m.mesh = p
	m.position = Vector3(0, -0.42, SEA - 3.0 + 80.0)
	var s := ShaderMaterial.new()
	s.shader = load("res://slice/theatre/open_shore_sea.gdshader")
	s.set_shader_parameter("beach", SEA)
	m.material_override = s
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.set_meta("dressed", true)
	add_child(m)


func _rocks() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 4
	for q in [[-13.0, 1.5, 2.6], [-15.0, 4.0, 3.4], [-12.4, 6.6, 1.5], [14.0, 0.5, 2.8], [16.5, 5.0, 3.6], [13.2, 8.0, 1.4], [-3.6, -13.0, 3.6], [6.6, -13.5, 3.2], [0.8, -14.0, 4.4]]:
		var b := SliceProps.make("stone")
		add_child(b)
		b.position = Vector3(q[0], _lies(q[0], q[1]) + q[2] * 0.12, q[1])
		b.scale = Vector3.ONE * q[2] * 1.7
		b.rotation = Vector3(r.randf() * 0.4, r.randf() * TAU, r.randf() * 0.4)


func _growth() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 9
	for kind in [["k_fern1", 46, 0.7], ["k_ixora", 34, 1.0], ["k_bush", 26, 1.2]]:
		var all := []
		for i in kind[1]:
			var x := r.randf_range(-20.0, 20.0)
			var z := r.randf_range(-15.0, -6.6)
			all.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * kind[2] * r.randf_range(0.7, 1.3)), Vector3(x, _lies(x, z) - 0.03, z)))
		_plants(kind[0], all)
