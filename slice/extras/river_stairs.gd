class_name SliceRiverStairs
extends SliceExtra
## The old river stair of The Sage's Curse: locks cut into broken ghats, one above the other, climbing along +z.
## Rain fills a lock: the water pushes its doors shut and rises, lotus leaves open on it and rise too, and lift whoever
## stands there. After a while the cursed earth drinks it, and the doors swing open again.
##   locks: [{"id", "z": its front face, "floor": height of its bed (its water stands RISE higher), "holds": seconds it stands full,
##            "cracked": it stays full only while water from the lock above runs into it, "log": a trunk lies in its doorway,
##            "above": the lock whose water runs down into it, "ledges": [-1, 1] broken ghats beside it that he can leap up by}]
##   riders: [names in the story's cast] who cannot climb; they walk into a lock when its doors are open, and out at the top
##   when: facts from which on they come along;  boat: the fact with which the toy boat floats on the last lock
## Done ("extra:<id>") when all riders are at the top. A lock's own id is done once somebody has been lifted by it.

const RISE := 5.0
const W := 7.0 ## inside, from wall to wall
const D := 6.4 ## and from the doors to the back
const THICK := 1.9
const FILLS := 2.4
const SINKS := 2.6
const LEAK := 0.42 ## so far rain alone fills a cracked one
const STEPS := 2.0 ## how fast the old ones walk

var locks: Array = []
var riders: Array = []
var life: SliceLife
var _rng := RandomNumberGenerator.new()
var _boat: Node3D
var _lifts := false


func first() -> Dictionary:
	return {"locks": [], "riders": [], "when": [], "waits": [0, 0], "boat": "", "end": 4.0}


func shape(w: SliceWorld) -> void:
	for q in d.locks:
		var l := SlicePlan.filled(q, {"id": "", "z": 0.0, "floor": 0.0, "holds": 8.0, "cracked": false, "log": false, "above": "", "ledges": []})
		l.merge({"level": 0.0, "wet": 0.0, "full_t": 0.0, "shut": 0.0, "used": false, "was": 0.0, "over": 0.0, "dry_t": 9.0}, true)
		locks.append(l)
	var row := w.wide + 1
	for l in locks:
		var x: float = d.at[0]
		for j in range(int(l.z) - 1 - w.z0, int(l.z + D) + 2 - w.z0):
			for i in range(int(x - W * 0.5) - 1 - w.x0, int(x + W * 0.5) + 3 - w.x0):
				var px := absf(w.x0 + i - x)
				var pz := float(w.z0 + j)
				if px < W * 0.5 + 0.95 and pz < l.z + D + 0.95:
					w.heights[j * row + i] = l.floor


func keeps_clear(x: float, z: float) -> bool:
	return absf(x - d.at[0]) < 11.0 and z > locks[0].z - 6.0 and z < locks[-1].z + D + 5.0


func no_grass(x: float, z: float) -> bool:
	return locks.any(func(l): return absf(x - d.at[0]) < W * 0.5 + 1.0 and z > l.z - 1.0 and z < l.z + D + 1.0)


# ------------------------------------------------------------------ building it
func begin() -> void:
	_rng.seed = 11
	life = SliceLife.of(lv)
	for i in locks.size():
		locks[i].i = i
		_build(locks[i])
	for l in locks:
		if l.log:
			_lay_log(l)
	for i in d.riders.size():
		riders.append({"who": d.riders[i], "k": 0, "in": false, "off": (i - (d.riders.size() - 1) * 0.5) * 1.9, "at": Vector3.INF})


## Carved stone of a dead land: no moss on it, bleached by years of sun.
static var _dry := {}

static func dry(kind: String, lv_: SliceLevel) -> ShaderMaterial:
	if not _dry.has(kind):
		var m := SliceOrnate.stone(kind, lv_).duplicate() as ShaderMaterial
		m.set_shader_parameter("mossy", 0.0)
		if kind == "granite":
			m.set_shader_parameter("tint", Vector3(0.98, 0.90, 0.78))
		_dry[kind] = m
	return _dry[kind]


