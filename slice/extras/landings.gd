extends SliceExtra
## The bay with three landing places (The Stolen Shadows): by day he carries thorns, rock nets and oil to the paths from the
## shore to the camp fire, at night Ravana's boats land and they are put to the test. Then the boats: men chained to the
## oars are freed, the empty hulls burnt. One extra leads through all of it; each part is a step "solve" with the name of
## the part, opened by an extra "flag" called "f_<part>": lesson, walls, night1, ring, more, night2, free, burn.
##   fire: [x, z], hp      stores: {"thorns": [x, z], "net": ..., "oil": ...} (two of each)
##   places: {id: {"name", "sea": [x, z], "land": [x, z]}}: where a boat comes from and where it lies on the sand
##   spots: [{"id", "at": [x, z], "place"}]: stakes with a cloth, on the straight line from the boat to the fire
##   first: the spot of the lesson      need: {"walls": 4, "more": 6}: how many shall stand
##   nights: {part: [{"place", "wait": seconds after the boat before it (or sooner, when all are beaten), "foes": [kinds]}]}
##   watch: {"place", "foes"}: who still guards the last boat when the chains are struck

const KINDS := {
	"thorns": {"name": "thorn hedge", "tells": "Thorns: they hold whoever runs into them. Strike him while he is stuck"},
	"net": {"name": "rock net", "tells": "Rock net: the rocks fall on the first who walks under it, once every night"},
	"oil": {"name": "oil trench", "tells": "Oil trench: it burns only when you light it, so wait until they stand in it"}}
const PARTS := ["lesson", "walls", "night1", "ring", "more", "night2", "free", "burn"]
const HOLDS := 5.5
const BURNS := 7.0
const ROWS := 9.0 ## seconds a boat needs to the shore

var _ship: Node3D
var load_ := "" ## what he carries
var ward: SliceWard
var _hand: Node3D
var _spots := {} ## id -> {id, at, way, place, kind, n, post, ring, left, boxes}
var _boats := {} ## place -> {n, t, state: sea, comes, lies, burnt; chain, blows, men, lamp}
var _part := ""
var _state := "" ## nights: "", wait, on
var _t := 0.0
var _next := 0
var _all: Array = []
var _flame: Node3D
var _told := {}
var _guards := false
var _ringed := false


func first() -> Dictionary:
	return {"fire": [0, 0], "hp": 420.0, "stores": {}, "places": {}, "spots": [], "first": "", "need": {}, "nights": {}, "watch": {}}


func keeps_clear(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	return d.spots.any(func(s): return p.distance_to(Vector2(s.at[0], s.at[1])) < 6.0) or d.places.values().any(func(q): return p.distance_to(Vector2(q.land[0], q.land[1])) < 8.0) or p.distance_to(Vector2(d.fire[0], d.fire[1])) < 9.0


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	ward = SliceWard.new().setup(float(d.hp), 0.9)
	add_child(ward)
	ward.position = lv.ground(d.fire)
	ward.add_child(SliceProps.make("campfire"))
	_flame = SliceFx.fire(1.2, true)
	_flame.position.y = 0.3
	ward.add_child(_flame)
	ward.fell.connect(_lost)
	ward.struck.connect(func(share: float) -> void:
		SliceFx.burst(lv, ward.position + Vector3(0, 0.8, 0), "embers", Vector3.UP, 0.8)
		if share < 0.4:
			_say("fire", "They are trampling the fire! Drive them away from it!", 9.0))
	if d.has("ship"):
		_make_ship()
	lv.world.add_box(Vector2(ward.position.x, ward.position.z), Vector2(0.55, 0.55), 0.0, ward.position.y - 0.3, ward.position.y + 0.6)
	for s in d.spots:
		var at := lv.ground(s.at)
		var land := lv.ground(d.places[s.place].land)
		var way := ((ward.position - land) * Vector3(1, 0, 1)).normalized()
		var post := _stake()
		add_child(post)
		post.position = at
		var ring := MeshInstance3D.new()
		var q := PlaneMesh.new()
		q.size = Vector2(3.4, 3.4)
		ring.mesh = q
		ring.material_override = SliceFx.ring_mat(Color(1.0, 0.72, 0.25))
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring.visible = false
		add_child(ring)
		ring.position = at + Vector3(0, 0.14, 0)
		_spots[s.id] = {"id": s.id, "at": at, "way": way, "place": s.place, "kind": "", "n": null, "post": post, "ring": ring, "left": 0.0, "boxes": []}
	for k in d.stores:
		for i in 2:
			var n := _piece(k)
			add_child(n)
			n.position = lv.ground([d.stores[k][0] + i * 0.9 - 0.45, d.stores[k][1] + 0.5 * i])
			n.name = "store_%s_%d" % [k, i]
	for p in d.places:
		_make_boat(p)


# ------------------------------------------------------------------ what stands there
func _stake() -> Node3D:
	var n := Node3D.new()
	SliceTask._rod(Vector3(0, -0.2, 0), Vector3(0.05, 1.5, 0), 0.05, SliceTask._mat(Color(0.40, 0.30, 0.19)), n)
	var c := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.62, 0.34)
	c.mesh = q
	var m := SliceTask._mat(Color(0.95, 0.52, 0.08), 0.9)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	c.material_override = m
	c.position = Vector3(0.33, 1.28, 0)
	c.rotation.y = 0.0
	n.add_child(c)
	n.rotation.y = PI * 1.25
	return n


