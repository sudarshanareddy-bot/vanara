class_name SliceSeized
extends SliceTask
## The step "seized": four rakshasas take hold of Angada, and he lets them. Then
## he leaps, with all four hanging on his arms, up to the roof of the hall
## (Valmiki, Yuddha Kanda 41). One press; it cannot fail.

const HEIGHT := 9.5
const SHED := 2.0 ## seconds after the leap when the last of them has fallen

var _on := false
var _t := 0.0
var _up := -1.0 ## seconds since he leapt
var _men: Array[SliceVanguard] = []
var _spot := Vector3.ZERO


func first() -> Dictionary:
	return {"goal": "Let them take hold of you", "kinds": ["warrior", "warrior", "brute", "warrior"], "hint": "Leap, with all of them"}


const LAND := 3.1 ## seconds after the leap when he stands on the roof
var _roof := Vector3.INF ## where he comes down: the front edge of the palace roof
var _out := Vector3.ZERO ## from there he looks out over the court
var _above := false ## the level is over, and he is still in the air


func start() -> void:
	super()
	_clear()


func tick(dt: float) -> bool:
	if done or waits():
		return false
	var h := lv.hero
	if not _on:
		if not entered:
			_enter()
		_on = true
		_t = 0.0
		_up = -1.0
		_spot = h.position
		_find_roof()
		h.mounted = true
		h.crouching = false
		h._end_attack()
		h.stop_action()
		h._hands_free(true)
		for i in d.kinds.size():
			var m := SliceVanguard.make(d.kinds[i])
			add_child(m)
			m.position = _spot + _way(h, i) * 6.0
			_men.append(m)
			for w in m.skel.find_children("Weapon*", "", true, false):
				w.visible = false
		lv.hud.scene(true, true)
	_t += dt
	lv.hud.objective(d.goal)
	var l := SliceLimbs.on(h.skel)
	var near := smoothstep(0.0, 2.0, _t)
	var lift := 0.0
	if _up >= 0.0:
		_up += dt
		lift = HEIGHT * (1.0 - pow(1.0 - clampf((_up - 0.25) / 1.1, 0.0, 1.0), 2.0))
	h.position = _spot + Vector3(0, lift, 0)
	if _up > SHED and _roof != Vector3.INF:
		_to_roof(h, dt)
	else:
		h.play_clip("Idle" if lift <= 0.0 else "Leap_Fly", 0.2)
	l.sink = 0.28 * smoothstep(0.0, 0.22, _up) if lift <= 0.0 and _up >= 0.0 else 0.0
	for i in _men.size():
		var m := _men[i]
		var way := _way(h, i)
		var at := _spot + way * lerpf(6.0, 0.78 if i < 2 else 0.86, near) # two at his arms, two at his back, a shoulder's breadth between them
		at.y = lv.height_at(at.x, at.z)
		if _up > 1.35: # he shakes them off, one after another
			var drop := maxf(0.0, _up - 1.35 - 0.12 * i)
			at += way * drop * 3.0
			at.y = maxf(at.y, _spot.y + lift - 0.7 - 11.0 * drop * drop)
		elif lift > 0.0:
			at.y = maxf(at.y, h.position.y - 0.62 - 0.12 * i)
		m.position = at
		m.rotation.y = atan2(-way.x, -way.z)
		m.play_clip("Jog_Fwd" if near < 0.97 else ("Leap_Fly" if lift > 0.0 else "Push"), 0.2)
		if _up > 1.35:
			SliceLimbs.on(m.skel).rest()
		elif near > 0.9:
			var side: float = 1.0 if i % 2 == 0 else -1.0
			var bone := h.skel.find_bone("DEF-forearm.L" if i % 2 == 0 else "DEF-forearm.R")
			var arm: Vector3 = (h.skel.global_transform * h.skel.get_bone_global_pose(bone)).origin
			var g := SliceLimbs.on(m.skel)
			g.aim("hand.L", arm + Vector3(0, 0.06, 0) + h.forward() * 0.05 * side, 1.0)
			g.aim("hand.R", arm - Vector3(0, 0.08, 0), 1.0)
	if _up < 0.0 and near > 0.97:
		lv.guide.press("s_jump", d.hint)
		if Input.is_action_just_pressed("s_jump") and h.input_enabled:
			_up = 0.0
			lv.audio.play_at("growl0", _spot, 0.0, 0.7)
	if _up > 0.25 and _up - dt <= 0.25:
		lv.audio.play_at("slam", _spot, 3.0, 0.7)
		lv.ground_impact(_spot, 2.4)
		lv.kick(0.9)
		lv.slow_motion(0.5, 0.5)
	if _up > 1.0 and _up - dt <= 1.0: # through the roof
		lv.audio.play_at("slam", h.position, 4.0, 0.5)
		for i in 2:
			SliceFx.burst(lv, h.position + Vector3(randf_range(-1.5, 1.5), 1.0, randf_range(-1.5, 1.5)), "stones", Vector3.UP, 1.6)
		lv.kick(1.0)
	_picture(h, dt)
	if _up > (3.4 if _roof == Vector3.INF else LAND + 1.6):
		if lv.closes_with(self):
			_stay()
		else:
			_clear()
		_finish()
		return false
	return true


