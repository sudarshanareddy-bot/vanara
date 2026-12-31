extends SliceExtra
## Before Rama's bow: the sea draws back far over its bed and comes again, higher each time, and people still sit on the rocks out there.
## Angada fetches them, one group after the other. The sea is out for a while, it is heard before it comes, and it comes as high as the
## foot of the dunes. Who stands on a rock is safe. Whom it catches it carries up the beach: seconds lost, nothing else, and nobody is
## ever hurt. Rama waits as long as it takes (the script: "Take as long as you need").
## "at": where they are brought, "r"; "groups" [{"at" [x, z], "high": metres of rock, "who" [[id, look, tint, size, dx, dz], ...], "rides": number
## of the one he carries, "how": arms | back, "ask": the button's words, "says" [who, words], "dry": secs, "flood": metres over the still water,
## "pace": 0..1}]; "refuges" [[x, z, high, wide]]; "low": how far the sea sinks; "raise" [x, z]: from there he raises his hand; "when" facts.

var step := 0 ## the group he is after
var got := false ## they are with him now
var phase := "wait" ## out, dry, warn, come, high
var left := 0.0
var _live := false
var _t := 0.0
var _folk: Array = [] ## of each group: [{v, home, safe}]
var _swept := false
var _told := {}
var _level := 0.0
var _from := 0.0
var _toes := 0.0
const WARN := 3.0
const COME := 5.0
const HIGH := 3.5
const OUT := 4.0


func first() -> Dictionary:
	return {"r": 7.0, "groups": [], "refuges": [], "low": 3.2, "raise": [0, 0], "when": []}


func keeps_clear(x: float, z: float) -> bool:
	return z > d.at[1] - 6.0 and absf(x) < 40.0


func _still() -> float:
	return lv.plan.realm.level


func begin() -> void:
	global_transform = Transform3D.IDENTITY
	var seed_ := 3
	for g in d.groups:
		_rock(g.at, g.high, 2.3, seed_)
		seed_ += 2
	for r in d.refuges:
		_rock([r[0], r[1]], r[2], r[3], seed_)
		seed_ += 2


## A broad rock with an even top, a step lower on the land side.
func _rock(p: Array, high: float, wide: float, seed_: int) -> void:
	var g := lv.ground(p)
	var n := Node3D.new()
	add_child(n)
	n.position = g
	SliceStageThings._body(n, [[Vector3(0, -1.2, 0), wide * 1.30, wide * 1.12], [Vector3(0.05, high * 0.45, 0), wide * 1.14, wide * 1.0], [Vector3(0, high - 0.10, 0), wide * 1.02, wide * 0.90], [Vector3(0, high, 0), wide * 0.94, wide * 0.82]], 11, 0.05, seed_, _stone())
	SliceStageThings._body(n, [[Vector3(0, -1.0, -wide * 1.05), wide * 0.72, wide * 0.6], [Vector3(0, high * 0.48, -wide * 1.0), wide * 0.55, wide * 0.44]], 9, 0.06, seed_ + 1, _stone())
	lv.world.add_box(Vector2(g.x, g.z), Vector2(wide * 0.92, wide * 0.80), 0.0, g.y - 1.0, g.y + high)
	lv.world.add_box(Vector2(g.x, g.z - wide * 1.0), Vector2(wide * 0.5, wide * 0.42), 0.0, g.y - 1.0, g.y + high * 0.48)


func _stone() -> Material:
	return SliceBoulders._mat if SliceBoulders._mat else SliceTask._mat(Color(0.47, 0.44, 0.40))


func _start() -> void:
	_live = true
	for g in d.groups:
		var top: float = lv.ground(g.at).y + g.high
		var many := []
		for w in g.who:
			var v := SliceVanara.new()
			v.set_meta("who", w[0])
			add_child(v)
			v.setup(w[1], Color(w[2]))
			v.scale = Vector3.ONE * float(w[3])
			v._now_and_then = INF
			v.position = Vector3(g.at[0] + w[4], top, g.at[1] + w[5])
			v.rotation.y = PI
			v.play_clip("Idle", 0.0)
			many.append({"v": v, "safe": false})
		_folk.append(many)
	_to("dry", float(d.groups[0].dry))


func _to(what: String, secs: float) -> void:
	phase = what
	left = secs
	_from = SliceCountry.WATER
	match what:
		"warn":
			lv.audio.play("roar", -16.0, 0.0)
			lv.audio.play("conch", -10.0, 0.0)
			lv.kick(0.12)
		"come":
			lv.audio.play("wind", 2.0, 0.0)
			lv.kick(0.25)


func _water(y: float) -> void:
	SliceCountry.WATER = y
	if lv.events._sea:
		lv.events._sea.position.y = y


## Nobody is out there any more.
func all_in() -> bool:
	return step >= d.groups.size()


func sign_at() -> Vector3:
	if all_in():
		return lv.ground(d.raise) + Vector3(0, 1.6, 0)
	if got:
		return lv.ground(d.at) + Vector3(0, 1.6, 0)
	var g: Dictionary = d.groups[step]
	return lv.ground(g.at) + Vector3(0, g.high + 1.8, 0)


