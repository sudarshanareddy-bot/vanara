extends SliceExtra
## Bronze bells in an open tower, and the storm that strikes the point on its top again and again.
##   "ys": heights of the bells above the ground, "top": height of the point, "every": seconds between two strokes,
##   "until": facts after which the sky leaves it alone, "ring": facts at which every bell rings, "board": [x, z] a game scratched into the floor

var _next := 5.0
var _bells: Array = []
var _swing := 0.0
var _tip: Vector3


func first() -> Dictionary:
	return {"ys": [], "top": 18.0, "every": 9.0, "until": [], "ring": [], "board": [], "size": 1.0}


func begin() -> void:
	var y := lv.ground(d.at).y
	for h in d.ys:
		var hub := Node3D.new()
		add_child(hub)
		hub.global_position = Vector3(d.at[0], y + h, d.at[1])
		var n := MeshInstance3D.new()
		n.mesh = SliceBronze.turned(SliceBronze.BELL, 20)
		n.material_override = SliceBronze.bronze(true)
		n.set_meta("dressed", true)
		hub.add_child(n)
		var box := n.mesh.get_aabb()
		var k: float = 1.15 * float(d.size) / box.size.y
		n.scale = Vector3.ONE * k
		n.position.y = -box.end.y * k
		var hook := CylinderMesh.new() # the iron it hangs from, up into the ceiling
		hook.top_radius = 0.05
		hook.bottom_radius = 0.05
		hook.height = 0.5
		var o := MeshInstance3D.new()
		o.mesh = hook
		o.material_override = SliceBronze.bronze(true)
		o.set_meta("dressed", true)
		add_child(o)
		o.global_position = hub.global_position + Vector3(0, 0.22, 0)
		_bells.append(hub)
	_tip = Vector3(d.at[0], y + float(d.top), d.at[1])
	var rod := CylinderMesh.new()
	rod.top_radius = 0.02
	rod.bottom_radius = 0.09
	rod.height = 4.4
	var r := MeshInstance3D.new()
	r.mesh = rod
	r.material_override = SliceBronze.bronze(false)
	add_child(r)
	r.global_position = _tip - Vector3(0, 2.2, 0)
	if not d.board.is_empty():
		_board(lv.ground(d.board))


## Lines scratched into a slab, and the stones of a game that nobody finished.
func _board(at: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	SliceBronze.block(st, Vector3(0, 0.03, 0), Vector3(0.95, 0.07, 0.95), 0.0, 1.0, 0.03)
	for i in 6:
		for q in [[Vector3(-0.75 + i * 0.3, 0.101, 0), Vector3(0.012, 0.004, 0.75)], [Vector3(0, 0.101, -0.75 + i * 0.3), Vector3(0.75, 0.004, 0.012)]]:
			SliceBronze.block(st, q[0], q[1], 0.0, 0.32, 0.001)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6
	for i in 9:
		SliceBronze.block(st, Vector3(-0.6 + 0.3 * rng.randi_range(0, 4), 0.145, -0.6 + 0.3 * rng.randi_range(0, 4)), Vector3(0.055, 0.045, 0.055), rng.randf() * 3.0, 0.45 if i % 2 else 1.5, 0.025)
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = SliceBronze.stone(lv)
	n.set_meta("dressed", true)
	add_child(n)
	n.global_position = at
	n.global_rotation.y = 0.35


func tick(dt: float) -> void:
	_swing = maxf(0.0, _swing - dt * 0.12)
	for i in _bells.size():
		_bells[i].rotation.x = sin(lv.elapsed * 4.2 + i) * 0.42 * _swing
	if not d.ring.is_empty() and not on and lv.story.holds(d.ring):
		_swing = 1.0
		for i in 5:
			get_tree().create_timer(i * 0.7).timeout.connect(func() -> void: lv.audio.play_at("bell", _tip, 6.0, 0.7 + 0.12 * (i % 3)))
		finish()
	if not d.until.is_empty() and lv.story.holds(d.until) or lv.hero.position.distance_to(_tip) > 75.0:
		return
	_next -= dt
	if _next <= 0.0:
		_next = float(d.every) * randf_range(0.8, 1.25)
		SliceWonder.bolt(lv, _tip, 0.8)
		_swing = maxf(_swing, 0.35)
		lv.audio.play_at("bell", _tip, -4.0, 0.72)
