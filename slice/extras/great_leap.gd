extends SliceExtra
## The leap over the sea: he presses the mountain down and leaps; the winds carry him; Mainaka offers him rest; Surasa
## opens her mouth; in the evening he sees the city of gold. Whoever the player is at this moment ("who" to name another)
## flies. When it is over this extra is done and "opens" hears of it.
##   at: [x, z] where he stands on the summit, "yaw": out to the sea, "when": facts, "size": how great he stands there,
##   "says": {moment: [[name, words, seconds], ...]}  moments: press, sea, mainaka, touched, surasa, grows, small, through, laugh, evening

enum { WAIT, PRESS, RISE, SEA, MAINAKA, MORE, SURASA, INSIDE, OUT, EVENING, OVER }
const NAMES := ["wait", "press", "rise", "sea", "mainaka", "more", "surasa", "inside", "out", "evening", "over"]
const HOLD := 2.6 ## seconds he presses the mountain down
const WIDE := 26.0 ## how far he can leave his course to each side
const LOW := 3.0
const HIGH := 62.0
const SHUTS := 7.0 ## seconds until her jaws close

var act := WAIT
var man: SliceVanara
var pos := Vector3.ZERO ## along his course, up, to the right
var vel := Vector3.ZERO
var pace := 42.0
var charge := 0.0
var size := 1.0
var _t := 0.0
var _all := 0.0
var _ahead := Vector3.RIGHT
var _side := Vector3.BACK
var _from := Vector3.ZERO
var _bank := 0.0
var _pitch := 0.0
var _eye := Vector3.ZERO
var _look := Vector3.ZERO
var _fresh := true
var _trees: Array = []
var _winds: Array = []
var _fish: Array = []
var _clouds: Array = []
var _birds: Array = []
var _rock: Node3D
var _surasa: Node3D
var _city: Node3D
var _gape := 0.1 ## how far her jaws stand open, radians
var _hers := 1.0 ## her size
var _want := 1.0
var _asked := 0 ## how often he has grown
var _turned := false
var _words: Array = []
var _word_t := 0.0
var _touched := false
var _white := 0.0
var _veil: ColorRect
var _layer: CanvasLayer
var _lines: Array[MeshInstance3D] = []


func first() -> Dictionary:
	return {"yaw": 90.0, "when": [], "who": "", "size": 5.0, "says": {}}


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	_ahead = Vector3(sin(deg_to_rad(d.yaw)), 0, cos(deg_to_rad(d.yaw)))
	_side = Vector3(-_ahead.z, 0, _ahead.x) # to the right on the screen
	_from = lv.ground(d.at)


## A place of his course in the world.
func at(p: Vector3) -> Vector3:
	return Vector3(_from.x, 0, _from.z) + _ahead * p.x + Vector3.UP * p.y + _side * p.z


func say(moment: String) -> void:
	_words = d.says.get(moment, []).duplicate()
	_word_t = 0.0


func _speak(dt: float) -> void:
	_word_t -= dt
	if _word_t <= 0.0 and not _words.is_empty():
		var w: Array = _words.pop_front()
		_word_t = float(w[2])
		lv.hud.say(w[0], w[1], _word_t - 0.15)


func _go(to: int) -> void:
	act = to as int
	_t = 0.0


func tick(dt: float) -> void:
	if on and act != EVENING or act == OVER: # in the evening he flies on under the closing words
		return
	if act == WAIT:
		if lv.story.holds(d.when) and (d.who == "" or lv.hero.me.who == d.who) and lv.hero.mover.grounded() and not lv.in_scene() and Vector2(lv.hero.position.x - d.at[0], lv.hero.position.z - d.at[1]).length() < 9.0:
			_start()
		return
	_t += dt
	_all += dt
	_speak(dt)
	match act:
		PRESS: _press(dt)
		RISE: _rise(dt)
		SEA, MORE, MAINAKA, EVENING: _fly(dt)
		SURASA: _before_her(dt)
		INSIDE: _inside(dt)
		OUT: _out_again(dt)
	if act == OVER:
		return
	_friends(dt)
	_heaven(dt)
	_draw_man(dt)
	_picture(dt)
	var h := lv.hero
	h.position = man.position
	h.mover.pos = man.position
	h.invuln = 1.0
	_veil.color.a = maxf(0.0, _veil.color.a - dt * 0.7)


