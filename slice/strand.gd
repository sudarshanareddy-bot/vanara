class_name SliceStrand
extends Node3D
## What lives and lies on the sand of a warm shore: the goat's foot creeper that binds the
## dunes of South India, with its notched leaves and rose-coloured flowers, and shells along
## the line of the tide. Two draw calls for each square of 24 m; nothing here is solid.

const TILE := 24.0
const GREENS := [Color(0.03, 0.095, 0.018), Color(0.05, 0.13, 0.022), Color(0.08, 0.17, 0.03), Color(0.14, 0.19, 0.04)]

static var _creeper: Array = []
static var _shells: Array = []


func _init(lv: SliceLevel) -> void:
	name = "Strand"
	if _creeper.is_empty():
		for i in 3:
			_creeper.append(_vine(i))
		for i in 3:
			_shells.append(_shell(i))
	var rng := RandomNumberGenerator.new()
	rng.seed = int(lv.plan.d.get("seed", 1)) + 77
	var w := lv.world
	var where := FastNoiseLite.new()
	where.seed = rng.seed
	where.frequency = 0.055
	var tiles := {}
	var lo: Vector2 = lv.plan.middle - lv.plan.half - Vector2(6, 6)
	var size: Vector2 = lv.plan.half * 2.0 + Vector2(12, 12)
	var tide: float = lv.plan.realm.level
	for i in int(size.x * size.y * 0.16):
		var p := lo + Vector2(rng.randf(), rng.randf()) * size
		var y := w.height(p.x, p.y)
		if y > lv.plan.realm.sand + 1.3 or y < tide + 0.35 or w.grad(p.x, p.y).length() > 0.5 or SliceBuildings.crowds(w.feet, p.x, p.y, 0.3) or w.pond_at(p.x, p.y) > -0.8:
			continue
		var n := where.get_noise_2d(p.x, p.y)
		var kind := ""
		if y > tide + 1.3 and n > 0.12 and rng.randf() < 0.75:
			kind = "v%d" % rng.randi_range(0, 2)
		elif rng.randf() < (0.5 if y < tide + 1.4 else 0.16):
			kind = "s%d" % rng.randi_range(0, 2)
		if kind == "" or kind[0] == "v" and _bare(lv, p):
			continue
		var g := w.grad(p.x, p.y)
		var up := Vector3(-g.x, 1.0, -g.y).normalized()
		var b := Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, rng.randf() * TAU)
		var s := rng.randf_range(0.8, 1.35)
		if kind[0] == "s":
			b = b * Basis(Vector3.RIGHT, rng.randf_range(-0.5, 0.5))
			s = rng.randf_range(0.7, 1.4)
		var key := "%s|%d|%d" % [kind, floori(p.x / TILE), floori(p.y / TILE)]
		if not tiles.has(key):
			tiles[key] = []
		tiles[key].append(Transform3D(b.scaled(Vector3.ONE * s), Vector3(p.x, y + 0.015, p.y)))
	for key: String in tiles:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = (_creeper if key[0] == "v" else _shells)[int(key[1])]
		mm.instance_count = tiles[key].size()
		for i in tiles[key].size():
			mm.set_instance_transform(i, tiles[key][i])
		var m := MultiMeshInstance3D.new()
		m.multimesh = mm
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visibility_range_end = 75.0 if key[0] == "v" else 42.0
		add_child(m)


## Not on a boss's ground, nor where a camp has trodden everything down.
func _bare(lv: SliceLevel, p: Vector2) -> bool:
	return lv.plan.ring > 0.0 and p.distance_to(Vector2(lv.plan.boss_at.x, lv.plan.boss_at.z)) < lv.plan.ring + 1.0 or lv.corruption_at(p.x, p.y) > 0.4


static func _skin(rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = rough
	return m


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color, up := Vector3.ZERO) -> void:
	var n := (c - a).cross(b - a).normalized()
	if up != Vector3.ZERO and n.dot(up) < 0.0:
		n = -n
		var q := b # and wound the other way, or the light would come from below
		b = c
		c = q
	for p: Vector3 in [a, b, c]:
		st.set_color(col)
		st.set_normal(n)
		st.add_vertex(p)


