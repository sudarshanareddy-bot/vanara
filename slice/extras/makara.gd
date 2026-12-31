class_name SliceMakaraBound
extends SliceExtra
## The Makara, the greatest beast of the sea, in Ravana's chains (chapter 8). He is never killed. Three chains, each asks for
## one step more of the Ocean's power: 1 a wave drives a wreck into his jaws, he bites it and lies still; 2 on a road
## through the sea he lunges, and must bite his own chain; 3 a pillar lifts his neck, and then the whole sea opens the ring.
## "at": where his neck comes from; "shore" [x, z]: the edge of the bank he strikes at; "anchor": the stone on the sea floor.
## Its last part, the great wave, is a scene (the step after it). `bears`: his back under the bridge, for that scene.

const REST := 1.5
const HELD := 11.0

var oc: SliceOcean
var body: SliceBeast
var state := "sleep" ## sleep, wait, aim, bite, held, back, lifted
var chain := 0 ## how many are open
var took := 0.0
var _t := 0.0
var _st := 0.0
var _spot := Vector3.ZERO
var _head := Vector3.ZERO ## where his jaws are now
var _to := Vector3.ZERO
var _mark: MeshInstance3D
var _chains: Array[SliceSeaChain] = []
var _wreck := {}
var _said := {}
var _gape := 0.1
var _bitten := false
var _lifted := 0.0
var _great: Node3D
var _beam: Node3D
var _spine := Curve3D.new()
var _sign := Vector3.INF ## what he has to do next is there


func first() -> Dictionary:
	return {"shore": [0, 0], "anchor": [0, 0], "wreck": [0, 0], "way": [], "back": [0, 0], "when": []}


func begin() -> void:
	global_transform = Transform3D.IDENTITY
	oc = SliceOcean.of(lv)
	oc.add_way(d.way[0], Vector3(d.way[1][0], 0, d.way[1][1]), Vector3(d.way[2][0], 0, d.way[2][1]), d.way[3])["ok"] = func(): return chain >= 1 # first the wreck
	body = SliceBeast.new()
	add_child(body)
	body.set_meta("hangs", true)
	body.hide()
	_beam = SliceSeaThings.make("wreck", Vector3(1.5, 1.1, 3.6), 1) # what is left of it, across his teeth
	body._head.add_child(_beam)
	_beam.position = Vector3(0, -0.35, 2.3)
	_beam.rotation = Vector3(0, PI / 2, 0.2)
	_beam.hide()
	for i in 3:
		var c := SliceSeaChain.new(60)
		c.scale = Vector3.ONE
		add_child(c)
		c.hide()
		_chains.append(c)
	SliceSeaChain.anchor(lv, _low(d.anchor[0], d.anchor[1]))
	oc.heavies.append({"at": func(): return _under() if chain == 2 and state != "sleep" else Vector3(9999, 0, 0), "r": 4.0})
	oc.lifted.connect(func(_a, _b): _raised())
	oc.waved.connect(_waved)
	_mark = MeshInstance3D.new()
	var disc := PlaneMesh.new()
	disc.size = Vector2(5.2, 5.2)
	_mark.mesh = disc
	_mark.material_override = SliceFx.ring_mat(Color(1.0, 0.35, 0.12))
	_mark.set_meta("hangs", true)
	add_child(_mark)
	_mark.hide()
	_head = _home()


func _low(x: float, z: float) -> Vector3:
	return Vector3(x, lv.height_at(x, z), z)


func sign_at() -> Vector3:
	return _sign if _sign != Vector3.INF else _home() + Vector3(0, 3, 0)


func _point(goal: String, at: Vector3, tip := "", reach := 12.0) -> void:
	_sign = Vector3(at.x, maxf(at.y, SliceCountry.WATER) + 1.6, at.z)
	oc.lead(d.opens[0], goal, at, tip, reach)


