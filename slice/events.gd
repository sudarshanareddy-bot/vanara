class_name SliceEvents
extends Node3D
## What happens to the land itself while a level is played: water that rises
## and falls, rocks and arrows that come down, people who live there.
## In the level's file:
##   "tides":   [{"when": [facts], "level": metres, "secs": 20}]  the last one whose facts hold;
##              "then": [level, secs]  and after that it creeps on
##   "hazards": [{"kind": "rocks", "when": [facts], "area": [x, z, r], "every": 2.0, "r": 1.7, "dmg": 12}]
##              kinds: rocks, arrows, lightning, fire. A ring on the ground warns of each.
##   "folk":    [{"at": [x, z], "yaw": 0, "look": "runner", "tint": "ffffff", "clip": "Idle", "when": [facts], "lies": false, "bound": false}]
##              (bed: how high the bier is on which he is laid out, on his back, his hands together; with "lies")
##              (bound: the serpents of Indrajit lie round him who lies there)
## Facts: story.gd (done:, entered:, said:, camp:, ! = not).

const LOOKS := 40.0

const FOLDED := {"L": Vector3(0.05, 1.04, 0.17), "R": Vector3(-0.05, 0.99, 0.15)} ## his hands, as he would hold them standing

var lv: SliceLevel
var _next := {} ## hazard number -> seconds
var _falling: Array = [] ## {mark, node, at, t, full, h}
var _folk: Array = []
var _sea: Node3D
var _tide_i := -2 ## which tide runs, since when, and how high the water stood then
var _tide_t := 0.0
var _tide_from := 0.0
var _tide_back := 12.0
var _flotsam: Array = []
var rout: SliceRout
var haulers: SliceHaulers
var _hushed := false
var festoon: SliceFestoon


func setup(level: SliceLevel) -> void:
	lv = level
	_sea = lv.get_node_or_null("Water")
	for f in lv.plan.d.folk:
		_folk.append({"d": f, "node": null})
	if not lv.plan.d.garlands.is_empty() or lv.plan.d.windows != "":
		festoon = SliceFestoon.new()
		add_child(festoon)
		festoon.setup(lv)
	if not lv.plan.d.looms.is_empty() or not lv.plan.d.rout.is_empty():
		rout = SliceRout.new()
		add_child(rout)
		rout.setup(lv)
	if not lv.plan.d.haulers.is_empty():
		haulers = SliceHaulers.new()
		add_child(haulers)
		haulers.setup(lv)


func clear() -> void:
	for f in _falling:
		f.mark.queue_free()
		if is_instance_valid(f.node):
			f.node.queue_free()
	_falling.clear()
	_tide(0.0)


func tick(dt: float) -> void:
	_tide(dt)
	_people()
	if rout and not _hushed:
		rout.tick(dt)
	if haulers and not _hushed:
		haulers.tick(dt)
	if festoon:
		festoon.tick(dt)
	var hs: Array = lv.plan.d.hazards
	for i in hs.size():
		var h: Dictionary = hs[i]
		if not lv.story.holds(h.get("when", [])) or lv.stage == "won" or lv.hero.dead or not lv.story.talk.is_empty():
			continue
		var p := lv.hero.position
		if Vector2(p.x - h.area[0], p.z - h.area[1]).length() > h.area[2]:
			continue
		_next[i] = _next.get(i, h.get("every", 2.0)) - dt
		if _next[i] <= 0.0:
			_next[i] = h.get("every", 2.0) * randf_range(0.7, 1.3)
			var off := Vector2.from_angle(randf() * TAU) * randf_range(0.0, 5.0)
			var ahead := lv.hero.vel * Vector3(1, 0, 1) * randf_range(0.0, 1.0)
			_drop(h, Vector3(p.x + off.x, 0, p.z + off.y) + ahead)
	for f in _falling.duplicate():
		f.t += dt
		var k: float = f.t / f.full
		f.mark.fill(clampf(k, 0, 1))
		if f.h.kind == "rocks" and k < 0.85: # the pebbles that come loose with it are down first
			f.grit -= dt
			if f.grit <= 0.0:
				f.grit = 0.09
				var r: float = f.h.get("r", 1.7)
				SliceBits.of(lv).throw("shard", 2, f.at + Vector3(0, 5.0, 0), {"dir": Vector3.DOWN, "spread": 5.0, "speed": [6.0, 9.0], "round": r * 0.8, "fall": 14.0, "drag": 0.1, "floor": f.at.y + 0.03, "life": [0.8, 1.3], "size": [0.05, 0.11], "colours": [Color(0.44, 0.40, 0.35), Color(0.33, 0.29, 0.25)]})
				SliceBits.of(lv).throw("puff", 1, f.at + Vector3(0, 0.1, 0), {"spread": 80.0, "speed": [0.3, 0.8], "round": r * 0.8, "fall": -0.2, "drag": 2.0, "life": [0.4, 0.8], "size": [0.12, 0.28], "colours": [Color(0.55, 0.47, 0.36)]})
		if is_instance_valid(f.node):
			f.node.position = f.at + Vector3(0, 26.0 * (1.0 - k * k), 0)
			if f.h.kind != "arrows": # those come down point first
				f.node.rotate_x(dt * 3.0)
		if k >= 1.0:
			_lands(f)