## One plant: long runners over the sand, a pair of round lobes at every step, a flower here and there.
static func _vine(which: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 400 + which
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in 6 + which:
		var dir := r * TAU / (6 + which) + rng.randf_range(-0.35, 0.35)
		var at := Vector3.ZERO
		var steps := rng.randi_range(4, 17)
		for i in steps:
			dir += rng.randf_range(-0.28, 0.28)
			var f := Vector3(sin(dir), 0, cos(dir))
			var side := Vector3(f.z, 0, -f.x)
			var to := at + f * 0.15
			for q: Array in [[at - side * 0.011, at + side * 0.011, to + side * 0.011], [at - side * 0.011, to + side * 0.011, to - side * 0.011]]:
				_tri(st, q[0] + Vector3.UP * 0.02, q[1] + Vector3.UP * 0.02, q[2] + Vector3.UP * 0.02, Color(0.16, 0.07, 0.03), Vector3.UP)
			var hand := 1.0 if i % 2 else -1.0
			_leaf(st, to + side * hand * 0.05, dir + hand * rng.randf_range(0.6, 1.4), rng.randf_range(0.085, 0.135), rng)
			if rng.randf() < 0.16:
				_flower(st, to - side * hand * 0.07, rng)
			at = to
	st.set_material(_skin(0.55))
	return st.commit()


static func _leaf(st: SurfaceTool, at: Vector3, dir: float, s: float, rng: RandomNumberGenerator) -> void:
	var f := Vector3(sin(dir), 0, cos(dir))
	var side := Vector3(f.z, 0, -f.x)
	var h := rng.randf_range(0.05, 0.13)
	var root := at + Vector3.UP * h * 0.7
	var notch := root + f * s * 1.35 + Vector3.UP * h * 0.25
	var c: Color = GREENS[rng.randi() % GREENS.size()]
	for k: float in [-1.0, 1.0]: # two lobes, folded a little along the middle: a goat's foot
		var lift := Vector3.UP * s * 0.35
		var a := root + side * k * s * 0.8 + f * s * 0.45 + lift
		var b := root + side * k * s * 0.85 + f * s * 1.25 + lift
		var d := root + side * k * s * 0.4 + f * s * 1.75 + lift * 0.8
		var shade := c * (1.0 + 0.12 * k)
		_tri(st, root, a, b, shade, Vector3.UP)
		_tri(st, root, b, d, shade * 1.06, Vector3.UP)
		_tri(st, root, d, notch, shade * 0.94, Vector3.UP)


static func _flower(st: SurfaceTool, at: Vector3, rng: RandomNumberGenerator) -> void:
	var lean := Vector3(rng.randf_range(-0.3, 0.3), 1.0, rng.randf_range(-0.6, -0.1)).normalized()
	var u := lean.cross(Vector3.RIGHT).normalized()
	var v := lean.cross(u)
	var heart := at + Vector3.UP * 0.10
	var rim := heart + lean * 0.055
	for i in 6:
		var a := TAU * i / 6.0
		var b := TAU * (i + 1) / 6.0
		var pa := rim + (u * cos(a) + v * sin(a)) * 0.075
		var pb := rim + (u * cos(b) + v * sin(b)) * 0.075
		_tri(st, heart, pa, pb, Color(0.72, 0.13, 0.42) if i % 2 else Color(0.60, 0.09, 0.34), lean)
		_tri(st, heart + lean * 0.012, heart.lerp(pa, 0.35) + lean * 0.012, heart.lerp(pb, 0.35) + lean * 0.012, Color(0.22, 0.01, 0.11), lean)


## 0: a ribbed fan, 1: a conch, 2: a small cone and a pebble or two of white coral
static func _shell(which: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	match which:
		0:
			for i in 8:
				var a := -1.15 + 2.3 * i / 8.0
				var b := -1.15 + 2.3 * (i + 1) / 8.0
				var top := Vector3(0, 0.035, 0.05)
				var pa := Vector3(sin(a) * 0.12, 0.004, cos(a) * 0.12)
				var pb := Vector3(sin(b) * 0.12, 0.004, cos(b) * 0.12)
				var c := Color(0.86, 0.62, 0.50) if i % 2 else Color(0.93, 0.82, 0.70)
				_tri(st, Vector3.ZERO, pa * 0.6 + top * 0.7, pb * 0.6 + top * 0.7, c, Vector3.UP)
				_tri(st, pa * 0.6 + top * 0.7, pa, pb, c, Vector3.UP)
				_tri(st, pa * 0.6 + top * 0.7, pb, pb * 0.6 + top * 0.7, c, Vector3.UP)
		1:
			var rings := [[-0.15, 0.004], [-0.10, 0.022], [-0.05, 0.045], [0.0, 0.066], [0.05, 0.05], [0.14, 0.012]]
			for k in rings.size() - 1:
				for i in 7:
					var a := TAU * i / 7.0 + k * 0.5
					var b := TAU * (i + 1) / 7.0 + k * 0.5
					var p := func(r: Array, t: float) -> Vector3: return Vector3(cos(t) * r[1], 0.05 + sin(t) * r[1], r[0])
					var out := Vector3(cos((a + b) * 0.5), sin((a + b) * 0.5), 0)
					var c := Color(0.94, 0.86, 0.74) if (i + k) % 3 else Color(0.80, 0.55, 0.38)
					_tri(st, p.call(rings[k], a), p.call(rings[k], b), p.call(rings[k + 1], b), c, out)
					_tri(st, p.call(rings[k], a), p.call(rings[k + 1], b), p.call(rings[k + 1], a), c, out)
		2:
			for q: Array in [[Vector3.ZERO, 0.045, 0.07, Color(0.72, 0.52, 0.44)], [Vector3(0.16, 0, 0.07), 0.05, 0.03, Color(0.90, 0.88, 0.82)], [Vector3(-0.09, 0, 0.14), 0.035, 0.025, Color(0.84, 0.76, 0.66)]]:
				for i in 6:
					var a := TAU * i / 6.0
					var b := TAU * (i + 1) / 6.0
					_tri(st, q[0] + Vector3(0, q[2], 0), q[0] + Vector3(cos(a), 0, sin(a)) * q[1], q[0] + Vector3(cos(b), 0, sin(b)) * q[1], q[3] * (0.85 + 0.15 * (i % 2)), Vector3.UP)
	st.set_material(_skin(0.35))
	return st.commit()
