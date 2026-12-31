extends SliceExtra
## The Falling Water: bowls worn into a dead cliff. Rain fills a bowl, it runs over its lip and down the face, and where
## water runs down, the dead vines on the rock wake: there he can climb. Everywhere else the rock breaks off in his hand.
##   bowls: {"id", "at", "r", "deep", "holds": seconds a cracked one stays full (-1: for good), "opens"}
##   lips:  {"id", "from": [bowls], "needs": how many of them must run, "over": [x, z] at the edge, "foot": [x, z],
##           "fills": bowl below, "wide", "vines", "plug": a boulder shuts it, and dead roots lie under it; "plug_on": it
##           lies in the groove from this bowl instead, and shuts only that one; "opens"}
##   bare:  [[x, z, r]]: no plant grows there (a scene is played, and tufts would stand before the picture)
## A bowl runs over the first of its lips that is not shut. Whatever he does, nothing can be spoilt: water sinks, vines dry.

const BOWL := {"id": "", "at": [0, 0], "r": 3.0, "deep": 0.95, "holds": -1.0, "opens": []}
const LIP := {"id": "", "from": [], "needs": 1, "over": [0, 0], "foot": [0, 0], "fills": "", "wide": 1.6, "vines": true, "plug": false, "plug_on": "", "opens": []}
const FILLS := 2.6 ## seconds of rain that fill a bowl
const FEEDS := 3.5 ## and of water from another one
const WAKES := 2.0 ## seconds until the vines of a face are awake
const LOW := 3.4 ## rain that falls straight on dead vines wakes them only so high
const LOW_SECS := 5.0

var bowls := {}
var lips := {}
var free := false ## the river is back: every rock holds
var life: SliceLife
var stone: Material
var _hum := 0.0


func first() -> Dictionary:
	return {"bowls": [], "lips": [], "dries": 20.0, "all": true, "bare": []}


# ------------------------------------------------------------------ the shape of the rock
func shape(w: SliceWorld) -> void:
	for q in d.bowls:
		var b := SlicePlan.filled(q, BOWL)
		b.merge({"level": 0.0, "wet": 0.0, "t": 0.0, "fed": false, "runs": false, "y": w.height(b.at[0], b.at[1])}, true)
		b.c = Vector2(b.at[0], b.at[1])
		bowls[b.id] = b
	for q in d.lips:
		var l := SlicePlan.filled(q, LIP)
		_find_edge(w, l)
		lips[l.id] = l
	for b in bowls.values():
		_dig(w, b)
	for l in lips.values():
		var r: float = 3.0 if l.fills == "" else 1.5 if l.wide < 1.4 else 2.1 # where water falls it wears a pool
		var c: Vector2 = l.base + Vector2(l.out.x, l.out.z) * (r * 0.62)
		l.hollow = {"c": c, "r": r, "deep": 1.0 if l.fills == "" else 0.7, "y": w.height(c.x, c.y)}
		_dig(w, l.hollow)
	for l in lips.values():
		var out := Vector2(l.out.x, l.out.z)
		var room := INF
		for id_ in l.from:
			room = minf(room, (l.edge - bowls[id_].c).dot(out) - bowls[id_].r * 0.86 if absf((l.edge - bowls[id_].c).dot(out.orthogonal())) < bowls[id_].r else INF)
		l.back = clampf(room - 0.2, 1.2, 1.3 if l.wide < 1.4 else 2.2)
		l.bend = l.edge - out * clampf(room, float(l.back) + 0.2, float(l.back) + 0.9) # here the brooks turn to the edge
		for id_ in l.from:
			_groove(w, bowls[id_].c, l.bend, bowls[id_].y, bowls[id_].r * 0.6)
		_groove(w, l.bend, l.edge + out, l.top_y, 0.0, 0.80, l.wide * 0.65)
		if l.fills != "":
			_groove(w, l.hollow.c, bowls[l.fills].c, l.base_y, 0.0)


