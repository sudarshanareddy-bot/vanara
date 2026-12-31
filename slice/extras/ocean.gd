class_name SliceOcean
extends SliceExtra
## Saagara's ocean in chapter 8. One button, three steps ("grown": {"ocean": 1 to 3}): 1 a wave that carries whatever
## floats, 2 a road through the sea that stands while he holds it, 3 a pillar of water that bears what lies there.
## The place he points to decides which of them comes; the wheel (or up and down on the pad) picks another.
## In the file: "floats" ({"kind": "stone", "raft", "wreck" or "shell", "at", "yaw", "size"}: bodies in slice/sea_things.gd), "tether" (metres from land after which the open sea carries him back).
## Other extras: of(lv), floats, heavies, and the signals.

signal waved(from: Vector3, dir: Vector3, far: float) ## a wave has set out
signal opened(from: Vector3, dir: Vector3, far: float)
signal shut(dir: Vector3) ## the road has closed, and the water ran this way
signal lifted(at: Vector3, high: float) ## a pillar stands at its full height
signal landed(f: Dictionary) ## something that floats has come to rest

const WAVE_FAR := 16.0
const WAVE_HALF := 2.6
const WAVE_PACE := 9.0
const ROAD_FAR := 38.0
const ROAD_HALF := 3.6
const HOLD := 30.0 ## seconds the road stands while he is in it,
const LEFT := 9.0 ## and once he is out
const LEAN := 5.0 ## seconds in which the walls tremble before they fall
const LIFT_R := 2.3
const LIFT_HIGH := 5.0
const LIFT_REACH := 15.0
const LIFT_STAY := 9.0
const FOAM := [Color(0.86, 0.95, 0.95), Color(0.60, 0.82, 0.84)]
const NAMES := {"wave": "Wave", "road": "Open the sea", "shut": "Let the sea close", "lift": "Raise the water"}

var floats: Array[Dictionary] = [] ## {id, kind, node, box, size, at: Vector3 (its middle at the water line), yaw, on: carried by, fixed}
var heavies: Array[Dictionary] = [] ## {at: Callable -> Vector3, r}: what lies too deep for a wave; pointing at it means a pillar
var guides: Array = [] ## extras that say where a wave may push what: steer(hero, dir), show_plan(), push(hero) (stones.gd)
var guide: SliceExtra ## the one that has something to say this time
var ways: Array[Dictionary] = [] ## roads that belong to the level: {id, a, b (at the two banks), when}; whoever points roughly along one opens exactly that one
var ours := {} ## the one he has just opened or points along: {id, at, dir}
var barred := "" ## not empty: something holds the road open, and this says what
var asks := "" ## what the level needs of the water just here ("wave", ...): comes before the guess, the wheel still changes it
var aiming := 0 ## above 0 while he aims a wave
var mode := "wave"
var pick := "" ## what the wheel has chosen; "" lets the place decide
var wave := {}
var road := {} ## {at, dir, far, left, was_in}
var pillar := {} ## {at, low, high, up, age, node, box, sinks}
var life: SliceSeaLife ## the living floor of the road
var _ride := {} ## the falling water carries him: {to}
var _t := 0.0


static func of(level: SliceLevel) -> SliceOcean:
	for x in level.extras:
		if x is SliceOcean:
			return x
	return null


func first() -> Dictionary:
	return {"floats": [], "tether": 0.0}


func step() -> int:
	return lv.gifts.grown("ocean")


func water() -> float:
	return SliceCountry.WATER


func begin() -> void:
	if lv.gifts is SlicePowers:
		(lv.gifts as SlicePowers).ways["ocean"] = self
	if step() > 1:
		SliceSeaLife.shapes()
	_froth() # made now, so that the first pillar does not stop the game
	for q: Dictionary in d.floats:
		add_float(q)


