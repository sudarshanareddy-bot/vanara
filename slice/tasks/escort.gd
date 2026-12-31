class_name SliceEscort
extends SliceTask
## The task "escort": bring somebody safely along `path`. They set out when he
## speaks to them (E), walk while he is near and no rakshasa is, crouch down
## when one is, and rakshasas go for them unless he stands in the way.
## waves: [{"at": number of the path point, "guards": [[kind, x, z], ...]}].
## If they are struck down, both are back at the last path point reached.
## stops: [{"at": number of the path point, "by": id of an extra}]: before that point the extra takes over, as long as its
## leads(this step, dt) says true: whoever is led waits, rides or runs as that says (slice/extras/fallen_beam.gd).
## answer: what Angada says as they set out.
## child: true: she carries a small one on her arm.
## rides: he sits on Angada's shoulders and shoots at whatever comes near.

var who: SliceVanara
var ward: SliceWard
var _going := false
var _leg := 0
var _all: Array = []
var _sent: Array = []
var _fear_t := 0.0
var _far_t := 0.0
var _hides := false ## on his way to a place behind Angada
var _bow_t := 1.0
var _hurt_t := 0.0 ## seconds for which he counts as under attack
var _cry_t := 0.0 ## until he calls out again
var _twin := "" ## who he is in the story's cast, "" if he is not in it


func first() -> Dictionary:
	return {"goal": "Bring them home", "name": "Vanara", "look": "runner", "tint": "ffffff", "at": [0, 0], "path": [], "hp": 110.0, "pace": 2.7,
		"waves": [], "begin": "", "asks": "", "danger": "They're coming! Help me!", "thanks": "", "waits": "Wait for me!", "rides": false, "stops": [], "child": false, "answer": ""}


## His name within a sentence: "Sampati", but "the old pilgrim".
func _called(begins := false) -> String:
	var words: PackedStringArray = d.name.split(" ")
	if words.size() < 2 or words[1] != words[1].to_lower():
		return d.name
	return ("The " if begins else "the ") + d.name.to_lower()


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
	if PolyGame.on:
		who.set_meta("who", PolyGame.by_name(d.name))
	add_child(who)
	who.setup(d.look if SliceVanara.LOOKS.has(d.look) else "runner", Color(d.tint))
	who.position = _at(d.at)
	if d.child:
		_arm_child()
	_twin = lv.story.known_as(d.name) if lv.story else ""
	who.visible = _twin == ""
	ward = SliceWard.new().setup(d.hp, 0.45)
	who.add_child(ward)
	ward.struck.connect(_on_struck)
	ward.fell.connect(_lost)


func _arm_child() -> void:
	var c := SliceVanara.new()
	c.set_meta("who", "child")
	who.add_child(c)
	c.setup("runner", Color.WHITE)
	c.scale = Vector3.ONE * 0.62
	c.position = Vector3(0.20, 0.74, 0.17)
	c.rotation.y = -1.9
	c.play_clip("Sit", 0.0)


## Under way, with somebody to look after.
func on() -> bool:
	return _going and not done and is_instance_valid(who)


## The one who is seen speaking: his twin of the story until he sets out.
func _voice() -> Node3D:
	return who if is_instance_valid(who) and who.visible else null


func goals() -> Array:
	if done or waits() or who == null:
		return []
	if _going and _hurt_t <= 0.0 and who.position.distance_to(lv.hero.position) < 12.0:
		return [_at(d.path.back())]
	return [who.position]


## The one he has just spoken with in the story and the one who comes along are
## the same person: never two of him at once.
func _step_in() -> void:
	who.visible = true
	var fig := lv.story.fig_of(_twin)
	if fig is SliceVanara and not fig is SliceAlly and fig.position.distance_to(who.position) < 12.0:
		who.position = fig.position
		who.rotation.y = fig.rotation.y
		who.facing = fig.rotation.y
		lv.story.take_over(_twin).queue_free()
		_enter()
		if d.asks != "":
			lv.hud.say(d.name, d.asks, 5.0, _voice())


## At the end of the way he who is no climber stands there until the story has
## him again, or until nobody looks.
func _process(_dt: float) -> void:
	if not done or not is_instance_valid(who) or not who.bare or who.is_queued_for_deletion():
		return
	var fig: Node3D = lv.story.fig_of(_twin) if _twin != "" else null
	if fig and fig.position.distance_to(who.position) < 12.0:
		fig.position = who.position
		fig.rotation.y = who.rotation.y
		who.queue_free()
	elif who.position.distance_to(lv.hero.position) > 32.0:
		who.queue_free()


