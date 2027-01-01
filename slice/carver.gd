class_name SliceCarver
extends RefCounted
## Cuts stone: gathers faces into one mesh, each face with its place on the sheet of carved bands
## (tools/look/carve_sheet.py). Mouldings run round rectangles (ring) and pillars (turned); SliceOrnate builds with it.
## Model space: y up, metres; faces are given as seen from outside: lower left, lower right, upper right, upper left.

const SHEET := 4.0
## Where each band begins on the sheet, how high it is, and how long one motif of it.
const BANDS := {"figures": [0.0, 1.0, 0.8], "elephants": [1.0, 0.5, 0.6667], "geese": [1.5, 0.28, 0.3077], "vine": [1.78, 0.4, 1.0], "kudu": [2.18, 0.5, 0.6667],
	"petals": [2.68, 0.28, 0.2], "diamonds": [2.96, 0.32, 0.2857], "jali": [3.28, 0.42, 0.3333], "beads": [3.70, 0.10, 0.08], "dentils": [3.80, 0.12, 0.125], "": [3.945, 0.03, 4.0]}

var pos := PackedVector3Array()
var nor := PackedVector3Array()
var tan := PackedFloat32Array()
var uv := PackedVector2Array()
var uv2 := PackedVector2Array()
var col := PackedColorArray()
var at := Transform3D.IDENTITY ## where what follows is put
var gold := 0.0
var paint := 0.0
var perches: Array = [] ## [where his soles are, figure under it or "", cracked]
var lamps: Array[Vector3] = [] ## places for small lamps
var mouths: Array[Vector3] = [] ## where water comes out of a spout
var solids: Array = [] ## [x, z, half x, half z, bottom, top], as SliceBuildings wants them


func face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, band := "", laid := false, low := 1.0, high := 1.0, u := Vector2.INF, gilt := -1.0) -> void:
	var g := gold if gilt < 0.0 else gilt
	var q: Array[Vector3] = [at * a, at * b, at * c, at * d]
	var along: Vector3 = q[1] - q[0]
	if along.length() < 0.0005:
		along = q[2] - q[3]
	var up: Vector3 = (q[3] + q[2]) - (q[0] + q[1])
	var n := along.cross(up).normalized()
	if n == Vector3.ZERO:
		return
	var t := along.normalized()
	var B: Array = BANDS[band]
	var v0: float = (B[0] + 0.004) / SHEET
	var v1: float = (B[0] + B[1] - 0.004) / SHEET
	var u0 := 0.0
	var u1 := 0.0
	if band != "":
		if u != Vector2.INF:
			u0 = u.x
			u1 = u.y
		else: # whole motifs only, and not drawn out
			var high_ := up.length() * 0.5
			var n_: float = maxf(1.0, roundf(maxf(a.distance_to(b), c.distance_to(d)) * B[1] / maxf(high_, 0.01) / B[2]))
			u1 = n_ * B[2] / SHEET
	var U := [Vector2(u0, v1), Vector2(u1, v1), Vector2(u1, v0), Vector2(u0, v0)]
	var S := [low, low, high, high]
	for i in [0, 3, 2, 0, 2, 1]:
		pos.append(q[i])
		nor.append(n)
		tan.append_array([t.x, t.y, t.z, 1.0])
		uv.append(U[i])
		uv2.append(Vector2(1.0 if laid else 0.0, 0.0))
		col.append(Color(S[i], g, paint, 1.0 if band == "jali" else 0.0))


## A plain or carved box: middle of its foot, size. `front`: the band on its four sides.
func box(foot: Vector3, size: Vector3, band := "", laid := false, top := true, under := false) -> void:
	ring([[0.0, 0.0], [0.0, size.y, band]], size.x * 0.5, size.z * 0.5, foot, laid)
	if top:
		slab(foot + Vector3(0, size.y, 0), size.x * 0.5, size.z * 0.5, laid)
	if under:
		slab(foot, size.x * 0.5, size.z * 0.5, laid, true)


## A level face, seen from above or below.
func slab(c: Vector3, hx: float, hz: float, laid := false, below := false) -> void:
	if below:
		face(c + Vector3(-hx, 0, -hz), c + Vector3(hx, 0, -hz), c + Vector3(hx, 0, hz), c + Vector3(-hx, 0, hz), "", laid, 0.55, 0.55)
	else:
		face(c + Vector3(-hx, 0, hz), c + Vector3(hx, 0, hz), c + Vector3(hx, 0, -hz), c + Vector3(-hx, 0, -hz), "", laid)