## What comes next, said and shown: one line for each step of his three chains.
func _lead(on_road: bool) -> void:
	oc.asks = ""
	match chain:
		0:
			if state == "held":
				_point("Strike the ring on his neck, quickly", body._pts[SliceBeast.CHAINS[0]], "[s_attack]  Strike the ring", 7.0)
			elif not _wreck.is_empty():
				if lv.hero.position.distance_to(_wreck.at) < 15.0:
					oc.asks = "wave"
				_point("Send a wave that drives the wreck into his jaws", _wreck.at, SliceOcean.with_gift("Send a wave at the wreck, towards him"), 9.0)
		1:
			var stone := _low(d.anchor[0], d.anchor[1])
			if oc.road.is_empty():
				_point("Open the sea and go down to his second chain", oc.way_end(d.way[0]).get("at", stone), SliceOcean.with_gift("Open the sea"), 10.0)
			elif oc.ours.get("id", "") != d.way[0]:
				_point("Let the sea close behind you, then open it beside him", stone, SliceOcean.with_gift("Let the sea close"), 60.0)
			elif state in ["aim", "bite"] and on_road:
				_point("Get away from the stone!", stone, "[s_dodge]  Out of the red ring", 6.0)
			else:
				_point("Stand on the stone that his chain runs over, and wait until he aims at you", stone)
		2:
			if state == "lifted":
				oc.asks = "wave"
				_point("Call the whole sea: send a wave at him", _neck(), SliceOcean.with_gift("Send a wave at him"), 40.0)
			elif oc.pillar.is_empty():
				_point("Raise the water under his neck", _under(), SliceOcean.with_gift("Raise the water under his neck"), 17.0)


func _base() -> Vector3:
	return _low(d.at[0], d.at[1])


func _dir() -> Vector3:
	return ((Vector3(d.shore[0], 0, d.shore[1]) - Vector3(d.at[0], 0, d.at[1])) as Vector3).normalized()


## His head when he waits: high over the water, half way to the bank.
func _home() -> Vector3:
	return _base() + _dir() * (9.5 + 0.8 * sin(_t * 0.5)) + _dir().cross(Vector3.UP) * (2.2 * sin(_t * 0.37) - 2.0) + Vector3(0, SliceCountry.WATER - _base().y + 4.9 + 0.5 * sin(_t * 0.9), 0)


## The place on the water under his neck.
func _neck() -> Vector3:
	return _base() + _dir() * 4.5 + Vector3(0, SliceCountry.WATER - _base().y, 0)


## Where the water must rise to bear his neck; it can be reached from the bank.
func _under() -> Vector3:
	return _base() + _dir() * 7.5 + Vector3(0, SliceCountry.WATER - _base().y, 0)


func _go(s: String) -> void:
	state = s
	_st = 0.0


func _say(key: String, who: String, what: String, secs := 5.0) -> void:
	if not _said.has(key):
		_said[key] = true
		lv.hud.say(who, what, secs, lv.hero if who == "Angada" else null)