func _foe_near() -> bool:
	return lv.demons.any(func(g): return is_instance_valid(g) and not g.dead and not g.unaware() and g.position.distance_to(who.position) < 13.0)


func tick(dt: float) -> bool:
	if done or not is_instance_valid(who):
		return false
	var h := lv.hero
	if not entered and _twin != "":
		_step_in()
	var far := who.position.distance_to(h.position)
	who.eyes.at = h.position + Vector3(0, 1.55, 0) if far < 8.0 else Vector3.INF
	if not _going:
		who.play_clip("Idle", 0.3)
		if not entered and far < 9.0:
			_enter()
			if d.asks != "":
				lv.hud.say(d.name, d.asks, 5.0, _voice())
		if far < 2.8 and h.mover.grounded():
			lv.tip = "[s_interact]  " + (d.begin if d.begin != "" else "Go with %s" % _called())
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
			lv.hud.say(d.name, d.danger, 3.0, _voice())
	if d.rides:
		return _ride(dt)
	_hurt_t = maxf(_hurt_t - dt, 0.0)
	_cry_t = maxf(_cry_t - dt, 0.0)
	var afraid := _foe_near()
	_fear_t = _fear_t + dt if afraid else 0.0
	if _fear_t > 14.0 and not lv.demons.any(func(g): return is_instance_valid(g) and not g.dead and g.position.distance_to(who.position) < 5.0):
		afraid = false # he does not cower for ever because somebody growls far off
	_far_t = _far_t + dt if far > 14.0 else 0.0
	if _far_t > 1.0 and _far_t - dt <= 1.0:
		lv.hud.say(d.name, d.waits, 2.5, _voice())
	var help := SliceHelper.of(who, lv, "", ward) if d.get("fights", true) and lv.elapsed > 0.0 else null
	var led := _led_by()
	if led and led.has_method("holds_on") and led.holds_on(self, dt): # it has her in its hands, whatever comes
		ward.mend(dt * 0.04)
	elif help and help.tick(dt): # one who can fight does not hide behind him
		pass
	elif afraid:
		_shelter(dt)
	elif far > 14.0:
		who.play_clip("Idle", 0.3)
	elif led and led.leads(self, dt):
		ward.mend(dt * 0.04)
	else:
		ward.mend(dt * 0.04)
		_walk(dt)
	if _leg >= d.path.size():
		if d.thanks != "":
			lv.hud.say(d.name, d.thanks, 5.0, _voice())
		_finish()
		return false
	lv.hud.objective(d.goal)
	return true


## One who cannot fight gets behind Angada, and keeps low there.
func _shelter(dt: float) -> void:
	var h := lv.hero
	var foe: SliceDemon = null
	for g in lv.demons:
		if is_instance_valid(g) and not g.dead and not g.unaware() and (foe == null or g.position.distance_to(who.position) < foe.position.distance_to(who.position)):
			foe = g
	var to := Vector3.ZERO
	if foe and h.mover.grounded() and h.position.distance_to(who.position) < 9.0:
		to = (h.position + ((h.position - foe.position) * Vector3(1, 0, 1)).normalized() * 2.4 - who.position) * Vector3(1, 0, 1)
	_hides = to.length() > (0.6 if _hides else 2.2) # not a step for every step of his
	if not _hides:
		who.play_clip("Crouch_Idle", 0.25)
		return
	var p: Vector3 = lv.world.walk(who.position, who.position + to.normalized() * minf(3.4 * dt, to.length()), 0.35).p
	if p.distance_to(who.position) < 0.3 * dt:
		who.play_clip("Crouch_Idle", 0.25)
		return
	who.position = Vector3(p.x, lv.world.floor_at(p + Vector3(0, 0.6, 0), 0.0, false).y, p.z)
	who.facing = lerp_angle(who.facing, atan2(to.x, to.z), clampf(dt * 8.0, 0, 1))
	who.rotation.y = who.facing
	who.play_clip("Jog_Fwd", 0.2, 3.4 / who.stride)


