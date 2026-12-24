class_name Shape
extends RefCounted
## Builds faceted (flat-shaded) meshes from rings of points, painted per face.
## Two surfaces: matte paint (skin, fur, cloth, stone) and gold.
## With a skeleton it also gives every point its bones, so clips can move it.

const PLAIN := 0
const GOLD := 1

var skel: Skeleton3D
var shade := 0.05 ## how much one facet may differ in brightness from the next
var rng := RandomNumberGenerator.new()
var _st: Array[Dictionary] = []


func _init(s: Skeleton3D = null, seed_v := 1) -> void:
	skel = s
	rng.seed = seed_v
	for i in 2:
		_st.append({"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(),
			"b": PackedInt32Array(), "w": PackedFloat32Array()})


## One facet. out: a direction that must be outside.
func tri(a: Vector3, b: Vector3, c: Vector3, out: Vector3, col: Color, w := Callable(), metal := PLAIN) -> void:
	var n := (b - a).cross(c - a)
	if n.length_squared() < 1e-12:
		return
	n = n.normalized()
	if n.dot(out) < 0.0:
		n = -n
		var t := b
		b = c
		c = t
	# Godot draws the side from which the points run clockwise
	var pts := [a, c, b]
	var k := 1.0 + rng.randf_range(-shade, shade)
	var cc := Color(col.r * k, col.g * k, col.b * k)
	var s := _st[metal]
	for p: Vector3 in pts:
		s.v.append(p)
		s.n.append(n)
		s.c.append(cc)
		if skel:
			var ws: Array = w.call(p)
			for i in 4:
				s.b.append(ws[i][0] if i < ws.size() else 0)
				s.w.append(ws[i][1] if i < ws.size() else 0.0)


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, out: Vector3, col: Color, w := Callable(), metal := PLAIN, flip := false) -> void:
	if flip:
		tri(a, b, d, out, col, w, metal)
		tri(b, c, d, out, col, w, metal)
	else:
		tri(a, b, c, out, col, w, metal)
		tri(a, c, d, out, col, w, metal)


## Skin over a row of closed rings (same number of points in each).
## col: a Color, or a Callable(ring, side) -> Color.
func loft(rings: Array, col: Variant, w := Callable(), metal := PLAIN, cap_a := true, cap_b := true) -> void:
	var n: int = rings[0].size()
	var mids: Array[Vector3] = []
	for r: PackedVector3Array in rings:
		var m := Vector3.ZERO
		for p in r:
			m += p
		mids.append(m / n)
	for i in rings.size() - 1:
		var mid := (mids[i] + mids[i + 1]) * 0.5
		for j in n:
			var k := (j + 1) % n
			var a: Vector3 = rings[i][j]
			var b: Vector3 = rings[i][k]
			var c: Vector3 = rings[i + 1][k]
			var d: Vector3 = rings[i + 1][j]
			var cc: Color = col.call(i, j) if col is Callable else col
			# the diagonal mirrors left and right, so faces and chests stay even
			quad(a, b, c, d, (a + b + c + d) * 0.25 - mid, cc, w, metal, j * 2 >= n)
	if cap_a:
		_cap(rings[0], mids[0], mids[0] - mids[1], col.call(0, 0) if col is Callable else col, w, metal)
	if cap_b:
		var l := rings.size() - 1
		_cap(rings[l], mids[l], mids[l] - mids[l - 1], col.call(l - 1, 0) if col is Callable else col, w, metal)


func _cap(r: PackedVector3Array, mid: Vector3, out: Vector3, col: Color, w: Callable, metal: int) -> void:
	for j in r.size():
		tri(r[j], r[(j + 1) % r.size()], mid, out, col, w, metal)


static func ring(c: Vector3, u: Vector3, v: Vector3, sides: int, turn := 0.0) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in sides:
		var a := TAU * (i + turn) / sides
		out.append(c + u * cos(a) + v * sin(a))
	return out


## A tube along a path; radii per point.
func tube(path: Array, radii: Array, sides: int, col: Variant, w := Callable(), metal := PLAIN, up := Vector3.UP) -> void:
	var rings := []
	for i in path.size():
		var d: Vector3 = (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var u := d.cross(up if absf(d.dot(up)) < 0.95 else Vector3.RIGHT).normalized()
		rings.append(ring(path[i], u * radii[i], u.cross(d).normalized() * radii[i], sides))
	loft(rings, col, w, metal)


## A lump: a ball of facets, squeezed and dented.
func ball(c: Vector3, size: Vector3, col: Variant, w := Callable(), metal := PLAIN, rough := 0.0, detail := 1, flat_z := 9.0) -> void:
	var seed_n := rng.randi() % 999
	var noise := FastNoiseLite.new()
	noise.seed = seed_n
	noise.frequency = 0.9
	var shift := func(p: Vector3) -> Vector3:
		p = p.normalized() * (1.0 + rough * noise.get_noise_3dv(p * 1.3) * 2.0)
		p.z = minf(p.z, flat_z)
		return c + p * size
	for f in ico(detail):
		var a: Vector3 = shift.call(f[0])
		var b: Vector3 = shift.call(f[1])
		var d: Vector3 = shift.call(f[2])
		var m := (a + b + d) / 3.0
		tri(a, b, d, m - c, col.call(m) if col is Callable else col, w, metal)


## A spike or a leaf-shaped pyramid.
func spike(base: Vector3, tip: Vector3, u: Vector3, v: Vector3, sides: int, col: Color, w := Callable(), metal := PLAIN) -> void:
	var r := ring(base, u, v, sides)
	for i in sides:
		var a := r[i]
		var b := r[(i + 1) % sides]
		tri(a, b, tip, (a + b) * 0.5 - base + (tip - base) * 0.05, col, w, metal)


static var _ico := {}
static func ico(detail: int) -> Array:
	if _ico.has(detail):
		return _ico[detail]
	var out := []
	if detail == 0:
		var t := (1.0 + sqrt(5.0)) / 2.0
		var v := [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t),
			Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
		for f in [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
				[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]:
			out.append([v[f[0]].normalized(), v[f[1]].normalized(), v[f[2]].normalized()])
	else:
		for f in ico(detail - 1):
			var ab: Vector3 = (f[0] + f[1]).normalized()
			var bc: Vector3 = (f[1] + f[2]).normalized()
			var ca: Vector3 = (f[2] + f[0]).normalized()
			out.append_array([[f[0], ab, ca], [ab, f[1], bc], [ca, bc, f[2]], [ab, bc, ca]])
	_ico[detail] = out
	return out


static var _mats: Array[StandardMaterial3D] = []
static func mats() -> Array[StandardMaterial3D]:
	if _mats.is_empty():
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = 0.82
		m.rim_enabled = true
		m.rim = 0.2
		m.rim_tint = 0.6
		var g := StandardMaterial3D.new()
		g.vertex_color_use_as_albedo = true
		g.vertex_color_is_srgb = true
		g.metallic = 0.75
		g.roughness = 0.42
		_mats = [m, g]
	return _mats


func mesh() -> ArrayMesh:
	var out := ArrayMesh.new()
	for i in 2:
		var s := _st[i]
		if s.v.is_empty():
			continue
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = s.v
		a[Mesh.ARRAY_NORMAL] = s.n
		a[Mesh.ARRAY_COLOR] = s.c
		if skel:
			a[Mesh.ARRAY_BONES] = s.b
			a[Mesh.ARRAY_WEIGHTS] = s.w
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		out.surface_set_material(out.get_surface_count() - 1, mats()[i])
	return out


func node() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh()
	return m
