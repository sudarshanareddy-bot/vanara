extends PolyStage
## The building of the bridge, late in the day: Rama and Lakshmana on the rock,
## Hanuman with the greatest stone, the line of vanaras out over the sea.
##   godot --rendering-driver vulkan res://slice/poly/scenes/bridge.tscn -- out=/tmp/x.png

const EYE := Vector3(0.3, 2.35, 15.5)

func way(t: float) -> Vector3: # the bridge: from the shore out to the island
	return Vector3(0.6 - 12.0 * t - 30.0 * t * t, 0.45, -1.6 - 150.0 * t)


func _ready() -> void:
	rng.seed = 11
	options()
	floor_of = func(x: float, z: float) -> float: return ground(z)
	light(Vector3(-9, 5.4, 9.0), Color(1.0, 0.85, 0.68), 3.3, Color(0.47, 0.72, 0.82), Color(0.97, 0.86, 0.73), 0.9, 0.0006, Color(0.80, 0.72, 0.66))
	sea(0.0, Color(0.035, 0.135, 0.165), Color(0.36, 0.42, 0.42))
	clouds(420, 95.0, Color(0.80, 0.79, 0.81), Vector3(0, 0, -1), 1500.0)
	_shore()
	_bridge()
	_green()
	_people()
	look(EYE, Vector3(-0.35, 1.72, -3.0), 27.6)
	play(_moment)


## The camera: what it looks at, from where, how wide. `cut`: another place for a closer look.
const CUTS := {"wide": [[Vector3(0.9, 2.35, 16.2), Vector3(0.05, 1.72, -3.0), 27.6], [Vector3(0.0, 2.35, 15.0), Vector3(-0.45, 1.72, -3.0), 27.2]],
	"brothers": [[Vector3(1.9, 2.35, 5.6), Vector3(4.55, 2.35, 1.0), 27.0], [Vector3(2.5, 2.35, 5.9), Vector3(4.7, 2.40, 1.0), 25.0]],
	"hanuman": [[Vector3(-1.0, 1.5, 4.6), Vector3(1.7, 1.95, 0.1), 34.0], [Vector3(-1.5, 1.5, 4.3), Vector3(0.9, 1.95, -0.1), 34.0]],
	"left": [[Vector3(-2.6, 1.7, 7.4), Vector3(-4.5, 1.15, 1.8), 30.0], [Vector3(-3.1, 1.7, 7.0), Vector3(-4.6, 1.15, 1.8), 28.0]],
	"far": [[Vector3(1.0, 2.2, 3.0), Vector3(-0.2, 1.9, -8.0), 34.0], [Vector3(1.0, 2.2, 3.0), Vector3(-0.2, 1.9, -8.0), 34.0]],
	"still": [[EYE, Vector3(-0.35, 1.72, -3.0), 27.6], [EYE, Vector3(-0.35, 1.72, -3.0), 27.6]]}


func _camera(t: float) -> void:
	var c: Array = CUTS[opt.get("cut", "still")]
	var u := smoothstep(0.0, 1.0, (t - float(opt.from)) / maxf(float(opt.to) - float(opt.from), 0.1))
	cam.fov = lerpf(c[0][2], c[1][2], u)
	cam.look_at_from_position(c[0][0].lerp(c[1][0], u), c[0][1].lerp(c[1][1], u))


func ground(z: float) -> float: # the beach climbs out of the water and then lies level
	return -0.55 + 0.135 * minf(z + 4.0, 6.0) + 0.02 * maxf(z - 2.0, 0.0)


