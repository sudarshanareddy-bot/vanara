class_name SliceMasks
extends Node3D
## The Ten-Faced Guard's ten carved masks. Nine hang in a fan behind his head,
## before a golden ring; the one he fights with has come forward on to his face.
## Those already beaten hang dark and cracked. No two are alike: each is cut in
## flat planes after the power that he stole.

## name, colour, second colour, and how this face differs from the plain one:
##   eye  how far the eyes are open     slant  how steeply brows and eyes rise
##   jaw  width of the jaw              long   length of the chin
##   nose length of the nose            brow   how far the brows stand out
## In the order in which Angada was given the gifts that break them.
const KINDS := [
	["earth", "5a4c3e", "2e2620", {"eye": 0.6, "slant": 0.04, "jaw": 1.22, "long": 0.92, "nose": 0.85, "brow": 1.7}],
	["iron", "1d1e23", "5e1610", {"eye": 0.5, "slant": 0.18, "jaw": 1.02, "long": 1.05, "nose": 0.9, "brow": 1.5}],
	["smoke", "414d55", "1f272c", {"eye": 0.75, "slant": 0.02, "jaw": 0.78, "long": 1.12, "nose": 0.8, "brow": 0.6}],
	["fire", "70160a", "c4560e", {"eye": 0.9, "slant": 0.24, "jaw": 0.88, "long": 1.0, "nose": 1.0, "brow": 1.2}],
	["liar", "70441a", "1c4c46", {"eye": 0.55, "slant": 0.2, "jaw": 0.84, "long": 1.05, "nose": 1.15, "brow": 0.8}],
	["wood", "3c2c1e", "4b552c", {"eye": 0.8, "slant": 0.08, "jaw": 0.9, "long": 1.15, "nose": 0.95, "brow": 1.2}],
	["mountain", "293f55", "9ba8b0", {"eye": 0.65, "slant": 0.1, "jaw": 1.1, "long": 1.0, "nose": 1.1, "brow": 1.4}],
	["serpent", "1b4a2b", "8c7626", {"eye": 0.7, "slant": 0.26, "jaw": 0.72, "long": 0.95, "nose": 0.6, "brow": 0.9}],
	["bull", "531c10", "a8956c", {"eye": 0.7, "slant": 0.12, "jaw": 0.98, "long": 1.1, "nose": 1.3, "brow": 1.35}],
	["father", "a8742a", "c29c48", {"eye": 0.12, "slant": -0.02, "jaw": 0.96, "long": 1.0, "nose": 0.95, "brow": 0.7}],
]
const GOLD := Color(0.42, 0.26, 0.08)
## What burns in their eyes, so that each is known from afar.
const EYES := {"earth": "ffb040", "iron": "ff2a10", "smoke": "7fc4ff", "fire": "ffd040", "liar": "40ffd0", "wood": "b8e040", "mountain": "d8f0ff", "serpent": "c8ff30", "bull": "ff6a18"}
const METAL := {"iron": 0.85, "liar": 0.55, "father": 0.8} ## the others are wood and stone, with gold on what stands out
const BONE := Color(0.50, 0.43, 0.30)
const FAN := 0.118
const WORN := 0.168

static var _made := {}
var _looks: Array[ShaderMaterial] = []
var _faces: Array[MeshInstance3D] = []
var _homes: Array[Transform3D] = []
var _on := -1
var alone := false ## only the one he wears, no fan and no ring behind it (the tenth)


