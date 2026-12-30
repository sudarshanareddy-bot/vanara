class_name SlicePalace
extends Node3D
## A great hall, set up like a stage: a row of columns along two sides, up the
## screen from the hero so that nothing hides him, cloth between them, lamps,
## a carpet and a throne on its steps. In a level file:
##   "halls": [{"at": [x, z], "deep": 12, "wide": 10, "cloth": "7a0c10", "stone": "3a2320"}]
## The carpet runs along z towards the throne; "throne": false leaves it out.

const GOLD := Color(0.9, 0.6, 0.18)

var level: Node3D
var _gold: StandardMaterial3D
var _stone: StandardMaterial3D
var _cloth: ShaderMaterial


static func build_all(l: Node3D) -> void:
	for spec in l.plan.d.get("halls", []):
		var p := SlicePalace.new()
		p.level = l
		l.add_child(p)
		p._build(spec)


var _face := true


func _build(s: Dictionary) -> void:
	var c := Vector2(s.at[0], s.at[1])
	var deep: float = s.get("deep", 12.0)
	var wide: float = s.get("wide", 10.0)
	_face = s.get("face", true)
	_gold = SliceArsenal._mat(GOLD, 0.34, 0.85)
	_stone = SliceArsenal._mat(Color(s.get("stone", "4a2c26")), 0.72)
	_cloth = ShaderMaterial.new()
	_cloth.shader = load("res://slice/palace_cloth.gdshader")
	_cloth.set_shader_parameter("dye", Color(s.get("cloth", "7a0c10")))
	# columns: one row on the right, one behind the throne
	var side: Array[Vector2] = []
	var back: Array[Vector2] = []
	var n := int(deep * 2.0 / 5.6)
	for i in n + 1:
		side.append(c + Vector2(wide, -deep + deep * 2.0 * i / n))
	var m := maxi(2, int(wide * 2.0 / 5.6))
	for i in m:
		back.append(c + Vector2(-wide + wide * 2.0 * i / m, deep))
	back.append(side[-1])
	var top := 7.2
	for p in side + back.slice(0, m):
		_column(p, top)
	for row in [side, back]:
		for i in row.size() - 1:
			_span(row[i], row[i + 1], top, i)
	# braziers: along the open side they are the only things that stand there
	for i in 4:
		_brazier(c + Vector2(-wide * 0.92, -deep * 0.8 + deep * 0.5 * i), i % 2 == 0)
	_brazier(c + Vector2(wide * 0.62, -deep * 0.7), true)
	var end := deep - 3.6
	if s.get("throne", true):
		_throne(c + Vector2(0, end))
		_brazier(c + Vector2(-4.9, end - 0.6), true)
		_brazier(c + Vector2(4.9, end - 0.6), false)
	_carpet(c + Vector2(0, -deep - 2.0), c + Vector2(0, end - 2.4), 1.7)


func _ground(p: Vector2) -> Vector3:
	return Vector3(p.x, level.height_at(p.x, p.y), p.y)


