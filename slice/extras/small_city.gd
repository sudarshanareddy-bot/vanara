class_name SliceSmallCity
extends RefCounted
## Kishkindha as one sees it from the flying chariot (sky_deck.gd): a round city on a low hill, its palace on top, ring after
## ring of carved houses with domed kiosks, stepped temple towers with golden points, gardens in flower, steps down to the
## river. A few small shapes, each cut once and set down many times: one picture call for each shape.
##   SliceSmallCity.build(parent, middle, high, river): high(x, z) = height of the ground, river(z) = x of the river's middle

const OUT := 35.0 ## the wall
const PALE := Color(0.93, 0.85, 0.70)
const SAND := Color(0.85, 0.68, 0.46)
const TILE := Color(0.60, 0.28, 0.18)
const GOLD := Color(1.0, 0.70, 0.22)
const SHADE := Color(0.30, 0.20, 0.15)

var _st := SurfaceTool.new()


# ------------------------------------------------------------------ cutting
func _start() -> void:
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)


func _tri(a: Vector3, b: Vector3, c: Vector3, k: Color) -> void:
	var n := (c - a).cross(b - a)
	if n.length_squared() < 1e-9:
		return
	n = n.normalized()
	for v in [a, b, c]:
		var dark := lerpf(0.62, 1.0, clampf(v.y / 1.1, 0.0, 1.0)) # between the houses it is darker
		_st.set_color(Color(k.r * dark, k.g * dark, k.b * dark))
		_st.set_normal(n)
		_st.add_vertex(v)


func _quad(a: Vector3, b: Vector3, c: Vector3, e: Vector3, k: Color) -> void:
	_tri(a, b, c, k)
	_tri(a, c, e, k)


## A round or many-sided shape: [[radius, height], ...] from below. sides 4 with spin PI / 4: a square one, radius = half its side.
func _turn(foot: Vector3, line: Array, sides: int, k: Color, spin := 0.0, long := 1.0) -> void:
	var f := 1.0 / cos(PI / 4) if sides == 4 else 1.0
	for i in line.size() - 1:
		for s in sides:
			var u := TAU * s / sides + spin
			var v := TAU * (s + 1) / sides + spin
			var p := foot + Vector3(cos(u) * line[i][0] * f * long, line[i][1], sin(u) * line[i][0] * f)
			var q := foot + Vector3(cos(v) * line[i][0] * f * long, line[i][1], sin(v) * line[i][0] * f)
			var r := foot + Vector3(cos(v) * line[i + 1][0] * f * long, line[i + 1][1], sin(v) * line[i + 1][0] * f)
			var t := foot + Vector3(cos(u) * line[i + 1][0] * f * long, line[i + 1][1], sin(u) * line[i + 1][0] * f)
			_quad(p, q, r, t, k)


func _block(foot: Vector3, size: Vector3, k: Color) -> void:
	_turn(foot, [[size.z * 0.5, 0.0], [size.z * 0.5, size.y], [0.0, size.y]], 4, k, PI / 4, size.x / size.z)


## Eaves that hang out over a storey, red tiles above, their underside in shade.
func _brim(foot: Vector3, wide: float, long := 1.0, out := 0.22) -> void:
	_turn(foot, [[wide * 0.5, 0.0], [wide * 0.5 + out, 0.02]], 4, SHADE, PI / 4, long)
	_turn(foot, [[wide * 0.5 + out, 0.02], [wide * 0.5 + out, 0.08], [wide * 0.5 - 0.02, 0.26]], 4, TILE, PI / 4, long)


func _point(foot: Vector3, k := 1.0) -> void:
	_turn(foot, [[0.05 * k, 0.0], [0.14 * k, 0.12 * k], [0.05 * k, 0.24 * k], [0.09 * k, 0.32 * k], [0.0, 0.62 * k]], 5, GOLD)