func tick(dt: float) -> void:
	_t += dt
	_st += dt
	if on:
		if state != "carry":
			state = "carry"
			body.show()
		return _carry(dt)
	if state == "hand":
		return _hand(dt)
	if state == "sleep":
		if lv.story.holds(d.when) and lv.hero.position.distance_to(_neck()) < 34.0:
			body.show()
			_head = _base()
			_wreck = oc.add_float({"id": "bait", "kind": "wreck", "at": d.wreck, "yaw": 100, "size": [3.0, 2.6, 7.6]})
			for c in _chains.slice(chain):
				c.show()
			lv.audio.play_at("slam", _neck(), 3.0, 0.4)
			lv.kick(0.5)
			_go("wait")
		return
	var h := lv.hero
	var on_road := oc._in_road(h.position)
	if not lv.in_scene():
		_lead(on_road)
	match state:
		"wait":
			_to = _home()
			_gape = 0.12 + 0.05 * sin(_t * 1.1)
			if _st > 2.0:
				_say("nila", "Nila", "Kill it, Angada! It's swallowed half the bridge!", 4.5)
			if _st > 5.0:
				_say("pain", "Angada", "It's in pain, that's all! I know what that looks like!", 5.0)
			if _st > 9.0 and chain == 0:
				_say("wreck", "Angada", "He bites at everything that comes near. Then let's give him something to bite.", 6.0)
			if _st > 3.0 and chain == 1:
				_say("floor", "Angada", "The next chain goes down to the sea floor. I'd have to go down there myself.", 6.0)
			if _st > 3.0 and chain == 2:
				_say("deep", "Angada", "The last one has grown into his flesh. The water has to bear his neck first.", 6.0)
			var far := (h.position - _neck()).length()
			if _st > (1.8 if on_road else 3.2) and (on_road or far < 17.0) and h.position.y < SliceCountry.WATER + 5.0:
				_spot = h.position
				_spot.y = lv.height_at(_spot.x, _spot.z)
				_mark.global_position = _spot + Vector3(0, 0.12, 0)
				_mark.show()
				_go("aim")
		"aim":
			_to = _home() - _dir() * 2.2 * smoothstep(0.0, 0.9, _st) + Vector3(0, 1.6, 0)
			_gape = 0.62
			if _st > 1.0:
				_go("bite")
				_bitten = false
		"bite":
			_to = _spot + Vector3(0, 1.15, 0)
			if _st > 0.24 and not _bitten:
				_bitten = true
				_mark.hide()
				_gape = 0.05
				lv.kick(0.5)
				lv.audio.play_at("slam", _spot, 2.0, 0.6)
				SliceFx.burst(lv, _spot, "dust", Vector3.UP, 1.6)
				var stone := _low(d.anchor[0], d.anchor[1])
				if chain == 1 and on_road and ((_spot - stone) * Vector3(1, 0, 1)).length() < 3.6:
					_open("He has bitten through his own chain")
					return
				if ((h.position - _spot) * Vector3(1, 0, 1)).length() < 2.5:
					h.take_hit(16.0, _spot - _dir())
					h.knock((h.position - _spot).normalized() if h.position.distance_to(_spot) > 0.3 else _dir())
				if chain == 1 and on_road:
					_say("bait", "Angada", "His own chain runs over that stone. If I stand there when he bites...", 6.0)
			if _st > REST:
				_go("wait")
		"held": # the wreck is in his teeth, his neck lies on the edge of the bank
			_gape = 0.4
			_to = _rest_at()
			if _st > HELD:
				_give_back()
				_go("wait")
		"back":
			_to = _home() + Vector3(0, 2, 0)
			_gape = 0.5
			if _st > 2.5:
				_go("wait")
		"lifted":
			_to = _under() + _dir() * 6.0 + Vector3(0, 5.6, 0)
			_gape = 0.18
			_lifted = minf(_lifted + dt, 1.0)
			if oc.pillar.is_empty():
				_go("wait")
	if chain == 0 and state in ["wait", "aim"] and not _wreck.is_empty() and ((_wreck.at - _reach()) * Vector3(1, 0, 1)).length() < 6.0:
		_mark.hide()
		_wreck.held = true
		_wreck.node.hide()
		_wreck.at = _base() - _dir() * 6.0
		_beam.show()
		lv.audio.play_at("slam", _wreck.at, 2.0, 0.7)
		SliceBits.of(lv).throw("shard", 30, _wreck.at + Vector3(0, 1, 0), {"dir": Vector3.UP, "spread": 70.0, "speed": [3.0, 8.0], "fall": 13.0, "life": [0.6, 1.4], "size": [0.08, 0.3], "colours": [Color(0.32, 0.2, 0.11), Color(0.5, 0.36, 0.2)]})
		lv.hud.toast("His teeth are caught in the wreck. The ring on his neck lies within reach")
		took = 0.0
		_go("held")
	_pose(dt)


## Where a wreck drifts into his jaws.
func _reach() -> Vector3:
	return _neck() + _dir() * 3.5


func _rest_at() -> Vector3:
	var p := Vector3(d.shore[0], 0, d.shore[1])
	p += _dir() * 4.8
	return Vector3(p.x, lv.height_at(p.x, p.z) + 1.25, p.z)


func _give_back() -> void:
	_wreck.held = false
	_wreck.node.show()
	_beam.hide()
	_wreck.at = _wreck.home


