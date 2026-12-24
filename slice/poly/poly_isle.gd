class_name PolyIsle
extends PolyStage
## The bridge level's surroundings in the polygon look: a painted sky with solid clouds, a slow sea,
## a bridge laid of cut stones, boulders along its sides, the shore with palms and flowers behind it.
## Only what the eye sees: the ground he walks on, and what he bumps into, stay the level's own.

const SUNK := 0.16 ## the bare ground lies this much lower, so the stones stand out of it
const WIDE := 1.9 ## metres from stone to stone

var level: SliceLevel
var _t := 0.0


func build(l: SliceLevel) -> void:
	level = l
	rng.seed = 11
	_air()
	for n in level.get_children():
		if n is MeshInstance3D and n.mesh:
			var m := (n as MeshInstance3D).get_active_material(0)
			if m is ShaderMaterial and m.shader and "shallow_col" in m.shader.code:
				n.visible = false
			elif m is ShaderMaterial and m.shader and "uniform float paved" in m.shader.code:
				n.position.y -= SUNK
				n.material_override = mat(Color(0.62, 0.45, 0.30), 0.95)
	sea(float(level.plan.realm.level), Color(0.03, 0.20, 0.24), Color(0.40, 0.60, 0.62))
	clouds(260, 95.0, Color(1.0, 0.98, 0.96), Vector3(0.7, 0, 0.7), 1300.0, 1.2)
	clouds(120, 95.0, Color(1.0, 0.98, 0.96), Vector3(-0.7, 0, -0.7), 1300.0, 1.2)
	_stones()
	_edge()
	_shore()
	_mountains()
	for n in find_children("*", "GeometryInstance3D", true, false):
		n.set_meta("dressed", true)


func _process(dt: float) -> void:
	_t += dt
	for m in clocks:
		m.set_shader_parameter("t", _t)


func _air() -> void:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = """shader_type sky;
uniform vec3 top : source_color;
uniform vec3 low : source_color;
void sky() {
	float h = max(EYEDIR.y, 0.0);
	COLOR = EYEDIR.y < 0.0 ? low * 0.75 : mix(low, top, smoothstep(0.0, 0.30, h));
}"""
	m.set_shader_parameter("top", Color(0.13, 0.42, 0.74))
	m.set_shader_parameter("low", Color(0.66, 0.82, 0.88))
	level.env.sky.sky_material = m
	var w := level.weather
	var day: Dictionary = w.book.times.day
	day.merge({"sun": [1.0, 0.86, 0.68], "power": 2.7, "high": 38, "from": 118, "sky": 0.72, "fog": [0.80, 0.82, 0.82], "fog_thick": 0.0012, "mist": 0.0, "contrast": 1.05, "colour": 1.12, "pollen": 0.0}, true)
	w.show_now(w.time, w.weather)
	level.env.tonemap_mode = Environment.TONE_MAPPER_AGX
	level.env.tonemap_exposure = 1.3
	level.env.ssao_intensity = 2.2


func _dry(x: float, z: float) -> bool:
	return level.world.country.rim(x, z) < -1.0 if "country" in level.world else level.height_at(x, z) > -0.6


## The bridge: flat stones cut to each other, every one with its own grey and its own lean.
func _stones() -> void:
	var mid := level.plan.middle
	var half := level.plan.half
	var at := {}
	var nx := int(half.x / WIDE) + 3
	var nz := int(half.y / WIDE) + 3
	for j in range(-nz, nz + 1):
		for i in range(-nx, nx + 1):
			at[Vector2i(i, j)] = mid + Vector2(i + (0.5 if j % 2 else 0.0), j) * WIDE + Vector2(rng.randf_range(-0.55, 0.55), rng.randf_range(-0.5, 0.5))
	var tops := {} ## square of land -> SurfaceTool, so that what is out of sight costs nothing
	for c: Vector2i in at:
		var p: Vector2 = at[c]
		if not _dry(p.x, p.y):
			continue
		var poly := PackedVector2Array([p + Vector2(-2, -2), p + Vector2(2, -2), p + Vector2(2, 2), p + Vector2(-2, 2)])
		for j in range(-2, 3):
			for i in range(-2, 3):
				if i == 0 and j == 0 or not at.has(c + Vector2i(i, j)):
					continue
				var q: Vector2 = at[c + Vector2i(i, j)]
				poly = _halve(poly, p, q, p.distance_to(q) * 0.5 - 0.035)
		if poly.size() < 3:
			continue
		var cell := Vector2i((p / 20.0).floor())
		if not tops.has(cell):
			tops[cell] = SurfaceTool.new()
			tops[cell].begin(Mesh.PRIMITIVE_TRIANGLES)
		_slab(tops[cell], poly, p)
	var m := mat(Color.WHITE, 0.86)
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	for cell in tops:
		put(tops[cell].commit(), m, Vector3.ZERO)


static func _halve(poly: PackedVector2Array, p: Vector2, q: Vector2, far: float) -> PackedVector2Array: # what lies nearer to p than `far` towards q
	var n := (q - p).normalized()
	var out := PackedVector2Array()
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var da := (a - p).dot(n) - far
		var db := (b - p).dot(n) - far
		if da <= 0.0:
			out.append(a)
		if da * db < 0.0:
			out.append(a.lerp(b, da / (da - db)))
	return out


