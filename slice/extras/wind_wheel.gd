class_name SliceWindWheel
extends SliceExtra
## A wind wheel of the hill people: a wheel of cloth sails on a carved pillar. Wind turns it; while it turns it is "on",
## and what hangs on its rope stays raised. A gust gives it `keeps` seconds, a steady wind as long as it blows.
##   yaw: where its front looks. r: of the wheel. up: height of the hub. heavy: true, only a steady wind can turn it.
##   grade: 0 the ground, else the height it stands on (metres above the plain). rope: [x, z, height above ground] to what it pulls.

var turn := 0.0 ## how fast: 0 to 1
var _wheel: Node3D
var _left := 0.0 ## seconds it goes on by itself
var _hub := Vector3.ZERO
var _rope: Node3D
var _creak := 0.0


func first() -> Dictionary:
	return {"yaw": 180.0, "r": 2.6, "up": 5.4, "keeps": 6.0, "heavy": false, "rope": [], "small": false}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 4.5


func begin() -> void:
	var y := lv.height_at(d.at[0], d.at[1])
	position.y = y
	rotation.y = deg_to_rad(d.yaw)
	var s := SliceCarved.stone(lv)
	var up: float = d.up
	SliceCarved.put(self, SliceCarved.foot(1.35, 1.1), s)
	var shaft := up - 1.1
	SliceCarved.put(self, SliceCarved.turned([[0.72, 1.1], [0.72, 1.45], [0.62, 1.5], [0.56, 1.1 + shaft * 0.34], [0.66, 1.1 + shaft * 0.36, 0.5], [0.66, 1.1 + shaft * 0.40, 0.5], [0.54, 1.1 + shaft * 0.42],
		[0.48, 1.1 + shaft * 0.74], [0.60, 1.1 + shaft * 0.77, 0.6], [0.60, 1.1 + shaft * 0.80, 0.6], [0.50, 1.1 + shaft * 0.83], [0.82, up - 0.15], [0.86, up + 0.02], [0.86, up + 0.18], [0.0, up + 0.18]], 8), s)
	# the head that holds the axle: a small roofed shrine
	SliceCarved.put(self, SliceCarved.turned([[0.52, up + 0.18], [0.52, up + 0.95], [0.80, up + 1.0], [0.84, up + 1.12, 0.4], [0.60, up + 1.32], [0.62, up + 1.42], [0.36, up + 1.66], [0.20, up + 1.74], [0.24, up + 1.84, 1.0], [0.10, up + 1.98, 1.0], [0.0, up + 2.2, 1.0]], 8), s)
	var hub := up + 0.55
	SliceCarved.put(self, SliceCarved.rod(0.11, 1.5), SliceCarved.wood(), Vector3(0, hub, 0.7), Vector3(PI / 2, 0, 0))
	_wheel = SliceCarved.wheel(d.r)
	_wheel.position = Vector3(0, hub, 1.25)
	add_child(_wheel)
	_hub = global_transform * Vector3(0, hub, 0.8)
	lv.world.add_box(Vector2(d.at[0], d.at[1]), Vector2(1.3, 1.3), rotation.y, y - 1.0, y + 1.1)
	lv.world.add_box(Vector2(d.at[0], d.at[1]), Vector2(0.6, 0.6), rotation.y, y + 1.1, y + up + 0.2)
	if not d.rope.is_empty():
		_rope = SliceCarved.rope(self)
		draw_to(Vector3(d.rope[0], lv.height_at(d.rope[0], d.rope[1]) + d.rope[2], d.rope[1]))


## Its rope goes from the axle to here.
func draw_to(p: Vector3) -> void:
	if _rope == null:
		_rope = SliceCarved.rope(self)
	SliceCarved.lay_rope(_rope, _hub, p)


func gifted(what: String, _a: Vector3, _way: Vector3, _reach: float) -> void:
	if what == "vayu" and not d.heavy and _blown() > 0.4:
		turn = maxf(turn, 0.7)
		_left = d.keeps


func _blown() -> float:
	var w := SliceWind.of(lv)
	return w.at(global_position, d.r).length() if w else 0.0


func again() -> void:
	_left = 0.0


func tick(dt: float) -> void:
	var w := SliceWind.of(lv)
	var by := w != null and w.steady > 0.5 and _blown() > 0.4
	_left = maxf(_left - dt, 0.0)
	if by:
		_left = maxf(_left, minf(d.keeps, 1.2)) # it runs on a little when he lets go
	turn = move_toward(turn, 1.0 if by else 0.75 if _left > 0.0 else 0.0, dt * (0.9 if by else 0.7 if _left > 0.0 else 0.45))
	var was := on
	on = _left > 0.0
	if on != was:
		lv.progress.want()
	var spin := maxf(turn, 0.035)
	_wheel.rotation.z -= spin * 3.4 * dt
	for m: ShaderMaterial in _wheel.get_meta("sails"):
		m.set_shader_parameter("full", turn)
	if turn > 0.1:
		_creak -= dt * (0.6 + turn)
		if _creak <= 0.0:
			_creak = 0.9
			lv.audio.play_at("swing2", _hub, -14.0, 0.22)


## It is wind that is kept nowhere: nothing of it is saved.
func recall(_m: Dictionary) -> void:
	on = false


func sign_at() -> Vector3:
	return global_position + Vector3(0, d.up + 2.6, 0)