## A domed kiosk on four pillars.
func _kiosk(foot: Vector3, w: float, dome := PALE) -> void:
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			_turn(foot + Vector3(x * w * 0.38, 0, z * w * 0.38), [[w * 0.075, 0.0], [w * 0.075, w * 0.75]], 4 if w > 1.0 else 3, PALE, PI / 4)
	_turn(foot + Vector3(0, w * 0.75, 0), [[0.0, 0.0], [w * 0.66, 0.0], [w * 0.62, w * 0.10], [w * 0.42, w * 0.16]], 4, SAND, PI / 4)
	_turn(foot + Vector3(0, w * 0.90, 0), [[w * 0.40, 0.0], [w * 0.47, w * 0.18], [w * 0.38, w * 0.40], [w * 0.16, w * 0.55], [0.0, w * 0.60]], 8 if w > 1.0 else 6, dome)
	_point(foot + Vector3(0, w * 1.44, 0), w * 0.8)


## Rows of dark windows on all four sides.
func _windows(foot: Vector3, wide: float, long: float, high: float, n: int) -> void:
	for s in 4:
		var turn := Basis(Vector3.UP, PI / 2 * s)
		var out := wide * 0.5 * (long if s % 2 else 1.0) + 0.012
		var l := wide * (1.0 if s % 2 else long)
		var many := maxi(1, roundi(n * l / wide))
		for i in many:
			var x := ((i + 0.5) / many - 0.5) * l
			var h := high * 0.55
			var w := l / many * 0.17
			var p := func(a: float, b: float) -> Vector3: return foot + turn * Vector3(x + a, b, out)
			_quad(p.call(-w, high * 0.2), p.call(-w, h), p.call(w, h), p.call(w, high * 0.2), SHADE)
			_tri(p.call(-w, h), p.call(0.0, h + w * 1.3), p.call(w, h), SHADE)


func _storey(foot: Vector3, wide: float, long: float, high: float, k: Color, n := 3) -> void:
	_block(foot, Vector3(wide * long, high, wide), k)
	_windows(foot, wide, long, high, n)
	_brim(foot + Vector3(0, high, 0), wide, long)


# ------------------------------------------------------------------ the shapes
## A merchant's house: two storeys, a roof garden, kiosks over the street.
func _house(which: int) -> ArrayMesh:
	_start()
	_block(Vector3(0, -2.0, 0), Vector3(3.3, 2.2, 3.0), SAND)
	match which:
		0:
			_storey(Vector3(0, 0.2, 0), 2.6, 1.12, 1.0, PALE)
			_storey(Vector3(0, 1.4, 0), 2.2, 1.12, 0.85, PALE, 2)
			_block(Vector3(0, 2.3, 0), Vector3(2.3, 0.2, 2.0), SAND)
			_kiosk(Vector3(0.75, 2.5, 0.6), 0.75, TILE)
			_kiosk(Vector3(-0.75, 2.5, 0.6), 0.75, TILE)
		1: # round a court: four roofs of tiles, a tree inside
			for s in 4:
				var b := Basis(Vector3.UP, PI / 2 * s)
				var c := b * Vector3(0, 0, 1.12)
				var long := 3.3 if s % 2 == 0 else 1.3
				var size := Vector3(long, 1.15, 1.0) if s % 2 == 0 else Vector3(1.0, 1.15, long)
				_block(c + Vector3(0, 0.1, 0), size, PALE)
				_ridge(c + Vector3(0, 1.25, 0), size.x + 0.4, size.z + 0.4, 0.62, s % 2 == 0)
			_windows(Vector3(0, 0.1, 0), 3.24, 1.0, 1.15, 4)
			_turn(Vector3(0, 0.6, 0), [[0.0, 0.0], [0.55, 0.5], [0.5, 1.0], [0.0, 1.3]], 6, Color(0.30, 0.50, 0.16))
		2: # a tall one with a dome in the middle
			_storey(Vector3(0, 0.2, 0), 2.7, 1.0, 1.0, SAND)
			_storey(Vector3(0, 1.4, 0), 2.1, 1.0, 0.85, PALE, 2)
			_storey(Vector3(0, 2.45, 0), 1.45, 1.0, 0.7, PALE, 2)
			_turn(Vector3(0, 3.3, 0), [[0.62, 0.0], [0.74, 0.25], [0.60, 0.62], [0.24, 0.88], [0.0, 0.95]], 10, PALE)
			_point(Vector3(0, 4.2, 0), 0.9)
			for x in [-1.0, 1.0]:
				for z in [-1.0, 1.0]:
					_kiosk(Vector3(x * 1.05, 1.5, z * 1.05), 0.5)
	return _st.commit()