# ------------------------------------------------------------------ what floats
## q: {"id", "at": [x, z], "yaw", "size": [wide, high, long], "node" (a body of its own, its middle at 0)}
func add_float(q: Dictionary) -> Dictionary:
	var size := SliceRealm.vec(q.get("size", [2.4, 1.5, 2.4]))
	var node: Node3D = q.get("node")
	if node == null and SliceSeaThings.SIZES.has(q.get("kind", "")):
		size = SliceRealm.vec(q.get("size", SliceSeaThings.SIZES[q.kind]))
		node = SliceSeaThings.make(q.kind, size, int(q.get("look", floats.size() % 3)))
	elif node == null:
		var m := MeshInstance3D.new()
		m.mesh = SliceCauseway._block()
		m.scale = size
		m.material_override = SliceCauseway.stone(lv)
		node = Node3D.new()
		node.add_child(m)
	lv.add_child(node)
	var f := {"id": q.get("id", str(floats.size())), "kind": q.get("kind", "stone"), "node": node, "size": size,
		"at": Vector3(q.at[0], water(), q.at[1]), "yaw": deg_to_rad(q.get("yaw", 0.0)), "fixed": false, "vel": Vector3.ZERO, "bob": randf() * TAU, "up": 0.0}
	f.home = f.at
	f.box = lv.world.add_box(Vector2(f.at.x, f.at.z), Vector2(size.x, size.z) * 0.46, f.yaw, water() - size.y, water())
	floats.append(f)
	_place(f, 0.0)
	return f


func drop_float(f: Dictionary) -> void:
	floats.erase(f)
	lv.world.boxes.erase(f.box)
	f.node.queue_free()


func float_of(name_: String) -> Dictionary:
	for f in floats:
		if f.id == name_:
			return f
	return {}


## Moves it, and him if he stands on it.
func _place(f: Dictionary, dt: float) -> void:
	var b: SliceWorld.Box = f.box
	var h := lv.hero
	var on := false
	var before := Vector3(b.c.x, b.y1, b.c.y)
	if h and dt > 0.0:
		var q: Vector2 = b.local(h.position).abs()
		on = q.x < b.h.x + 0.3 and q.y < b.h.y + 0.3 and absf(h.position.y - b.y1) < 0.35 and h.mover.state == "ground"
	var bob: float = 0.0 if f.fixed else 0.05 * sin(_t * 1.3 + f.bob)
	f.at.y = water()
	b.y1 = f.at.y + f.size.y * 0.36 + bob + f.up
	b.y0 = b.y1 - f.size.y
	b.c = Vector2(f.at.x, f.at.z)
	lv.world.moved(b)
	f.node.position = Vector3(f.at.x, b.y1 - f.size.y * 0.5, f.at.z)
	f.node.rotation = Vector3(bob * 0.5, f.yaw, 0.0 if f.fixed else 0.03 * sin(_t * 0.9 + f.bob * 2.0))
	if on:
		var by := Vector3(b.c.x, b.y1, b.c.y) - before
		h.mover.pos += by
		h.position += by


## Can it lie here? Land, walls and whatever else floats are in its way.
func _free_at(f: Dictionary, p: Vector3) -> bool:
	var r: float = minf(f.size.x, f.size.z) * 0.42
	for a in 8:
		var q := p + Vector3(sin(a * PI / 4), 0, cos(a * PI / 4)) * r
		if lv.height_at(q.x, q.z) > water() - 0.35:
			return false
	for b: SliceWorld.Box in lv.world.near_boxes(p):
		if b == f.box or b.y1 < water() - 0.6 or b.y0 > water() + 1.5 or not pillar.is_empty() and b == pillar.box:
			continue
		var q: Vector2 = b.local(p).abs()
		if q.x < b.h.x + r and q.y < b.h.y + r:
			return false
	return true


# ------------------------------------------------------------------ the button
func own_span() -> float:
	return [WAVE_FAR, ROAD_FAR, ROAD_FAR][clampi(step(), 1, 3) - 1]


func own_spots() -> Array:
	return []