## Where along the line from `over` to `foot` the rock falls away, and where it ends.
func _find_edge(w: SliceWorld, l: Dictionary) -> void:
	var a := Vector2(l.over[0], l.over[1])
	var b := Vector2(l.foot[0], l.foot[1])
	var out := (b - a).normalized()
	var far := a.distance_to(b) + 5.0
	var p := a - out * 3.0
	var top: float = w.height(p.x, p.y)
	l.edge = a
	l.base = b
	var found := false
	var k := 0.0
	while k < far:
		var q := a + out * (k - 3.0)
		if not found and w.height(q.x, q.y) < top - 0.8:
			found = true
			l.edge = q - out * 0.6
		elif found and w.height(q.x, q.y) - w.height(q.x + out.x, q.y + out.y) < 0.5:
			l.base = q + out * 0.4
			break
		k += 0.25
	l.out = Vector3(out.x, 0, out.y)
	l.side = l.out.cross(Vector3.UP)
	l.top_y = w.height(l.edge.x - out.x, l.edge.y - out.y)
	l.base_y = w.height(l.base.x, l.base.y)
	l.merge({"life": 0.0, "low": 0.0, "wet": 0.0, "flows": 0, "runs": false, "open": not l.plug or l.plug_on != "", "clear": not l.plug, "roots": 0.0, "woke": false}, true)


func _dig(w: SliceWorld, b: Dictionary) -> void:
	var r: float = b.r
	var row := w.wide + 1
	for j in range(int(b.c.y - r) - 3 - w.z0, int(b.c.y + r) + 4 - w.z0):
		for i in range(int(b.c.x - r) - 3 - w.x0, int(b.c.x + r) + 4 - w.x0):
			var v: Vector2 = Vector2(w.x0 + i, w.z0 + j) - (b.c as Vector2)
			var k := j * row + i
			var y := w.heights[k]
			if absf(y - b.y) > 1.6:
				continue
			var a := v.angle()
			var q := v.length() / (r * (1.0 + 0.10 * sin(a * 2.0 + b.c.x) + 0.06 * sin(a * 5.0)))
			var worn := lerpf(y, b.y, 1.0 - smoothstep(1.0, 1.7, q))
			worn += 0.22 * smoothstep(0.85, 1.05, q) * (1.0 - smoothstep(1.15, 1.5, q)) # a worn rim
			w.heights[k] = worn - float(b.deep) * (1.0 - smoothstep(0.45, 0.98, q))


func _groove(w: SliceWorld, a: Vector2, b: Vector2, y: float, from: float, deep := 0.42, half := 0.5) -> void:
	var row := w.wide + 1
	var lo := a.min(b) - Vector2(3, 3)
	var hi := a.max(b) + Vector2(3, 3)
	for j in range(int(lo.y) - w.z0, int(hi.y) + 1 - w.z0):
		for i in range(int(lo.x) - w.x0, int(hi.x) + 1 - w.x0):
			var p := Vector2(w.x0 + i, w.z0 + j)
			var k := j * row + i
			if absf(w.heights[k] - y) > 1.3 or p.distance_to(a) < from:
				continue
			var near := Geometry2D.get_closest_point_to_segment(p, a, b)
			w.heights[k] = minf(w.heights[k], lerpf(y - deep, w.heights[k], smoothstep(half, half + 1.2, p.distance_to(near))))