func _stone(kind := "granite") -> ShaderMaterial:
	return dry(kind, lv)


func _show(c: SliceCarver, at: Vector3, m: Material, on: Node3D = lv) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = c.mesh()
	n.material_override = m
	n.set_meta("dressed", true)
	on.add_child(n)
	n.position = at
	return n


## A stretch of the lock's wall: laid stone, two carved bands, a cornice; its foot goes down into the earth.
func _wall(c: SliceCarver, foot: Vector3, hx: float, hz: float) -> void:
	c.ring([[0.0, -1.5], [0.0, 1.0], [0.06, 1.05], [0.06, 1.17, "beads"], [0.0, 1.22], [0.0, 2.9], [0.05, 2.95], [0.05, 3.45, "elephants"], [0.0, 3.5],
		[0.0, 4.35], [0.14, 4.6, "petals"], [0.14, RISE + 0.04, "vine"]], hx, hz, foot, true)
	c.slab(foot + Vector3(0, RISE + 0.04, 0), hx + 0.14, hz + 0.14, true)


func _build(l: Dictionary) -> void:
	var x: float = d.at[0]
	var at := Vector3(x, l.floor, l.z)
	var h := W * 0.5
	l.mid = at + Vector3(0, 0, D * 0.5)
	var c := SliceCarver.new()
	for s: float in [-1.0, 1.0]:
		_wall(c, Vector3(s * (h + THICK * 0.5 + 0.1), 0, (D + THICK) * 0.5), THICK * 0.5 - 0.04, (D + THICK) * 0.5)
		lv.world.add_box(Vector2(x + s * (h + THICK * 0.5), l.z + (D + THICK) * 0.5), Vector2(THICK * 0.5, (D + THICK) * 0.5), 0.0, l.floor - 1.0, l.floor + RISE + 0.04)
		# the gate's pillars, and the bull's mouth by which it runs over
		SliceOrnate.pillar(c, Vector3(s * (h + 0.30), 0, -0.28), RISE + 0.7, 0.36)
		SliceOrnate.kalasha(c, Vector3(s * (h + 0.30), RISE + 0.7, -0.28), 0.7, 0.0)
		lv.world.add_box(Vector2(x + s * (h + 0.30), l.z - 0.28), Vector2(0.4, 0.4), 0.0, l.floor - 1.0, l.floor + RISE + 1.0)
		c.box(Vector3(s * (h + 1.35), RISE - 0.95, -0.35), Vector3(0.62, 0.5, 0.8), "geese", false, true, true)
		c.box(Vector3(s * (h + 1.35), RISE - 0.45, -0.18), Vector3(0.8, 0.18, 0.6), "beads")
	_wall(c, Vector3(0, 0, D + THICK * 0.5 + 0.1), h + 0.1, THICK * 0.5 - 0.04)
	lv.world.add_box(Vector2(x, l.z + D + THICK * 0.5), Vector2(h + 0.05, THICK * 0.5), 0.0, l.floor - 1.0, l.floor + RISE + 0.04)
	c.box(Vector3(0, -0.4, D * 0.5), Vector3(W + 0.1, 0.46, D + 0.1), "", true) # its bed, paved
	c.box(Vector3(0, -0.4, -0.35), Vector3(W + 1.2, 0.50, 0.9), "petals", true)
	_show(c, at, _stone())
	lv.world.add_box(Vector2(x, l.z + D * 0.5), Vector2(h, D * 0.5), 0.0, l.floor - 1.0, l.floor + 0.06)
	for s in l.ledges:
		_ledge(l, float(s))
	# the doors: planks in bronze bands, they stand open against the walls
	l.doors = []
	for s: float in [-1.0, 1.0]:
		var hinge := Node3D.new()
		lv.add_child(hinge)
		hinge.position = at + Vector3(s * (h - 0.06), 0.08, 0.22)
		var wood := SliceCarver.new()
		wood.box(Vector3(-s * h * 0.5, 0, 0), Vector3(h - 0.10, RISE - 0.12, 0.16), "", true, true, true)
		_show(wood, Vector3.ZERO, _stone("wood"), hinge)
		var bands := SliceCarver.new()
		bands.gold = 1.0
		for y: float in [0.35, 1.75, 3.15, RISE - 0.55]:
			bands.box(Vector3(-s * h * 0.5, y, 0), Vector3(h - 0.06, 0.26, 0.24), "diamonds", false, true, true)
		_show(bands, Vector3.ZERO, _stone("bronze"), hinge)
		l.doors.append([hinge, s])
	l.gate = null
	l.raft = lv.world.add_box(Vector2(x, l.z + D * 0.5), Vector2(h, D * 0.5 - 0.05), 0.0, l.floor - 1.0, l.floor + 0.05)
	l.top = l.floor + 0.06
	# its water, and the leaves that lie withered on its bed
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(W, D)
	sheet.subdivide_width = 6
	sheet.subdivide_depth = 6
	l.water = MeshInstance3D.new()
	l.water.mesh = sheet
	l.water.material_override = SliceWater.mat("pool.gdshader", "spring")
	l.water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.water.set_meta("dressed", true)
	lv.add_child(l.water)
	l.water.position = l.mid
	l.water.visible = false
	l.leaves = []
	for q: Array in [[0, 0.1, 3.1], [-2.15, 1.6, 2.2], [2.2, 1.7, 2.1], [-2.2, -1.2, 2.3], [2.1, -1.4, 2.4], [0.1, 2.4, 1.7], [-0.4, -2.3, 1.6], [-2.6, 0.2, 1.1], [2.7, 0.2, 1.2]]:
		var leaf := SliceDownpour.leaf(_rng, q[2])
		lv.add_child(leaf)
		leaf.position = l.mid + Vector3(q[0], 0.0, q[1])
		leaf.rotation.y = _rng.randf() * TAU
		var dead := leaf.duplicate() as MeshInstance3D
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.albedo_color = Color(2.2, 0.85, 0.75)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 1.0
		dead.material_override = m
		dead.set_meta("dressed", true)
		lv.add_child(dead)
		dead.scale = Vector3(0.62, 1.1, 0.62)
		dead.position.y = l.floor - 0.02
		l.leaves.append([leaf, dead, _rng.randf() * TAU])
	# where it runs over: out of both mouths, over the sill, down into the lock below
	l.spill = []
	for s: float in [-1.0, 1.0]:
		var p := at + Vector3(s * (h + 1.35), RISE - 0.60, -0.76)
		var foot := Vector3(p.x, lv.height_at(p.x, p.z - 0.5) + 0.05, p.z - 0.5)
		l.spill.append([_fall(p, foot, 0.7), foot])
	if l.i > 0 and locks[l.i - 1].above == l.id:
		var under: Dictionary = locks[l.i - 1]
		var edge: float = under.z + D
		for k in 2:
			var s := -1.0 if k == 0 else 1.0
			var foot: Vector3 = l.spill[k][1]
			var lip := Vector3(x + s * (h - 0.9), under.floor + RISE + 0.12, edge + 0.15)
			var run := SliceWaterWork.flow(lv, PackedVector3Array([foot + Vector3(0, 0.08, 0), foot.lerp(lip, 0.5) + Vector3(0, 0.05, 0), lip + Vector3(0, 0.03, 0)]), Vector3.RIGHT, 0.9, false)
			l.spill[k].append(run)
			l.spill[k].append(_fall(lip + Vector3(0, 0, -0.2), Vector3(lip.x, under.floor + 0.1, lip.z - 0.75), 1.0))
	if l.cracked:
		_crack(l)