# ------------------------------------------------------------------ on the mountain
func _start() -> void:
	var h := lv.hero
	h.mounted = true
	h.input_enabled = false
	h.visible = false
	if h.shadow:
		h.shadow.visible = false
	lv.call_off()
	man = SliceVanara.new()
	var who: String = d.who if d.who != "" else h.me.who
	man.set_meta("who", who)
	add_child(man)
	man.setup(who)
	man.near(true)
	size = d.size
	pos = Vector3(0, _from.y, 0)
	_layer = CanvasLayer.new()
	_layer.layer = 0
	add_child(_layer)
	_veil = ColorRect.new()
	_veil.color = Color(1.0, 0.97, 0.9, 0.0)
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_veil)
	_fresh = true
	lv.hud.scene(true, true) # the picture is his; only the line with the buttons stays
	lv.weather.hold = ["day", "clear", 1.0] # a high blue sky: the day of his leap
	_lay_sky()
	_go(PRESS)
	say("press")


func _press(dt: float) -> void:
	var held := Input.is_action_pressed("s_jump")
	if held:
		charge = minf(1.0, charge + dt / HOLD)
	elif charge >= 1.0:
		return _leap()
	else:
		charge = maxf(0.0, charge - dt * 0.6)
	lv.tip = "[s_jump]  Hold: press the mountain down" if charge < 1.0 else "[s_jump]  Let go: leap!"
	if charge > 0.05:
		lv.kick(0.05 + 0.25 * charge * charge)
	if Engine.get_process_frames() % 7 == 0 and charge > 0.1:
		var a := randf() * TAU
		var far := randf_range(5.0, 15.0)
		var p := lv.ground([_from.x + cos(a) * far, _from.z + sin(a) * far])
		SliceFx.burst(lv, p, "dust", Vector3.UP, 1.0 + charge)
		if charge > 0.4: # springs break out of the rock (Sundara Kanda 1)
			SliceBits.of(lv).throw("drop", 30, p, {"spread": 12.0, "speed": [7.0, 15.0], "fall": 13.0, "drag": 0.2, "life": [0.9, 1.7], "size": [0.08, 0.2], "long": 0.8, "colours": [Color(0.85, 0.95, 0.98), Color(0.6, 0.84, 0.92)]})
		if randf() < 0.3:
			lv.audio.play_at("slam", p, -6.0, 0.5)


func _leap() -> void:
	_go(RISE)
	lv.hud.say("", "", 0.0)
	_words.clear()
	vel = Vector3(26, 34, 0)
	lv.kick(1.0)
	lv.hitstop(0.12)
	lv.audio.tone("roar", -2.0, 0.6)
	lv.audio.play_at("slam", _from, 4.0, 0.4)
	for i in 12:
		var a := TAU * i / 12.0
		SliceFx.burst(lv, _from + Vector3(cos(a), 0.05, sin(a)) * 4.0, "dust", Vector3.UP, 3.0)
	SliceFx.crack(lv, _from, 12.0)
	for i in 15: # the trees of the summit come along
		var kind: String = ["k_mango", "k_peepal", "k_mango"][i % 3]
		var n := SliceSeaWonders.torn_tree(lv, kind, randf_range(6.0, 9.5))
		add_child(n)
		var a := TAU * i / 15.0 * 2.0
		var side := 1.0 if i % 2 == 0 else -1.0
		var off := Vector3(-6.0 + (i % 5) * 11.0, -9.0 + (i * 7 % 15), side * (11.0 + (i * 5 % 4) * 5.5)) # round about him, and the way ahead free
		_trees.append({"n": n, "off": off, "late": 0.12 * i, "spin": Vector3(randf_range(-0.5, 0.5), randf_range(-0.9, 0.9), randf_range(-0.5, 0.5)), "p": Vector3(off.x * 0.3 - 8.0, _from.y - 5.0, off.z), "sinks": 13.0 + i * 0.85, "v": Vector3.ZERO, "gone": false})
	lv.world.flung = true


func _rise(dt: float) -> void:
	vel.x = move_toward(vel.x, 46.0, dt * 9.0)
	vel.y = move_toward(vel.y, 0.0, dt * 9.5)
	size = lerpf(size, 1.6, 1.0 - exp(-dt * 0.7))
	pos += vel * dt
	pos.y = minf(pos.y, 128.0)
	if _t > 4.4:
		_go(SEA)
		say("sea")
		_lay_winds(pos.x + 90.0, 5)
		_lay_fish(pos.x + 130.0, 5)


