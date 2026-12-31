class_name SliceAshokaGrove
extends Node3D
## Sita's ashoka grove in Lanka, the same place in every chapter: the old simshapa tree in the middle with a low ring
## of white stone round it, ashoka trees in red and golden flower, a lotus tank, a white pavilion, the garden wall.
## Two ways to use it:
##   in a level     extra "ashoka_grove" (slice/extras/ashoka_grove.gd): it grows on the land, trees can be climbed
##   in a scene     "set": "ashoka_grove:<hour>" (slice/theatre/scene.gd): a room of its own under its own sky;
##                  hours: HOURS below. "ashoka_grove" alone: day
## Places, in metres from the foot of the simshapa tree ([x, up, z] in a scene): PLACES. Free ground: everything within
## RING of the tree. The far sides: +z the pavilion, +x the tank, -z the gate, all round the wall at WALL.

const RING := 6.6 ## the low stone ring
const WALL := 34.0
const PLACES := {
	"seat": [1.5, 0, -1.9], ## where Sita sits, on grass, the trunk behind her
	"trunk": [0.55, 0, -1.25], ## one step from the bark: she leans her forehead against it
	"open": [0, 0, -5.0], ## who comes to speak with her stands here
	"gate": [0, 0, -31.0],
	"tank": [14.0, 0, 3.0],
	"pavilion": [0, 0, 23.0]}
const GREAT := ["k_peepal", 0.0, 0.0, 13.5]
## the ashokas: x, z, height
const TREES := [[-9.5, -5.5, 8.2], [-10.5, 4.5, 8.8], [-5.0, 11.0, 8.4], [5.5, 11.5, 8.0], [9.0, -9.0, 8.3], [-3.5, -13.5, 7.6],
	[-17.5, -1.0, 9.0], [-16.0, 10.5, 9.4], [-15.0, -13.0, 8.6], [-10.5, 20.0, 9.2], [10.5, 20.5, 9.0], [19.5, 12.5, 9.4], [21.0, -5.0, 9.0], [17.0, -16.5, 8.6],
	[5.5, -20.5, 8.2], [-7.5, -23.0, 8.8], [-25.0, 4.0, 9.8], [-24.0, 17.5, 9.4], [-24.5, -9.5, 9.2], [-22.0, -22.0, 9.6], [25.5, 21.5, 9.8], [27.5, 4.0, 9.6], [26.0, -14.0, 9.2], [24.0, -25.5, 9.4], [-14.0, 28.0, 9.6], [14.5, 28.5, 9.4]]
## In a scene of its own the ashoka by the path to the gate stands farther from it: the king comes that way, and its flowers hid his faces.
const BY_THE_PATH := [-3.5, -13.5, 7.6]
const OFF_THE_PATH := [-9.0, -17.5, 7.6]
const LAMPS := [[-5.9, -5.2], [5.9, -5.2], [-5.9, 5.2], [5.9, 5.2], [2.6, -14.5], [-2.6, -21.0], [10.4, 7.5], [-4.6, 17.5], [4.6, 17.5]]
## sun: colour, strength, height and direction in degrees; sky: above, at the edge; air: how thick its mist is; lamps: how bright
const HOURS := {
	"day": {"sun": [1.0, 0.92, 0.78], "power": 2.3, "high": 52, "from": 35, "top": [0.30, 0.52, 0.86], "edge": [0.74, 0.83, 0.90], "own": 0.75, "shade": [0.62, 0.72, 0.86], "air": 0.0022, "lamps": 0.0},
	"evening": {"sun": [1.0, 0.70, 0.42], "power": 2.5, "high": 17, "from": 60, "top": [0.34, 0.38, 0.62], "edge": [1.0, 0.68, 0.42], "own": 0.6, "shade": [0.72, 0.62, 0.74], "air": 0.0055, "lamps": 0.5},
	"night": {"sun": [0.50, 0.66, 1.0], "power": 0.95, "high": 48, "from": 25, "top": [0.018, 0.034, 0.10], "edge": [0.07, 0.11, 0.22], "own": 0.75, "shade": [0.24, 0.34, 0.62], "air": 0.004, "lamps": 1.0},
	"first_light": {"sun": [1.0, 0.72, 0.58], "power": 1.5, "high": 11, "from": 40, "top": [0.17, 0.27, 0.50], "edge": [0.90, 0.66, 0.62], "own": 0.9, "shade": [0.48, 0.54, 0.76], "air": 0.007, "lamps": 0.7},
	"morning": {"sun": [1.0, 0.82, 0.58], "power": 2.6, "high": 13, "from": 40, "top": [0.38, 0.58, 0.86], "edge": [0.98, 0.86, 0.68], "own": 0.7, "shade": [0.62, 0.68, 0.82], "air": 0.0042, "lamps": 0.0}}

