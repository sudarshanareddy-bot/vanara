class_name PolyArms
extends RefCounted
## Weapons in flat planes, after those of Indian temples and dance: the melon-headed gada,
## the broad khadga, trident, vel, axe, iron-bound club, bow, skull staff and round shield.
## Shaft along Y with the fist at 0, edge along +X, like everything SliceRakshasa.hold takes.

const GOLD := Color(0.87, 0.56, 0.12)
const GOLD2 := Color(0.66, 0.36, 0.07)
const STEEL := Color(0.60, 0.62, 0.66)
const DARK := Color(0.20, 0.19, 0.21)
const WOOD := Color(0.33, 0.15, 0.08)
const RED := Color(0.62, 0.05, 0.08)
const BONE := Color(0.84, 0.77, 0.62)

static var _kept := {}

var _p := [PackedVector3Array(), PackedVector3Array()] ## plain, metal
var _n := [PackedVector3Array(), PackedVector3Array()]
var _c := [PackedColorArray(), PackedColorArray()]
var _k := 0


const FILES := "res://slice/characters/weapons/" ## <name>.glb takes the place of the weapon built here (docs/CHARACTERS.md)


## Rama and Lakshmana have a bow and arrows of their own, if there is a file for them.
static func royal(who: String) -> bool:
	return who.trim_suffix("_empty").trim_suffix("_bare") in ["rama", "rama_king", "lakshmana", "prince"]


static func make(what: String) -> MeshInstance3D:
	if not _kept.has(what):
		var made := _made_of(what)
		if made:
			_kept[what] = made
	if not _kept.has(what):
		var b := PolyArms.new()
		b.call("_" + what)
		if what in ["bow", "kodanda", "unstrung"]: # drawn in the plane of the paper; in the hand it bends towards him
			b._turned(Basis(Vector3.UP, -PI / 2))
		_kept[what] = b._mesh()
	var o := MeshInstance3D.new()
	o.name = what
	o.mesh = _kept[what]
	o.set_meta("dressed", true)
	return o


## His file for this weapon, laid as the game holds it. The princes' bows are the same bow.
static func _made_of(what: String) -> ArrayMesh:
	var bow := what in ["bow", "kodanda", "unstrung", "bow_royal"]
	var file := FILES + ("bow" if bow and not ResourceLoader.exists(FILES + what + ".glb") else what) + ".glb"
	if not ResourceLoader.exists(file):
		return null
	if what in ["arrow", "arrow_royal"]: # in the file it stands on its feathers, in a fist its point looks down
		return _from_file(file, Transform3D(Basis(Vector3.BACK, PI), Vector3(0, 0.26, 0)))
	if not bow:
		return _from_file(file)
	var out := _from_file(file, Transform3D(Basis(Vector3.UP, -PI / 2))) # in the file its ends look to -X, in the hand towards him
	if what == "kodanda" and out:
		var tip := bow_tip()
		var b := PolyArms.new()
		b._rod([tip * Vector3(1, -1, 1), tip], [0.0028, 0.0028], Color(0.92, 0.88, 0.76), false, 4)
		var string := b._mesh()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, string.surface_get_arrays(0))
		out.surface_set_material(out.get_surface_count() - 1, string.surface_get_material(0))
	return out


## Where the string is tied, above the grip (below it the same).
static func bow_tip() -> Vector3:
	return Vector3(0, 0.773, -0.175) if ResourceLoader.exists(FILES + "bow.glb") else Vector3(0, 0.70, -0.208)


## The arrow that flies: feathers at 0, its point along +Y. Null if there is no file.
static func flying_arrow(file := "arrow") -> ArrayMesh:
	var key := "flying_" + file
	if not _kept.has(key):
		_kept[key] = _from_file(FILES + file + ".glb") if ResourceLoader.exists(FILES + file + ".glb") else null
	return _kept[key]


## An artist's weapon as one mesh, every part where the file has it. Null if the file is empty.
static func _from_file(file: String, laid := Transform3D()) -> ArrayMesh:
	var scene := (load(file) as PackedScene).instantiate()
	var out := ArrayMesh.new()
	for m: MeshInstance3D in SliceActor._all(scene, "MeshInstance3D"):
		if m.name.begins_with("mark_"): # the signs of the gods on Angada's mace: PolyAngada.gada() has them
			continue
		for i in (m.mesh.get_surface_count() if m.mesh else 0):
			var st := SurfaceTool.new()
			st.append_from(m.mesh, i, laid * SliceCharacters._in_scene(m, scene))
			st.commit(out)
			out.surface_set_material(out.get_surface_count() - 1, m.get_active_material(i))
	scene.free()
	return out if out.get_surface_count() > 0 else null


func _turned(t: Basis) -> void:
	for i in 2:
		for q in _p[i].size():
			_p[i][q] = t * (_p[i][q] as Vector3)
			_n[i][q] = t * (_n[i][q] as Vector3)


func _mesh() -> ArrayMesh:
	var m := ArrayMesh.new()
	for i in 2:
		if _p[i].is_empty():
			continue
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = _p[i]
		a[Mesh.ARRAY_NORMAL] = _n[i]
		a[Mesh.ARRAY_COLOR] = _c[i]
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.roughness = 0.34 if i else 0.8
		mat.metallic = 0.45 if i else 0.0
		m.surface_set_material(m.get_surface_count() - 1, mat)
	return m