func _fall(from: Vector3, to: Vector3, wide: float) -> SliceWaterWork.Flow:
	var pts := PackedVector3Array()
	for i in 13:
		var k := i / 12.0
		pts.append(Vector3(lerpf(from.x, to.x, k), lerpf(from.y, to.y, k * k * 0.75 + k * 0.25), lerpf(from.z, to.z, minf(k * 1.4, 1.0))))
	return SliceWaterWork.flow(lv, pts, Vector3.RIGHT, wide, true)


## Two blocks of the old ghat have slid out of the face: a way up for one who can leap, and for nobody else.
func _ledge(l: Dictionary, s: float) -> void:
	var c := SliceCarver.new()
	var x: float = W * 0.5 + THICK + 1.7
	c.ring([[0.0, -1.5], [0.0, 2.0], [0.08, 2.15, "petals"], [0.08, 2.6, "vine"]], 1.3, 1.1, Vector3.ZERO, true)
	c.slab(Vector3(0, 2.6, 0), 1.38, 1.18, true)
	_show(c, Vector3(d.at[0] + s * x, l.floor, l.z - 0.4), _stone())
	lv.world.add_box(Vector2(d.at[0] + s * x, l.z - 0.4), Vector2(1.3, 1.1), 0.0, l.floor - 1.0, l.floor + 2.6)