## On his shoulders: the way is Angada's to run, the bow is the other's.
func _ride(dt: float) -> bool:
	var h := lv.hero
	who.facing = h.facing
	who.rotation.y = h.facing
	who.position = h.position + Vector3(0, 0.82, 0) - Vector3(sin(h.facing), 0, cos(h.facing)) * 0.24
	who.play_clip("Sitting_Idle", 0.2)
	ward.hp = ward.max_hp
	while _leg < d.path.size() and Vector2(d.path[_leg][0] - h.position.x, d.path[_leg][1] - h.position.z).length() < 6.0:
		_leg += 1
	_bow_t -= dt
	if _bow_t <= 0.0:
		_bow_t = 0.4
		var at: SliceDemon = null
		for g in lv.demons:
			if is_instance_valid(g) and not g.dead and g.position.distance_to(h.position) < 17.0 and (at == null or g.position.distance_to(h.position) < at.position.distance_to(h.position)):
				at = g
		if at:
			_bow_t = 1.7
			_arrow(at)
	if _leg >= d.path.size() and foes().is_empty():
		who.position = lv.world.collide(h.position + Vector3(1.1, 0, 0.6), 0.4).p
		who.play_clip("Idle", 0.2)
		if d.thanks != "":
			lv.hud.say(d.name, d.thanks, 5.0, _voice())
		_finish()
		return false
	lv.hud.objective(d.goal)
	return true


func _arrow(g: SliceDemon) -> void:
	var from := who.position + Vector3(0, 0.95, 0)
	var to := g.position + Vector3(0, minf(g.tall() * 0.6, 1.6), 0)
	var m := SliceRakshasa.weapon("arrow")
	m.rotation.x = PI / 2
	var b := Node3D.new()
	b.add_child(m)
	lv.add_child(b)
	b.global_position = from
	b.look_at(to, Vector3.UP, true)
	lv.audio.play_at("swing2", from, -6.0, 1.4)
	var tw := b.create_tween()
	tw.tween_property(b, "global_position", to, from.distance_to(to) / 38.0)
	tw.tween_callback(func() -> void:
		if is_instance_valid(g) and not g.dead:
			g.take_hit(30.0, from, 1.2, "", 8.0)
			SliceFx.burst(lv, to, "ichor", (to - from).normalized(), 0.7)
		b.queue_free())


## The extra that stands between her and the next point of her way, or null.
func _led_by() -> SliceExtra:
	for s in d.stops:
		if int(s.at) == _leg:
			for x in lv.extras:
				if x.id == s.by:
					return x
	return null


## Rakshasas who come because of something an extra did.
func sends(line: Array) -> void:
	_all.append_array(_send_wave(line, ward))
	lv.hud.say(d.name, d.danger, 3.0, _voice())


func set_out() -> void:
	_going = true
	if d.answer != "":
		lv.hud.say("Angada", d.answer, 5.0, lv.hero)
	lv.audio.play("click", -6.0)


var _side := 0.0
var _side_t := 0.0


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
	var step := float(d.pace) * dt
	_side_t -= dt
	if _side_t > 0.0: # round a stone that is smaller than the squares of the way
		v = v.rotated(Vector3.UP, _side)
	var at := lv.world.walk(who.position, who.position + v * step, 0.35).p as Vector3
	if Vector2(at.x - who.position.x, at.z - who.position.z).length() < step * 0.3:
		for a: float in [1.0, -1.0, 1.6, -1.6, 2.3, -2.3]:
			var free: Vector3 = lv.world.walk(who.position, who.position + v.rotated(Vector3.UP, a) * 1.2, 0.35).p
			if Vector2(free.x - who.position.x, free.z - who.position.z).length() > 0.9:
				_side = a
				_side_t = 0.5
				break
	who.position = Vector3(at.x, lv.world.floor_at(at + Vector3(0, 0.6, 0), 0.0, false).y, at.z)
	who.facing = lerp_angle(who.facing, atan2(v.x, v.z), clampf(dt * 7.0, 0, 1))
	who.rotation.y = who.facing
	who.play_clip("Jog_Fwd", 0.2, float(d.pace) / who.stride)


func _on_struck(share: float) -> void:
	who.play_action("Hit_Chest", 1.4, 0.06)
	lv.audio.play_at("hurt", who.position, -4.0, 1.4)
	_hurt_t = 6.0
	if _cry_t <= 0.0 and share > 0.0: # the sign and the goal turn to him; this says why
		_cry_t = 9.0
		lv.hud.toast("%s is badly hurt!" % _called(true) if share < 0.4 else "%s is under attack!" % _called(true))


func _lost() -> void:
	lv.hud.toast("%s is hurt and falls back. Stay close, and stand in the way of those who attack" % _called(true))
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
	_hurt_t = 0.0
	_cry_t = 0.0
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
	if who.bare: # men and birds do not leap into the trees
		who.eyes.at = Vector3.INF
		who.play_clip("Idle", 0.4)
		return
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
		who.visible = true
		_leg = clampi(int(s.leg), 0, d.path.size() - 1)
		_going = true
		who.position = _at(d.path[_leg - 1])
		_sent = d.waves.filter(func(w): return int(w.at) < _leg)


func at_once() -> int:
	return 2