func _slab(st: SurfaceTool, poly: PackedVector2Array, p: Vector2) -> void:
	var shade := rng.randf_range(0.0, 1.0)
	var col := Color(0.46, 0.43, 0.42).lerp(Color(0.66, 0.60, 0.53), shade)
	if rng.randf() < 0.10:
		col = Color(0.40, 0.42, 0.46)
	var top := PackedVector3Array()
	var low := PackedVector3Array()
	for v in poly:
		var u := p + (v - p) * 0.91
		top.append(Vector3(u.x, level.height_at(u.x, u.y) + 0.012 + rng.randf_range(-0.012, 0.012), u.y))
		low.append(Vector3(v.x, level.height_at(v.x, v.y) - SUNK - 0.05, v.y))
	var mid := Vector3(p.x, level.height_at(p.x, p.y) + 0.02, p.y)
	for i in poly.size():
		var k := (i + 1) % poly.size()
		_tri(st, mid, top[i], top[k], col * rng.randf_range(0.96, 1.04))
		var side := col * 0.86
		_tri(st, top[i], low[i], low[k], side)
		_tri(st, top[i], low[k], top[k], side)


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var n := (c - a).cross(b - a).normalized()
	if n.y < 0.0:
		n = -n
		var x := b
		b = c
		c = x
	col.a = 1.0
	for v in [a, b, c]:
		st.set_color(col)
		st.set_normal(n)
		st.add_vertex(v)


## Great stones heaped along the sides, down into the water. Outside the ground he walks on.
func _edge() -> void:
	var grey := stone_mat(Color(0.30, 0.28, 0.30), Color(0.50, 0.46, 0.44))
	var kinds := []
	for k in 8:
		kinds.append([stone(k + 40, 1, 7, 0.07), []])
	var mid := level.plan.middle
	var half := level.plan.half
	for i in 5200:
		var x := mid.x + rng.randf_range(-1.0, 1.0) * (half.x + 9.0)
		var z := mid.y + rng.randf_range(-1.0, 1.0) * (half.y + 9.0)
		var e: float = level.world.country.rim(x, z) if "country" in level.world else 0.0
		if e < -0.4 or e > 6.5:
			continue
		var s := rng.randf_range(0.6, 1.35)
		var y := lerpf(level.height_at(x, z) if e < 0.6 else 0.6, float(level.plan.realm.level) - 0.3, clampf((e - 0.2) / 5.0, 0.0, 1.0))
		kinds[i % 8][1].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * 1.15, s * 0.7, s)), Vector3(x, y - s * 0.45, z)))
	for k in kinds:
		many(k[0], grey, k[1])


## Behind the start the land is green: palms, broad leaves, ferns and red flowers.
func _shore() -> void:
	var w := PolyGreen.wind()
	if not w in clocks:
		clocks.append(w)
	var mid := level.plan.middle
	var half := level.plan.half
	var back := mid.y - half.y
	var lists := {"plant": [], "fern": [], "grass": [], "bush": [], "red": []}
	for i in 420:
		var x := mid.x + rng.randf_range(-1.0, 1.0) * half.x
		var z := back + rng.randf_range(0.0, 14.0) if rng.randf() < 0.6 else mid.y + rng.randf_range(-1.0, 1.0) * half.y
		var e := _rim(x, z)
		if e > -0.6 or (z > back + 14.0 and e < -2.4) or Vector2(x, z).length() < 7.5:
			continue
		var kind: String = ["plant", "fern", "grass", "grass", "bush", "red"][rng.randi() % 6]
		if z > back + 16.0 and kind in ["bush", "plant"] and rng.randf() < 0.6:
			continue
		lists[kind].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.6, 1.1)), Vector3(x, level.height_at(x, z) - 0.06, z)))
	many(PolyGreen.plant(1), w, lists.plant)
	many(PolyGreen.fern(2), w, lists.fern)
	many(PolyGreen.grass(3), w, lists.grass)
	many(PolyGreen.bush(4), w, lists.bush)
	many(PolyGreen.bush(5, Color(0.30, 0.52, 0.20), Color(0.93, 0.25, 0.30)), w, lists.red)
	for k in 4: # palms lean out over the water, never over him
		var l := []
		for i in 26:
			var a := rng.randf_range(0.0, 1.0)
			var x := mid.x + (-1.0 if i % 2 else 1.0) * half.x * rng.randf_range(0.75, 0.98)
			var z := back + 2.0 + a * 24.0
			if _rim(x, z) > -0.4 or absf(x - mid.x) < 7.0:
				continue
			l.append(Transform3D(Basis(Vector3.UP, (PI if x < mid.x else 0.0) + rng.randf_range(-0.7, 0.7)).scaled(Vector3.ONE * rng.randf_range(0.9, 1.25)), Vector3(x, level.height_at(x, z) - 0.1, z)))
			if l.size() >= 3:
				break
		many(PolyGreen.palm(3 + k, 5.6 + k * 0.4, Vector3(1.7, 0, 0.2)), w, l)


func _rim(x: float, z: float) -> float:
	return level.world.country.rim(x, z) if "country" in level.world else -5.0


## Far islands, soft in the haze.
func _mountains() -> void:
	for k in 9:
		var a := TAU * k / 9.0 + rng.randf_range(-0.25, 0.25)
		var far := rng.randf_range(420.0, 760.0)
		var at := Vector3(cos(a) * far, float(level.plan.realm.level) - 6.0, sin(a) * far + level.plan.middle.y)
		for i in 4:
			var s := rng.randf_range(30.0, 75.0)
			put(stone(90 + k * 5 + i, 2, 6, 0.12), mat(Color(0.22, 0.44, 0.24).lerp(Color(0.42, 0.48, 0.44), rng.randf()), 0.95), at + Vector3(rng.randf_range(-70, 70), 0, rng.randf_range(-70, 70)), Vector3(s * 1.5, s, s * 1.3), rng.randf() * TAU).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