var env: Environment ## the air of the room; empty on the land
var doors := 1.0 ## a room of the theatre has doors; this one has none
var slow := 1.0
var lv: SliceLevel
var free := false ## a room of its own
var lit := 1.0: set = _set_lit ## how bright the lamps burn
var roofs := [] ## carried by pillars, so they may hang above the ground
var _lamps: Array[OmniLight3D] = []
var _flames: Array[Node3D] = []
static var _blooms := {}
static var _bloom_mat: ShaderMaterial
static var _spots := {} ## kind of tree -> where flowers sit


func set_doors(_k: float) -> void:
	pass


# ------------------------------------------------------------------ the two ways
## A room of its own, high above the level's land.
func build_set(level: SliceLevel, hour: String) -> void:
	lv = level
	free = true
	var h: Dictionary = HOURS[hour if HOURS.has(hour) else "day"]
	_ground()
	_great_and_trees()
	_dress()
	_sky(h)
	lit = h.lamps
	if h.lamps > 0.6:
		_fireflies()


## On the land: the trees were planted before (extras/ashoka_grove.gd).
func build_here(level: SliceLevel) -> void:
	lv = level
	for t: Array in [GREAT] + _trees().map(func(q): return ["k_mango", q[0], q[1], q[2]]):
		if t[0] == "k_mango":
			_flowers(t, _turn_of(t))
	_dress()


func up(x: float, z: float) -> float:
	if free:
		return 0.0
	var p := global_transform * Vector3(x, 0, z)
	return lv.height_at(p.x, p.z) - global_position.y


static func _turn_of(t: Array) -> float:
	return fposmod(float(t[1]) * 1.7 + float(t[2]) * 2.9, TAU)


## What stands on the ground, in either way.
func _dress() -> void:
	_stone()
	_tank()
	_petals()
	_low()
	_falling()
	for l: Array in LAMPS:
		_lamp(Vector3(l[0], up(l[0], l[1]), l[1]))


# ------------------------------------------------------------------ trees
func _great_and_trees() -> void:
	for t: Array in [GREAT] + _trees().map(func(q): return ["k_mango", q[0], q[1], q[2]]):
		var turn := _turn_of(t)
		lv._mm_load(t[0])
		var e: Dictionary = lv._mm[t[0]][0]
		var sc: float = t[3] / e.h
		var xf := _stand(t, turn)
		for part in e.parts:
			var m := MeshInstance3D.new()
			m.mesh = _still(part[0], t[0])
			m.transform = Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * sc), xf.origin) * part[1]
			m.set_meta("dressed", true)
			add_child(m)
		if t[0] == "k_mango":
			_flowers(t, turn)


func _trees() -> Array:
	return TREES.map(func(q): return OFF_THE_PATH if free and q == BY_THE_PATH else q)


## Where a tree's model stands so that its trunk is on the spot, as level.gd _grow does it.
func _stand(t: Array, turn: float) -> Transform3D:
	lv._mm_load(t[0])
	var e: Dictionary = lv._mm[t[0]][0]
	var sc: float = t[3] / e.h
	var wood: Array = SliceLevel._wood(t[0])
	var foot: Vector3 = (e.off as Transform3D) * Vector3(wood[0][0], 0, wood[0][2])
	var side := Basis(Vector3.UP, turn) * Vector3(foot.x, 0, foot.z) * sc
	return Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * sc), Vector3(t[1], up(t[1], t[2]), t[2]) - side - Vector3(0, 0.2, 0))


static var _stills := {}