## One bundle as it lies in the store and on his back.
func _piece(kind: String) -> Node3D:
	var n := Node3D.new()
	match kind:
		"thorns":
			var t := SliceProps.make("thorns")
			t.scale = Vector3.ONE * 0.45
			n.add_child(t)
		"net":
			for i in 5:
				var r := SliceLooseModels._lump(0.2, i + 3, Vector3(1.1, 0.9, 1.0))
				r.position = Vector3(cos(i * 1.57) * 0.2, 0.18 if i < 4 else 0.42, sin(i * 1.57) * 0.2) if i < 4 else Vector3(0, 0.42, 0)
				n.add_child(r)
		"oil":
			var p := SliceProps.make("jar")
			p.scale = Vector3.ONE * 0.9
			n.add_child(p)
	return n


func _stand(s: Dictionary, kind: String) -> void:
	_clear(s)
	s.kind = kind
	s.left = 0.0
	s.post.visible = kind == ""
	if kind == "":
		return
	var side := Vector3(-s.way.z, 0, s.way.x)
	match kind:
		"thorns":
			s.n = Node3D.new()
			add_child(s.n)
			for i in 4:
				var at: Vector3 = s.at + side * (i - 1.5) * 2.2 + s.way * (0.35 if i % 2 else -0.35)
				var t := SliceProps.make("thorns")
				s.n.add_child(t)
				t.global_position = lv.ground([at.x, at.z])
				t.rotation.y = i * 1.9
				t.scale = Vector3.ONE * 0.8
				s.boxes.append(lv.world.add_box(Vector2(at.x, at.z), Vector2(0.5, 0.5), 0.0, t.global_position.y - 0.3, t.global_position.y + 1.0))
		"net":
			s.n = SliceTraps.KINDS.rocks.new()
			s.n.mine = true
			add_child(s.n)
			s.n.set_up(lv, lv.traps, {"kind": "rocks", "at": [s.at.x, s.at.z], "turn": rad_to_deg(atan2(s.way.x, s.way.z)), "wide": 3.0, "hurts": 95.0, "dmg": 12.0}, "net_" + s.id)
		"oil":
			s.n = SliceTraps.KINDS.fire.new()
			add_child(s.n)
			var a: Vector3 = s.at - side * 3.6
			var b: Vector3 = s.at + side * 3.6
			s.n.set_up(lv, lv.traps, {"kind": "fire", "at": [a.x, a.z], "to": [b.x, b.z]}, "oil_" + s.id)


func _clear(s: Dictionary) -> void:
	if is_instance_valid(s.n):
		s.n.queue_free()
	s.n = null
	for b in s.boxes:
		lv.world.boxes.erase(b)
	s.boxes.clear()
	s.kind = ""


func _make_boat(place: String) -> void:
	var q: Dictionary = d.places[place]
	var n := Node3D.new()
	add_child(n)
	var hull := SliceProps.make("boat")
	hull.scale = Vector3.ONE * 1.35
	n.add_child(hull)
	var glow := SliceGlory.put(n, SliceGlory.quad(3.0), SliceGlory._glow(Color(1.0, 0.55, 0.2, 0.8)))
	glow.position = Vector3(0, 2.0, 0)
	var way := lv.ground(q.land) - lv.ground(q.sea)
	n.rotation.y = atan2(way.x, way.z)
	var b := {"id": place, "n": n, "t": 0.0, "state": "sea", "lamp": glow, "chain": null, "blows": 0, "men": [], "fire": null}
	_boats[place] = b
	_float(b, "sea")