## One flat face; `out` is a point inside the body, away from which it looks.
func _face(a: Vector3, b: Vector3, c: Vector3, inside: Vector3, col: Color, metal: bool) -> void:
	var n := (c - a).cross(b - a)
	if n.length() < 1e-9:
		return
	n = n.normalized()
	var pts := [a, b, c]
	if n.dot((a + b + c) / 3.0 - inside) < 0.0:
		n = -n
		pts = [a, c, b]
	_k += 1
	var s := 0.97 + (fposmod(_k * 0.618, 1.0) - 0.5) * 0.10
	var i := int(metal)
	for q in pts:
		_p[i].append(q)
		_n[i].append(n)
		_c[i].append(Color(col.r * s, col.g * s, col.b * s))


## Turned on a lathe: outline [[radius, height], ...]; `lobes` swells every other corner; `flat` squeezes it.
func _turn(outline: Array, col: Color, metal := true, sides := 8, lobes := 0.0, flat := 1.0, at := Vector3.ZERO, tilt := Basis()) -> void:
	var ring := func(o: Array, j: int) -> Vector3:
		var a := TAU * j / sides
		var r: float = o[0] * (1.0 + (lobes if j % 2 else 0.0))
		return at + tilt * Vector3(cos(a) * r, o[1], sin(a) * r * flat)
	for i in outline.size() - 1:
		var mid := at + tilt * Vector3(0, (outline[i][1] + outline[i + 1][1]) * 0.5, 0)
		if outline[i][0] > outline[i + 1][0] + 0.02 and absf(outline[i][1] - outline[i + 1][1]) < 0.004:
			mid.y -= 0.05
		for j in sides:
			var a: Vector3 = ring.call(outline[i], j)
			var b: Vector3 = ring.call(outline[i], (j + 1) % sides)
			var c: Vector3 = ring.call(outline[i + 1], (j + 1) % sides)
			var d: Vector3 = ring.call(outline[i + 1], j)
			_face(a, b, c, mid, col, metal)
			_face(a, c, d, mid, col, metal)


## A blade: stations [height, back x, edge x, half thickness]; the ridge runs a third in from the back.
func _blade(st: Array, col: Color, edge := Color(0.80, 0.82, 0.85)) -> void:
	for i in st.size() - 1:
		var p := []
		for q in [st[i], st[i + 1]]:
			var ridge := lerpf(q[1], q[2], 0.34)
			var bevel := lerpf(q[1], q[2], 0.78)
			p.append([Vector3(q[1], q[0], 0), Vector3(ridge, q[0], q[3]), Vector3(bevel, q[0], q[3] * 0.55), Vector3(q[2], q[0], 0), Vector3(bevel, q[0], -q[3] * 0.55), Vector3(ridge, q[0], -q[3])])
		var mid := (p[0][0] + p[0][3] + p[1][0] + p[1][3] as Vector3) * 0.25
		for j in 6:
			var c := edge if j in [2, 3] else col
			_face(p[0][j], p[0][(j + 1) % 6], p[1][(j + 1) % 6], mid, c, true)
			_face(p[0][j], p[1][(j + 1) % 6], p[1][j], mid, c, true)


func _spike(at: Vector3, to: Vector3, wide: float, col: Color, metal := true, sides := 4) -> void:
	var d := (to - at).normalized()
	var u := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	var w := d.cross(u)
	for j in sides:
		var a := TAU * j / sides
		var b := TAU * (j + 1) / sides
		_face(at + (u * cos(a) + w * sin(a)) * wide, at + (u * cos(b) + w * sin(b)) * wide, to, at, col, metal)


## A bent rod: points, thickness at each.
func _rod(path: Array, thick: Array, col: Color, metal := false, sides := 6) -> void:
	for i in path.size() - 1:
		var r := []
		for q in [i, i + 1]:
			var d: Vector3 = (path[mini(q + 1, path.size() - 1)] - path[maxi(q - 1, 0)]).normalized()
			var u := d.cross(Vector3.BACK).normalized()
			var w := d.cross(u)
			var ring := []
			for j in sides:
				ring.append(path[q] + (u * cos(TAU * j / sides) + w * sin(TAU * j / sides)) * thick[q])
			r.append(ring)
		var mid: Vector3 = (path[i] + path[i + 1]) * 0.5
		for j in sides:
			_face(r[0][j], r[0][(j + 1) % sides], r[1][(j + 1) % sides], mid, col, metal)
			_face(r[0][j], r[1][(j + 1) % sides], r[1][j], mid, col, metal)


## A gold ring of small balls round a shaft.
func _beads(y: float, r: float, size: float, n: int, col := GOLD) -> void:
	for j in n:
		var a := TAU * j / n
		_turn([[0.0, -size], [size, 0.0], [0.0, size]], col, true, 4, 0.0, 1.0, Vector3(cos(a) * r, y, sin(a) * r))


## Leaves standing or hanging round a shaft, as round every pot and pillar of a temple.
func _petals(y: float, r: float, out: float, tall: float, n: int, col: Color) -> void:
	for j in n:
		var a := TAU * j / n
		var da := PI / n
		var dir := func(q: float) -> Vector3: return Vector3(cos(q), 0, sin(q))
		var l: Vector3 = dir.call(a - da) * r + Vector3(0, y, 0)
		var rr: Vector3 = dir.call(a + da) * r + Vector3(0, y, 0)
		var m: Vector3 = dir.call(a) * (r + out * 0.75) + Vector3(0, y + tall * 0.45, 0)
		var t: Vector3 = dir.call(a) * (r + out) + Vector3(0, y + tall, 0)
		var inn := Vector3(0, y + tall * 0.3, 0)
		_face(l, rr, m, inn, col, true)
		_face(l, m, t, inn, col.darkened(0.12), true)
		_face(m, rr, t, inn, col.darkened(0.12), true)