func _init() -> void:
	scale = Vector3.ONE * 1.55 # wider than his mane
	var ring := MeshInstance3D.new()
	ring.mesh = _ring()
	var gold := StandardMaterial3D.new()
	gold.vertex_color_use_as_albedo = true
	gold.vertex_color_is_srgb = true
	gold.metallic = 0.7
	gold.roughness = 0.5
	ring.material_override = gold
	ring.position = Vector3(0, 0.1, -0.13)
	ring.name = "Ring"
	ring.set_meta("dressed", true) # already cut in flat planes (poly_game.gd)
	add_child(ring)
	for i in KINDS.size():
		var m := MeshInstance3D.new()
		m.mesh = face(i)
		var s := look(i)
		m.material_override = s
		m.set_meta("dressed", true)
		var a := (i - 4.5) * 0.39
		m.position = Vector3(sin(a) * 0.66, 0.1 + cos(a) * 0.58, -0.08)
		m.basis = Basis(Vector3.BACK, -a * 0.62) * Basis(Vector3.RIGHT, -0.12) * Basis.from_scale(Vector3.ONE * FAN)
		add_child(m)
		_looks.append(s)
		_faces.append(m)
		_homes.append(m.transform)


## Old carved wood or metal, gilded where hands would touch it and black where the knife went in.
static func look(i: int) -> ShaderMaterial:
	var s := ShaderMaterial.new()
	s.shader = load("res://slice/boss/mask.gdshader")
	var id: String = KINDS[i][0]
	s.set_shader_parameter("metal", METAL.get(id, 0.05))
	s.set_shader_parameter("cut", 0.35 if id == "father" else 1.0)
	s.set_shader_parameter("seed", float(i) * 1.7)
	return s


## Which mask he fights with now; the ones before it are beaten. It leaves its
## place in the fan and comes round on to his face.
func show_stage(n: int) -> void:
	for i in _looks.size():
		_looks[i].set_shader_parameter("lit", 1.0 if i == n else 0.0)
		_looks[i].set_shader_parameter("dead", 1.0 if i < n else 0.0)
		if i != n:
			_faces[i].transform = _homes[i]
	for c: Node3D in get_children():
		c.visible = not alone or n < _faces.size() and c == _faces[n]
	if n == _on or n >= _faces.size():
		return
	var first := _on < 0
	_on = n
	var m := _faces[n]
	var there := Transform3D(Basis.from_scale(Vector3.ONE * WORN), Vector3(0, 0.066, 0.125))
	if first or not is_inside_tree():
		m.transform = there
		return
	var from := m.transform
	var tw := m.create_tween()
	tw.tween_method(func(k: float) -> void:
		var t := from.interpolate_with(there, k)
		t.origin += Vector3(0, 0.1, 0.34) * sin(k * PI) # out over his brow, not through his head
		m.transform = t, 0.0, 1.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


## The last face breaks in two, from the brow to the chin.
func split() -> void:
	var m := _faces[-1]
	var twin := m.duplicate() as MeshInstance3D
	add_child(twin)
	for q in [[m, 1.0], [twin, -1.0]]:
		var s := (m.material_override as ShaderMaterial).duplicate() as ShaderMaterial
		s.set_shader_parameter("half_of", q[1])
		q[0].material_override = s
		var tw: Tween = q[0].create_tween()
		tw.set_parallel()
		tw.tween_property(q[0], "position:x", m.position.x + 0.05 * q[1], 0.5).set_trans(Tween.TRANS_BACK)
		tw.tween_property(q[0], "rotation:z", -0.3 * q[1], 0.5).set_trans(Tween.TRANS_BACK)


## The masks and the ring leave him and fall to the ground, each by itself.
func drop(level: SliceLevel) -> void:
	for c: Node3D in get_children():
		if not c.visible:
			continue
		var at := c.global_transform
		remove_child(c)
		level.add_child(c)
		c.global_transform = at
		var away := Vector3(randf_range(-1.6, 1.6), 0, randf_range(-1.6, 1.6))
		var to := at.origin + away
		to.y = level.height_at(to.x, to.z) + 0.09
		var flat := Basis(Vector3.UP, randf() * TAU) * Basis(Vector3.RIGHT, -PI / 2 + randf_range(-0.12, 0.12))
		if c.name == "Ring":
			to = at.origin * Vector3(1, 0, 1) + Vector3(0, level.height_at(at.origin.x, at.origin.z) + 0.05, 0)
		var size := at.basis.get_scale()
		var secs := 0.45 + sqrt(maxf(at.origin.y - to.y, 0.1)) * 0.2 + randf() * 0.15
		var tw := c.create_tween()
		tw.set_parallel()
		tw.tween_property(c, "position:x", to.x, secs)
		tw.tween_property(c, "position:z", to.z, secs)
		tw.tween_property(c, "position:y", to.y, secs).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		var turn := at.basis.orthonormalized().get_rotation_quaternion()
		var lie := flat.get_rotation_quaternion()
		tw.tween_method(func(k: float) -> void: c.basis = Basis(turn.slerp(lie, k)).scaled_local(size), 0.0, 1.0, secs)
		tw.chain().tween_callback(func() -> void:
			SliceBits.of(level).throw("puff", 5, c.position, {"spread": 80.0, "speed": [0.4, 1.2], "round": 0.2, "drag": 2.4, "life": [0.4, 0.8], "size": [0.12, 0.3], "colours": [Color(0.42, 0.36, 0.28)]})
			level.audio.play_at("step", c.position, -4.0, 0.6))


# ------------------------------------------------------------------ the carving
static func _ring() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	const N := 28
	for i in N:
		var q: Array[Vector3] = []
		for k in [i, i + 1]:
			var d := Vector3(sin(TAU * k / N), cos(TAU * k / N), 0)
			q.append_array([d * 0.410, d * 0.415 + Vector3(0, 0, 0.005), d * 0.420, d * 0.415 - Vector3(0, 0, 0.005)])
		for s in 4:
			var t := (s + 1) % 4
			var mid := (q[s] + q[t] + q[s + 4] + q[t + 4]) * 0.25
			var core := (q[0] + q[2] + q[4] + q[6]) * 0.25
			_tri(st, q[s], q[t], q[s + 4], GOLD, mid - core)
			_tri(st, q[t], q[t + 4], q[s + 4], GOLD, mid - core)
	st.generate_normals()
	return st.commit()


## One flat plane, turned so that it is seen from the side `out` points to.
static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color, out: Vector3) -> void:
	st.set_color(col)
	if (b - a).cross(c - a).dot(out) > 0.0: # front faces run clockwise
		var t := b
		b = c
		c = t
	for v in [a, b, c]:
		st.add_vertex(v)