## While a scene plays, the crowds of the level that act by themselves are away.
func hush(yes: bool) -> void:
	_hushed = yes
	if rout:
		rout.hush(yes)
	if haulers:
		haulers.hush(yes)


## A scene begins: the water stands where it was on its way to.
func settle() -> void:
	_tide(0.001) # the newest facts first
	_people()
	hush(true) # he and they are in the scene themselves
	if _tide_i >= 0 and _tide_t < float(lv.plan.d.tides[_tide_i].get("secs", 20.0)):
		_tide(0.0)


func _tide(dt: float) -> void:
	var ts: Array = lv.plan.d.tides
	if ts.is_empty():
		return
	var now := -1
	for i in ts.size():
		if lv.story.holds(ts[i].when):
			now = i
	if now != _tide_i or dt <= 0.0:
		_tide_back = float(ts[_tide_i].get("secs", 12.0)) if _tide_i >= 0 else 12.0
		_tide_i = now
		_tide_t = 0.0
		_tide_from = SliceCountry.WATER
	var t: Dictionary = ts[now] if now >= 0 else {"level": lv.plan.realm.level, "secs": _tide_back} # it goes back as fast as it came
	var secs := float(t.get("secs", 12.0))
	_tide_t = secs if dt <= 0.0 else _tide_t + dt
	var y := lerpf(_tide_from, t.level, smoothstep(0.0, secs, _tide_t))
	if t.has("then") and _tide_t > secs:
		y = lerpf(t.level, t.then[0], clampf((_tide_t - secs) / float(t.then[1]), 0.0, 1.0))
	SliceCountry.WATER = y
	if _sea:
		_sea.position.y = y
	if lv.plan.d.silt:
		_drift(dt)


const FLOATS := ["timber", "leaves", "jar", "leaves", "timber", "leaves", "sack", "leaves"]


## What a flood carries off: it goes by round him, wherever the water is deep enough.
func _drift(dt: float) -> void:
	if _flotsam.is_empty():
		for k in FLOATS:
			var n := Node3D.new()
			var m: Node3D
			if k == "leaves":
				m = MeshInstance3D.new()
				m.mesh = lv.torn_bough()
			else:
				m = SliceProps.make(k)
			n.add_child(m)
			n.visible = false
			lv.add_child(n)
			_flotsam.append(n)
	var hero := lv.hero.position
	for i in _flotsam.size():
		var n: Node3D = _flotsam[i]
		n.position += Vector3(0.45, 0, 1.45) * dt * (0.8 + 0.05 * i)
		var deep := SliceCountry.WATER - lv.height_at(n.position.x, n.position.z)
		n.visible = deep > 0.35 and Vector2(n.position.x - hero.x, n.position.z - hero.z).length() < 26.0
		if not n.visible:
			var p := hero + Vector3(randf_range(-20, 16), 0, randf_range(-20, 14))
			if SliceCountry.WATER - lv.height_at(p.x, p.z) > 0.5 and Vector2(p.x - hero.x, p.z - hero.z).length() > 9.0:
				n.position = p
				n.rotation.y = randf() * TAU
		n.position.y = SliceCountry.WATER - 0.12 + 0.04 * sin(lv.elapsed * 1.7 + i)
		n.rotation.y += dt * 0.12 * (1 if i % 2 else -1)
		n.rotation.z = 0.06 * sin(lv.elapsed * 1.3 + i * 2.0)


func _drop(h: Dictionary, at: Vector3) -> void:
	at.y = lv.world.floor_at(Vector3(at.x, lv.hero.position.y + 1.0, at.z), 0.3, false).y
	if lv.world.rim(at.x, at.z) > 0.0:
		return
	var m := SliceMark.new()
	lv.add_child(m)
	m.lay(lv, "ring", at, 0.0, {"far": h.get("r", 1.7), "shade": h.kind in ["rocks", "arrows"]})
	var node: Node3D = null
	match h.kind:
		"rocks":
			node = SliceProps.make("stone")
			node.scale = Vector3.ONE * float(h.get("r", 1.7)) * 0.9
		"arrows":
			node = Node3D.new()
			for i in 5:
				var a := SliceRakshasa.weapon("arrow")
				a.rotation.x = PI
				a.position = Vector3(randf_range(-1, 1), randf_range(0, 1.5), randf_range(-1, 1))
				a.scale = Vector3.ONE * 1.3
				node.add_child(a)
		"fire":
			node = SliceFx.fire(0.8)
	if node:
		lv.add_child(node)
		node.position = at + Vector3(0, 26, 0)
	_falling.append({"mark": m, "node": node, "at": at, "t": 0.0, "full": h.get("warn", 1.15), "h": h, "grit": 0.0})