## The leaves of a scene do not fold away before a hero, and no sickness of the land below reaches them.
func _still(mesh: Mesh, kind: String) -> Mesh:
	if _stills.has(mesh):
		return _stills[mesh]
	var out := lv._see_through(mesh, kind, lv._limbs(lv._mm[kind][0].parts)).duplicate() as ArrayMesh
	for i in out.get_surface_count():
		var m := out.surface_get_material(i)
		if m is ShaderMaterial:
			m = m.duplicate()
			m.set_shader_parameter("folds", 0.0)
			m.set_shader_parameter("keeps", 1.0)
			out.surface_set_material(i, m)
	_stills[mesh] = out
	return out


## A head of ashoka flowers: small four-leaved flowers close together, gold in the middle, scarlet at the tips.
## far: a simpler one, for trees nobody sees from near.
static func bloom(far := false) -> ArrayMesh:
	if _blooms.has(far):
		return _blooms[far]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var N := 9 if far else 15
	for i in N:
		var y := 1.0 - 1.65 * (i + 0.5) / N # a little flat below, where the twig comes in
		var a := i * 2.39996
		var n := Vector3(cos(a) * sqrt(maxf(0.0, 1.0 - y * y)), y, sin(a) * sqrt(maxf(0.0, 1.0 - y * y)))
		var u := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized().rotated(n, r.randf() * TAU)
		var v := n.cross(u)
		var mid := n * r.randf_range(0.30, 0.42)
		var old := r.randf() # they open yellow and turn red
		for k in 4:
			var d: Vector3 = u * cos(TAU * k / 4.0) + v * sin(TAU * k / 4.0)
			var s := n.cross(d)
			var tip := mid + d * 0.27 + n * 0.10
			if far:
				for q in [[mid + s * 0.13, 0.35], [tip + n * 0.05, 1.0], [mid - s * 0.13, 0.35]]:
					st.set_normal((n * 1.3 + (q[0] as Vector3).normalized()).normalized())
					st.set_color(Color(1.0, 0.60, 0.10).lerp(Color(0.88, 0.10, 0.03), clampf(q[1] * 0.7 + old * 0.6 - 0.1, 0, 1)))
					st.add_vertex(q[0])
				continue
			for q in [[mid, 0.0], [mid + d * 0.15 + s * 0.095 + n * 0.09, 0.6], [tip, 1.0], [mid, 0.0], [tip, 1.0], [mid + d * 0.15 - s * 0.095 + n * 0.09, 0.6]]:
				st.set_normal((n * 1.3 + (q[0] as Vector3).normalized()).normalized())
				st.set_color(Color(1.0, 0.60, 0.10).lerp(Color(0.88, 0.10, 0.03), clampf(q[1] * 0.7 + old * 0.6 - 0.1, 0, 1)))
				st.add_vertex(q[0])
	_blooms[far] = st.commit()
	return _blooms[far]


static func bloom_mat() -> ShaderMaterial:
	if _bloom_mat == null:
		_bloom_mat = ShaderMaterial.new()
		_bloom_mat.shader = load("res://slice/ashoka_bloom.gdshader")
	return _bloom_mat


## Places on the outside of a crown, in the space of the model, once for each kind.
func _where_flowers(kind: String) -> Array:
	if not _spots.has(kind):
		var e: Dictionary = lv._mm[kind][0]
		var cells := {}
		var cell: float = e.h * 0.055
		var mid := Vector3.ZERO
		for part in e.parts:
			for s in part[0].get_surface_count():
				if part[0].surface_get_material(s).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
					continue
				var vs: PackedVector3Array = part[0].surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
				for i in range(0, vs.size(), maxi(1, vs.size() / 16000)):
					var p: Vector3 = part[1] * vs[i]
					var k := Vector3i((p / cell).round())
					if not cells.has(k):
						cells[k] = [p, 0]
						mid += p
					cells[k][1] += 1
		mid /= maxi(1, cells.size())
		var out := []
		for k: Vector3i in cells: # only where nothing grows farther out
			var p: Vector3 = cells[k][0]
			var d := (p - mid) * Vector3(1, 0.8, 1)
			var o := Vector3i((p + d.normalized() * cell * 1.8 / 1.0).x / cell, (p + d.normalized() * cell * 1.8).y / cell, (p + d.normalized() * cell * 1.8).z / cell)
			if cells[k][1] > 2 and not cells.has(o):
				out.append([p, d.normalized()])
		_spots[kind] = out
	return _spots[kind]


