extends SliceExtra
## A lift on four chains: lightning into the bronze drum turns the winch, and the platform goes up with whoever stands on it.
## It stays up for a while and comes down by itself, so he can never strand it.
##   "at": [x, z] of the platform, "wide", "deep": its sides, "high": metres it rises, "secs": to get there, "stay": seconds above,
##   "drum": [x, z] of the bronze drum, "beam": height of the beam the chains hang from

var up := 0.0
var charge := 0.0
var _y := 0.0
var _top := 0.0
var _box: SliceWorld.Box
var _node: Node3D
var _drum: Node3D
var _drum_at: Vector3
var _mat: StandardMaterial3D
var _light: OmniLight3D
var _chains: Array = []
var _spark := 0.0


func first() -> Dictionary:
	return {"wide": 3.6, "deep": 3.6, "high": 5.0, "secs": 2.6, "stay": 9.0, "drum": [0, 0], "beam": 10.5}


func keeps_clear(x: float, z: float) -> bool:
	return absf(x - d.at[0]) < d.wide * 0.5 + 2.0 and absf(z - d.at[1]) < d.deep * 0.5 + 2.0 or Vector2(x - d.drum[0], z - d.drum[1]).length() < 3.0


func _put(m: Mesh, mat: Material, at := Vector3.ZERO, on: Node3D = null) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat
	n.position = at
	n.set_meta("dressed", true)
	(on if on else self).add_child(n)
	return n


func _surface() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	_y = lv.ground(d.at).y
	_top = _y + 0.3
	var at := Vector3(d.at[0], _y, d.at[1])
	var hx: float = d.wide * 0.5
	var hz: float = d.deep * 0.5
	# the frame: two carved posts and a beam across them, a wheel over each side
	var st := _surface()
	for s in [-1.0, 1.0]:
		var p := at + Vector3(0, 0, s * (hz + 0.55))
		SliceBronze.block(st, p + Vector3(0, 0.45, 0), Vector3(0.55, 0.6, 0.42), 0.0, 0.85, 0.06)
		SliceBronze.block(st, p + Vector3(0, float(d.beam) * 0.5, 0), Vector3(0.34, float(d.beam) * 0.5, 0.30), 0.0, 0.95, 0.07)
		for k in 3:
			SliceBronze.block(st, p + Vector3(0, float(d.beam) * (0.3 + k * 0.24), 0), Vector3(0.42, 0.12, 0.38), 0.0, 1.05, 0.05)
		SliceBronze.block(st, p + Vector3(0, float(d.beam) - 0.1, 0), Vector3(0.75, 0.22, 0.42), 0.0, 1.0, 0.06)
		lv.world.add_box(Vector2(p.x, p.z), Vector2(0.45, 0.38), 0.0, _y - 1.0, _y + float(d.beam))
	SliceBronze.block(st, at + Vector3(0, float(d.beam) + 0.34, 0), Vector3(0.34, 0.24, hz + 1.2), 0.0, 0.95, 0.06)
	for s in [-1.0, 1.0]:
		SliceBronze.block(st, at + Vector3(0, float(d.beam) + 0.34, s * (hz - 0.35)), Vector3(hx, 0.13, 0.16), 0.0, 0.9, 0.05)
	_put(st.commit(), SliceBronze.stone(lv))
	# the platform
	_node = Node3D.new()
	add_child(_node)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.23, 0.145, 0.085)
	wood.roughness = 0.75
	var n := 7
	for i in n:
		var b := BoxMesh.new()
		b.size = Vector3(d.wide / n - 0.025, 0.12, d.deep - 0.1)
		_put(b, wood, Vector3(-hx + (i + 0.5) * d.wide / n, -0.06, 0), _node)
	var rim := _surface()
	for s in [-1.0, 1.0]:
		SliceBronze.block(rim, Vector3(0, -0.10, s * hz), Vector3(hx + 0.06, 0.12, 0.06), 0.0, 1.0, 0.02)
		SliceBronze.block(rim, Vector3(s * hx, -0.10, 0), Vector3(0.06, 0.12, hz + 0.06), 0.0, 1.0, 0.02)
		for q in [-1.0, 1.0]:
			SliceBronze.block(rim, Vector3(s * (hx - 0.12), 0.05, q * (hz - 0.35)), Vector3(0.09, 0.10, 0.09), 0.0, 1.15, 0.03)
	_put(rim.commit(), SliceBronze.bronze(0.1), Vector3.ZERO, _node)
	_box = lv.world.add_box(Vector2(at.x, at.z), Vector2(hx, hz), 0.0, _y - 0.5, _top)
	# four chains, link by link, from the corners up to the beam
	var link := TorusMesh.new()
	link.inner_radius = 0.030
	link.outer_radius = 0.062
	link.rings = 10
	link.ring_segments = 5
	for s in [-1.0, 1.0]:
		for q in [-1.0, 1.0]:
			var many := MultiMesh.new()
			many.transform_format = MultiMesh.TRANSFORM_3D
			many.mesh = link
			many.instance_count = ceili(float(d.beam) / 0.13)
			for i in many.instance_count:
				var b := Basis.from_euler(Vector3(PI / 2, 0, 0)).scaled(Vector3(1, 1.5, 1))
				many.set_instance_transform(i, Transform3D(Basis(Vector3.UP, PI / 2 if i % 2 else 0.0) * b, Vector3(0, 0.12 + i * 0.13, 0)))
			var c := MultiMeshInstance3D.new()
			c.multimesh = many
			c.material_override = SliceBronze.bronze(0.3)
			c.position = Vector3(s * (hx - 0.12), 0, q * (hz - 0.35))
			c.set_meta("dressed", true)
			_node.add_child(c)
			_chains.append(many)
	_make_drum()
	_place()