## The trees fly after him like friends who go a little way with somebody, and then sink into the sea.
func _friends(dt: float) -> void:
	for q in _trees.duplicate():
		var n: Node3D = q.n
		if _all > 0.0 and act != PRESS:
			q.late -= dt
		if q.late > 0.0:
			n.visible = false
			continue
		n.visible = true
		q.sinks -= dt
		if q.sinks > 0.0:
			var to: Vector3 = pos + q.off
			q.v = q.v.lerp((to - q.p) * 1.5 + Vector3(vel.x * 0.9, 0, 0), 1.0 - exp(-dt * 2.0))
		else:
			q.v.x = move_toward(q.v.x, 12.0, dt * 12.0)
			q.v.y -= dt * 7.0
		q.p += q.v * dt
		n.position = at(q.p)
		n.rotation += q.spin * dt
		if Engine.get_process_frames() % 6 == 0:
			SliceBits.of(lv).throw("leaf", 3, n.position + Vector3(0, 3, 0), {"spread": 180.0, "speed": [0.4, 2.4], "round": 2.5, "high": 3.0, "fall": 0.6, "drag": 1.0, "life": [1.6, 3.0], "size": [0.14, 0.26], "spin": 0.9, "colours": [Color(1.0, 0.55, 0.14), Color(1.0, 0.8, 0.35), Color(0.95, 0.4, 0.42), Color(1.0, 0.94, 0.85)]})
		if q.p.y < SliceCountry.WATER - 1.0 and not q.gone:
			q.gone = true
			SliceFx.splash(lv, Vector3(n.position.x, SliceCountry.WATER, n.position.z), 4.0)
		if q.p.y < -14.0:
			n.queue_free()
			_trees.erase(q)


# ------------------------------------------------------------------ the sky round about
const EVERY := 34.0 ## metres of his way for each cloud


func _lay_sky() -> void:
	SliceSeaWonders.cloud(1.0, 0).free()
	for i in 26:
		var n := SliceSeaWonders.cloud(randf_range(26.0, 60.0), 300 + i)
		add_child(n)
		n.rotation.y = randf() * TAU
		_clouds.append({"n": n, "p": _cloud_at(i, 40.0 + i * EVERY)})
	for i in 9: # white birds that fly with him for a while, in two lines
		var n := SliceSeaWonders.bird(i * 1.3)
		add_child(n)
		n.rotation.y = atan2(_ahead.x, _ahead.z)
		n.scale = Vector3.ONE * 1.9
		_birds.append({"n": n, "off": Vector3(34.0 - absf(i - 4) * 3.2, 5.0 + absf(i - 4) * 0.5, -11.0 + (i - 4) * 2.7)})


## Most stand far to both sides or low over the water; one in five he can fly through.
func _cloud_at(i: int, x: float) -> Vector3:
	var side := 1.0 if i % 2 == 0 else -1.0
	if act == EVENING:
		return Vector3(x, randf_range(6.0, 60.0), side * (45.0 + (x - pos.x) * randf_range(0.36, 0.62)))
	if i % 5 == 0:
		return Vector3(x, randf_range(20.0, 46.0), randf_range(-14.0, 14.0))
	return Vector3(x, randf_range(4.0, 64.0), side * randf_range(38.0, 150.0))


func _heaven(dt: float) -> void:
	lv.views.air = lerpf(lv.views.air, 0.16, 1.0 - exp(-dt * 1.2)) # over the open sea he sees as far as the sky
	var dusk := 1.0 if act == EVENING else 0.0
	_dusk = move_toward(_dusk, dusk, dt / 9.0)
	var sun: Vector3 = (lv.get_node("Sun") as Node3D).global_basis.z
	SliceSeaWonders.cloud_light(Color(1.0, 0.98, 0.94).lerp(Color(1.12, 0.84, 0.62), _dusk), Color(0.66, 0.77, 0.90).lerp(Color(0.62, 0.42, 0.52), _dusk), sun)
	for i in _clouds.size():
		var q: Dictionary = _clouds[i]
		if q.p.x < pos.x - 60.0:
			q.p = _cloud_at(i, q.p.x + _clouds.size() * EVERY)
		q.n.visible = act not in [PRESS, INSIDE] and not (act == MAINAKA and absf(q.p.x - _rock_x) < 130.0 and absf(q.p.z) < 100.0) and not (act in [SURASA, OUT] and absf(q.p.z) < 45.0)
		q.n.position = at(q.p)
	for i in _birds.size():
		var q: Dictionary = _birds[i]
		q.n.visible = act in [SEA, MORE, EVENING]
		var to: Vector3 = Vector3(pos.x, clampf(pos.y, 10.0, 50.0), pos.z * 0.6) + q.off + Vector3(sin(_all * 0.5 + i) * 1.6, sin(_all * 0.8 + i * 2.0) * 1.1, cos(_all * 0.4 + i) * 1.2)
		if not q.has("p") or absf(q.p.x - to.x) > 90.0:
			q.p = to + Vector3(0, 0, -60.0)
		q.p.x = to.x
		q.p = q.p.lerp(to, 1.0 - exp(-dt * 0.9))
		q.n.position = at(q.p)
	if act in [SEA, EVENING] and _t < 14.0 and Engine.get_process_frames() % 4 == 0: # the gods let flowers rain on him (Sundara Kanda 1)
		SliceBits.of(lv).throw("leaf", 3, man.position + _ahead * randf_range(24.0, 60.0) + _side * randf_range(-16.0, 16.0) + Vector3(0, 9, 0), {"dir": -_ahead + Vector3.DOWN * 0.3, "spread": 25.0, "speed": [1.0, 4.0], "round": 5.0, "fall": 0.25, "drag": 0.6, "life": [1.6, 2.6], "size": [0.16, 0.30], "spin": 0.9, "colours": [Color(1.0, 0.62, 0.72), Color(1.0, 0.86, 0.42), Color(1.0, 0.97, 0.92)]})