func near_sea(p: Vector3, dir := Vector3.ZERO, far := 3.5) -> bool:
	if lv.sea == null:
		return false
	for k in 8:
		var q := p + dir * far * k / 7.0
		if lv.height_at(q.x, q.z) < water() - 0.25:
			return true
	return false


func own_plan(h: SliceHero) -> bool:
	if step() < 1:
		return false
	var pw := lv.gifts as SlicePowers
	var s := step()
	if s > 1 and pw.aim.on:
		var turn := int(Input.is_action_just_pressed("s_pick_up") or Input.is_action_just_pressed("s_prev")) - int(Input.is_action_just_pressed("s_pick_down") or Input.is_action_just_pressed("s_next"))
		if turn != 0:
			var all := ["wave", "shut" if not road.is_empty() else "road", "lift"].slice(0, s)
			pick = all[posmod(all.find(mode) + turn, all.size())]
			lv.audio.play("click", -10.0)
	elif not pw.aim.on:
		pick = ""
	pw.aim.point(ROAD_FAR, 0.0)
	var a := pw.aim
	guide = null
	for g in guides:
		var says: Dictionary = g.steer(h, a.dir) if pick in ["", "wave"] else {}
		if not says.is_empty():
			mode = "wave"
			guide = g
			a.ok = says.ok
			pw.why = says.why
			a.prey = []
			return true
	mode = pick if pick != "" and not (pick == "shut" and road.is_empty()) and not (pick == "road" and not road.is_empty()) else _guess(a, h)
	match mode:
		"lift":
			a.point(LIFT_REACH, 0.0)
			a.ok = near_sea(a.spot) or _in_road(a.spot)
			pw.why = "The water can only rise where there is water"
		"shut":
			a.ok = barred == ""
			pw.why = barred
		"road":
			ours = own_way(h, a.dir)
			if not ours.is_empty():
				a.dir = ours.dir
				a.ok = true
				return true
			var from := _road_from(h, a.dir)
			a.ok = from != Vector3.INF and not _crosses(from, a.dir)
			pw.why = "Stand at the water's edge and point out to sea" if from == Vector3.INF else "The sea does not open there yet"
		"wave":
			a.point(WAVE_FAR, 0.0)
			a.ok = near_sea(h.position, a.dir, WAVE_FAR * 0.6)
			pw.why = "Only by the sea: Saagara must hear you"
			a.prey = _in_lane(h.position, a.dir, WAVE_FAR)
	return true


func _guess(a: SliceAim, h: SliceHero) -> String:
	var s := step()
	if asks != "":
		return asks
	if s > 2:
		if Vector2(a.spot.x - h.position.x, a.spot.z - h.position.z).length() < 1.8 and near_sea(h.position) :
			return "lift"
		for q in heavies:
			if q.get("floor", false) and not _in_road(h.position):
				continue
			if Vector2(q.at.call().x - a.spot.x, q.at.call().z - a.spot.z).length() < q.r + 1.2 and h.position.distance_to(q.at.call()) < LIFT_REACH + 2.0:
				return "lift"
	if not road.is_empty():
		return "shut"
	if s > 1 and _in_lane(h.position, a.dir, WAVE_FAR).is_empty() and _floats_in(h.position, a.dir, WAVE_FAR).is_empty() and (_road_from(h, a.dir) != Vector3.INF or not own_way(h, a.dir).is_empty()):
		return "road"
	return "wave"


func own_show(h: SliceHero) -> void:
	var a := (lv.gifts as SlicePowers).aim
	aiming = 3
	_say_buttons(a)
	if guide:
		var q: Dictionary = guide._plan
		a.area("lane", h.position, {"far": 5.0, "wide": WAVE_HALF * 2.0}, Vector3(q.way.x, 0, q.way.y) if q.has("way") else a.dir)
		guide.show_plan()
		return
	match mode:
		"lift":
			a.area("ring", a.spot, {"far": LIFT_R})
		"road":
			a.area("lane", h.position, {"far": ROAD_FAR if a.ok else 8.0, "wide": ROAD_HALF * 2.0}, a.dir)
		"shut":
			var way := _shut_way(a.dir)
			a.area("lane", road.at if way.dot(road.dir) > 0.0 else road.at + road.dir * road.far, {"far": road.far, "wide": ROAD_HALF * 2.0}, way)
		_:
			a.area("lane", h.position, {"far": WAVE_FAR, "wide": WAVE_HALF * 2.0}, a.dir)