## A tapering beam through the points `line`, thick at the root and sharp at the end.
static func _horn(st: SurfaceTool, line: Array, thick: float, col: Color, end := 0.0) -> void:
	var rings := []
	for i in line.size():
		var d: Vector3 = (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var u := d.cross(Vector3.BACK if absf(d.z) < 0.9 else Vector3.UP).normalized()
		var w := d.cross(u)
		var r := thick * lerpf(1.0, end, float(i) / (line.size() - 1))
		var q := []
		for k in 5:
			q.append(line[i] + (u * cos(TAU * k / 5.0) + w * sin(TAU * k / 5.0)) * r)
		rings.append(q)
	for i in line.size() - 1:
		var mid: Vector3 = (line[i] + line[i + 1]) * 0.5
		for k in 5:
			var a: Vector3 = rings[i][k]
			var b: Vector3 = rings[i][(k + 1) % 5]
			var c: Vector3 = rings[i + 1][k]
			var e: Vector3 = rings[i + 1][(k + 1) % 5]
			_tri(st, a, b, c, col, (a + b) * 0.5 - line[i])
			if end > 0.0 or i < line.size() - 2:
				_tri(st, b, e, c, col, (b + e) * 0.5 - mid)


## A flat cut piece with an edge: its outline, from the middle out.
static func _slab(st: SurfaceTool, line: Array, z: float, deep: float, col: Color) -> void:
	var mid := Vector3.ZERO
	for p: Vector2 in line:
		mid += Vector3(p.x, p.y, 0) / line.size()
	for i in line.size():
		var a := Vector3(line[i].x, line[i].y, z)
		var b := Vector3(line[(i + 1) % line.size()].x, line[(i + 1) % line.size()].y, z)
		_tri(st, a, b, mid + Vector3(0, 0, z + deep), col, Vector3.BACK)


## The face of mask i: two halves of flat planes, about two units high. In COLOR the
## paint; alpha 0 marks what glows when he wears it (the eyes).
static func face(i := 1) -> ArrayMesh:
	if _made.has(i):
		return _made[i]
	var id: String = KINDS[i][0]
	var skin := Color(KINDS[i][1])
	var other := Color(KINDS[i][2])
	var how: Dictionary = KINDS[i][3]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for side in [1.0, -1.0]:
		var open: float = how.eye
		var p := {
			"F0": Vector3(0, 0.80, 0.40), "F1": Vector3(0, 0.42, 0.50), "N0": Vector3(0, 0.20, 0.45), "N1": Vector3(0, -0.22, 0.52 + 0.27 * how.nose), "N2": Vector3(0, -0.33, 0.57),
			"M0": Vector3(0, -0.49 if id == "father" else -0.44, 0.60), "M1": Vector3(0, -0.60, 0.53 if id == "father" else 0.24), "M2": Vector3(0, -0.72 if id == "father" else -0.80, 0.55), "C0": Vector3(0, -0.86, 0.48), "C1": Vector3(0, -1.06, 0.53), "C2": Vector3(0, -1.28, 0.28),
			"A": Vector3(0.45, 0.78, 0.30), "B": Vector3(0.80, 0.62, 0.0),
			"P": Vector3(0.13, 0.31, 0.50 + 0.08 * how.brow), "Q": Vector3(0.42, 0.47, 0.44 + 0.09 * how.brow), "R": Vector3(0.74, 0.40, 0.17 + 0.05 * how.brow),
			"p": Vector3(0.14, 0.20, 0.46), "q": Vector3(0.41, 0.32, 0.37), "r": Vector3(0.70, 0.27, 0.17),
			"e1": Vector3(0.17, 0.10, 0.40), "e3": Vector3(0.61, 0.15, 0.24), "et": Vector3(0.40, 0.11 + 0.15 * open, 0.385), "e4": Vector3(0.38, 0.11 - 0.08 * open, 0.395),
			"K": Vector3(0.44, -0.10, 0.54), "L": Vector3(0.78, 0.0, 0.12), "W": Vector3(0.16, -0.26, 0.55),
			"S": Vector3(0.31, -0.63, 0.42), "u": Vector3(0.14, -0.48, 0.58), "l": Vector3(0.15, -0.71 if id == "father" else -0.79, 0.52),
			"G": Vector3(0.70, -0.38, 0.06), "J": Vector3(0.58, -0.70, 0.16), "H": Vector3(0.29, -1.04, 0.38), "I": Vector3(0.24, -1.22, 0.18),
		}
		for k: String in p:
			var v: Vector3 = p[k]
			if v.y < -0.3:
				v.x *= lerpf(1.0, how.jaw, clampf((-0.3 - v.y) / 0.35, 0.0, 1.0))
				v.y = -0.3 + (v.y + 0.3) * how.long
			if k in ["Q", "R", "q", "r", "e3", "et", "B"]:
				v.y += how.slant * absf(v.x)
			if k in ["P", "p", "e1"]:
				v.y -= how.slant * 0.22
			v.x *= side
			p[k] = v
		var own := other if id == "liar" and side < 0.0 else skin
		var dark := own.darkened(0.42)
		var brow := other if id in ["fire", "serpent", "wood"] else own.darkened(0.62)
		var lip := own.darkened(0.3) if id == "father" else Color(0.03, 0.01, 0.01) # an open mouth, black inside
		var glow := Color(EYES.get(id, "ffa040"))
		glow.a = 0.0
		if id == "father":
			glow = dark
		for t: Array in [
			[own, "F0 A F1", "A Q F1", "F1 Q P", "A B R", "A R Q", "R B L", "r R L",
				"p et e1", "p q et", "q r e3", "q e3 et", "N0 p e1", "F1 P p", "F1 p N0",
				"N0 e1 W", "N0 W N1", "e1 e4 K", "e1 K W", "e4 e3 K", "e3 L K", "e3 r L",
				"W K S", "W S u", "K L G", "K G S", "S G J", "S J H", "S H l", "l H C0", "C0 H C1", "C1 H I", "C1 I C2", "H J I"],
			[dark, "N1 W N2", "W u N2", "N2 u M0", "l C0 M2"],
			[brow, "P Q q", "P q p", "Q R r", "Q r q"],
			[lip, "M0 u M1", "u S M1", "M1 S l", "M1 l M2"],
			[glow, "e1 et e4", "et e3 e4"]]:
			for n in range(1, t.size()):
				var q: PackedStringArray = t[n].split(" ")
				_tri(st, p[q[0]], p[q[1]], p[q[2]], t[0], Vector3(0.15 * side, 0, 1))
		# a golden band round the brow holds every one of them together
		var b0: Vector3 = p.F0 + Vector3(0, -0.02, 0.05)
		var a0: Vector3 = p.A + Vector3(0, -0.02, 0.05)
		var c0: Vector3 = p.B + Vector3(0.03 * side, 0.0, 0.03)
		var up := Vector3(0, 0.15, 0.0)
		for t: Array in [[b0, a0, b0 + up], [a0, a0 + up, b0 + up], [a0, c0, a0 + up], [c0, c0 + up, a0 + up]]:
			_tri(st, t[0], t[1], t[2], GOLD, Vector3(0.3 * side, 0, 1))
		# it is thick: a wall runs back from its edge
		var edge: Array = [p.A, p.B, p.L, p.G, p.J, p.I, p.C2]
		for k in edge.size() - 1:
			var back := Vector3(0.94, 0.96, 0.0)
			var a1: Vector3 = edge[k] * back + Vector3(0, 0, minf(edge[k].z, 0.1) - 0.34)
			var b1: Vector3 = edge[k + 1] * back + Vector3(0, 0, minf(edge[k + 1].z, 0.1) - 0.34)
			var away: Vector3 = (edge[k] + edge[k + 1]) * Vector3(1, 1, 0)
			_tri(st, edge[k], edge[k + 1], a1, dark, away)
			_tri(st, edge[k + 1], b1, a1, dark, away)
		if id != "father": # heavy brows, deep folds beside the nose, teeth
			var z := func(q: Vector3, more: float) -> Vector3: return q + Vector3(0, 0, more)
			_horn(st, [z.call(p.P, -0.02) - Vector3(0.05 * side, 0.03, 0), z.call(p.Q, 0.03), z.call(p.R, 0.02), p.R + Vector3(0.10 * side, 0.16 + how.slant * 0.4, -0.02)], 0.085, brow, 0.25)
			_horn(st, [p.W + Vector3(0.02 * side, 0.02, 0.02), Vector3(0.30 * side, -0.40, 0.56), p.S + Vector3(0.02 * side, 0.02, 0.05)], 0.05, own.darkened(0.2), 0.4)
			_horn(st, [Vector3(0.05 * side, -0.45, 0.56), Vector3(0.055 * side, -0.55, 0.57)], 0.035, BONE, 0.3)
			_horn(st, [p.u + Vector3(0.03 * side, 0.02, -0.03), p.u + Vector3(0.06 * side, -0.14, 0.05), p.u + Vector3(0.05 * side, -0.27, 0.03)], 0.055, BONE)
			_horn(st, [p.l + Vector3(0.05 * side, -0.02, -0.02), p.l + Vector3(0.09 * side, 0.12, 0.06), p.l + Vector3(0.10 * side, 0.24, 0.05)], 0.05, BONE)
		_crest(st, id, side, own, other, p)
	st.generate_normals()
	_made[i] = st.commit()
	return _made[i]


## What grows out of each one.
static func _crest(st: SurfaceTool, id: String, side: float, own: Color, other: Color, p: Dictionary) -> void:
	var v := func(x: float, y: float, z: float) -> Vector3: return Vector3(x * side, y, z)
	match id:
		"smoke": # hair that blows away like smoke
			for q in [[0.10, 1.75, 0.35], [0.38, 1.55, 0.75], [0.62, 1.25, 1.05]]:
				_horn(st, [v.call(q[0], 0.88, 0.2), v.call(q[0] + 0.05, lerpf(0.88, q[1], 0.5), 0.12), v.call(q[2] * 0.8, lerpf(0.88, q[1], 0.85), 0.0), v.call(q[2] + 0.12, q[1], -0.1)], 0.15, other)
		"liar": # one crown cut in two, one half higher than the other
			var h := 1.75 if side > 0.0 else 1.35
			_slab(st, [Vector2(0.0, 0.88), Vector2(0.72 * side, 0.82), Vector2(0.60 * side, lerpf(0.88, h, 0.55)), Vector2(0.34 * side, lerpf(0.88, h, 0.6)), Vector2(0.0, h)], 0.25, 0.14, GOLD)
			_tri(st, v.call(0.02, 0.8, 0.44), v.call(0.02, -1.3, 0.34), v.call(0.0, -0.22, 0.86), Color(0.1, 0.07, 0.05), Vector3(side, 0, 0.2))
		"wood": # bare branches, a few leaves left
			_horn(st, [v.call(0.35, 0.85, 0.15), v.call(0.5, 1.2, 0.1), v.call(0.42, 1.5, 0.1), v.call(0.6, 1.85, 0.0)], 0.12, own)
			_horn(st, [v.call(0.5, 1.2, 0.1), v.call(0.85, 1.35, 0.05), v.call(1.05, 1.62, 0.0)], 0.08, own)
			_horn(st, [v.call(0.42, 1.5, 0.1), v.call(0.18, 1.72, 0.1)], 0.06, own)
			for q in [[0.62, 1.88], [1.07, 1.66], [0.16, 1.76]]:
				_slab(st, [Vector2(q[0] * side, q[1] - 0.05), Vector2((q[0] + 0.1) * side, q[1] + 0.06), Vector2(q[0] * side, q[1] + 0.24), Vector2((q[0] - 0.1) * side, q[1] + 0.06)], 0.06, 0.05, other)
		"bull": # wide horns, a ring through the nose
			_horn(st, [v.call(0.55, 0.78, 0.1), v.call(1.0, 0.86, 0.1), v.call(1.32, 1.15, 0.15), v.call(1.34, 1.6, 0.25)], 0.19, other)
			_horn(st, [v.call(0.0, -0.36, 0.8), v.call(0.13, -0.44, 0.84), v.call(0.13, -0.58, 0.84), v.call(0.0, -0.66, 0.82)], 0.035, GOLD.lightened(0.2), 1.0)
			_slab(st, [Vector2(0.72 * side, 0.36), Vector2(1.16 * side, 0.3), Vector2(1.1 * side, 0.08), Vector2(0.76 * side, 0.12)], 0.02, 0.08, own.darkened(0.2))
		"fire": # a crest of flames
			for q in [[0.0, 0.24, 2.05], [0.3, 0.2, 1.7], [0.58, 0.18, 1.4]]:
				_slab(st, [Vector2((q[0] - q[1]) * side, 0.86), Vector2((q[0] + q[1]) * side, 0.86), Vector2((q[0] + q[1] * 0.7) * side, lerpf(0.86, q[2], 0.5)), Vector2((q[0] + 0.12) * side, q[2]), Vector2((q[0] - q[1] * 0.6) * side, lerpf(0.86, q[2], 0.45))], 0.16, 0.14, other if q[0] != 0.3 else own.lightened(0.1))
		"earth": # a flat broken block of stone, and two tusks of rock from the jaw
			_slab(st, [Vector2(0.0, 0.88), Vector2(0.88 * side, 0.84), Vector2(0.95 * side, 1.12), Vector2(0.55 * side, 1.3), Vector2(0.4 * side, 1.16), Vector2(0.0, 1.24)], 0.22, 0.2, other)
			_horn(st, [p.S + Vector3(0.05 * side, -0.06, 0.02), v.call(0.46, -0.55, 0.66), v.call(0.5, -0.2, 0.74)], 0.09, Color(0.76, 0.70, 0.58))
		"mountain": # peaks with snow on them
			for q in [[0.0, 0.46, 1.85], [0.5, 0.36, 1.5]]:
				_slab(st, [Vector2((q[0] - q[1]) * side, 0.86), Vector2((q[0] + q[1]) * side, 0.86), Vector2(q[0] * side, q[2])], 0.14, 0.22, own.darkened(0.15))
				_slab(st, [Vector2((q[0] - q[1] * 0.4) * side, lerpf(0.86, q[2], 0.6)), Vector2(q[0] * side, lerpf(0.86, q[2], 0.5)), Vector2((q[0] + q[1] * 0.4) * side, lerpf(0.86, q[2], 0.6)), Vector2(q[0] * side, q[2] + 0.02)], 0.24, 0.1, other)
		"serpent": # a spread hood, a cobra raised on the brow
			_slab(st, [Vector2(0.7 * side, -0.55), Vector2(1.12 * side, -0.05), Vector2(1.3 * side, 0.65), Vector2(1.02 * side, 1.3), Vector2(0.4 * side, 1.62), Vector2(0.0, 1.55), Vector2(0.0, 0.9), Vector2(0.72 * side, 0.7)], -0.06, 0.1, own.darkened(0.25))
			_slab(st, [Vector2(0.95 * side, 0.35), Vector2(1.12 * side, 0.6), Vector2(0.92 * side, 0.95), Vector2(0.78 * side, 0.62)], 0.05, 0.08, other)
			_horn(st, [v.call(0.0, 0.85, 0.45), v.call(0.0, 1.05, 0.58), v.call(0.0, 1.28, 0.5), v.call(0.0, 1.38, 0.72)], 0.1, other, 0.4)
		"iron": # a riveted helm with a comb of blades
			_slab(st, [Vector2(0.0, 0.88), Vector2(0.86 * side, 0.8), Vector2(0.72 * side, 1.2), Vector2(0.3 * side, 1.45), Vector2(0.0, 1.5)], 0.2, 0.2, own)
			_horn(st, [v.call(0.0, 1.35, 0.3), v.call(0.0, 1.75, 0.2), v.call(0.0, 2.1, 0.0)], 0.13, other)
			_horn(st, [v.call(0.66, 1.0, 0.1), v.call(0.92, 1.4, 0.0), v.call(0.95, 1.8, -0.1)], 0.1, other)
			_slab(st, [Vector2(0.62 * side, 0.02), Vector2(0.84 * side, -0.05), Vector2(0.76 * side, -0.62), Vector2(0.5 * side, -0.78)], 0.26, 0.12, own.lightened(0.08))
		"father": # Vali: Indra's garland, a king's plain crown, and his eyes are closed
			_slab(st, [Vector2(0.0, 0.8), Vector2(0.78 * side, 0.74), Vector2(0.74 * side, 1.02), Vector2(0.0, 1.1)], 0.3, 0.14, GOLD)
			for q in [[0.0, 0.24, 1.9], [0.48, 0.2, 1.5]]:
				_slab(st, [Vector2((q[0] - q[1]) * side, 1.0), Vector2((q[0] + q[1]) * side, 0.98), Vector2(q[0] * side, q[2])], 0.24, 0.16, other)
			_slab(st, [Vector2(0.0, 0.88), Vector2(0.1 * side, 0.98), Vector2(0.0, 1.1)], 0.48, 0.06, Color(0.6, 0.04, 0.05))
