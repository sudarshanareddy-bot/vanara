extends SliceExtra
## The valley of Four Months of Rain: a brown lake that rises in four stages, three houses with a child on each roof, and
## the high ground to which he carries them, one at a time. The flood rises when a child is set down, never by the clock.
## A way he can no longer wade is not the end: a raft of house timber has jammed at that house, and the old man pulls it
## in by its rope once Angada stands on it with the child. Slower, never lost.
##   "lake": [x, z, x, z, half width] from one end to the other, "bed": height of the lake's floor
##   "ways": [{"way": [[x, z, height], ...], "half", "bank"}]   dry land, dams, islands (one point: a round one)
##   "levels": the four heights of the water
##   "homes": [{"id", "at", "turn", "deck": height, "way": height of the way that leads there, "raft": [x, z, x, z] or [], "seat": [x, up, z], "told": what he says to this child}]
##   "safe": [x, z, radius], "low": above this height a child counts as safe
##   "rapids": [[x, z, x, z, half]]  where the flood runs too fast to swim: it carries him back to where he last stood
##   "after": facts that must hold before the flood begins

const WADES := 0.85 ## with a child on his arms he wades so deep
const RISE := 0.55 ## metres a second

var stage := 0
var kids: Array = [] ## {d, thing, roof, safe, raft, box, node, k, rope}
var _goal := -0.4
var _dry := Vector3.INF
var _stood := Vector3.INF
var held: Array = [] ## solid pieces that stand on posts and piers (shut_tests.gd)
var _told := 0.0
var _count := 0
var _sea: Node3D
var _noise := FastNoiseLite.new()
var _quiet := 0.0


func first() -> Dictionary:
	return {"lake": [0, 0, 10, 10, 10], "bed": -2.6, "ways": [], "levels": [-0.4, 1.2, 2.8, 4.4], "homes": [], "safe": [0, 0, 5], "low": 7.0, "rapids": [], "bridges": [], "puller": [], "after": [], "says": []}


func shape(w: SliceWorld) -> void:
	_noise.seed = 5
	_noise.frequency = 0.11
	var q: Array = d.lake
	var from := Vector2(q[0], q[1])
	var way := (Vector2(q[2], q[3]) - from).normalized()
	var long := from.distance_to(Vector2(q[2], q[3]))
	for j in w.deep + 1:
		for i in w.wide + 1:
			var p := Vector2(w.x0 + i, w.z0 + j)
			var u := (p - from).dot(way)
			var off := Vector2(maxf(maxf(-u, u - long), 0.0), maxf(absf((p - from).dot(way.orthogonal())) - float(q[4]), 0.0)).length() + _noise.get_noise_2d(p.x, p.y) * 3.0
			if off < 7.0:
				var k := j * (w.wide + 1) + i
				w.heights[k] = lerpf(float(d.bed) + _noise.get_noise_2d(p.x, p.y) * 0.8, w.heights[k], smoothstep(0.0, 7.0, off))
	var tall := {} # the dry land: the highest of the ways that reach there
	for s: Dictionary in d.ways:
		var bank: float = s.get("bank", 4.0)
		var far: float = float(s.half) + bank + 2.0
		var box := Rect2(Vector2(s.way[0][0], s.way[0][1]), Vector2.ZERO)
		for c in s.way:
			box = box.expand(Vector2(c[0], c[1]))
		box = box.grow(far)
		for j in range(maxi(floori(box.position.y) - w.z0, 0), mini(ceili(box.end.y) - w.z0, w.deep) + 1):
			for i in range(maxi(floori(box.position.x) - w.x0, 0), mini(ceili(box.end.x) - w.x0, w.wide) + 1):
				var p := Vector2(w.x0 + i, w.z0 + j)
				var n := _near(s.way, p)
				if n.x > far:
					continue
				var k := j * (w.wide + 1) + i
				var base: float = w.heights[k]
				var out: float = n.x - float(s.half) + _noise.get_noise_2d(p.x * 1.7, p.y * 1.7) * float(s.get("rough", 0.8))
				if out < bank:
					var y: float = n.y + _noise.get_noise_2d(p.x * 2.0, p.y * 2.0) * 0.10
					if out > 0.0:
						y = lerpf(minf(base, n.y), n.y, 1.0 - smoothstep(0.0, bank, out))
					tall[k] = maxf(tall.get(k, -99.0), y)
	for k in tall:
		w.heights[k] = maxf(w.heights[k], tall[k])
	for s: Dictionary in d.ways: # a ramp is cut into what stands there, so that nobody is stopped by a step in it
		if s.get("ramp", false):
			for j in range(0, w.deep + 1):
				for i in range(0, w.wide + 1):
					var n := _near(s.way, Vector2(w.x0 + i, w.z0 + j))
					if n.x < float(s.half) + 3.0:
						var k := j * (w.wide + 1) + i
						w.heights[k] = lerpf(w.heights[k], n.y, 1.0 - smoothstep(float(s.half) - 0.8, float(s.half) + 3.0, n.x))


