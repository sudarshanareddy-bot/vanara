class_name SliceFieldThings
extends RefCounted
## Things of the last battle's scenes (slice/theatre/things.gd asks here): Ravana's spear whole and broken,
## the golden face with Vali's features, and the guard's armour with nobody in it.
##   spear_of_ravana   stands upright, its point at 0      spear_held   with his grip at 0      spear_head, spear_butt   its two halves, each with its grip at 0
##   nine_lines   Angada's mace on the ground, its head to +z, with the nine signs in the metal; light(it, 9, 0.6) lets them wake
##   father_mask       the golden face, looks to +z        empty_armour   stands as tall as Vali; fall(it) lets it come apart

const DARK := Color(0.10, 0.08, 0.08)
const IRON := Color(0.34, 0.34, 0.37)
const GOLD := Color(0.62, 0.42, 0.13)


static func make(kind: String, n: Node3D) -> bool:
	match kind:
		"spear_of_ravana":
			_spear(n, 0.0, 2.3, true, true)
		"spear_held":
			_spear(n, -0.8, 1.5, true, true)
		"spear_head":
			_spear(n, -0.8, 0.24, true, false)
		"spear_butt":
			_spear(n, -0.24, 1.02, false, true)
		"father_mask":
			var m := MeshInstance3D.new()
			m.mesh = SliceMasks.face(9)
			m.material_override = SliceMasks.look(9)
			m.scale = Vector3.ONE * 0.21
			m.set_meta("dressed", true)
			n.add_child(m)
		"empty_armour":
			_armour(n)
		"nine_lines":
			_nine(n)
		_:
			return false
	return true


