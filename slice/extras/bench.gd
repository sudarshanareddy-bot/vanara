extends SliceExtra
## A stone bench. He sits down on it and stays as long as the player likes; any step gets him up again. Nothing happens.

var _sits := false
var _t := 0.0


func first() -> Dictionary:
	return {"yaw": 0.0, "tip": "Sit down", "opens": ""}


func begin() -> void:
	position = lv.ground(d.at)
	rotation.y = deg_to_rad(d.yaw)
	var m := Carved.stone(0.3, "vine", Color(0.62, 0.57, 0.50))
	Carved.panel(self, Vector3(2.2, 0.14, 0.62), Vector3(0, 0.44, 0), m)
	for x in [-0.8, 0.8]:
		Carved.panel(self, Vector3(0.26, 0.60, 0.50), Vector3(x, 0.10, 0), Carved.as_(m, "lotus"))
	lv.world.add_box(Vector2(position.x, position.z), Vector2(1.1, 0.31), rotation.y, position.y - 0.5, position.y + 0.5)


func tick(dt: float) -> void:
	var h := lv.hero
	var way := Vector3(0, 0, 1).rotated(Vector3.UP, rotation.y)
	if _sits:
		_t += dt
		h.play_clip("Sitting_Idle", 0.35)
		if _t > 0.6 and (Input.get_vector("s_left", "s_right", "s_up", "s_down").length() > 0.4 or Input.is_action_just_pressed("s_jump") or Input.is_action_just_pressed("s_interact")):
			_up()
		return
	if h.position.distance_to(position) > 1.9 or not h.mover.grounded() or not h.input_enabled:
		return
	lv.tip = "[s_interact]  " + str(d.tip)
	if Input.is_action_just_pressed("s_interact"):
		_sits = true
		_t = 0.0
		h.stop_action()
		h.input_enabled = false
		h.mounted = true
		var seat := position + way * 0.12
		h.mover.place(Vector3(seat.x, position.y, seat.z))
		h.position = Vector3(seat.x, position.y, seat.z)
		h.facing = rotation.y
		h.rotation.y = rotation.y
		finish()


func _up() -> void:
	var h := lv.hero
	_sits = false
	if d.opens != "":
		preload("res://slice/extras/flag.gd").raise(lv, d.opens)
	h.mounted = false
	h.input_enabled = true
	var p := position + Vector3(0, 0, 1).rotated(Vector3.UP, rotation.y) * 0.9
	h.mover.place(Vector3(p.x, lv.height_at(p.x, p.z), p.z))
	h.position = h.mover.pos


func again() -> void:
	if _sits:
		_up()
