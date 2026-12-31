extends SliceExtra
## Three nights: Rama lies on a bed of grass on the shore, his face to the sea, and does not move. Lakshmana sits behind him in the
## sand. Every evening Laghu brings a cup of water, as quietly as one can with a stick. Nobody can disturb him: no button, no word.
## "at": the bed; "lies": facts while he lies there; "evenings" [[facts], ...]: with each of them Laghu comes once, one cup more stands there;
## "laghu" [[x, z], ...]: his way there (he goes back the same way).

var _rama: SliceVanara
var _brother: SliceVanara
var _laghu: SliceVanara
var _cups: Array[Node3D] = []
var _way: Array[Vector3] = []
var _went := 0 ## evenings he has come
var _m := -1.0 ## metres of his way
var _long := 0.0
const PACE := 0.95


func first() -> Dictionary:
	return {"lies": [], "evenings": [], "laghu": [], "who": [3.0, -2.4]}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 7.0


func begin() -> void:
	global_transform = Transform3D(Basis.IDENTITY, lv.ground(d.at))
	add_child(SliceStageThings.make("grass_bed"))
	for p in d.laghu:
		_way.append(lv.ground(p))
	for i in range(1, _way.size()):
		_long += _way[i - 1].distance_to(_way[i])


func _come(who: String, look: String, tint_: Color) -> SliceVanara:
	var v := SliceVanara.new()
	v.set_meta("who", who)
	add_child(v)
	v.setup(look, tint_)
	v._now_and_then = INF
	return v


func _walks(m: float) -> Array:
	var left := m
	for i in range(1, _way.size()):
		var n := _way[i - 1].distance_to(_way[i])
		if left <= n or i == _way.size() - 1:
			var p := _way[i - 1].lerp(_way[i], clampf(left / n, 0.0, 1.0))
			return [lv.ground([p.x, p.z]), (_way[i] - _way[i - 1]).normalized()]
		left -= n
	return [_way[0], Vector3.BACK]


func tick(dt: float) -> void:
	var lies := lv.story.holds(d.lies)
	if lies and _rama == null:
		_rama = _come("rama", "prince", Color("9db2c8"))
		_rama.play_clip("Shore_Rest", 0.0)
		_rama.rotation = Vector3(0, 0, PI / 2)
		_rama.position = Vector3(0.92, 0.27, 0.02)
		_rama.eyes.active = false
		_brother = _come("lakshmana", "prince", Color.WHITE)
		_brother.play_clip("Sit", 0.0)
		_brother.position = lv.ground([d.at[0] + d.who[0], d.at[1] + d.who[1]]) - global_position
		_brother.rotation.y = atan2(-d.who[0], -d.who[1])
	elif not lies and _rama:
		_rama.queue_free()
		_brother.queue_free()
		_rama = null
		_brother = null
	if _brother:
		_brother.visible = not (is_instance_valid(lv.played) and lv.played.on) # there he plays himself
	if _way.is_empty():
		return
	if _m < 0.0:
		if lies and _went < d.evenings.size() and lv.story.holds(d.evenings[_went]) and lv.hero.position.distance_to(global_position) < 24.0:
			_went += 1
			_m = 0.0
			_laghu = _come("laghu_lame", "runner", Color.WHITE)
			_laghu.play_clip("Walk", 0.0)
		return
	var there := _long
	var before := _m
	_m += dt * PACE
	if before < there and _m >= there: # he bends down and sets it there
		_cup()
	if _m > there and _m < there + 2.4 * PACE:
		_laghu.play_clip("Bow_Head_Stay", 0.4)
		return
	var back := _m > there
	var q := _walks(there - (_m - there - 2.4 * PACE) if back else _m)
	_laghu.play_clip("Walk", 0.3)
	_laghu.position = q[0] - global_position
	var way: Vector3 = -q[1] if back else q[1]
	_laghu.rotation.y = lerp_angle(_laghu.rotation.y, atan2(way.x, way.z), clampf(dt * 5.0, 0.0, 1.0))
	if _m > there * 2.0 + 2.4 * PACE or not lies:
		_laghu.queue_free()
		_m = -1.0


func _cup() -> void:
	var c := SliceStageThings.make("cup")
	add_child(c)
	c.scale = Vector3.ONE * 1.5
	c.position = lv.ground([d.at[0] - 0.7 + 0.32 * _cups.size(), d.at[1] - 0.85]) - global_position
	_cups.append(c)


func memory() -> Dictionary:
	return {"on": on, "went": _went}


func recall(m: Dictionary) -> void:
	super(m)
	_went = int(m.get("went", 0))
	_m = -1.0
	if is_instance_valid(_laghu):
		_laghu.queue_free()
	while _cups.size() < _went:
		_cup()