## A roof with a ridge and four slopes.
func _ridge(foot: Vector3, x: float, z: float, h: float, along_x: bool) -> void:
	var a := Vector3(-x, 0, -z) * 0.5 + foot
	var b := Vector3(x, 0, -z) * 0.5 + foot
	var c := Vector3(x, 0, z) * 0.5 + foot
	var e := Vector3(-x, 0, z) * 0.5 + foot
	var m := Vector3(x * 0.5 - z * 0.42, 0, 0) if along_x else Vector3(0, 0, z * 0.5 - x * 0.42)
	var p := foot + Vector3.UP * h - m
	var q := foot + Vector3.UP * h + m
	if along_x:
		_quad(a, b, q, p, TILE)
		_quad(c, e, p, q, TILE)
		_tri(e, a, p, TILE)
		_tri(b, c, q, TILE)
	else:
		_quad(e, a, p, q, TILE)
		_quad(b, c, q, p, TILE)
		_tri(a, b, p, TILE)
		_tri(c, e, q, TILE)


## A temple: the curved tower over the shrine, ribbed, small towers leaning on it, a hall with a stepped roof before it (-z).
func _temple() -> ArrayMesh:
	_start()
	_block(Vector3(0, -2.0, -0.6), Vector3(5.2, 2.6, 7.4), SAND)
	_block(Vector3(0, 0.6, -0.6), Vector3(4.6, 0.25, 6.8), PALE)
	var spire := func(foot: Vector3, r: float, h: float) -> void:
		var line := []
		for i in 9:
			var s := i / 8.0
			line.append([r * (1.0 - 0.72 * pow(s, 1.7)), h * s])
			if i < 8: # the courses of its stones
				line.append([r * (1.0 - 0.72 * pow(s + 0.11, 1.7)) * 0.95, h * (s + 0.112)])
		_turn(foot, line, 4, PALE, PI / 4)
		for q in 4: # a rib up the middle of each side
			var o := Basis(Vector3.UP, PI / 2 * q) * Vector3(0, 0, r * 0.30)
			_turn(foot + o, line.map(func(e): return [e[0] * 0.78, e[1] * 0.985]), 4, SAND, PI / 4)
		_turn(foot + Vector3(0, h, 0), [[r * 0.22, 0.0], [r * 0.46, r * 0.12], [r * 0.46, r * 0.26], [r * 0.16, r * 0.38]], 10, PALE)
		_point(foot + Vector3(0, h + r * 0.36, 0), r * 0.95)
	_block(Vector3(0, 0.85, 1.0), Vector3(2.9, 1.3, 2.9), PALE)
	_windows(Vector3(0, 0.85, 1.0), 2.9, 1.0, 1.3, 3)
	spire.call(Vector3(0, 2.15, 1.0), 1.35, 5.4)
	for q in 4:
		spire.call(Vector3(0, 1.9, 1.0) + Basis(Vector3.UP, PI / 2 * q + PI / 4) * Vector3(0, 0, 1.75), 0.55, 2.2)
	_block(Vector3(0, 0.85, -1.9), Vector3(2.7, 1.0, 3.0), SAND)
	_windows(Vector3(0, 0.85, -1.9), 2.8, 1.0, 1.0, 4)
	_turn(Vector3(0, 1.85, -1.9), [[1.7, 0.0], [1.6, 0.14], [1.32, 0.16], [1.24, 0.42], [0.98, 0.44], [0.90, 0.70], [0.62, 0.72], [0.55, 0.98], [0.2, 1.05]], 4, PALE, PI / 4)
	_point(Vector3(0, 2.86, -1.9), 0.9)
	return _st.commit()


