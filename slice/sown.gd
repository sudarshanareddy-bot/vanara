class_name SliceSown
extends RefCounted
## Which plants belong to a land: every level has its place, its season and its weather (lands.json), and only
## what fits them is sown there. Says what stands instead of a jungle plant ("sow"), and makes the small plants of
## the other lands: straw, kans grass, thorn, screw pine, driftwood, torn trunks.

const FILE := "res://slice/lands.json"
## What is sown, in groups: a land's "sow" has one line for each, [[share, kind, size], ...]; kind "" is the plant
## itself. Whatever is left over of 1.0 stays bare earth. No line: as in the jungle.
const GROUP := {"k_fern1": "fern", "k_fern2": "fern", "k_fern3": "fern", "k_fern4": "fern", "k_fern5": "fern",
	"k_monstera1": "leaf", "k_monstera2": "leaf", "k_monstera3": "leaf", "pachira_aquatica_01": "leaf", "shrub_04": "leaf",
	"calathea_orbifolia_01": "fern", "k_banana": "banana", "k_banana2": "banana", "k_bush": "bush",
	"flower_gazania": "flower", "shrub_sorrel_01": "flower", "rock_moss_set_01": "rock",
	"root_cluster_01": "wood", "tree_stump_01": "wood", "dead_tree_trunk": "wood", "k_lotus": "lotus"}
const OWN := ["l_straw", "l_kans", "l_thorn", "l_pandan", "l_drift", "l_torn", "l_nuts"]

static var _book := {}
static var _made := {}


static func book() -> Dictionary:
	if _book.is_empty():
		_book = (load(FILE) as JSON).data
	return _book


## What this level's land looks like, over its realm: the season first, then its own words.
static func look(id: String) -> Dictionary:
	var mine: Dictionary = book().levels.get(id, {})
	var out: Dictionary = {}
	for s: String in mine.get("as", []):
		out.merge(book().lands[s], true)
	out.merge(mine, true)
	out.erase("as")
	return out


## What grows here instead of this plant: [kind, size], or nothing at all.
static func instead(realm: Dictionary, name: String, x: float, z: float) -> Array:
	var group: String = GROUP.get(name, "")
	if not realm.sow.has(group):
		return [name, 1.0]
	var k := SliceRealm.luck(x * 1.7 + 3.1, z * 0.9 - 7.3)
	for one: Array in realm.sow[group]:
		k -= float(one[0])
		if k <= 0.0:
			return [name if one[1] == "" else str(one[1]), float(one[2])]
	return []


## Three of each kind, made once.
static func models(name: String) -> Array:
	if not _made.has(name):
		_made[name] = range(3).map(func(i): return _make(name, i))
	return _made[name]