func _shore() -> void:
	# the beach: a tilted sheet of sand, a little uneven
	var pts := PackedVector3Array()
	var tris := []
	for j in 31:
		for i in 61:
			var x := (i - 30) * 1.0 + rng.randf_range(-0.3, 0.3)
			var z := j * 0.7 - 5.0 + rng.randf_range(-0.2, 0.2)
			pts.append(Vector3(x, ground(z) + rng.randf_range(-0.05, 0.05), z))
			if i < 60 and j < 30:
				var a := j * 61 + i
				tris.append_array([a, a + 1, a + 62, a, a + 62, a + 61])
	put(flat(pts, tris), mat(Color(0.80, 0.53, 0.34), 0.95), Vector3.ZERO)
	var grey := stone_mat(Color(0.17, 0.16, 0.19), Color(0.29, 0.27, 0.30))
	var kinds := []
	for k in 8:
		kinds.append([stone(k + 3, 2, 7, 0.06), []])
	for i in 2600: # worn stones all over the shore, none on another
		var x := rng.randf_range(-13, 13)
		var z := rng.randf_range(-3.4, 11.0)
		var s := rng.randf_range(0.18, 0.62) * (1.2 if z < 5.0 else 0.8)
		var free := true
		for p in _laid:
			if Vector2(x - p.x, z - p.y).length() < (s + p.z) * 0.80:
				free = false
				break
		if not free:
			continue
		_laid.append(Vector3(x, z, s))
		kinds[i % 8][1].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * 1.15, s * 0.52, s)), Vector3(x, ground(z) + s * 0.12, z)))
	for k in kinds:
		many(k[0], grey, k[1])
		for x in k[1]:
			solid(k[0], x)


var _laid := [Vector3(4.9, 1.0, 1.9), Vector3(-5.2, 1.6, 1.9), Vector3(-2.3, 2.5, 0.75), Vector3(-4.4, 2.9, 0.7)] ## x, z, size of what is already there


func _bridge() -> void:
	var grey := stone_mat(Color(0.165, 0.155, 0.185), Color(0.28, 0.26, 0.29))
	var kinds := []
	for k in 16: # the far ones have fewer planes
		kinds.append([stone(k + 40, 2 if k < 8 else 1, 8, 0.07), []])
	var n := 0
	var t := -0.02
	while t < 1.0:
		var p := way(t)
		var on := (way(t + 0.01) - p).normalized()
		var side := on.cross(Vector3.UP)
		for c in 9:
			var off := (c - 4) * 0.52 + rng.randf_range(-0.16, 0.16)
			var edge := absf(off) / 2.2
			for low in (2 if edge > 0.7 else 1):
				var s := rng.randf_range(0.34, 0.52)
				var at := p + side * (off * (1.0 + low * 0.18)) + on * rng.randf_range(-0.2, 0.2)
				at.y = p.y - 0.12 - edge * edge * 0.16 - low * 0.42
				kinds[n % 8 + (0 if t < 0.10 else 8)][1].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * 1.1, s * 0.62, s)), at))
				n += 1
		t += 0.0039 * (1.0 + t)
	for k in kinds:
		many(k[0], grey, k[1])
		for x: Transform3D in k[1]:
			if x.origin.z > -30.0:
				solid(k[0], x)
	# the far shore
	var green := mat(Color(0.16, 0.30, 0.08), 0.95)
	var l := []
	for i in 60:
		var a := rng.randf_range(-1, 1)
		var s := rng.randf_range(1.5, 4.0) * (1.15 - absf(a))
		l.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * 1.3, s, s)), way(1.0) + Vector3(a * 20 - 3, 0.0 + 2.0 * (1.0 - a * a) * rng.randf(), -20 + rng.randf_range(-10, 10))))
	many(stone(77, 1, 5, 0.12), green, l, false)