## The ship the boats are put out from: behind the reef, dark but for two lamps, until its boats are burned. "ship": [x, z, yaw]
func _make_ship() -> void:
	_ship = Node3D.new()
	add_child(_ship)
	_ship.position = Vector3(d.ship[0], SliceCountry.WATER - 0.6, d.ship[1])
	_ship.rotation.y = deg_to_rad(float(d.ship[2]))
	var hull := SliceProps.make("boat")
	hull.scale = Vector3(4.2, 5.0, 4.6)
	_ship.add_child(hull)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.16, 0.10, 0.07)
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.30, 0.07, 0.06)
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	for q in [[Vector3(0.35, 13.0, 0.35), Vector3(0, 7.0, 0), wood], [Vector3(8.4, 0.25, 0.25), Vector3(0, 12.0, 0.2), wood], [Vector3(7.8, 6.6, 0.08), Vector3(0, 8.6, 0.25), cloth]]:
		var n := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = q[0]
		n.mesh = box
		n.position = q[1]
		n.material_override = q[2]
		_ship.add_child(n)
	for z in [-7.0, 7.0]:
		var glow := SliceGlory.put(_ship, SliceGlory.quad(3.4), SliceGlory._glow(Color(1.0, 0.45, 0.15, 0.8)))
		glow.position = Vector3(0, 4.2, z)


func _shore(place: String, k: float) -> Vector3:
	var q: Dictionary = d.places[place]
	var x: float = lerpf(q.sea[0], q.land[0], k)
	var z: float = lerpf(q.sea[1], q.land[1], k)
	return Vector3(x, maxf(lv.world.height(x, z) - 0.05, SliceCountry.WATER - 0.25), z)


func _float(b: Dictionary, state: String) -> void:
	b.state = state
	b.t = 0.0
	b.n.position = _shore(b.id, 0.0 if state in ["sea", "comes"] else 1.0)
	b.n.visible = state != "sea" or _seen()
	b.lamp.visible = state in ["sea", "comes"]


## From the lookout on their lamps are to be seen far out.
func _seen() -> bool:
	return lv.is_done("walls") and not lv.is_done("night2")


# ------------------------------------------------------------------ which part it is
func _step(name_: String) -> SliceTask:
	for m in lv.missions:
		if m.id == name_:
			return m
	return null


func _find_part() -> String:
	for p in PARTS:
		var m := _step(p)
		if m and not m.done:
			return p if not m.waits() else ""
	return "over"


func _flag(up: Vector3) -> void:
	for x in lv.extras:
		if x.id == "f_" + _part:
			x.global_position = up


func _finish_part() -> void:
	for x in lv.extras:
		if x.id == "f_" + _part and not x.on:
			x.finish()


func _goal(words: String) -> void:
	var m := _step(_part)
	if m:
		m.d.goal = words


func _say(what: String, words: String, gap := 60.0) -> void:
	if lv.elapsed - float(_told.get(what, -999.0)) > gap:
		_told[what] = lv.elapsed
		lv.hud.toast(words)


static func throw_words() -> String:
	return "Hold [s_gift] and aim, press [s_attack]" if SliceKeys.pad else "[s_gift], then [s_attack]"


static func ring_words() -> String:
	return "Hold [s_gift], then hold [s_attack] too" if SliceKeys.pad else "[s_gift], then hold [s_attack] down"


func tick(dt: float) -> void:
	if _ship:
		_ship.visible = not lv.is_done("burn") # with its boats gone it has left
	var now := _find_part()
	if now != _part:
		_part = now
		_begin_part()
	_carry(dt)
	_works(dt)
	_sail(dt)
	if _part in ["lesson", "walls", "more"] and _state != "on":
		_build_time()
	elif _part in ["night1", "night2"] and _state != "on":
		_before_night()
	if _state == "on":
		_night(dt)
	match _part:
		"ring":
			_flag(lv.hero.position + Vector3(0, 0.5, 0))
			lv.tip = ring_words() + ":  a ring of fire round you"
			if _ringed:
				_finish_part()
		"free": _free()
		"burn": _burn_boats()


func _begin_part() -> void:
	_state = ""
	for b in _boats.values():
		if b.state == "sea":
			b.n.visible = _seen()
	if _part in ["night1", "night2"]:
		_state = "wait"
	if _part == "free":
		_put_chains()
	if _part == "ring":
		_ringed = false
	if _part in ["free", "burn"]:
		for s in _spots.values(): # nothing more to carry: the bare stakes go
			s.post.visible = false