## A gate tower: storey over storey, each a little smaller, a barrel roof with a row of golden points. It looks to -z.
func _gate() -> ArrayMesh:
	_start()
	for x in [-1.0, 1.0]:
		_block(Vector3(x * 1.75, -2.0, 0), Vector3(2.0, 4.6, 2.6), SAND)
	_block(Vector3(0, 2.0, 0), Vector3(5.5, 0.7, 2.6), SAND)
	_block(Vector3(0, 0.0, 0), Vector3(1.6, 2.0, 1.2), SHADE)
	var y := 2.7
	var w := 5.0
	for i in 5:
		var h := 0.95 - i * 0.08
		_turn(Vector3(0, y, 0), [[w * 0.24, 0.0], [w * 0.24, h * 0.72], [w * 0.24 + 0.13, h * 0.76], [w * 0.24 + 0.13, h * 0.86], [w * 0.20, h]], 4, PALE if i % 2 else SAND, PI / 4, 2.0)
		var n := 7 - i
		for s in [-1.0, 1.0]:
			for k in n: # a row of little shrines, dark between
				_turn(Vector3(((k + 0.5) / n - 0.5) * w * 0.94, y, s * (w * 0.24 + 0.02)), [[w / n * 0.27, 0.0], [w / n * 0.27, h * 0.5], [0.0, h * 0.78]], 4, PALE, PI / 4)
		y += h
		w *= 0.84
	var r := w * 0.27
	for s in 6: # the barrel
		var u := PI * s / 6
		var v := PI * (s + 1) / 6
		var a := Vector3(0, sin(u) * r * 1.25, cos(u) * r)
		var b := Vector3(0, sin(v) * r * 1.25, cos(v) * r)
		var x := Vector3(w * 0.5, 0, 0)
		var f := Vector3(0, y, 0)
		_quad(f + a - x, f + a + x, f + b + x, f + b - x, TILE)
		for e in [-1.0, 1.0]:
			_tri(f + x * e + (a if e > 0 else b), f + x * e, f + x * e + (b if e > 0 else a), PALE)
	for i in 5:
		_point(Vector3((i - 2) * w * 0.2, y + r * 1.2, 0), 0.8)
	return _st.commit()


## The king's house: terraces with arcades, a great dome between four towers, kiosks along every edge. It looks to -z.
func _palace() -> ArrayMesh:
	_start()
	_block(Vector3(0, -3.0, 0), Vector3(17.0, 4.0, 14.0), SAND)
	_windows(Vector3(0, -0.4, 0), 14.0, 17.0 / 14.0, 1.3, 12)
	_brim(Vector3(0, 0.95, 0), 14.0, 17.0 / 14.0, 0.3)
	for i in 5: # the stair up to it
		_block(Vector3(0, -3.0, -7.0 - 0.45 * (5 - i)), Vector3(4.4, 3.0 + 0.8 * i / 4.0, 0.9), PALE)
	_storey(Vector3(0, 1.1, 0.6), 9.6, 1.3, 1.7, PALE, 9)
	_storey(Vector3(0, 3.05, 0.9), 7.0, 1.3, 1.5, PALE, 7)
	_storey(Vector3(0, 4.8, 1.0), 4.6, 1.2, 1.3, PALE, 5)
	_turn(Vector3(0, 6.3, 1.0), [[2.0, 0.0], [2.0, 0.6], [2.2, 0.66], [2.2, 0.8], [1.9, 0.84]], 16, SAND)
	_turn(Vector3(0, 7.1, 1.0), [[1.9, 0.0], [2.2, 0.7], [2.05, 1.5], [1.5, 2.3], [0.7, 2.85], [0.2, 3.0]], 18, GOLD.lerp(PALE, 0.25))
	_point(Vector3(0, 10.0, 1.0), 2.0)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]: # towers of eight sides
			var f := Vector3(x * 6.6, 1.0, 0.6 + z * 5.0)
			_turn(f, [[1.15, 0.0], [1.05, 1.9], [1.3, 1.95], [1.3, 2.1], [0.98, 2.2], [0.92, 3.9], [1.2, 3.95], [1.2, 4.1], [0.8, 4.2]], 8, PALE)
			_kiosk(f + Vector3(0, 4.2, 0), 1.5, GOLD.lerp(PALE, 0.25))
			_kiosk(Vector3(x * 3.7, 4.65, 0.9 + z * 2.7), 1.05)
			_kiosk(Vector3(x * 2.2, 6.2, 1.0 + z * 1.8), 0.8)
		for i in 4:
			_kiosk(Vector3(x * (2.6 + i * 1.75), 1.0, -6.2), 0.9, TILE)
			_kiosk(Vector3(x * (1.2 + i * 1.5), 2.95, -3.6), 0.62)
	return _st.commit()


