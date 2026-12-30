class_name SliceSeaLife
extends Node3D
## The living floor of the sea along a road that has opened (extras/ocean.gd): rippled sand, coral, weed, shells, starfish,
## fish the water left behind. Made when it opens, always the same at the same place; nothing here is solid.
## The middle of the road stays low; what is tall stands by the walls. Another place: SliceSeaLife.new(lv, from, dir, far, half).

const REDS := [Color(0.62, 0.12, 0.07), Color(0.70, 0.26, 0.09), Color(0.58, 0.37, 0.12), Color(0.50, 0.12, 0.28), Color(0.52, 0.42, 0.36)]
const GREENS := [Color(0.13, 0.24, 0.05), Color(0.24, 0.27, 0.06), Color(0.30, 0.17, 0.05), Color(0.08, 0.20, 0.11)]
static var _shapes := {} ## name -> [Mesh, ...]
static var _weed_mat: ShaderMaterial
static var _coral_mat: StandardMaterial3D

var lv: SliceLevel
var t := 0.0
var fish: Array = [] ## {n, at, yaw, next, hop, up}
var _sand: ShaderMaterial
var _end := INF


func _init(level: SliceLevel, from: Vector3, dir: Vector3, far: float, half := 3.6) -> void:
	lv = level
	name = "SeaLife"
	shapes()
	var side := dir.cross(Vector3.UP)
	add_child(_floor(from, dir, side, far, half + 1.1))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(roundi(from.x / 6.0), roundi(from.z / 6.0)))
	var lies := {}
	var wide := half + 1.0
	for i in int(far * 13.0):
		var m := rng.randf_range(1.5, far - 0.5)
		var s := rng.randf_range(-1.0, 1.0)
		s = signf(s) * pow(absf(s), 0.62) * wide
		var p := from + dir * m + side * s
		p.y = lv.height_at(p.x, p.z)
		var deep := SliceCountry.WATER - p.y
		if deep < 0.7:
			continue
		var garden := 0.5 + 0.5 * sin(m * 0.42 + rng.seed % 7) * cos(s * 0.4 + m * 0.13) # it grows in patches
		var by := absf(s) / half
		var kind := ""
		var size := rng.randf_range(0.75, 1.3)
		var luck := rng.randf()
		if by > 0.70 and deep > 1.4 and luck < 0.15 + 0.5 * garden:
			kind = ["branch", "branch", "fan", "table", "brain", "weed", "weed"][rng.randi() % 7]
			size *= lerpf(0.8, 1.35, smoothstep(0.7, 1.15, by))
		elif by > 0.42 and luck < 0.10 + 0.32 * garden:
			kind = ["small", "brain", "tuft", "tuft", "small"][rng.randi() % 5]
			size *= 0.62
		elif luck < 0.34:
			kind = ["shell", "shell", "star", "pebble", "pebble", "tuft"][rng.randi() % 6]
			size *= rng.randf_range(0.7, 1.7) if kind == "shell" else 0.8
		if kind == "":
			continue
		var g := lv.world.grad(p.x, p.z)
		var up := Vector3(-g.x, 1.0, -g.y).normalized()
		if kind in ["branch", "fan", "weed", "table"]:
			up = up.lerp(Vector3.UP, 0.8).normalized()
		var b := Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, rng.randf() * TAU)
		var key := "%s|%d" % [kind, rng.randi() % shapes()[kind].size()]
		lies.get_or_add(key, []).append(Transform3D(b.scaled(Vector3.ONE * size), p - Vector3(0, 0.03, 0)))
	for key: String in lies:
		var kind := key.get_slice("|", 0)
		var mm := SliceBoulders.many(shapes()[kind][int(key.get_slice("|", 1))], lies[key], _weed_mat if kind in ["weed", "tuft", "fan"] else _coral_mat)
		mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if kind in ["branch", "table", "fan", "brain"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mm.set_meta("dressed", true)
		add_child(mm)
	for i in int(far / 4.0): # those who did not get away in time
		var p := from + dir * rng.randf_range(4.0, far - 1.0) + side * rng.randf_range(-0.82, 0.82) * half
		if SliceCountry.WATER - lv.height_at(p.x, p.z) < 1.2:
			continue
		var n := MeshInstance3D.new()
		n.mesh = shapes()["fish"][rng.randi() % shapes()["fish"].size()]
		n.material_override = _coral_mat
		n.scale = Vector3.ONE * rng.randf_range(0.8, 1.7)
		n.set_meta("dressed", true)
		add_child(n)
		fish.append({"n": n, "at": p, "yaw": rng.randf() * TAU, "next": rng.randf_range(0.0, 1.4), "hop": 9.0, "way": Vector3.ZERO, "roll": 1.45, "tired": rng.randf_range(0.7, 1.3)})


## The water comes back: all this goes under and is gone.
func drown(secs := 2.5) -> void:
	_end = secs


func _process(dt: float) -> void:
	t += dt
	_end -= dt
	if _end <= 0.0:
		queue_free()
		return
	_sand.set_shader_parameter("age", t)
	_sand.set_shader_parameter("t", t)
	_weed_mat.set_shader_parameter("t", t)
	for f in fish: # they lie still, then beat with the tail and leap a little way
		f.next -= dt
		f.hop += dt
		if f.next <= 0.0:
			f.next = randf_range(0.5, 2.2) * f.tired * (1.0 + t * 0.05)
			f.hop = 0.0
			f.way = Vector3(sin(f.yaw), 0, cos(f.yaw)) * randf_range(0.1, 0.45)
			f.turn = randf_range(-1.6, 1.6)
			if lv.hero and lv.hero.position.distance_to(f.at) < 9.0:
				SliceBits.of(lv).throw("drop", 3, f.at + Vector3(0, 0.1, 0), {"dir": Vector3.UP, "spread": 60.0, "speed": [0.8, 2.2], "fall": 13.0, "life": [0.25, 0.5], "size": [0.02, 0.05], "colours": SliceOcean.FOAM})
		var k: float = minf(f.hop / 0.34, 1.0)
		if k < 1.0:
			f.at += f.way * dt / 0.34
			f.yaw += f.get("turn", 0.0) * dt / 0.34
		var up := 0.26 * sin(k * PI) if k < 1.0 else 0.0
		var beat := sin(t * 34.0) * (0.45 if f.hop < 0.55 else 0.0)
		var n: Node3D = f.n
		var s := n.scale.x
		n.position = Vector3(f.at.x, lv.height_at(f.at.x, f.at.z) + 0.05 * s + up, f.at.z)
		n.basis = (Basis(Vector3.UP, f.yaw + beat * 0.4) * Basis(Vector3.BACK, f.roll) * Basis(Vector3.UP, beat)).scaled(Vector3.ONE * s)


func _floor(from: Vector3, dir: Vector3, side: Vector3, far: float, half: float) -> MeshInstance3D:
	const NX := 12
	var nz := ceili(far) + 1
	var pos := PackedVector3Array()
	var nor := PackedVector3Array()
	var uv := PackedVector2Array()
	for j in nz:
		for i in NX:
			var m := far * j / (nz - 1)
			var p := from + dir * m + side * lerpf(-half, half, float(i) / (NX - 1))
			var g := lv.world.grad(p.x, p.z)
			pos.append(Vector3(p.x, lv.height_at(p.x, p.z) + 0.035, p.z))
			nor.append(Vector3(-g.x, 1, -g.y).normalized())
			uv.append(Vector2(float(i) / (NX - 1), m))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = nor
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = SliceSea._weave(NX, nz)
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_sand = ShaderMaterial.new()
	_sand.shader = load("res://slice/sea_floor.gdshader")
	_sand.set_shader_parameter("water_f", load("res://slice/assets/env/water/water_f.png"))
	_sand.set_shader_parameter("stones", load("res://slice/assets/env/ganges_river_pebbles/ganges_river_pebbles_diff_1k.jpg"))
	_sand.render_priority = -1
	var n := MeshInstance3D.new()
	n.mesh = out
	n.material_override = _sand
	n.set_meta("dressed", true)
	return n


# ------------------------------------------------------------------ what lies there
static func shapes() -> Dictionary:
	if _shapes.is_empty():
		_weed_mat = ShaderMaterial.new()
		_weed_mat.shader = load("res://slice/sea_weed.gdshader")
		_coral_mat = SliceStrand._skin(0.42)
		var rng := RandomNumberGenerator.new()
		rng.seed = 808
		_shapes = {"branch": [], "small": [], "fan": [], "table": [], "brain": [], "weed": [], "tuft": [], "star": [], "pebble": [], "fish": [], "shell": range(3).map(func(i): return SliceStrand._shell(i))}
		for i in 5:
			_shapes.branch.append(_made(func(st): _branch(st, rng, REDS[i], 0.95, 4)))
		for i in 4:
			_shapes.small.append(_made(func(st): _branch(st, rng, REDS[(i + 1) % 5], 0.42, 3)))
			_shapes.fan.append(_made(func(st): _fan(st, rng, [REDS[3], REDS[1], Color(0.45, 0.20, 0.55), REDS[2]][i])))
			_shapes.weed.append(_made(func(st): _weed(st, rng, GREENS[i], 9, 1.45)))
			_shapes.tuft.append(_made(func(st): _weed(st, rng, GREENS[(i + 1) % 4], 13, 0.34)))
			_shapes.fish.append(_made(func(st): _fish(st, [Color(0.62, 0.68, 0.70), Color(0.92, 0.56, 0.16), Color(0.30, 0.48, 0.66), Color(0.80, 0.74, 0.50)][i], i)))
		for i in 3:
			_shapes.table.append(_made(func(st): _table(st, rng, REDS[[2, 4, 1][i]])))
			_shapes.brain.append(_made(func(st): _brain(st, rng, [Color(0.36, 0.38, 0.17), Color(0.48, 0.34, 0.18), Color(0.40, 0.23, 0.27)][i])))
			_shapes.star.append(_made(func(st): _star(st, [Color(0.80, 0.24, 0.10), Color(0.82, 0.54, 0.16), Color(0.44, 0.22, 0.46)][i])))
			_shapes.pebble.append(_made(func(st): _pebbles(st, rng)))
	return _shapes


static func _made(how: Callable) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	how.call(st)
	return st.commit()


static func _limb(st: SurfaceTool, a: Vector3, b: Vector3, ra: float, rb: float, c0: Color, c1: Color, sides := 6) -> void:
	var f := (b - a).normalized()
	var u := f.cross(Vector3.UP if absf(f.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := f.cross(u)
	for i in sides:
		var p := u * cos(TAU * i / sides) + v * sin(TAU * i / sides)
		var q := u * cos(TAU * (i + 1) / sides) + v * sin(TAU * (i + 1) / sides)
		SliceStrand._tri(st, a + p * ra, a + q * ra, b + q * rb, c0, p + q)
		SliceStrand._tri(st, a + p * ra, b + q * rb, b + p * rb, c1, p + q)
		SliceStrand._tri(st, b + p * rb, b + q * rb, b + f * rb * 0.8, c1.lightened(0.25), p + q + f)


static func _branch(st: SurfaceTool, rng: RandomNumberGenerator, col: Color, tall: float, forks: int) -> void:
	var grow := [] # [at, dir, long, r, left]
	for i in 4:
		var a := TAU * i / 4.0 + rng.randf_range(-0.4, 0.4)
		grow.append([Vector3(cos(a), 0, sin(a)) * 0.05 * tall, Vector3(cos(a) * 0.55, 1.0, sin(a) * 0.55).normalized(), tall * 0.36, tall * 0.085, forks])
	while not grow.is_empty():
		var q: Array = grow.pop_back()
		var b: Vector3 = q[0] + q[1] * q[2]
		var k := 1.0 - float(q[4]) / forks
		_limb(st, q[0], b, q[3], q[3] * 0.72, col.darkened(0.45 * (1.0 - k)), col.darkened(0.3 * (1.0 - k)), 5)
		if q[4] > 1:
			for s in [-1.0, 1.0]:
				var d: Vector3 = (q[1] + Vector3(rng.randf_range(-0.6, 0.6), 0.25, rng.randf_range(-0.6, 0.6)) + (q[1] as Vector3).cross(Vector3(rng.randf_range(-1, 1), 0.2, rng.randf_range(-1, 1))).normalized() * 0.55 * s).normalized()
				grow.append([b, d, q[2] * rng.randf_range(0.62, 0.82), q[3] * 0.70, q[4] - 1])


static func _leaf(st: SurfaceTool, at: Array, wide: Array, side: Vector3, col: Color, sway: float) -> void:
	for i in at.size() - 1:
		var k0 := float(i) / (at.size() - 1)
		var k1 := float(i + 1) / (at.size() - 1)
		var q := [[at[i] - side * wide[i], k0], [at[i] + side * wide[i], k0], [at[i + 1] + side * wide[i + 1], k1], [at[i + 1] - side * wide[i + 1], k1]]
		var n: Vector3 = side.cross(at[i + 1] - at[i]).normalized()
		for v: int in [0, 1, 2, 0, 2, 3]:
			st.set_color(col)
			st.set_normal((n + Vector3(0, 0.6, 0)).normalized())
			st.set_uv(Vector2(0, q[v][1]))
			st.set_uv2(Vector2(sway, 0))
			st.add_vertex(q[v][0])


static func _weed(st: SurfaceTool, rng: RandomNumberGenerator, col: Color, many: int, tall: float) -> void:
	for i in many:
		var a := rng.randf() * TAU
		var out := Vector3(cos(a), 0, sin(a))
		var root := out * rng.randf_range(0.0, 0.18) * tall
		var h := tall * rng.randf_range(0.55, 1.1)
		var at := []
		var wide := []
		for k in 7: # it stands up and hangs over: no water bears it now
			var s := k / 6.0
			at.append(root + Vector3(0, h * sin(minf(s * 1.9, 1.9)) * 0.86, 0) + out * h * 0.62 * s * s + out.cross(Vector3.UP) * 0.05 * h * sin(s * 7.0 + i))
			wide.append((0.036 + 0.018 * sin(s * 9.0 + i)) * (1.0 - 0.75 * s) * lerpf(0.55, 1.5, clampf(tall, 0.0, 1.0)))
		_leaf(st, at, wide, out.cross(Vector3.UP), col * rng.randf_range(0.8, 1.35), tall)


static func _fan(st: SurfaceTool, rng: RandomNumberGenerator, col: Color) -> void: # veins in one plane, like a leaf without flesh
	var grow := [[Vector3(0, 0, 0), PI / 2, 0.34, 0.032, 5]]
	while not grow.is_empty():
		var q: Array = grow.pop_back()
		var d := Vector3(cos(q[1]), sin(q[1]), 0)
		var b: Vector3 = q[0] + d * q[2]
		for w: Vector3 in [Vector3(-d.y, d.x, 0), Vector3(0, 0, 1)]:
			var at := [q[0], b]
			for i in 1:
				var c := [[at[0] - w * q[3], (at[0] as Vector3).y], [at[0] + w * q[3], (at[0] as Vector3).y], [at[1] + w * q[3] * 0.75, (at[1] as Vector3).y], [at[1] - w * q[3] * 0.75, (at[1] as Vector3).y]]
				for v: int in [0, 1, 2, 0, 2, 3]:
					st.set_color(col)
					st.set_normal(Vector3(0, 0.5, 0.85))
					st.set_uv(Vector2(0, clampf(c[v][1], 0.0, 1.0)))
					st.set_uv2(Vector2(0.35, 0))
					st.add_vertex(c[v][0])
		if q[4] > 0:
			for s in ([-1.0, 1.0] if q[4] < 4 else [-1.0, 0.0, 1.0]):
				grow.append([b, q[1] + s * rng.randf_range(0.28, 0.46), q[2] * rng.randf_range(0.66, 0.82), q[3] * 0.72, q[4] - 1])


static func _table(st: SurfaceTool, rng: RandomNumberGenerator, col: Color) -> void:
	_limb(st, Vector3.ZERO, Vector3(0.04, 0.34, 0), 0.12, 0.20, col.darkened(0.55), col.darkened(0.4), 7)
	for floor_ in 2:
		var y := 0.34 + 0.20 * floor_
		var mid := Vector3(0.04 + 0.16 * floor_, y, -0.08 * floor_)
		var r := 0.44 - 0.15 * floor_
		for i in 20:
			var a := TAU * i / 20.0
			var b := TAU * (i + 1) / 20.0
			var pa := mid + Vector3(cos(a), 0.10, sin(a)) * r * (1.0 + 0.10 * sin(i * 2.6))
			var pb := mid + Vector3(cos(b), 0.10, sin(b)) * r * (1.0 + 0.10 * sin((i + 1) % 20 * 2.6))
			SliceStrand._tri(st, mid, pa, pb, col * (0.86 + 0.18 * float(i % 2)), Vector3.UP)
			SliceStrand._tri(st, mid - Vector3(0, 0.10, 0), pa - Vector3(0, 0.05, 0), pb - Vector3(0, 0.05, 0), col.darkened(0.5), Vector3.DOWN)
			SliceStrand._tri(st, pa, pb, pb - Vector3(0, 0.05, 0), col.lightened(0.3), Vector3(cos(a), 0, sin(a)))
			SliceStrand._tri(st, pa, pb - Vector3(0, 0.05, 0), pa - Vector3(0, 0.05, 0), col.lightened(0.3), Vector3(cos(a), 0, sin(a)))
	for i in 10:
		var p := Vector3(rng.randf_range(-0.3, 0.4), 0.38, rng.randf_range(-0.35, 0.3))
		_limb(st, p, p + Vector3(0, 0.09, 0), 0.03, 0.02, col, col.lightened(0.2), 4)


static func _brain(st: SurfaceTool, rng: RandomNumberGenerator, col: Color) -> void:
	const N := 18
	const K := 6
	var p := func(i: int, k: int) -> Vector3:
		var a := TAU * (i % N) / N
		var e := PI * 0.5 * k / K
		var groove := 1.0 + 0.055 * (1.0 if (i + k * 2) % 3 == 0 else -0.6) * cos(e)
		return Vector3(cos(a) * cos(e), sin(e) * 0.72, sin(a) * cos(e)) * 0.40 * groove
	for i in N:
		for k in K:
			var a: Vector3 = p.call(i, k)
			var b: Vector3 = p.call(i + 1, k)
			var c: Vector3 = p.call(i + 1, k + 1)
			var d: Vector3 = p.call(i, k + 1)
			var q := col * (1.12 if (i + k * 2) % 3 == 0 else 0.80) * lerpf(0.62, 1.1, float(k) / K)
			SliceStrand._tri(st, a, b, c, q, a + c)
			SliceStrand._tri(st, a, c, d, q, a + c)
	for i in 3:
		var a := rng.randf() * TAU
		_limb(st, Vector3(cos(a) * 0.42, -0.02, sin(a) * 0.42), Vector3(cos(a) * 0.5, 0.13, sin(a) * 0.5), 0.05, 0.03, Color(0.5, 0.2, 0.3), Color(0.8, 0.5, 0.5), 5)


static func _star(st: SurfaceTool, col: Color) -> void:
	for i in 5:
		var a := TAU * i / 5.0
		var f := Vector3(cos(a), 0, sin(a))
		var s := Vector3(-f.z, 0, f.x)
		var heart := Vector3(0, 0.055, 0)
		var tip := f * 0.21 + Vector3(0, 0.012, 0)
		for k: float in [-1.0, 1.0]:
			var bay := (f * cos(PI / 5) + s * k * sin(PI / 5)) * 0.072
			SliceStrand._tri(st, heart, tip, bay, col * (1.0 + 0.16 * k), Vector3.UP)


static func _pebbles(st: SurfaceTool, rng: RandomNumberGenerator) -> void:
	for i in 5:
		var at := Vector3(rng.randf_range(-0.22, 0.22), 0, rng.randf_range(-0.22, 0.22))
		var r := rng.randf_range(0.04, 0.11)
		var c := Color(0.52, 0.49, 0.44).lerp(Color(0.30, 0.31, 0.32), rng.randf())
		for k in 7:
			var a := TAU * k / 7.0
			var b := TAU * (k + 1) / 7.0
			var pa := at + Vector3(cos(a), 0, sin(a)) * r
			var pb := at + Vector3(cos(b), 0, sin(b)) * r
			var mid := Vector3(0, r * 0.45, 0)
			SliceStrand._tri(st, pa, pb, at + (pb - at) * 0.7 + mid, c * 0.8, pa - at)
			SliceStrand._tri(st, pa, at + (pb - at) * 0.7 + mid, at + (pa - at) * 0.7 + mid, c * 0.9, pa - at)
			SliceStrand._tri(st, at + mid * 1.25, at + (pa - at) * 0.7 + mid, at + (pb - at) * 0.7 + mid, c * 1.1, Vector3.UP)


## It looks along +z, its back up.
static func _fish(st: SurfaceTool, col: Color, which: int) -> void:
	var rings := [[0.24, 0.006, 0.010], [0.19, 0.030, 0.042], [0.10, 0.045, 0.078], [0.0, 0.042, 0.086], [-0.10, 0.026, 0.055], [-0.18, 0.010, 0.022]]
	if which == 1:
		rings = rings.map(func(r): return [r[0] * 0.75, r[1], r[2] * 1.45])
	for k in rings.size() - 1:
		for i in 10:
			var p := func(r: Array, j: int) -> Vector3: return Vector3(sin(TAU * j / 10.0) * r[1], cos(TAU * j / 10.0) * r[2], r[0])
			var up := cos(TAU * (i + 0.5) / 10.0)
			var c := col.darkened(0.45) if up > 0.55 else Color(0.90, 0.90, 0.84) if up < -0.3 else col
			if which == 1 and k in [1, 3]:
				c = Color(0.94, 0.93, 0.88)
			var a: Vector3 = p.call(rings[k], i)
			var d: Vector3 = p.call(rings[k + 1], i + 1)
			var out := Vector3(sin(TAU * (i + 0.5) / 10.0), up, 0.1)
			SliceStrand._tri(st, a, p.call(rings[k], i + 1), d, c, out)
			SliceStrand._tri(st, a, d, p.call(rings[k + 1], i), c, out)
	var z: float = rings[-1][0]
	var fin := col.darkened(0.2)
	SliceStrand._tri(st, Vector3(0, 0, z + 0.02), Vector3(0.004, 0.10, z - 0.11), Vector3(0, 0.0, z - 0.05), fin)
	SliceStrand._tri(st, Vector3(0, 0, z + 0.02), Vector3(-0.004, -0.10, z - 0.11), Vector3(0, 0.0, z - 0.05), fin)
	SliceStrand._tri(st, Vector3(0, rings[2][2] * 0.95, 0.10), Vector3(0, rings[3][2] + 0.055, -0.03), Vector3(0, rings[4][2] * 0.9, -0.10), fin)
	for s: float in [-1.0, 1.0]:
		SliceStrand._tri(st, Vector3(s * 0.04, -0.01, 0.11), Vector3(s * 0.085, -0.055, 0.02), Vector3(s * 0.04, -0.045, 0.06), fin)
		_limb(st, Vector3(s * 0.026, 0.018, rings[1][0] - 0.01), Vector3(s * 0.038, 0.020, rings[1][0] - 0.008), 0.011, 0.009, Color(0.9, 0.85, 0.6), Color(0.02, 0.02, 0.02), 6)