func _box(size: Vector3, at: Vector3, mat: Material, turn := 0.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	m.material_override = mat
	m.position = at
	m.rotation.y = turn
	add_child(m)
	return m


func _column(p: Vector2, top: float) -> void:
	var at := _ground(p)
	var root := Node3D.new()
	root.position = at
	add_child(root)
	SliceArsenal._lathe(root, [[0.78, 0.0], [0.78, 0.3], [0.7, 0.36], [0.72, 0.5], [0.52, 0.66], [0.5, 1.2], [0.46, 3.2], [0.44, 5.4], [0.5, 5.6], [0.44, 5.72], [0.66, 6.05], [0.7, 6.25], [0.5, 6.42]], _stone, 16)
	SliceArsenal._lathe(root, [[0.52, 1.2], [0.56, 1.26], [0.56, 1.4], [0.5, 1.48]], _gold, 16)
	SliceArsenal._lathe(root, [[0.46, 4.6], [0.52, 4.68], [0.47, 4.8], [0.52, 4.92], [0.45, 5.0]], _gold, 16)
	SliceArsenal._lathe(root, [[0.5, 6.4], [0.86, 6.5], [0.86, 6.72], [0.6, 6.78]], _gold, 4)
	for a in 8: # hanging leaves round the capital
		var leaf := SliceArsenal._lathe(root, [[0.0, 0.0], [0.09, 0.12], [0.1, 0.24], [0.0, 0.42]], _gold, 5, 0.35)
		var t := TAU * a / 8.0
		leaf.transform = Transform3D(Basis(Vector3.UP, t), Vector3(sin(t) * 0.62, 5.72, cos(t) * 0.62))
	level.world.add_box(p, Vector2(0.55, 0.55), 0.0, at.y - 0.3, at.y + top)


## Between two columns: a carved beam, a hung cloth and a lamp on a chain.
func _span(a: Vector2, b: Vector2, top: float, i: int) -> void:
	var pa := _ground(a)
	var pb := _ground(b)
	var mid := (pa + pb) * 0.5
	var to := pb - pa
	var turn := atan2(to.x, to.z)
	var long := Vector2(to.x, to.z).length()
	_box(Vector3(0.95, 0.55, long + 0.9), mid + Vector3(0, top - 0.15, 0), _stone, turn)
	_box(Vector3(1.06, 0.1, long + 0.96), mid + Vector3(0, top - 0.44, 0), _gold, turn)
	_box(Vector3(1.12, 0.14, long + 1.0), mid + Vector3(0, top + 0.18, 0), _gold, turn)
	var sheet := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(long - 1.1, 5.4)
	q.subdivide_width = 24
	q.subdivide_depth = 14
	q.orientation = PlaneMesh.FACE_X
	sheet.mesh = q
	sheet.material_override = _cloth
	sheet.position = mid + Vector3(0, top - 3.2, 0)
	sheet.rotation.y = turn
	add_child(sheet)
	if i % 2 == 0:
		var inward := Vector3(to.z, 0, -to.x).normalized() * (1.0 if absf(to.x) > absf(to.z) else -1.0) * 0.9
		if absf(to.x) > absf(to.z):
			inward = Vector3(0, 0, -0.9)
		else:
			inward = Vector3(-0.9, 0, 0)
		var lamp := Node3D.new()
		lamp.position = mid + inward + Vector3(0, top - 2.6, 0)
		add_child(lamp)
		SliceArsenal._lathe(lamp, [[0.02, 0.35], [0.02, 2.4]], _gold, 5)
		_box(Vector3(0.95, 0.09, 0.09) if absf(inward.x) > 0.0 else Vector3(0.09, 0.09, 0.95), mid + inward * 0.5 + Vector3(0, top - 0.2, 0), _gold, 0.0) # the arm that carries its chain
		SliceArsenal._lathe(lamp, [[0.0, -0.1], [0.1, -0.06], [0.3, 0.08], [0.34, 0.16], [0.28, 0.17], [0.05, 0.12], [0.04, 0.3], [0.1, 0.36], [0.0, 0.46]], _gold, 12)
		for k in 5:
			var f := MeshInstance3D.new()
			var sp := SphereMesh.new()
			sp.radius = 0.045
			sp.height = 0.17
			sp.radial_segments = 8
			sp.rings = 4
			f.mesh = sp
			f.material_override = _flame()
			f.position = Vector3(sin(TAU * k / 5.0), 0, cos(TAU * k / 5.0)) * 0.27 + Vector3(0, 0.25, 0)
			f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lamp.add_child(f)


static func _flame() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(2.6, 1.5, 0.5)
	return m


func _brazier(p: Vector2, lit: bool) -> void:
	var at := _ground(p)
	var root := Node3D.new()
	root.position = at
	add_child(root)
	SliceArsenal._lathe(root, [[0.42, 0.0], [0.42, 0.1], [0.16, 0.22], [0.09, 0.5], [0.15, 0.62], [0.09, 0.74], [0.12, 0.95], [0.48, 1.12], [0.56, 1.3], [0.5, 1.32], [0.3, 1.2]], _gold, 14)
	var f := SliceFx.fire(0.8, false)
	f.position.y = 1.32
	root.add_child(f)
	if lit: # few lamps give light of their own: each one costs time
		var l := FlickerLight.new()
		l.light_color = Color(1.0, 0.6, 0.28)
		l.base_energy = 4.6
		l.omni_range = 13.0
		l.omni_attenuation = 1.2
		l.position.y = 2.3
		root.add_child(l)
	level.world.add_box(p, Vector2(0.4, 0.4), 0.0, at.y - 0.2, at.y + 1.25)


func _carpet(a: Vector2, b: Vector2, half: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := int(a.distance_to(b) / 0.5)
	for i in n + 1:
		for k in 9:
			var x := lerpf(-half, half, k / 8.0)
			var p := a.lerp(b, float(i) / n) + Vector2(x, 0)
			st.set_uv(Vector2(k / 8.0, i * 0.5 / (half * 2.0)))
			st.add_vertex(Vector3(p.x, level.height_at(p.x, p.y) + 0.035, p.y))
	for i in n:
		for k in 8:
			var v := i * 9 + k
			for q in [v, v + 1, v + 9, v + 1, v + 10, v + 9]:
				st.add_index(q)
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var s := ShaderMaterial.new()
	s.shader = load("res://slice/palace_carpet.gdshader")
	s.set_shader_parameter("dye", _cloth.get_shader_parameter("dye"))
	m.material_override = s
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)


func _throne(p: Vector2) -> void:
	var at := _ground(p)
	for i in 3:
		var size := Vector3(7.4 - i * 1.3, 0.32, 4.6 - i * 0.9)
		var mid := at + Vector3(0, 0.16 + i * 0.32, i * 0.25)
		_box(size, mid, _stone)
		_box(Vector3(size.x + 0.07, 0.07, size.z + 0.07), mid + Vector3(0, 0.09, 0), _gold)
		level.world.add_box(Vector2(mid.x, mid.z), Vector2(size.x, size.z) * 0.5, 0.0, at.y - 0.5, at.y + 0.32 * (i + 1))
	var seat := Node3D.new()
	seat.position = at + Vector3(0, 0.96, 0.95)
	add_child(seat)
	for q in [[Vector3(2.1, 0.55, 1.25), Vector3(0, 0.3, 0), _gold], [Vector3(1.8, 0.16, 1.1), Vector3(0, 0.65, -0.06), _cloth], [Vector3(0.28, 0.7, 1.2), Vector3(1.05, 0.75, 0), _gold], [Vector3(0.28, 0.7, 1.2), Vector3(-1.05, 0.75, 0), _gold]]:
		var b := _box(q[0], q[1], q[2] if q[2] != _cloth else SliceArsenal._mat(Color(0.4, 0.02, 0.04), 0.9))
		b.reparent(seat, false)
	var slab := SliceArsenal._lathe(seat, [[1.02, -0.13], [1.06, -0.05], [1.06, 0.05], [1.0, 0.13], [0.86, 0.13], [0.84, 0.06], [0.0, 0.06]], _gold, 28)
	slab.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2) * Basis.from_scale(Vector3(1.0, 1.0, 1.5)), Vector3(0, 1.45, 0.62))
	# the arch behind the seat, set with flames of gold, and a sun-face in the middle
	var ring := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 1.12
	t.outer_radius = 1.34
	t.rings = 40
	t.ring_segments = 10
	ring.mesh = t
	ring.material_override = _gold
	ring.rotation.x = PI / 2
	ring.position = Vector3(0, 2.6, 0.62)
	seat.add_child(ring)
	for i in 15:
		var a := lerpf(-2.1, 2.1, i / 14.0)
		var leaf := SliceArsenal._lathe(seat, [[0.0, 0.0], [0.11, 0.1], [0.12, 0.2], [0.05, 0.4], [0.0, 0.58]], _gold, 5, 0.35)
		leaf.transform = Transform3D(Basis(Vector3.BACK, -a), Vector3(sin(a) * 1.3, 2.6 + cos(a) * 1.3, 0.62))
	var face := MeshInstance3D.new()
	face.mesh = SliceMasks.face(9)
	face.material_override = SliceArsenal._mat(Color(0.95, 0.62, 0.2), 0.42, 0.8) # beaten gold, not paint
	face.transform = Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * 0.62), Vector3(0, 2.75, 0.55))
	seat.add_child(face)
	face.visible = _face and not PolyGame.on # the sun-face of Lanka; Ayodhya's throne has none, and ten sculpted heads need none above them
	level.world.add_box(p + Vector2(0, 1.15), Vector2(1.2, 0.75), 0.0, at.y, at.y + 3.6)