## A piece of the city wall, 4 m long (along x), with pointed merlons; and a round tower for every sixth joint.
func _wall() -> ArrayMesh:
	_start()
	_block(Vector3(0, -2.0, 0), Vector3(4.1, 4.4, 1.1), SAND)
	_block(Vector3(0, 2.4, 0), Vector3(4.1, 0.16, 1.4), PALE)
	for i in 5:
		_turn(Vector3((i - 2) * 0.8, 2.56, -0.5), [[0.26, 0.0], [0.26, 0.36], [0.0, 0.62]], 4, SAND, PI / 4)
	return _st.commit()


func _bastion() -> ArrayMesh:
	_start()
	_turn(Vector3(0, -2.0, 0), [[1.75, 0.0], [1.45, 5.0], [1.75, 5.1], [1.75, 5.4], [0.0, 5.42]], 10, SAND)
	_kiosk(Vector3(0, 3.4, 0), 2.0, TILE)
	return _st.commit()


## Steps down to the river, 6 m long, with a small shrine at the end.
func _steps() -> ArrayMesh:
	_start()
	for i in 6:
		_block(Vector3(0, -3.0, -i * 0.6), Vector3(6.05, 4.6 - i * 0.42, 0.62), PALE if i % 2 else SAND)
	_kiosk(Vector3(2.4, 1.6, 0.0), 1.1)
	return _st.commit()


func _boat() -> ArrayMesh:
	_start()
	_turn(Vector3.ZERO, [[0.16, 0.0], [0.34, 0.32], [0.0, 0.26]], 8, Color(0.34, 0.20, 0.11), 0.0, 3.6)
	_ridge(Vector3(0, 0.62, 0), 0.95, 0.72, 0.22, true)
	return _st.commit()


func _tree(crown: bool) -> ArrayMesh:
	_start()
	if crown:
		_turn(Vector3(0, 0.0, 0), [[0.14, 0.0], [0.10, 0.8]], 5, Color(0.5, 0.36, 0.26))
		_turn(Vector3(0, 0.6, 0), [[0.0, 0.0], [0.85, 0.35], [1.0, 0.8], [0.7, 1.35], [0.0, 1.6]], 7, Color.WHITE)
	else: # a palm
		_turn(Vector3.ZERO, [[0.13, 0.0], [0.08, 3.0]], 5, Color(0.55, 0.42, 0.30))
		for i in 8:
			var b := Basis(Vector3.UP, TAU * i / 8)
			var f := Vector3(0, 3.0, 0)
			var tip := f + b * Vector3(0, -0.35, 1.5)
			for s in [-1.0, 1.0]: # seen from above and below
				_tri(f, f + b * Vector3(0.24 * s, 0.22, 0.8), tip, Color.WHITE)
				_tri(f, tip, f + b * Vector3(0.24 * s, 0.22, 0.8), Color.WHITE)
	return _st.commit()


# ------------------------------------------------------------------ the city
static func build(on: Node3D, mid: Vector2, high: Callable, river: Callable) -> void:
	SliceSmallCity.new()._build(on, mid, high, river)


## How high the hill of the city stands over the plain at so many metres from its middle.
static func hill(far: float) -> float:
	return 7.5 * smoothstep(OUT + 1.0, 7.0, far)