func keeps_clear(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	return d.bare.any(func(q): return p.distance_to(Vector2(q[0], q[1])) < q[2]) \
		or bowls.values().any(func(b): return p.distance_to(b.c) < b.r + 1.6) \
		or lips.values().any(func(l): return Geometry2D.get_closest_point_to_segment(p, l.edge - Vector2(l.out.x, l.out.z) * 3.0, l.base + Vector2(l.out.x, l.out.z) * 3.0).distance_to(p) < l.wide + 1.6)


func no_grass(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	return d.bare.any(func(q): return p.distance_to(Vector2(q[0], q[1])) < q[2]) \
		or bowls.values().any(func(b): return p.distance_to(b.c) < b.r * 1.12) \
		or lips.values().any(func(l): return p.distance_to(l.hollow.c) < l.hollow.r * 1.12 or Geometry2D.get_closest_point_to_segment(p, l.bend, l.base).distance_to(p) < l.wide * 0.65 + 0.8 \
			or l.from.any(func(i): return Geometry2D.get_closest_point_to_segment(p, bowls[i].c, l.bend).distance_to(p) < 1.0) \
			or l.fills != "" and Geometry2D.get_closest_point_to_segment(p, l.hollow.c, bowls[l.fills].c).distance_to(p) < 1.0)


# ------------------------------------------------------------------ building it
func begin() -> void:
	life = SliceLife.of(lv)
	stone = SliceBoulders.material(lv.ground_mask)
	for b in bowls.values():
		b.at3 = Vector3(b.c.x, b.y, b.c.y)
		b.pool = SliceWaterWork.pool(lv, b.at3, b.r * 1.25, b.y - b.deep + 0.02, b.y - 0.14, lips.values().filter(func(l): return b.id in l.from).map(func(l): return [l.bend, Vector2(l.out.x, l.out.z)]))
		var goes: Array = lips.values().filter(func(l): return b.id in l.from).map(func(l): return l.bend)
		goes += lips.values().filter(func(l): return l.fills == b.id).map(func(l): return l.hollow.c)
		SliceWaterWork.rim(lv, b.c, b.r, goes, hash(b.id), stone)
		if b.holds >= 0.0:
			_crack(b)
	for l in lips.values():
		_build_lip(l)


func _build_lip(l: Dictionary) -> void:
	l.top = Vector3(l.edge.x, l.top_y, l.edge.y)
	l.low_end = Vector3(l.base.x, l.base_y, l.base.y)
	l.high = l.top_y - l.base_y
	l.skin = SliceVines.skin(lv, Rect2(l.edge, Vector2.ZERO).expand(l.base).grow(l.wide + 5.0))
	# how far the fall must stand out so that no rock comes through its water, and none of its water leaves the rock
	var drop: float = l.top_y - 0.28 - (l.hollow.y - 0.18)
	var stands := 0.0
	for i in range(1, 18):
		var k := i / 20.0
		for s: float in [-0.4, 0.0, 0.4]:
			var rock := SliceVines.stands_out(l.skin, l.top + l.side * s * l.wide, l.out, l.top_y - 0.28 - drop * k)
			stands = maxf(stands, rock + 0.06 - 0.85 * sqrt(drop / 4.9) * sqrt(k))
	var lip: Vector3 = l.top + l.out * clampf(stands, 0.35, 1.5) - Vector3(0, 0.29, 0)
	l.sheet = SliceWater.fall(lip, l.out, drop, l.wide * 1.1, stone, l.back, true)
	lv.add_child(l.sheet)
	l.sheet.run = 0.0
	var mouth: MeshInstance3D = l.sheet.mouth
	mouth.set_meta("dressed", true)
	lv.world.add_lump(SliceWorld.measure_lump(mouth.mesh, Transform3D(mouth.global_basis, Vector3.ZERO)), Transform3D(Basis.IDENTITY, mouth.global_position))
	var faces: PackedVector3Array = l.skin.get_faces()
	faces.append_array(mouth.global_transform * mouth.mesh.get_faces())
	l.skin = TriangleMesh.new() # the vines grow over the worn rock too
	l.skin.create_from_faces(faces)
	l.runnels = {}
	for id_ in l.from:
		var c: Vector2 = bowls[id_].c
		var a: Vector2 = c + (l.bend - c).normalized() * bowls[id_].r * 0.86
		var to := Vector2(lip.x, lip.z) - Vector2(l.out.x, l.out.z) * (float(l.back) - 0.5)
		var way := _along_ground(a, l.bend) if a.distance_to(l.bend) > 0.6 else PackedVector3Array([Vector3(a.x, bowls[id_].y - 0.13, a.y)])
		way.append(Vector3(l.bend.x, lip.y + 0.16, l.bend.y).lerp(Vector3(to.x, lip.y + 0.14, to.y), 0.5))
		way.append(Vector3(to.x, lip.y + 0.10, to.y))
		l.runnels[id_] = SliceWaterWork.flow(lv, way, l.side, 1.7, false)
	var pts := PackedVector3Array()
	for i in range(0, 25): # the line of the fall: how long it takes, and where somebody climbs beside it
		var k := i / 24.0
		pts.append(lip + l.out * 0.85 * sqrt(drop / 4.9) * sqrt(k) - Vector3(0, drop * k, 0))
	l.fall = SliceWaterWork.flow(lv, pts, l.side, l.wide * 1.15, true)
	l.fall.hidden = true
	var on: Vector2 = l.hollow.c
	l.water = SliceWaterWork.pool(lv, Vector3(on.x, l.hollow.y, on.y), l.hollow.r * 1.25, l.hollow.y - l.hollow.deep + 0.05, l.hollow.y - 0.18)
	var leaves: Array = [l.base]
	if l.fills != "":
		var to: Vector2 = bowls[l.fills].c
		leaves.append(to)
		var way: Vector2 = (to - on).normalized()
		l.ends = SliceWaterWork.flow(lv, _along_ground(on + way * l.hollow.r * 0.8, to - way * bowls[l.fills].r * 0.75), l.side, 1.9, false)
	SliceWaterWork.rim(lv, on, l.hollow.r, leaves, hash(l.id), stone)
	if l.vines:
		l.green = SliceVines.new()
		lv.add_child(l.green)
		l.green.grow(lv, l.skin, l.top, l.out, l.side, l.wide, l.base_y, hash(l.id))
	if l.plug:
		_lay_plug(l)


func _along_ground(a: Vector2, b: Vector2) -> PackedVector3Array:
	var out := PackedVector3Array()
	var n := maxi(3, int(a.distance_to(b) / 0.5))
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		out.append(Vector3(p.x, lv.height_at(p.x, p.y) + 0.20, p.y))
	return out


## Through a cracked bowl one sees where the water will go: dark lines that run out from its middle.
func _crack(b: Dictionary) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(b.id)
	for i in 5:
		var a := TAU * (i + rng.randf_range(-0.25, 0.25)) / 5.0
		var p: Vector2 = b.c + Vector2.from_angle(a) * 0.2
		for s in 7:
			var q: Vector2 = p + Vector2.from_angle(a + rng.randf_range(-0.7, 0.7)) * b.r * 0.2
			var w := lerpf(0.11, 0.02, s / 6.0)
			var side := (q - p).normalized().orthogonal() * w
			var v := []
			for c in [p - side, p + side, q + side * 0.8, q - side * 0.8]:
				v.append(Vector3(c.x, lv.height_at(c.x, c.y) + 0.05, c.y))
			for k in [0, 1, 2, 0, 2, 3]:
				st.set_normal(Vector3.UP)
				st.add_vertex(v[k])
			p = q
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.035, 0.028, 0.022)
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	n.material_override = m
	n.set_meta("dressed", true)
	lv.add_child(n)


## The boulder that shuts a lip, and the dead roots under it.
func _lay_plug(l: Dictionary) -> void:
	var n := MeshInstance3D.new()
	n.mesh = SliceBoulders.models()[2]
	n.material_override = SliceBoulders.material(lv.ground_mask)
	lv.add_child(n)
	l.sits = l.top - l.out * 0.9 + Vector3(0, -0.5, 0)
	if l.plug_on != "":
		var mid: Vector2 = bowls[l.plug_on].c.lerp(l.edge, 0.56)
		l.sits = Vector3(mid.x, lv.height_at(mid.x, mid.y) - 0.2, mid.y)
	n.global_position = l.sits
	n.rotation.y = 1.1
	n.scale = Vector3.ONE * 1.25
	l.stone = n
	l.box = lv.world.add_box(Vector2(l.sits.x, l.sits.z), Vector2(1.15, 1.0), atan2(l.out.x, l.out.z), l.sits.y - 0.5, l.sits.y + 1.5)
	l.tangle = SliceVines.new()
	lv.add_child(l.tangle)
	l.tangle.tangle(l.sits, l.out, l.side, hash(l.id) + 5)


# ------------------------------------------------------------------ the question the climber asks
func rock_holds(p: Vector3) -> int:
	return 0 if free or not d.all else 1 if _lives(p) else -1


func all_open() -> void:
	free = true


func _lives(p: Vector3) -> bool:
	for l in lips.values():
		if not l.vines or p.y > l.top_y + 1.5 or p.y < l.base_y - 1.5:
			continue
		var v := Vector3(p.x - l.top.x, 0, p.z - l.top.z)
		if absf(v.dot(l.side)) > l.wide + 0.45:
			continue
		var u := v.dot(l.out)
		if u < -2.2 or u > l.edge.distance_to(l.base) + 1.4:
			continue
		if l.low > 0.35 and p.y < l.base_y + LOW:
			return true
		if l.life * 1.25 > clampf((l.top_y - p.y) / maxf(l.high, 1.0), 0.0, 1.0) and l.life > 0.3:
			return true
	return false


# ------------------------------------------------------------------ the rain
func gifted(what: String, at: Vector3, _dir: Vector3, reach: float) -> void:
	if what != "varuna":
		return
	var p := Vector2(at.x, at.z)
	var lost := true
	for b in bowls.values():
		if absf(at.y - b.y) < 2.6 and p.distance_to(b.c) < b.r * 0.55 + 2.0:
			b.wet = SliceDownpour.RAINS
			lost = false
	for l in lips.values():
		if l.plug and not l.clear and absf(at.y - l.sits.y) < 3.0 and p.distance_to(Vector2(l.sits.x, l.sits.z)) < reach - 0.6:
			l.woke = true
			lost = false
		if l.vines and Geometry2D.get_closest_point_to_segment(p, l.edge, l.base).distance_to(p) < l.wide + reach * 0.45 and at.y < l.top_y - 1.0:
			l.low_t = LOW_SECS
			lost = false
	if lost:
		life.wake(at, reach * 0.8, false, 0.7) # the cursed ground drinks it


func gift_spots(what: String) -> Array:
	if what != "varuna":
		return []
	var out := []
	for b in bowls.values():
		if b.level < 0.5 and b.wet <= 0.0 and absf(b.y - lv.hero.position.y) < 13.0:
			out.append(b.at3)
	for l in lips.values():
		if l.plug and not l.clear and not l.woke:
			out.append(l.sits)
	return out


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	for b in bowls.values():
		_tick_bowl(b, dt)
	for l in lips.values():
		_tick_lip(l, dt)


func _tick_bowl(b: Dictionary, dt: float) -> void:
	b.fed = lips.values().any(func(l): return l.fills == b.id and l.ends.there())
	var was: float = b.level
	b.wet = maxf(b.wet - dt, 0.0)
	if b.wet > 0.0 or b.fed:
		b.level = minf(b.level + dt / (FILLS if b.wet > 0.0 else FEEDS), 1.0)
		b.t = b.holds
	elif b.level > 0.0 and b.holds >= 0.0:
		b.t -= dt
		if b.t <= 0.0 or b.level < 1.0:
			b.level = maxf(b.level - dt / 2.2, 0.0)
	elif b.level > 0.0 and b.level < 1.0: # a drop in a sound bowl stays, but it does not run over
		pass
	b.pool.level = b.level
	b.runs = b.level >= 1.0 or b.runs and b.level > 0.55
	if was < 1.0 and b.level >= 1.0:
		life.wake(b.at3, b.r + 3.0)
		lv.audio.play_at("ward", b.at3, -6.0, 1.3)
	var to := ""
	for l in lips.values():
		if b.id in l.from and l.open and b.runs and to == "":
			to = l.id
	for l in lips.values():
		if b.id in l.from:
			l.runnels[b.id].run = 1.0 if (to == l.id or free and b.runs) and (l.plug_on != b.id or l.clear) else 0.0


func _tick_lip(l: Dictionary, dt: float) -> void:
	if l.woke and not l.clear:
		_push_plug(l, dt)
	var come: int = l.runnels.values().filter(func(r): return r.there()).size()
	if come > 0 and l.flows == 0 and come >= l.needs:
		life.wake_line(l.top, l.low_end, l.wide + 2.0)
	l.flows = come
	l.fall.run = 1.0 if come >= l.needs else 0.42 if come > 0 else 0.0
	var down: bool = l.fall.there()
	var shown: float = l.fall.whole()
	if shown != l.sheet.run:
		l.sheet.run = shown
	l.water.level = move_toward(l.water.level, 1.0 if down else 0.0, dt / (2.0 if down else 12.0))
	if l.has("ends"):
		l.ends.run = 1.0 if down and l.water.level > 0.7 else 0.0
	if down and not l.runs:
		life.wake(l.low_end + l.out * 1.5, l.wide + 3.0)
	l.runs = down
	if not l.vines:
		return
	if come >= l.needs and l.fall._shown > 0.35:
		l.wet = d.dries
		l.life = minf(l.life + dt / WAKES, 1.0)
	else:
		l.wet -= dt
		if l.wet <= 0.0 and not free:
			l.life = maxf(l.life - dt / 3.0, 0.0)
	l.low_t = maxf(l.get("low_t", 0.0) - dt, 0.0)
	l.low = move_toward(l.low, 1.0 if l.low_t > 0.0 else 0.0, dt * 0.9)
	l.green.show_life(1.0 if free else l.life, l.low * LOW / maxf(l.high, 1.0), smoothstep(5.0, 0.5, l.wet) if l.life > 0.0 and not l.runs and not free else 0.0)


## The roots wake, lift the boulder off its bed and push it over the edge.
func _push_plug(l: Dictionary, dt: float) -> void:
	l.roots += dt
	var t: float = l.roots
	l.tangle.show_life(clampf(t / 1.4, 0.0, 1.0), 0.0, 0.0)
	var n: MeshInstance3D = l.stone
	if t < 1.9:
		var k := smoothstep(0.7, 1.9, t)
		n.global_position = l.sits + l.out * 0.55 * k + Vector3(sin(t * 47.0) * 0.02 * k, 0.4 * k, 0)
		n.rotation = Vector3(0.0, 1.1, 0.0)
		n.rotate(l.side, -0.35 * k)
		if t > 1.0 and l.get("groans", 0) == 0:
			l.groans = 1
			lv.audio.play_at("slam", l.sits, -9.0, 0.5)
		return
	if not l.has("v"):
		l.v = l.out * 2.4 + Vector3(0, 0.8, 0) + l.side * 0.9
		lv.world.boxes.erase(l.box)
		l.box = null
	l.v.y -= 24.0 * dt
	n.global_position += l.v * dt
	n.rotate(l.side, -4.5 * dt)
	var floor_y: float = lv.height_at(n.global_position.x, n.global_position.z)
	if n.global_position.y < floor_y + 0.1 and l.v.y < 0.0:
		n.global_position.y = floor_y + 0.1
		var hard: float = -l.v.y
		if hard > 6.0:
			lv.audio.play_at("slam", n.global_position, 2.0, 0.65)
			lv.kick(0.35)
			lv.ground_impact(n.global_position, 1.0)
			for f in lv.demons.duplicate():
				if is_instance_valid(f) and not f.dead and f.position.distance_to(n.global_position) < 2.6:
					f.take_hit(60.0, l.top, 2.0, "down")
		l.v = Vector3(l.v.x * 0.55, hard * 0.22 if hard > 3.0 else 0.0, l.v.z * 0.55)
		if hard < 3.0:
			_plug_rests(l)


func _plug_rests(l: Dictionary) -> void:
	var p: Vector3 = l.stone.global_position
	l.open = true
	l.clear = true
	if l.box:
		lv.world.boxes.erase(l.box)
	l.box = lv.world.add_box(Vector2(p.x, p.z), Vector2(0.95, 0.95), atan2(l.out.x, l.out.z), p.y - 1.0, p.y + 1.25)
	lv.progress.want()


# ------------------------------------------------------------------ parts, save
func parts() -> Array:
	return bowls.values().map(func(b): return {"id": b.id, "opens": b.opens}) + lips.values().map(func(l): return {"id": l.id, "opens": l.opens})


## A bowl has done its part when it is full for good, a lip when its water has come down.
func has_done(part: String) -> bool:
	if bowls.has(part):
		return bowls[part].runs and (bowls[part].holds < 0.0 or bowls[part].fed)
	if lips.has(part):
		return lips[part].runs
	return super.has_done(part)


## The river is back: every bowl runs, the whole wall lives.
func all_wakes() -> void:
	free = true
	for b in bowls.values():
		b.holds = -1.0
		b.wet = 4.0
	var above := Vector3.ZERO
	var under := Vector3(0, INF, 0)
	for l in lips.values():
		l.woke = true
		above = l.top if l.top.y > above.y else above
		under = l.low_end if l.low_end.y < under.y else under
	life.wake_line(above, under + (under - above) * Vector3(0.3, 0, 0.3), 17.0, 5.0) # the green runs down the whole valley
	finish()


func again() -> void:
	pass


func memory() -> Dictionary:
	return {"on": on, "free": free, "full": bowls.values().filter(func(b): return b.level >= 1.0 and b.holds < 0.0).map(func(b): return b.id),
		"open": lips.values().filter(func(l): return l.plug and l.clear).map(func(l): return l.id), "life": life.memory()}


func recall(m: Dictionary) -> void:
	super.recall(m)
	free = m.get("free", false)
	life.recall(m.get("life", ""))
	for i in m.get("full", []):
		if bowls.has(i):
			bowls[i].level = 1.0
			bowls[i].runs = true
	for i in m.get("open", []):
		if lips.has(i) and not lips[i].clear:
			var l: Dictionary = lips[i]
			l.stone.global_position = l.low_end + l.out * 3.0 + l.side * 1.5
			l.stone.global_position.y = lv.height_at(l.stone.global_position.x, l.stone.global_position.z) + 0.1
			l.tangle.show_life(1.0, 0.0, 0.0)
			_plug_rests(l)


func report() -> String:
	return ", ".join(bowls.values().map(func(b): return "%s %.1f%s" % [b.id, b.level, " runs" if b.runs else ""])) + " | " \
		+ ", ".join(lips.values().map(func(l): return "%s fall %.2f green %.2f low %.2f%s" % [l.id, l.fall._shown, l.life, l.low, "" if l.clear else " shut"]))