## "He stood upon the roof of the palace": the hall behind the throne, if the level has one.
func _find_roof() -> void:
	_roof = Vector3.INF
	for b in lv.plan.d.buildings:
		var at := Vector2(b[1], b[2])
		if b[0] == "lanka_hall" and at.distance_to(Vector2(_spot.x, _spot.z)) < 40.0:
			var size: float = b[4]
			var edge := at + Vector2(0.0, 3.0).rotated(-b[3]) * size
			_roof = Vector3(edge.x, lv.height_at(at.x, at.y) + 6.2 * size, edge.y)
			_out = Vector3(edge.x - at.x, 0, edge.y - at.y).normalized()


func _to_roof(h: SliceHero, dt: float) -> void:
	var k := clampf((_up - SHED) / (LAND - SHED), 0.0, 1.0)
	h.position = (_spot + Vector3(0, HEIGHT, 0)).lerp(_roof, k) + Vector3(0, sin(k * PI) * 3.2, 0)
	var way := _roof - _spot if k < 0.8 else _out # he turns to the court before his feet touch
	h.facing = lerp_angle(h.facing, atan2(way.x, way.z), minf(1.0, dt * (7.0 if k < 0.8 else 14.0)))
	h.rotation.y = h.facing
	h.play_clip("Leap_Fly" if k < 1.0 else "Idle", 0.2)
	if k >= 1.0 and _up - dt < LAND:
		lv.audio.play_at("slam", _roof, 0.0, 1.1)
		SliceFx.burst(lv, _roof, "stones", Vector3.UP, 0.7)
		lv.kick(0.4)


## The level ends with this leap: he does not stand in the hall again. The eye
## stays above the roofs of Lanka while the last words are read.
func _stay() -> void:
	for m in _men:
		if is_instance_valid(m):
			m.queue_free()
	_men.clear()
	lv.hud.scene(false)
	for n in [lv.hud.board, lv.hud.front, lv.hud.coach]:
		n.visible = false
	_above = true
	set_process(true)


func _process(dt: float) -> void:
	if not _above:
		return
	if lv.mode != "play" or not is_instance_valid(lv.hero):
		_above = false
		return
	_up += dt
	if _roof != Vector3.INF:
		_to_roof(lv.hero, dt)
	else:
		lv.hero.position = _spot + Vector3(0, HEIGHT, 0)
		lv.hero.play_clip("Leap_Fly", 0.2)
	_picture(lv.hero, dt)


func _way(h: SliceHero, i: int) -> Vector3:
	return h.forward().rotated(Vector3.UP, [1.3, -1.3, 2.5, -2.5][i % 4])


func _picture(h: SliceHero, dt: float) -> void:
	var f := h.forward()
	var side := f.cross(Vector3.UP)
	if side.dot(Vector3(-1, 0, -1)) < 0.0:
		side = -side
	if _up > SHED + 0.45 and _roof != Vector3.INF: # on the edge of the roof, the golden dome behind him
		var beside := _out.cross(Vector3.UP)
		var off := _up - SHED - 0.45
		lv.frame_shot(_roof + _out * (7.4 - minf(off, 6.0) * 0.25) + beside * 3.0 + Vector3(0, 1.0 - minf(off, 6.0) * 0.08, 0), h.position + Vector3(0, 1.35, 0), 42.0, 1.0 if off - dt <= 0.0 else clampf(dt * 8.0, 0, 1), 9.0)
		return
	if _up > 0.95: # above the roof, with the hall and its king far below
		var top := _spot + Vector3(0, HEIGHT, 0)
		lv.frame_shot(top + f * 5.0 + side * (2.6 - (_up - 0.95) * 0.5) + Vector3(0, 2.6, 0), h.position + Vector3(0, 0.7, 0), 46.0, 1.0 if _up - dt <= 0.95 else clampf(dt * 8.0, 0, 1), 9.0)
		return
	var from := _spot + side * 5.2 + f * 2.2 + Vector3(0, 0.7, 0)
	from.y = maxf(from.y, lv.height_at(from.x, from.z) + 0.4)
	# the picture stays on the men when he leaps: he leaves it at the top, then the cut to the roof (it tilted after him at 105 degrees a second)
	lv.frame_shot(from, Vector3(h.position.x, minf(h.position.y, _spot.y + 0.5) + 1.2, h.position.z), 44.0, clampf(dt * 10.0, 0, 1))


func _clear() -> void:
	if _on and is_instance_valid(lv.hero):
		lv.hero.mounted = false
		lv.hero._hands_free(false)
		lv.hud.scene(false)
		SliceLimbs.on(lv.hero.skel).rest()
		lv.hero.position = _spot
		lv.hero.mover.place(_spot)
	_on = false
	_above = false
	for m in _men:
		if is_instance_valid(m):
			m.queue_free()
	_men.clear()


func reset() -> void:
	super()
	_clear()
