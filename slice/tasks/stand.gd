class_name SliceStand
extends SliceTask
## The step "stand": Angada plants his foot and they try to move him. One after
## the other comes at him; a ring closes on the ground. Holding E braces him,
## which costs strength, so it must be the right moment. Moved three times: he
## plants it again.
## tries: how many must fail. who: [[name, body kind, words, {"with": body kind (two at once), "feint": true (he stops short
## first and runs in once more), "id": whose own body and way of moving, "with_id"}], ...] in turn.
## merry: true: among friends; the screen shows the button large, says what to wait for, and counts nobody down in percent.

const BRACE := 1.5 ## seconds of holding before his strength is gone

var _on := false
var _wins := 0
var _slips := 0
var _t := 0.0
var _wait := 0.0
var _root := 1.0 ## strength
var _spent := 0.0
var _spot := Vector3.ZERO
var _man: SliceActor
var _from := Vector3.ZERO
var _mark: SliceMark
var _look := Vector2.ZERO


func first() -> Dictionary:
	return {"goal": "Stand firm", "tries": 6, "who": [["Rakshasa", "warrior", ""]], "begin": "Plant your foot", "lost": "They have moved him. Plant your foot again", "quick": 1.0, "merry": false}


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
	lv.hud.objective(d.goal if not _on else "%s    %d / %d" % [d.goal, _wins, d.tries] if d.merry else "%s    %d / %d    Strength %d%%" % [d.goal, _wins, d.tries, int(_root * 100.0)])
	if not _on:
		if h.position.distance_to(_at(d.area)) < 2.6 and h.mover.grounded():
			lv.tip = "[s_interact]  " + d.begin
			if d.merry:
				lv.guide.press("s_interact", d.begin)
			if Input.is_action_just_pressed("s_interact") and h.input_enabled:
				begin()
		return true
	h.position = _spot
	h.crouching = false
	_t -= dt
	_spent -= dt
	var braced := Input.is_action_pressed("s_interact") and _spent <= 0.0
	if braced:
		_root -= dt / BRACE
		if _root <= 0.0:
			_root = 0.0
			_spent = 0.7
			lv.audio.tone("hurt", -12.0, 0.7)
	else:
		_root = minf(1.0, _root + dt / 1.1)
	h.play_clip("Idle", 0.12)
	_firm = move_toward(_firm, 1.0 if braced else 0.0, dt * 7.0)
	SliceLimbs.on(h.skel).brace(_firm)
	lv.tip = "Hold [s_interact] just before the blow" if _wins < 2 else ""
	if d.merry:
		lv.tip = ""
		lv.guide.steps(["Let go and breathe while he comes", "Hold just before he reaches you"], 1 if _close() else 0)
		if _close(): # not a moment longer: who goes on holding is out of breath when the next one comes
			lv.guide.hold("s_interact", "Stand firm" if _spent <= 0.0 else "Out of breath: let go", _root)
	lv.hud.hold(_root if braced else 0.0)
	if _man == null:
		if _from != Vector3.ZERO:
			_picture(dt)
		if _t <= 0.0:
			_come()
		return true
	h.turn_towards(_man.position - h.position, dt, 6.0)
	_picture(dt)
	var k := clampf(1.0 - _t / _wait, 0.0, 1.0)
	_mark.fill(k * 0.6 if _man is SliceVanara else k)
	var run := smoothstep(0.45, 1.0, k)
	if _feint and k > 0.72: # he has stopped short, and goes back for another run
		_feint = false
		_t = _wait
		lv.hud.toast("He only pretended!", true)
		return true
	var to := _spot + (_from - _spot).normalized() * 1.1
	_man.position = _from.lerp(to, run)
	_man.position.y = lv.height_at(_man.position.x, _man.position.z)
	_man.rotation.y = atan2(_spot.x - _man.position.x, _spot.z - _man.position.z)
	_man.play_clip("Jog_Fwd" if run > 0.02 and k < 0.98 else "Idle", 0.15)
	if is_instance_valid(_mate): # shoulder to shoulder
		var by := (_from - _spot).normalized().cross(Vector3.UP) * 0.85
		_mate.position = _man.position + by
		_mate.position.y = lv.height_at(_mate.position.x, _mate.position.z)
		_mate.rotation.y = _man.rotation.y
		_mate.play_clip("Jog_Fwd" if run > 0.02 and k < 0.98 else "Idle", 0.15)
	if _t <= 0.0:
		_lands(braced)
	return true


var _firm := 0.0
var _seen := 0.0 # how long the picture has been from the side
var _feint := false
var _mate: SliceActor


## Near enough that it is time to stand firm.
func _close() -> bool:
	return _man != null and not _feint and _t < 0.62


func _more() -> Dictionary:
	var w: Array = d.who[_wins % d.who.size()]
	return w[3] if w.size() > 3 else {}


var _eye_way := Vector3.ZERO


func begin() -> void:
	_eye_way = Vector3.ZERO
	_on = true
	_seen = 0.0
	_from = Vector3.ZERO
	_wins = 0
	_slips = 0
	_root = 1.0
	_spot = lv.world.collide(_at(d.area), 0.5).p
	_t = 1.2
	lv.hero.mounted = true
	lv.hero._end_attack()
	lv.audio.tone("slam", -6.0, 0.8)
	lv.ground_impact(_spot, 0.8)