## While he aims, the foot of the screen says what the water will do and with which button; or why it will not.
func _say_buttons(a: SliceAim) -> void:
	var pw := lv.gifts as SlicePowers
	lv.tip = ("Let go of [s_gift]" if SliceKeys.pad else "[s_attack]") + "  " + NAMES[mode] if a.ok else str(pw.why)
	if step() > 1 and guide == null and barred == "":
		lv.tip += "        %s  Change" % ("[s_pick_up] [s_pick_down]" if SliceKeys.pad else "[wheel]")


## A level leads him by the hand: the goal of this step says what comes next, and close to `at` the button for it stands on the screen.
func lead(id_: String, goal: String, at: Vector3, tip := "", reach := 12.0) -> void:
	for m in lv.missions:
		if m.id == id_ and not m.done:
			m.d.goal = goal
	if tip == "" or (lv.gifts as SlicePowers).aim.on or lv.hero.dead or not _ride.is_empty():
		return
	if ((lv.hero.position - at) * Vector3(1, 0, 1)).length() < reach:
		lv.tip = tip


## The button of the power, with what it is to do now.
static func with_gift(does: String) -> String:
	return ("Hold [s_gift]  " if SliceKeys.pad else "[s_gift]  ") + does


## The end of one of the level's roads that lies nearest to him: {at, dir}.
func way_end(id_: String) -> Dictionary:
	var best := {}
	for w in ways:
		if w.id == id_:
			for e in w.ends:
				if best.is_empty() or e.at.distance_to(lv.hero.position) < best.at.distance_to(lv.hero.position):
					best = e
	return best


func own_cast(h: SliceHero) -> bool:
	var pw := lv.gifts as SlicePowers
	pw.wait["ocean"] = 1.2
	if pw.news != null:
		pw.news.used(mode)
	if guide:
		guide.push(h)
		pw.used.emit("ocean", h.position, pw.aim.dir, WAVE_FAR)
		return true
	match mode:
		"lift": raise(pw.aim.spot)
		"road": open(ours.at if not ours.is_empty() else _road_from(h, pw.aim.dir), pw.aim.dir)
		"shut": close(_shut_way(pw.aim.dir))
		_: send(h.position, pw.aim.dir)
	pw.used.emit("ocean", h.position, pw.aim.dir, WAVE_FAR)
	pick = ""
	return true


# ------------------------------------------------------------------ one: the wave
func _in_lane(from: Vector3, dir: Vector3, far: float) -> Array:
	var side := dir.cross(Vector3.UP)
	return lv.demons.filter(func(x):
		var to: Vector3 = x.position - from if is_instance_valid(x) else Vector3.INF
		return is_instance_valid(x) and not x.dead and x.visible and to.dot(dir) > -0.5 and to.dot(dir) < far and absf(to.dot(side)) < WAVE_HALF + x.radius and to.y < 3.5)


func _floats_in(from: Vector3, dir: Vector3, far: float) -> Array:
	var side := dir.cross(Vector3.UP)
	return floats.filter(func(f):
		var to: Vector3 = f.at - from
		return not f.fixed and to.dot(dir) > -1.8 and to.dot(dir) < far and absf(to.dot(side)) < WAVE_HALF + 0.4)


func send(from: Vector3, dir: Vector3, far := WAVE_FAR, big := 1.0) -> void:
	_end_wave()
	wave = {"from": from, "dir": dir, "far": far, "at": -1.2, "t": 0.0, "node": SliceGlory.roller(lv, WAVE_HALF * 2.4 * big), "hit": {}, "took": [], "spray": 0.0}
	wave.node.rotation.y = atan2(dir.x, dir.z)
	lv.audio.play_at("slam", from, -3.0, 0.5)
	waved.emit(from, dir, far)