## The bed of a cracked one: dark gaps between its stones.
func _crack(l: Dictionary) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 6:
		var a := TAU * (i + _rng.randf_range(-0.2, 0.2)) / 6.0
		var p := Vector2.from_angle(a) * 0.15
		for s in 8:
			var q := p + Vector2.from_angle(a + _rng.randf_range(-0.8, 0.8)) * 0.42
			if absf(q.x) > W * 0.5 or absf(q.y) > D * 0.5:
				break
			var side := (q - p).normalized().orthogonal() * lerpf(0.14, 0.03, s / 7.0)
			var v := [p - side, p + side, q + side * 0.85, q - side * 0.85]
			for k in [0, 1, 2, 0, 2, 3]:
				st.set_normal(Vector3.UP)
				st.add_vertex(Vector3(v[k].x, 0.075, v[k].y))
			p = q
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.03, 0.025, 0.02)
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	n.material_override = m
	n.set_meta("dressed", true)
	lv.add_child(n)
	n.position = l.mid


# ------------------------------------------------------------------ the trunk that keeps the doors open
var trunks: Array = [] ## {n, lock (index, -1: out of the stair), way: points it still has to go, box}


func _lay_log(l: Dictionary) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const C := 9
	const LONG := 4.6
	for i in 8:
		for j in C:
			for e in [[i, j], [i, j + 1], [i + 1, j], [i + 1, j], [i, j + 1], [i + 1, j + 1]]:
				var a: float = TAU * (e[1] % C) / C
				var r := 0.44 * (1.0 + 0.10 * sin(a * 3.0 + e[0]) + 0.05 * sin(e[0] * 2.3)) * lerpf(1.08, 0.88, e[0] / 8.0)
				st.set_uv(Vector2(float(e[1]) / C * 1.5, e[0] * 0.45))
				st.set_normal(Vector3(cos(a), sin(a), 0))
				st.add_vertex(Vector3(cos(a) * r, sin(a) * r, (e[0] / 8.0 - 0.5) * LONG))
	for end: float in [-1.0, 1.0]:
		for j in C:
			var tri := [Vector3.ZERO, Vector3(cos(TAU * j / C), sin(TAU * j / C), 0) * 0.42, Vector3(cos(TAU * (j + 1) / C), sin(TAU * (j + 1) / C), 0) * 0.42]
			for v: Vector3 in tri:
				st.set_uv(Vector2(0.5, 0.5) + Vector2(v.x, v.y) * 0.3)
				st.set_normal(Vector3(0, 0, end))
				st.add_vertex(v + Vector3(0, 0, end * LONG * 0.5))
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_texture = lv._tex("dead_tree_trunk/textures/dead_tree_trunk_diff_1k.jpg")
	m.normal_enabled = true
	m.normal_texture = lv._tex("dead_tree_trunk/textures/dead_tree_trunk_nor_gl_1k.jpg")
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	n.material_override = m
	n.set_meta("dressed", true)
	lv.add_child(n)
	var t := {"n": n, "lock": l.i, "way": [], "box": null, "began": l.i}
	trunks.append(t)
	_rests(t)


