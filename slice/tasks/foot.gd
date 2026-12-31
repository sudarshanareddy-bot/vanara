class_name SliceFoot
extends SliceTask
## The step "foot": Angada sets his foot down before a king's throne, and the
## champions of the hall kneel one after another, take hold of it with both
## hands, and heave. Nobody runs at anybody. Each of them gathers himself and
## pulls in his own rhythm; some only pretend. Holding E presses the foot down.
## That costs breath, so it is given when they pull and not all the time.
##   facing: where he looks (degrees). begin, lost: words.
##   still: true: he wins by standing firm. E is held as long as they have hold of him (it costs no breath), they mock him, and
##          who strikes at them loses his footing. The button is on the screen from the first moment to the last (guide.gd).
##   rounds: [{"who": name, "kinds": ["warrior", ...], "says": words, "heaves": [[gathers, pulls], ...], "fails": words}, ...]
##           seconds each; a heave of [0.8, 0] is a feint.
## Three times moved, and the round starts again.

const BREATH := 2.3 ## seconds he can press before he must breathe
const GIVES := 0.5 ## seconds of an unanswered pull before the foot slides (twice as long when "still")
const AROUND := [[0.45], [1.5, -0.65]] ## where they kneel round the foot, radians from straight ahead, + is the far side from the camera. Two at the foot at most: whoever else comes stands behind them and pulls at their belts

var heaving := false ## for the robot who plays it
var _on := false
var _round := 0
var _phase := ""
var _t := 0.0
var _heave := 0
var _breath := 1.0
var _spent := 0.0
var _slip := 0.0
var _slips := 0
var _slid := 0.0 ## metres the foot has given way
var _spot := Vector3.ZERO
var _ahead := Vector3.BACK
var _side := Vector3.LEFT ## towards the camera
var _men: Array[SliceActor] = []
var _fallen: Array[SliceActor] = []
var _close := 0.0
var _sag := 0.0


func first() -> Dictionary:
	return {"goal": "Let nobody move your foot", "begin": "Set your foot down", "facing": 0.0, "lost": "Your foot has been moved. Set it down again", "rounds": [], "still": false, "firm": "Keep your foot on the floor"}


func start() -> void:
	super()
	_stop()


func goals() -> Array:
	return [] if done or waits() or _on else [_at(d.area)]


func tick(dt: float) -> bool:
	if done:
		return false
	var h := lv.hero
	if not entered and area_dist(h.position) < 4.0:
		_enter()
	if not _on:
		lv.hud.objective(d.goal)
		if h.position.distance_to(_at(d.area)) < 2.6 and h.mover.grounded():
			if d.still:
				lv.guide.hold("s_interact", d.begin)
			else:
				lv.guide.press("s_interact", d.begin)
			if Input.is_action_just_pressed("s_interact") and h.input_enabled:
				begin()
		return true
	lv.hud.objective("%s    %s" % [d.goal, d.rounds[_round].who])
	_stance(h, dt)
	if d.still:
		_tempt()
	_t += dt
	call("_" + _phase, dt)
	if _on:
		_picture(dt)
	return true


func _presses() -> bool:
	return Input.is_action_pressed("s_interact") and _spent <= 0.0


## The way out that is none: a blow would be so easy. The screen never asks for it.
func _tempt() -> void:
	if _phase != "after":
		lv.guide.hold("s_interact", d.firm, 1.0 if _presses() else 0.0)
	if not _phase in ["kneel", "gather", "pull", "between"]:
		return
	for a in ["s_attack", "s_heavy", "s_dodge", "s_jump"]:
		if InputMap.has_action(a) and Input.is_action_just_pressed(a):
			lv.audio.play("hurt", -4.0)
			lv.kick(0.5)
			_slid = 0.3
			for m in _men + _fallen:
				if is_instance_valid(m):
					m.queue_free()
			_men.clear()
			_fallen.clear()
			lv.hud.toast(d.lost)
			heaving = false
			_go("silence")
			return


func begin() -> void:
	_on = true
	_round = 0
	_slips = 0
	_slid = 0.0
	_breath = 1.0
	var yaw := deg_to_rad(d.facing)
	_ahead = Vector3(sin(yaw), 0, cos(yaw))
	_side = _ahead.cross(Vector3.UP)
	if _side.dot(lv.cam.global_position - lv.hero.position) < 0.0:
		_side = -_side
	_spot = lv.world.collide(_at(d.area), 0.5).p
	var h := lv.hero
	h.mounted = true
	h.crouching = false
	h._end_attack()
	h.stop_action()
	h._hands_free(true)
	lv.audio.play_at("slam", _spot, 0.0, 0.7)
	lv.audio.tone("bell", -8.0, 0.5)
	lv.ground_impact(_spot + _ahead * 0.45, 1.1)
	lv.kick(0.5)
	lv.hud.scene(true, true)
	_go("silence")


