class_name SliceSeaThings
extends RefCounted
## Bodies of what the waves carry: rafts, wrecks, giant shells. The middle at 0, he stands at +size.y / 2.
## In a level: a line in "floats" of the extra "ocean" with "kind": raft, wreck or shell; make() gives the node.

const SIZES := {"raft": [3.0, 0.9, 3.0], "wreck": [3.3, 2.1, 6.4], "shell": [3.2, 1.1, 3.2]}
const ROPE := Color(0.62, 0.50, 0.31)
static var _kept := {}
static var _wood: StandardMaterial3D
static var _pearl: StandardMaterial3D

var st := SurfaceTool.new()
var rng := RandomNumberGenerator.new()
var line := 0.0 ## how high the water stands on it: below that it is dark and green


static func make(kind: String, size: Vector3, seed_ := 1) -> Node3D:
	var key := "%s|%s|%d" % [kind, size, seed_]
	if not _kept.has(key):
		var m := SliceSeaThings.new()
		m.rng.seed = hash(key)
		m.line = size.y * 0.14
		m.st.begin(Mesh.PRIMITIVE_TRIANGLES)
		m.call("_" + kind, size)
		_kept[key] = m.st.commit()
	var n := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.mesh = _kept[key]
	mi.material_override = _shine() if kind == "shell" else wood()
	mi.set_meta("dressed", true)
	n.add_child(mi)
	return n


static func wood() -> StandardMaterial3D:
	if _wood == null:
		_wood = StandardMaterial3D.new()
		_wood.vertex_color_use_as_albedo = true
		_wood.albedo_color = Color(2.6, 2.5, 2.4)
		_wood.albedo_texture = load("res://slice/assets/env/dark_wooden_planks/dark_wooden_planks_diff_1k.jpg")
		_wood.normal_enabled = true
		_wood.normal_texture = load("res://slice/assets/env/dark_wooden_planks/dark_wooden_planks_nor_gl_1k.jpg")
		_wood.uv1_triplanar = true
		_wood.uv1_scale = Vector3(0.45, 0.45, 0.45)
		_wood.roughness = 0.72
		_wood.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _wood


static func _shine() -> StandardMaterial3D:
	if _pearl == null:
		_pearl = StandardMaterial3D.new()
		_pearl.vertex_color_use_as_albedo = true
		_pearl.roughness = 0.32
		_pearl.rim_enabled = true
		_pearl.rim = 0.35
		_pearl.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _pearl


# ------------------------------------------------------------------ strokes
func tri(a: Vector3, b: Vector3, c: Vector3, col: Color, out: Vector3) -> void:
	var n := (c - a).cross(b - a).normalized()
	if n.dot(out) < 0.0:
		n = -n
		var q := b
		b = c
		c = q
	for p: Vector3 in [a, b, c]:
		var wet := 1.0 - smoothstep(line - 0.1, line + 0.35, p.y)
		st.set_color(col.lerp(col * Color(0.42, 0.55, 0.40), wet))
		st.set_normal(n)
		st.add_vertex(p)


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, out: Vector3) -> void:
	tri(a, b, c, col, out)
	tri(a, c, d, col, out)