func _flowers(t: Array, turn: float) -> void:
	lv._mm_load(t[0])
	var spots := _where_flowers(t[0])
	var xf := _stand(t, turn)
	var r := RandomNumberGenerator.new()
	r.seed = int(absf(t[1] * 31.0 + t[2] * 17.0))
	var near := Vector2(t[1], t[2]).length() < 15.0
	var pick := range(spots.size())
	var n := mini(330 if near else 210, pick.size())
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = bloom(not near)
	mm.instance_count = n
	for i in n:
		var j := r.randi_range(i, pick.size() - 1)
		var hold: int = pick[i]
		pick[i] = pick[j]
		pick[j] = hold
		var s: Array = spots[pick[i]]
		var out: Vector3 = (xf.basis * (s[1] as Vector3)).normalized()
		var b := Basis(Quaternion(Vector3.UP, (out + Vector3(0, 0.5, 0)).normalized())) * Basis(Vector3.UP, r.randf() * TAU)
		mm.set_instance_transform(i, Transform3D(b.scaled(Vector3.ONE * r.randf_range(0.20, 0.40) * (1.0 if near else 1.15)), xf * (s[0] as Vector3) + out * 0.08))
		mm.set_instance_custom_data(i, Color(r.randf(), 0, 0, 0))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = bloom_mat()
	node.visibility_range_end = 75.0
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.set_meta("dressed", true)
	add_child(node)


# ------------------------------------------------------------------ stone
func _stone() -> void:
	var c := SliceCarver.new()
	c.gold = 0.0
	# the low ring round the tree, open to the four sides
	const SIDES := 32
	for s in SIDES:
		if s % 8 in [0, 7]: # the ways in
			continue
		var a := TAU * (s + 0.5) / SIDES
		c.at = Transform3D(Basis(Vector3.UP, -a), Vector3(sin(a) * RING, up(sin(a) * RING, cos(a) * RING), cos(a) * RING))
		c.at.basis = Basis(Vector3.UP, a)
		var w := TAU * RING / SIDES * 0.5 + 0.02
		c.ring([[0.0, -0.3], [0.0, 0.06], [-0.04, 0.09], [-0.04, 0.27, "vine"], [0.02, 0.30], [0.05, 0.33, "beads", 1.0], [0.05, 0.40]], w, 0.17)
		c.slab(Vector3(0, 0.40, 0), w + 0.0, 0.22)
	for s in 4: # a small post with a golden pot on both sides of each way
		for k in [-1.0, 1.0]:
			var a: float = PI / 2 * s + k * TAU / SIDES * 1.12
			var at := Vector3(sin(a) * RING, 0, cos(a) * RING)
			at.y = up(at.x, at.z)
			c.at = Transform3D(Basis(Vector3.UP, a), at)
			c.ring([[0.02, -0.3], [0.02, 0.10], [-0.03, 0.13], [-0.03, 0.55, "figures"], [0.03, 0.58], [0.06, 0.64, "petals", 1.0], [0.06, 0.68]], 0.17, 0.17)
			c.slab(Vector3(0, 0.68, 0), 0.23, 0.23)
			SliceOrnate.kalasha(c, Vector3(0, 0.68, 0), 0.42, 1.0)
	c.at = Transform3D.IDENTITY
	_show(c)
	_piece("pillared_hall", Vector3(PLACES.pavilion[0], 0, PLACES.pavilion[2] + 3.0), 0.0, {"bays": [2, 1], "high": 4.0, "stone": "lanka"})
	for s in 4:
		var turn := PI / 2 * s
		for i in 6:
			if s == 2 and i in [2, 3]: # the gate
				continue
			var p := Vector3((i - 2.5) * 11.4, 0, WALL).rotated(Vector3.UP, turn)
			_piece("carved_wall", p, turn, {"long": 11.45, "high": 5.2, "niches": true, "stone": "lanka"})
	var g := SliceCarver.new() # its two pillars and the lintel
	for s in [-1.0, 1.0]:
		SliceOrnate.pillar(g, Vector3(s * 3.2, up(s * 3.2, -WALL) - 0.1, -WALL), 6.0, 0.62, 1.0)
	g.box(Vector3(0, up(0, -WALL) + 5.8, -WALL), Vector3(8.4, 0.7, 1.3), "elephants", false, true, true)
	g.ring(SliceOrnate._brow(0.6, 0.7, 1.0), 4.2, 0.65, Vector3(0, up(0, -WALL) + 6.5, -WALL))
	g.slab(Vector3(0, up(0, -WALL) + 7.1, -WALL), 4.7, 1.1)
	for i in 3:
		SliceOrnate.kuta(g, Vector3((i - 1) * 2.7, up(0, -WALL) + 7.1, -WALL), 1.5, 2.6 if i == 1 else 2.0, 1.0)
	_show(g)
	if not free:
		for s in [-1.0, 1.0]:
			_solid(Vector3(s * 3.2, 0, -WALL), Vector2(0.75, 0.75), 0.0, 0.0, 6.0)