func _tick_wave(dt: float) -> void:
	if wave.is_empty():
		return
	var q := wave
	q.t += dt
	var before: float = q.at
	if q.at < q.far:
		q.at = minf(q.at + WAVE_PACE * dt * smoothstep(-0.1, 0.35, q.t), q.far)
	else:
		q.ebb = q.get("ebb", 0.0) + dt
	var p: Vector3 = q.from + q.dir * q.at
	var ground := lv.height_at(p.x, p.z)
	if ground > water() + 2.4 and q.at < q.far: # it cannot run up a hill
		q.far = q.at
	q.node.global_position = Vector3(p.x, maxf(ground, water()) - 0.15, p.z)
	SliceGodFx.sea_level(q.node, 1.0 if q.at < q.far else -q.get("ebb", 0.0) * 1.1, q.t + 0.15)
	q.spray -= dt
	if q.spray <= 0.0 and q.at < q.far:
		q.spray = 0.07
		var side: Vector3 = q.dir.cross(Vector3.UP)
		for i in 2:
			SliceBits.of(lv).throw("drop", 6, q.node.global_position + side * randf_range(-1, 1) * WAVE_HALF + Vector3(0, 1.4, 0), {"dir": q.dir + Vector3.UP, "spread": 34.0, "speed": [2.0, 6.0], "round": 0.7, "fall": 13.0, "life": [0.4, 0.9], "size": [0.05, 0.13], "long": 0.8, "colours": FOAM})
	for f in _floats_in(q.from, q.dir, q.at + 1.0):
		if not f in q.took and not f.get("held", false):
			q.took.append(f)
	var by: float = q.at - before
	for f in q.took:
		if f.fixed or f.get("held", false) or by <= 0.0:
			continue
		if (f.at - q.from).dot(q.dir) > q.at + 1.0: # not there yet
			continue
		var to: Vector3 = f.at + q.dir * by
		if _free_at(f, to):
			f.at = to
			f.went = true
		else:
			f.stopped = true
	var pw := lv.gifts as SlicePowers
	for x in _in_lane(q.from, q.dir, q.at + 1.2):
		if not q.hit.has(x):
			q.hit[x] = true
			if pw:
				pw._free(x)
				pw._blow(x, 22.0, x.position - q.dir, 2.0, "" if x is SliceBoss else "down", 25.0)
		if pw and pw._alive(x) and not x is SliceBoss and q.at < q.far:
			pw._carry(x, q.dir, q.at + 0.7 - (x.position - q.from).dot(q.dir), WAVE_PACE, dt)
	if q.get("ebb", 0.0) > 0.9:
		_end_wave()


func _end_wave() -> void:
	if wave.is_empty():
		return
	var took: Array = wave.took
	if is_instance_valid(wave.node):
		wave.node.queue_free()
	wave = {}
	for f in took:
		if f.get("went", false):
			f.went = false
			landed.emit(f)


# ------------------------------------------------------------------ two: the held tide
## Where a road out to sea would begin, INF if none can.
func _road_from(h: SliceHero, dir: Vector3) -> Vector3:
	if not road.is_empty() or lv.sea == null:
		return Vector3.INF
	var p := h.position
	for k in 13: # down to the water's edge
		var q := p + dir * k * 0.5
		if lv.height_at(q.x, q.z) < water() - 0.1:
			for m in [6.0, 9.0, 12.0]: # and there must be some depth to open
				var r: Vector3 = q + dir * m
				if lv.height_at(r.x, r.z) > water() - 1.0:
					return Vector3.INF
			return Vector3(q.x, water(), q.z) - dir * 0.6
	return Vector3.INF