# ------------------------------------------------------------------ by day: fetch and place
func _standing() -> int:
	return _spots.values().filter(func(s): return s.kind != "").size()


func _stock(kind: String) -> int:
	return 2 - _spots.values().filter(func(s): return s.kind == kind).size() - (1 if load_ == kind else 0)


func _may_build() -> bool:
	return _part in ["lesson", "walls", "more", "night1", "night2"] and _state != "on"


func _most() -> int:
	return 1 if _part == "lesson" else int(d.need.get("more" if _part in ["more", "night2"] else "walls", 4))


func _carry(_dt: float) -> void:
	for k in d.stores: # what still lies there
		for i in 2:
			get_node("store_%s_%d" % [k, i]).visible = i < _stock(k)
	for s in _spots.values():
		s.ring.visible = load_ != "" and s.kind == "" and _may_build() and (_part != "lesson" or s.id == d.first)
		if s.ring.visible:
			s.ring.scale = Vector3.ONE * (1.0 + 0.06 * sin(lv.elapsed * 4.0))
	var h := lv.hero
	if load_ != "" and is_instance_valid(_hand):
		_hand.global_position = h.position + Vector3(0, 1.25 if load_ != "oil" else 0.95, 0) - h.forward() * 0.42
		_hand.rotation.y = h.facing
	if h.dead or not h.input_enabled or not h.mover.grounded() or lv.in_scene() or not _may_build():
		return
	var press := Input.is_action_just_pressed("s_interact")
	for k in d.stores:
		if lv.ground(d.stores[k]).distance_to(h.position) < 2.2 and k != load_:
			if _part == "lesson" and k != "thorns":
				continue
			if _stock(k) <= 0:
				continue
			if load_ == "" and _standing() >= _most():
				lv.tip = "Enough for tonight. You can still move one that stands"
				return
			lv.tip = "[s_interact]  Take %s %s" % ["an" if k == "oil" else "a", KINDS[k].name]
			if press:
				_take(k)
			return
	for s in _spots.values():
		if s.get("fresh", false) and s.at.distance_to(h.position) > 5.0:
			s.fresh = false
		if s.at.distance_to(h.position) < 2.4:
			if load_ != "" and s.kind == "" and (_part != "lesson" or s.id == d.first):
				lv.tip = "[s_interact]  Put the %s here" % KINDS[load_].name
				if press:
					_place(s)
				return
			if load_ == "" and s.kind != "" and _state == "wait" and not s.get("fresh", false): # only when all stand: else the screen asks him to undo what he has just done
				lv.tip = "[s_interact]  Take the %s up again" % KINDS[s.kind].name
				if press:
					var k: String = s.kind
					_stand(s, "")
					_take(k)
				return


func _take(kind: String) -> void:
	_let_down()
	load_ = kind
	_hand = _piece(kind)
	add_child(_hand)
	lv.hero.play_action("Interact", 1.4, 0.12)
	lv.audio.play_at("step", lv.hero.position, -2.0, 0.8)
	_say("tell_" + kind, KINDS[kind].tells, 90.0)


func _let_down() -> void:
	load_ = ""
	if is_instance_valid(_hand):
		_hand.queue_free()


func _place(s: Dictionary) -> void:
	var k := load_
	_let_down()
	_stand(s, k)
	s.fresh = true
	lv.hero.play_action("Interact", 1.2, 0.12)
	SliceFx.burst(lv, s.at + Vector3(0, 0.2, 0), "dust", Vector3.UP, 1.0)
	lv.audio.play_at("slam", s.at, -8.0, 1.4)
	lv.progress.want()
	if _part == "lesson":
		_state = "on"
		_next = 0
		_t = 0.5
		_say("lesson", "A boat! They run straight at your hedge. Stay behind it", 0.0)


func _nearest(points: Array) -> Vector3:
	var best := ward.position
	var least := INF
	for p: Vector3 in points:
		var far := p.distance_squared_to(lv.hero.position)
		if far < least:
			least = far
			best = p
	return best


