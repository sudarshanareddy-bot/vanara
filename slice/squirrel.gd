class_name SliceSquirrel
extends Node3D
## The smallest builder: a palm squirrel of South India, a hand long. It runs by itself wherever it is moved (short leaps,
## the tail waving after), sits up when it stands, and shakes the sand out of its fur. stripes 0..1: the three light lines
## that Rama's fingers left on its back. In a scene: "thing:squirrel"; clips Idle, Shake, Low (it lies flat under a hand).

const FUR := Color(0.36, 0.26, 0.17)
const PALE := Color(0.78, 0.70, 0.58)
var stripes := 0.0: set = _striped
var act := "Idle"
var _back: Node3D ## all of it, for leaps and shakes
var _head: Node3D
var _tail: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _lines: Array[MeshInstance3D] = []
var _was := Vector3.INF
var _fast := 0.0
var _t := 0.0
var _gone := 0.0
var _up := 0.0
var _since := 0.0


func _init() -> void:
	var fur := _coat(FUR)
	_back = Node3D.new()
	add_child(_back)
	_loft(_back, [[Vector3(0, 0.052, -0.085), 0.022, 0.024], [Vector3(0, 0.060, -0.055), 0.036, 0.036], [Vector3(0, 0.064, -0.015), 0.037, 0.038], [Vector3(0, 0.064, 0.030), 0.031, 0.034], [Vector3(0, 0.068, 0.062), 0.022, 0.026]], 10, fur, Color(0.72, 0.64, 0.54))
	for i in 3:
		var x := (i - 1) * 0.015
		var n := MeshInstance3D.new()
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var at := [Vector3(x * 0.4, 0.0835, -0.080), Vector3(x, 0.0985 - absf(x) * 0.42, -0.055), Vector3(x, 0.1045 - absf(x) * 0.42, -0.015), Vector3(x * 0.95, 0.1005 - absf(x) * 0.42, 0.030), Vector3(x * 0.55, 0.0965 - absf(x) * 0.42, 0.060)]
		for k in at.size() - 1:
			var w := Vector3(0.0042, 0, 0)
			SliceStrand._tri(st, at[k] - w, at[k] + w, at[k + 1] + w, Color.WHITE, Vector3.UP)
			SliceStrand._tri(st, at[k] - w, at[k + 1] + w, at[k + 1] - w, Color.WHITE, Vector3.UP)
		n.mesh = st.commit()
		n.material_override = _coat(PALE)
		_back.add_child(n)
		_lines.append(n)
	_head = Node3D.new()
	_head.position = Vector3(0, 0.080, 0.068)
	_back.add_child(_head)
	_loft(_head, [[Vector3(0, -0.004, -0.018), 0.014, 0.016], [Vector3(0, 0.004, 0.000), 0.022, 0.023], [Vector3(0, 0.003, 0.018), 0.019, 0.019], [Vector3(0, -0.003, 0.036), 0.010, 0.010], [Vector3(0, -0.005, 0.043), 0.004, 0.004]], 9, fur, Color(0.75, 0.67, 0.56))
	for s: float in [-1.0, 1.0]:
		_ball(_head, Vector3(s * 0.0165, 0.007, 0.014), 0.0052, Color(0.015, 0.010, 0.008), 0.1)
		_ball(_head, Vector3(s * 0.0190, 0.0095, 0.0165), 0.0013, Color(0.95, 0.95, 0.95), 0.1)
		_ball(_head, Vector3(s * 0.0145, 0.024, -0.004), 0.0085, Color(0.52, 0.38, 0.27), 0.9, Vector3(0.75, 1.1, 0.4))
	_ball(_head, Vector3(0, -0.003, 0.045), 0.0036, Color(0.20, 0.10, 0.08), 0.4)
	for q in [[-0.021, 0.040], [0.021, 0.040], [-0.025, -0.050], [0.025, -0.050]]:
		var leg := Node3D.new()
		leg.position = Vector3(q[0], 0.050, q[1])
		_back.add_child(leg)
		var hind: bool = q[1] < 0.0
		if hind:
			_ball(leg, Vector3(0, -0.006, 0.004), 0.021, FUR, 0.9, Vector3(0.7, 1.0, 1.15))
		_loft(leg, [[Vector3(0, 0.0, 0.0), 0.010 if hind else 0.008, 0.010], [Vector3(0, -0.026, 0.010 if hind else 0.004), 0.006, 0.006], [Vector3(0, -0.047, 0.004), 0.0045, 0.0045], [Vector3(0, -0.049, 0.022 if hind else 0.014), 0.005, 0.0025]], 6, fur)
		_legs.append(leg)
	var on: Node3D = _back
	for i in 6: # a brush, thick in the middle
		var j := Node3D.new()
		j.position = Vector3(0, 0.054, -0.088) if i == 0 else Vector3(0, 0, -0.030)
		on.add_child(j)
		var w: float = [0.012, 0.022, 0.026, 0.026, 0.020, 0.010][i]
		_loft(j, [[Vector3(0, 0, 0.004), w * 0.85, w * 0.7], [Vector3(0, 0, -0.017), w * 1.05, w * 0.85], [Vector3(0, 0, -0.036), w * (0.86 if i < 5 else 0.15), w * (0.7 if i < 5 else 0.1)]], 8, _coat(FUR.lerp(PALE, 0.32 if i % 2 else 0.10)))
		_tail.append(j)
		on = j
	_striped(0.0)


