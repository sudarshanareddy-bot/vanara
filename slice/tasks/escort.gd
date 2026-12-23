class_name SliceEscort
extends SliceTask
## The task "escort": bring somebody safely along `path`. They set out when he
## speaks to them (E), walk while he is near and no rakshasa is, crouch down
## when one is, and rakshasas go for them unless he stands in the way.
## waves: [{"at": number of the path point, "guards": [[kind, x, z], ...]}].
## If they are struck down, both are back at the last path point reached.

const LOOK := ["runner", "chapala"]

var who: SliceVanara
var ward: SliceWard
var _going := false
var _leg := 0
var _all: Array = []
var _sent: Array = []
var _far_t := 0.0


func first() -> Dictionary:
	return {"goal": "Bring them home", "name": "Vanara", "look": "runner", "tint": "ffffff", "at": [0, 0], "path": [], "hp": 110.0, "pace": 2.7,
		"waves": [], "begin": "", "asks": "", "danger": "Rakshasas! Help me!", "thanks": "", "waits": "Wait for me!"}


func start() -> void:
	super()
	_going = false
	_leg = 0
	_all.clear()
	_sent.clear()
	if who and is_instance_valid(who):
		who.queue_free()
	who = null
	if done:
		return
	who = SliceVanara.new()
	add_child(who)
	who.setup(d.look if d.look in LOOK else "runner", Color(d.tint))
	who.position = _at(d.at)
	ward = SliceWard.new().setup(d.hp, 0.45)
	who.add_child(ward)
	ward.struck.connect(_on_struck)
	ward.fell.connect(_lost)


func goals() -> Array:
	if done or waits() or who == null:
		return []
	if _going and who.position.distance_to(lv.hero.position) < 12.0:
		return [_at(d.path.back())]
	return [who.position]


func _foe_near() -> bool:
	return lv.demons.any(func(g): return is_instance_valid(g) and not g.dead and not g.unaware() and g.position.distance_to(who.position) < 13.0)


func tick(dt: float) -> bool:
	if done or not is_instance_valid(who):
		return false
	var h := lv.hero
	var far := who.position.distance_to(h.position)
	who.eyes.at = h.position + Vector3(0, 1.55, 0) if far < 8.0 else Vector3.INF
	if not _going:
		who.play_clip("Idle", 0.3)
		if not entered and far < 9.0:
			_enter()
			if d.asks != "":
				lv.hud.say(d.name, d.asks, 5.0)
		if far < 2.8 and h.mover.grounded():
			lv.tip = "[s_interact]  " + (d.begin if d.begin != "" else "Go with %s" % d.name)
			if Input.is_action_just_pressed("s_interact") and h.input_enabled:
				set_out()
		if far > 16.0 and not d.main:
			return false
		lv.hud.objective(d.goal)
		return true
	for w in d.waves:
		if _leg >= int(w.at) and not w in _sent:
			_sent.append(w)
			_all.append_array(_send_wave(w.guards, ward))
			lv.hud.say(d.name, d.danger, 3.0)
	var afraid := _foe_near()
	_far_t = _far_t + dt if far > 14.0 else 0.0
	if _far_t > 1.0 and _far_t - dt <= 1.0:
		lv.hud.say(d.name, d.waits, 2.5)
	if afraid:
		who.play_clip("Crouch_Idle", 0.25)
	elif far > 14.0:
		who.play_clip("Idle", 0.3)
	else:
		ward.mend(dt * 0.04)
		_walk(dt)
	if _leg >= d.path.size():
		if d.thanks != "":
			lv.hud.say(d.name, d.thanks, 5.0)
		_finish()
		return false
	lv.hud.objective("%s    %s %d%%" % [d.goal, d.name, ceili(100.0 * ward.hp / ward.max_hp)])
	return true


func set_out() -> void:
	_going = true
	lv.audio.play("click", -6.0)


func _walk(dt: float) -> void:
	var to := _at(d.path[_leg])
	var v := (to - who.position) * Vector3(1, 0, 1)
	if v.length() < 0.7:
		_leg += 1
		return
	if not lv.world.open_way(who.position, to):
		var way := lv.world.way(who.position, to)
		if way.size() > 0:
			var next := way[0]
			if way.size() > 1 and Vector2(next.x - who.position.x, next.z - who.position.z).length() < 0.6:
				next = way[1]
			v = (next - who.position) * Vector3(1, 0, 1)
	v = v.normalized()
	var at := lv.world.walk(who.position, who.position + v * float(d.pace) * dt, 0.35).p as Vector3
	who.position = Vector3(at.x, lv.world.floor_at(at + Vector3(0, 0.6, 0), 0.0, false).y, at.z)
	who.facing = lerp_angle(who.facing, atan2(v.x, v.z), clampf(dt * 7.0, 0, 1))
	who.rotation.y = who.facing
	who.play_clip("Jog_Fwd", 0.2, float(d.pace) / 3.6)


func _on_struck(_share: float) -> void:
	who.play_action("Hit_Chest", 1.4, 0.06)
	lv.audio.play_at("hurt", who.position, -4.0, 1.4)


func _lost() -> void:
	lv.hud.toast("%s is hurt and falls back. Stay close, and stand between them" % d.name)
	_fall_back()
	lv.hero.position = lv.world.collide(who.position + Vector3(1.2, 0, 1.2), 0.5).p
	lv.hero.mover.place(lv.hero.position)
	lv.snap_camera()


## To the last place reached; whoever waits further on waits again.
func _fall_back() -> void:
	if foes().size() > 0: # to before the wave that beat them, so that there is a breath
		_leg = mini(_leg, int(_sent.back().at))
	_leg = maxi(_leg - 1, 0)
	_send_away(_all)
	_all.clear()
	_sent = _sent.filter(func(w): return _leg > int(w.at))
	who.position = _at(d.at if _leg == 0 else d.path[_leg - 1])
	who.stop_action()
	ward.mend()


func reset() -> void:
	super()
	if not done and is_instance_valid(who):
		_fall_back()
		if _going:
			lv.hero.revive(lv.world.collide(who.position + Vector3(1.2, 0, 1.2), 0.5).p)


func _finish() -> void:
	super()
	_going = false
	var up := who.position + Vector3(0, 7, 14)
	var least := INF
	for t in lv._tree_spots:
		var far := Vector2(t.x - who.position.x, t.y - who.position.z).length()
		if far > 3.0 and far < least:
			least = far
			up = _ground(t.x, t.y) + Vector3(0, 6.5, 0)
	who.leap(up, 4.5, 1.4, func():
		lv.rustle(up, 1.2)
		who.queue_free())


func memory() -> Dictionary:
	var m := super()
	m.leg = _leg if _going else 0
	return m


func recall(s: Dictionary) -> void:
	super(s)
	if done and is_instance_valid(who):
		who.queue_free()
		who = null
	elif int(s.get("leg", 0)) > 0 and is_instance_valid(who):
		_leg = clampi(int(s.leg), 0, d.path.size() - 1)
		_going = true
		who.position = _at(d.path[_leg - 1])
		_sent = d.waves.filter(func(w): return int(w.at) < _leg)


func at_once() -> int:
	return 2