# ------------------------------------------------------------------ the weapons
func _gada() -> void:
	_turn([[0.0, -0.33], [0.020, -0.315], [0.040, -0.285], [0.046, -0.265], [0.030, -0.245], [0.024, -0.235]], GOLD, true, 10)
	_petals(-0.245, 0.024, 0.016, 0.04, 8, GOLD2)
	for i in 7: # the grip, bound in red cord between thin gold rings
		var y := -0.21 + i * 0.046
		_turn([[0.0215, y - 0.020], [0.0255, y - 0.006], [0.0255, y + 0.008], [0.0215, y + 0.022]], RED if i % 2 else RED.darkened(0.25), false, 8)
	_turn([[0.024, 0.13], [0.036, 0.140], [0.036, 0.152], [0.024, 0.162]], GOLD, true, 10)
	_beads(0.170, 0.026, 0.0085, 10)
	_turn([[0.021, 0.17], [0.021, 0.36]], GOLD2, true, 8)
	for y in [0.215, 0.262, 0.309]:
		_turn([[0.021, y - 0.007], [0.029, y], [0.021, y + 0.007]], GOLD, true, 8)
	_turn([[0.021, 0.35], [0.050, 0.372], [0.054, 0.386], [0.036, 0.400], [0.040, 0.410]], GOLD, true, 12)
	_petals(0.398, 0.040, 0.070, 0.085, 10, GOLD2) # the lotus the head rests in
	# the head: a melon of twelve ribs, girdled by a jewelled band
	_turn([[0.045, 0.405], [0.105, 0.440], [0.142, 0.490], [0.156, 0.548]], GOLD, true, 24, 0.085)
	_turn([[0.158, 0.546], [0.176, 0.556], [0.176, 0.594], [0.158, 0.604]], GOLD2, true, 24)
	_turn([[0.156, 0.602], [0.142, 0.660], [0.108, 0.712], [0.052, 0.750]], GOLD, true, 24, 0.085)
	for j in 12:
		var a := TAU * (j + 0.5) / 12
		var d := Vector3(cos(a), 0, sin(a))
		_turn([[0.0, -0.016], [0.013, 0.0], [0.0, 0.016]], RED if j % 2 else Color(0.05, 0.32, 0.26), true, 4, 0.0, 1.0, d * 0.176 + Vector3(0, 0.575, 0))
	# the pot, the lotus and the bud on top
	_petals(0.735, 0.050, 0.030, 0.034, 8, GOLD2)
	_turn([[0.040, 0.742], [0.058, 0.768], [0.050, 0.796], [0.022, 0.808], [0.034, 0.822], [0.026, 0.840], [0.012, 0.852], [0.018, 0.868], [0.0, 0.925]], GOLD, true, 10)


func _khadga() -> void:
	_turn([[0.0, -0.165], [0.026, -0.150], [0.030, -0.135], [0.016, -0.118]], GOLD, true, 8)
	_turn([[0.016, -0.12], [0.021, -0.05], [0.017, 0.0], [0.021, 0.05], [0.016, 0.088]], RED, false, 7)
	_turn([[0.018, 0.084], [0.058, 0.094], [0.060, 0.108], [0.022, 0.120]], GOLD, true, 8, 0.0, 0.55)
	_rod([Vector3(0.054, 0.10, 0), Vector3(0.082, 0.04, 0), Vector3(0.078, -0.06, 0), Vector3(0.022, -0.135, 0)], [0.008, 0.009, 0.008, 0.007], GOLD, true, 5) # the bow that guards his knuckles
	_blade([[0.115, -0.024, 0.024, 0.008], [0.30, -0.020, 0.036, 0.009], [0.48, -0.012, 0.056, 0.010], [0.64, 0.004, 0.092, 0.010], [0.74, 0.020, 0.118, 0.009], [0.80, 0.030, 0.100, 0.008], [0.93, 0.105, 0.112, 0.003]], STEEL)
	for q in [[0.46, -0.013], [0.57, -0.004], [0.68, 0.010], [0.78, 0.028]]: # teeth along the back
		_spike(Vector3(q[1] + 0.006, q[0], 0), Vector3(q[1] - 0.030, q[0] + 0.024, 0), 0.013, STEEL)


func _spear() -> void: # the vel: a leaf of steel on a long shaft
	_turn([[0.0, -0.80], [0.018, -0.74], [0.015, -0.72]], GOLD, true, 6)
	_turn([[0.0145, -0.74], [0.0145, 1.0]], WOOD, false, 6)
	for y in [-0.12, 0.12, 0.62, 0.70]:
		_turn([[0.0145, y - 0.012], [0.021, y], [0.0145, y + 0.012]], GOLD, true, 6)
	for j in 8: # a tuft of red hair under the blade
		var a := TAU * j / 8
		_spike(Vector3(cos(a) * 0.014, 0.93, sin(a) * 0.014), Vector3(cos(a) * 0.055, 0.80, sin(a) * 0.055), 0.013, RED if j % 2 else RED.darkened(0.3), false, 3)
	_turn([[0.018, 0.93], [0.032, 0.95], [0.020, 0.975], [0.026, 0.99], [0.014, 1.02]], GOLD, true, 8)
	_blade([[1.005, -0.012, 0.012, 0.008], [1.06, -0.055, 0.055, 0.011], [1.10, -0.060, 0.060, 0.011], [1.20, -0.034, 0.034, 0.009], [1.34, -0.001, 0.001, 0.002]], STEEL)