func _lands(f: Dictionary) -> void:
	_falling.erase(f)
	f.mark.fade()
	var h: Dictionary = f.h
	var r: float = h.get("r", 1.7)
	if is_instance_valid(f.node):
		if h.kind == "arrows": # they stand in the earth for a while
			f.node.position = f.at + Vector3(0, 0.1, 0)
			f.node.rotation = Vector3(randf_range(-0.25, 0.25), 0, randf_range(-0.25, 0.25))
			var tw: Tween = f.node.create_tween()
			tw.tween_interval(5.0)
			tw.tween_property(f.node, "position:y", f.at.y - 1.6, 1.2)
			tw.tween_callback(f.node.queue_free)
		else:
			f.node.queue_free()
	if h.kind == "lightning":
		lv.gifts.bolt(f.at)
	elif h.kind == "arrows":
		SliceFx.burst(lv, f.at + Vector3(0, 0.2, 0), "dust", Vector3.UP, 0.7)
		lv.audio.play_at("step", f.at, 2.0, 0.7)
	else:
		lv.ground_impact(f.at, clampf(r * 0.5, 0.5, 1.3))
	var hero := lv.hero
	if hero.position.distance_to(f.at) < r + 0.3:
		hero.take_hit(h.get("dmg", 12.0), f.at)
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and d.position.distance_to(f.at) < r and not d is SliceBoss:
			d.take_hit(float(h.get("dmg", 12.0)) * 2.0, f.at, 1.4, "down", 20.0)


## Those who take up room: people on their feet.
func standing() -> Array:
	var out := []
	for f in _folk:
		if is_instance_valid(f.node) and not f.d.get("lies", false) and f.d.get("up", 0.0) == 0.0:
			out.append(f.node)
	return out


func _people() -> void:
	var p := lv.hero.position
	for f in _folk:
		var at: Array = f.d.at
		var near := Vector2(p.x - at[0], p.z - at[1]).length() < LOOKS and lv.story.holds(f.d.get("when", []))
		var n: SliceVanara = f.node if is_instance_valid(f.node) else null
		if near and n == null:
			n = SliceVanara.new()
			if f.d.has("who"):
				n.set_meta("who", f.d.who)
			elif PolyGame.of_crowd(f.d.get("look", "runner"), f.d.get("tint", ""), _folk.find(f)) != "":
				n.set_meta("who", PolyGame.of_crowd(f.d.get("look", "runner"), f.d.get("tint", ""), _folk.find(f)))
			add_child(n)
			n.setup(f.d.get("look", "runner"), Color(f.d.get("tint", "ffffff")))
			n.position = lv.ground(at) if f.d.has("bed") or f.d.get("up", 0.0) > 0.0 else lv.world.collide(lv.ground(at), 0.4).p
			n.position.y += f.d.get("up", 0.0)
			n.rotation.y = deg_to_rad(f.d.get("yaw", 0.0))
			f.node = n
			var clip: String = f.d.get("clip", "Idle")
			if f.d.has("bed"): # laid out with care, the hands together
				n.play_clip("Idle", 0.0)
				n.rotation.x = -PI / 2
				n.eyes.active = false
				if f.d.get("bound", false): # the serpents lie round him, not on his bones: he is laid out flat
					var b := SliceSerpent.bonds(1.6)
					add_child(b)
					b.rotation.y = n.rotation.y
					b.position = lv.ground(at) + Vector3(0, float(f.d.bed), 0) + Vector3(0, 0, -1.05).rotated(Vector3.UP, n.rotation.y)
					n.tree_exiting.connect(b.queue_free)
			elif f.d.get("lies", false):
				n.play_action("Death_A", 1.0, 0.0)
				n.anim.seek(n.anim.current_animation_length - 0.02, true)
				n.anim.pause()
				n.action_left = 1e9
				n.eyes.active = false
				if f.d.get("bound", false):
					SliceSerpent.bind(n)
			else:
				n.play_clip(clip, 0.1)
				n.anim.seek(randf() * 1.5, true)
		elif not near and n:
			n.queue_free()
			f.node = null
		elif n and f.d.has("bed"):
			SliceScene._rests(n, lv, f.d.bed)
			for side in FOLDED:
				SliceLimbs.on(n.skel).aim("hand." + side, n.global_transform * (FOLDED[side] as Vector3), 1.0)
		elif n and not f.d.get("lies", false):
			var help := SliceHelper.of(n, lv) if f.d.get("clip", "Idle").begins_with("Idle") and f.d.get("up", 0.0) == 0.0 else null
			if help and help.tick(get_process_delta_time()):
				continue
			if help and n.action == "":
				n.play_clip(f.d.get("clip", "Idle"), 0.3)
				n.rotation.y = lerp_angle(n.rotation.y, deg_to_rad(f.d.get("yaw", 0.0)), clampf(get_process_delta_time() * 4.0, 0, 1))
			n.eyes.at = p + Vector3(0, 1.5, 0) if n.position.distance_to(p) < 7.0 else Vector3.INF