## Where he carries it to, or where he takes the next one from.
func _next_place() -> Vector3:
	if load_ != "":
		return _nearest(_spots.values().filter(func(s): return s.kind == "" and (_part != "lesson" or s.id == d.first)).map(func(s): return s.at)) + Vector3(0, 1.4, 0)
	var some := []
	for k in d.stores:
		if _stock(k) > 0 and (_part != "lesson" or k == "thorns"):
			some.append(lv.ground(d.stores[k]))
	return _nearest(some) + Vector3(0, 1.0, 0)


func _build_time() -> void:
	_flag(_next_place())
	if _part == "lesson":
		_goal("Take a thorn hedge from the heap" if load_ == "" else "Put the hedge at the stake with the cloth")
		return
	var left := _most() - _standing()
	if left <= 0:
		_finish_part()
		return
	_goal(("Put the %s at any stake with a cloth" % KINDS[load_].name if load_ != "" else "Fetch another defence from the camp") + "    %d of %d stand" % [_standing(), _most()])


# ------------------------------------------------------------------ the nights
func _before_night() -> void:
	_goal("Light the signal fire when you are ready")
	_flag(ward.position + Vector3(0, 1.6, 0))
	var h := lv.hero
	if load_ != "":
		_goal("Put the %s at a stake first" % KINDS[load_].name)
		_flag(_next_place())
		return
	if h.position.distance_to(ward.position) < 2.6 and h.mover.grounded() and h.input_enabled:
		lv.tip = "[s_interact]  Feed the fire: the boats will come"
		if Input.is_action_just_pressed("s_interact"):
			start_night()


func _list() -> Array:
	return d.nights.get(_part, [])


func start_night() -> void:
	ward.mend()
	_state = "on"
	_next = 0
	_t = 2.0
	_flame.visible = true
	for s in _spots.values():
		if s.kind == "net":
			_stand(s, "net")
		s.left = 0.0
	for b in _boats.values():
		if _list().any(func(w): return w.place == b.id):
			_float(b, "sea")
	lv.audio.play("wardrum", -6.0)


func foes() -> Array:
	return _all.filter(func(o): return is_instance_valid(o) and not o.dead)


func _night(dt: float) -> void:
	var list := _list()
	var left := foes()
	var rows := _boats.values().filter(func(b): return b.state == "comes")
	_t -= dt
	if left.is_empty() and rows.is_empty() and _next > 0:
		_t = minf(_t, 2.5)
	if _next < list.size() and _t <= 0.0:
		var w: Dictionary = list[_next]
		_float(_boats[w.place], "comes")
		_boats[w.place].foes = w.foes
		_next += 1
		_t = float(list[_next].wait) if _next < list.size() else 0.0
		lv.audio.play("wardrum", -6.0)
		lv.hud.toast("A boat is making for %s!" % d.places[w.place].name)
		rows = [_boats[w.place]]
	elif _next >= list.size() and left.is_empty() and rows.is_empty():
		_state = ""
		_all.clear()
		ward.mend()
		_finish_part()
		return
	if not left.is_empty():
		_flag(_nearest(left.map(func(o): return o.position)) + Vector3(0, 2.0, 0))
	elif not rows.is_empty():
		_flag(_shore(rows[0].id, 1.0) + Vector3(0, 2.0, 0))
	else:
		_flag(ward.position + Vector3(0, 1.6, 0))
	if _part == "lesson":
		_goal("Strike the raiders while the thorns hold them")
	else:
		var out := list.size() - _next + rows.size()
		_goal("Protect the signal fire    %s    Fire %d%%" % ["%d boats to come" % out if out > 1 else "1 boat to come" if out == 1 else "%d enemies left" % left.size(), ceili(100.0 * ward.hp / ward.max_hp)])


func _sail(dt: float) -> void:
	for b in _boats.values():
		if b.state == "comes":
			b.t += dt
			var k := clampf(b.t / ROWS, 0.0, 1.0)
			b.n.position = _shore(b.id, 1.0 - pow(1.0 - k, 1.6))
			b.n.rotation.z = sin(b.t * 2.2) * 0.05 * (1.0 - k)
			if k >= 1.0:
				_float(b, "lies")
				_land(b)
		elif b.state == "sea" and b.n.visible:
			b.t += dt
			b.n.position.y = SliceCountry.WATER - 0.25 + sin(b.t * 1.1 + b.n.position.z) * 0.12