var _dusk := 0.0


# ------------------------------------------------------------------ over the open sea
func _lay_winds(from: float, many: int) -> void:
	for i in many:
		var pts: Array = []
		var x := from + i * 175.0
		var z := [-14.0, 12.0, -5.0, 16.0, 0.0][i % 5] as float
		var y := [26.0, 12.0, 38.0, 20.0, 30.0][i % 5] as float
		for k in 6:
			pts.append(at(Vector3(x + k * 24.0, y + sin(k * 1.1 + i) * 6.0, z + cos(k * 0.9 + i * 2.0) * 8.0)))
		var n := SliceSeaWonders.wind(pts)
		add_child(n)
		_winds.append({"n": n, "from": x, "to": x + 125.0, "in": 0.0})


func _lay_fish(from: float, many: int) -> void:
	for i in many:
		for k in 3:
			var f := SliceDolphin.new(lv)
			add_child(f)
			f.set_process(false)
			f._net.visible = false
			f.scale = Vector3.ONE * 1.5
			_fish.append({"n": f, "x": from + i * 190.0 + k * 5.0, "z": [-9.0, 10.0, 2.0][i % 3] + k * 3.4, "late": k * 0.35})


func _fishes(dt: float) -> void:
	for q in _fish.duplicate():
		var near: float = q.x - pos.x
		q.n.visible = near < 170.0 and near > -20.0
		if near < 110.0:
			q.late -= dt
			q.x += 14.0 * dt
		var k := fposmod(-q.late, 2.6) / 1.35 if q.late < 0.0 else 9.0
		if k <= 1.0: # one leap out of the water
			var y := SliceCountry.WATER - 1.2 + sin(k * PI) * 6.0
			q.n.position = at(Vector3(q.x, y, q.z))
			q.n.basis = Basis(Vector3.UP, atan2(_ahead.x, _ahead.z)).scaled(Vector3.ONE * 1.5) * Basis(Vector3.RIGHT, -cos(k * PI) * 0.9)
			if k < 0.06 or k > 0.95:
				SliceFx.splash(lv, Vector3(q.n.position.x, SliceCountry.WATER, q.n.position.z), 1.6)
		else:
			q.n.visible = false
		q.n._mat.set_shader_parameter("t", _all)
		if near < -30.0:
			q.n.queue_free()
			_fish.erase(q)


func _stick() -> Vector2:
	var s := lv.hero._stick() if lv.hero.has_method("_stick") else Vector2.ZERO
	var up := 1.0 if Input.is_action_pressed("s_jump") else -1.0 if Input.is_action_pressed("s_crouch") or Input.is_action_pressed("s_dodge") else 0.0
	return Vector2(s.x, clampf(s.y + up, -1.0, 1.0))