func _trident() -> void:
	_turn([[0.0, -0.85], [0.022, -0.78], [0.018, -0.75]], GOLD, true, 6)
	_turn([[0.018, -0.78], [0.018, 0.98]], DARK, false, 6)
	for y in [-0.14, 0.14, 0.60, 0.70]:
		_turn([[0.018, y - 0.014], [0.027, y], [0.018, y + 0.014]], GOLD, true, 6)
	_turn([[0.020, 0.94], [0.046, 0.97], [0.046, 0.985], [0.024, 1.01]], GOLD, true, 8)
	_blade([[1.0, -0.016, 0.016, 0.010], [1.12, -0.020, 0.020, 0.010], [1.22, -0.036, 0.036, 0.011], [1.44, -0.001, 0.001, 0.002]], STEEL)
	for s in [-1.0, 1.0]:
		_rod([Vector3(0, 1.01, 0), Vector3(s * 0.09, 1.02, 0), Vector3(s * 0.135, 1.09, 0), Vector3(s * 0.125, 1.20, 0), Vector3(s * 0.155, 1.36, 0)], [0.016, 0.018, 0.018, 0.014, 0.001], STEEL, true, 4)


func _parashu() -> void:
	_turn([[0.0, -0.62], [0.030, -0.58], [0.020, -0.54]], GOLD, true, 8)
	_turn([[0.018, -0.56], [0.021, 0.0], [0.018, 0.80]], WOOD, false, 7)
	for y in [-0.30, 0.30, 0.44]:
		_turn([[0.019, y - 0.014], [0.028, y], [0.019, y + 0.014]], GOLD, true, 7)
	_turn([[0.030, 0.52], [0.040, 0.54], [0.040, 0.76], [0.030, 0.78], [0.020, 0.80], [0.028, 0.83], [0.0, 0.92]], GOLD, true, 8)
	# the blade: a half moon
	for half in [1.0, -1.0]:
		_blade([[0.65, 0.02, 0.300, 0.018], [0.65 + half * 0.08, 0.03, 0.290, 0.014], [0.65 + half * 0.16, 0.12, 0.255, 0.010], [0.65 + half * 0.25, 0.185, 0.190, 0.002]], STEEL)
	_spike(Vector3(-0.03, 0.65, 0), Vector3(-0.17, 0.67, 0), 0.030, STEEL)


## A knotted maul, thick at the end.
func _cudgel() -> void:
	_rod([Vector3(0, -0.24, 0), Vector3(0.01, 0.05, 0), Vector3(-0.012, 0.36, 0), Vector3(0.012, 0.66, 0), Vector3(0, 0.92, 0)], [0.026, 0.026, 0.045, 0.082, 0.070], Color(0.33, 0.22, 0.14), false, 7)
	_turn([[0.027, -0.16], [0.032, -0.12], [0.032, 0.10], [0.028, 0.14]], Color(0.20, 0.13, 0.09), false, 7)
	for y in [0.56, 0.76]:
		_turn([[0.074, y - 0.03], [0.088, y - 0.02], [0.088, y + 0.02], [0.080, y + 0.03]], DARK, true, 7)
	_spike(Vector3(0.05, 0.44, 0.01), Vector3(0.10, 0.49, 0.02), 0.022, Color(0.30, 0.20, 0.13))


## Planks behind a hide, an iron rim.
func _targe() -> void:
	var t := Basis(Vector3.BACK, -PI / 2)
	_turn([[0.30, 0.0], [0.31, 0.02], [0.275, 0.04]], DARK, true, 12, 0.0, 1.0, Vector3(0.02, 0, 0), t)
	_turn([[0.275, 0.038], [0.18, 0.060], [0.09, 0.072]], Color(0.36, 0.25, 0.17), false, 12, 0.0, 1.0, Vector3(0.02, 0, 0), t)
	_turn([[0.09, 0.070], [0.08, 0.10], [0.0, 0.12]], DARK, true, 12, 0.0, 1.0, Vector3(0.02, 0, 0), t)
	_turn([[0.30, 0.0], [0.0, -0.01]], WOOD, false, 12, 0.0, 1.0, Vector3(0.02, 0, 0), t)


## What the hunters and outlaws carry (slice/outlaws.gd): iron, ash wood and cord, no gold.
func _axe() -> void:
	_rod([Vector3(0, -0.20, 0), Vector3(0.012, 0.05, 0), Vector3(0, 0.34, 0), Vector3(-0.006, 0.62, 0)], [0.021, 0.017, 0.018, 0.020], Color(0.40, 0.27, 0.16), false, 6)
	_turn([[0.021, -0.02], [0.024, 0.0], [0.022, 0.07]], Color(0.20, 0.13, 0.09), false, 6)
	_turn([[0.022, 0.46], [0.034, 0.47], [0.034, 0.60], [0.022, 0.61]], DARK, true, 6)
	_blade([[0.445, 0.055, 0.150, 0.004], [0.475, 0.02, 0.175, 0.014], [0.55, 0.01, 0.165, 0.018], [0.60, 0.02, 0.150, 0.014], [0.625, 0.06, 0.130, 0.004]], Color(0.40, 0.41, 0.43))
	_spike(Vector3(-0.02, 0.535, 0), Vector3(-0.085, 0.53, 0), 0.030, DARK)