func _go(what: String) -> void:
	_phase = what
	_t = 0.0


## Where his planted foot stands.
func sole() -> Vector3:
	var right := -_ahead.cross(Vector3.UP) if _ahead.cross(Vector3.UP).dot(_side) > 0.0 else _ahead.cross(Vector3.UP)
	return _spot + _ahead * (0.46 - _slid) - right * 0.1


## Upright, arms folded, one foot forward: he hardly seems to notice them.
func _stance(h: SliceHero, dt: float) -> void:
	if _phase != "pull":
		_slid = move_toward(_slid, 0.0, dt * 0.25) # he sets it back
	var pressing: bool = _presses() if d.still else Input.is_action_pressed("s_interact") and _spent <= 0.0 and _phase in ["kneel", "gather", "pull", "between"]
	_spent -= dt
	if pressing and not d.still:
		_breath -= dt / BREATH
		if _breath <= 0.0:
			_breath = 0.0
			_spent = 0.8
			lv.audio.tone("hurt", -14.0, 0.7)
	else:
		_breath = minf(1.0, _breath + dt / 1.2)
	_sag = lerpf(_sag, 0.1 if pressing else 0.03, clampf(dt * 9.0, 0, 1))
	h.position = _spot
	h.facing = atan2(_ahead.x, _ahead.z)
	h.play_clip("Idle_FoldArms", 0.35)
	var l := SliceLimbs.on(h.skel)
	var ankle: float = 0.09
	var left := sole() - _spot
	left -= _ahead * left.dot(_ahead)
	l.sink = _sag
	l.bend = 0.05 if pressing else -0.04
	l.look_up = -0.12
	l.aim("foot.R", sole() + Vector3(0, ankle, 0), 1.0, _ahead)
	l.aim("foot.L", _spot - _ahead * 0.32 - left * 1.6 + Vector3(0, ankle, 0), 1.0, _ahead)
	if pressing and not d.still:
		lv.hud.hold(_breath)


# ------------------------------------------------------------------ the champions
func _silence(_dt: float) -> void:
	if _t > 2.2:
		_call()


func _call() -> void:
	var r: Dictionary = d.rounds[_round]
	_heave = 0
	_slip = 0.0
	for i in r.kinds.size():
		var m := _champion(r.kinds[i])
		var fan: float = AROUND[mini(r.kinds.size(), 2) - 1][i % 2] * signf(_ahead.rotated(Vector3.UP, 0.1).dot(-_side))
		m.set_meta("big", maxf(1.0, m.skel.global_transform.basis.get_scale().y * m.skel.get_bone_global_rest(m.skel.find_bone("DEF-head")).origin.length() / 1.6))
		m.set_meta("fan", fan)
		if i > 1:
			m.set_meta("behind", _men[i - 2])
		m.position = sole() + _ahead.rotated(Vector3.UP, fan) * (5.0 if i < 2 else 7.0) # straight in along his own line: no two ways cross
		m.rotation.y = atan2(sole().x - m.position.x, sole().z - m.position.z)
		_men.append(m)
	if r.get("says", "") != "":
		lv.hud.say(r.who, r.says, 3.2)
	_go("walk")


## A body of the ranks, or one of the lords who also talk (vanara.gd LOOKS).
func _champion(kind: String) -> SliceActor:
	if SliceVanara.LOOKS.has(kind):
		var v := SliceVanara.new()
		add_child(v)
		v.setup(kind)
		v.eyes.active = false
		return v
	var g := SliceVanguard.make(kind)
	add_child(g)
	for w in g.skel.find_children("Weapon*", "", true, false): # both hands are needed
		w.visible = false
	return g


func _place(m: SliceActor) -> Vector3:
	if m.has_meta("behind"):
		var f: SliceActor = m.get_meta("behind")
		return sole() + _ahead.rotated(Vector3.UP, m.get_meta("fan")) * (0.52 + 0.30 * float(f.get_meta("big")) + 0.62 + 0.42 * float(m.get_meta("big")))
	return sole() + _ahead.rotated(Vector3.UP, m.get_meta("fan")) * (0.52 + 0.30 * float(m.get_meta("big")))


