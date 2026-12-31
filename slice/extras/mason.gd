class_name SliceMason
extends RefCounted
## Cuts stone, bronze and wood into ornate Indian shapes for the extras of a level: carved pillars, cornices, shrine
## towers, lotus discs, pierced screens. Everything of one stuff becomes one mesh: set shapes, then put(parent).

const STONE := Color(0.60, 0.50, 0.39)
const COLOURS := {
	"stone": Color(0.62, 0.52, 0.41), "deep": Color(0.36, 0.29, 0.23), "pale": Color(0.76, 0.67, 0.54),
	"bronze": Color(0.72, 0.46, 0.17), "gold": Color(0.95, 0.68, 0.24), "wood": Color(0.33, 0.20, 0.11),
	"red": Color(0.60, 0.16, 0.08), "shade": Color(0.10, 0.08, 0.07), "indigo": Color(0.10, 0.20, 0.32),
	"brick": Color(0.50, 0.27, 0.17), "glow": Color(1.0, 0.72, 0.28), "iron": Color(0.16, 0.15, 0.15), "ash": Color(0.24, 0.22, 0.21),
	"clay": Color(0.52, 0.34, 0.23), "madder": Color(0.31, 0.085, 0.06), "sand": Color(0.62, 0.52, 0.39),
}
static var _made := {}

var at := Transform3D() ## where the next shapes go
var _st := {}


static func stuff(what: String) -> StandardMaterial3D:
	if _made.has(what):
		return _made[what]
	var m := StandardMaterial3D.new()
	m.albedo_color = COLOURS[what]
	m.roughness = 0.92
	match what:
		"bronze", "gold":
			m.metallic = 0.75
			m.roughness = 0.36
		"glow":
			m.emission_enabled = true
			m.emission = COLOURS.glow
			m.emission_energy_multiplier = 1.6
		"stone", "deep", "pale": # weathered: the same rock as the hills, without its pattern swallowing the carving
			m.albedo_texture = load("res://slice/assets/env/mossy_rock/mossy_rock_diff_1k.jpg")
			if m.albedo_texture:
				m.albedo_color = COLOURS[what] * 1.75
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3.ONE * 0.22
	_made[what] = m
	return m


func _tool(what: String) -> SurfaceTool:
	if not _st.has(what):
		var s := SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		s.set_smooth_group(-1)
		_st[what] = s
	return _st[what]