## A bronze drum on two stone cheeks, and the chain that runs from it up to the beam.
func _make_drum() -> void:
	_drum_at = lv.ground(d.drum)
	var to := Vector2(d.at[0] - d.drum[0], d.at[1] - d.drum[1]).normalized()
	var turn := atan2(to.x, to.y)
	var side := Vector3(to.y, 0, -to.x)
	var st := _surface()
	SliceBronze.block(st, _drum_at + Vector3(0, 0.1, 0), Vector3(1.35, 0.22, 0.95), turn, 0.85, 0.05)
	for s in [-1.0, 1.0]:
		SliceBronze.block(st, _drum_at + side * s * 1.05 + Vector3(0, 0.95, 0), Vector3(0.22, 0.75, 0.42), turn, 0.95, 0.07)
	_put(st.commit(), SliceBronze.stone(lv))
	_mat = SliceBronze.bronze(0.12)
	_drum = Node3D.new()
	add_child(_drum)
	_drum.position = _drum_at + Vector3(0, 1.35, 0)
	_drum.rotation.y = turn
	var body := _surface()
	var n := 12
	for i in n: # staves and two flanges, so that one sees it turn
		var w := TAU * i / n
		var p := Vector3(0, sin(w), cos(w)) * 0.52
		var b := _surface()
		SliceBronze.block(b, Vector3.ZERO, Vector3(0.74, 0.05, 0.13), 0.0, 1.0 if i % 3 else 1.3, 0.02)
		_put(b.commit(), _mat, p, _drum).rotation.x = -w + PI / 2
	body.clear()
	for s in [-1.0, 1.0]:
		var disc := CylinderMesh.new()
		disc.top_radius = 0.72
		disc.bottom_radius = 0.72
		disc.height = 0.08
		disc.radial_segments = 24
		_put(disc, _mat, Vector3(s * 0.76, 0, 0), _drum).rotation.z = PI / 2
	var a := _drum_at + Vector3(0, 1.9, 0)
	var b := Vector3(d.at[0], _y + float(d.beam) + 0.1, d.at[1]) + Vector3(-to.x, 0, -to.y) * 0.4
	var rope := CylinderMesh.new()
	rope.top_radius = 0.05
	rope.bottom_radius = 0.05
	rope.height = a.distance_to(b)
	rope.radial_segments = 6
	var r := _put(rope, SliceBronze.bronze(0.3), (a + b) * 0.5)
	r.basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))
	lv.world.add_box(Vector2(d.drum[0], d.drum[1]), Vector2(1.3, 0.8), turn, _drum_at.y - 0.5, _drum_at.y + 2.0)
	_light = OmniLight3D.new()
	_light.light_color = Color(0.45, 0.68, 1.0)
	_light.omni_range = 9.0
	_light.light_energy = 0.0
	add_child(_light)
	_light.position = _drum_at + Vector3(0, 2.4, 0)