func tick(dt: float) -> void:
	if on or not lv.story.holds(d.when):
		return
	if not _live:
		_start()
	_t += dt
	_tide(dt)
	_people(dt)
	_sweep(dt)
	var h := lv.hero
	if all_in():
		var p := lv.ground(d.raise)
		lv.guide.steps(["Everybody is safe on the dune", "Go to the ring and raise your hand"], 1)
		if lv.guide.spot(p, 1.6, "Raise your hand from here"):
			lv.guide.press("s_interact", "Raise your hand: the beach is empty")
			if Input.is_action_just_pressed("s_interact") and h.input_enabled:
				lv.loose.slow = 1.0
				h.play_action("Point_Up", 1.0, 0.2)
				finish()
		return
	var g: Dictionary = d.groups[step]
	var top := lv.ground(g.at)
	if not got:
		lv.loose.slow = 1.0
		var safe := phase == "dry" and left > 6.0
		if step == 0:
			lv.guide.steps(["Wait until the sea draws back", "Run out to the rock", "Bring them up to the dune before it comes again"], 1 if safe else 0)
		elif step == 1:
			lv.guide.steps(["Run out when the sea draws back", "If it comes: climb a rock and wait"], 0 if phase in ["dry", "out"] else 1)
		else:
			lv.guide.steps(["Laghu is far out", "Go from rock to rock"], 0 if phase in ["dry", "out"] else 1)
		if Vector2(h.position.x - top.x, h.position.z - top.z).length() < g.get("near", 4.2) and h.mover.grounded():
			lv.guide.press("s_interact", g.ask)
			if Input.is_action_just_pressed("s_interact") and h.input_enabled:
				_take(g)
	else:
		lv.loose.slow = float(g.get("pace", 1.0))
		lv.guide.steps(["Bring them up to the dune", "If the sea comes: climb a rock and wait"], 0 if phase in ["dry", "out"] else 1)
		if Vector2(h.position.x - d.at[0], h.position.z - d.at[1]).length() < d.r and h.mover.grounded():
			_home(g)


func _take(g: Dictionary) -> void:
	got = true
	lv.call_off()
	lv.audio.play("notice", -10.0)
	lv.hero.bare_hands(true)
	if g.get("says"):
		_speak(g.says[0], g.says[1], _folk[step][int(g.rides)].v if int(g.rides) >= 0 else _folk[step][0].v)


func _speak(who: String, words: String, by: Node3D) -> void:
	lv.hud.say(who, words, 2.2 + 0.06 * words.length(), by)


func _home(g: Dictionary) -> void:
	for i in _folk[step].size():
		var q: Dictionary = _folk[step][i]
		q.safe = true
		q.go = lv.ground([d.at[0] + 2.4 * (i - 1) - 2.0 + step * 1.3, d.at[1] - 4.2 - step * 1.5])
		if i == int(g.rides):
			q.v.position = lv.ground([lv.hero.position.x + 0.9, lv.hero.position.z - 0.4])
	got = false
	step += 1
	lv.loose.slow = 1.0
	lv.hero.bare_hands(false)
	lv.audio.play("bell", -10.0, 0.0)
	if g.get("home"):
		lv.hud.toast(g.home)


## Out, dry, a warning, in, high: over and over until the last one is home; then it lies far out and waits.
func _tide(dt: float) -> void:
	if all_in():
		_water(move_toward(SliceCountry.WATER, _still() - float(d.low), dt * 1.2))
		return
	left -= dt
	var g: Dictionary = d.groups[step]
	var low := _still() - float(d.low)
	var high := _still() + float(g.flood)
	match phase:
		"out":
			_water(lerpf(low, _from, smoothstep(0.0, OUT, left)))
			if left <= 0.0:
				_to("dry", float(g.dry))
		"dry":
			_water(move_toward(SliceCountry.WATER, low, dt * 1.5))
			if left <= 0.0:
				_to("warn", WARN)
		"warn":
			_water(low - 0.25 * sin(clampf(1.0 - left / WARN, 0.0, 1.0) * PI * 0.5))
			lv.hud.toast("The sea is coming back! Up the beach, or onto a rock!")
			if left <= 0.0:
				lv.hud.untoast("The sea is coming back! Up the beach, or onto a rock!")
				_to("come", COME)
		"come":
			_water(lerpf(high, _from, clampf(left / COME, 0.0, 1.0)))
			if left <= 0.0:
				_to("high", HIGH)
		"high":
			_water(high + 0.08 * sin(_t * 2.6))
			if left <= 0.0:
				_to("out", OUT)