func _show(c: SliceCarver) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = c.mesh()
	m.material_override = SliceOrnate.stone("lanka", null if free else lv)
	m.set_meta("dressed", true)
	add_child(m)
	return m


func _piece(kind: String, p: Vector3, turn: float, more: Dictionary) -> void:
	var c := SliceOrnate.cut(kind, more)
	var m := _show(c)
	var low := INF # it stands on the lowest ground under it; its foot goes down
	for b in c.solids:
		for x in [-1.0, 1.0]:
			var q: Vector3 = Vector3(b[0] + x * b[2], 0, b[1]).rotated(Vector3.UP, turn) + p
			low = minf(low, up(q.x, q.z))
	p.y = low if low < INF else up(p.x, p.z)
	m.position = p
	m.rotation.y = turn
	if free:
		return
	for b in c.solids:
		_solid(Vector3(b[0], 0, b[1]).rotated(Vector3.UP, turn) + Vector3(p.x, 0, p.z), Vector2(b[2], b[3]), turn, p.y + b[4], p.y + b[5])


## In our own directions; y0 and y1 from our own ground.
func _solid(p: Vector3, half: Vector2, turn: float, y0: float, y1: float) -> void:
	var w := global_transform * p
	var b := lv.world.add_box(Vector2(w.x, w.z), half, turn + global_rotation.y, global_position.y + y0, global_position.y + y1)
	if y0 > 2.0:
		roofs.append(b)


## Eight sides of white stone, three steps up to the water, lotus on it.
func _tank() -> void:
	var at := Vector3(PLACES.tank[0], 0, PLACES.tank[2])
	at.y = up(at.x, at.z)
	var c := SliceCarver.new()
	c.turned([[4.7, -0.5], [4.7, 0.16], [4.25, 0.16], [4.25, 0.34, "petals"], [4.05, 0.36], [4.0, 0.62, "vine"], [4.1, 0.66], [4.1, 0.72, "beads", 1.0], [3.6, 0.74], [3.55, 0.30], [3.55, 0.12]], 8, at, PI / 8)
	_show(c)
	var disc := CylinderMesh.new()
	disc.top_radius = 3.75
	disc.bottom_radius = 3.75
	disc.height = 0.02
	disc.radial_segments = 8
	var w := MeshInstance3D.new()
	w.mesh = disc
	var mat := SliceWater.mat("pool.gdshader", "spring")
	w.material_override = mat
	w.position = at + Vector3(0, 0.55, 0)
	w.rotation.y = PI / 8
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.set_meta("dressed", true)
	add_child(w)
	var bed := MeshInstance3D.new()
	var dark := CylinderMesh.new()
	dark.top_radius = 3.75
	dark.bottom_radius = 3.75
	dark.height = 0.1
	dark.radial_segments = 8
	bed.mesh = dark
	bed.rotation.y = PI / 8
	bed.position = at + Vector3(0, 0.02, 0)
	bed.material_override = SliceArsenal._mat(Color(0.05, 0.075, 0.05), 0.9)
	bed.set_meta("dressed", true)
	add_child(bed)
	var r := RandomNumberGenerator.new()
	r.seed = 3
	var spots := []
	for i in 9:
		var a := i * 2.39996
		var q := sqrt((i + 0.6) / 9.0) * 2.7
		spots.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.5, 0.8)), at + Vector3(cos(a) * q, 0.57, sin(a) * q)))
	_plants("k_lotus", spots, false)
	if not free:
		for s in 4:
			_solid(at, Vector2(4.1, 1.75), PI / 4 * s, at.y - 0.5, at.y + 0.7)