func _build(on: Node3D, mid: Vector2, high: Callable, river: Callable) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 9
	var places := {}
	var set_down := func(what: String, x: float, z: float, turn: float, size := 1.0, c := Color.WHITE, y := NAN) -> void:
		if what == "palm": # palms do not flower red
			c = Color(0.30, 0.52, 0.16).lerp(Color(0.48, 0.62, 0.22), fposmod(x * 3.7, 1.0))
		if not places.has(what):
			places[what] = []
		var at := Vector3(x, high.call(x, z) if is_nan(y) else y, z)
		places[what].append([Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * size), at), c])
	var dry := func(x: float, z: float, by: float) -> bool: return absf(x - river.call(z)) > 13.0 + by
	set_down.call("palace", mid.x, mid.y, 0.0)
	# temples, each in a garden of its own
	var holy := [[14.0, 0.62], [19.5, 2.35], [22.0, 4.05], [15.5, 5.35], [26.5, 1.45]]
	for q in holy:
		var p: Vector2 = mid + Vector2(cos(q[1]), sin(q[1])) * q[0]
		if dry.call(p.x, p.y, 4.0):
			set_down.call("temple", p.x, p.y, 0.0, 1.0 if q[0] < 20.0 else 0.85)
	# ring after ring of houses along round streets, eight straight ones between them
	var tints := [Color.WHITE, Color(1.0, 0.93, 0.84), Color(1.0, 0.86, 0.74), Color(0.96, 0.98, 1.0), Color(1.0, 0.95, 0.78)]
	var blossom := [Color(0.92, 0.42, 0.16), Color(0.90, 0.36, 0.46), Color(0.95, 0.72, 0.24), Color(0.95, 0.90, 0.84)]
	for ring in 5:
		var far := 13.0 + ring * 4.6
		var n := roundi(TAU * far / 3.75)
		for i in n:
			var a := TAU * i / n + ring * 0.13
			var street := absf(wrapf(a * 8.0 / TAU, -0.5, 0.5)) * TAU / 8.0 * far
			var x := mid.x + cos(a) * far
			var z := mid.y + sin(a) * far
			if street < 2.3 or not dry.call(x, z, 3.5):
				continue
			if holy.any(func(q): return Vector2(x, z).distance_to(mid + Vector2(cos(q[1]), sin(q[1])) * q[0]) < 5.6):
				if r.randf() < 0.8:
					set_down.call("tree", x, z, r.randf() * TAU, r.randf_range(0.8, 1.2), blossom[r.randi() % 4])
				continue
			var luck := r.randf()
			if luck < 0.09: # a garden
				for k in 3:
					set_down.call("tree" if r.randf() < 0.7 else "palm", x + r.randf_range(-1.5, 1.5), z + r.randf_range(-1.5, 1.5), r.randf() * TAU, r.randf_range(0.7, 1.15), blossom[r.randi() % 4] if r.randf() < 0.55 else Color(0.28, 0.48, 0.16).lerp(Color(0.46, 0.60, 0.20), r.randf()))
				continue
			var what := "house_2" if luck < 0.30 and ring < 4 else ("house_1" if luck < 0.64 else "house_0")
			set_down.call(what, x, z, -a - PI / 2 + r.randf_range(-0.04, 0.04), r.randf_range(0.86, 1.04), tints[r.randi() % 5])
			if r.randf() < 0.5: # a tree at the corner
				set_down.call("tree" if r.randf() < 0.6 else "palm", mid.x + cos(a + 0.5 * TAU / n) * (far + 2.1), mid.y + sin(a + 0.5 * TAU / n) * (far + 2.1), r.randf() * TAU, r.randf_range(0.5, 0.85), Color(0.26, 0.46, 0.15).lerp(Color(0.44, 0.60, 0.20), r.randf()))
	# the wall, its towers, its gates; on the side of the river the steps
	var pieces := roundi(TAU * OUT / 4.0)
	for i in pieces:
		var a := TAU * i / pieces
		var x := mid.x + cos(a) * OUT
		var z := mid.y + sin(a) * OUT
		if not dry.call(x, z, 1.5):
			continue
		var gate := [0, roundi(pieces * 0.25), roundi(pieces * 0.75)].has(i)
		set_down.call("gate" if gate else "wall", x, z, -a - PI / 2, 1.15 if gate else 1.0)
		if not gate and i % 5 == 2:
			set_down.call("bastion", mid.x + cos(a + PI / pieces) * OUT, mid.y + sin(a + PI / pieces) * OUT, 0.0)
	for i in 11:
		var z := mid.y - 27.0 + i * 5.4
		var x: float = river.call(z) + 13.6
		var way := atan2(river.call(z + 1.0) - river.call(z - 1.0), 2.0)
		if Vector2(x, z).distance_to(mid) < OUT + 2.0:
			set_down.call("steps", x, z, PI / 2 + way, 1.0, Color.WHITE, 1.1)
			if i % 2:
				set_down.call("boat", x - r.randf_range(6.0, 13.0), z + r.randf_range(-2, 2), r.randf_range(1.2, 1.9), 1.1, Color.WHITE, 0.0)
	# gardens and fields before the walls
	for i in 150:
		var a := r.randf() * TAU
		var far := OUT + r.randf_range(3.0, 15.0)
		var x := mid.x + cos(a) * far
		var z := mid.y + sin(a) * far
		if dry.call(x, z, 1.0):
			set_down.call("tree" if r.randf() < 0.6 else "palm", x, z, r.randf() * TAU, r.randf_range(0.8, 1.4), blossom[r.randi() % 3] if r.randf() < 0.14 else Color(0.20, 0.42, 0.12).lerp(Color(0.42, 0.58, 0.18), r.randf()))
	var stuff := StandardMaterial3D.new()
	stuff.vertex_color_use_as_albedo = true
	stuff.vertex_color_is_srgb = true
	stuff.roughness = 0.9
	stuff.albedo_color = Color(0.81, 0.82, 0.86) # in the full morning sun pale stone would lose its carving
	var shapes := {"palace": _palace, "temple": _temple, "house_0": _house.bind(0), "house_1": _house.bind(1), "house_2": _house.bind(2), "gate": _gate, "wall": _wall, "bastion": _bastion, "steps": _steps, "boat": _boat, "tree": _tree.bind(true), "palm": _tree.bind(false)}
	for what in places:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = shapes[what].call()
		mm.instance_count = places[what].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, places[what][i][0])
			mm.set_instance_color(i, places[what][i][1])
		_hang(on, mm, stuff)
	_streets(on, mid, high, river, stuff)


