extends SliceExtra
## Something worth finding off the road. No sign and no arrow points to it; he sees something odd and goes to look.
## "at", "up" (metres over the plain; nothing: on the ground), "yaw", "what": swing, mace, or a prop (tasks/props.gd),
## "tip": what E does ("Look"), "says": his words, "tells": one quiet line on the screen, "smoke": true a thin thread of it,
## "gives": what stays with him for good: {"petals": 1}, {"dive": 0.25}, {"mend": 0.2} ... (devotion.gd value()).

var _thing: Node3D
var _t := 0.0


func first() -> Dictionary:
	return {"up": null, "yaw": 0.0, "what": "nest", "tip": "Look", "says": "", "tells": "", "smoke": false, "gives": {}, "near": 2.2, "size": 1.0}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 2.0


func begin() -> void:
	position = lv.ground(d.at)
	if d.up != null:
		position.y = float(d.up)
	rotation.y = deg_to_rad(d.yaw)
	match d.what:
		"swing": _thing = _swing()
		"mace": _thing = _mace()
		"": _thing = Node3D.new()
		_: _thing = SliceProps.make(d.what)
	add_child(_thing)
	_thing.scale = Vector3.ONE * float(d.size)
	if d.smoke:
		var s := CPUParticles3D.new()
		s.mesh = QuadMesh.new()
		(s.mesh as QuadMesh).size = Vector2(0.7, 0.7)
		s.material_override = SliceFx.billboard_mat(SliceFx.smoke_tex(), false, Color(0.72, 0.72, 0.74, 0.30))
		s.amount = 26
		s.lifetime = 7.0
		s.preprocess = 7.0
		s.direction = Vector3.UP
		s.spread = 5.0
		s.initial_velocity_min = 0.9
		s.initial_velocity_max = 1.2
		s.gravity = Vector3(0.05, 0.02, 0)
		s.scale_amount_min = 0.6
		s.scale_amount_max = 1.5
		add_child(s)
		s.position = Vector3(0, 0.6, 0)


static func _wood() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.40, 0.26, 0.15)
	m.roughness = 0.95
	return m


## A child's swing: a board on two ropes from a bough above, worn smooth.
func _swing() -> Node3D:
	var n := Node3D.new()
	var hang := Node3D.new()
	n.add_child(hang)
	hang.position.y = 2.5
	hang.set_meta("hangs", true)
	var board := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(0.7, 0.05, 0.26)
	board.mesh = b
	board.material_override = _wood()
	board.position.y = -2.05
	hang.add_child(board)
	var bough := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.09
	c.bottom_radius = 0.15
	c.height = 3.4
	bough.mesh = c
	bough.material_override = _wood()
	bough.rotation.z = PI * 0.5 - 0.06
	hang.add_child(bough)
	for x in [-1.45, 1.45]: # it hangs between two pairs of crossed poles
		for z in [-1.0, 1.0]:
			var pole := MeshInstance3D.new()
			var p := CylinderMesh.new()
			p.top_radius = 0.05
			p.bottom_radius = 0.075
			p.height = 2.95
			pole.mesh = p
			pole.material_override = _wood()
			pole.position = Vector3(x, 1.25, z * 0.42)
			pole.rotation.x = z * -0.30
			n.add_child(pole)
	for x in [-0.3, 0.3]:
		var rope := MeshInstance3D.new()
		var r := CylinderMesh.new()
		r.top_radius = 0.018
		r.bottom_radius = 0.018
		r.height = 2.05
		rope.mesh = r
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.70, 0.58, 0.38)
		rope.material_override = m
		rope.position = Vector3(x, -1.025, 0)
		hang.add_child(rope)
	return n


## A mace for a boy of four, its handle dark from being held.
func _mace() -> Node3D:
	var n := Node3D.new()
	var m := SliceMason.new()
	m.turned("wood", Vector3.ZERO, [[0.0, 0.0], [0.035, 0.01], [0.03, 0.05], [0.022, 0.08], [0.024, 0.42], [0.05, 0.45], [0.105, 0.50], [0.125, 0.58], [0.105, 0.66], [0.05, 0.71], [0.02, 0.76], [0.0, 0.77]], 12)
	m.put(n)
	n.rotation = Vector3(0, 0, deg_to_rad(68))
	n.position = Vector3(-0.3, 0.06, 0)
	return n


func tick(dt: float) -> void:
	_t += dt
	if d.what == "swing":
		_thing.get_child(0).rotation.x = sin(_t * 1.5) * 0.10
	var h := lv.hero
	if on or h.position.distance_to(position) > float(d.near) or not h.mover.grounded():
		return
	lv.tip = "[s_interact]  " + str(d.tip)
	if Input.is_action_just_pressed("s_interact"):
		finish()
		lv.styles.feat("find", "find_" + str(d.get("id", d.what)))
		if d.says != "":
			lv.hud.say("Angada", d.says, 4.0, h)
		if d.tells != "":
			lv.hud.toast(d.tells)
		if not d.gives.is_empty():
			lv.devotion.keep(d.gives)
			lv.audio.play("bell", -6.0)
