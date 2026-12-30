extends SliceExtra
## An old oar that has fallen over beside a boatman's shrine. Whoever sets it upright again hears a line. at, yaw, lines.

var _oar: Node3D
var _k := 0.0
var _held := 0.0


func first() -> Dictionary:
	return {"yaw": 0.0, "lines": []}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 2.6


func begin() -> void:
	position = lv.ground(d.at)
	rotation.y = deg_to_rad(d.yaw)
	var s := SliceCarved.stone(lv, true)
	SliceCarved.put(self, SliceCarved.foot(0.55, 0.5), s) # the stone it stood in
	SliceCarved.put(self, SliceCarved.turned([[0.34, 0.5], [0.34, 0.62], [0.2, 0.66], [0.0, 0.66]], 8), s)
	lv.world.add_box(Vector2(d.at[0], d.at[1]), Vector2(0.5, 0.5), rotation.y, position.y - 0.5, position.y + 0.5)
	_oar = Node3D.new()
	add_child(_oar)
	var wood := SliceCarved.wood(Color(0.44, 0.33, 0.23))
	SliceCarved.put(_oar, SliceCarved.rod(0.045, 1.15, 0.045, 10), wood, Vector3(0, 0.58, 0))
	SliceCarved.put(_oar, SliceCarved.rod(0.030, 0.5, 0.030, 10), SliceCarved.wood(Color(0.62, 0.48, 0.33)), Vector3(0, 1.38, 0)) # worn thin by two hands
	SliceCarved.put(_oar, SliceCarved.rod(0.045, 0.9, 0.035, 10), wood, Vector3(0, 2.05, 0))
	SliceCarved.put(_oar, SliceCarved.box(0.26, 0.95, 0.045), wood, Vector3(0, 2.7, 0))
	_pose()


func _pose() -> void:
	var up := smoothstep(0.0, 1.0, _k)
	_oar.position = Vector3(0.95, 0.10, 0.2).lerp(Vector3(0, 0.6, 0), up)
	_oar.rotation = Vector3(deg_to_rad(86.0) * (1.0 - up), 0.4 * (1.0 - up), 0)


func tick(dt: float) -> void:
	if on:
		if _k < 1.0:
			_k = minf(_k + dt * 1.1, 1.0)
			_pose()
		return
	var h := lv.hero
	if h.position.distance_to(position) > 2.6:
		_held = 0.0
		return
	lv.tip = "Hold [s_interact]  Set the oar upright"
	if Input.is_action_pressed("s_interact") and h.input_enabled:
		_held += dt
		lv.hud.hold(_held / 1.0)
		if _held >= 1.0:
			lv.hud.hold(0.0)
			h.play_action("Interact", 0.8)
			h.bhakti = h.max_bhakti
			lv.audio.play_at("bell", position, -8.0, 0.8)
			var b := SliceRiverBoat.of(lv)
			if b:
				b.say(d.lines)
			finish()
	elif _held > 0.0:
		_held = 0.0
		lv.hud.hold(0.0)


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		_k = 1.0
		_pose()