func _pose(dt: float) -> void:
	_head = _head.lerp(_to, 1.0 - exp(-(11.0 if state == "bite" else 2.2) * dt))
	var base := _base() + Vector3(0, -1.0, 0)
	# his neck swings out to the side, so that one sees its length and the chains on it
	var top := base.lerp(_head, 0.42) + Vector3(0, maxf(9.6 - (_head - base).length() * 0.10, 6.0), 0) - _dir() * 1.5 + _dir().cross(Vector3.UP) * 6.5
	if state in ["lifted", "hand"]: # the pillar of water stands under it
		var k := smoothstep(0.0, 1.0, _lifted)
		top = top.lerp(_under() + Vector3(0, 9.4, 0) - _dir() * 1.5, k)
	var ahead := (_head - top).normalized()
	if state in ["wait", "aim", "back", "lifted"]: # he looks at the one down there
		ahead = ahead.lerp((lv.hero.position + Vector3(0, 1.5, 0) - _head).normalized(), 0.75).normalized()
	elif state == "held":
		ahead = (_dir() + Vector3(0, -0.12, 0)).normalized()
	elif state == "bite":
		ahead = (ahead + Vector3.DOWN * 0.4).normalized()
	var at := _head - ahead * 2.6 # the head hangs behind its jaws
	body._pts.clear()
	for i in SliceBeast.RINGS + 1:
		var s := i / float(SliceBeast.RINGS)
		var a := base.lerp(top, s)
		var b := top.lerp(at - ahead * 1.2, s)
		body._pts.append(a.lerp(b, s).lerp(at, smoothstep(0.86, 1.0, s)))
	_dress(at, ahead, dt)
	for i in 3:
		var k: int = SliceBeast.CHAINS[i]
		_chains[i].visible = i >= chain
		if i >= chain:
			var foot := _low(d.anchor[0], d.anchor[1]) + Vector3(0, 0.95, 0) if i == 1 else base + Vector3(-5.0 + 5.0 * i, 0.6, -2.0)
			_chains[i].hang(body._pts[k] - Vector3(0, SliceBeast._thick(k), 0), foot, 0.7, _base().y)


func _dress(at: Vector3, ahead: Vector3, dt: float) -> void:
	body._draw_neck()
	body._head.global_position = at
	body._head.look_at(at - ahead, Vector3.UP)
	body._jaw.rotation.x = lerpf(body._jaw.rotation.x, _gape, clampf(dt * 9.0, 0, 1))
	var n := SliceBeast.RINGS
	for i in body._spines.size():
		var k := n - 1 - i * 2
		var along := (body._pts[k + 1] - body._pts[k - 1]).normalized()
		var out := along.cross(Vector3(0.01, 0, 1)).normalized().cross(along).normalized()
		out = -out if out.y < 0.0 else out
		body._spines[i].global_transform = Transform3D(Basis(Quaternion(Vector3.UP, (out - along * 0.75).normalized())), body._pts[k] + out * (SliceBeast._thick(k) + 0.25))
	for i in 3:
		var k: int = SliceBeast.CHAINS[i]
		body._chains[i].visible = i >= chain
		body._chains[i].global_transform = Transform3D(Basis(Quaternion(Vector3.BACK, (body._pts[k + 1] - body._pts[k - 1]).normalized())).scaled(Vector3.ONE * (SliceBeast._thick(k) + 0.12) / 1.86), body._pts[k])


func struck(h: SliceHero, c: Dictionary) -> void:
	if state != "held" or on:
		return
	var at: Vector3 = body._pts[SliceBeast.CHAINS[0]]
	var to := (at - h.position) * Vector3(1, 0, 1)
	if to.length() > 5.6 or to.length() > 1.5 and to.normalized().dot(h.forward()) < 0.2:
		return
	var heavy: bool = c.dmg >= 22.0
	took += 2.0 if heavy else 1.0
	SliceFx.burst(lv, h.position + h.forward() * 1.6 + Vector3(0, 1.2, 0), "spark", Vector3.UP, 1.4 if heavy else 0.8)
	lv.audio.play_at("slam", at, -3.0, 1.5)
	lv.kick(0.25)
	if took >= 5.0:
		_open("The first chain is open")
		oc.drop_float(_wreck)
		_beam.hide()
		_wreck = {}


func _open(says: String) -> void:
	_chains[chain].snap(lv, body._pts[SliceBeast.CHAINS[chain]])
	chain += 1
	_mark.hide()
	lv.hud.toast(says)
	_go("back")


func _raised() -> void:
	if chain == 2 and state != "sleep" and oc.on_pillar(_under(), 5.5):
		_go("lifted")
		_lifted = 0.0
		oc.pillar.stay = 14.0
		lv.hud.toast("The water bears his neck, but the ring is too deep for any mace. Call the whole sea: a wave")


## The whole sea: the great wave of the scene that follows.
func _waved(_from: Vector3, _dir2: Vector3, _far: float) -> void:
	if state == "lifted":
		_mark.hide()
		oc.asks = ""
		_point("The whole sea comes to help him", _neck())
		oc._end_wave.call_deferred()
		oc.pillar.stay = 60.0
		lv.audio.play_at("slam", _neck(), 4.0, 0.3)
		_go("hand")