# ------------------------------------------------------------------ what lies and grows low
## Many copies of a plant of the jungle, drawn by us, so that a scene has them too.
func _plants(kind: String, list: Array, by_height := true) -> void:
	lv._mm_load(kind)
	for vi in lv._mm[kind].size():
		var e: Dictionary = lv._mm[kind][vi]
		var mine := []
		for i in range(vi, list.size(), lv._mm[kind].size()):
			mine.append(list[i])
		if mine.is_empty():
			continue
		for part in e.parts:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = _still(part[0], kind) if kind.begins_with("k_") or kind in SliceLevel.LITTLE or kind in SliceLevel.TALL else part[0]
			mm.instance_count = mine.size()
			for i in mine.size():
				var xf: Transform3D = mine[i]
				if by_height: # so many metres tall
					xf.basis = xf.basis.scaled(Vector3.ONE / e.h)
				mm.set_instance_transform(i, xf * part[1])
			var n := MultiMeshInstance3D.new()
			n.multimesh = mm
			n.visibility_range_end = 48.0
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.set_meta("dressed", true)
			add_child(n)


func _bare(x: float, z: float) -> bool: # paths, stone and water stay free
	var p := Vector2(x, z)
	return (absf(x) < 1.7 and z < -RING + 0.8) or (absf(x) < 1.5 and z > RING - 0.6 and z < 22.0) or p.distance_to(Vector2(PLACES.tank[0], PLACES.tank[2])) < 5.2 \
		or (absf(z) < 1.3 and x > RING - 0.6 and x < 10.0) or absf(p.length() - RING) < 0.5 or absf(x) > WALL - 1.2 or absf(z) > WALL - 1.2 or (absf(x) < 5.6 and z > 21.0 and z < 30.5)


func _low() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 41
	var tufts := []
	var ixora := []
	var fern := []
	var gold := []
	for i in 1500: # grass, thicker away from the middle
		var a := r.randf() * TAU
		var d := sqrt(r.randf()) * (WALL * 1.2)
		var x := cos(a) * d
		var z := sin(a) * d
		if _bare(x, z) or d < 0.9 or (x > PLACES.seat[0] - 0.9 and x < PLACES.seat[0] + 0.9 and absf(z - PLACES.seat[2]) < 0.8):
			continue
		var here := Transform3D(Basis(Vector3.UP, r.randf() * TAU), Vector3(x, up(x, z) - 0.03, z))
		var k := r.randf()
		if d < RING:
			if k < 0.5 and d > 2.4:
				tufts.append(here.scaled_local(Vector3.ONE * r.randf_range(0.14, 0.24)))
		elif k < 0.62:
			tufts.append(here.scaled_local(Vector3.ONE * r.randf_range(0.20, 0.42)))
		elif k < 0.75:
			gold.append(here.scaled_local(Vector3.ONE * r.randf_range(0.20, 0.32)))
		elif k < 0.84:
			fern.append(here.scaled_local(Vector3.ONE * r.randf_range(0.45, 0.8)))
	for t: Array in _trees(): # flowering bushes at the feet of some trees, and along the wall
		if int(absf(t[0] + t[1])) % 2 == 0:
			for k in 3:
				var a := r.randf() * TAU
				var x: float = t[0] + cos(a) * 1.5
				var z: float = t[1] + sin(a) * 1.5
				if not _bare(x, z):
					ixora.append(Transform3D(Basis(Vector3.UP, a), Vector3(x, up(x, z) - 0.05, z)).scaled_local(Vector3.ONE * r.randf_range(0.7, 1.05)))
	for s in 4:
		for i in 26:
			var p := Vector3((i - 12.5) * 2.5 + r.randf_range(-0.5, 0.5), 0, WALL - r.randf_range(1.6, 2.6)).rotated(Vector3.UP, PI / 2 * s)
			if absf(p.x) > 4.5 or p.z > 0:
				ixora.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU), Vector3(p.x, up(p.x, p.z) - 0.05, p.z)).scaled_local(Vector3.ONE * r.randf_range(0.8, 1.35)))
	_plants("fern_02", tufts)
	_plants("flower_gazania", gold)
	_plants("k_fern2", fern)
	_plants("k_ixora", ixora)


