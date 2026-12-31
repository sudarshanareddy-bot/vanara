extends SliceExtra
## Lamps for the dead. He kneels at the water, sets one down, and the river takes it. At the last one he speaks.
##   {"do": "river_lamps", "id", "at", "places": [[x, z], ...] at the water's edge, "out": [x, z] which way the water carries them, "last": words, "before": facts}

var afloat: Array = [] ## [node, seconds on the water]
var _lies: Array[Node3D] = []
var _busy := -1.0
var _which := -1
var _end := -1.0


func first() -> Dictionary:
	return {"places": [], "out": [-1, 0.5], "last": "", "before": []}


func begin() -> void:
	for p in d.places:
		var n := SliceProps.make("diya")
		add_child(n)
		n.global_position = _edge(p)
		n.scale = Vector3.ONE * 1.15
		_lies.append(n)


func _edge(p: Array) -> Vector3:
	return Vector3(p[0], lv.world.floor_at(Vector3(p[0], 60.0, p[1]), 0.0, false).y, p[1])


func tick(dt: float) -> void:
	for q in afloat:
		q[1] += dt
		var n: Node3D = q[0]
		var way := Vector3(d.out[0], 0, d.out[1]).normalized()
		n.global_position += way.rotated(Vector3.UP, 0.25 * sin(q[1] * 0.2 + afloat.find(q))) * dt * minf(0.55, 0.15 + q[1] * 0.06)
		n.global_position.y = move_toward(n.global_position.y, SliceCountry.WATER + 0.02 + 0.015 * sin(q[1] * 1.7), dt * 0.6)
		n.rotation.z = 0.05 * sin(q[1] * 1.3)
	var there := lv.story.holds(d.before)
	for n in _lies:
		n.visible = there
	if on or not there:
		return
	var h := lv.hero
	if _busy >= 0.0:
		_busy += dt
		if _busy > 1.3 and _which >= 0:
			afloat.append([_lies[_which], 0.0])
			_lies.remove_at(_which)
			_which = -1
			lv.audio.play_at("step", h.position, -20.0, 1.3)
		if _busy > 2.6:
			_busy = -1.0
			lv.loose.yoke = 1.0
			if _lies.is_empty():
				_end = 0.0
				lv.hud.say("Angada", d.last, 4.5, h)
		return
	if _end >= 0.0:
		_end += dt
		if _end > 6.0:
			finish()
		return
	var best := -1
	for i in _lies.size():
		if _lies[i].global_position.distance_to(h.position) < 1.6 and (best < 0 or _lies[i].global_position.distance_to(h.position) < _lies[best].global_position.distance_to(h.position)):
			best = i
	if best < 0:
		return
	lv.tip = "[s_interact]  Set the lamp on the river"
	if Input.is_action_just_pressed("s_interact") and h.input_enabled and h.mover.grounded():
		_which = best
		_busy = 0.0
		var to := _lies[best].global_position - h.position
		h.facing = atan2(to.x, to.z)
		h.play_action("Fixing_Kneeling", 1.0, 0.25)
		lv.loose.yoke = 0.05


func sign_at() -> Vector3:
	return (_lies[0].global_position if not _lies.is_empty() else position) + Vector3(0, 1.3, 0)


func again() -> void:
	_busy = -1.0
	_which = -1
	lv.loose.yoke = 1.0


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		for n in _lies:
			n.queue_free()
		_lies.clear()