func _land(b: Dictionary) -> void:
	SliceFx.splash(lv, b.n.position, 1.6)
	lv.audio.play_at("slam", b.n.position, 0.0, 0.7)
	var at := lv.ground(d.places[b.id].land)
	var way := ((ward.position - at) * Vector3(1, 0, 1)).normalized()
	var side := Vector3(-way.z, 0, way.x)
	var line := []
	var n: int = b.foes.size()
	for i in n:
		var p := at + way * (2.8 + (i % 2) * 1.6) + side * (i - (n - 1) * 0.5) * 1.3
		line.append([b.foes[i], p.x, p.z])
	_all.append_array(_step(_part)._send_wave(line, ward))


func _lost() -> void:
	if _state != "on":
		return
	lv.audio.tone("death", -6.0, 0.6)
	lv.hud.toast("The fire is trampled out. You can move your defences and light it again")
	_call_off()


func _call_off() -> void:
	for o in foes():
		lv.demons.erase(o)
		o.queue_free()
	_all.clear()
	_state = "wait" if _part in ["night1", "night2"] else ""
	_flame.visible = _state != "wait"
	ward.mend()
	for b in _boats.values():
		_float(b, "sea")
	if _part == "lesson": # he sets the hedge once more
		_stand(_spots[d.first], "")


func again() -> void:
	_let_down()
	if _state == "on":
		_call_off()
	if _part == "free":
		_guards = false


# ------------------------------------------------------------------ what the defences do
func _near_line(p: Vector3, s: Dictionary, half: float, deep: float) -> bool:
	var off: Vector3 = p - s.at
	return absf(off.dot(s.way)) < deep and absf(off.dot(Vector3(-s.way.z, 0, s.way.x))) < half


func _works(dt: float) -> void:
	for s in _spots.values():
		match s.kind:
			"thorns":
				for o in foes():
					if not o.has_meta("thorn_" + s.id) and o.state != "emerge" and o.state != "dormant" and _near_line(o.position, s, 4.2, 1.5):
						o.set_meta("thorn_" + s.id, true)
						if o.kind == "brute" or o.kind == "bruiser" or o.heavy():
							o.slowed = maxf(o.slowed, HOLDS)
						else:
							o.daze(HOLDS, true)
						o.take_hit(8.0, s.at, 0.0)
						SliceFx.burst(lv, o.position + Vector3(0, 0.7, 0), "leaves", Vector3.UP, 0.8)
						_say("stuck", "He is stuck in the thorns!  [s_attack]  Strike!", 30.0)
			"net":
				if not is_instance_valid(s.n):
					continue
				if s.n.state == "set" and _state == "on" and foes().any(func(o): return o.state != "emerge" and o.state != "dormant" and _near_line(o.position, s, 2.8, 1.0)):
					s.n.release()
				s.n.tick(dt)
			"oil":
				if s.left > 0.0:
					s.left -= dt
					if s.left <= 0.0:
						s.n._burn(false)
						s.dry = 6.0
				elif float(s.get("dry", 0.0)) > 0.0:
					s.dry -= dt
				elif _state == "on" and foes().any(func(o): return _near_line(o.position, s, 4.0, 4.0)) and lv.hero.position.distance_to(s.at) < 17.0:
					lv.tip = throw_words() + ":  light the oil"
				s.n.flames.heat = move_toward(s.n.flames.heat, 1.0 if s.left > 0.0 else 0.0, dt * 5.0)
				if s.left > 0.0:
					_scorch(s)


func _scorch(s: Dictionary) -> void:
	for o in foes():
		if _near_line(o.position, s, 4.0, 1.0) and lv.elapsed > float(o.get_meta("burnt", 0.0)):
			o.set_meta("burnt", lv.elapsed + 0.5)
			o.take_hit(16.0, s.at, 0.4)
			lv.gifts.ail(o, "fire", 4.0)
	var h := lv.hero
	if _near_line(h.position, s, 3.8, 0.6) and h.position.y - s.at.y < 0.7 and lv.elapsed > float(s.get("bites", 0.0)):
		s.bites = lv.elapsed + 0.7
		h.take_hit(8.0, s.at)


func gifted(what: String, from: Vector3, _dir: Vector3, reach: float) -> void:
	if what == "agni_ring":
		_ringed = true
	if not what in ["agni", "agni_great", "agni_ring"]:
		return
	for s in _spots.values():
		if s.kind == "oil" and s.left <= 0.0 and float(s.get("dry", 0.0)) <= 0.0 and _near_line(from, s, 3.6 + reach, 0.8 + reach) and what != "agni_ring":
			s.left = BURNS
			s.n._burn(true)
			lv.audio.play_at("bolt", s.at, 2.0, 0.6)
	if _part == "burn" and what != "agni_ring":
		for b in _boats.values():
			if b.state == "lies" and Vector2(from.x - b.n.position.x, from.z - b.n.position.z).length() < reach + 3.0:
				b.state = "burnt"
				b.fire = SliceFx.fire(2.6, true)
				add_child(b.fire)
				b.fire.global_position = b.n.position + Vector3(0, 0.7, 0)
				lv.audio.play_at("bolt", b.n.position, 3.0, 0.45)