## Fallen flowers under every ashoka, blown together along the stone ring.
func _petals() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 77
	var at: Array[Transform3D] = []
	for t: Array in _trees():
		for i in 130:
			var a := r.randf() * TAU
			var d: float = sqrt(r.randf()) * t[2] * 0.52
			_petal(at, r, t[0] + cos(a) * d, t[1] + sin(a) * d)
	for i in 420:
		var a := r.randf() * TAU
		_petal(at, r, cos(a) * (RING - 0.35 - absf(r.randfn(0, 0.45))), sin(a) * (RING - 0.35 - absf(r.randfn(0, 0.45))))
	for i in 160:
		var a := r.randf() * TAU
		var d := r.randf_range(0.8, RING)
		_petal(at, r, cos(a) * d, sin(a) * d)
	var st := SurfaceTool.new() # one flower that has come down: four petals, nearly flat
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 4:
		var d := Vector3(cos(TAU * k / 4.0), 0, sin(TAU * k / 4.0))
		var s := Vector3(-d.z, 0, d.x)
		for q in [[Vector3(0, 0.12, 0), 0.0], [d * 0.55 + s * 0.30 + Vector3(0, 0.26, 0), 0.6], [d + Vector3(0, 0.12, 0), 1.0], [Vector3(0, 0.12, 0), 0.0], [d + Vector3(0, 0.12, 0), 1.0], [d * 0.55 - s * 0.30 + Vector3(0, 0.26, 0), 0.6]]:
			st.set_normal(Vector3.UP)
			st.set_color(Color(1.0, 0.56, 0.10).lerp(Color(0.90, 0.19, 0.06), q[1]))
			st.add_vertex(q[0])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = st.commit()
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
		mm.set_instance_custom_data(i, Color(r.randf(), 0, 0, 0))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = bloom_mat()
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("dressed", true)
	add_child(n)


func _petal(at: Array[Transform3D], r: RandomNumberGenerator, x: float, z: float) -> void:
	if Vector2(x - PLACES.tank[0], z - PLACES.tank[2]).length() < 4.9 or absf(Vector2(x, z).length() - RING) < 0.25 or absf(x) > WALL - 0.7 or absf(z) > WALL - 0.7:
		return
	var tilt := Basis(Vector3(r.randf_range(-1, 1), 0, r.randf_range(-1, 1)).normalized(), r.randf_range(0, 0.35)) * Basis(Vector3.UP, r.randf() * TAU)
	at.append(Transform3D(tilt.scaled(Vector3.ONE * r.randf_range(0.035, 0.065)), Vector3(x, up(x, z) + 0.012, z)))


## A few that are still coming down. Slowly: nothing here hurries.
func _falling() -> void:
	var p := GPUParticles3D.new()
	p.amount = 46
	p.lifetime = 9.0
	p.preprocess = 9.0
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(17, 1.5, 17)
	m.direction = Vector3(0.4, -1, 0.2)
	m.spread = 25.0
	m.initial_velocity_min = 0.45
	m.initial_velocity_max = 0.8
	m.gravity = Vector3(0.02, -0.03, 0.01)
	m.turbulence_enabled = true
	m.turbulence_noise_strength = 0.35
	m.turbulence_noise_scale = 3.0
	m.angle_min = 0.0
	m.angle_max = 360.0
	m.angular_velocity_min = -60.0
	m.angular_velocity_max = 60.0
	m.scale_min = 0.6
	m.scale_max = 1.2
	m.color = Color(1.0, 0.40, 0.10)
	p.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2(0.07, 0.04)
	var pm := StandardMaterial3D.new()
	pm.vertex_color_use_as_albedo = true
	pm.cull_mode = BaseMaterial3D.CULL_DISABLED
	pm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	pm.roughness = 0.8
	q.material = pm
	p.draw_pass_1 = q
	p.position.y = 7.0
	p.visibility_aabb = AABB(Vector3(-24, -9, -24), Vector3(48, 14, 48))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)