## How dark each step of a moulding lies: whatever stands farther out beside it takes its light.
static func _shades(line: Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i in line.size():
		var most: float = line[i][0]
		for k in [i - 1, i + 1]:
			if k >= 0 and k < line.size():
				most = maxf(most, line[k][0])
		out.append(clampf(1.0 - (most - line[i][0]) * 3.2, 0.42, 1.0))
	return out


## A moulding round a rectangle: steps [how far out, how high, band, gold], from the foot up. sides: which of the four
## (0: front -z, 1: +x, 2: back +z, 3: -x).
func ring(line: Array, hx: float, hz: float, foot := Vector3.ZERO, laid := false, sides := [0, 1, 2, 3]) -> void:
	var dark := _shades(line)
	for s in sides:
		for i in range(1, line.size()):
			var p: Array = line[i - 1]
			var q: Array = line[i]
			var band: String = q[2] if q.size() > 2 else ""
			var gilt: float = q[3] if q.size() > 3 else -1.0
			var k := []
			for e in [[p, -1.0], [p, 1.0], [q, 1.0], [q, -1.0]]:
				var o: float = e[0][0]
				var x: float = hx + o
				var z: float = hz + o
				var v: Vector3
				match s: # as seen from outside, left is -1
					0: v = Vector3(-x * e[1], 0, -z)
					1: v = Vector3(x, 0, -z * e[1])
					2: v = Vector3(x * e[1], 0, z)
					_: v = Vector3(-x, 0, z * e[1])
				k.append(foot + v + Vector3(0, e[0][1], 0))
			face(k[0], k[1], k[2], k[3], band, laid and band == "" and absf(q[0] - p[0]) < 0.02 and q[1] - p[1] > 0.35, dark[i - 1], dark[i], Vector2.INF, gilt)


## A moulding along a straight line only, seen from the front (-z), its ends closed by nothing.
func strip(line: Array, x0: float, x1: float, foot := Vector3.ZERO, laid := false) -> void:
	var dark := _shades(line)
	for i in range(1, line.size()):
		var p: Array = line[i - 1]
		var q: Array = line[i]
		face(foot + Vector3(x1, p[1], -p[0]), foot + Vector3(x0, p[1], -p[0]), foot + Vector3(x0, q[1], -q[0]), foot + Vector3(x1, q[1], -q[0]),
			q[2] if q.size() > 2 else "", laid and q.size() < 3 and q[1] - p[1] > 0.35, dark[i - 1], dark[i], Vector2.INF, q[3] if q.size() > 3 else -1.0)


## The same turned on a wheel: steps [radius, how high, band, gold], with so many flat sides. ribs: every second side set back by so much.
func turned(line: Array, sides: int, foot := Vector3.ZERO, spin := 0.0, closed := true) -> void:
	var dark := _shades(line)
	var k := 1.0 / cos(PI / sides)
	for i in range(1, line.size()):
		var p: Array = line[i - 1]
		var q: Array = line[i]
		var band: String = q[2] if q.size() > 2 else ""
		var gilt: float = q[3] if q.size() > 3 else -1.0
		var B: Array = BANDS[band]
		var tall := Vector2(p[0], p[1]).distance_to(Vector2(q[0], q[1]))
		var round_: float = maxf(p[0], q[0]) * TAU * B[1] / maxf(tall, 0.01)
		var motifs: float = maxf(1.0, roundf(round_ / B[2])) * B[2] / SHEET
		for s in sides:
			var a := TAU * (s - 0.5) / sides + spin
			var b := TAU * (s + 0.5) / sides + spin
			var l := Vector3(sin(a), 0, -cos(a)) * k # the front (-z) first, then on towards +x: left is the later one
			var r := Vector3(sin(b), 0, -cos(b)) * k
			face(foot + r * p[0] + Vector3(0, p[1], 0), foot + l * p[0] + Vector3(0, p[1], 0), foot + l * q[0] + Vector3(0, q[1], 0), foot + r * q[0] + Vector3(0, q[1], 0),
				band, false, dark[i - 1], dark[i], Vector2(motifs * s / sides, motifs * (s + 1) / sides), gilt)
	if closed:
		var top: Array = line[-1]
		if top[0] > 0.01:
			for s in sides:
				var a := TAU * (s - 0.5) / sides + spin
				var b := TAU * (s + 0.5) / sides + spin
				var c := foot + Vector3(0, top[1], 0)
				var l: Vector3 = c + Vector3(sin(a), 0, -cos(a)) * k * top[0]
				var r: Vector3 = c + Vector3(sin(b), 0, -cos(b)) * k * top[0]
				face(r, l, c, c)


## Another mesh, turned to stone.
func put(mesh: Mesh, where := Transform3D.IDENTITY) -> void:
	for s in mesh.get_surface_count():
		var arr := mesh.surface_get_arrays(s)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx = arr[Mesh.ARRAY_INDEX]
		var order: PackedInt32Array = idx if idx != null and not idx.is_empty() else PackedInt32Array(range(v.size()))
		for i in range(0, order.size(), 3):
			var q: Array[Vector3] = [at * (where * v[order[i]]), at * (where * v[order[i + 1]]), at * (where * v[order[i + 2]])]
			var n: Vector3 = (q[2] - q[0]).cross(q[1] - q[0]).normalized()
			var t := (n.cross(Vector3.UP) if absf(n.y) < 0.95 else Vector3.RIGHT).normalized()
			for p in q:
				pos.append(p)
				nor.append(n)
				tan.append_array([t.x, t.y, t.z, 1.0])
				uv.append(Vector2(0.0, 3.96 / SHEET))
				uv2.append(Vector2.ZERO)
				col.append(Color(clampf(0.80 + 0.28 * n.y, 0.5, 1.0), gold, paint, 0.0))


func solid(x: float, z: float, hx: float, hz: float, low: float, high: float) -> void:
	solids.append([x, z, hx, hz, low, high])


var _great: ArrayMesh
var _great_of := -1 ## how many corners it had when _great was made


## The same, with simpler forms for far away: for whole buildings (great.gd). Made once, shared by all that stand alike.
func great_mesh() -> ArrayMesh:
	if _great_of != pos.size():
		_great_of = pos.size()
		_great = SliceGreat.lighter(mesh())
	return _great


func mesh() -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = nor
	arr[Mesh.ARRAY_TANGENT] = tan
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_COLOR] = col
	var out := ArrayMesh.new()
	if not pos.is_empty():
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out