func _fly(dt: float) -> void:
	var s := _stick()
	size = lerpf(size, 1.6, 1.0 - exp(-dt * 0.8))
	vel.z = lerpf(vel.z, s.x * 25.0, 1.0 - exp(-dt * 3.2))
	vel.y = lerpf(vel.y, s.y * 21.0, 1.0 - exp(-dt * 2.8))
	var fast := 46.0 - clampf(vel.y, -21.0, 21.0) * 0.6
	for w in _winds:
		if pos.x > w.from - 4.0 and pos.x < w.to:
			var way: Curve3D = w.n.get_meta("way")
			var close := way.get_closest_point(man.position)
			if close.distance_to(man.position) < 6.0: # his father bears him up
				w.in += dt
				fast += 34.0
				if Engine.get_process_frames() % 4 == 0:
					SliceBits.of(lv).throw("leaf", 3, man.position + _ahead * 9.0, {"dir": -_ahead, "spread": 60.0, "speed": [2.0, 7.0], "round": 4.0, "fall": 0.1, "drag": 0.5, "life": [0.8, 1.4], "size": [0.12, 0.22], "spin": 0.9, "colours": [Color(1.0, 0.8, 0.35), Color(1.0, 0.55, 0.2), Color(1.0, 0.95, 0.85)]})
				if w.in > 0.05 and not w.has("rang"):
					w.rang = true
					lv.audio.tone("bell", -10.0, 1.0 + 0.1 * _winds.find(w))
		if w.to < pos.x - 40.0:
			w.n.visible = false
	pace = lerpf(pace, fast, 1.0 - exp(-dt * 1.4))
	vel.x = pace
	pos += vel * dt
	if absf(pos.z) > WIDE: # softly back to his course
		pos.z = lerpf(pos.z, signf(pos.z) * WIDE, 1.0 - exp(-dt * 4.0))
	if pos.y > HIGH:
		pos.y = lerpf(pos.y, HIGH, 1.0 - exp(-dt * 1.2))
	if pos.y < LOW:
		pos.y = lerpf(pos.y, LOW, 1.0 - exp(-dt * 8.0))
	if pos.y < LOW + 5.0 and Engine.get_process_frames() % 2 == 0: # the sea parts under him
		for side in [-1.0, 1.0]:
			SliceBits.of(lv).throw("drop", 7, Vector3(man.position.x, SliceCountry.WATER + 0.1, man.position.z) + _side * side * 1.6, {"dir": Vector3.UP + _side * side * 0.8 - _ahead * 0.3, "spread": 18.0, "speed": [4.0, 9.0], "fall": 13.0, "drag": 0.3, "life": [0.5, 0.95], "size": [0.09, 0.2], "long": 0.8, "colours": [Color(0.9, 0.97, 0.98), Color(0.66, 0.86, 0.92)]})
	_fishes(dt)
	if act != EVENING:
		lv.tip = "[move]  Steer      [s_jump]  Climb      %s  Dive" % ("[s_dodge]" if SliceKeys.pad else "[s_crouch]") if _t < 12.0 else ""
	match act:
		SEA:
			if pos.x > 980.0:
				_go(MAINAKA)
				_raise()
		MAINAKA:
			_golden_mountain(dt)
		MORE:
			if _t > 9.0:
				_meet_her()
		EVENING:
			_home_in(dt)


# ------------------------------------------------------------------ Mainaka
var _rock_x := 0.0
const TOP := 92.0


func _raise() -> void:
	_rock = SliceSeaWonders.mainaka(lv)
	add_child(_rock)
	_rock_x = pos.x + 470.0
	_rock.position = at(Vector3(_rock_x, SliceCountry.WATER - 130.0, 0))
	_rock.rotation.y = atan2(_ahead.x, _ahead.z)
	lv.audio.play_at("slam", man.position + _ahead * 60.0, 2.0, 0.3)
	say("mainaka")


## Out of the waves, water pouring off its sides. He need not find it: it has come up on his way.
func _golden_mountain(dt: float) -> void:
	var k := smoothstep(0.0, 1.0, clampf(_t / 5.0, 0.0, 1.0))
	var y := lerpf(-130.0, -34.0, k)
	_rock.position.y = SliceCountry.WATER + y
	if k < 1.0:
		lv.kick(0.12)
	if k < 1.0 and Engine.get_process_frames() % 3 == 0:
		for i in 4:
			var a := randf() * TAU
			SliceBits.of(lv).throw("puff", 3, _rock.position * Vector3(1, 0, 1) + Vector3(cos(a) * 78.0, SliceCountry.WATER, sin(a) * 78.0), {"spread": 30.0, "speed": [5.0, 14.0], "round": 9.0, "fall": 5.0, "drag": 0.7, "life": [1.4, 2.6], "size": [2.0, 5.0], "colours": [Color(0.9, 0.97, 0.98), Color(0.72, 0.88, 0.92)]})
	var gone := _rock_x - pos.x
	var peak := SliceCountry.WATER + TOP + y + 3.5 # where his hand can reach its top
	if gone < 230.0 and gone > -15.0: # the air over a mountain lifts: he comes over it at the height of its peak
		var pull := smoothstep(230.0, 25.0, gone)
		pos.y = lerpf(pos.y, maxf(pos.y, lerpf(LOW, peak, pull)), 1.0 - exp(-dt * 3.0))
		if pos.y > peak + 9.0:
			pos.y = lerpf(pos.y, peak + 2.0, pull * (1.0 - exp(-dt * 2.0)))
		pos.z = lerpf(pos.z, 0.0, pull * (1.0 - exp(-dt * 2.4)))
	if gone < 95.0 and not _touched:
		pace = lerpf(pace, 24.0, 1.0 - exp(-dt * 2.0))
		lv.tip = "[s_interact]  Touch the mountain"
		if Input.is_action_just_pressed("s_interact") and gone < 60.0 or gone < 2.0:
			_touched = true
			say("touched")
			lv.audio.tone("bell", -4.0, 0.75)
			for i in 3:
				SliceFx.burst(lv, man.position + Vector3(0, -2.0, 0) + _ahead * i, "blessing", Vector3.UP, 2.5)
			SliceFx.burst(lv, man.position + Vector3(0, -2.0, 0), "gold", Vector3.UP, 2.5)
	if gone < -300.0:
		_rock.queue_free()
		_rock = null
		_go(MORE)
		_lay_winds(pos.x + 70.0, 3)
		_lay_fish(pos.x + 120.0, 3)