func _face(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	s.add_vertex(at * a)
	s.add_vertex(at * b)
	s.add_vertex(at * c)


func _quad(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, e: Vector3) -> void:
	_face(s, a, b, c)
	_face(s, a, c, e)


## A block: the middle of its foot, its size, and how much narrower its top is.
func box(what: String, foot: Vector3, size: Vector3, taper := 0.0, turn := 0.0) -> SliceMason:
	var s := _tool(what)
	var h := size * 0.5
	var p: Array[Vector3] = []
	for y in [0.0, size.y]:
		var k := 1.0 - (taper if y > 0.0 else 0.0)
		for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			p.append(foot + Vector3(q.x * h.x * k, y, q.y * h.z * k).rotated(Vector3.UP, turn))
	for i in 4:
		var j := (i + 1) % 4
		_quad(s, p[i], p[j], p[j + 4], p[i + 4])
	_quad(s, p[4], p[5], p[6], p[7])
	_quad(s, p[3], p[2], p[1], p[0])
	return self


## A turned shape: outline [[radius, height], ...] from below; sides 4 gives a stepped square one.
func turned(what: String, foot: Vector3, outline: Array, sides := 12, turn := 0.0, ribs := 0.0) -> SliceMason:
	var s := _tool(what)
	for i in outline.size() - 1:
		var a: Array = outline[i]
		var b: Array = outline[i + 1]
		for k in sides:
			var u := TAU * k / sides + turn
			var v := TAU * (k + 1) / sides + turn
			var ru := 1.0 - (ribs if k % 2 else 0.0)
			var rv := 1.0 - (ribs if (k + 1) % 2 else 0.0)
			var p := foot + Vector3(cos(u) * a[0] * ru, a[1], sin(u) * a[0] * ru)
			var q := foot + Vector3(cos(v) * a[0] * rv, a[1], sin(v) * a[0] * rv)
			var r := foot + Vector3(cos(v) * b[0] * rv, b[1], sin(v) * b[0] * rv)
			var t := foot + Vector3(cos(u) * b[0] * ru, b[1], sin(u) * b[0] * ru)
			if a[0] > 0.001:
				_face(s, p, q, r)
			if b[0] > 0.001:
				_face(s, p, r, t)
	return self


## A bar from a to b.
func bar(what: String, a: Vector3, b: Vector3, r: float, sides := 6) -> SliceMason:
	var was := at
	var up := (b - a).normalized()
	var side := up.cross(Vector3.RIGHT if absf(up.x) < 0.9 else Vector3.FORWARD).normalized()
	at = at * Transform3D(Basis(side, up, side.cross(up)), a)
	turned(what, Vector3.ZERO, [[0.0, 0.0], [r, 0.0], [r, a.distance_to(b)], [0.0, a.distance_to(b)]], sides)
	at = was
	return self


## A ring lying flat (turn `at` to stand it up).
func ring(what: String, mid: Vector3, far: float, thick: float, sides := 20) -> SliceMason:
	var s := _tool(what)
	for i in sides:
		for j in 6:
			var c := []
			for q in [[i, j], [i, j + 1], [i + 1, j + 1], [i + 1, j]]:
				var u: float = TAU * q[0] / sides
				var v: float = TAU * q[1] / 6
				var r := far + cos(v) * thick
				c.append(mid + Vector3(cos(u) * r, sin(v) * thick, sin(u) * r))
			_quad(s, c[0], c[1], c[2], c[3])
	return self


## An open lotus, seen from above or, with `at` turned, on a wall.
func lotus(what: String, mid: Vector3, r: float, petals := 12, heart := "gold") -> SliceMason:
	var s := _tool(what)
	for ring_ in 2:
		var far := r * (1.0 if ring_ == 0 else 0.66)
		var y := 0.03 * r * (1 + ring_ * 2)
		for i in petals:
			var a := TAU * (i + 0.5 * ring_) / petals
			var w := PI / petals * 0.92
			var tip := mid + Vector3(cos(a) * far, y * 0.4, sin(a) * far)
			var l := mid + Vector3(cos(a - w) * far * 0.66, y, sin(a - w) * far * 0.66)
			var e := mid + Vector3(cos(a + w) * far * 0.66, y, sin(a + w) * far * 0.66)
			var ridge := mid + Vector3(cos(a) * far * 0.6, y + 0.1 * r, sin(a) * far * 0.6)
			var root := mid + Vector3(0, y, 0)
			for f in [[root, l, ridge], [root, ridge, e], [l, tip, ridge], [ridge, tip, e]]:
				_face(s, f[0], f[1], f[2])
	turned(heart, mid, [[r * 0.24, 0.0], [r * 0.22, 0.16 * r], [0.0, 0.2 * r]], 10)
	return self


## A pillar as at Hampi: square foot, eight sides, carved cubes, a bracket like a hanging bud.
func pillar(foot: Vector3, high: float, thick := 0.34, what := "stone") -> SliceMason:
	var t := thick
	box(what, foot, Vector3(t * 3.0, high * 0.05, t * 3.0))
	box(what, foot + Vector3(0, high * 0.05, 0), Vector3(t * 2.5, high * 0.17, t * 2.5))
	box("deep", foot + Vector3(0, high * 0.22, 0), Vector3(t * 2.7, high * 0.02, t * 2.7))
	turned(what, foot + Vector3(0, high * 0.24, 0), [[t * 1.12, 0], [t, high * 0.03], [t, high * 0.17], [t * 1.12, high * 0.2]], 8, PI / 8)
	box(what, foot + Vector3(0, high * 0.44, 0), Vector3(t * 2.2, high * 0.12, t * 2.2))
	turned(what, foot + Vector3(0, high * 0.56, 0), [[t * 1.1, 0], [t * 0.92, high * 0.03], [t * 0.92, high * 0.15], [t * 1.15, high * 0.19]], 16, 0.0, 0.08)
	turned("pale", foot + Vector3(0, high * 0.75, 0), [[t * 1.0, 0], [t * 1.55, high * 0.045], [t * 1.55, high * 0.07], [t * 1.1, high * 0.1]], 16, 0.0, 0.06)
	box(what, foot + Vector3(0, high * 0.85, 0), Vector3(t * 2.5, high * 0.06, t * 2.5))
	for q in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		box(what, foot + Vector3(q.x * t * 1.75, high * 0.9, q.y * t * 1.75), Vector3(t * (1.6 if q.x else 1.5), high * 0.1, t * (1.6 if q.y else 1.5)))
		turned("pale", foot + Vector3(q.x * t * 2.25, high * 0.84, q.y * t * 2.25), [[0.0, 0], [t * 0.32, high * 0.03], [t * 0.36, high * 0.05], [t * 0.2, high * 0.07]], 8)
	box(what, foot + Vector3(0, high * 0.91, 0), Vector3(t * 2.2, high * 0.09, t * 2.2))
	return self


## The curved eave that every such building has, with small arches on it. mid: the middle of its lower edge.
func eave(mid: Vector3, wide: float, deep: float, what := "stone") -> SliceMason:
	box("deep", mid, Vector3(wide, 0.12, deep))
	var s := _tool(what)
	var prev := []
	for q in [[0.42, 0.10], [0.36, 0.26], [0.2, 0.38], [0.0, 0.46]]:
		var x: float = wide * 0.5 + q[0]
		var z: float = deep * 0.5 + q[0]
		var row := [mid + Vector3(-x, q[1], -z), mid + Vector3(x, q[1], -z), mid + Vector3(x, q[1], z), mid + Vector3(-x, q[1], z)]
		if not prev.is_empty():
			for i in 4:
				_quad(s, prev[i], row[i], row[(i + 1) % 4], prev[(i + 1) % 4])
		else:
			_quad(s, row[0], row[1], row[2], row[3])
		prev = row
	_quad(s, prev[0], prev[3], prev[2], prev[1])
	var n := maxi(2, int(wide / 1.1))
	for i in n:
		var x := wide * ((i + 0.5) / n - 0.5)
		for side in [-1.0, 1.0]:
			var was := at
			at = at * Transform3D(Basis(Vector3.RIGHT, PI / 2), mid + Vector3(x, 0.24, side * (deep * 0.5 + 0.33)))
			ring("pale", Vector3.ZERO, 0.15, 0.045, 10)
			at = was
	return self


## The stepped tower over a shrine, smaller from storey to storey, a ribbed stone and a golden pot on top.
func tower(foot: Vector3, wide: float, deep: float, storeys := 3, what := "stone") -> SliceMason:
	var y := 0.0
	var k := 1.0
	for i in storeys:
		var h := 0.62 * k + 0.2
		box(what, foot + Vector3(0, y, 0), Vector3(wide * k, h, deep * k), 0.08)
		var n := maxi(3, int(wide * k / 0.55))
		for j in n: # little shrines along the edge
			var x := wide * k * ((j + 0.5) / n - 0.5)
			for side in [-1.0, 1.0]:
				box("pale", foot + Vector3(x, y + 0.08, side * deep * k * 0.5), Vector3(0.26 * k + 0.06, h * 0.62, 0.16), 0.25)
		box("deep", foot + Vector3(0, y + h, 0), Vector3(wide * k * 1.02, 0.1, deep * k * 1.02))
		y += h + 0.1
		k *= 0.74
	var r := minf(wide, deep) * k * 0.55
	turned("pale", foot + Vector3(0, y, 0), [[r * 0.7, 0], [r * 1.15, r * 0.35], [r * 1.15, r * 0.6], [r * 0.5, r * 0.95], [0.0, r * 0.95]], 20, 0.0, 0.1)
	turned("gold", foot + Vector3(0, y + r * 0.88, 0), [[r * 0.2, 0], [r * 0.45, r * 0.3], [r * 0.4, r * 0.5], [r * 0.14, r * 0.62], [r * 0.2, r * 0.7], [0.0, r * 1.2]], 12)
	return self


## A screen of pierced stone between two points, standing on a low wall.
func screen(a: Vector3, b: Vector3, high: float) -> SliceMason:
	var long := a.distance_to(b)
	var was := at
	at = at * Transform3D(Basis(Vector3.UP, atan2(b.x - a.x, b.z - a.z) - PI / 2), (a + b) * 0.5)
	box("stone", Vector3.ZERO, Vector3(long, high * 0.24, 0.42))
	box("pale", Vector3(0, high * 0.24, 0), Vector3(long, 0.1, 0.5))
	box("stone", Vector3(0, high - 0.22, 0), Vector3(long, 0.22, 0.42))
	var n := maxi(1, roundi(long / 0.62))
	var y0 := high * 0.24 + 0.1
	var tall := high - 0.22 - y0
	for i in n + 1:
		box("stone", Vector3(long * (float(i) / n - 0.5), y0, 0), Vector3(0.13, tall, 0.2))
	for i in n:
		var x := long * ((i + 0.5) / n - 0.5)
		for j in 3:
			var hold := at
			at = at * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(x, y0 + tall * (j + 0.5) / 3.0, 0))
			ring("stone", Vector3.ZERO, minf(long / n, tall / 3.0) * 0.42, 0.05, 8)
			at = hold
	at = was
	return self


## All shapes so far, one mesh for each stuff.
func put(on: Node3D, far := 130.0) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for what in _st:
		var s: SurfaceTool = _st[what]
		s.generate_normals()
		var n := MeshInstance3D.new()
		n.mesh = s.commit()
		n.material_override = SliceVeil.through(stuff(what))
		SliceGreat.stand(n, 1.0, far)
		if what == "glow":
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		on.add_child(n)
		out.append(n)
	_st.clear()
	at = Transform3D()
	return out