func gift_spots(what: String) -> Array:
	if what != "agni":
		return []
	var out := []
	for s in _spots.values():
		if s.kind == "oil" and s.left <= 0.0 and _state == "on":
			out.append(s.at)
	if _part == "burn":
		for b in _boats.values():
			if b.state == "lies":
				out.append(b.n.position + Vector3(0, 0.6, 0))
	return out


# ------------------------------------------------------------------ after the battle: chains and boats
func _man(place: String, i: int) -> SliceVanara:
	var v := SliceVanara.new()
	v.set_meta("who", ["worker1", "worker2", "hillman1", "worker3", "hillman2", "worker1"][i % 6])
	add_child(v)
	v.setup("runner")
	var at := lv.ground(d.places[place].land)
	var way := ((ward.position - at) * Vector3(1, 0, 1)).normalized()
	var side := Vector3(-way.z, 0, way.x)
	v.position = lv.ground([at.x + way.x * 3.6 + side.x * (1.3 if i % 2 else -1.3), at.z + way.z * 3.6 + side.z * (1.3 if i % 2 else -1.3)])
	v.rotation.y = atan2(way.x, way.z)
	v.play_clip("Idle")
	return v


func _put_chains() -> void:
	var i := 0
	for p in d.places:
		var b: Dictionary = _boats[p]
		if b.state == "burnt" or is_instance_valid(b.chain):
			continue
		_float(b, "lies")
		var at := lv.ground(d.places[p].land)
		var way := ((ward.position - at) * Vector3(1, 0, 1)).normalized()
		b.chain = SliceProps.make("chain")
		add_child(b.chain)
		b.chain.position = lv.ground([at.x + way.x * 3.6, at.z + way.z * 3.6])
		b.blows = 0
		b.men = [_man(p, i), _man(p, i + 1)]
		i += 2


func _free() -> void:
	var left := _boats.values().filter(func(b): return is_instance_valid(b.chain))
	if not _guards and not d.watch.is_empty() and lv.ground(d.places[d.watch.place].land).distance_to(lv.hero.position) < 20.0:
		_guards = true
		var b: Dictionary = _boats[d.watch.place]
		b.foes = d.watch.foes
		_land(b)
		for o in foes():
			o.prey = null
		lv.hud.toast("The captain will not give his rowers up!")
	var some := foes()
	if left.is_empty() and some.is_empty() and (_guards or d.watch.is_empty()):
		_all.clear()
		_finish_part()
		return
	if not some.is_empty() and some[0].position.distance_to(lv.hero.position) < 16.0:
		_flag(_nearest(some.map(func(o): return o.position)) + Vector3(0, 2.0, 0))
		_goal("Defeat the captain and his guards    %d left" % some.size())
		return
	_goal("Strike the chains off the fishermen    %d of %d boats" % [_boats.size() - left.size(), _boats.size()] if not left.is_empty() else "Defeat the captain's last guards")
	if not left.is_empty():
		_flag(_nearest(left.map(func(b): return b.chain.position)) + Vector3(0, 1.4, 0))
		for b in left:
			if b.chain.position.distance_to(lv.hero.position) < 3.2:
				lv.tip = "[s_attack]  Strike the chain"
	else:
		_flag(_nearest(some.map(func(o): return o.position)) + Vector3(0, 2.0, 0))


func struck(h: SliceHero, _c: Dictionary) -> void:
	if _part != "free":
		return
	for b in _boats.values():
		if is_instance_valid(b.chain) and b.chain.position.distance_to(h.position + h.forward() * 0.8) < 2.4:
			b.blows += 1
			SliceFx.burst(lv, b.chain.position + Vector3(0, 0.8, 0), "sparks", Vector3.UP, 1.0)
			lv.audio.play_at("hit2", b.chain.position, 0.0, 1.5)
			if b.blows >= 2:
				b.chain.queue_free()
				b.chain = null
				lv.progress.want()
				for v in b.men:
					_run_home(v)
				b.men = []


