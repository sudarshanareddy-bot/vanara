extends SliceExtra
## Shuka as a green bird, caught without hurting him. He sits high on one of several places round the camp. Who comes near drives him
## to the next free place, always the same way round. A friend who stands at a place closes it. When the places he could reach are
## closed, he has nowhere left: then he can be caught in both hands.
## "places" [{"at" [x, z], "kind": mast | rock | tree | boat | bales, "name": "the mast"}, ...] in the order he flies;
## "rounds" [{"places": [numbers], "friends": how many, "reach": how many places on he can fly}, ...]; "friends" [ids of people.json];
## "when": facts; "says" {"slip": [who, words], "wide": ..}. Nothing can be lost: a friend can always be called somewhere else.

const NEAR := 6.0 ## so near he does not let anybody come
const POST := 3.0
const HIGH := {"mast": 3.5, "rock": 2.7, "tree": 3.2, "boat": 2.3, "bales": 2.5}

var bird: SliceVanara
var at := 0 ## the number of the place where he sits
var from := Vector3.ZERO
var fly := -1.0 ## 0 to 1 on his way
var round_ := 0
var flights := 0
var mates: Array = [] ## {who, v, post (-1: beside the fire), home}
var _perch: Array[Vector3] = []
var _live := false
var _t := 0.0
var _said := 0
var _turn := 0 ## whose turn it is to be called next
var _grab := -1.0
var _told := {}


func first() -> Dictionary:
	return {"places": [], "rounds": [], "friends": ["chapala", "nila"], "when": [], "home": [0, 0]}


func keeps_clear(x: float, z: float) -> bool:
	return d.places.any(func(q): return Vector2(x - q.at[0], z - q.at[1]).length() < 5.0)


func begin() -> void:
	global_transform = Transform3D.IDENTITY
	for q in d.places:
		var g := lv.ground(q.at)
		var n := Node3D.new()
		add_child(n)
		n.position = g
		n.rotation.y = deg_to_rad(q.get("yaw", 0.0))
		_build(n, q.kind)
		_perch.append(g + Vector3(0, HIGH[q.kind], 0))
		lv.world.add_box(Vector2(g.x, g.z), Vector2.ONE * {"mast": 0.16, "rock": 1.0, "tree": 0.35, "boat": 0.9, "bales": 0.9}[q.kind], n.rotation.y, g.y - 1.0, g.y + HIGH[q.kind] - (0.05 if q.kind in ["rock", "bales", "boat"] else 0.4))


func _build(n: Node3D, kind: String) -> void:
	var wood := SliceTask._mat(Color(0.36, 0.25, 0.16))
	var bark := SliceTask._mat(Color(0.47, 0.42, 0.36))
	match kind:
		"mast":
			SliceTask._rod(Vector3(0, -0.6, 0), Vector3(0, 3.45, 0), 0.10, wood, n)
			SliceTask._rod(Vector3(-0.9, 2.75, 0), Vector3(0.9, 2.75, 0), 0.055, wood, n)
			for s in [-1.0, 1.0]:
				SliceTask._rod(Vector3(0, 2.75, 0), Vector3(1.5 * s, 0.02, 0.5), 0.018, bark, n)
			var c := SliceProps.make("rope")
			n.add_child(c)
			c.position = Vector3(0.7, 0, 0.5)
		"rock":
			SliceStageThings._rocks(n, [[0.0, -0.3, 0.0, 1.35, 3.0, 1.25], [1.15, -0.2, 0.3, 0.75, 1.3, 0.7], [-0.95, -0.2, 0.5, 0.7, 1.0, 0.65]], 6)
		"tree": # long dead, bleached by the salt
			SliceTask._rod(Vector3(0, -0.5, 0), Vector3(0.12, 1.7, 0.05), 0.22, bark, n)
			SliceTask._rod(Vector3(0.12, 1.6, 0.05), Vector3(-0.05, 3.15, 0.0), 0.13, bark, n)
			for b in [[1.5, 1.2, 2.6, 0.3], [1.9, -1.1, 2.9, 0.2], [2.4, 0.7, 3.4, -0.6], [2.3, -0.5, 3.3, 0.7]]:
				SliceTask._rod(Vector3(0.06, b[0], 0.03), Vector3(b[1], b[2], b[3]), 0.06, bark, n)
		"boat": # drawn up and turned over on two logs
			SliceStageThings._rocks(n, [[0.0, -0.1, 0.0, 0.95, 0.9, 0.7]], 2)
			var hull := SliceStageThings._body(n, [[Vector3(0, 0.75, 0), 1.9, 0.78], [Vector3(0, 1.35, 0), 1.75, 0.66], [Vector3(0, 1.95, 0), 1.35, 0.40], [Vector3(0, 2.28, 0), 0.7, 0.10]], 14, 0.03, 5, wood)
			if hull is Node3D:
				hull.name = "Hull"
		"bales":
			for q in [[-0.5, 0.0, 0.0, 1.0], [0.5, 0.0, 0.1, 1.0], [0.0, 0.85, 0.05, 1.0], [0.05, 1.65, 0.0, 1.0]]:
				SliceStageThings._body(n, [[Vector3(q[0], q[1] - 0.05, q[2]), 0.50, 0.46], [Vector3(q[0], q[1] + 0.42, q[2]), 0.58, 0.54], [Vector3(q[0], q[1] + 0.86, q[2]), 0.48, 0.44]], 12, 0.06, int(q[1] * 7.0) + 3, SliceTask._mat(Color(0.66, 0.55, 0.36) if q[0] > 0.0 else Color(0.57, 0.44, 0.28)))


