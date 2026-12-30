class_name SliceVines
extends Node3D
## Climbing plants on a face of rock: dead, a net of grey wood; when water runs over them they swell, turn green from the
## top down and open their leaves and a few flowers. grow() lays them on the rock as it is drawn, tangle() heaps
## dead roots under a boulder, show_life() says how much of them lives.

const WOOD := """
shader_type spatial;
uniform float life = 0.0;
uniform float low = 0.0; // alive so high from below, though no water comes from above
uniform float thirst = 0.0;
varying float live;
varying float up;
void vertex() {
	up = UV.y;
	live = max(smoothstep(0.0, 0.10, life * 1.25 - UV.y), low > 0.0 ? smoothstep(1.0 - low - 0.06, 1.0 - low + 0.02, UV.y) : 0.0);
	VERTEX += NORMAL * COLOR.a * mix(0.0, 0.55, live);
}
void fragment() {
	float ring = 0.82 + 0.18 * sin(UV.x * 18.85 + UV.y * 240.0);
	vec3 dead = vec3(0.235, 0.200, 0.165) * ring;
	vec3 lives = mix(vec3(0.120, 0.105, 0.035), vec3(0.085, 0.150, 0.030), COLOR.r) * ring;
	ALBEDO = mix(dead, lives, live * (1.0 - 0.5 * thirst)) * mix(0.75, 1.15, COLOR.r);
	ROUGHNESS = mix(1.0, 0.68, live);
}
"""
const LEAF := """
shader_type spatial;
render_mode cull_disabled;
uniform float life = 0.0;
uniform float low = 0.0;
uniform float thirst = 0.0;
varying float live;
varying float shade;
varying vec3 tone;
void vertex() {
	float at = INSTANCE_CUSTOM.x;
	float late = INSTANCE_CUSTOM.y * 0.16;
	float k = max(life * 1.45 - at - late, low > 0.0 ? (at - (1.0 - low)) * 2.0 : 0.0);
	live = smoothstep(0.0, 0.24, k);
	float pop = live * (1.0 + 0.35 * sin(live * 3.14159));
	shade = VERTEX.y;
	vec3 v = VERTEX;
	v.z += 0.10 * sin(TIME * 1.9 + INSTANCE_CUSTOM.y * 40.0 + VERTEX.y * 2.0) * v.y; // a breath of wind, the water's own
	v.z -= thirst * 0.5 * v.y * v.y;
	v.x *= 1.0 - 0.5 * thirst;
	VERTEX = v * pop;
	tone = COLOR.rgb;
}
void fragment() {
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	float rib = smoothstep(0.02, 0.07, abs(UV.x));
	vec3 c = tone * mix(1.35, 1.0, rib);
	c = mix(c, vec3(0.30, 0.24, 0.08) * dot(c, vec3(2.2)), thirst * 0.75);
	ALBEDO = c;
	ROUGHNESS = 0.5;
	SPECULAR = 0.35;
	BACKLIGHT = c * 0.55;
}
"""

const BEHIND := 1.0

var _mats: Array[ShaderMaterial] = []
static var _leaf_mesh: ArrayMesh
static var _flower: ArrayMesh


func show_life(k: float, low: float, thirst: float) -> void:
	for m in _mats:
		m.set_shader_parameter("life", k)
		m.set_shader_parameter("low", low)
		m.set_shader_parameter("thirst", thirst)


# ------------------------------------------------------------------ the rock as it is drawn
## The land within a rectangle as triangles, with the crags pushed out as level.gd draws them.
static func skin(lv: SliceLevel, r: Rect2) -> TriangleMesh:
	var w := lv.world
	var row := w.wide + 1
	var out := PackedVector3Array()
	for gj in range(maxi(int(r.position.y) - w.z0, 1), mini(int(r.end.y) - w.z0 + 1, w.deep - 1)):
		for gi in range(maxi(int(r.position.x) - w.x0, 1), mini(int(r.end.x) - w.x0 + 1, w.wide - 1)):
			var n := 3 if w.steep_square(gi, gj) else 1
			var v: Array[Vector3] = []
			for b in n + 1:
				for a in n + 1:
					if n == 3:
						v.append(lv._crag_at(w.land, row, gi, gj, a / 3.0, b / 3.0)[0])
					else:
						v.append(Vector3(w.x0 + gi + a, w.land[(gj + b) * row + gi + a], w.z0 + gj + b))
			for b in n:
				for a in n:
					var q := b * (n + 1) + a
					out.append_array([v[q], v[q + 1], v[q + n + 2], v[q], v[q + n + 2], v[q + n + 1]])
	var t := TriangleMesh.new()
	t.create_from_faces(out)
	return t


## How far the rock stands out before `from`, in the direction `out`, at the height y. -INF: there is none.
static func stands_out(rock: TriangleMesh, from: Vector3, out: Vector3, y: float) -> float:
	var hit := rock.intersect_ray(Vector3(from.x, y, from.z) + out * 7.0, -out)
	if hit.is_empty():
		return -INF
	var s: float = 7.0 - (hit.position - (Vector3(from.x, y, from.z) + out * 7.0)).length()
	return s if s > -BEHIND else -INF # through the notch the ray meets rock far behind the face