## Metres from a line of [x, z, height], and the height of the line there.
static func _near(way: Array, p: Vector2) -> Vector2:
	var best := Vector2(p.distance_to(Vector2(way[0][0], way[0][1])), way[0][2])
	for i in way.size() - 1:
		var a := Vector2(way[i][0], way[i][1])
		var b := Vector2(way[i + 1][0], way[i + 1][1])
		var q := Geometry2D.get_closest_point_to_segment(p, a, b)
		if p.distance_to(q) < best.x:
			best = Vector2(p.distance_to(q), lerpf(way[i][2], way[i + 1][2], a.distance_to(q) / maxf(a.distance_to(b), 0.01)))
	return best


func keeps_clear(x: float, z: float) -> bool:
	return d.homes.any(func(h): return Vector2(x - h.at[0], z - h.at[1]).length() < 7.0) or d.ways.any(func(s): return (s.get("bare", false) or s.get("ramp", false)) and _near(s.way, Vector2(x, z)).x < float(s.half) + 0.6)


# ------------------------------------------------------------------ building
func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	_sea = lv.get_node_or_null("Water")
	_goal = d.levels[0]
	SliceCountry.WATER = _goal
	for q: Dictionary in d.homes:
		_home(q)
	for b: Dictionary in d.get("bridges", []):
		_bridge(b)