## One wave, higher than the bridge: it comes, stands still above them like a hand, and lays itself down.
func _hand(dt: float) -> void:
	if _great == null:
		_great = SliceGlory.roller(lv, 15.0)
		_great.rotation.y = atan2(_dir().x, _dir().z)
	var k := smoothstep(0.0, 3.2, _st)
	var down := smoothstep(5.0, 7.2, _st)
	_great.global_position = _neck() - _dir() * lerpf(36.0, 9.0, k) + Vector3(0, -0.2 - 4.0 * down, 0)
	_great.scale = Vector3(2.7, lerpf(0.5, 2.5, k) * (1.0 - 0.92 * down), 2.4)
	SliceGodFx.sea_level(_great, 1.0 if _st < 5.4 else -(_st - 5.4) * 0.5, minf(_st, 3.0) + 0.2)
	lv.kick(0.10 * k * (1.0 - down))
	if _st < 11.0:
		var back := lv.hero.position + _dir() * 5.5 - _dir().cross(Vector3.UP) * 2.0
		lv.frame_shot(Vector3(back.x, SliceCountry.WATER + 3.4, back.z), _neck() + Vector3(0, 5.5 - 2.5 * down, 0), 56.0, 1.0, 1.2)
	_to = _under() + _dir() * 6.0 + Vector3(0, lerpf(5.6, 2.2, down), 0)
	if down > 0.6:
		if not oc.pillar.is_empty():
			oc.pillar.stay = minf(oc.pillar.stay, oc.pillar.age)
		_lifted = move_toward(_lifted, 0.0, dt * 0.5)
	_gape = 0.15
	if _st > 5.6 and chain == 2:
		chain = 3
		_chains[2].snap(lv, body._pts[SliceBeast.CHAINS[2]])
		SliceBits.of(lv).throw("drop", 160, _neck() + Vector3(0, 4, 0), {"dir": Vector3.UP, "spread": 80.0, "speed": [4.0, 11.0], "round": 5.0, "fall": 11.0, "life": [0.8, 2.0], "size": [0.06, 0.2], "colours": SliceOcean.FOAM})
	if _st > 8.6:
		_say("free", "Angada", "It's open. Nothing's holding you any more.", 5.0)
	_pose(dt)
	if _st > 7.4 and is_instance_valid(_great):
		_great.hide()
	if _st > 13.0: # he does not understand it at first; then he feels it
		_great.queue_free()
		finish()


## He has swum under the bridge, and bears it over the deepest place: his back on both sides of it, his head beside it.
func _carry(dt: float) -> void:
	var w := SliceCountry.WATER + 0.12 * sin(_t * 0.7)
	var x: float = d.back[0]
	var z: float = d.back[1]
	_spine.clear_points()
	for p in [[17, -4.5, 5], [10, -0.7, 3], [5.5, -1.9, 1], [0, -3.2, 0], [-5.5, -1.7, 0], [-9.5, -0.2, 2], [-12, 2.6, 5], [-13, 4.2, 8.5]]:
		_spine.add_point(Vector3(x + p[0], w + p[1], z + p[2]))
	for i in _spine.point_count:
		var t := (_spine.get_point_position(mini(i + 1, _spine.point_count - 1)) - _spine.get_point_position(maxi(i - 1, 0))) / 6.0
		_spine.set_point_in(i, -t)
		_spine.set_point_out(i, t)
	body._pts.clear()
	for i in SliceBeast.RINGS + 1:
		body._pts.append(_spine.sample_baked(_spine.get_baked_length() * i / SliceBeast.RINGS))
	_gape = 0.06
	var at: Vector3 = body._pts[-1]
	_dress(at, (lv.hero.position + Vector3(0, 1, 0) - at).normalized().lerp(Vector3(-0.3, -0.1, 1).normalized(), 0.55).normalized(), dt)


func again() -> void:
	_mark.hide()
	if state != "sleep" and not on:
		if state == "held":
			_give_back()
		_go("wait")


## He bears the bridge, also in a scene, where nothing ticks.
func solved() -> void:
	on = true
	chain = 3
	state = "carry"
	for c in _chains:
		c.hide()
	body.show()
	_carry(0.0)


func memory() -> Dictionary:
	return {"on": on, "chain": chain}


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		return solved()
	chain = int(m.get("chain", 0))
	for i in 3:
		_chains[i].visible = i >= chain and state != "sleep"