func _broadaxe() -> void:
	_rod([Vector3(0, -0.52, 0), Vector3(0.014, -0.1, 0), Vector3(0, 0.42, 0), Vector3(-0.006, 0.86, 0)], [0.023, 0.019, 0.020, 0.022], Color(0.36, 0.24, 0.15), false, 6)
	for y in [-0.05, 0.30]:
		_turn([[0.021, y - 0.06], [0.027, y], [0.021, y + 0.06]], Color(0.20, 0.13, 0.09), false, 6)
	_turn([[0.024, 0.62], [0.040, 0.63], [0.040, 0.82], [0.024, 0.83]], DARK, true, 6)
	_blade([[0.545, 0.135, 0.245, 0.004], [0.62, 0.04, 0.285, 0.016], [0.72, 0.012, 0.290, 0.020], [0.80, 0.03, 0.270, 0.016], [0.88, 0.12, 0.225, 0.004]], Color(0.40, 0.41, 0.43))
	_spike(Vector3(-0.03, 0.72, 0), Vector3(-0.13, 0.73, 0), 0.026, DARK)


func _stakes() -> void: # a beam on crossed poles, sharpened: hunters close a way with it (boss/stakes.gd)
	var bark := Color(0.30, 0.21, 0.14)
	var raw := Color(0.62, 0.48, 0.32)
	_rod([Vector3(-1.72, 0.74, 0), Vector3(-0.4, 0.78, 0.02), Vector3(0.7, 0.75, -0.02), Vector3(1.72, 0.77, 0)], [0.10, 0.115, 0.11, 0.095], bark, false, 7)
	for i in 6:
		var x := -1.4 + i * 0.56
		var s := 1.0 if i % 2 else -1.0
		var up := 0.10 * sin(i * 2.3)
		var foot := Vector3(x, -0.25, -0.72 * s)
		var neck := Vector3(x + up, 1.36 + up, 0.60 * s)
		_rod([foot, neck], [0.068, 0.058], bark, false, 6)
		_spike(neck, neck + (neck - foot).normalized() * 0.34, 0.058, raw, false, 6)
		_rod([Vector3(x - 0.09, 0.75, 0), Vector3(x + 0.09, 0.78, 0)], [0.135, 0.135], Color(0.50, 0.41, 0.27), false, 7)


func _pike() -> void: # a boar spear with its cross bar
	_rod([Vector3(0, -0.80, 0), Vector3(0.01, -0.1, 0), Vector3(0, 0.6, 0), Vector3(0, 1.02, 0)], [0.016, 0.0165, 0.016, 0.015], Color(0.42, 0.29, 0.17), false, 6)
	_turn([[0.017, -0.10], [0.022, -0.06], [0.022, 0.14], [0.017, 0.18]], Color(0.22, 0.14, 0.09), false, 6)
	_turn([[0.017, 0.92], [0.024, 0.93], [0.020, 1.05]], DARK, true, 6)
	_rod([Vector3(-0.075, 0.965, 0), Vector3(0.075, 0.965, 0)], [0.009, 0.009], DARK, true, 5)
	_blade([[1.03, -0.012, 0.012, 0.008], [1.09, -0.042, 0.042, 0.010], [1.30, -0.001, 0.001, 0.002]], Color(0.42, 0.43, 0.45))


func _knife() -> void: # a long skinning knife
	_turn([[0.0, -0.075], [0.020, -0.07], [0.016, 0.0], [0.020, 0.07]], Color(0.22, 0.14, 0.09), false, 6)
	_turn([[0.020, 0.07], [0.026, 0.08], [0.018, 0.095]], DARK, true, 6)
	_blade([[0.09, -0.014, 0.022, 0.006], [0.28, -0.016, 0.030, 0.006], [0.40, -0.010, 0.026, 0.005], [0.50, -0.012, -0.010, 0.001]], Color(0.44, 0.45, 0.47))


func _club() -> void: # as long as a man and studded with iron
	_turn([[0.0, -0.36], [0.040, -0.34], [0.042, -0.31], [0.024, -0.29]], STEEL, true, 8)
	_turn([[0.026, -0.30], [0.026, 0.16], [0.050, 0.30]], WOOD.darkened(0.2), false, 8)
	for i in 8:
		var bark := DARK if i % 2 else Color(0.34, 0.22, 0.17)
		var a := TAU * i / 8
		var b := TAU * (i + 1) / 8
		var st := [[0.050, 0.28], [0.098, 0.52], [0.128, 0.95], [0.112, 1.16]]
		for q in 3:
			var f := func(s: Array, w: float) -> Vector3: return Vector3(cos(w) * s[0], s[1], sin(w) * s[0])
			_face(f.call(st[q], a), f.call(st[q], b), f.call(st[q + 1], b), Vector3(0, st[q][1], 0), bark, false)
			_face(f.call(st[q], a), f.call(st[q + 1], b), f.call(st[q + 1], a), Vector3(0, st[q][1], 0), bark, false)
	_turn([[0.114, 1.12], [0.126, 1.13], [0.126, 1.17], [0.0, 1.19]], STEEL, true, 8)
	for r in 4:
		for j in 4:
			var a := TAU * (j + 0.5 * (r % 2)) / 4 + 0.39
			var d := Vector3(cos(a), 0, sin(a))
			var y := 0.52 + r * 0.17
			var w := lerpf(0.094, 0.122, minf(1.0, (y - 0.52) / 0.43))
			_spike(d * (w - 0.012) + Vector3(0, y, 0), d * (w + 0.062) + Vector3(0, y + 0.02, 0), 0.024, STEEL)
	for j in 6:
		var a := TAU * j / 6
		_spike(Vector3(cos(a) * 0.075, 1.16, sin(a) * 0.075), Vector3(cos(a) * 0.11, 1.27, sin(a) * 0.11), 0.026, STEEL)
	_spike(Vector3(0, 1.17, 0), Vector3(0, 1.31, 0), 0.034, STEEL)