# ------------------------------------------------------------------ Surasa
var _her := Vector3.ZERO ## the hinge of her jaws, on his course


func _meet_her() -> void:
	_go(SURASA)
	for w in _winds:
		w.n.visible = false
	_surasa = SliceSeaWonders.surasa()
	add_child(_surasa)
	_surasa.rotation.y = atan2(-_ahead.x, -_ahead.z)
	_her = Vector3(pos.x + 120.0, -60.0, 0)
	_hers = 1.0
	_want = 1.0
	_asked = 0
	_gape = 0.12
	lv.audio.play_at("slam", at(_her), 3.0, 0.35)
	say("surasa")


func _place_her(dt: float) -> void:
	_hers = lerpf(_hers, _want, 1.0 - exp(-dt * 1.6))
	_surasa.scale = Vector3.ONE * _hers
	_surasa.position = at(_her)
	_surasa.get_node("Upper").rotation.x = -_gape * 0.62
	_surasa.get_node("Lower").rotation.x = _gape * 0.5
	_surasa.rotation.z = sin(_all * 0.7) * 0.03


## He stands in the air before her. Whatever he grows to, she opens wider.
func _before_her(dt: float) -> void:
	var up := smoothstep(0.0, 3.2, _t)
	_her.y = lerpf(-60.0, 26.0 + (_hers - 1.0) * 14.0, up)
	if up < 1.0 and Engine.get_process_frames() % 4 == 0:
		SliceFx.splash(lv, at(Vector3(_her.x + randf_range(-9, 9), SliceCountry.WATER, randf_range(-14, 14))), 4.0)
	if up < 1.0:
		lv.kick(0.1)
	var far := 58.0 + 26.0 * (size - 1.6) * 0.32 + (_hers - 1.0) * 24.0
	pos.x = lerpf(pos.x, _her.x - far, 1.0 - exp(-dt * 1.5))
	pos.y = lerpf(pos.y, _her.y + 1.5 + sin(_all * 1.3) * 0.6, 1.0 - exp(-dt * 1.6))
	pos.z = lerpf(pos.z, 0.0, 1.0 - exp(-dt * 2.0))
	vel = Vector3.ZERO
	pace = 30.0
	var gapes := 0.12 if _t < 5.0 else 0.85 + 0.12 * minf(_asked, 3)
	_gape = lerpf(_gape, gapes, 1.0 - exp(-dt * 1.8))
	_place_her(dt)
	size = lerpf(size, 1.6 * pow(1.9, _asked), 1.0 - exp(-dt * 2.4))
	if _t < 6.0:
		lv.tip = ""
		return
	lv.tip = "[s_attack]  Grow greater      %s  Become small" % ("[s_dodge]" if SliceKeys.pad else "[s_crouch]")
	if Input.is_action_just_pressed("s_attack") and _asked < 3:
		_asked += 1
		_want = 1.0 + 0.55 * _asked
		lv.kick(0.5)
		lv.audio.tone("roar", -6.0, 0.9 - 0.15 * _asked)
		SliceBits.of(lv).wave(man.position, 9.0 * size, Color(1.6, 1.1, 0.4), 0.7, true)
		if _asked == 1:
			say("grows")
		elif _asked == 3:
			say("small")
	elif Input.is_action_just_pressed("s_attack"):
		say("small")
	if Input.is_action_just_pressed("s_dodge") or Input.is_action_just_pressed("s_crouch"):
		_go(INSIDE)
		_words.clear()
		lv.hud.say("", "", 0.0)
		_turned = false
		_shut = 0.0
		lv.audio.tone("bell", -8.0, 2.0)
		SliceFx.burst(lv, man.position, "gold", Vector3.UP, 1.4)


var _shut := 0.0