## a and b lie on the two banks (or b out in the sea); the road begins where each bank meets the water.
func add_way(id_: String, a: Vector3, b: Vector3, when: Array = []) -> Dictionary:
	var ends := []
	for q in [[a, b], [b, a]]:
		var dir: Vector3 = ((q[1] - q[0]) * Vector3(1, 0, 1)).normalized()
		var p: Vector3 = q[0]
		if lv.height_at(p.x, p.z) > water():
			for k in 80:
				if lv.height_at(p.x, p.z) < water() - 0.1:
					break
				p += dir * 0.4
			ends.append({"at": Vector3(p.x, water(), p.z) - dir * 0.6, "dir": dir})
	var w := {"id": id_, "ends": ends, "when": when}
	ways.append(w)
	return w


func own_way(h: SliceHero, dir: Vector3) -> Dictionary:
	if not road.is_empty():
		return {}
	var best := {}
	var most := -INF
	for w in ways:
		if not lv.story.holds(w.when) or w.has("ok") and not w.ok.call():
			continue
		for e in w.ends:
			var off: Vector3 = (h.position - e.at) * Vector3(1, 0, 1)
			var fits: float = dir.dot(e.dir) - off.length() / 30.0
			if off.length() < 9.0 and dir.dot(e.dir) > 0.86 and fits > most:
				most = fits
				best = {"id": w.id, "at": e.at, "dir": e.dir}
	return best


## Only the level's own roads lead from one bank to another.
func _crosses(from: Vector3, dir: Vector3) -> bool:
	if ways.is_empty():
		return false
	for m in range(10, int(ROAD_FAR) + 4):
		var q := from + dir * m
		if lv.height_at(q.x, q.z) > water() - 0.4:
			return true
	return false


func open(from: Vector3, dir: Vector3, far := ROAD_FAR) -> void:
	var to := 6.0
	while to < far: # it ends where the land begins again
		var q := from + dir * (to + 2.0)
		if lv.height_at(q.x, q.z) > water() - 0.4:
			to += 3.0
			break
		to += 1.0
	road = {"at": from, "dir": dir, "far": to, "left": HOLD, "in": false}
	lv.sea.part(from, dir, to, 9999.0, ROAD_HALF)
	if is_instance_valid(life):
		life.queue_free()
	life = SliceSeaLife.new(lv, from, dir, to, ROAD_HALF)
	lv.add_child(life)
	lv.kick(0.35)
	lv.audio.play_at("slam", from, 1.0, 0.35)
	opened.emit(from, dir, to)


## Something on the sea floor keeps it open for him (a conch stone).
func hold(secs := HOLD) -> void:
	if not road.is_empty():
		road.left = maxf(road.left, secs)


func _in_road(p: Vector3) -> bool:
	return not road.is_empty() and lv.sea.dry(p.x, p.z)


func along(p: Vector3) -> float:
	return (p - road.at).dot(road.dir) if not road.is_empty() else 0.0


func _shut_way(dir: Vector3) -> Vector3:
	return road.dir if road.is_empty() or dir.dot(road.dir) >= 0.0 else -road.dir


## It falls together, and the water runs this way: with it goes whatever was freed on its floor, and he.
func close(way: Vector3) -> void:
	if road.is_empty():
		return
	var home := way.dot(road.dir) < 0.0
	lv.sea.shut_from_end = home
	lv.sea.lane.stay = lv.sea.lane.age
	if _in_road(lv.hero.position) and lv.hero.position.y < water():
		var end: Vector3 = road.at - road.dir * 2.5 if home else road.at + road.dir * (road.far + 1.0)
		if not home and lv.height_at(end.x, end.z) < water() - 1.0: # nothing to stand on out there: he only comes up
			end = lv.hero.position
		_ride = {"to": end, "t": 0.0, "wait": (road.far - along(lv.hero.position) if home else along(lv.hero.position)) / 9.0}
	lv.audio.play_at("slam", lv.hero.position, 2.0, 0.45)
	lv.kick(0.3)
	var was := road
	road = {}
	ours = {}
	barred = ""
	if is_instance_valid(life):
		life.drown(was.far / 9.0 + 1.0)
	shut.emit(-was.dir if home else was.dir)