func _bow() -> void:
	var pts := []
	var w := []
	for i in 17:
		var t := i / 8.0 - 1.0
		pts.append(Vector3(-0.30 * t * t + 0.62 * maxf(0.0, absf(t) - 0.84), t * 0.80, 0))
		w.append(0.008 + 0.014 * (1.0 - absf(t)))
	_rod(pts, w, Color(0.42, 0.10, 0.06), false, 6)
	for i in [1, 4, 6, 10, 12, 15]:
		_turn([[0.012, -0.018], [w[i] + 0.008, 0.0], [0.012, 0.018]], GOLD, true, 6, 0.0, 1.0, pts[i])
	_turn([[0.024, -0.07], [0.030, 0.0], [0.024, 0.07]], RED, false, 6, 0.0, 1.0, pts[8])


func _staff() -> void: # a sorcerer's khatvanga: a skull under a crescent
	_turn([[0.0, -0.90], [0.020, -0.84], [0.016, -0.80]], GOLD, true, 6)
	_turn([[0.017, -0.84], [0.017, 0.72]], DARK, false, 6)
	for y in [-0.16, 0.16, 0.50]:
		_turn([[0.017, y - 0.016], [0.030, y], [0.017, y + 0.016]], GOLD, true, 6)
	_turn([[0.026, 0.70], [0.044, 0.73], [0.030, 0.76]], GOLD, true, 8)
	_turn([[0.030, 0.755], [0.044, 0.785], [0.040, 0.81], [0.066, 0.845], [0.070, 0.89], [0.050, 0.93], [0.0, 0.945]], BONE, false, 8)
	for s in [-1.0, 1.0]:
		_spike(Vector3(0.048, 0.86, s * 0.026), Vector3(0.070, 0.862, s * 0.030), 0.017, Color(0.05, 0.02, 0.03), false, 5)
		_rod([Vector3(0, 0.94, 0), Vector3(0, 0.97, s * 0.075), Vector3(0, 1.05, s * 0.115), Vector3(0, 1.15, s * 0.085)], [0.016, 0.018, 0.014, 0.001], GOLD, true, 4)
		_spike(Vector3(0, 0.70, s * 0.02), Vector3(0, 0.44, s * 0.075), 0.028, RED, false, 4)
	_spike(Vector3(0, 0.95, 0), Vector3(0, 1.12, 0), 0.020, Color(0.55, 0.12, 0.75), true, 5)


func _shield() -> void:
	var t := Basis(Vector3.BACK, -PI / 2) # its boss looks along +X
	_turn([[0.30, 0.0], [0.31, 0.02], [0.27, 0.045]], GOLD, true, 14, 0.0, 1.0, Vector3(0.02, 0, 0), t)
	_turn([[0.27, 0.045], [0.18, 0.075], [0.10, 0.09]], RED, false, 14, 0.0, 1.0, Vector3(0.02, 0, 0), t)
	_turn([[0.10, 0.088], [0.09, 0.12], [0.03, 0.14], [0.0, 0.20]], GOLD, true, 14, 0.0, 1.0, Vector3(0.02, 0, 0), t)
	_turn([[0.30, 0.0], [0.0, -0.01]], WOOD, false, 14, 0.0, 1.0, Vector3(0.02, 0, 0), t)