func _green() -> void:
	var w := PolyGreen.wind()
	for p in [[Vector3(-7.6, 0.0, -0.6), 5.4, Vector3(1.9, 0, 0.6), 3], [Vector3(-8.9, 0.1, 1.0), 4.2, Vector3(1.3, 0, 0.9), 4], [Vector3(8.0, 0.1, -0.8), 5.8, Vector3(-1.5, 0, 0.5), 5], [Vector3(9.3, 0.1, 1.4), 4.4, Vector3(-1.1, 0, 0.9), 6]]:
		put(PolyGreen.palm(p[3], p[1], p[2]), w, p[0])
	var far := []
	for i in 26: # the island has them too
		var a := rng.randf_range(-1, 1)
		far.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.1)), way(1.0) + Vector3(a * 21 - 3, 0.6 + 1.6 * (1.0 - a * a), -14 + rng.randf_range(-6, 6))))
	many(PolyGreen.palm(9, 6.0, Vector3(1.5, 0, 0)), w, far, false)
	var lists := {"plant": [], "fern": [], "grass": [], "bush": [], "red": []}
	var spots := [["bush", -6.5, 3.4, 0.85], ["red", -5.6, 5.4, 0.7], ["plant", -5.0, 4.6, 0.9], ["fern", -5.4, 4.3, 0.9], ["plant", -7.6, 1.4, 1.5], ["bush", 6.4, 2.6, 0.8], ["red", 5.2, 4.6, 0.7], ["plant", 4.4, 4.2, 0.85], ["fern", 4.9, 3.9, 0.9],
		["plant", 6.6, 0.4, 1.5], ["fern", 3.1, 2.7, 0.75], ["fern", -3.2, 3.7, 0.7], ["plant", -4.9, 6.6, 0.8], ["fern", -3.9, 7.6, 0.8], ["bush", 5.2, 7.2, 0.62], ["plant", 4.2, 7.8, 0.75], ["fern", 3.2, 8.4, 0.7], ["red", -4.6, 8.3, 0.5], ["fern", 0.7, 5.3, 0.55]]
	for s in spots:
		lists[s[0]].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s[3]), Vector3(s[1], ground(s[2]), s[2])))
	for i in 150: # grass between the stones, thicker towards the sides
		var x := rng.randf_range(-9, 9)
		var z := rng.randf_range(1.6, 9.5)
		if rng.randf() < 0.25 + absf(x) / 8.0:
			lists.grass.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.4)), Vector3(x, ground(z) - 0.02, z)))
	many(PolyGreen.plant(1), w, lists.plant)
	many(PolyGreen.fern(2), w, lists.fern)
	many(PolyGreen.grass(3), w, lists.grass)
	many(PolyGreen.bush(4), w, lists.bush)
	many(PolyGreen.bush(5, Color(0.30, 0.52, 0.20), Color(0.93, 0.25, 0.30)), w, lists.red)


var who := {}
var rock: Material


func _boulder(seed_v: int, size: Vector3, name_wide := 0.0) -> Dictionary: # {node, solid, name}
	var m := stone(seed_v, 2, 8, 0.05)
	var n := put(m, rock, Vector3.ZERO, size)
	return {"n": n, "f": m.get_faces(), "size": size, "d": name_on(Vector3.ZERO, Vector3(0, 0, 1), name_wide) if name_wide > 0.0 else null}


func _set_boulder(b: Dictionary, at: Vector3, turn: float) -> void:
	b.n.transform = Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(b.size), at)
	b.x = b.n.transform
	b.i = b.x.affine_inverse()
	if b.d:
		var y := (Vector3(0.3, 2.35, 15.5) - at).normalized()
		var x := Vector3.UP.cross(y).normalized()
		b.d.global_transform = Transform3D(Basis(x, y, x.cross(y)), at + y * b.size.z * 0.5)


func _people() -> void:
	rock = stone_mat(Color(0.055, 0.052, 0.062), Color(0.135, 0.127, 0.145))
	for r in [[5, Vector3(4.9, 0.0, 1.0), Vector3(1.9, 1.0, 1.7), 0.4], [9, Vector3(-5.5, 0.0, 0.9), Vector3(1.6, 1.15, 1.3), 0.9]]:
		var m := stone(r[0], 2, 10, 0.05)
		solid(m, put(m, rock, r[1], r[2], r[3]).transform)
	who.rama = person("rama", Vector3(4.15, 0, 1.35), -1.25, 1.10, ["open", "grip"])
	who.lakshmana = person("lakshmana", Vector3(5.38, 0, 0.85), -0.95, 1.08, ["open", "grip"])
	who.hanuman = person("hanuman_empty", Vector3(2.0, 0, 0.2), -1.48, 1.16, ["flat", "flat"])
	who.stone = _boulder(21, Vector3(0.86, 0.66, 0.74), 0.72)
	for i in 4:
		who["w%d" % i] = person("worker%d" % (i % 3 + 1), Vector3.ZERO, PI, 0.98, ["flat", "flat"])
		who["s%d" % i] = _boulder(30 + i, Vector3(0.60, 0.46, 0.52) * (1.0 + 0.10 * (i % 2)), 0.5)
	who.sugriva = person("sugriva_bare", Vector3(-4.75, 0.0, 1.75), 0.95, 1.06, ["flat", "grip"])
	who.lap = _boulder(61, Vector3(0.35, 0.27, 0.32), 0.42)
	who.brush = holder(func() -> void: rod(Vector3(0, -0.13, 0), Vector3(0, 0.10, 0), [0.004, 0.012, 0.009, 0.009, 0.012], mat(Color(0.80, 0.62, 0.35)), 5))
	who.jambavan = person("jambavan", Vector3(-5.35, 0.0, 2.5), 1.05, 1.16, ["open", "grip"])
	who.staff = staff()
	who.angada = person("angada", Vector3(-2.35, 0.0, 1.7), 1.0, 1.05, ["flat", "flat"])
	who.load = _boulder(63, Vector3(0.46, 0.36, 0.38), 0.0)
	holder(func() -> void: gada(Vector3.ZERO, Vector3.UP, 1.0)).transform = Transform3D(Basis(Quaternion(Vector3.UP, Vector3(-0.80, 0.30, 0.35).normalized())), Vector3(0.75, 0.62, 3.1)) # laid down to have both hands free