# ------------------------------------------------------------------ light
## A lamp of white stone, a bowl of oil on it.
func _lamp(at: Vector3) -> void:
	var c := SliceCarver.new()
	c.ring([[0.05, -0.3], [0.05, 0.08], [0.0, 0.12], [0.0, 0.18, "beads", 1.0]], 0.2, 0.2, at)
	c.turned([[0.13, 0.18], [0.10, 0.30], [0.09, 0.85], [0.15, 0.92, "petals", 1.0], [0.26, 1.02, "petals", 1.0], [0.28, 1.10, "", 1.0], [0.22, 1.08, "", 1.0]], 8, at)
	_show(c)
	var f := SliceFx.fire(0.26, false)
	f.position = at + Vector3(0, 1.12, 0)
	add_child(f)
	_flames.append(f)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.62, 0.28)
	l.omni_range = 7.5
	l.omni_attenuation = 1.3
	l.position = at + Vector3(0, 1.75, 0)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 38.0
	add_child(l)
	_lamps.append(l)
	if not free:
		_solid(at, Vector2(0.24, 0.24), 0.0, at.y - 0.3, at.y + 1.1)
	lit = lit


func _set_lit(k: float) -> void:
	lit = k
	for l in _lamps:
		l.light_energy = 1.6 * k
		l.visible = k > 0.02
	for f in _flames:
		f.visible = k > 0.02


func _fireflies() -> void:
	var p := GPUParticles3D.new()
	p.amount = 40
	p.lifetime = 6.0
	p.preprocess = 6.0
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(16, 1.4, 16)
	m.gravity = Vector3.ZERO
	m.initial_velocity_min = 0.1
	m.initial_velocity_max = 0.3
	m.spread = 180.0
	m.turbulence_enabled = true
	m.turbulence_noise_strength = 0.5
	m.color_ramp = SliceFx.ramp([Color(0.9, 1, 0.4, 0), Color(0.9, 1, 0.4, 1), Color(0.9, 1, 0.4, 0.1), Color(0.9, 1, 0.4, 1), Color(0.9, 1, 0.4, 0)], [0.0, 0.25, 0.5, 0.75, 1.0])
	p.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2(0.035, 0.035)
	q.material = SliceFx.billboard_mat(SliceFx.soft_dot(), true, Color(1.6, 1.9, 0.7))
	p.draw_pass_1 = q
	p.position.y = 1.7
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)


func _sky(h: Dictionary) -> void:
	var col := func(a: Array) -> Color: return Color(a[0], a[1], a[2])
	var sun := DirectionalLight3D.new()
	sun.light_color = col.call(h.sun)
	sun.light_energy = h.power
	sun.shadow_enabled = true
	sun.shadow_blur = 1.2
	sun.directional_shadow_max_distance = 60.0
	sun.rotation = Vector3(-deg_to_rad(h.high), deg_to_rad(h.from + 180.0), 0)
	sun.light_volumetric_fog_energy = 1.6
	add_child(sun)
	var sm := ShaderMaterial.new()
	sm.shader = load("res://slice/ashoka_sky.gdshader")
	sm.set_shader_parameter("top", col.call(h.top))
	sm.set_shader_parameter("edge", col.call(h.edge))
	sm.set_shader_parameter("glow", col.call(h.sun))
	sm.set_shader_parameter("stars", 1.0 if h.top[2] < 0.2 else 0.0)
	var sky := Sky.new()
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = col.call(h.shade)
	env.ambient_light_energy = h.own
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.2
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_bloom = 0.04
	env.ssao_enabled = true
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.15
	env.adjustment_contrast = 1.06
	env.fog_enabled = true
	env.fog_light_color = col.call(h.edge) * 0.7
	env.fog_density = h.air * 0.35
	env.fog_sky_affect = 0.0
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = h.air
	env.volumetric_fog_albedo = Color(1.0, 0.95, 0.88)
	env.volumetric_fog_length = 50.0


## The lawn of a scene: grass, trodden earth under the great tree, white slabs from the gate to the pavilion.
func _ground() -> void:
	var m := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2.ONE * 150.0
	m.mesh = p
	var s := ShaderMaterial.new()
	s.shader = load("res://slice/ashoka_ground.gdshader")
	for q in [["grass_a", "leafy_grass/leafy_grass_diff_1k.jpg"], ["grass_n", "leafy_grass/leafy_grass_nor_gl_1k.jpg"], ["earth_a", "leaves_forest_ground/leaves_forest_ground_diff_1k.jpg"],
			["slab_a", "marble_01/marble_01_diff_1k.jpg"]]:
		var path: String = SliceLevel.ENV + q[1]
		if ResourceLoader.exists(path):
			s.set_shader_parameter(q[0], load(path))
		else:
			push_warning("ashoka grove: no picture " + path)
	m.material_override = s
	m.set_meta("dressed", true)
	add_child(m)