static func _make(name: String, n: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(name) + n * 31
	var out := ArrayMesh.new()
	match name:
		"l_straw": # the grass of last year, bleached by the sun
			var st := _begin()
			for i in 30:
				_blade(st, rng, Vector2.from_angle(rng.randf() * TAU) * rng.randf() * 0.16, rng.randf_range(0.45, 0.95), 0.011, rng.randf_range(0.15, 0.55), 3)
			_end(st, out, [Color(0.16, 0.12, 0.05), Color(0.40, 0.31, 0.13), Color(0.60, 0.50, 0.26)])
		"l_kans": # Saccharum spontaneum: its white plumes are the sign of autumn all over India
			var st := _begin()
			for i in 26:
				_blade(st, rng, Vector2.from_angle(rng.randf() * TAU) * rng.randf() * 0.2, rng.randf_range(0.6, 1.15), 0.012, rng.randf_range(0.2, 0.6), 3)
			var tips := []
			for i in 6:
				tips.append(_blade(st, rng, Vector2.from_angle(rng.randf() * TAU) * rng.randf() * 0.14, rng.randf_range(1.2, 1.65), 0.006, rng.randf_range(0.05, 0.22), 3))
			_end(st, out, [Color(0.07, 0.10, 0.03), Color(0.17, 0.22, 0.06), Color(0.34, 0.36, 0.14)])
			st = _begin()
			for t: Array in tips:
				for q in 2:
					_plume(st, t[0], t[1], rng.randf_range(0.30, 0.42), 0.045, q * PI * 0.5 + rng.randf())
			_end(st, out, [Color(0.52, 0.49, 0.40), Color(0.78, 0.76, 0.70), Color(0.86, 0.85, 0.82)])
		"l_thorn": # a shrub that has dropped its leaves
			var st := _begin()
			for i in 5:
				_twig(st, rng, Vector3.ZERO, (Vector3.UP + Vector3(rng.randf_range(-0.9, 0.9), 0, rng.randf_range(-0.9, 0.9))).normalized(), rng.randf_range(0.34, 0.5), 0.018, 3)
			_end(st, out, [Color(0.15, 0.12, 0.095), Color(0.25, 0.21, 0.165), Color(0.33, 0.29, 0.235)])
		"l_pandan": # the screw pine (ketaka) that hedges the shores of South India
			var st := _begin()
			for head in 3:
				var at := Vector3(rng.randf_range(-0.45, 0.45), rng.randf_range(0.1, 0.55), rng.randf_range(-0.45, 0.45)) if head > 0 else Vector3(0, 0.45, 0)
				_tube(st, rng, [Vector3(at.x * 0.3, 0, at.z * 0.3), at], [0.06, 0.05], 5)
				for i in 17:
					_strap(st, at, i * 2.39996 + rng.randf() * 0.3, rng.randf_range(0.55, 0.95), lerpf(0.25, 1.35, i / 17.0), 0.042)
			_end(st, out, [Color(0.05, 0.085, 0.03), Color(0.12, 0.19, 0.065), Color(0.24, 0.28, 0.10)])
		"l_drift", "l_torn":
			var torn := name == "l_torn"
			var st := _begin()
			var ps := []
			var rs := []
			var long := rng.randf_range(1.5, 2.6)
			var thick := rng.randf_range(0.10, 0.16) if torn else rng.randf_range(0.055, 0.10)
			for i in 7:
				ps.append(Vector3((i / 6.0 - 0.5) * long, thick * 0.55 + sin(i * 0.9 + n) * 0.05 * long * 0.5, sin(i * 1.3 + n * 2.0) * 0.06 * long))
				rs.append(thick * (1.0 - 0.09 * i) * rng.randf_range(0.9, 1.1))
			_tube(st, rng, ps, rs, 7)
			for i in 2 if not torn else 4: # where a branch was
				var k: int = [2, 4, 3, 5][i]
				var side := Vector3(0.4, rng.randf_range(0.3, 0.9), (1 if i % 2 else -1) * rng.randf_range(0.5, 1.0)).normalized()
				_tube(st, rng, [ps[k], ps[k] + side * long * 0.13, ps[k] + side * long * 0.22 + Vector3(0.05, 0.02, 0)], [rs[k] * 0.55, rs[k] * 0.35, 0.006], 5)
			if torn: # splinters where it broke, pale inside
				for i in 6:
					var a := i * TAU / 6.0
					var foot: Vector3 = ps[0] + Vector3(0, cos(a), sin(a)) * thick * 0.6
					_tube(st, rng, [foot, foot - Vector3(rng.randf_range(0.12, 0.34), 0, 0)], [thick * 0.3, 0.004], 3)
			_end(st, out, [Color(0.10, 0.075, 0.055), Color(0.17, 0.13, 0.095), Color(0.27, 0.21, 0.15)] if torn else [Color(0.27, 0.235, 0.19), Color(0.42, 0.38, 0.32), Color(0.53, 0.49, 0.42)], "res://slice/assets/env/dead_tree_trunk/textures/dead_tree_trunk_nor_gl_1k.jpg")
		"l_nuts": # coconuts that have come down
			var st := _begin()
			for i in 2 + n % 2:
				var ball := SphereMesh.new()
				ball.radius = 0.115
				ball.height = 0.27
				ball.radial_segments = 9
				ball.rings = 5
				st.append_from(ball, 0, Transform3D(Basis.from_euler(Vector3(rng.randf() * 2.0 + 0.6, rng.randf() * TAU, 0)), Vector3(rng.randf_range(-0.35, 0.35), 0.09, rng.randf_range(-0.35, 0.35))))
			_end(st, out, [Color(0.19, 0.135, 0.06), Color(0.24, 0.17, 0.08), Color(0.20, 0.15, 0.07)])
	return out


static func _begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


## The colours run from the foot of a plant (UV.y 1) to its tip (0).
static func _end(st: SurfaceTool, out: ArrayMesh, colours: Array, bumps := "") -> void:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	g.colors = PackedColorArray(colours.map(func(c: Color): return c.linear_to_srgb())) # written as light, like the shaders
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 4
	t.height = 32
	t.fill_from = Vector2(0, 1)
	t.fill_to = Vector2(0, 0)
	var m := StandardMaterial3D.new()
	m.albedo_texture = t
	if bumps != "":
		m.normal_enabled = true
		m.normal_texture = load(bumps)
		st.generate_tangents()
	st.index()
	st.commit(out)
	out.surface_set_material(out.get_surface_count() - 1, m)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, v0: float, v1: float) -> void:
	for q in [[a, v0, 0.0], [b, v0, 1.0], [c, v1, 1.0], [a, v0, 0.0], [c, v1, 1.0], [d, v1, 0.0]]:
		st.set_normal(n)
		st.set_uv(Vector2(q[2], q[1]))
		st.add_vertex(q[0])


