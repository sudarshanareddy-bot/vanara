class_name SliceEye
extends RefCounted
## With a pad there is no mouse to point with. A press of the right stick fixes
## his eye on one foe, another lets go: every blow, shot, throw and quick gift
## goes that way. A flick of the same stick takes the next foe. Without a foe it
## looks ahead, and while he aims a god's power it moves that instead.

const REACH := 15.0
const FAR := 28.0 ## with something that shoots
const PEEK := 4.2

var lv: SliceLevel
var foe: SliceDemon
var shown := 0.0 ## 0..1, for the sign over him
var _rest := true ## has the stick come back since the last flick?
var _peek := Vector3.ZERO


func _init(level: SliceLevel) -> void:
	lv = level


func on() -> bool:
	return foe != null and is_instance_valid(foe) and not foe.dead


func reach() -> float:
	return FAR if lv.hero.weapon in SliceMoves.SHOOTS else REACH


func _fits(d: SliceDemon, more := 0.0) -> bool:
	if is_instance_valid(d) and d.has_method("has_gone") and d.has_gone(): # hidden for good: not to be marked
		return false
	return is_instance_valid(d) and not d.dead and d.visible and not d.state in ["dormant", "emerge", "blink"] and d.position.distance_to(lv.hero.position) - d.radius < reach() + more


func toggle(h: SliceHero) -> void:
	if on():
		foe = null
		lv.audio.play("click", -14.0, 0.8)
	elif not take(h):
		lv.hud.toast("No enemy near", true)


## The foe nearest to where he looks. False when there is none.
func take(h: SliceHero) -> bool:
	var least := INF
	foe = null
	for q in lv.demons: # some may be burnt away already
		if not is_instance_valid(q):
			continue
		var d: SliceDemon = q
		if not _fits(d):
			continue
		var to: Vector3 = (d.position - h.position) * Vector3(1, 0, 1)
		var cost := to.length() + (h.forward().angle_to(to) * 2.5 if to.length() > 0.3 else 0.0)
		if cost < least:
			least = cost
			foe = d
	if foe:
		lv.audio.play("click", -12.0)
	return foe != null


func _turn(way: Vector3) -> void:
	var best: SliceDemon = null
	var least := INF
	for q in lv.demons: # some may be burnt away already
		if not is_instance_valid(q):
			continue
		var d: SliceDemon = q
		if d == foe or not _fits(d):
			continue
		var to: Vector3 = (d.position - foe.position) * Vector3(1, 0, 1)
		if to.length() < 0.1 or to.angle_to(way) > 1.15:
			continue
		var cost := to.length() * (1.0 + to.angle_to(way))
		if cost < least:
			least = cost
			best = d
	if best:
		foe = best
		lv.audio.play("click", -12.0)


## Once a frame, from the camera. Answers how far it leans the way he looks.
func peek(dt: float) -> Vector3:
	var real := dt / maxf(Engine.time_scale, 0.1)
	if foe != null and (not lv.using_pad or not is_instance_valid(foe) or not _fits(foe, 5.0)):
		var fell: bool = lv.using_pad and lv.hero.input_enabled and (not is_instance_valid(foe) or foe.dead)
		foe = null
		if fell: # that one is down: on to the next
			take(lv.hero)
	shown = move_toward(shown, 1.0 if foe else 0.0, real * 6.0)
	var want := Vector3.ZERO
	if lv.using_pad and lv.mode == "play" and lv.hero.input_enabled and not lv.wheel_open:
		var rs := Input.get_vector("s_aim_left", "s_aim_right", "s_aim_up", "s_aim_down")
		var way := lv.views.right() * rs.x - lv.views.ahead() * rs.y
		if lv.gifts.pad.on: # the stick is the power's now, and the picture goes a little with it
			_rest = false
			want = (lv.gifts.pad.off * Vector3(1, 0, 1) * 0.35).limit_length(PEEK)
		elif foe:
			if rs.length() > 0.6 and _rest:
				_rest = false
				_turn(way)
			elif rs.length() < 0.3:
				_rest = true
			want = ((foe.position - lv.hero.position) * Vector3(1, 0, 1) * 0.3).limit_length(PEEK)
		else:
			_rest = rs.length() < 0.3
			want = (lv.views.right() * (0.0 if lv.gaze.takes() else rs.x) - lv.views.ahead() * rs.y * SliceKeys.aim_up) * PEEK # left and right turn the picture (gaze.gd)
	_peek = _peek.lerp(want, clampf(real * 5.0, 0.0, 1.0))
	return _peek if _peek.length() > 0.02 else Vector3.ZERO