## The water takes him with it, up to where the beach is dry.
func _sweep(dt: float) -> void:
	var h := lv.hero
	var m := h.mover
	var under := SliceCountry.WATER - m.pos.y
	var bed := lv.height_at(m.pos.x, m.pos.z)
	if phase in ["come", "high"] and (under > 0.45 or m.state == "swim") and SliceCountry.WATER - bed > 0.45 and m.state in ["ground", "swim"]:
		_swept = true
	if not _swept:
		return
	if SliceCountry.WATER - bed < 0.2 or m.pos.z < d.at[1]:
		_swept = false
		lv.stand_at(lv.ground([m.pos.x, m.pos.z]))
		if not _told.has("swept"):
			_told.swept = true
			lv.hud.toast("The sea has carried you up the beach. Wait until it draws back")
		return
	var to := m.pos + Vector3(-signf(m.pos.x) * minf(absf(m.pos.x), 1.0) * dt * 2.0, 0, -13.0 * dt)
	to = lv.world.collide(to, 0.4).p if m.pos.y < SliceCountry.WATER + 0.2 else to
	if to.z > m.pos.z - 5.0 * dt: # a rock lies in the way: past its side
		to = m.pos + Vector3(9.0 * dt * (1.0 if m.pos.x > lv.ground(d.groups[mini(step, d.groups.size() - 1)].at).x else -1.0), 0, 0)
	m.pos = Vector3(to.x, move_toward(m.pos.y, maxf(SliceCountry.WATER - 0.6, lv.height_at(to.x, to.z)), 9.0 * dt), to.z)
	m.vel = Vector3.ZERO
	h.position = m.pos
	if randf() < dt * 30.0:
		SliceBits.of(lv).throw("drop", 5, m.pos + Vector3(0, 0.8, 0), {"dir": Vector3(0, 1, -1), "spread": 50.0, "speed": [2.0, 5.0], "fall": 13.0, "life": [0.4, 0.9], "size": [0.05, 0.13], "colours": SliceOcean.FOAM})


func _people(dt: float) -> void:
	var h := lv.hero
	for n in _folk.size():
		var g: Dictionary = d.groups[n]
		var with: bool = n == step and got
		for i in _folk[n].size():
			var q: Dictionary = _folk[n][i]
			var v: SliceVanara = q.v
			var to := Vector3.INF
			if q.safe:
				to = q.go
			elif with and i == int(g.rides):
				_ride(v, h, g)
				continue
			elif with: # they can run, and they know the way
				to = lv.ground([d.at[0] + 2.4 * (i - 1) - 2.0 + n * 1.3, d.at[1] - 4.2 - n * 1.5])
			if to == Vector3.INF:
				var look := h.position - v.position
				v.rotation.y = lerp_angle(v.rotation.y, atan2(look.x, look.z), clampf(dt * 3.0, 0, 1))
				v.eyes.at = h.position + Vector3(0, 1.5, 0)
				v.play_clip("Talk_Loud" if n == step and fmod(_t + i * 1.7, 7.0) < 2.4 else "Idle", 0.3)
				continue
			var way := (to - v.position).slide(Vector3.UP)
			if way.length() < 0.3:
				v.play_clip("Idle", 0.3)
				v.rotation.y = lerp_angle(v.rotation.y, 0.0, clampf(dt * 3.0, 0, 1))
				q.safe = true
				q.go = to
				continue
			var p := v.position + way.normalized() * minf(7.4 * dt, way.length())
			var floor_ := maxf(lv.height_at(p.x, p.z), minf(SliceCountry.WATER - 0.35, d.groups[n].high * 0.0 + lv.height_at(p.x, p.z) + 0.6))
			v.position = Vector3(p.x, move_toward(v.position.y, floor_, dt * (7.0 if v.position.y > floor_ else 20.0)), p.z)
			v.rotation.y = lerp_angle(v.rotation.y, atan2(way.x, way.z), clampf(dt * 9.0, 0, 1))
			v.play_clip("Jog_Fwd", 0.15, v.stride_rate("Jog_Fwd", 7.4))


## In his arms or on his back.
func _ride(v: SliceVanara, h: SliceHero, g: Dictionary) -> void:
	var turn := Basis(Vector3.UP, h.facing)
	var b := h.skel.find_bone("DEF-spine.003")
	var chest: Vector3 = h.skel.global_transform * h.skel.get_bone_global_pose(b).origin
	var size := v.scale
	v.play_clip("Sit", 0.2)
	if g.get("how", "back") == "back": # his chest against Angada's back
		v.global_position = chest + turn * Vector3(0, -0.42, -0.30)
		v.rotation = Vector3(0, h.facing, 0)
	else:
		v.global_position = chest + turn * Vector3(0.10, -0.12, 0.34)
		v.rotation = Vector3(0, h.facing + PI * 0.62, 0)
	v.scale = size


func _gone() -> void:
	for many in _folk:
		for q in many:
			if is_instance_valid(q.v):
				q.v.queue_free()
	_folk.clear()
	_live = false


## He fell or left the level: whom he has brought home stays there.
func again() -> void:
	got = false
	lv.loose.slow = 1.0


func solved() -> void:
	step = d.groups.size()


func memory() -> Dictionary:
	return {"on": on, "step": step}


func recall(m: Dictionary) -> void:
	super(m)
	_gone()
	step = int(m.get("step", 0))
	got = false
	if on:
		step = d.groups.size()
	elif lv.events:
		_water(_still())


func _process(_dt: float) -> void:
	if on and _live and is_instance_valid(lv.played) and lv.played.on: # in the closing scene they stand behind the picture
		_gone()
		_water(_still())