func _rests(t: Dictionary) -> void:
	if t.box:
		lv.world.boxes.erase(t.box)
	var n: Node3D = t.n
	if t.lock >= 0:
		var l: Dictionary = locks[t.lock]
		n.position = Vector3(d.at[0] + 0.25, l.floor + 0.48, l.z + 0.35)
		n.rotation = Vector3(0, 0.13, 0)
	t.box = lv.world.add_box(Vector2(n.position.x, n.position.z), Vector2(0.42, 2.3), n.rotation.y, n.position.y - 1.2, n.position.y + 0.40)


func _jammed(i: int) -> bool:
	return trunks.any(func(t): return t.lock == i)


## The water that finds no closed door lifts it and takes it along: out over the sill, down into the next lock, or out of the stair.
func _goes(t: Dictionary) -> void:
	var l: Dictionary = locks[t.lock]
	var x: float = d.at[0]
	lv.world.boxes.erase(t.box)
	t.box = null
	var n: Node3D = t.n
	t.way = [[n.position + Vector3(0, 0.45, 0), 0.7, 0.0]]
	if l.i > 0 and locks[l.i - 1].above == l.id:
		var u: Dictionary = locks[l.i - 1]
		t.way += [[Vector3(x, l.floor + 0.62, u.z + D + 1.2), 0.9, 0.0], [Vector3(x, l.floor + 0.3, u.z + D - 1.2), 0.45, -0.45], [Vector3(x, u.floor + 0.62, u.z + D - 3.2), 0.6, 0.0, "falls"], [Vector3(x + 0.25, u.floor + 0.48, u.z + 0.35), 0.9, 0.0]]
		t.to = l.i - 1
	else:
		t.way += [[Vector3(x + 0.6, l.floor + 0.55, l.z - 3.2), 1.0, 0.0], [Vector3(x + W * 0.5 + 2.4, l.floor + 0.42, l.z - 3.9), 1.3, 0.0, "side"]]
		t.to = -1
	t.lock = -2
	t.k = 0.0
	t.from = n.position
	t.tip = 0.0
	lv.audio.play_at("slam", n.position, -8.0, 0.55)


func _tick_trunk(t: Dictionary, dt: float) -> void:
	if t.way.is_empty():
		return
	var n: Node3D = t.n
	var s: Array = t.way[0]
	t.k = minf(t.k + dt / float(s[1]), 1.0)
	var fall: bool = s.size() > 3 and s[3] == "falls"
	var p: Vector3 = (t.from as Vector3).lerp(s[0], t.k)
	if fall:
		p.y = lerpf(t.from.y, s[0].y, t.k * t.k)
	n.position = p
	n.rotation.x = lerpf(t.tip, -float(s[2]), t.k)
	if s.size() > 3 and s[3] == "side":
		n.rotation.y = lerpf(0.13, PI * 0.5, smoothstep(0.0, 1.0, t.k))
	if lv.hero.position.distance_to(n.position) < 1.5 and lv.hero.mover.grounded():
		var off := (lv.hero.position - n.position) * Vector3(1, 0, 0)
		lv.hero.mover.shove((off.normalized() if off.length() > 0.05 else Vector3.RIGHT) * 5.0 * dt)
	if t.k >= 1.0:
		if fall:
			lv.audio.play_at("slam", p, 2.0, 0.6)
			lv.kick(0.3)
		t.from = s[0]
		t.tip = -float(s[2])
		t.k = 0.0
		t.way.pop_front()
		if t.way.is_empty():
			t.lock = t.to
			if t.lock < 0:
				n.position.y = lv.height_at(n.position.x, n.position.z) + 0.40
			_rests(t)
			lv.progress.want()


