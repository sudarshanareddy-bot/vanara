extends Node
## Writes down, while any robot plays (add the word "sights"), each time the picture goes over to another view: turned by more than 20
## degrees, or tilted by more than 22 by something that is no hill. One line "SIGHT" for each; tools/sights.py reads and counts them.

const TURN := 20.0
const TILT := 22.0
const SURE := 1.0 ## seconds another picture that never rests must stay to count

var lv: SliceLevel
var _here := Vector2.INF ## the view he plays in now: yaw, tilt
var _off := 0.0 ## seconds the picture has been away from it
var _stays := {} ## yaw, to 15 degrees -> seconds
var _told := 0.0
var _was := Vector2.INF
var _still := 0.0
var _scene := false
var _time := 0.0
var _talk := ""


static func on(level: SliceLevel) -> void:
	var w = load("res://slice/tests/sights_watch.gd").new()
	w.lv = level
	w.process_priority = 1000
	level.get_parent().add_child.call_deferred(w)


func _process(dt: float) -> void:
	if not is_instance_valid(lv):
		lv = get_parent().get("level")
		if not is_instance_valid(lv):
			return
		print("SIGHT part ", lv.plan.id)
		_here = Vector2.INF
	if lv.cam == null or lv.hero == null or lv.hero.dead:
		return
	dt /= maxf(Engine.time_scale, 0.1)
	_time += dt
	if lv.in_scene():
		if not _scene:
			print("SIGHT scene %.0f" % _time)
		_scene = true
		_was = Vector2.INF
		return
	_scene = false
	if not lv.stage in ["roam", "boss"] or lv.hud.fade.color.a > 0.5:
		_was = Vector2.INF
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var way := -cam.global_basis.z
	var gaze: float = lv.gaze.turn if lv.gaze and lv._shot_k <= 0.0 else 0.0
	var now := Vector2(rad_to_deg(atan2(way.x, way.z) - gaze), rad_to_deg(asin(clampf(-way.y, -1.0, 1.0))))
	if Vector2(way.x, way.z).length() < 0.25: # straight down: no direction
		now.x = _was.x if _was != Vector2.INF else 45.0
	var why := _why(cam)
	var bin := roundi(now.x / 15.0) * 15
	_stays[bin] = _stays.get(bin, 0.0) + dt
	_told -= dt
	if _told <= 0.0:
		_told = 5.0
		print("SIGHT stays ", ",".join(_stays.keys().map(func(k): return "%d:%.0f" % [k, _stays[k]])))
	var moved := INF if _was == Vector2.INF else maxf(_apart(now.x, _was.x), absf(now.y - _was.y))
	_was = now
	_still = _still + dt if moved < 0.3 else 0.0
	if _here == Vector2.INF:
		if _still > 0.3:
			_here = now
			_tell("start", now, why)
		return
	if _apart(now.x, _here.x) < TURN and (why == "" and _low_by == "" or absf(now.y - _here.y) < TILT):
		_off = 0.0
		if _still > 0.3:
			_here = now
			_low_by = why
		return
	_off += dt
	if _still > 0.3 or _off > SURE or moved > 15.0 and moved != INF:
		_tell("cut" if moved > 15.0 and moved != INF else "view", now, why)
		_here = now
		_low_by = why
		_off = 0.0


var _low_by := "" ## what made the picture of _here


func _apart(a: float, b: float) -> float:
	return absf(wrapf(a - b, -180.0, 180.0))


func _tell(what: String, now: Vector2, why: String) -> void:
	print("SIGHT %s %.0f yaw %.0f tilt %.0f at %.0f,%.0f%s" % [what, _time, now.x, now.y, lv.hero.position.x, lv.hero.position.z, why])


func _why(cam: Camera3D) -> String:
	var w := ""
	if cam != lv.cam:
		w += " own-camera"
	if lv.arena.intro_on():
		w += " boss-comes"
	if is_instance_valid(lv.last_blow):
		w += " boss-falls"
	elif lv._shot_k > 0.0:
		w += " shot"
		if is_instance_valid(lv.boss) and lv.stage == "boss":
			w += ":" + str(lv.boss.get("st"))
	if not lv.story.talk.is_empty():
		_talk = str(lv.story.talk.id)
	if lv.story._k > 0.0:
		w += " talk:" + _talk
	if not lv.views.now.is_empty():
		w += " area:%d" % lv.views.list.find(lv.views.now)
	if lv._duck > 0.0:
		w += " drop"
	if lv.lookouts.wide > 0.0:
		w += " lookout"
	if lv.mouth_view > 0.3:
		w += " cave-mouth"
	if lv._beneath.x > 0.0:
		w += " under-tree"
	return w