## The prince's gada: a head of dark steel in eight ribs under a cage of gold leaves, a ruby in each window.
func _mace() -> void:
	_turn([[0.0, -0.33], [0.024, -0.31], [0.042, -0.28], [0.030, -0.245], [0.024, -0.235]], GOLD, true, 8)
	for i in 8:
		var y := -0.21 + i * 0.046
		_turn([[0.0215, y - 0.022], [0.0265, y - 0.004], [0.0215, y + 0.022]], RED if i % 2 else DARK, false, 8)
	_turn([[0.024, 0.13], [0.040, 0.144], [0.024, 0.160]], GOLD, true, 10)
	_turn([[0.022, 0.155], [0.020, 0.37]], STEEL.darkened(0.45), true, 8)
	for y in [0.20, 0.26, 0.32]:
		_turn([[0.021, y - 0.012], [0.031, y], [0.021, y + 0.012]], GOLD, true, 8)
	_turn([[0.021, 0.355], [0.060, 0.378], [0.040, 0.402]], GOLD, true, 12)
	_petals(0.392, 0.040, 0.080, 0.095, 8, GOLD)
	_turn([[0.050, 0.405], [0.112, 0.445], [0.140, 0.515], [0.140, 0.590], [0.112, 0.665], [0.050, 0.712]], Color(0.30, 0.31, 0.36), true, 16, 0.10)
	for j in 8: # the gold ribs, thickest at the girdle
		var a := TAU * j / 8 + PI / 16
		var d := Vector3(cos(a), 0, sin(a))
		_rod([d * 0.050 + Vector3(0, 0.40, 0), d * 0.128 + Vector3(0, 0.452, 0), d * 0.166 + Vector3(0, 0.552, 0), d * 0.128 + Vector3(0, 0.655, 0), d * 0.046 + Vector3(0, 0.718, 0)], [0.012, 0.017, 0.022, 0.017, 0.011], GOLD, true, 5)
		var e := Vector3(cos(a + PI / 8), 0, sin(a + PI / 8))
		_turn([[0.0, -0.022], [0.016, 0.0], [0.0, 0.022]], RED if j % 2 else Color(0.05, 0.32, 0.26), true, 5, 0.0, 1.0, e * 0.148 + Vector3(0, 0.552, 0))
	_petals(0.700, 0.046, 0.038, 0.050, 8, GOLD2)
	_turn([[0.040, 0.705], [0.054, 0.730], [0.030, 0.752], [0.036, 0.772], [0.020, 0.792], [0.0, 0.865]], GOLD, true, 8)


## A walking stick: a peeled branch, a little crooked, its end worn by the road.
func _cane() -> void:
	var p := []
	var w := []
	for i in 9:
		var t := i / 8.0
		p.append(Vector3(sin(t * 7.0) * 0.010, lerpf(-0.88, 0.16, t), cos(t * 5.0) * 0.008))
		w.append(lerpf(0.013, 0.019, t) + (0.004 if i in [3, 6] else 0.0))
	_rod(p, w, Color(0.40, 0.25, 0.13), false, 6)


## A bamboo flute, held across: its closed end is above the fist, at the mouth.
func _flute() -> void:
	var p := []
	var w := []
	for y in [-0.30, -0.295, -0.06, -0.05, 0.06, 0.07, 0.245, 0.255, 0.30]:
		p.append(Vector3(0, y, 0))
		w.append(0.0115 if y in [-0.295, -0.05, 0.06, 0.255] else 0.0100)
	_rod(p, w, Color(0.80, 0.60, 0.30), false, 8)


## A two-headed drum lying across the lap: red-brown wood, pale skins, a cord round either end.
func _drum() -> void:
	var p := []
	var w := []
	for q in [[-0.275, 0.085], [-0.27, 0.098], [-0.235, 0.105], [-0.08, 0.140], [0.0, 0.146], [0.08, 0.140], [0.235, 0.112], [0.27, 0.105], [0.275, 0.092]]:
		p.append(Vector3(q[0], 0, 0))
		w.append(q[1])
	_rod(p, w, Color(0.45, 0.20, 0.11), false, 12)
	for x in [-0.255, 0.255]:
		var r := 0.108 if x < 0.0 else 0.115
		_rod([Vector3(x - 0.012, 0, 0), Vector3(x + 0.012, 0, 0)], [r, r], Color(0.87, 0.70, 0.36), false, 12)
	for x in [-0.279, 0.279]:
		_rod([Vector3(x - 0.004, 0, 0), Vector3(x + 0.004, 0, 0)], [0.086, 0.086], Color(0.92, 0.86, 0.72), false, 12)
		_rod([Vector3(x - 0.0055, 0, 0), Vector3(x + 0.0055, 0, 0)], [0.036, 0.036], Color(0.14, 0.10, 0.09), false, 10)


## The gardener's stick: held low, nearly all of it above the fist, to point and to threaten with.
func _goad() -> void:
	var p := []
	var w := []
	for i in 9:
		var t := i / 8.0
		p.append(Vector3(sin(t * 6.0) * 0.012, lerpf(-0.20, 0.92, t), cos(t * 5.0) * 0.008))
		w.append(lerpf(0.019, 0.011, t) + (0.004 if i in [2, 5] else 0.0))
	_rod(p, w, Color(0.40, 0.25, 0.13), false, 6)


## The old bear's staff: a hill sapling with its burl left on, bound in gold, a moonstone in the fork.
func _sapling() -> void:
	var p := []
	var w := []
	for i in 13:
		var t := i / 12.0
		p.append(Vector3(sin(t * 9.0) * 0.014, lerpf(-1.05, 0.80, t), cos(t * 7.0) * 0.012))
		w.append(lerpf(0.021, 0.033, t) + (0.006 if i % 3 == 0 else 0.0))
	_rod(p, w, WOOD, false, 7)
	var top: Vector3 = p[-1]
	_turn([[0.030, -0.06], [0.062, -0.01], [0.070, 0.05], [0.040, 0.10]], WOOD.darkened(0.15), false, 7, 0.12, 0.8, top)
	for s in [-1.0, 1.0]:
		_rod([top + Vector3(s * 0.030, 0.06, 0), top + Vector3(s * 0.082, 0.13, 0), top + Vector3(s * 0.070, 0.22, 0.01), top + Vector3(s * 0.030, 0.285, 0.0)], [0.028, 0.024, 0.017, 0.003], WOOD, false, 6)
	_turn([[0.0, -0.045], [0.036, -0.012], [0.036, 0.014], [0.0, 0.046]], Color(0.80, 0.88, 0.95), true, 6, 0.0, 1.0, top + Vector3(0, 0.155, 0))
	for y in [-0.98, -0.18, 0.17, 0.62]:
		_turn([[0.030, y - 0.022], [0.042, y - 0.012], [0.042, y + 0.012], [0.030, y + 0.022]], GOLD, true, 8)
	for i in 5:
		var y := -0.135 + i * 0.062
		_turn([[0.029, y - 0.028], [0.036, y], [0.029, y + 0.028]], RED if i % 2 else RED.darkened(0.3), false, 7)