func _stand(f: Node3D, l: Array, r: Array) -> void: # he stands as high as the ground under his feet
	var a: Vector3 = f.global_transform * Vector3(l[0], 0, l[1])
	var b: Vector3 = f.global_transform * Vector3(r[0], 0, r[1])
	var on := f.global_transform.basis.orthonormalized() * Vector3.BACK
	var y0 := tread(a.x, a.z, on, f.scale.y).y
	var y1 := tread(b.x, b.z, on, f.scale.y).y
	f.position.y = minf(y0, y1) * 0.7 + 0.3 * maxf(y0, y1)


func _overhead(f: Node3D, b: Dictionary, high: float, t: float, seed_v: float) -> void:
	var own := f.global_transform.basis.orthonormalized()
	var top := bone_at(f, "DEF-head") + Vector3.UP * (high * f.scale.y) + own * Vector3(0.0, 0.0, 0.03)
	_set_boulder(b, top + Vector3(0, b.size.y * 0.80 + 0.012 * sin(t * 5.0 + seed_v), 0), f.rotation.y + seed_v)
	for q in [["L", 1.0], ["R", -1.0]]: # the palms lie where his arms come up under the stone
		var from: Vector3 = b.n.position + own * Vector3(q[1] * b.size.x * 0.70, -2.0, 0.04)
		var h := meet(b, from, Vector3.UP)
		if h.is_empty():
			continue
		palm(f, q[0], h[0], h[1], own * Vector3(q[1] * 0.75, 0.55, -0.45), own * Vector3(q[1], -0.35, 0.55))