func pole(a: Vector3, b: Vector3, ra: float, rb: float, col: Color, sides := 9, ends := true) -> void:
	var f := (b - a).normalized()
	var u := f.cross(Vector3.UP if absf(f.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := f.cross(u)
	for i in sides:
		var p := u * cos(TAU * i / sides) + v * sin(TAU * i / sides)
		var q := u * cos(TAU * (i + 1) / sides) + v * sin(TAU * (i + 1) / sides)
		quad(a + p * ra, a + q * ra, b + q * rb, b + p * rb, col * (0.93 + 0.14 * float(i % 2)), p + q)
		if ends:
			tri(a, a + p * ra, a + q * ra, col.lightened(0.16), -f)
			tri(b, b + p * rb, b + q * rb, col.lightened(0.16), f)


## A board from a to b, so wide along side, so thick along up; its ends broken unevenly.
func board(a: Vector3, b: Vector3, side: Vector3, up: Vector3, wide: float, thick: float, col: Color, torn := 0.0) -> void:
	var f := (b - a).normalized()
	var s := side.normalized() * wide * 0.5
	var t := up.normalized() * thick * 0.5
	var a0 := a - s + f * rng.randf_range(-torn, torn)
	var a1 := a + s + f * rng.randf_range(-torn, torn)
	var b0 := b - s + f * rng.randf_range(-torn, torn)
	var b1 := b + s + f * rng.randf_range(-torn, torn)
	quad(a0 + t, a1 + t, b1 + t, b0 + t, col, t)
	quad(a0 - t, a1 - t, b1 - t, b0 - t, col * 0.7, -t)
	quad(a0 - t, a0 + t, b0 + t, b0 - t, col * 0.85, -s)
	quad(a1 - t, a1 + t, b1 + t, b1 - t, col * 0.85, s)
	quad(a0 - t, a0 + t, a1 + t, a1 - t, col.lightened(0.14), -f)
	quad(b0 - t, b0 + t, b1 + t, b1 - t, col.lightened(0.14), f)


## Rope wound round something that lies along f.
func lash(at: Vector3, f: Vector3, r: float, times := 3) -> void:
	var u := f.cross(Vector3.UP if absf(f.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := f.cross(u)
	for k in times:
		var c := at + f * (k - (times - 1) * 0.5) * 0.055
		for i in 10:
			var p := c + (u * cos(TAU * i / 10.0) + v * sin(TAU * i / 10.0)) * r
			var q := c + (u * cos(TAU * (i + 1) / 10.0) + v * sin(TAU * (i + 1) / 10.0)) * r
			pole(p, q, 0.026, 0.026, ROPE * (0.85 + 0.15 * (k % 2)), 5, false)


# ------------------------------------------------------------------ the bodies
func _raft(size: Vector3) -> void: # trunks side by side, two beams across them, all of it bound with rope
	var r := 0.21
	var many := maxi(4, roundi(size.x / 0.43))
	var gap := size.x / many
	var top := size.y * 0.5
	var beams := [-size.z * 0.33, size.z * 0.02, size.z * 0.34]
	for i in many:
		var x := (i + 0.5) * gap - size.x * 0.5
		var rr := gap * 0.5 * rng.randf_range(0.94, 1.06)
		var long := size.z * 0.5
		var c := Color(0.62, 0.50, 0.36).lerp(Color(0.44, 0.35, 0.26), rng.randf())
		var y := top - rr - 0.02
		var a := Vector3(x + rng.randf_range(-0.03, 0.03), y, -long * rng.randf_range(0.90, 1.05))
		var b := Vector3(x + rng.randf_range(-0.03, 0.03), y, long * rng.randf_range(0.90, 1.05))
		pole(a, b, rr, rr * rng.randf_range(0.86, 0.98), c, 10)
		for z: float in beams:
			lash(Vector3(x, y, z), Vector3.BACK, rr + 0.03, 2)
	for z: float in beams:
		pole(Vector3(-size.x * 0.52, top - r * 2.2 - 0.09, z), Vector3(size.x * 0.52, top - r * 2.2 - 0.09, z), 0.10, 0.09, Color(0.42, 0.33, 0.24))
	pole(Vector3(-size.x * 0.40, top - 0.1, -size.z * 0.30), Vector3(-size.x * 0.40, top + 0.55, -size.z * 0.30), 0.055, 0.05, Color(0.5, 0.4, 0.28)) # a post to make it fast
	lash(Vector3(-size.x * 0.40, top + 0.36, -size.z * 0.30), Vector3.UP, 0.075, 4)


func _wreck(size: Vector3) -> void: # the fore part of a ship: stem, ribs, planks with holes, a piece of deck
	var h := size.y
	var long := size.z * 0.5
	var top := h * 0.5
	var old := Color(0.47, 0.42, 0.35)
	var wide := func(t: float) -> float: return size.x * 0.5 * (1.0 if t < 0.35 else sqrt(maxf(1.0 - pow((t - 0.35) / 0.68, 2.0), 0.0))) # t: 0 where it broke, 1 at the stem
	var at := func(t: float, k: float, s: float) -> Vector3: # k: 0 keel, 1 rim
		var w: float = wide.call(t)
		var rise := 0.55 * t * t
		return Vector3(s * (w * pow(sin(k * PI * 0.5), 0.72) + 0.05), -top + (h + 0.42 + rise * 0.7) * (1.0 - cos(k * PI * 0.5) * 0.98) + rise * 0.35 * (1.0 - k), lerpf(-long, long * 0.94, t))
	for i in 9: # ribs; the last ones where it broke stand bare
		var t := i / 8.0 * 0.92 - 0.02
		for s: float in [-1.0, 1.0]:
			var till := 6 if i > 1 else 4 + rng.randi() % 3
			for k in till:
				pole(at.call(t, k / 6.0, s * 0.96), at.call(t, (k + 1) / 6.0, s * 0.96), 0.075, 0.07, old * 0.72, 6, k == till - 1)
	for s: float in [-1.0, 1.0]:
		for k in 7: # strakes, each in three or four pieces, a few of them gone
			var from := rng.randf_range(0.02, 0.24)
			while from < 0.98:
				var to := minf(from + rng.randf_range(0.22, 0.42), 1.0)
				if not (rng.randf() < 0.17 and k > 1 and k < 6):
					var c := old.lerp(Color(0.60, 0.55, 0.47), rng.randf()) * rng.randf_range(0.85, 1.05)
					for j in 4:
						var a: float = lerpf(from, to, j / 4.0)
						var b: float = lerpf(from, to, (j + 1) / 4.0)
						var p0: Vector3 = at.call(a, (k + 0.04) / 7.0, s)
						var p1: Vector3 = at.call(a, (k + 0.97) / 7.0, s)
						var q0: Vector3 = at.call(b, (k + 0.04) / 7.0, s)
						var q1: Vector3 = at.call(b, (k + 0.97) / 7.0, s)
						var out := Vector3(s, -0.3, 0.0) * 0.045
						quad(p0 + out, p1 + out, q1 + out, q0 + out, c, Vector3(s, 0, 0))
						quad(p0, p1, q1, q0, c * 0.6, Vector3(-s, 0.2, 0))
						quad(p1, p1 + out, q1 + out, q1, c * 0.8, Vector3.UP)
				from = to + 0.012
	for i in 6: # the stem rises in front
		pole(Vector3(0, lerpf(-top + 0.1, top + 1.05, i / 6.0), long * (0.90 + 0.13 * pow(i / 6.0, 1.6))), Vector3(0, lerpf(-top + 0.1, top + 1.05, (i + 1) / 6.0), long * (0.90 + 0.13 * pow((i + 1) / 6.0, 1.6))), 0.12, 0.12 - 0.008 * i, old * 0.66, 7, i == 5)
	pole(Vector3(0, -top + 0.02, -long * 1.03), Vector3(0, -top + 0.1, long * 0.9), 0.11, 0.11, old * 0.6, 7)
	for i in 9: # deck beams and boards; two boards are missing
		var x := (i - 4) * size.x / 9.4
		if i == 6:
			continue
		var end := -0.96
		var stop := 0.90
		while stop > 0.1 and (wide.call((stop + 1.0) * 0.5) as float) < absf(x) + 0.14:
			stop -= 0.03
		board(Vector3(x, top - 0.035, long * (end + (0.35 if i == 2 else 0.0))), Vector3(x, top - 0.035, long * stop), Vector3.RIGHT, Vector3.UP, size.x / 9.4 - 0.025, 0.06, Color(0.58, 0.52, 0.44) * rng.randf_range(0.82, 1.06), 0.13)
	for z: float in [-0.72, -0.2, 0.34]:
		pole(Vector3(-size.x * 0.46, top - 0.14, long * z), Vector3(size.x * 0.46, top - 0.14, long * z), 0.075, 0.075, old * 0.7, 6)
	var foot := Vector3(0.12, top - 0.05, long * 0.12) # the stump of the mast, splintered
	pole(foot, foot + Vector3(0.05, 0.95, -0.07), 0.15, 0.135, old * 0.9, 8)
	for i in 6:
		var a := i * TAU / 6.0
		var o := foot + Vector3(0.05, 0.93, -0.07) + Vector3(cos(a), 0, sin(a)) * 0.08
		pole(o, o + Vector3(cos(a) * 0.03, rng.randf_range(0.12, 0.42), sin(a) * 0.03), 0.055, 0.006, Color(0.66, 0.57, 0.44), 4)
	lash(foot + Vector3(0.02, 0.4, -0.03), Vector3.UP, 0.165, 4)


func _shell(size: Vector3) -> void: # half of a giant clam, lying on its back like a boat; inside it is mother of pearl
	const N := 100
	const K := 9
	var folds := 5.0
	var at := func(i: int, k: float, lift: float) -> Vector3:
		var a := TAU * i / N
		var fan := cos(a) # +1 the open lip, -1 the hinge
		var wave := cos(a * folds * 2.0) * smoothstep(-0.55, 0.25, fan)
		var r := k * (1.0 + 0.09 * wave * k * k) * lerpf(0.80, 1.0, smoothstep(-1.0, 0.1, fan))
		var y := -size.y * 0.5 + (size.y * 0.86 if lift > 0.0 else 0.0) + (size.y * 0.26 + 0.46) * pow(k, 5.0) * lerpf(0.72, 1.0, smoothstep(-1.0, 0.4, fan)) + 0.13 * wave * pow(k, 3.0) + (0.14 * size.y * smoothstep(0.0, 0.6, k) if lift > 0.0 else size.y * 0.74 * pow(k, 2.4) - 0.10 * k)
		return Vector3(sin(a) * r * size.x * 0.56, y, cos(a) * r * size.z * 0.56)
	for lift: float in [0.0, 1.0]:
		for i in N:
			for k in K:
				var k0 := float(k) / K
				var k1 := float(k + 1) / K
				var a := (i + 0.5) * TAU / N
				var rib := cos(a * folds * 2.0)
				var c: Color
				if lift > 0.0:
					c = Color(0.44, 0.37, 0.33).lerp([Color(0.42, 0.33, 0.48), Color(0.33, 0.48, 0.47), Color(0.60, 0.40, 0.36)][(i / 10 + k) % 3], 0.22 + 0.25 * k1)
				else:
					c = Color(0.50, 0.40, 0.29).lerp(Color(0.33, 0.20, 0.14), 0.5 + 0.5 * sin(k1 * 26.0)) * (0.88 + 0.16 * rib)
				var out := Vector3(sin(a) * (-0.5 if lift > 0.0 else 1.0), 1.0 if lift > 0.0 else -0.8, cos(a) * (-0.5 if lift > 0.0 else 1.0))
				quad(at.call(i, k0, lift), at.call(i + 1, k0, lift), at.call(i + 1, k1, lift), at.call(i, k1, lift), c, out)
	for i in N: # the lip
		var a := (i + 0.5) * TAU / N
		quad(at.call(i, 1.0, 0.0), at.call(i + 1, 1.0, 0.0), at.call(i + 1, 1.0, 1.0), at.call(i, 1.0, 1.0), Color(0.62, 0.52, 0.42), Vector3(sin(a), 0.4, cos(a)))
	pole(Vector3(-size.x * 0.22, size.y * 0.42, -size.z * 0.45), Vector3(size.x * 0.22, size.y * 0.42, -size.z * 0.45), 0.15, 0.15, Color(0.62, 0.46, 0.36), 8)
