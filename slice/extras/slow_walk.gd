extends SliceExtra
## Somebody slow walks beside him ("At Laghu's speed"): Laghu goes the way on Angada's left; if Angada runs ahead he stops by
## himself and waits, and nothing is said about it. At his pace they talk. "way" [[x, z], ...], "who", "when" facts,
## "lines" [[who, words], ...] spread over the way. It is done at the end of the way.

const PACE := 1.12

var fig: SliceVanara
var _basket: Array = []
var _way: Array = []
var _long := 0.0
var _gone := 0.0
var _said := 0
var _rest := 0.0
var _live := false


func first() -> Dictionary:
	return {"who": "laghu", "way": [], "when": [], "lines": [], "left": 1.15}


func begin() -> void:
	_way = d.way.map(func(p): return Vector2(p[0], p[1]))
	for i in range(1, _way.size()):
		_long += _way[i - 1].distance_to(_way[i])


func _spot(m: float) -> Array:
	for i in range(1, _way.size()):
		var n: float = _way[i - 1].distance_to(_way[i])
		if m <= n or i == _way.size() - 1:
			var dir: Vector2 = (_way[i] - _way[i - 1]).normalized()
			return [_way[i - 1] + dir * minf(m, n), dir]
		m -= n
	return [_way[0], Vector2(0, 1)]


func sign_at() -> Vector3:
	return fig.position + Vector3(0, 2.2, 0) if is_instance_valid(fig) else lv.ground([_way[0].x, _way[0].y])


func _come() -> void:
	fig = SliceVanara.new()
	fig.set_meta("who", d.who)
	lv.add_child(fig)
	var p: Dictionary = SliceStory.read("people")[d.who]
	fig.setup(p.look, Color(p.get("tint", "ffffff")))
	var on_ := BoneAttachment3D.new() # his basket hangs at his hip, on the side away from Angada
	on_.bone_name = "DEF-hips"
	fig.skel.add_child(on_)
	var b := SliceStageThings.make("basket")
	fig.add_child(b)
	_basket = [on_, b]
	_stand(0.0)
	fig.rotation.y = atan2(_spot(0.0)[1].x, _spot(0.0)[1].y)


func _stand(m: float) -> void:
	var q := _spot(m)
	var dir := Vector3(q[1].x, 0, q[1].y)
	var p := Vector3(q[0].x, 0, q[0].y) - dir.cross(Vector3.UP) * float(d.left)
	p.y = lv.world.floor_at(Vector3(p.x, SliceCountry.WATER + 3.0, p.z), 0.0, false).y if m > 0.0 else lv.world.floor_at(Vector3(p.x, 30.0, p.z), 0.0, false).y
	if not _basket.is_empty():
		var hip: Vector3 = fig.to_local(_basket[0].global_position)
		_basket[1].position = hip + Vector3(0.235, -0.02, 0.05)
	fig.position = Vector3(p.x, lerpf(fig.position.y, p.y, 0.25) if _live and m > 0.0 else p.y, p.z)


func tick(dt: float) -> void:
	if on:
		if is_instance_valid(fig) and lv.hud._in_scene:
			fig.queue_free()
		return
	if not lv.story.holds(d.when):
		return
	if not is_instance_valid(fig):
		_come()
	var h := lv.hero
	var q := _spot(_gone)
	var dir := Vector3(q[1].x, 0, q[1].y)
	var ahead := (h.position - fig.position).dot(dir)
	var by := (h.position - fig.position).length()
	if not _live:
		if by < 3.2:
			_live = true
		else:
			return
	var goes := by < 7.0 and ahead > -5.0
	lv.loose.slow = 1.0
	if ahead > 2.4 and by < 14.0: # he has forgotten himself: he stops, and waits
		lv.loose.slow = 0.0
	elif by < 7.0:
		lv.loose.slow = 0.36 if ahead < -0.6 else 0.225
	if goes:
		_gone = minf(_gone + PACE * dt, _long)
		_stand(_gone)
		fig.rotation.y = lerp_angle(fig.rotation.y, atan2(dir.x, dir.z), clampf(dt * 5.0, 0, 1))
		fig.play_clip("Walk", 0.3)
	else:
		fig.play_clip("Idle", 0.4)
	fig.eyes.at = h.position + Vector3(0, 1.5, 0) if by < 5.0 and _rest > 0.0 else Vector3.INF
	_rest -= dt
	if _rest <= 0.0 and goes and _said < d.lines.size() and _gone > 2.0 + (_long - 6.0) * _said / d.lines.size():
		var l: Array = d.lines[_said]
		_said += 1
		_rest = 2.0 + 0.055 * (l[1] as String).length()
		lv.hud.say(SliceStory.read("people").get(l[0], {"name": "Angada"}).name.get_slice(",", 0), l[1], _rest + 0.4, h if l[0] == "angada" else fig)
	if _gone >= _long and _rest <= 0.0 and by < 5.0:
		lv.loose.slow = 1.0
		fig.play_clip("Idle", 0.4)
		finish()


func again() -> void:
	lv.loose.slow = 1.0


func recall(m: Dictionary) -> void:
	super(m)
	lv.loose.slow = 1.0
	_live = false
	_gone = 0.0
	_said = 0
	if is_instance_valid(fig):
		fig.queue_free()
	fig = null