## As small as a thumb: in over her teeth, to the end of her throat, and out again before she can close her mouth.
func _inside(dt: float) -> void:
	size = lerpf(size, 0.16, 1.0 - exp(-dt * 3.4))
	var s := _stick()
	if size > 0.5:
		_place_her(dt)
		return
	var way := -1.0 if _turned else 1.0
	vel.z = lerpf(vel.z, s.x * 9.0 * way, 1.0 - exp(-dt * 5.0))
	vel.y = lerpf(vel.y, s.y * 8.0, 1.0 - exp(-dt * 5.0))
	vel.x = lerpf(vel.x, way * (21.0 if _turned else 19.0) * _hers, 1.0 - exp(-dt * 2.6))
	pos += vel * dt
	var deep := (_her.x - pos.x) / (20.0 * _hers) # 1 at her lips, 0 at the hinge
	var full := 1.0 - _shut / SHUTS
	_gape = 1.2 * (smoothstep(0.0, 1.0, full) if _turned else 1.0)
	_place_her(dt)
	# between palate and tongue: what is open there
	if deep < 1.05:
		var u := clampf(deep, 0.0, 1.0)
		var room := maxf(u * 20.0 * _hers * sin(_gape * 0.5) * 0.8 + 1.5, 0.5)
		var mid := _her.y + room * 0.05
		pos.y = clampf(pos.y, mid - room, mid + room)
		var w: float = SliceSeaWonders._rim(u, 1.0).x * _hers * 0.72 + 0.8
		pos.z = clampf(pos.z, -w, w)
	else:
		pos.y = lerpf(pos.y, _her.y, 1.0 - exp(-dt * 1.2))
		pos.z = lerpf(pos.z, 0.0, 1.0 - exp(-dt * 0.8))
	if not _turned:
		lv.tip = "[move]  Fly in"
		if deep < 0.02:
			_turned = true
			vel.x = 0.0
			_fresh = true
			_veil.color.a = 0.6
			lv.audio.tone("bell", -4.0, 1.5)
			SliceFx.burst(lv, man.position, "gold", Vector3.UP, 1.0)
		return
	_shut += dt * (0.7 if s.y > 0.1 or s.length() < 0.1 else 1.0)
	lv.tip = "Out, before her mouth is shut!"
	if deep > 1.12:
		_go(OUT)
		say("through")
		return
	if _gape < 0.16: # she opens again; she does not want to hurt him
		_veil.color = Color(0, 0, 0, 1)
		_turned = false
		_shut = 0.0
		pos = Vector3(_her.x - 34.0 * _hers, _her.y, 0)
		vel = Vector3.ZERO
		_fresh = true


func _out_again(dt: float) -> void:
	size = lerpf(size, 1.6, 1.0 - exp(-dt * 1.4))
	vel = vel.lerp(Vector3(-6, 1.0, 0), 1.0 - exp(-dt * 1.4))
	if _t > 1.2:
		vel = vel.lerp(Vector3.ZERO, 1.0 - exp(-dt * 3.0))
	pos += vel * dt
	pos.x = lerpf(pos.x, _her.x - 48.0 * _hers, 1.0 - exp(-dt * 1.0))
	pos.z = lerpf(pos.z, 0.0, 1.0 - exp(-dt * 1.0))
	_want = 1.0
	_gape = lerpf(_gape, 0.1 + (0.12 * absf(sin(_t * 7.0)) if _t > 5.6 and _t < 9.0 else 0.0), 1.0 - exp(-dt * 6.0))
	if _t > 9.0:
		_her.y -= dt * 24.0
	_place_her(dt)
	lv.tip = ""
	if _t > 11.5:
		_surasa.queue_free()
		_surasa = null
		pos.y = maxf(pos.y, 12.0)
		_to_evening()


func _to_evening() -> void:
	_go(EVENING)
	lv.weather.hold = ["evening", "clear", 9.0]
	_lay_winds(pos.x + 60.0, 4)
	_lay_fish(pos.x + 100.0, 3)
	_city = SliceSeaWonders.far_city()
	add_child(_city)
	_city.rotation.y = atan2(_ahead.x, _ahead.z) + PI
	_city_x = pos.x + 1650.0
	for i in _clouds.size(): # the way to the city lies open
		_clouds[i].p = _cloud_at(i, pos.x + 30.0 + i * EVERY)


# ------------------------------------------------------------------ in the evening
var _city_x := 0.0


func _home_in(_dt: float) -> void:
	_city_x = maxf(_city_x, pos.x + 430.0) # however fast the winds bore him, the city stays before him
	_city.position = at(Vector3(_city_x, SliceCountry.WATER, 40.0))
	if _t > 9.0 and not has_meta("saw"):
		set_meta("saw", true)
		say("evening")
	if _t > 19.0:
		lv.world.flung = false
		if not on:
			lv.hud.scene(false) # the closing words may come, and nothing else
			lv.hud.board.visible = false
			lv.hud.coach.visible = false
			finish()
	if _t > 25.0 and act != OVER:
		_go(OVER)
		lv.hud.fade_to(1.0, 1.0)


