extends PolyStage
## The building of the bridge, late in the day: Rama and Lakshmana on the rock,
## Hanuman with the greatest stone, the line of vanaras out over the sea.
##   godot --rendering-driver vulkan res://slice/poly/scenes/bridge.tscn -- out=/tmp/x.png

const EYE := Vector3(0.3, 2.35, 15.5)
const UP_L := {"DEF-upper_arm.L": [0.62, 0.74, 0.16], "DEF-forearm.L": [-0.20, 0.96, 0.10], "DEF-hand.L": [-0.35, 0.85, 0.2]}
const UP_R := {"DEF-upper_arm.R": [-0.62, 0.74, 0.16], "DEF-forearm.R": [0.20, 0.96, 0.10], "DEF-hand.R": [0.35, 0.85, 0.2]}
const STRIDE := {"DEF-thigh.L": [0.10, -0.86, 0.50], "DEF-shin.L": [0.02, -0.98, -0.12], "DEF-foot.L": [0.1, -0.45, 1.0], "DEF-thigh.R": [-0.12, -0.93, -0.30], "DEF-shin.R": [-0.04, -0.86, -0.50], "DEF-foot.R": [-0.1, -0.75, 0.7]}


func way(t: float) -> Vector3: # the bridge: from the shore out to the island
	return Vector3(0.6 - 12.0 * t - 30.0 * t * t, 0.45, -1.6 - 150.0 * t)


func _ready() -> void:
	rng.seed = 11
	var out := "/tmp/bridge.png"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	light(Vector3(-9, 5.4, 9.0), Color(1.0, 0.85, 0.68), 3.3, Color(0.47, 0.72, 0.82), Color(0.97, 0.86, 0.73), 0.9, 0.0006, Color(0.80, 0.72, 0.66))
	sea(0.0, Color(0.035, 0.135, 0.165), Color(0.36, 0.42, 0.42))
	clouds(420, 95.0, Color(0.80, 0.79, 0.81), Vector3(0, 0, -1), 1500.0)
	_shore()
	_bridge()
	_people()
	look(EYE, Vector3(-0.35, 1.72, -3.0), 27.6)
	shoot(out)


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
	# the far shore
	var green := mat(Color(0.16, 0.30, 0.08), 0.95)
	var l := []
	for i in 60:
		var a := rng.randf_range(-1, 1)
		var s := rng.randf_range(1.5, 4.0) * (1.15 - absf(a))
		l.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * 1.3, s, s)), way(1.0) + Vector3(a * 20 - 3, 0.0 + 2.0 * (1.0 - a * a) * rng.randf(), -20 + rng.randf_range(-10, 10))))
	many(stone(77, 1, 5, 0.12), green, l, false)


func _carry(f: Node3D, size: Vector3, seed_v: int, named := true, up := 0.0) -> void:
	var a := bone_at(f, "DEF-hand.L")
	var b := bone_at(f, "DEF-hand.R")
	var at := (a + b) * 0.5 + Vector3(0, size.y * 0.86 + up, 0)
	put(stone(seed_v, 2, 8, 0.05), stone_mat(Color(0.055, 0.052, 0.062), Color(0.135, 0.127, 0.145)), at, size, seed_v)
	if named:
		var eye := EYE
		name_on(at + (eye - at).normalized() * size.z * 0.5, eye, size.x * 0.85)


