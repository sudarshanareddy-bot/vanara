extends SliceExtra
## The way back (chapter 10, Rama and Ravana): Angada carries Laghu in his arms. The player walks, and can do nothing else:
## no weapon, no leap, no running. Whoever stands by the way lays down his weapon and kneels as they pass. Nobody speaks.
## The player's own body cannot bear anybody, so a double of his walks in his place (docs/CHARACTERS.md, "Carrying somebody").
##   when    facts from which it begins       to  [x, z, metres]: there it is over
##   pace    metres a second                  by  [[look, tint, x, z, his weapon or ""], ...] those who stand by the way

var _him: SliceVanara
var _boy: SliceVanara
var _by: Array = [] ## {v, arm, down}
var _yaw := 0.0
var _was := Vector3.ZERO
var _walks := false
var _speed := 0.0


func first() -> Dictionary:
	return {"when": [], "to": [0, 0, 4], "pace": 1.25, "by": []}


func _fresh() -> bool:
	return _him == null and not on and lv.story.holds(d.when) and not lv.in_scene() and lv.stage != "boss"


func tick(dt: float) -> void:
	if _fresh():
		_take_up()
	if _him == null:
		return
	var h := lv.hero
	h.visible = false
	h.laden = true
	h.stone_pace = float(d.pace) / (SliceHero.SPEED * float(h.me.speed))
	var step: Vector3 = (h.position - _was) * Vector3(1, 0, 1)
	_was = h.position
	_speed = lerpf(_speed, step.length() / maxf(dt, 0.001), minf(dt * 8.0, 1.0))
	if step.length() > 0.002:
		_yaw = lerp_angle(_yaw, atan2(step.x, step.z), minf(dt * 3.2, 1.0))
	_him.global_position = h.global_position
	_him.global_rotation.y = _yaw
	var goes := _speed > (0.25 if _walks else 0.45)
	if goes != _walks:
		_walks = goes
		_him.play_clip("Bear_Walk" if goes else "Bear", 0.45)
	if goes:
		_him.anim.speed_scale = clampf(_him.stride_rate("Bear_Walk", _speed), 0.5, 1.6)
	else:
		_him.anim.speed_scale = 1.0
	_kneel()
	if Vector2(h.position.x - d.to[0], h.position.z - d.to[1]).length() < float(d.to[2]):
		_let_go()
		finish()


func _take_up() -> void:
	var h := lv.hero
	h.stop_action()
	_him = _one("runner", "angada", h.global_position)
	_boy = _one("chapala", "laghu_lame", h.global_position)
	_yaw = atan2(d.to[0] - h.position.x, d.to[1] - h.position.z)
	_was = h.position
	_him.global_rotation.y = _yaw
	_him.play_clip("Bear", 0.0)
	_him.carry(_boy)
	if _boy._stick: # it would hang in the air beside the two of them
		_boy._stick.visible = false
		_boy._stick = null
	for q in d.by:
		var p := Vector3(q[2], lv.height_at(q[2], q[3]), q[3])
		var v := _one(q[0], "", p, Color(q[1]) if q[1] != "" else Color.WHITE)
		v.global_rotation.y = randf() * TAU
		var arm: Node3D = null
		if q.size() > 4 and q[4] != "":
			arm = PolyArms.make(q[4])
			SliceRakshasa.hold(v.skel, arm, "R", 1.0)
		_by.append({"v": v, "arm": arm, "down": false})


func _one(look: String, who: String, at_: Vector3, tint := Color.WHITE) -> SliceVanara:
	var v := SliceVanara.new()
	if who == "" and PolyGame.on:
		who = PolyGame.of_crowd(look, tint.to_html(false), _by.size())
	if who != "":
		v.set_meta("who", who)
	add_child(v)
	v.setup(look, tint)
	v.near(true)
	v._now_and_then = INF
	v.global_position = at_
	return v


func _kneel() -> void:
	for q in _by:
		var to: Vector3 = _him.global_position - q.v.global_position
		if to.length() > 13.0:
			continue
		var want := atan2(to.x, to.z)
		if not q.down:
			q.v.global_rotation.y = lerp_angle(q.v.global_rotation.y, want, 0.05)
		if to.length() < 7.5 and not q.down:
			q.down = true
			q.v.play_clip("Kneel_Down", 0.3)
			if q.arm: # it lies before him on the ground
				var t: Transform3D = q.arm.global_transform
				q.arm.get_parent().remove_child(q.arm)
				add_child(q.arm)
				q.arm.global_transform = t
				var side: Vector3 = q.v.global_transform.basis.x.normalized()
				var at_: Vector3 = q.v.global_position - side * 0.55 + to.normalized() * 0.25
				at_.y = lv.height_at(at_.x, at_.z) + 0.05
				var flat := Basis(to.normalized().cross(Vector3.UP).normalized(), to.normalized(), Vector3.UP).orthonormalized()
				var tw := create_tween().set_parallel()
				tw.tween_property(q.arm, "global_position", at_, 0.9).set_trans(Tween.TRANS_SINE)
				tw.tween_property(q.arm, "global_basis", flat, 0.9).set_trans(Tween.TRANS_SINE)


func _let_go() -> void:
	var h := lv.hero
	h.visible = true
	h.laden = false
	h.stone_pace = 1.0
	_him.put_down()
	for v in [_him, _boy]:
		v.queue_free()
	_him = null


func again() -> void:
	if _him:
		_let_go()
	for q in _by:
		q.v.queue_free()
		if is_instance_valid(q.arm):
			q.arm.queue_free()
	_by.clear()