static func _mat(c: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static func _shell(on: Node3D, rows: Array, m: Material, sides := 12) -> MeshInstance3D:
	## rows: [height, half width, half depth, forward]; open above and below, so one sees into it
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var at := func(r: Array, k: int) -> Vector3:
		var a := TAU * k / sides
		return Vector3(cos(a) * r[1], r[0], sin(a) * r[2] + (r[3] if r.size() > 3 else 0.0))
	for i in rows.size() - 1:
		for k in sides:
			var a: Vector3 = at.call(rows[i], k)
			var b: Vector3 = at.call(rows[i], k + 1)
			var c: Vector3 = at.call(rows[i + 1], k)
			var e: Vector3 = at.call(rows[i + 1], k + 1)
			for v in [a, b, c, b, e, c]:
				st.add_vertex(v)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	mi.set_meta("dressed", true)
	on.add_child(mi)
	return mi


static func _spear(n: Node3D, low: float, high: float, head: bool, butt: bool) -> void:
	var wood := _mat(DARK, 0.6, 0.1)
	var gold := _mat(GOLD, 0.4, 0.8)
	var from := low + (0.34 if head else 0.0)
	_shell(n, [[from, 0.021, 0.021], [high, 0.021, 0.021]], wood, 7)
	if head: # the point is below: it has gone in
		_shell(n, [[low, 0.002, 0.002], [low + 0.16, 0.060, 0.012], [low + 0.30, 0.026, 0.020], [low + 0.36, 0.030, 0.030]], _mat(IRON, 0.35, 0.9), 6)
		for y in [0.37, 0.43]:
			_shell(n, [[low + y, 0.026, 0.026], [low + y + 0.02, 0.036, 0.036], [low + y + 0.04, 0.026, 0.026]], gold, 8)
	if butt:
		_shell(n, [[high - 0.10, 0.025, 0.025], [high - 0.05, 0.036, 0.036], [high, 0.004, 0.004]], gold, 8)
	else:
		_shell(n, [[high, 0.021, 0.021], [high + 0.05, 0.004, 0.010, 0.010]], _mat(Color(0.52, 0.36, 0.20), 0.9, 0.0), 6)
	if not head and butt:
		_shell(n, [[low, 0.021, 0.021], [low - 0.05, 0.004, 0.010, -0.010]], _mat(Color(0.52, 0.36, 0.20), 0.9, 0.0), 6)


## Breastplate, shoulders, skirt of plates, arm and leg pieces: shells, dark inside, open at the neck.
static func _armour(n: Node3D) -> void:
	var s := ShaderMaterial.new()
	s.shader = load("res://slice/theatre/hollow.gdshader")
	var part := func(name_: String, at: Vector3, rows: Array, sides := 12) -> void:
		var p := Node3D.new()
		p.name = name_
		p.position = at
		n.add_child(p)
		_shell(p, rows, s, sides)
	part.call("Chest", Vector3(0, 1.08, 0), [[0.0, 0.205, 0.155], [0.10, 0.215, 0.165, 0.01], [0.13, 0.235, 0.185, 0.01], [0.16, 0.215, 0.170, 0.01], [0.30, 0.285, 0.205, 0.03], [0.42, 0.315, 0.215, 0.03], [0.52, 0.300, 0.180, 0.0], [0.58, 0.215, 0.145, -0.02], [0.60, 0.150, 0.130, -0.02], [0.67, 0.135, 0.125, -0.02], [0.70, 0.175, 0.160, -0.02], [0.69, 0.180, 0.165, -0.02]], 20)
	for i in 7: # a skirt of plates that hang over one another
		var a := TAU * (i + 0.5) / 7.0
		var p := Node3D.new()
		p.name = "Plate%d" % i
		p.position = Vector3(cos(a) * 0.235, 1.06, sin(a) * 0.185)
		p.rotation.y = PI / 2 - a
		n.add_child(p)
		_plate(p, 0.135, 0.40, s)
	for x in [-1.0, 1.0]:
		part.call("Shoulder%d" % x, Vector3(0.355 * x, 1.50, 0), [[-0.12, 0.145, 0.165], [-0.03, 0.120, 0.140], [-0.03, 0.150, 0.172], [0.06, 0.120, 0.142], [0.06, 0.142, 0.164], [0.13, 0.095, 0.112], [0.17, 0.03, 0.03]], 14)
		part.call("Arm%d" % x, Vector3(0.40 * x, 0.94, 0.03), [[0.0, 0.060, 0.060], [0.03, 0.070, 0.070], [0.24, 0.085, 0.085], [0.28, 0.095, 0.095]], 9)
		part.call("Upper%d" % x, Vector3(0.375 * x, 1.24, 0.0), [[0.0, 0.085, 0.085], [0.24, 0.095, 0.095]], 9)
		part.call("Leg%d" % x, Vector3(0.17 * x, 0.08, 0.02), [[0.0, 0.085, 0.10], [0.05, 0.075, 0.085], [0.36, 0.105, 0.11], [0.46, 0.11, 0.12], [0.50, 0.09, 0.10]], 10)
		part.call("Foot%d" % x, Vector3(0.17 * x, 0.0, 0.08), [[0.0, 0.10, 0.18], [0.06, 0.09, 0.16], [0.10, 0.07, 0.08, -0.05]], 10)


## One hanging plate, pointed below, bent a little round him.
static func _plate(on: Node3D, wide: float, long: float, m: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var q := [Vector3(-wide * 0.8, 0, -0.02), Vector3(0, 0, 0.03), Vector3(wide * 0.8, 0, -0.02), Vector3(wide, -long * 0.72, 0.05), Vector3(0, -long, 0.12), Vector3(-wide, -long * 0.72, 0.05)]
	for t in [[0, 1, 5], [1, 4, 5], [1, 2, 3], [1, 3, 4]]:
		for k in t:
			st.add_vertex(q[k])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	mi.set_meta("dressed", true)
	on.add_child(mi)


## It stands a moment longer, and then every piece goes its own way to the ground.
static func fall(n: Node3D) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 4
	for p: Node3D in n.get_children():
		var high := p.position.y
		var away := Vector3(p.position.x * 0.9 + dice.randf_range(-0.12, 0.12), 0, dice.randf_range(-0.10, 0.34))
		var flat := 0.17 if p.name == "Chest" else 0.03 if String(p.name).begins_with("Plate") else 0.085
		var lies := Vector3(dice.randf_range(1.35, 1.6) if high > 0.3 else 0.0, dice.randf_range(-0.6, 0.6), 0)
		var secs := 0.18 + sqrt(maxf(high, 0.02) * 0.204) # as fast as things fall
		var tw := p.create_tween()
		tw.tween_interval(0.0 if high > 0.5 else 0.12)
		tw.tween_property(p, "position", Vector3(p.position.x + away.x, flat if high > 0.3 else 0.0, away.z), secs).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(p, "rotation", lies, secs)
		if high > 0.3: # it jumps once
			tw.tween_property(p, "position:y", flat + 0.05, 0.08).set_ease(Tween.EASE_OUT)
			tw.tween_property(p, "position:y", flat, 0.09).set_ease(Tween.EASE_IN)


# ------------------------------------------------------------------ the nine lines in the metal
## In the order in which he was given them: two thin ones, jagged, curved, drop, circle, flame, wave, wing, straight.
static func _signs() -> Array:
	var ring := func(r: float) -> Array:
		var out := []
		for k in 13:
			out.append(Vector2(cos(TAU * k / 12.0), sin(TAU * k / 12.0)) * r)
		return out
	var wave := []
	for k in 9:
		wave.append(Vector2(-0.4 + 0.1 * k, 0.17 * sin(k * PI / 2.0)))
	return [
		[[Vector2(-0.12, -0.4), Vector2(-0.12, 0.4)], [Vector2(0.12, -0.4), Vector2(0.12, 0.4)]],
		[[Vector2(0.12, 0.42), Vector2(-0.16, 0.05), Vector2(0.14, -0.02), Vector2(-0.12, -0.42)]],
		[[Vector2(-0.36, -0.16), Vector2(-0.05, 0.02), Vector2(0.22, 0.02), Vector2(0.30, 0.20), Vector2(0.14, 0.30), Vector2(0.02, 0.18)]],
		[[Vector2(0.0, 0.42), Vector2(0.2, 0.0), Vector2(0.17, -0.22), Vector2(0.0, -0.34), Vector2(-0.17, -0.22), Vector2(-0.2, 0.0), Vector2(0.0, 0.42)]],
		[ring.call(0.30)],
		[[Vector2(-0.2, -0.36), Vector2(-0.26, -0.05), Vector2(-0.08, 0.12), Vector2(0.02, 0.44), Vector2(0.12, 0.10), Vector2(0.26, -0.02), Vector2(0.18, -0.36)]],
		[wave],
		[[Vector2(-0.40, 0.22), Vector2(-0.06, 0.18), Vector2(0.34, -0.24)], [Vector2(-0.28, 0.02), Vector2(0.28, -0.22)], [Vector2(-0.12, -0.16), Vector2(0.24, -0.24)]],
		[[Vector2(-0.40, 0.0), Vector2(0.40, 0.0)]]]


const HEAD := Vector3(0, 0.16, 0.69) ## where the mace's head lies, and how thick it is
const ROUND := 0.186


static func _nine(n: Node3D) -> void:
	var m := PolyArms.make("mace")
	m.set_meta("dressed", true)
	n.add_child(m)
	m.rotation = Vector3(PI / 2, 0, 0)
	m.position.y = HEAD.y
	var signs := _signs()
	for i in signs.size():
		var out := Vector3((i % 3 - 1) * 0.60, 1.0, (floorf(i / 3.0) - 1.0) * 0.60).normalized()
		var s := MeshInstance3D.new()
		s.name = "Sign%d" % i
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for line: Array in signs[i]:
			for k in line.size() - 1:
				var a: Vector2 = line[k]
				var b: Vector2 = line[k + 1]
				var w := (b - a).normalized().orthogonal() * 0.045
				var o := (b - a).normalized() * 0.03
				for v: Vector2 in [a - o + w, b + o + w, a - o - w, b + o + w, b + o - w, a - o - w]:
					st.add_vertex(Vector3(v.x, 0, -v.y) * 0.085)
		s.mesh = st.commit()
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.albedo_color = Color(0.09, 0.05, 0.02)
		s.material_override = mat
		s.set_meta("dressed", true)
		n.add_child(s)
		s.basis = Basis(Quaternion(Vector3.UP, out))
		s.position = HEAD + out * (ROUND + 0.006)


## One after the other the signs begin to glow.
static func light(n: Node3D, many: int, every: float) -> void:
	for i in many:
		var s := n.get_node_or_null("Sign%d" % i) as MeshInstance3D
		if s == null:
			continue
		var tw := s.create_tween()
		tw.tween_interval(i * every)
		tw.tween_property(s.material_override, "albedo_color", Color(4.2, 2.7, 0.9), 0.35)
		tw.tween_property(s.material_override, "albedo_color", Color(2.6, 1.6, 0.5), 0.8)