func _moment(t: float) -> void:
	_camera(t)
	var br := sin(t * 1.5) * 0.012 # breath
	# Rama shows where the bridge goes
	var f: Node3D = who.rama
	var l := [0.13, 0.12, 0.25]
	var r := [-0.12, -0.10, -0.35]
	_stand(f, l, r)
	begin(f, t, {"DEF-spine.002": [-0.04 + br, -0.10, 0.0], "DEF-head": [0.02, -0.12 + 0.10 * sin(t * 0.5), 0.0]}, 0.02)
	feet(f, l, r)
	var own := f.global_transform.basis.orthonormalized()
	point(f, "L", bone_at(f, "DEF-upper_arm.L") + own * Vector3(0.30 + 0.12 * sin(t * 0.55), -0.13 + 0.04 * sin(t * 0.8), 1.0), 0.97, own * Vector3(0.4, -1, 0), Vector3(0, 0.9, 0) - own * Vector3(0.5, 0, 0))
	grip(f, "R", f.global_transform * Vector3(-0.42, 1.06 + br, 0.30), Vector3(0, 1, 0) + own * Vector3(-0.05, 0, 0.06))
	# Lakshmana listens
	f = who.lakshmana
	l = [0.14, 0.05, 0.35]
	r = [-0.14, 0.02, -0.30]
	_stand(f, l, r)
	begin(f, t + 0.7, {"DEF-spine.002": [-0.05 + br, 0, 0.0], "DEF-head": [0.0, 0.10 - 0.12 * sin(t * 0.6), 0.0]}, 0.01)
	feet(f, l, r)
	own = f.global_transform.basis.orthonormalized()
	grip(f, "R", f.global_transform * Vector3(-0.44, 1.04 - br, 0.28), Vector3(0, 1, 0) + own * Vector3(-0.10, 0, 0.10))
	# Hanuman carries the greatest stone to the bridge
	f = who.hanuman
	var u := 0.42 * t
	walk(f, func(s: float) -> Vector3: return Vector3(2.45 - s * 0.94, 0, 0.25 - s * 0.30), u, 0.60, 0.13, t, {"DEF-spine.002": [-0.06, 0, 0.02 * sin(t * 4.0)], "DEF-head": [-0.10, 0.25, 0.0]}, 0.05)
	_overhead(f, who.stone, 0.30, t, 0.4)
	for i in 4:
		f = who["w%d" % i]
		walk(f, func(s: float) -> Vector3: return way((s + 3.6 + i * 4.6) / 150.0) + Vector3((i % 2) * 0.9 - 0.45, 0, 0), 0.62 * t, 0.56, 0.11, t + i, {"DEF-spine.002": [-0.05, 0, 0]}, 0.05)
		_overhead(f, who["s%d" % i], 0.28, t, i * 1.3)
	# Sugriva writes the name
	f = who.sugriva
	f.position.y = 0.30
	begin(f, t, {"DEF-spine.001": [0.16, 0, 0], "DEF-spine.003": [0.14 + br, 0, 0], "DEF-head": [0.20, 0.0, 0.0]}, 0.47)
	feet(f, [0.24, 0.46, 0.25], [-0.20, 0.40, -0.25])
	own = f.global_transform.basis.orthonormalized()
	_set_boulder(who.lap, f.global_transform * Vector3(0.03, 0.80, 0.54), 0.3)
	var h := meet(who.lap, who.lap.n.position + own * Vector3(0.9, 0.12, -0.10), own * Vector3(-1, 0, 0))
	palm(f, "L", h[0], h[1], own * Vector3(-0.2, 0.25, 1.0))
	var pen := own * Vector3(-0.12 + 0.05 * sin(t * 2.2), 0.02 + 0.03 * sin(t * 5.1), 0)
	h = meet(who.lap, who.lap.n.position + pen + own * Vector3(-0.75, 0.35, 0.45), -(own * Vector3(-0.75, 0.35, 0.45)).normalized())
	var tilt := (own * Vector3(-0.45, 0.75, 0.25)).normalized()
	grip(f, "R", h[0] + tilt * 0.14, tilt)
	who.brush.global_transform = in_hand(f, "R")
	# Jambavan leans on his staff
	f = who.jambavan
	l = [0.16, 0.06, 0.35]
	r = [-0.16, 0.0, -0.25]
	_stand(f, l, r)
	begin(f, t + 1.3, {"DEF-spine.002": [0.06 + br, 0, 0], "DEF-head": [0.14, 0.06 * sin(t * 0.7), 0]}, 0.03)
	feet(f, l, r)
	var g := f.global_transform * Vector3(-0.44, 0, 0.44)
	g = ground_at(g.x, g.z)
	grip(f, "R", g + Vector3.UP * 1.25, Vector3.UP)
	who.staff.global_transform = Transform3D(Basis.IDENTITY, g + Vector3.UP * 1.25)
	# Angada brings the next one, held against his breast
	f = who.angada
	walk(f, func(s: float) -> Vector3: return Vector3(-2.75 + s * 0.97, 0, 1.95 - s * 0.22), 0.26 * t, 0.5, 0.14, t, {"DEF-spine.001": [-0.05, 0, 0], "DEF-spine.002": [-0.07, 0, 0], "DEF-head": [0.05, 0.25, 0]}, 0.09)
	own = f.global_transform.basis.orthonormalized()
	_set_boulder(who.load, f.global_transform * Vector3(0, 1.22 + 0.01 * sin(t * 5.0), 0.50), f.rotation.y + 0.6)
	for q in [["L", 1.0], ["R", -1.0]]:
		h = meet(who.load, who.load.n.position + own * Vector3(q[1] * 1.0, -0.42, 0.02), own * Vector3(-q[1], 0.32, 0).normalized())
		if not h.is_empty():
			palm(f, q[0], h[0], h[1], own * Vector3(-q[1] * 0.35, -0.1, 1.0), own * Vector3(q[1] * 0.8, -1, -0.5))