func _tick_road(dt: float) -> void:
	if not road.is_empty():
		var in_it := _in_road(lv.hero.position)
		if road["in"] and not in_it:
			road.left = minf(road.left, LEFT)
		road["in"] = in_it
		road.left -= dt
		var lean := 1.0 - clampf(road.left / LEAN, 0.0, 1.0)
		lv.sea.half = ROAD_HALF * (1.0 - 0.28 * lean + 0.03 * lean * sin(_t * 17.0))
		if lean > 0.0 and in_it:
			lv.kick(0.05 * lean)
		if in_it: # the walls are water, he cannot go through them
			var off: Vector3 = lv.hero.position - road.at
			var side: Vector3 = (road.dir as Vector3).cross(Vector3.UP)
			var room: float = lv.sea.gap(off.dot(road.dir)) - 0.95
			var over: float = absf(off.dot(side)) - room
			if over > 0.0 and lv.hero.position.y < water():
				lv.hero.mover.shove(-side * signf(off.dot(side)) * over)
		if road.left <= 0.0 and barred == "":
			close(-road.dir)
	if not _ride.is_empty():
		_ride.t += dt
		if _ride.t < _ride.wait:
			return
		var m := lv.hero.mover
		var to: Vector3 = _ride.to
		var flat := (to - m.pos) * Vector3(1, 0, 1)
		var top := maxf(water() - 0.5, lv.height_at(m.pos.x, m.pos.z))
		if flat.length() < 0.6 or _ride.t > _ride.wait + 8.0:
			if lv.height_at(to.x, to.z) > water() - 0.6:
				lv.stand_at(lv.ground([to.x, to.z]))
			_ride = {}
			return
		m.pos += flat.normalized() * minf(12.0 * dt, flat.length())
		m.pos.y = move_toward(m.pos.y, top, 9.0 * dt)
		m.vel = Vector3.ZERO
		lv.hero.position = m.pos
		if randf() < dt * 30.0:
			SliceBits.of(lv).throw("drop", 5, m.pos + Vector3(0, 0.8, 0), {"dir": flat.normalized() + Vector3.UP, "spread": 50.0, "speed": [2.0, 5.0], "fall": 13.0, "life": [0.4, 0.9], "size": [0.05, 0.13], "colours": FOAM})


# ------------------------------------------------------------------ three: the sea that lifts
static func _pillar_mesh() -> ArrayMesh:
	const N := 40
	const V := 36
	var pos := PackedVector3Array()
	var nor := PackedVector3Array()
	var uv := PackedVector2Array()
	for j in V:
		for i in N:
			pos.append(Vector3.ZERO)
			nor.append(Vector3.UP)
			uv.append(Vector2(float(i) / (N - 1), float(j) / (V - 1)))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = nor
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = SliceSea._weave(N, V)
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out


func raise(at: Vector3, high := LIFT_HIGH, stay := LIFT_STAY) -> void:
	_end_pillar()
	var ground := lv.height_at(at.x, at.z)
	var low := ground if _in_road(at) else maxf(ground, water())
	var n := MeshInstance3D.new()
	n.mesh = _pillar_mesh()
	n.custom_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, 14, 8))
	var m := ShaderMaterial.new()
	m.shader = load("res://slice/extras/ocean_lift.gdshader")
	m.set_shader_parameter("foam", _froth())
	m.set_shader_parameter("r", LIFT_R)
	n.material_override = m
	n.set_meta("dressed", true)
	lv.add_child(n)
	n.global_position = Vector3(at.x, low - 0.2, at.z)
	pillar = {"at": Vector3(at.x, low, at.z), "low": low, "high": high, "up": 0.0, "age": 0.0, "stay": stay, "node": n, "full": false,
		"box": lv.world.add_box(Vector2(at.x, at.z), Vector2.ONE * LIFT_R * 0.8, 0.0, low - 2.0, low)}
	lv.audio.play_at("slam", at, 0.0, 0.6)


static var _noise: NoiseTexture2D


