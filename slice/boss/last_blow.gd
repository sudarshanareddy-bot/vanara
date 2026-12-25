class_name SliceLastBlow
extends Node
## The end of a boss, as a film of a few seconds: low beside the two of them while
## Angada finishes him, slow at the blow, then past the fallen one up to the victor.
## It runs by itself from the moment E is pressed; any button ends it once he lies.

signal over

const FALL := 1.5 ## real seconds the eye stays beside them after the blow
const LONG := 4.4 ## and until it hands the picture back

var lv: SliceLevel
var boss: SliceBoss
var _t := 0.0
var _fell := -1.0
var _side := Vector3.ZERO
var _line := Vector3.ZERO
var _done := false


static func on(level: SliceLevel, b: SliceBoss) -> SliceLastBlow:
	var f := SliceLastBlow.new()
	f.lv = level
	f.boss = b
	level.add_child(f)
	return f


func _ready() -> void:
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
	lv.hud.scene(true)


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
		_fell = 0.0
		boss.lies = maxf(boss.lies, 2.4)
		lv.hero.input_enabled = false
		lv.kick(0.5)
	if _fell >= 0.0:
		_fell += real
		if _fell > LONG or _fell > FALL + 0.4 and (Input.is_action_just_pressed("s_interact") or Input.is_action_just_pressed("s_attack") or Input.is_action_just_pressed("s_jump")):
			return _end()
	elif _t > 5.0: # the finish was broken off
		return _end()
	var from: Vector3
	var at: Vector3
	var fov := 46.0
	if _fell < FALL:
		var k := clampf(_t / 2.0, 0.0, 1.0) - 0.6 * maxf(_fell, 0.0) / FALL
		var mid := h.lerp(b, 0.5)
		from = mid + _side * (tall * lerpf(1.25, 0.95, k) + 2.0) - _line * lerpf(1.6, 0.7, k) + Vector3(0, 0.55 + tall * 0.1, 0)
		at = mid + Vector3(0, minf(tall * 0.42, 2.4), 0)
	else: # past the fallen one, up to him who stands
		var k := smoothstep(FALL, LONG, _fell)
		var away := (b - h) * Vector3(1, 0, 1)
		var line := away.normalized() if away.length() > 0.5 else _line
		from = h + line * maxf(away.length() + 1.4, 4.2) + _side * lerpf(1.7, 0.9, k) + Vector3(0, lerpf(0.7, 1.0, k), 0)
		at = h + Vector3(0, lerpf(1.2, 1.45, k), 0)
		fov = lerpf(44.0, 38.0, k)
		if _fell - real < FALL: # a cut, not a flight
			lv.cut_shot(from, at)
	from.y = maxf(from.y, lv.height_at(from.x, from.z) + 0.5)
	lv.frame_shot(from, at, fov, 1.0 - exp(-real * 7.0), 4.5)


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