# ------------------------------------------------------------------ how it looks
func _draw_man(dt: float) -> void:
	var flies := act not in [PRESS, SURASA, OUT]
	var way := -1.0 if act == INSIDE and _turned else 1.0
	_bank = lerpf(_bank, clampf(-vel.z * way / 25.0, -1.0, 1.0) * 0.75, 1.0 - exp(-dt * 4.0))
	var lean := 0.0
	if flies:
		lean = PI * 0.5 - atan2(vel.y, maxf(absf(vel.x), 1.0)) * 0.9 - 0.16
	_pitch = lerpf(_pitch, lean, 1.0 - exp(-dt * (9.0 if act == RISE else 4.0)))
	var turn := atan2(_ahead.x * way, _ahead.z * way)
	var b := Basis(Vector3.UP, turn + (-vel.z * way / 25.0 * 0.35 if flies else 0.0)) * Basis(Vector3.BACK, _bank if flies else 0.0) * Basis(Vector3.RIGHT, _pitch)
	var mid := Vector3(0, 0.95, 0) * size # he turns about his middle, not about his feet
	var p := at(pos)
	man.transform = Transform3D(b.scaled(Vector3.ONE * size), p + mid - b * mid if act != PRESS else p)
	match act:
		PRESS: man.play_clip("Soar_Press" if charge > 0.02 else "Idle", 0.5)
		SURASA, OUT: man.play_clip("Soar_Hover", 0.5)
		MAINAKA: man.play_clip("Soar_Touch" if _rock_x - pos.x < 45.0 and _rock_x - pos.x > -12.0 else "Soar", 0.45)
		_: man.play_clip("Soar", 0.3)
	# the air tears past him
	if flies and pace > 40.0 and Engine.get_process_frames() % 5 == 0 and act != INSIDE:
		var out := _side * randf_range(-9, 9) + Vector3.UP * randf_range(-5, 6)
		SliceBits.of(lv).throw("glow", 2, man.position + _ahead * 26.0 + out, {"dir": -_ahead, "spread": 1.0, "speed": [12.0, 18.0], "fall": 0.0, "drag": 0.0, "life": [0.5, 0.8], "size": [0.03, 0.05], "long": 9.0, "colours": [Color(0.8, 0.9, 1.0, 0.6)]})


func _picture(dt: float) -> void:
	var here := man.position + Vector3(0, 0.95 * size, 0)
	var way := _ahead
	var eye := here - way * 9.5 + Vector3(0, 2.2, 0)
	var look := here + way * 14.0 + Vector3(0, 0.6, 0)
	var fov := 52.0 + clampf(pace - 44.0, 0.0, 40.0) * 0.5
	var soft := 3.5
	match act:
		PRESS: # low behind him, the sea before them both
			eye = here - way * (3.4 * size) + _side * 1.1 * size + Vector3(0, 0.1 * size - 0.2 * size * charge, 0)
			look = here + way * 6.0 * size + Vector3(0, 0.25 * size, 0)
			fov = lerpf(50.0, 42.0, charge)
			soft = 2.0
		RISE: # it stays behind for a moment and sees him go, then flies after him
			var k := smoothstep(0.5, 3.4, _t)
			eye = (_from - way * 17.0 + _side * 6.0 + Vector3(0, 5.0, 0)).lerp(here - way * (10.0 + 6.0 * (1.0 - k)) + Vector3(0, 2.6, 0), k)
			look = here + way * 14.0 * k
			fov = lerpf(56.0, 60.0, k)
			soft = 9.0
		SEA, MORE, EVENING:
			eye += -_side * vel.z * 0.09 - Vector3.UP * vel.y * 0.10
		MAINAKA:
			var near := smoothstep(330.0, 40.0, absf(_rock_x - pos.x))
			eye += Vector3(0, 3.5 * near, 0) + _side * 4.0 * near - way * 3.0 * near
		SURASA, OUT: # both of them, and how much greater she is
			var big := maxf(size, 1.6)
			eye = here - way * (7.0 * big + 5.0) + _side * (2.6 * big + 2.0) + Vector3(0, 0.6 * big, 0)
			look = at(_her) + Vector3(0, 1.0, 0) - way * 10.0 * _hers
			fov = 52.0
			soft = 2.6
		INSIDE:
			way = -_ahead if _turned else _ahead
			var s := maxf(size, 0.16)
			eye = here - way * (2.0 + 4.0 * s) + Vector3(0, 0.45 + s, 0)
			look = here + way * 9.0
			fov = 66.0
			soft = 7.0
	eye.y = maxf(eye.y, SliceCountry.WATER + 0.7)
	var k_ := 1.0 if _fresh else 1.0 - exp(-dt * soft)
	# what flies ahead must not run away from the picture: the camera goes along and only the rest is soft
	if not _fresh and act not in [PRESS, RISE]:
		_eye += _ahead * vel.x * dt
		_look += _ahead * vel.x * dt
	_eye = _eye.lerp(eye, k_)
	_look = _look.lerp(look, k_)
	_fresh = false
	lv.frame_shot(_eye, _look, fov, 1.0, 99.0)


func again() -> void:
	pass


func sign_at() -> Vector3:
	return _from


## Where he is in the story, for the checks.
func part() -> String:
	return NAMES[act]