func _walk(dt: float) -> void:
	var there := true
	for m in _men:
		var to := (_place(m) - m.position) * Vector3(1, 0, 1)
		if to.length() > 0.08:
			there = false
			m.position += to.normalized() * minf(to.length(), 2.3 * dt)
			m.rotation.y = lerp_angle(m.rotation.y, atan2(to.x, to.z), clampf(dt * 8.0, 0, 1))
			m.play_clip("Walk_Formal", 0.25, 1.35)
		else:
			_kneeling(m, 0.0, dt)
		m.position.y = lv.height_at(m.position.x, m.position.z)
	if there:
		_go("kneel")


## Down on his knees with both hands round the ankle. pull: 0 rests, 1 heaves.
func _kneeling(m: SliceActor, pull: float, dt: float) -> void:
	var to := (sole() - m.position) * Vector3(1, 0, 1)
	m.rotation.y = lerp_angle(m.rotation.y, atan2(to.x, to.z), clampf(dt * 10.0, 0, 1))
	if m.has_meta("behind"):
		return _tugging(m, pull, dt)
	m.play_clip("Fixing_Kneeling", 0.4, 0.25)
	var l := SliceLimbs.on(m.skel)
	var across := to.normalized().cross(Vector3.UP)
	var shake := sin(_t * 47.0) * 0.012 * pull
	l.bend = lerpf(l.bend, 0.55 - 0.5 * pull + shake * 3.0, clampf(dt * 8.0, 0, 1))
	l.sink = lerpf(l.sink, 0.05 - 0.1 * pull, clampf(dt * 8.0, 0, 1))
	var at := sole() + Vector3(0, 0.17 + shake, 0)
	l.aim("hand.L", at + across * 0.1 - to.normalized() * 0.05, 1.0)
	l.aim("hand.R", at - across * 0.1 - to.normalized() * 0.05, 1.0)


## The one behind stands with his feet braced and holds the belt of the one who kneels.
func _tugging(m: SliceActor, pull: float, dt: float) -> void:
	var f: SliceActor = m.get_meta("behind")
	var to := ((f.position - m.position) * Vector3(1, 0, 1)).normalized()
	var across := to.cross(Vector3.UP)
	var shake := sin(_t * 41.0 + 1.0) * 0.012 * pull
	m.play_clip("Idle", 0.4, 0.4)
	var l := SliceLimbs.on(m.skel)
	l.bend = lerpf(l.bend, 0.45 - 0.55 * pull + shake * 2.0, clampf(dt * 8.0, 0, 1))
	l.sink = lerpf(l.sink, 0.16 + 0.08 * pull, clampf(dt * 8.0, 0, 1))
	var belt := f.position - to * 0.16 * float(f.get_meta("big")) + Vector3(0, 0.62 * float(f.get_meta("big")) + shake, 0)
	l.aim("hand.L", belt + across * 0.17, 1.0)
	l.aim("hand.R", belt - across * 0.17, 1.0)


func _kneel(dt: float) -> void:
	for m in _men:
		_kneeling(m, 0.0, dt)
	if _round == 0 and not d.still:
		lv.tip = "Hold [s_interact] when they pull. Breathe when they rest"
	if _t > 1.1:
		_go("gather")


func _pulls() -> Array:
	return d.rounds[_round].heaves


## He sinks into his shoulders before he pulls: that is the sign.
func _gather(dt: float) -> void:
	for m in _men:
		_kneeling(m, -0.55 * smoothstep(0.0, 0.8, _t / float(_pulls()[_heave][0])), dt)
	if (_round == 0 or _slips > 0) and not d.still:
		lv.tip = "Hold [s_interact] when they pull. Breathe when they rest"
	if _t >= float(_pulls()[_heave][0]):
		if float(_pulls()[_heave][1]) > 0.0:
			lv.audio.play_at("growl%d" % (_heave % 2), sole(), -2.0, 0.8)
			heaving = true
			_go("pull")
		else:
			_heave += 1
			_go("between")


func _pull(dt: float) -> void:
	for m in _men:
		_kneeling(m, 1.0, dt)
	if (_round == 0 or _slips > 0) and not d.still:
		lv.tip = "Hold [s_interact]"
	var held: bool = _presses()
	lv.kick(0.025 if held else 0.06)
	if not held:
		_slip += dt
		_slid = minf(0.32, _slid + dt * 0.12)
		if _slip > GIVES * (2.0 if d.still else 1.0):
			return _moved()
	if _t >= float(_pulls()[_heave][1]):
		heaving = false
		_heave += 1
		_go("between")


func _between(dt: float) -> void:
	if d.still and _t <= dt and _heave < _pulls().size() and _heave <= d.rounds[_round].get("shouts", []).size() and _heave > 0:
		lv.hud.say(d.rounds[_round].who, d.rounds[_round].shouts[_heave - 1], 2.4)
	for m in _men:
		_kneeling(m, 0.0, dt)
	if _heave >= _pulls().size():
		if _t > 0.25:
			_thrown()
	elif _t > 0.35:
		_go("gather")