static func _froth() -> Texture2D:
	if _noise == null:
		_noise = NoiseTexture2D.new()
		_noise.noise = FastNoiseLite.new()
		_noise.noise.frequency = 0.012
		_noise.noise.fractal_octaves = 4
		_noise.seamless = true
	return _noise


func top() -> float:
	return pillar.low + pillar.up if not pillar.is_empty() else -INF


func on_pillar(p: Vector3, r := LIFT_R) -> bool:
	return not pillar.is_empty() and Vector2(p.x - pillar.at.x, p.z - pillar.at.z).length() < r


func _tick_pillar(dt: float) -> void:
	if pillar.is_empty():
		return
	var q := pillar
	q.age += dt
	var up: float = smoothstep(0.0, 1.0, q.age / 1.1) if q.age < q.stay else 1.0 - smoothstep(0.0, 1.0, (q.age - q.stay) / 1.8)
	var before: float = q.low + q.up
	q.up = q.high * up
	var now: float = q.low + q.up
	var h := lv.hero
	if on_pillar(h.position, LIFT_R * 0.95) and h.position.y > q.low - 1.6 and h.position.y < maxf(now, before) + 0.3 and h.mover.vel.y < 3.0:
		h.mover.pos.y = now
		h.position.y = now
		h.mover.vel.y = maxf(h.mover.vel.y, 0.0)
	for x in lv.demons:
		if is_instance_valid(x) and not x.dead and on_pillar(x.position) and x.position.y < now and x.position.y > q.low - 1.6:
			x.position.y = now
	for f in floats:
		if not f.fixed and on_pillar(f.at, LIFT_R * 0.75):
			f.up = maxf(now - water(), 0.0)
			f.at.x = move_toward(f.at.x, q.at.x, dt)
			f.at.z = move_toward(f.at.z, q.at.z, dt)
	q.box.y1 = now
	(q.node.material_override as ShaderMaterial).set_shader_parameter("t", _t)
	(q.node.material_override as ShaderMaterial).set_shader_parameter("high", q.up + 0.25)
	if randf() < dt * 14.0:
		SliceBits.of(lv).throw("drop", 5, q.at + Vector3(randf_range(-2, 2), q.up, randf_range(-2, 2)), {"dir": Vector3.UP, "spread": 60.0, "speed": [1.0, 3.5], "fall": 13.0, "life": [0.5, 1.0], "size": [0.05, 0.12], "colours": FOAM})
	if not q.full and q.age > 1.1:
		q.full = true
		lifted.emit(q.at, now)
	if q.age > q.stay + 1.8:
		_end_pillar()


func _end_pillar() -> void:
	if pillar.is_empty():
		return
	pillar.node.queue_free()
	lv.world.boxes.erase(pillar.box)
	pillar = {}


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	_t += dt
	aiming -= 1
	_tick_wave(dt)
	_tick_road(dt)
	_tick_pillar(dt)
	for f in floats:
		if f.up > 0.0 and not (on_pillar(f.at, LIFT_R * 0.75)):
			f.up = move_toward(f.up, 0.0, dt * 8.0)
		_place(f, dt)
	if d.tether > 0.0 and lv.sea and _ride.is_empty() and lv.hero.mover.state == "swim":
		var p := lv.hero.position
		if lv.sea.off(p.x, p.z) > d.tether:
			lv.hero.mover.pos -= lv.sea.out(p.x, p.z) * dt * 6.5


func again() -> void:
	_ride = {}
	_end_wave()
	_end_pillar()
	if not road.is_empty():
		close(-road.dir)


func memory() -> Dictionary:
	return {"on": on, "floats": floats.map(func(f): return [f.id, f.at.x, f.at.z, f.fixed])}


func recall(m: Dictionary) -> void:
	on = m.get("on", false)
	for q in m.get("floats", []):
		var f := float_of(q[0])
		if not f.is_empty():
			f.at = Vector3(q[1], water(), q[2])
			f.fixed = q[3]