## Up the beach, past the fire and away between the huts.
func _run_home(v: SliceVanara) -> void:
	var end: Vector3 = lv.ground([d.fire[0] - 14.0, d.fire[1] + 9.0])
	var t := create_tween()
	var from := v.position
	var steps := 24
	v.play_clip("Jog_Fwd")
	v.rotation.y = atan2(end.x - from.x, end.z - from.z)
	for i in steps:
		var p := from.lerp(end, (i + 1.0) / steps)
		p.y = lv.height_at(p.x, p.z)
		t.tween_property(v, "position", p, from.distance_to(end) / 4.6 / steps)
	t.tween_callback(v.queue_free)


func _burn_boats() -> void:
	var left := _boats.values().filter(func(b): return b.state != "burnt")
	for b in left:
		if b.state != "lies":
			_float(b, "lies")
	if left.is_empty():
		_finish_part()
		return
	_goal("Set fire to the empty boats    %d of %d" % [_boats.size() - left.size(), _boats.size()])
	_flag(_nearest(left.map(func(b): return b.n.position)) + Vector3(0, 2.2, 0))
	if left.any(func(b): return b.n.position.distance_to(lv.hero.position) < 15.0):
		lv.tip = throw_words() + ":  set the boat on fire"


# ------------------------------------------------------------------ the save
func memory() -> Dictionary:
	var set_ := {}
	for s in _spots.values():
		if s.kind != "":
			set_[s.id] = s.kind
	return {"on": on, "set": set_, "burnt": _boats.values().filter(func(b): return b.state == "burnt").map(func(b): return b.id)}


func recall(m: Dictionary) -> void:
	super.recall(m)
	for s in _spots.values():
		_stand(s, m.get("set", {}).get(s.id, ""))
	for id_ in m.get("burnt", []):
		_float(_boats[id_], "burnt")


# ------------------------------------------------------------------ the test robot (tests/walk_tests.gd): only what a player can press
func robot(w: Object, m: SliceTask) -> bool:
	if not m.id in PARTS:
		return false
	var limit := lv.elapsed + 260.0
	var h := lv.hero
	await w.t._frames(5)
	while not m.done and lv.elapsed < limit:
		if "lose" in OS.get_cmdline_user_args() and _part == "night1" and not foes().is_empty() and not _told.has("tried"): # the fire falls once: he must be able to go on
			_told["tried"] = 0.0
			ward.fell.emit()
			print("    the fire fell: state %s, foes %d, standing %d" % [_state, foes().size(), _standing()])
		if _state == "on" or not foes().is_empty():
			var some := foes()
			if not await w._fair(some):
				if not some.is_empty() and is_instance_valid(some[0]):
					await w._go(some[0].position, 3.0)
				w._stop()
				w._slay_all(some.filter(func(o): return is_instance_valid(o) and o.position.distance_to(h.position) < 5.0))
				await w.t._frames(4)
			continue
		match m.id:
			"lesson", "walls", "more":
				var here := _next_place()
				await w._go(here, 1.3)
				w._stop()
				await w._press("s_interact")
			"night1", "night2":
				await w._go(ward.position, 1.9)
				w._stop()
				await w._press("s_interact")
			"ring":
				lv.gifts._kindle(h)
			"free":
				var left := _boats.values().filter(func(b): return is_instance_valid(b.chain))
				if not left.is_empty():
					var link: Vector3 = left[0].chain.position # the chain may break while he is on the way
					await w._go(link, 1.5)
					w._stop()
					h.facing = atan2(link.x - h.position.x, link.z - h.position.z)
					await w._press("s_attack")
					await w.t._frames(20)
			"burn":
				for b in _boats.values():
					if b.state == "lies":
						await w._go(lv.ground(d.places[b.id].land) + Vector3(-7, 0, 0), 2.0)
						w._stop()
						lv.gifts.aim.fixed = b.n.position
						lv.gifts.use(h)
						lv.gifts.aim.fixed = Vector3.INF
						await w.t._frames(60)
		await w.t._frames(4)
	w.t._check(m.done, "landings: %s" % m.id)
	return true


func offers() -> String:
	if _state == "on":
		return "boat at %s" % d.places[_list()[maxi(_next - 1, 0)].place].name if not _list().is_empty() else "boats land"
	return {"lesson": "defences", "walls": "defences", "more": "defences", "free": "chains", "burn": "burning boats"}.get(_part, "")
