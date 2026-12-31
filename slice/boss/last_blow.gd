class_name SliceLastBlow
extends Node
## The end of a boss, as a film of a few seconds: low beside the two of them while
## Angada finishes him, slow at the blow, then past the fallen one up to the victor.
## It runs by itself from the moment E is pressed; any button ends it once he lies.

signal over

const FALL := 1.5 ## real seconds the eye stays beside them after the blow
const LONG := 4.4 ## and until it hands the picture back

var parting := false ## nobody strikes: the beaten one speaks, and then he is gone
var lv: SliceLevel
var boss: SliceBoss
var _t := 0.0
var _fell := -1.0
var _side := Vector3.ZERO
var _line := Vector3.ZERO
var _done := false
var _cut := false ## another shot was up when the film began
var _wait := 0.0 ## seconds that shot still stays


static func on(level: SliceLevel, b: SliceBoss) -> SliceLastBlow:
	var f := SliceLastBlow.new()
	f.lv = level
	f.boss = b
	level.add_child(f)
	return f


func _ready() -> void:
	lv.hud.scene(true)
	_cut = lv._shot_k > 0.0
	if _cut:
		_wait = 0.55 - (lv._clock - lv._shot_since)
	if boss is SliceGiant and boss.beast:
		_apart()
		return
	_line = (boss.position - lv.hero.position) * Vector3(1, 0, 1)
	_line = _line.normalized() if _line.length() > 0.05 else lv.hero.forward()
	_side = _line.cross(Vector3.UP).normalized()
	# from the side with the freer view; if both are free, from where the eye is now
	var mid := lv.hero.position.lerp(boss.position, 0.5)
	var far := boss.tall() * 1.15 + 2.6
	var here := _free(mid, mid + _side * far) + (0.6 if (lv.cam.global_position - mid).dot(_side) > 0.0 else 0.0)
	var there := _free(mid, mid - _side * far) + (0.6 if (lv.cam.global_position - mid).dot(_side) <= 0.0 else 0.0)
	if there > here:
		_side = -_side
	if SliceViews.calm:
		_way = _calm_way(mid, far)


var _way := Vector3.ZERO ## calm camera: where the eye stands, seen from the two; zero: the old film with its cuts


## The side the player looks from anyway, turned only as far as it takes to see them beside each other.
func _calm_way(mid: Vector3, far: float) -> Vector3:
	var usual := Vector3(-0.7071, 0, -0.7071)
	var best := -INF
	var way := usual
	for o in [0.0, 0.3, -0.3, 0.55, -0.55, 0.75, -0.75]:
		var w := usual.rotated(Vector3.UP, o)
		var beside := minf(absf(w.cross(_line).y), 0.6) / 0.6
		var good := beside + _free(mid, mid + w * far) - absf(o) * 0.35
		if good > best:
			best = good
			way = w
	return way


## He has fallen off its neck and stands close under it: the picture cuts to the two of
## them face to face across the middle of the ring, with nothing between them and the eye.
func _apart() -> void:
	var c := Vector3(lv.world.ring_c.x, 0, lv.world.ring_c.y)
	var best := -1.0
	for i in 16:
		var line := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 16.0)
		var side := line.cross(Vector3.UP) # as i goes round, both sides are tried
		var h := c - line * 5.0
		var n := _free(h, h + side * 11.0 - line * 4.5) + _free(c, h + side * 11.0 - line * 4.5) + _free(c - line * 6.5, c + line * 5.0)
		if n > best + 0.01:
			best = n
			_line = line
			_side = side
	var stand := c - _line * 5.0
	stand.y = lv.height_at(stand.x, stand.z)
	lv.hero.mover.pos = stand
	lv.hero.position = stand
	lv.hero.facing = atan2(_line.x, _line.z)
	boss.position = Vector3(c.x + _line.x * 4.0, boss.position.y, c.z + _line.z * 4.0)
	boss.facing = atan2(-_line.x, -_line.z)


## How many of the points between two places are open.
func _free(a: Vector3, b: Vector3) -> float:
	var n := 0.0
	for i in range(1, 7):
		var p := a.lerp(b, i / 6.0) + Vector3(0, 0.9, 0)
		if lv.world.collide(p, 0.25).p.distance_to(p) < 0.12 and lv.height_at(p.x, p.z) < p.y:
			n += 1.0
	return n