## Dragged a hand's breadth: the hall roars.
func _moved() -> void:
	heaving = false
	_slips += 1
	_slip = 0.0
	lv.audio.play("hurt", -4.0)
	lv.kick(0.4)
	if d.still: # the same pull again, as often as he needs
		lv.hud.toast("Your foot slides. Hold it down while they pull", true)
		return _go("between")
	if _slips >= 3:
		var words: String = d.lost
		_stop()
		lv.hud.toast(words)
		return
	lv.hud.toast("Your foot slides. The hall roars" if _slips == 1 else "Once more, and it is lost")
	_go("between")


## His own strength throws him back when the foot does not come.
func _thrown() -> void:
	lv.audio.play_at("slam", sole(), 1.0, 1.1)
	SliceFx.burst(lv, sole(), "dust", Vector3.UP, 0.6)
	lv.kick(0.5)
	lv.slow_motion(0.35, 0.35)
	for m in _men:
		SliceLimbs.on(m.skel).rest()
		var fan: float = m.get_meta("fan")
		var out := signf(fan if fan != 0.0 else _ahead.cross(Vector3.UP).dot(-_side)) * clampf(absf(fan), 1.05, 2.0) # the way before him stays free: the king walks there next
		var away: Vector3 = sole() + _ahead.rotated(Vector3.UP, out) * (4.6 if m.has_meta("behind") else 2.7) - m.position
		m.play_action("Hit_Knockback", 0.9, 0.08)
		var tw := m.create_tween()
		tw.tween_property(m, "position", m.position + away, 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.tween_callback(func() -> void:
			m.play_action("Death01", 1.6, 0.2)
			m.action_left = 1e9)
		_fallen.append(m)
	_men.clear()
	var fails: String = d.rounds[_round].get("fails", "")
	if fails != "":
		lv.hud.toast(fails)
	_go("after")


func _after(_dt: float) -> void:
	if _t < 2.4:
		return
	if _round + 1 < d.rounds.size() and not _fallen.is_empty(): # they crawl out of the way before others come: nobody walks through a man on the floor
		if _t < 5.0:
			for m in _fallen:
				if _t - _dt < 2.4:
					m.action_left = 0.0
					m.action = ""
					m.set_meta("off", (m.position - sole()) * Vector3(1, 0, 1))
				var off: Vector3 = m.get_meta("off")
				m.play_clip("Walk_Formal", 0.5, 1.2)
				m.position += off.normalized() * 1.7 * _dt
				m.rotation.y = lerp_angle(m.rotation.y, atan2(off.x, off.z), clampf(_dt * 5.0, 0, 1))
			return
		for m in _fallen:
			m.queue_free()
		_fallen.clear()
	_round += 1
	if _round >= d.rounds.size():
		_round -= 1
		_stop(false)
		_finish()
	else:
		_call()


# ------------------------------------------------------------------ the picture
## Low and close, the throne behind them; closer still when they pull.
func _picture(dt: float) -> void:
	_close = move_toward(_close, 1.0 if _phase in ["gather", "pull"] else 0.0, dt * 1.3)
	var k := smoothstep(0.0, 1.0, _close)
	var mid := _spot + _ahead * (lerpf(0.9, 0.55, k) + (0.6 if _men.size() > 2 else 0.0))
	var crowd := 1.0 if _men.size() > 2 else 0.0 # four of them: from higher up, or the nearest hides the foot
	var from := mid + _side * lerpf(5.4, 3.3 + 1.7 * crowd, k) - _ahead * lerpf(2.4, 1.2, k) + Vector3(0, lerpf(1.7, 0.75, k) + 0.7 * crowd, 0)
	from.y = maxf(from.y, lv.height_at(from.x, from.z) + 0.35)
	lv.frame_shot(from, mid + _ahead * 0.4 + Vector3(0, lerpf(1.15, 0.8, k), 0), lerpf(40.0, 36.0, k), clampf(dt * 8.0, 0, 1))


func _stop(clear := true) -> void:
	heaving = false
	if _on:
		var h := lv.hero
		h.mounted = false
		h.mover.place(h.position)
		h._hands_free(false)
		lv.hud.scene(false)
		SliceLimbs.on(h.skel).rest()
	_on = false
	_phase = ""
	for m in _men:
		if is_instance_valid(m):
			m.queue_free()
	_men.clear()
	if clear:
		for m in _fallen:
			if is_instance_valid(m):
				m.queue_free()
		_fallen.clear()


func reset() -> void:
	super()
	_stop()