## One blade of grass that bows outwards. Gives back its tip and the way it points.
static func _blade(st: SurfaceTool, rng: RandomNumberGenerator, foot: Vector2, tall: float, wide: float, bow: float, steps: int) -> Array:
	var way := (foot.normalized() + Vector2.from_angle(rng.randf() * TAU) * 0.6).normalized()
	var side := Vector3(-way.y, 0, way.x) * wide
	var at := func(k: float) -> Vector3: return Vector3(foot.x, 0, foot.y) + Vector3(way.x, 0, way.y) * bow * tall * k * k * 0.8 + Vector3.UP * tall * (k - bow * 0.35 * k * k)
	for i in steps:
		var k0 := float(i) / steps
		var k1 := float(i + 1) / steps
		var s0 := side * (1.0 - k0 * 0.75)
		var s1 := side * (1.0 - k1 * 0.75)
		_quad(st, at.call(k0) - s0, at.call(k0) + s0, at.call(k1) + s1, at.call(k1) - s1, (Vector3.UP * 1.2 + Vector3(way.x, 0, way.y) * 0.5).normalized(), 1.0 - k0, 1.0 - k1)
	return [at.call(1.0), (at.call(1.0) - at.call(0.85)).normalized()]


static func _plume(st: SurfaceTool, foot: Vector3, way: Vector3, long: float, wide: float, turn: float) -> void:
	var side := way.cross(Vector3(cos(turn), 0.1, sin(turn))).normalized()
	var wid := [0.15, 0.9, 1.0, 0.65, 0.05]
	for i in 4:
		var k0 := i / 4.0
		var k1 := (i + 1) / 4.0
		var droop := Vector3(way.x, -0.25, way.z) * long * 0.25
		var a := foot + way * long * k0 + droop * k0 * k0
		var b := foot + way * long * k1 + droop * k1 * k1
		_quad(st, a - side * wide * wid[i], a + side * wide * wid[i], b + side * wide * wid[i + 1], b - side * wide * wid[i + 1], (Vector3.UP + side.cross(way) * 0.3).normalized(), 1.0 - k0, 1.0 - k1)


## A long stiff leaf that rises and hangs over.
static func _strap(st: SurfaceTool, at: Vector3, turn: float, long: float, rise: float, wide: float) -> void:
	var way := Vector3(cos(turn), 0, sin(turn))
	var side := Vector3(-way.z, 0, way.x) * wide
	var last := at
	var a := rise
	for i in 5:
		var next := last + (way * cos(a) + Vector3.UP * sin(a)) * long / 5.0
		a -= 0.34
		var w0: float = [0.8, 1.0, 0.9, 0.7, 0.4][i]
		var w1: float = [1.0, 0.9, 0.7, 0.4, 0.03][i]
		_quad(st, last - side * w0, last + side * w0, next + side * w1, next - side * w1, (Vector3.UP + way * sin(maxf(a, 0.0))).normalized(), 1.0 - i / 5.0, 1.0 - (i + 1) / 5.0)
		last = next


static func _twig(st: SurfaceTool, rng: RandomNumberGenerator, from: Vector3, way: Vector3, long: float, thick: float, left: int) -> void:
	var to := from + way * long
	_tube(st, rng, [from, to], [thick, thick * 0.6], 3)
	if left <= 1:
		return
	for i in 2:
		var bend := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.15, 0.6), rng.randf_range(-1, 1))
		_twig(st, rng, to, (way + bend * 0.85).normalized(), long * rng.randf_range(0.6, 0.85), thick * 0.6, left - 1)


static func _tube(st: SurfaceTool, rng: RandomNumberGenerator, ps: Array, rs: Array, sides: int) -> void:
	var rings := []
	for i in ps.size():
		var way: Vector3 = ((ps[mini(i + 1, ps.size() - 1)] as Vector3) - (ps[maxi(i - 1, 0)] as Vector3)).normalized()
		var u := way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).normalized()
		var v := way.cross(u)
		var ring := []
		for k in sides:
			var a := k * TAU / sides
			ring.append([(ps[i] as Vector3) + (u * cos(a) + v * sin(a)) * float(rs[i]) * rng.randf_range(0.85, 1.12), u * cos(a) + v * sin(a)])
		rings.append(ring)
	for i in rings.size() - 1:
		for k in sides:
			var q := [[i, k], [i + 1, k], [i + 1, (k + 1) % sides], [i, k], [i + 1, (k + 1) % sides], [i, (k + 1) % sides]]
			for c in [0, 2, 1, 3, 5, 4]:
				var e: Array = rings[q[c][0]][q[c][1]]
				st.set_normal(e[1])
				var on: float = float(q[c][0]) / (rings.size() - 1)
				st.set_uv(Vector2(float(q[c][1]) / sides, clampf(1.0 - on * 0.5 - (e[1] as Vector3).y * 0.25, 0.0, 1.0)))
				st.add_vertex(e[0])