func _hang(on: Node3D, mm: MultiMesh, m: Material) -> void:
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	on.add_child(n)


## The ground inside the wall: pale paved streets, green courts between them.
func _streets(on: Node3D, mid: Vector2, high: Callable, river: Callable, m: Material) -> void:
	_start()
	var rows := 30
	var parts := 128
	for j in rows:
		for i in parts:
			var p := []
			for q in [[j, i], [j + 1, i], [j + 1, i + 1], [j, i + 1]]:
				var far: float = OUT * q[0] / rows
				var a: float = TAU * q[1] / parts
				var x := mid.x + cos(a) * far
				var z := mid.y + sin(a) * far
				p.append(Vector3(x, high.call(x, z) + 0.12, z))
			var c: Vector3 = (p[0] + p[2]) * 0.5
			if absf(c.x - river.call(c.z)) < 13.4:
				continue
			var far := OUT * (j + 0.5) / rows
			var a := TAU * (i + 0.5) / parts
			var street := absf(wrapf(a * 8.0 / TAU, -0.5, 0.5)) * TAU / 8.0 * far < 1.7
			var round_ := absf(fposmod(far - 13.0 + 2.3, 4.6) - 0.0) < 1.2 or far < 12.0
			var k := Color(0.84, 0.72, 0.53) if street or round_ else Color(0.50, 0.56, 0.27)
			_quad(p[0], p[1], p[2], p[3], k)
	var n := MeshInstance3D.new()
	n.mesh = _st.commit()
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	on.add_child(n)