func _process(dt: float) -> void:
	if _done:
		return
	var real := minf(dt / maxf(Engine.time_scale, 0.02), 0.05) # the pace may have changed since the last picture
	_t += real
	if not is_instance_valid(boss) or lv.hero.dead or lv.mode != "play" or _t > 12.0:
		return _end()
	var h := lv.hero.position
	var b := boss.position
	var tall := boss.tall()
	if boss.dead and _fell < 0.0:
		if parting and not lv.plan.d.epilogue.is_empty():
			return _end() # the great moment takes over at once
		_fell = 0.0
		boss.lies = maxf(boss.lies, 2.4)
		lv.hero.input_enabled = false
		lv.kick(0.5)
	if _fell >= 0.0:
		_fell += real
		if _fell > LONG or _fell > FALL + 0.4 and (Input.is_action_just_pressed("s_interact") or Input.is_action_just_pressed("s_attack") or Input.is_action_just_pressed("s_jump")):
			return _end()
	elif parting:
		lv.hero.input_enabled = false
		lv.hero.invuln = maxf(lv.hero.invuln, 1.0)
		if _t > 9.0:
			return _end()
	elif _t > 5.0: # the finish was broken off
		return _end()
	var from: Vector3
	var at: Vector3
	var fov := 46.0
	if _way != Vector3.ZERO: # one shot from first to last: lower and nearer than in the fight, then slowly over to the victor
		var k := smoothstep(0.0, 4.0, _t)
		var last := smoothstep(FALL, LONG, _fell)
		var back := (tall * 1.2 + 5.0) * lerpf(1.0, 0.85, k) * lerpf(1.0, 0.8, last)
		at = h.lerp(b, lerpf(0.5, 0.25, last)) + Vector3(0, lerpf(minf(tall * 0.42, 2.4), 1.3, last), 0)
		from = at + _way * back + Vector3(0, back * 0.45, 0)
		fov = 42.0
	elif _fell < FALL:
		var k := clampf(_t / 2.0, 0.0, 1.0) - 0.6 * maxf(_fell, 0.0) / FALL
		var mid := h.lerp(b, 0.5)
		from = mid + _side * (tall * lerpf(1.25, 0.95, k) + 2.0) - _line * lerpf(1.6, 0.7, k) + Vector3(0, 0.55 + tall * 0.1, 0)
		at = mid + Vector3(0, minf(tall * 0.42, 2.4), 0)
		if parting: # all of him, from the feet to the crown
			from = mid + _side * (tall * lerpf(1.15, 0.95, k) + 1.8) - _line * lerpf(2.4, 1.6, k) + Vector3(0, 0.7 + tall * 0.12, 0)
			at = mid + _line * tall * 0.12 + Vector3(0, tall * 0.46, 0)
			if boss is SliceGiant and boss.beast: # the head of the beast and the small one before it
				var head: Vector3 = boss.beast._head.global_position
				from = h + _side * 11.0 - _line * 4.5 + Vector3(0, 5.6, 0)
				at = h.lerp(Vector3(head.x, h.y, head.z), 0.6) + Vector3(0, 2.6, 0)
				fov = 54.0
				if _t == real:
					lv.cut_shot(from, at)
	else: # past the fallen one, up to him who stands
		var k := smoothstep(FALL, LONG, _fell)
		var away := (b - h) * Vector3(1, 0, 1)
		var line := away.normalized() if away.length() > 0.5 else _line
		# from beside the fallen one, never over him: he lies along the edge of the picture
		from = h + _side * lerpf(4.6, 3.9, k) + line * lerpf(1.9, 1.5, k) + Vector3(0, lerpf(0.9, 1.15, k), 0)
		at = h + line * 0.55 + Vector3(0, lerpf(1.05, 1.3, k), 0)
		fov = lerpf(44.0, 38.0, k)
		if _fell - real < FALL: # a cut, not a flight
			lv.cut_shot(from, at)
	from.y = maxf(from.y, lv.height_at(from.x, from.z) + 0.5)
	if _wait > 0.0: # his face came up only now: it stays a moment, two cuts on top of each other are a flicker
		_wait -= real
		lv._shot_new = 3
		_cut = _wait <= 0.0
		return
	if _cut: # from another shot a cut, never a whip round
		_cut = false
		lv.cut_shot(from, at)
	var haste := lerpf(0.3, 1.5, smoothstep(0.0, 1.6, _t)) if _way != Vector3.ZERO else 7.0 # the calm eye sets off slowly: it turned 27 degrees in 0.3 s
	lv.frame_shot(from, at, fov, 1.0 - exp(-real * haste), 4.5)


func _end() -> void:
	if _done:
		return
	_done = true
	lv.hud.scene(false)
	if lv.mode == "play" and not lv.hero.dead:
		lv.hero.input_enabled = true
	over.emit()
	queue_free()


func _exit_tree() -> void:
	if not _done:
		_done = true
		lv.hud.scene(false)