# ------------------------------------------------------------------ building
## On the face below `top`: a net of stems `wide` to each side, down to the height `foot`.
func grow(lv: SliceLevel, rock: TriangleMesh, top: Vector3, out: Vector3, side: Vector3, wide: float, foot: float, luck: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = luck
	var high := top.y - foot
	var wood := SurfaceTool.new()
	wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	var leaves: Array = []
	var blooms: Array = []
	var stems := int(5 + wide * 3.0)
	for i in stems:
		var x := lerpf(-wide, wide, (i + rng.randf_range(0.2, 0.8)) / stems)
		var y := top.y - rng.randf_range(0.0, 0.5) # it comes out of a crack below the edge
		var ends := foot + (rng.randf_range(-0.1, 0.4) if i % 3 != 1 else high * rng.randf_range(0.1, 0.5))
		var pts := PackedVector3Array()
		var phase := rng.randf() * TAU
		var last := 0.3
		while y > ends:
			var sway := sin(phase + (top.y - y) * 0.9) * 0.34 + sin(phase * 2.0 + (top.y - y) * 2.1) * 0.12
			var at := x + sway
			var s := stands_out(rock, top + side * at, out, y)
			if not pts.is_empty() and absf(s - last) > 0.8:
				s = last # a spur of rock before the face, or a hole in it: it does not reach across
			last = lerpf(last, s if s > -INF else last, 0.7)
			var hang := 0.05 + 0.16 * maxf(0.0, sin(y * 1.7 + phase))
			pts.append(Vector3(top.x, y, top.z) + side * at + out * (last + hang))
			y -= 0.32
		_tube(wood, pts, rng.randf_range(0.045, 0.10), top.y, high, rng.randf())
		for k in range(2, pts.size() - 1):
			for n in rng.randi_range(0, 2):
				_leaf(leaves, rng, pts[k] + (pts[k + 1] - pts[k]) * rng.randf(), out, side, (top.y - pts[k].y) / high)
			if rng.randf() < 0.035:
				blooms.append([pts[k] + out * 0.14, (top.y - pts[k].y) / high, rng.randf()])
	for i in int(high * wide * 1.1): # small shoots from one stem to the next
		var y := top.y - rng.randf_range(0.4, high - 0.3)
		var x := rng.randf_range(-wide, wide)
		var pts := PackedVector3Array()
		var way := signf(rng.randf() - 0.5)
		var was := 0.0
		for k in 6:
			var at := x + way * k * 0.17
			var yy := y - 0.05 * k * k * 0.5
			var s := stands_out(rock, top + side * at, out, yy)
			if s == -INF or not pts.is_empty() and absf(s - was) > 0.4:
				break
			was = s
			pts.append(Vector3(top.x, yy, top.z) + side * at + out * (s + 0.05))
		if pts.size() > 3:
			_tube(wood, pts, 0.026, top.y, high, rng.randf())
			for k in pts.size():
				if rng.randf() < 0.75:
					_leaf(leaves, rng, pts[k], out, side, (top.y - pts[k].y) / high)
	_finish(wood, leaves, blooms, out)


## Dead roots under a boulder that sits at `at`, bent round it.
func tangle(at: Vector3, out: Vector3, side: Vector3, luck: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = luck
	var wood := SurfaceTool.new()
	wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	var leaves: Array = []
	for i in 13:
		var a := lerpf(-2.5, 2.5, i / 12.0) + rng.randf_range(-0.15, 0.15)
		var way := (out * cos(a) + side * sin(a)).normalized()
		var bent := way.cross(Vector3.UP) * rng.randf_range(-0.5, 0.5)
		var pts := PackedVector3Array()
		for k in 9:
			var t := k / 8.0
			var r := lerpf(0.7, 2.5, t) * rng.randf_range(0.96, 1.04)
			pts.append(at + way * r + bent * t * t + Vector3.UP * (0.55 + 0.42 * sin(t * PI) - 0.42 * t))
		_tube(wood, pts, rng.randf_range(0.07, 0.15), at.y + 1.0, 1.4, rng.randf())
		for k in range(2, 9):
			if rng.randf() < 0.8:
				_leaf(leaves, rng, pts[k] + Vector3.UP * 0.06, (way + Vector3.UP).normalized(), side, rng.randf() * 0.5)
	_finish(wood, leaves, [], Vector3.UP)


func _finish(wood: SurfaceTool, leaves: Array, blooms: Array, out: Vector3) -> void:
	var m := MeshInstance3D.new()
	m.mesh = wood.commit()
	m.material_override = SliceDownpour.mat(WOOD)
	_mats.append(m.material_override)
	m.set_meta("dressed", true)
	add_child(m)
	var leaf_mat := SliceDownpour.mat(LEAF)
	_mats.append(leaf_mat)
	_many(leaf_mesh(), leaves, leaf_mat)
	var bl: Array = []
	for b in blooms:
		var z := (out + Vector3(0, 0.35, 0)).normalized()
		var x := Vector3.UP.cross(z).normalized()
		bl.append([Transform3D(Basis(x, z.cross(x), z) * Basis(Vector3.BACK, b[2] * TAU) * Basis().scaled(Vector3.ONE * lerpf(0.75, 1.15, b[2])), b[0]), b[1], b[2], Color.WHITE])
	_many(flower_mesh(), bl, leaf_mat)


func _many(mesh: Mesh, list: Array, mat: Material) -> void:
	if list.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, list[i][0])
		mm.set_instance_custom_data(i, Color(clampf(list[i][1], 0.0, 1.0), list[i][2], 0, 0))
		mm.set_instance_color(i, list[i][3])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat
	n.set_meta("dressed", true)
	add_child(n)


func _leaf(list: Array, rng: RandomNumberGenerator, at: Vector3, out: Vector3, side: Vector3, down: float) -> void:
	var y := (Vector3.DOWN * rng.randf_range(0.5, 1.0) + side * rng.randf_range(-0.8, 0.8) + out * rng.randf_range(0.1, 0.6)).normalized() # its tip hangs
	var z := (out + side * rng.randf_range(-0.5, 0.5) + Vector3.UP * rng.randf_range(0.0, 0.6)).normalized()
	var x := y.cross(z).normalized()
	z = x.cross(y)
	var s := rng.randf_range(0.20, 0.40)
	var c := Color(0.075, 0.190, 0.028).lerp(Color(0.190, 0.340, 0.055), rng.randf())
	if rng.randf() < 0.12:
		c = Color(0.26, 0.36, 0.07)
	list.append([Transform3D(Basis(x * s, y * s, z * s), at + out * 0.03), down, rng.randf(), c])


func _tube(st: SurfaceTool, pts: PackedVector3Array, r: float, top: float, high: float, luck: float) -> void:
	const N := 5
	var rings: Array = []
	for i in pts.size():
		var way := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var a := way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).normalized()
		var b := way.cross(a)
		var k := r * lerpf(1.0, 0.35, float(i) / pts.size())
		var ring: Array = []
		for j in N + 1:
			var n := a * cos(TAU * j / N) + b * sin(TAU * j / N)
			ring.append([pts[i] + n * k, n, Vector2(float(j) / N, clampf((top - pts[i].y) / maxf(high, 0.1), 0.0, 1.0)), k])
		rings.append(ring)
	for i in pts.size() - 1:
		for j in N:
			for q in [rings[i][j], rings[i + 1][j], rings[i][j + 1], rings[i][j + 1], rings[i + 1][j], rings[i + 1][j + 1]]:
				st.set_normal(q[1])
				st.set_uv(q[2])
				st.set_color(Color(luck, 0, 0, q[3]))
				st.add_vertex(q[0])