# ------------------------------------------------------------------ the rain
func gifted(what: String, at: Vector3, _dir: Vector3, _reach: float) -> void:
	if what != "varuna":
		return
	var hit: Dictionary = {}
	for l in locks:
		if absf(at.x - d.at[0]) < W * 0.5 + 1.0 and at.z > l.z - 0.6 and at.z < l.z + D + 0.6 and at.y < l.floor + RISE + 1.5 and at.y > l.floor - 1.0:
			hit = l
	if hit.is_empty():
		life.wake(at, 3.4, false, 0.7)
	else:
		hit.wet = SliceDownpour.RAINS


func gift_spots(what: String) -> Array:
	return locks.filter(func(l): return l.level < 0.5 and l.wet <= 0.0).map(func(l): return l.mid) if what == "varuna" else []


## Water runs into it from the lock above.
func _fed(l: Dictionary) -> bool:
	return locks.any(func(o): return o.id == l.above and l.above != "" and o.over > 0.0)


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	for t in trunks:
		_tick_trunk(t, dt)
	for l in locks:
		_tick_lock(l, dt)
	for r in riders:
		_tick_rider(r, dt)
	if not on and not riders.is_empty() and riders.all(func(r): return r.k >= locks.size()):
		finish()
	_tick_boat()


func _tick_lock(l: Dictionary, dt: float) -> void:
	var fed := _fed(l)
	var rain: bool = l.wet > 0.0
	l.wet = maxf(l.wet - dt, 0.0)
	var jam: bool = _jammed(l.i)
	var stuck: bool = jam or trunks.any(func(t): return t.lock == -2 and absf(t.n.position.z - l.z) < 2.6 and absf(t.n.position.y - l.floor) < 1.6)
	var goal := 0.0
	if stuck:
		goal = 0.16 if rain or fed else 0.0
		if jam and rain and l.level > 0.13:
			_goes(trunks.filter(func(t): return t.lock == l.i)[0])
	elif rain and (not l.cracked or fed):
		goal = 1.0
	elif rain or fed:
		goal = LEAK if l.level < 0.98 else 1.0 if fed else 0.0
	if goal == 0.0 and not l.cracked and l.level >= 0.99:
		l.full_t -= dt
		if l.full_t > 0.0:
			goal = 1.0
	if goal == 1.0 and rain:
		l.full_t = l.holds
	var want_shut := 1.0 if l.level > 0.02 and not stuck else 0.0
	l.shut = move_toward(l.shut, want_shut, dt / 0.55)
	if goal > l.level:
		if l.shut >= 1.0 or l.level < 0.06 or stuck: # it rises only behind closed doors
			l.level = minf(l.level + dt / FILLS, goal)
	else:
		l.level = maxf(l.level - dt / SINKS, goal)
	l.dry_t = l.dry_t + dt if l.level <= 0.0 else 0.0
	for q in l.doors:
		q[0].rotation.y = (1.0 - smoothstep(0.0, 1.0, l.shut)) * 1.50 * q[1]
	if l.shut > 0.6 and l.gate == null:
		l.gate = lv.world.add_box(Vector2(d.at[0], l.z + 0.22), Vector2(W * 0.5, 0.16), 0.0, l.floor - 1.0, l.floor + RISE)
		lv.audio.play_at("slam", l.mid, -5.0, 0.7)
	elif l.shut <= 0.6 and l.gate != null:
		lv.world.boxes.erase(l.gate)
		l.gate = null
	# what floats goes up, and whoever stands on it
	var top: float = l.floor + 0.06 + l.level * (RISE - 0.10)
	var h := lv.hero
	for a in [h] + lv.allies.bodies() + lv.demons:
		if not is_instance_valid(a) or not _inside(l, a.position) or absf(a.position.y - l.top) > 0.45:
			continue
		if a == h:
			if h.mover.state != "ground":
				continue
			h.mover.pos.y = top
		a.position.y = top
	l.top = top
	l.raft.y1 = top
	l.water.visible = l.level > 0.015
	l.water.position.y = l.floor + 0.02 + l.level * (RISE - 0.14)
	var green := smoothstep(0.02, 0.22, l.level)
	for q in l.leaves:
		q[0].visible = green > 0.02
		q[1].visible = green < 0.6
		q[0].scale = Vector3.ONE * maxf(green, 0.05)
		q[0].position.y = top - 0.10 + 0.02 * sin(lv.elapsed * 1.6 + q[2])
	# it runs over
	l.over = l.over + dt if l.level >= 0.99 else 0.0
	for q in l.spill:
		q[0].run = 1.0 if l.over > 0.0 else 0.0
		if q.size() > 2:
			q[2].run = q[0].run if q[0].there() or q[0].run == 0.0 else 0.0
			q[3].run = q[0].run if q[2].there() or q[0].run == 0.0 else 0.0
	if l.was < 0.99 and l.level >= 0.99:
		l.used = true
		life.wake(l.mid, 7.5)
		lv.audio.play_at("ward", l.mid + Vector3(0, RISE, 0), -5.0, 1.3)
		lv.progress.want()
	l.was = l.level