## Seen from the side, near the ground: one stands, the other comes.
func _picture(dt: float) -> void:
	var f := (_from - _spot).normalized()
	var usual := Vector3(-0.7071, 0, -0.7071)
	if _eye_way == Vector3.ZERO: # one picture for all who come, whatever side they come from (Reddy, 1 Jan: few changes of view)
		_eye_way = f.cross(Vector3.UP)
		if _eye_way.dot(usual) < 0.0:
			_eye_way = -_eye_way
		if _eye_way.dot(usual) > 0.8: # the way one looks anyway shows it nearly as well
			_eye_way = usual
	var side := _eye_way
	var from := _spot + side * 6.8 + Vector3(0, 1.5, 0)
	from.y = maxf(from.y, lv.height_at(from.x, from.z) + 0.8)
	_seen += dt
	lv.frame_shot(from, _spot + Vector3(0, 1.0, 0), 50.0, clampf(dt * (minf(0.9 + _seen * 0.5, 1.9) if d.merry else 3.5), 0, 1)) # among friends the picture comes round gently


func _come() -> void:
	var w: Array = d.who[_wins % d.who.size()]
	_man = SliceVanguard.make(w[1]) if SlicePlan.RAKSHASAS.has(w[1]) else _friend(w[1], _more().get("id", ""))
	add_child(_man)
	_feint = _more().get("feint", false)
	_mate = null
	if _more().has("with"):
		_mate = _friend(_more().with, _more().get("with_id", ""))
		add_child(_mate)
	var a := randf() * TAU
	if d.merry: # from the left and the right of the picture, so that it hardly turns
		a = -PI / 4 + (PI if _wins % 2 else 0.0) + randf_range(-0.12, 0.12)
	for i in 8:
		var p := _spot + Vector3(cos(a), 0, sin(a)) * 7.5
		if not lv.world.in_stone(p + Vector3(0, 1, 0)):
			break
		a += TAU / 8
	_from = _spot + Vector3(cos(a), 0, sin(a)) * 7.5
	_man.position = _from
	_wait = randf_range(1.5, 2.5) / float(d.quick)
	_t = _wait
	_mark = SliceMark.new()
	lv.add_child(_mark)
	_mark.lay(lv, "ring", _spot, 0.0, {"far": 2.0, "shade": _man is SliceVanara}) # among friends only dust trembles, no fire
	if w.size() > 2 and w[2] != "":
		lv.hud.say(w[0], w[2], 2.6)


func _friend(look: String, id_ := "") -> SliceVanara:
	var v := SliceVanara.new()
	if id_ != "":
		v.set_meta("who", id_)
	add_child(v)
	remove_child(v)
	v.setup(look, Color.WHITE)
	return v


func _lands(braced: bool) -> void:
	_mark.fade()
	var man := _man
	_man = null
	var away := (_from - _spot).normalized()
	var mate := _mate
	_mate = null
	if is_instance_valid(mate):
		mate.play_action("Hit_Knockback" if braced else "Melee_Hook", 1.0, 0.05)
		if braced:
			create_tween().tween_property(mate, "position", mate.position + away * 5.0, 0.7).set_ease(Tween.EASE_OUT)
		get_tree().create_timer(1.2).timeout.connect(mate.queue_free)
	lv.kick(0.3)
	lv.hitstop(0.09)
	if braced:
		_wins += 1
		_root = maxf(_root, 0.6)
		lv.audio.play_at("slam", _spot, -2.0, 1.2)
		SliceFx.burst(lv, _spot + Vector3(0, 0.3, 0), "dust", Vector3.UP, 1.4)
		man.play_action("Hit_Knockback", 1.0, 0.05)
		var tw := create_tween()
		tw.tween_property(man, "position", _from + away * 2.0, 0.6).set_ease(Tween.EASE_OUT)
		tw.tween_interval(0.5)
		tw.tween_callback(man.queue_free)
	else:
		_slips += 1
		lv.audio.play("hurt", -4.0)
		_spot = lv.world.collide(_spot - away * 0.9, 0.5).p
		_spot.y = lv.height_at(_spot.x, _spot.z)
		man.play_action("Melee_Hook", 1.0, 0.05)
		get_tree().create_timer(0.8).timeout.connect(man.queue_free)
	_t = randf_range(0.6, 1.2)
	if _wins >= int(d.tries):
		_stop()
		_finish()
	elif _slips >= 3:
		_stop()
		lv.hud.toast(d.lost)


func _stop() -> void:
	if _on:
		lv.hero.mounted = false
		SliceLimbs.on(lv.hero.skel).rest()
		lv.hero.mover.place(lv.hero.position)
		lv.hud.hold(0.0)
	_on = false
	if is_instance_valid(_man):
		_man.queue_free()
	_man = null
	if is_instance_valid(_mate):
		_mate.queue_free()
	_mate = null
	if is_instance_valid(_mark):
		_mark.queue_free()
	_mark = null


func reset() -> void:
	super()
	_stop()