func _ring() -> Array:
	return d.rounds[round_].places


func _closed(p: int) -> bool:
	return mates.any(func(m): return m.post == p)


## Where he flies next, or -1: he has nowhere left.
func next_place() -> int:
	var r := _ring()
	var i := r.find(at)
	for k in range(1, int(d.rounds[round_].reach) + 1):
		var p: int = r[(i + k) % r.size()]
		if not _closed(p) and p != at:
			return p
	return -1


func _start() -> void:
	_live = true
	at = _ring()[0]
	bird = SliceVanara.new()
	bird.set_meta("who", "")
	add_child(bird)
	bird.setup("parrot")
	from = _perch[at] + Vector3(4, 5, 4)
	fly = 0.0
	for i in d.friends.size():
		var who: String = d.friends[i]
		var p: Dictionary = SliceStory.read("people")[who]
		var v := SliceVanara.new()
		v.set_meta("who", who)
		add_child(v)
		v.setup(p.look, Color(p.tint) if p.get("tint") else Color.WHITE)
		var home := lv.ground([d.home[0] + 1.7 * (i - 0.5), d.home[1] + 0.8])
		v.position = home
		mates.append({"who": who, "name": String(p.name).get_slice(",", 0), "v": v, "post": -1, "home": home})


func _crew() -> int:
	return int(d.rounds[round_].friends)


func sign_at() -> Vector3:
	return bird.position + Vector3(0, 0.8, 0) if is_instance_valid(bird) else lv.ground(d.at)


func _speak(key: String, who: String, words: String) -> void:
	if not _told.has(key):
		_told[key] = true
		var m := mates.filter(func(q): return q.who == who)
		lv.hud.say("Angada" if who == "angada" else SliceStory.read("people")[who].name.get_slice(",", 0), words, 2.0 + 0.06 * words.length(), lv.hero if who == "angada" else m[0].v if not m.is_empty() else null)


func tick(dt: float) -> void:
	if on or not lv.story.holds(d.when):
		return
	if not _live:
		_start()
	_t += dt
	_fly(dt)
	for m in mates:
		_run(m, dt)
	if _grab >= 0.0:
		_catch(dt)
		return
	var h := lv.hero
	if fly < 0.0:
		var far := Vector2(h.position.x - _perch[at].x, h.position.z - _perch[at].z).length()
		var to := next_place()
		if far < NEAR and to >= 0:
			from = bird.position
			at = to
			fly = 0.0
			flights += 1
			lv.audio.play_at("swing1", bird.position, -10.0, 1.7)
			if flights == 1:
				_speak("a", "chapala", "He's off! Look, he went on to %s." % d.places[at].name)
			elif flights == 3:
				_speak("b", "chapala", "He always goes the same way round. Put me where he wants to go next!")
		elif far < POST + 0.6 and to < 0:
			lv.guide.press("s_interact", "Catch him in both hands")
			if Input.is_action_just_pressed("s_interact") and h.input_enabled:
				_grab = 0.0
				lv.call_off()
			_steps(2)
			return
		elif to < 0:
			_steps(2)
			lv.guide.spot(lv.ground(d.places[at].at) + (h.position - _perch[at]).slide(Vector3.UP).normalized() * 1.9, 1.4, "He has nowhere left to go")
			return
	_offer(h)


## A friend can be posted wherever the bird does not sit.
func _offer(h: SliceHero) -> void:
	var all := 0
	for m in mates.slice(0, _crew()):
		if m.post >= 0:
			all += 1
	_steps(0 if flights == 0 else 1)
	for p in _ring():
		var g := lv.ground(d.places[p].at)
		if Vector2(h.position.x - g.x, h.position.z - g.z).length() > POST or p == at or _closed(p):
			continue
		var who: Dictionary = {}
		for m in mates.slice(0, _crew()):
			if m.post < 0:
				who = m
				break
		if who.is_empty(): # all are posted: the one who has stood longest comes here
			who = mates[_turn % _crew()]
		lv.guide.press("s_interact", "%s %s here" % ["Post" if who.post < 0 else "Call", who.name])
		if Input.is_action_just_pressed("s_interact") and h.input_enabled:
			who.post = p
			_turn = mates.find(who) + 1
			h.play_action("Point", 1.2, 0.15)
			lv.audio.play("notice", -12.0)
			if _said < 2:
				_said += 1
				_speak("p%d" % _said, who.who, "I'm coming! He won't sit here now." if _said == 1 else "Not here either!")
		return