func _inside(l: Dictionary, p: Vector3) -> bool:
	return absf(p.x - d.at[0]) < W * 0.5 and p.z > l.z + 0.05 and p.z < l.z + D


# ------------------------------------------------------------------ those who cannot climb
func _tick_rider(r: Dictionary, dt: float) -> void:
	if r.k >= locks.size() and r.get("rests", false) or not lv.story.talk.is_empty() or not lv.story.holds(d.when):
		return
	var c: Dictionary = lv.story._cast.get(r.who, {})
	if c.is_empty() or not is_instance_valid(c.fig) or c.fig.leaping():
		return
	var f: SliceVanara = c.fig
	if not c.get("led", false):
		c.led = true
		if r.at != Vector3.INF:
			f.position = r.at
	var x: float = d.at[0] + r.off
	var to: Vector3
	if r.k >= locks.size():
		to = Vector3(x, 0, locks[-1].z + D + THICK + float(d.end))
	else:
		var l: Dictionary = locks[r.k]
		if not r.in and _may_enter(l):
			r.in = true
		elif r.in and l.level > 0.0 and f.position.z < l.z + 0.6: # the doors shut before his nose
			r.in = false
		if r.in and l.level >= 0.99:
			r.up = true
		if r.get("up", false) and l.level < 0.9 and f.position.z < l.z + D - 0.1:
			r.up = false
		if r.get("up", false):
			to = Vector3(x, 0, l.z + D + 1.5)
			if f.position.z > l.z + D + 1.2:
				r.k += 1
				r.in = false
				r.up = false
				lv.progress.want()
		elif r.in:
			to = Vector3(x, 0, l.z + D * 0.55 + absf(r.off) * 0.25)
		else:
			to = Vector3(x + (0.8 * signf(r.off) if _jammed(r.k) else 0.0), 0, l.z - 1.55)
			if r.k == 0 and lv.hero.position.y < l.floor + RISE - 1.0: # he goes in first: they stand back and leave him the doorway
				to = Vector3(d.at[0] + r.off * 1.6, 0, l.z - 4.4)
	var step := ((to - f.position) * Vector3(1, 0, 1)).limit_length(STEPS * dt * (1.5 if r.get("up", false) else 1.0))
	f.position += step
	f.position.y = _ground_at(f.position)
	if step.length() > 0.001:
		f.rotation.y = lerp_angle(f.rotation.y, atan2(step.x, step.z), clampf(dt * 8.0, 0.0, 1.0))
		f.play_clip("Walk", 0.2, 1.3)
	else:
		f.play_clip("Idle", 0.3)
		if r.k >= locks.size():
			r.rests = true
			c.led = false
	r.at = f.position


func _may_enter(l: Dictionary) -> bool:
	if l.level > 0.0 or l.wet > 0.0 or l.shut > 0.0 or _jammed(l.i) or trunks.any(func(t): return t.lock == -2):
		return false
	return l.i > 0 or lv.hero.position.y > l.floor + RISE - 1.0 # the first time he goes alone