func _wood(dark := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = lv._tex("dead_tree_trunk/textures/dead_tree_trunk_diff_1k.jpg")
	m.albedo_color = Color(0.74, 0.60, 0.50).darkened(dark)
	m.normal_enabled = true
	m.normal_texture = lv._tex("dead_tree_trunk/textures/dead_tree_trunk_nor_gl_1k.jpg")
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(1.4, 0.5, 1.4)
	m.roughness = 0.6
	m.vertex_color_use_as_albedo = true
	return m


func _mesh(st: SurfaceTool, m: Material, at := Vector3.ZERO, on_: Node3D = null) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = m
	n.set_meta("dressed", true)
	(on_ if on_ else self).add_child(n)
	n.position = at
	return n


## A house on posts over the water, with a deck of planks all round it.
func _home(q: Dictionary) -> void:
	var at := Vector3(q.at[0], float(q.deck), q.at[1])
	var turn := deg_to_rad(float(q.get("turn", 0.0)))
	var half := 4.1
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(q.id)
	for i in 17: # planks
		SliceBronze.block(st, Vector3(-half + (i + 0.5) * half * 2.0 / 17.0, -0.07, rng.randf_range(-0.08, 0.08)), Vector3(half / 17.0 - 0.015, 0.06, half), 0.0, rng.randf_range(0.65, 1.0), 0.015)
	for s in [-1.0, 0.0, 1.0]:
		SliceBronze.block(st, Vector3(0, -0.24, s * (half - 0.35)), Vector3(half, 0.12, 0.13), 0.0, 0.7, 0.03)
	var hub := Node3D.new()
	add_child(hub)
	hub.position = at
	hub.rotation.y = turn
	for x in [-1.0, 0.0, 1.0]:
		for z in [-1.0, 0.0, 1.0]:
			var c := Vector3(x * (half - 0.3), 0, z * (half - 0.3))
			var g := at + c.rotated(Vector3.UP, turn)
			var low := lv.height_at(g.x, g.z) - at.y - 0.6
			LEAN._tube(st, [c + Vector3(0, low, 0), c + Vector3(0, low * 0.5, 0), c + Vector3(0, 0.0, 0), c + Vector3(0, 0.75 if absf(x) + absf(z) > 1.5 else -0.1, 0)], [0.17, 0.15, 0.14, 0.11], 7, 0.08)
	_mesh(st, _wood(), Vector3.ZERO, hub)
	held.append(lv.world.add_box(Vector2(at.x, at.z), Vector2(half, half), turn, at.y - 0.35, at.y))
	var b := SliceBuildings.new()
	hub.add_child(b)
	var hut := (load(SliceBuildings.DIR + SliceBuildings._model("hut") + ".glb") as PackedScene).instantiate() as Node3D
	b.add_child(hut)
	b._dress(lv, hut, "hut")
	var top := 0.0
	for k in SliceBuildings.blocks("hut"):
		lv.world.add_box(Vector2(at.x, at.z) + Vector2(k[0], k[1]).rotated(-turn), Vector2(k[2], k[3]), turn, at.y, at.y + k[5])
		top = maxf(top, k[5])
	var seat := at + Vector3(q.seat[0], q.seat[1], q.seat[2]).rotated(Vector3.UP, turn) if q.has("seat") else at + Vector3(0, top, 0)
	var th := lv.loose.cargo("child", "Child", seat, 0.85)
	var k := {"d": q, "thing": th, "roof": seat, "safe": false, "raft": null, "box": null, "k": 0.0, "rope": null, "fig": null}
	kids.append(k)


## A plank bridge or a stone dam laid from a to b at one height; the land under it may lie deep.
func _bridge(b: Dictionary) -> void:
	var a := Vector2(b.a[0], b.a[1])
	var c := Vector2(b.b[0], b.b[1])
	var y: float = b.y
	var way := (c - a).normalized()
	var long := a.distance_to(c)
	var yaw := atan2(-way.y, way.x)
	var half: float = b.get("half", 1.1)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([a, c])
	var stone: bool = b.get("stone", false)
	if stone: # an old water channel on arches
		var n := maxi(1, roundi(long / 1.25))
		for i in n:
			var m := a + way * long * (i + 0.5) / n
			SliceBronze.block(st, Vector3(m.x, y - 0.22, m.y), Vector3(long / n * 0.5 - 0.01, 0.22, half + 0.25), yaw, rng.randf_range(0.72, 1.0))
			for s in [-1.0, 1.0]:
				if rng.randf() < 0.78: # its rim, here and there fallen away
					var e: Vector2 = m + way.orthogonal() * s * (half + 0.12)
					SliceBronze.block(st, Vector3(e.x, y + 0.13, e.y), Vector3(long / n * 0.5 - 0.02, 0.14, 0.16), yaw, rng.randf_range(0.8, 1.05))
		var piers := maxi(1, roundi(long / 6.0))
		var span := long / piers
		for i in piers + 1:
			var m := a + way * span * i
			var low := lv.height_at(m.x, m.y) - 0.8
			var r := low
			while r < y - 0.44:
				var up := minf(0.62, y - 0.44 - r)
				SliceBronze.block(st, Vector3(m.x, r + up * 0.5, m.y), Vector3(0.62, up * 0.5 - 0.006, half + 0.1), yaw, rng.randf_range(0.7, 1.0))
				r += up
		for i in piers: # the arch between two piers, stone by stone
			for j in 9:
				var t := PI * (j + 0.5) / 9.0
				var m := a + way * (span * (i + 0.5) - cos(t) * (span * 0.5 - 0.75))
				SliceBronze.block(st, Vector3(m.x, y - 0.44 - (1.0 - sin(t)) * (span * 0.40) - 0.24, m.y), Vector3(0.30, 0.30, half), yaw, rng.randf_range(0.75, 1.02))
		_mesh(st, SliceBronze.stone(lv))
	else:
		var n := roundi(long / 0.42)
		for i in n:
			var m := a + way * long * (i + 0.5) / n
			SliceBronze.block(st, Vector3(m.x, y - 0.05 + rng.randf_range(-0.015, 0.015), m.y), Vector3(0.19, 0.05, half + rng.randf_range(-0.08, 0.1)), yaw + rng.randf_range(-0.03, 0.03), rng.randf_range(0.62, 1.0), 0.012)
		for i in maxi(2, roundi(long / 4.0)) + 1:
			var m := a + way * minf(long, i * long / maxi(2, roundi(long / 4.0)))
			for s in [-1.0, 1.0]:
				var e: Vector2 = m + way.orthogonal() * s * (half + 0.05)
				var low := lv.height_at(e.x, e.y) - 0.6
				LEAN._tube(st, [Vector3(e.x, low, e.y), Vector3(e.x, (low + y) * 0.5, e.y), Vector3(e.x, y, e.y), Vector3(e.x, y + 0.7, e.y)], [0.12, 0.11, 0.10, 0.08], 7, 0.08)
		_mesh(st, _wood())
	held.append(lv.world.add_box((a + c) * 0.5, Vector2(long * 0.5, half), yaw, y - 0.42 if stone else y - 0.12, y))


# ------------------------------------------------------------------ the rafts
func _float_raft(k: Dictionary, still := false) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(k.d.id) + 3
	for i in 7:
		var x := -1.35 + i * 0.45
		var long := rng.randf_range(1.75, 2.2)
		LEAN._tube(st, [Vector3(x, -0.05, -long), Vector3(x + 0.03, -0.03, -0.6), Vector3(x, -0.05, 0.7), Vector3(x, -0.06, long)], [0.20, 0.23, 0.22, 0.18], 8, 0.09)
	for z in [-1.1, 1.05]:
		SliceBronze.block(st, Vector3(0, 0.2, z), Vector3(1.6, 0.06, 0.13), 0.06 * z, 0.8, 0.02)
	k.raft = Node3D.new()
	add_child(k.raft)
	_mesh(st, _wood(0.1), Vector3.ZERO, k.raft)
	var a := Vector2(k.d.raft[0], k.d.raft[1])
	var b := Vector2(k.d.raft[2], k.d.raft[3])
	k.raft.rotation.y = atan2(b.x - a.x, b.y - a.y)
	k.box = lv.world.add_box(a, Vector2(1.6, 2.0), k.raft.rotation.y, -9.0, -8.0)
	k.k = 0.0
	k.come = 1.0 if still else 0.0
	var rod := CylinderMesh.new()
	rod.top_radius = 0.035
	rod.bottom_radius = 0.035
	rod.height = 1.0
	rod.radial_segments = 6
	k.rope = MeshInstance3D.new()
	k.rope.mesh = rod
	k.rope.material_override = _wood(-0.1)
	add_child(k.rope)


func _tick_raft(k: Dictionary, dt: float) -> void:
	var a := Vector2(k.d.raft[0], k.d.raft[1])
	var b := Vector2(k.d.raft[2], k.d.raft[3])
	var h := lv.hero
	k.come = minf(1.0, k.come + dt / 4.0)
	var y := SliceCountry.WATER + 0.24
	var q: Vector2 = k.box.local(h.position).abs()
	var aboard: bool = q.x < 1.75 and q.y < 2.2 and absf(h.position.y - y) < 0.9 and h.mover.state in ["ground", "air"]
	var kid: Vector3 = Vector3(0, -99, 0) if k.safe else lv.loose.place_of(k.thing)
	var kq: Vector2 = k.box.local(kid).abs()
	var kid_on: bool = not k.safe and k.thing.state == "lies" and kq.x < 1.9 and kq.y < 2.4 and absf(kid.y - y) < 0.7 # he has set it down on the raft
	var carries: bool = aboard and (lv.loose.held == k.thing or kid_on)
	var pace := 0.0
	if carries and k.come >= 1.0:
		pace = 2.6
	elif not aboard and not k.safe and k.k > 0.0 and lv.loose.held != k.thing and not kid_on:
		pace = -4.0
	var was: Vector2 = k.box.c
	if pace > 0.0: # it runs aground where the land comes up to it
		var front := a.lerp(b, k.k) + (b - a).normalized() * 1.9
		if lv.height_at(front.x, front.y) > SliceCountry.WATER - 0.12:
			pace = 0.0
			k.ashore = true
	k.k = clampf(k.k + pace * dt / a.distance_to(b), 0.0, 1.0)
	var at := a.lerp(b, k.k)
	var in_from := (a - b).normalized().rotated(1.1) * 14.0 * (1.0 - smoothstep(0.0, 1.0, k.come)) # it drifts in with the flood
	at += in_from
	k.box.c = at
	k.box.y1 = y
	k.box.y0 = y - 0.5
	lv.world.moved(k.box)
	k.raft.position = Vector3(at.x, y - 0.22 + 0.04 * sin(lv.elapsed * 1.7), at.y)
	k.raft.rotation.z = 0.025 * sin(lv.elapsed * 1.3)
	if kid_on:
		k.thing.node.global_position += Vector3(at.x - was.x, 0, at.y - was.y)
	if aboard:
		h.mover.pos += Vector3(at.x - was.x, 0, at.y - was.y)
		h.position += Vector3(at.x - was.x, 0, at.y - was.y)
		if h.mover.state == "ground":
			h.mover.pos.y = y
	var hold := Vector3(d.safe[0], float(d.low) + 2.6, d.safe[1])
	if not d.puller.is_empty():
		hold = lv.ground(d.puller) + Vector3(0, 1.0, 0)
	var tie := Vector3(at.x, y + 0.1, at.y) + Vector3(b.x - a.x, 0, b.y - a.y).normalized() * 1.7
	k.rope.visible = k.come >= 1.0 and k.k < 0.99 and not k.get("ashore", false) and not k.safe
	if k.rope.visible:
		k.rope.position = (hold + tie) * 0.5
		k.rope.scale = Vector3(1, hold.distance_to(tie), 1)
		k.rope.basis = Basis(Quaternion(Vector3.UP, (hold - tie).normalized())) * Basis.from_scale(Vector3(1, hold.distance_to(tie), 1))
	if pace != 0.0 and randf() < dt * 14.0:
		SliceBits.of(lv).throw("drop", 3, k.raft.position + Vector3(randf_range(-1, 1), 0.1, randf_range(-1, 1)) * 1.6, {"spread": 60.0, "speed": [0.6, 2.0], "round": 0.4, "fall": 11.0, "life": [0.3, 0.6], "size": [0.03, 0.08], "colours": [Color(0.70, 0.56, 0.42)]})


# ------------------------------------------------------------------ every frame
func home(id_: String) -> Dictionary:
	for k in kids:
		if k.d.id == id_:
			return k
	return {}


## Can the way to this house still be waded with a child on one's arms?
func open_way(k: Dictionary) -> bool:
	return _goal - float(k.d.way) < WADES


func _set_stage(n: int) -> void:
	stage = n
	_goal = d.levels[mini(n, d.levels.size() - 1)]
	for k in kids:
		if not k.safe and not open_way(k) and k.raft == null and not k.d.raft.is_empty():
			_float_raft(k)


func begun() -> bool:
	return lv.story.holds(d.after)


func tick(dt: float) -> void:
	var h := lv.hero
	SliceCountry.WATER = move_toward(SliceCountry.WATER, _goal, RISE * dt)
	if _sea:
		_sea.position.y = SliceCountry.WATER
	var held: Dictionary = {}
	for k in kids:
		if k.raft:
			_tick_raft(k, dt)
		if k.safe:
			continue
		if lv.loose.held == k.thing:
			held = k
			if k.d.get("told", "") != "" and not k.get("heard", false): # what he says to this one when he lifts it up
				k.heard = true
				lv.hud.say(lv.hero.me.name, k.d.told, 7.0)
		var p: Vector3 = lv.loose.place_of(k.thing)
		if k.thing.state == "lies":
			if k.thing.t > 0.4 and p.y > float(d.low) and Vector2(p.x - d.safe[0], p.z - d.safe[1]).length() < d.safe[2]:
				_saved(k)
			elif p.y < SliceCountry.WATER + 0.02 and k.thing.t > 0.2: # it will not sit in the water: back up the roof
				lv.loose._rest(k.thing, k.roof)
	SliceCountry.drag = Vector3.ZERO
	_told -= dt
	if not held.is_empty():
		_quiet = 0.0
		var deep := SliceCountry.WATER - h.mover.pos.y
		if deep < WADES and h.mover.state == "ground":
			_dry = h.mover.pos
		elif deep >= WADES or h.mover.state == "swim":
			if _dry != Vector3.INF:
				h.mover.place(Vector3(_dry.x, maxf(_dry.y, lv.world.floor_at(_dry + Vector3(0, 0.5, 0), 0.6, false).y), _dry.z))
				h.position = h.mover.pos
			if _told <= 0.0:
				_told = 8.0
				lv.hud.say("Angada", "Hold on. It's too deep to carry you through here.", 3.0)
		if Vector2(h.position.x - d.safe[0], h.position.z - d.safe[1]).length() < d.safe[2] and h.position.y > float(d.low):
			lv.tip = "[s_interact]  Set the child down"
	else:
		_dry = Vector3.INF
		if h.mover.state == "swim":
			if sweeps(h.position) and _stood != Vector3.INF: # back to where he last stood
				var to := (_stood - h.position) * Vector3(1, 0, 1)
				SliceCountry.drag = to.normalized() * minf(7.0, to.length() * 2.0)
				if _told <= 0.0:
					_told = 14.0
					lv.hud.say("Angada", "The current is too strong. I'll never get across like this.", 3.0)
		elif h.mover.grounded() and h.position.y > SliceCountry.WATER - 0.3:
			_stood = h.position
	if not on and not kids.is_empty() and kids.all(func(k): return k.safe):
		finish()


func _saved(k: Dictionary) -> void:
	k.safe = true
	_count += 1
	lv.loose.all.erase(k.thing)
	var n := SliceProps.make("child", true) # sits down with the old man, by the fire
	add_child(n)
	var a := TAU * (_count / 3.0) + 0.6
	var at := Vector3(d.safe[0] + cos(a) * 1.9, 0, d.safe[1] + sin(a) * 1.9)
	n.position = lv.ground([at.x, at.z]) + Vector3(0, 0.1, 0)
	n.rotation.y = atan2(d.safe[0] - at.x, d.safe[1] - at.z)
	k.fig = n
	if is_instance_valid(k.thing.node):
		k.thing.node.queue_free()
	lv.audio.tone("bell", -8.0, 0.9 + _count * 0.06)
	if _count - 1 < d.says.size():
		var l: Array = d.says[_count - 1]
		lv.hud.say(l[0], l[1], 4.5)
	_set_stage(_count)
	lv.progress.want()


## Here the flood runs so fast that nobody swims across it.
func sweeps(p: Vector3) -> bool:
	if lv.height_at(p.x, p.z) > SliceCountry.WATER - 0.2:
		return false
	return d.rapids.any(func(r): return Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(r[0], r[1]), Vector2(r[2], r[3])).distance_to(Vector2(p.x, p.z)) < r[4])


func gift_spots(_what: String) -> Array:
	return []


func sign_at() -> Vector3:
	if lv.loose.held:
		return lv.ground([d.safe[0], d.safe[1]]) + Vector3(0, 2.4, 0)
	var best := Vector3.INF
	for k in kids:
		if not k.safe and (best == Vector3.INF or k.roof.distance_to(lv.hero.position) < best.distance_to(lv.hero.position)):
			best = k.roof
	return best + Vector3(0, 1.4, 0) if best != Vector3.INF else lv.ground([d.safe[0], d.safe[1]])


func memory() -> Dictionary:
	return {"on": on, "safe": kids.filter(func(k): return k.safe).map(func(k): return k.d.id)}


func recall(m: Dictionary) -> void:
	for id_ in m.get("safe", []):
		var k := home(id_)
		if not k.is_empty() and not k.safe:
			_saved(k)
	SliceCountry.WATER = _goal
	on = m.get("on", false)


func again() -> void:
	for k in kids:
		if not k.safe:
			lv.loose._rest(k.thing, k.roof)


const LEAN := preload("res://slice/extras/leaning_tree.gd")