func _steps(now: int) -> void:
	var n := _crew()
	if round_ == 0:
		lv.guide.steps(["Go up to the green bird and see where he flies", "Post Chapala at the place he flies to next", "Go to the bird"], now)
	elif round_ == 1:
		lv.guide.steps(["He can skip one place now", "Close the next two places in his way", "Go to the bird"], maxi(now, 1))
	else:
		lv.guide.steps(["Close the next %d places in his way" % n, "Go to the bird"], maxi(now - 1, 0))


func _fly(dt: float) -> void:
	if not is_instance_valid(bird):
		return
	var to := _perch[at]
	if fly >= 0.0:
		var n := from.distance_to(to)
		fly = minf(fly + dt * 8.5 / maxf(n, 3.0), 1.0)
		var k := smoothstep(0.0, 1.0, fly)
		var p := from.lerp(to, k) + Vector3(0, sin(k * PI) * minf(3.2, n * 0.22), 0)
		var way := p - bird.position
		if Vector2(way.x, way.z).length() > 0.002:
			bird.rotation.y = lerp_angle(bird.rotation.y, atan2(way.x, way.z), clampf(dt * 9.0, 0, 1))
		bird.position = p
		bird.play_clip("flap", 0.1)
		if fly >= 1.0:
			fly = -1.0
	elif _grab < 0.0:
		bird.position = to
		bird.play_clip("Idle" if next_place() >= 0 else "flap", 0.15)
		var look := lv.hero.position - to
		bird.rotation.y = lerp_angle(bird.rotation.y, atan2(look.x, look.z), clampf(dt * 3.0, 0, 1))


func _run(m: Dictionary, dt: float) -> void:
	var v: SliceVanara = m.v
	var to: Vector3 = m.home
	if m.post >= 0:
		var g := lv.ground(d.places[m.post].at)
		var side: Vector3 = (lv.ground(d.home) - g).slide(Vector3.UP).normalized()
		to = g + side * 2.0
	var way := (to - v.position).slide(Vector3.UP)
	if way.length() > 0.15:
		var step := way.normalized() * minf(6.2 * dt, way.length())
		var p: Vector3 = lv.world.collide(v.position + step, 0.35).p
		if p.distance_to(v.position) < step.length() * 0.3: # round what stands in his way
			p = v.position + step
		v.position = Vector3(p.x, lv.height_at(p.x, p.z), p.z)
		v.rotation.y = lerp_angle(v.rotation.y, atan2(way.x, way.z), clampf(dt * 9.0, 0, 1))
		v.play_clip("Jog_Fwd", 0.15, v.stride_rate("Jog_Fwd", 6.2))
	else:
		var look: Vector3 = (bird.position if is_instance_valid(bird) else lv.hero.position) - v.position
		v.rotation.y = lerp_angle(v.rotation.y, atan2(look.x, look.z), clampf(dt * 4.0, 0, 1))
		v.play_clip("Stay" if m.post >= 0 else "Idle", 0.3)
		v.eyes.at = bird.position if is_instance_valid(bird) else Vector3.INF


## He springs up and closes both hands round him. Twice the bird gets out of them, and the circle grows wider; the third time he holds him.
func _catch(dt: float) -> void:
	var h := lv.hero
	var before := _grab
	_grab += dt
	if before == 0.0:
		h.turn_towards(_perch[at] - h.position, 1.0, 100.0)
		h.mover.jump(Vector3.ZERO)
	if before < 0.45 and _grab >= 0.45:
		lv.audio.play_at("swing0", bird.position, -8.0, 1.4)
		if round_ + 1 < d.rounds.size():
			SliceFx.burst(lv, bird.position, "leaves", Vector3.UP, 0.5)
			round_ += 1
			for m in mates:
				m.post = -1
			_turn = 0
			flights = 3
			var r := _ring()
			from = bird.position
			at = r[0] if r[0] != at else r[1]
			fly = 0.0
			_speak("w%d" % round_, "angada", "Nearly! He slipped through my fingers." if round_ == 1 else "Careful. Don't hurt him.")
			lv.hud.toast("Now he flies a wider circle" if round_ == 1 else "He is frightened, and flies round the whole camp")
		else:
			bird.visible = false
			lv.kick(0.15)
	if _grab > 1.1:
		_grab = -1.0
		if round_ + 1 == d.rounds.size() and not bird.visible:
			_away()
			finish()


func _away() -> void:
	for m in mates:
		if is_instance_valid(m.v):
			m.v.queue_free()
	mates.clear()
	if is_instance_valid(bird):
		bird.queue_free()
	_live = false


## For the search robot and the checks.
func solved() -> void:
	_away()


func recall(m: Dictionary) -> void:
	super(m)
	_away()
	round_ = 0
	flights = 0
	_grab = -1.0