func _ground_at(p: Vector3) -> float:
	for l in locks:
		if _inside(l, p):
			return l.top
		if absf(p.x - d.at[0]) < W * 0.5 + THICK and p.z >= l.z + D and p.z <= l.z + D + THICK:
			return l.floor + RISE + 0.04
	return lv.height_at(p.x, p.z)


# ------------------------------------------------------------------ the boy's boat
func _tick_boat() -> void:
	if d.boat == "" or not lv.story.holds([d.boat]):
		return
	var l: Dictionary = locks[-1]
	if _boat == null:
		_boat = SliceToyBoat.craft()
		lv.add_child(_boat)
		_boat.visible = false
	if l.level > 0.3:
		_boat.visible = true
		_boat.position = Vector3(d.at[0] + 1.15, l.water.position.y + 0.04, l.mid.z - 2.72 + 0.12 * sin(lv.elapsed * 0.7))
		_boat.rotation = Vector3(0.05 * sin(lv.elapsed * 1.9), 1.5 + 0.12 * sin(lv.elapsed * 0.5), 0.06 * sin(lv.elapsed * 1.4))
	elif _boat.visible:
		_boat.position.y = l.top + 0.02


# ------------------------------------------------------------------ parts, save
func parts() -> Array:
	return locks.map(func(l): return {"id": l.id, "opens": []})


func has_done(part: String) -> bool:
	if part == "boat_floats":
		return _boat != null and _boat.visible
	for l in locks:
		if l.id == part:
			return not riders.is_empty() and riders.all(func(r): return r.k > l.i)
	return super(part)


func sign_at() -> Vector3:
	for l in locks:
		if riders.any(func(r): return r.k <= l.i):
			return l.mid + Vector3(0, 1.0, 0)
	return super()


func all_open() -> void:
	_lifts = true


## For the search robot: the leaves on their way up, once the water is his.
func steps() -> Array:
	var out := []
	if _lifts:
		for l in locks:
			for k in 4:
				out.append(l.mid + Vector3(0, 0.06 + k * (RISE - 0.1) / 3.0, 0))
	return out


func memory() -> Dictionary:
	return {"on": on, "k": riders.map(func(r): return r.k), "logs": trunks.map(func(t): return t.lock if t.lock != -2 else t.to), "life": life.memory()}


func recall(m: Dictionary) -> void:
	super(m)
	life.recall(m.get("life", ""))
	for i in mini(riders.size(), m.get("k", []).size()):
		var r: Dictionary = riders[i]
		r.k = int(m.k[i])
		var z: float = d.waits[1]
		if r.k > 0:
			z = locks[r.k - 1].z + D + 1.5
			r.at = Vector3(d.at[0] + r.off, 0, z)
			r.at.y = _ground_at(r.at)
	for i in mini(trunks.size(), m.get("logs", []).size()):
		var t: Dictionary = trunks[i]
		t.lock = int(m.logs[i])
		if t.lock < 0:
			var l: Dictionary = locks[t.began]
			while l.i > 0 and locks[l.i - 1].above == l.id:
				l = locks[l.i - 1]
			t.n.position = Vector3(d.at[0] + W * 0.5 + 2.4, 0, l.z - 3.9)
			t.n.position.y = lv.height_at(t.n.position.x, t.n.position.z) + 0.4
			t.n.rotation = Vector3(0, PI * 0.5, 0)
		_rests(t)


func report() -> String:
	return ", ".join(locks.map(func(l): return "%s %.2f%s%s" % [l.id, l.level, " over" if l.over > 0 else "", " LOG" if _jammed(l.i) else ""])) + " | " \
		+ ", ".join(riders.map(func(r): return "%s k%d%s%s" % [r.who, r.k, " in" if r.in else "", " y%.1f" % r.at.y if r.at != Vector3.INF else ""]))