static func _coat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.92
	m.rim_enabled = true
	m.rim = 0.4
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Rings [middle, half wide, half high] one after the other, closed at both ends; below it is paler.
static func _loft(on: Node3D, rings: Array, sides: int, m: Material, below := Color.WHITE) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var p := func(k: int, i: int) -> Vector3:
		var a := TAU * i / sides
		var f: Vector3 = (rings[mini(k + 1, rings.size() - 1)][0] - rings[maxi(k - 1, 0)][0]).normalized()
		var u := Vector3.RIGHT
		var v := f.cross(u).normalized()
		return rings[k][0] + u * cos(a) * rings[k][1] + v * sin(a) * rings[k][2]
	for k in rings.size() - 1:
		var mid: Vector3 = (rings[k][0] + rings[k + 1][0]) * 0.5
		for i in sides:
			var a: Vector3 = p.call(k, i)
			var b: Vector3 = p.call(k, i + 1)
			var c: Vector3 = p.call(k + 1, i + 1)
			var e: Vector3 = p.call(k + 1, i)
			var out := (a + c) * 0.5 - mid
			var col := Color.WHITE.lerp(below * 2.1, clampf(-out.normalized().y * 1.4, 0.0, 1.0)) if below != Color.WHITE else Color.WHITE
			SliceStrand._tri(st, a, b, c, col, out)
			SliceStrand._tri(st, a, c, e, col, out)
	for k in [0, rings.size() - 1]:
		for i in sides:
			SliceStrand._tri(st, rings[k][0], p.call(k, i), p.call(k, i + 1), Color.WHITE, rings[k][0] - rings[1 if k == 0 else k - 1][0])
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = m
	n.set_meta("dressed", true)
	on.add_child(n)


static func _ball(on: Node3D, at: Vector3, r: float, c: Color, rough: float, flat := Vector3.ONE) -> void:
	var n := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 10
	s.rings = 6
	n.mesh = s
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	n.material_override = m
	n.position = at
	n.scale = flat
	n.set_meta("dressed", true)
	on.add_child(n)


func _striped(k: float) -> void:
	stripes = k
	for n in _lines:
		n.visible = k > 0.01
		(n.material_override as StandardMaterial3D).albedo_color = FUR.lerp(PALE, k)


## As a scene calls it: Idle, Shake, Low, Stripes (they appear and stay).
func play_clip(what: String, _blend := 0.0, _rate := 1.0) -> void:
	if act != what:
		act = what
		_since = 0.0


func _process(dt: float) -> void:
	_t += dt
	_since += dt
	var size := maxf(global_basis.y.length(), 0.01)
	if _was != Vector3.INF and dt > 0.0:
		var way := global_position - _was
		var v := Vector2(way.x, way.z).length() / dt / size
		_fast = lerpf(_fast, minf(v, 4.0), clampf(dt * 14.0, 0, 1))
	_was = global_position
	if act == "Stripes" and stripes < 1.0:
		stripes = minf(stripes + dt * 0.9, 1.0)
	var run := smoothstep(0.04, 0.4, _fast)
	_gone += dt * lerpf(0.0, 3.6, run)
	var leap := sin(_gone * TAU)
	var shake := (1.0 if act == "Shake" and _since < 1.3 else 0.0) * sin(_t * 62.0)
	var low := 1.0 if act in ["Low", "Stripes"] else 0.0
	_up = move_toward(_up, (1.0 - run) * (1.0 - low) * (0.0 if act == "Shake" else 1.0) * (0.55 + 0.45 * signf(sin(_t * 0.7))), dt * 4.0)
	_back.position.y = run * 0.026 * maxf(leap, 0.0) - low * 0.014
	_back.position.z = -0.03 * _up
	_back.rotation = Vector3(run * 0.30 * cos(_gone * TAU) - 0.62 * _up, 0.0, shake * 0.42)
	_head.rotation = Vector3(0.55 * _up - run * 0.1 + 0.10 * low, sin(_t * 1.3) * 0.45 * (1.0 - run) * (1.0 - low * 0.7), shake * 0.3)
	for i in 4:
		var hind := i > 1
		_legs[i].rotation.x = run * 1.0 * sin(_gone * TAU + (2.4 if hind else 0.0) + 0.3 * (i % 2)) + (0.62 * _up if hind else -0.7 * _up) - low * (0.5 if hind else -0.4)
	for i in _tail.size():
		var rise := lerpf(0.42 if i < 3 else -0.34, 0.08, run) if act != "Low" and act != "Stripes" else 0.05
		_tail[i].rotation = Vector3(rise + 0.10 * sin(_t * 5.0 - i * 0.7) * (0.3 + run) + 0.3 * _up * (1.0 if i == 0 else 0.0), 0.10 * sin(_t * 2.1 - i * 0.6) + shake * 0.14, shake * 0.2)