func _people() -> void:
	var dark := stone_mat(Color(0.055, 0.052, 0.062), Color(0.135, 0.127, 0.145))
	# the rock where Rama stands
	put(stone(5, 2, 10, 0.05), dark, Vector3(4.9, 0.0, 1.0), Vector3(1.9, 1.0, 1.7), 0.4)
	var top := 0.92
	person("rama", Vector3(4.15, top, 1.35), -1.30, 1.10, {"DEF-spine.002": [-0.05, 0.0, 0.0], "DEF-head": [0.02, 0.0, 0.0]},
		{"DEF-upper_arm.R": [-0.42, -0.86, 0.10], "DEF-forearm.R": [-0.18, -0.10, 0.97], "DEF-upper_arm.L": [0.52, -0.16, 0.84], "DEF-forearm.L": [0.10, 0.12, 0.98], "DEF-hand.L": [0.0, 0.25, 0.95],
		"DEF-thigh.L": [0.10, -0.98, 0.16], "DEF-shin.L": [0.03, -0.99, -0.05], "DEF-thigh.R": [-0.16, -0.97, -0.10], "DEF-shin.R": [-0.06, -0.98, -0.16]})
	person("lakshmana", Vector3(5.35, top - 0.06, 0.8), -1.12, 1.08, {"DEF-head": [0.0, 0.15, 0.0]},
		{"DEF-upper_arm.R": [-0.40, -0.90, 0.05], "DEF-forearm.R": [-0.20, -0.30, 0.93], "DEF-upper_arm.L": [0.30, -0.93, -0.10], "DEF-forearm.L": [-0.05, -0.90, 0.40]})
	# Hanuman goes onto the bridge with the greatest of the stones
	var h := person("hanuman_empty", Vector3(2.0, 0.42, 0.2), -1.48, 1.16, {"DEF-spine.002": [-0.10, 0, 0], "DEF-head": [-0.12, 0.0, 0.0]}, _with([UP_L, UP_R, STRIDE]))
	_carry(h, Vector3(1.0, 0.72, 0.85), 21)
	for i in 4:
		var p := way(0.008 + i * 0.036)
		var w := person("worker%d" % (i % 3 + 1), p + Vector3((i % 2) * 0.7 - 0.3, 0.12, 0), PI + 0.10, 0.98, {}, _with([UP_L, UP_R, STRIDE]))
		_carry(w, Vector3(0.66, 0.50, 0.56) * (1.0 + 0.15 * (i % 2)), 30 + i, i < 3)
	# Sugriva has sat down to write the name; Jambavan watches over it
	put(stone(9, 2, 10, 0.05), dark, Vector3(-5.5, 0.0, 0.9), Vector3(1.6, 1.15, 1.3), 0.9)
	person("sugriva_bare", Vector3(-4.75, 0.42, 1.75), 0.95, 1.06, {"DEF-spine.001": [0.22, 0, 0], "DEF-spine.003": [0.16, 0, 0], "DEF-head": [0.22, 0, 0]},
		{"DEF-thigh.L": [0.34, 0.02, 0.94], "DEF-shin.L": [0.06, -0.98, 0.14], "DEF-thigh.R": [-0.30, -0.22, 0.92], "DEF-shin.R": [-0.05, -0.96, -0.24],
		"DEF-upper_arm.L": [0.25, -0.66, 0.70], "DEF-forearm.L": [-0.45, -0.05, 0.89], "DEF-upper_arm.R": [-0.25, -0.62, 0.74], "DEF-forearm.R": [0.40, 0.02, 0.91]}, 0.62)
	put(stone(61, 2, 8, 0.05), dark, Vector3(-3.92, 1.02, 2.30), Vector3(0.46, 0.38, 0.42), 0.3)
	var eye := EYE
	name_on(Vector3(-3.92, 1.05, 2.30) + (eye - Vector3(-3.92, 1.05, 2.3)).normalized() * 0.3, eye, 0.55)
	put(stone(62, 2, 8, 0.05), dark, Vector3(-3.75, 0.22, 2.2), Vector3(0.62, 0.48, 0.55), 1.3)
	var j := person("jambavan", Vector3(-5.55, 0.26, 2.0), 1.15, 1.16, {"DEF-spine.002": [0.08, 0, 0], "DEF-head": [0.12, 0, 0]}, {"DEF-upper_arm.R": [-0.30, -0.80, 0.50], "DEF-forearm.R": [-0.45, 0.10, 0.88]})
	staff(bone_at(j, "DEF-hand.R") + Vector3(-0.06, 0, 0.06), 0.22, 2.35)
	gada(Vector3(0.75, 0.62, 3.1), Vector3(-0.80, 0.30, 0.35), 1.0) # laid down to have both hands free
	# Angada lifts the next one
	person("angada", Vector3(-2.35, 0.12, 1.7), 1.0, 1.05, {"DEF-spine.001": [0.10, 0, 0], "DEF-head": [-0.10, -0.25, 0]},
		{"DEF-upper_arm.L": [0.35, -0.55, 0.75], "DEF-forearm.L": [-0.35, 0.10, 0.93], "DEF-upper_arm.R": [-0.35, -0.55, 0.75], "DEF-forearm.R": [0.35, 0.10, 0.93],
		"DEF-thigh.L": [0.22, -0.92, 0.30], "DEF-shin.L": [0.05, -0.97, -0.22], "DEF-thigh.R": [-0.22, -0.94, -0.12], "DEF-shin.R": [-0.08, -0.95, -0.28]})
	put(stone(63, 2, 8, 0.05), dark, Vector3(-2.35 + sin(1.0) * 0.80, 1.50, 1.7 + cos(1.0) * 0.80), Vector3(0.55, 0.42, 0.46), 0.6)


func _with(list: Array) -> Dictionary:
	var o := {}
	for d in list:
		o.merge(d)
	return o