func gift_spots(what: String) -> Array:
	return [_drum_at + Vector3(0, 1.4, 0)] if what == "indra" and charge <= 0.0 else []


func gifted(what: String, from: Vector3, _dir: Vector3, _reach: float) -> void:
	if what == "indra" and Vector2(from.x - d.drum[0], from.z - d.drum[1]).length() < 2.0:
		charge = float(d.secs) + float(d.stay)
		lv.audio.play_at("ward", _drum_at, 2.0, 0.8)
		finish()


func tick(dt: float) -> void:
	charge = maxf(0.0, charge - dt)
	var want := 1.0 if charge > 0.0 else 0.0
	if want == 0.0 and up > 0.0 and _under():
		want = up # it does not come down on his head
	if up != want and (up == 0.0 or up == 1.0):
		lv.audio.play_at("slam", _drum_at, -2.0, 0.6)
	var was := up
	up = move_toward(up, want, dt / float(d.secs) * (1.0 if want > up else 0.7))
	var on_it := [lv.hero] + lv.allies.bodies()
	on_it = on_it.filter(func(a): return is_instance_valid(a) and absf(a.position.y - _top) < 0.35 and absf(a.position.x - d.at[0]) < d.wide * 0.5 and absf(a.position.z - d.at[1]) < d.deep * 0.5)
	_top = _y + 0.3 + (float(d.high) - 0.3) * smoothstep(0.0, 1.0, up)
	for a in on_it:
		if a == lv.hero:
			if a.mover.state != "ground":
				continue
			a.mover.pos.y = _top
		a.position.y = _top
	_box.y1 = _top
	_box.y0 = _top - 0.5
	if up != was:
		_drum.rotate_object_local(Vector3.RIGHT, (up - was) * 14.0)
	_place()
	var k := clampf(charge / 2.0, 0.0, 1.0)
	_mat.emission = Color(0.55, 0.32, 0.10).lerp(Color(0.40, 0.66, 1.0), minf(1.0, k * 3.0))
	_mat.emission_energy_multiplier = 0.10 + 1.7 * k * (0.8 + 0.2 * sin(lv.elapsed * 31.0))
	_light.light_energy = 3.0 * k
	_spark -= dt
	if charge > 0.0 and _spark <= 0.0:
		_spark = randf_range(0.1, 0.35)
		var p := _drum.position + Vector3(randf_range(-0.7, 0.7), randf_range(-0.4, 0.6), randf_range(-0.7, 0.7))
		SliceGodFx.stroke(lv, p, p + Vector3(randf_range(-0.6, 0.6), randf_range(0.0, 0.7), randf_range(-0.6, 0.6)), 0.07, lv.gifts.col("indra"), 0.16, 1)


func _under() -> bool:
	var p := lv.hero.position
	return p.y < _top - 1.0 and absf(p.x - d.at[0]) < d.wide * 0.5 + 0.4 and absf(p.z - d.at[1]) < d.deep * 0.5 + 0.4


func _place() -> void:
	_node.position = Vector3(d.at[0], _top, d.at[1])
	for c: MultiMesh in _chains:
		c.visible_instance_count = clampi(floori((_y + float(d.beam) + 0.2 - _top) / 0.13), 1, c.instance_count)


func sign_at() -> Vector3:
	return _drum_at + Vector3(0, 2.6, 0)


func recall(m: Dictionary) -> void:
	on = m.get("on", false)