## A sling: two plaited cords and a leather cradle with a river stone in it. The fist is at 0.
func _sling() -> void:
	for s in [-1.0, 1.0]:
		_rod([Vector3(0, -0.05, 0), Vector3(s * 0.004, 0.0, 0), Vector3(s * 0.020, 0.30, 0), Vector3(s * 0.050, 0.60, 0)], [0.010, 0.013, 0.012, 0.014], Color(0.62, 0.44, 0.24), false, 5)
	for y in [0.14, 0.42]:
		_turn([[0.018, y - 0.014], [0.030, y], [0.018, y + 0.014]], RED, false, 6)
	_turn([[0.0, 0.565], [0.062, 0.590], [0.086, 0.650], [0.070, 0.690]], Color(0.36, 0.18, 0.08), false, 8)
	_turn([[0.0, 0.600], [0.050, 0.625], [0.064, 0.670], [0.044, 0.725], [0.0, 0.740]], Color(0.56, 0.57, 0.58), false, 7)
	_turn([[0.0, -0.075], [0.022, -0.055], [0.012, -0.030]], GOLD, true, 6)


## An arrow, point down when the fist is closed on it.
func _arrow() -> void:
	_turn([[0.0, -0.52], [0.0065, -0.52], [0.0065, 0.26], [0.0, 0.26]], WOOD, false, 5)
	_blade([[-0.66, -0.001, 0.001, 0.001], [-0.60, -0.014, 0.014, 0.005], [-0.52, -0.020, 0.020, 0.006], [-0.505, -0.004, 0.004, 0.004]], STEEL)
	_turn([[0.009, -0.51], [0.011, -0.49], [0.009, -0.47]], GOLD, true, 6)
	for k in 3:
		var a := TAU * k / 3.0
		var d := Vector3(cos(a), 0, sin(a))
		for q in 2:
			_face(Vector3(0, 0.10, 0), d * 0.034 + Vector3(0, 0.14, 0), d * 0.034 + Vector3(0, 0.24, 0), d.cross(Vector3.UP) * (0.1 if q == 1 else -0.1), Color(0.90, 0.84, 0.70), false)
			_face(Vector3(0, 0.10, 0), d * 0.034 + Vector3(0, 0.24, 0), Vector3(0, 0.21, 0), d.cross(Vector3.UP) * (0.1 if q == 1 else -0.1), RED, false)


## A lotus on its stem, half open.
func _lotus() -> void:
	var green := Color(0.20, 0.42, 0.16)
	_turn([[0.0, -0.20], [0.0055, -0.20], [0.0050, 0.085], [0.0, 0.085]], green, false, 5)
	for row in 3:
		var n: int = [8, 7, 5][row]
		for k in n:
			var a := TAU * (k + row * 0.5) / n
			var d := Vector3(cos(a), 0, sin(a))
			var w: Vector3 = d.cross(Vector3.UP) * float([0.024, 0.021, 0.015][row])
			var foot := Vector3(0, 0.080, 0) + d * 0.006
			var mid := Vector3(0, float([0.098, 0.118, 0.125][row]), 0) + d * float([0.050, 0.036, 0.018][row])
			var tip := Vector3(0, float([0.128, 0.160, 0.170][row]), 0) + d * float([0.076, 0.050, 0.018][row])
			var c: Color = [Color(0.86, 0.42, 0.52), Color(0.94, 0.62, 0.68), Color(0.98, 0.82, 0.82)][row]
			for t in [[foot, mid - w, mid + w, 0.92], [mid - w, tip, mid + w, 1.0]]:
				for q in [-1.0, 1.0]:
					_face(t[0], t[1], t[2], (t[0] + t[1] + t[2]) / 3.0 + Vector3(0, 0.05 * q, 0) - d * 0.03 * q, c * t[3], false)
	_turn([[0.0, 0.100], [0.012, 0.105], [0.016, 0.128], [0.0, 0.132]], Color(0.93, 0.70, 0.18), false, 7)


## The princes' own bow, strung, with gold at both tips.
func _kodanda() -> void:
	_unstrung()
	var x := -0.30 * 0.875 * 0.875 + 0.62 * 0.035
	_rod([Vector3(x, -0.70, 0), Vector3(x, 0.70, 0)], [0.0028, 0.0028], Color(0.92, 0.88, 0.76), false, 4)


## The same without its string: PolyString draws it.
func _unstrung() -> void:
	_bow()
	for s in [-1.0, 1.0]:
		_spike(Vector3(-0.21, s * 0.78, 0), Vector3(-0.19, s * 0.88, 0), 0.020, GOLD, true, 6)
		_turn([[0.012, -0.05], [0.021, 0.0], [0.012, 0.05]], GOLD, true, 6, 0.0, 1.0, Vector3(-0.075, s * 0.40, 0), Basis(Vector3.BACK, s * 0.35))