## A pointed heart, folded a little along its rib. It hangs from its stalk along +y.
static func leaf_mesh() -> ArrayMesh:
	if _leaf_mesh == null:
		var rim := [[0.0, 0.0], [0.36, 0.06], [0.50, 0.32], [0.40, 0.62], [0.17, 0.90], [0.0, 1.12]]
		_leaf_mesh = _fan(rim, 0.16)
	return _leaf_mesh


static func _fan(rim: Array, fold: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.0, 1.0]:
		for i in rim.size() - 1:
			var a := Vector3(rim[i][0] * s, rim[i][1], fold * rim[i][0])
			var b := Vector3(rim[i + 1][0] * s, rim[i + 1][1], fold * rim[i + 1][0] - 0.10 * rim[i + 1][1])
			var ra := Vector3(0, a.y, -0.10 * a.y * a.y)
			var rb := Vector3(0, b.y, -0.10 * b.y * b.y)
			for v: Vector3 in ([ra, b, a, ra, rb, b] if s > 0 else [ra, a, b, ra, b, rb]):
				st.set_normal(Vector3(-s * 0.3, 0, 1).normalized())
				st.set_uv(Vector2(v.x, v.y))
				st.set_color(Color.WHITE)
				st.add_vertex(v)
	return st.commit()


## Five white petals with a yellow heart, as wide as a hand; it looks along +z.
static func flower_mesh() -> ArrayMesh:
	if _flower == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 5:
			var a := TAU * i / 5.0
			var y := Vector3(cos(a), sin(a), 0.25)
			var x := Vector3(-sin(a), cos(a), 0) * 0.085
			var pts := [Vector3.ZERO, y * 0.12 + x, y * 0.22 + x * 0.6, y * 0.24, y * 0.22 - x * 0.6, y * 0.12 - x]
			for k in range(1, 5):
				for v: Vector3 in [pts[0], pts[k + 1], pts[k]]:
					st.set_normal(Vector3(0, 0, 1))
					st.set_uv(Vector2(0.5, 0))
					st.set_color(Color(0.86, 0.82, 0.74).lerp(Color(0.80, 0.62, 0.12), 1.0 - smoothstep(0.0, 0.08, v.length())))
					st.add_vertex(v)
		_flower = st.commit()
	return _flower
