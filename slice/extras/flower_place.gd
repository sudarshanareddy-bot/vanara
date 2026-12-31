extends SliceExtra
## A place somebody loved, and flowers growing there. He picks some, and remembers: the words come while he is free to walk.
##   {"do": "flower_place", "id", "at", "up": metres or null, "kind": "marigold" | "jasmine" | "mango", "lines": [[who, words, seconds], ...], "thing": "" | "post"}

const KIND := {"marigold": [Color(1.0, 0.52, 0.05), Color(0.13, 0.30, 0.09)], "jasmine": [Color(0.95, 0.93, 0.84), Color(0.10, 0.27, 0.11)], "mango": [Color(0.93, 0.78, 0.40), Color(0.15, 0.31, 0.10)]}

var _bunch: Node3D
var _t := -1.0
var _i := 0
var _far := 0.0


func first() -> Dictionary:
	return {"up": null, "kind": "marigold", "lines": [], "thing": ""}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 2.6


func begin() -> void:
	position = lv.ground(d.at)
	if d.up is String: # on whatever has been built there
		position.y = lv.world.floor_at(Vector3(position.x, 60.0, position.z), 0.0, false).y
	elif d.up != null:
		position.y = float(d.up)
	if d.thing == "post":
		_post()
	var look: Array = KIND[d.kind]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var green := _paint(look[1])
	var bloom := _paint(look[0])
	_bunch = Node3D.new()
	if d.up != null: # a stone trough on a roof
		var m := SliceMason.new()
		m.box("stone", Vector3.ZERO, Vector3(1.5, 0.42, 0.7), 0.06)
		m.put(self)
	add_child(_bunch)
	var foot := 0.38 if d.up != null else 0.0
	for i in 46:
		var a := i * 2.4
		var r := 0.62 * sqrt((i + 0.5) / 46.0)
		var at := Vector3(cos(a) * r, foot, sin(a) * r * (0.42 if d.up != null else 1.0))
		var high := lerpf(0.62, 0.30, r / 0.62) * rng.randf_range(0.8, 1.15)
		var tip := at * Vector3(1.18, 1, 1.18) + Vector3(rng.randf_range(-0.05, 0.05), high, rng.randf_range(-0.05, 0.05))
		_stalk(at, tip, green)
		for k in 3: # leaves
			_ball(at.lerp(tip, 0.35 + 0.2 * k) + Vector3(cos(a + k * 2.1), 0, sin(a + k * 2.1)) * 0.06, Vector3(0.075, 0.018, 0.035), green, a + k * 2.1)
		if i % 2 == 0:
			var n := _ball(tip, Vector3(0.062, 0.045, 0.062), bloom, 0.0)
			n.set_meta("bloom", i % 4 == 0)


## The post of the training yard: its upper half was broken off by one blow, and lower down, as high as a child's shoulder, the wood is worn smooth.
func _post() -> void:
	var m := SliceMason.new()
	var foot := Vector3(-1.9, 0, 0.4)
	m.box("stone", foot + Vector3(0, -0.3, 0), Vector3(1.1, 0.42, 1.1), 0.08)
	m.turned("wood", foot, [[0.0, 0.10], [0.24, 0.10], [0.24, 0.62], [0.17, 0.72], [0.155, 0.86], [0.17, 1.0], [0.24, 1.12], [0.235, 1.72], [0.0, 1.66]], 14)
	for i in 7: # splinters
		var a := i * 0.9
		m.bar("wood", foot + Vector3(cos(a) * 0.15, 1.62, sin(a) * 0.15), foot + Vector3(cos(a) * 0.19, 1.84 + 0.14 * (i % 3), sin(a) * 0.19), 0.035)
	m.bar("wood", foot + Vector3(-1.0, 0.16, 1.1), foot + Vector3(0.75, 0.16, 1.75), 0.2) # what fell
	m.ring("red", foot + Vector3(0, 1.38, 0), 0.245, 0.02)
	m.put(self)
	var p := position + foot
	lv.world.add_box(Vector2(p.x, p.z), Vector2(0.3, 0.3), 0.0, position.y - 0.3, position.y + 1.8)


func _paint(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.85
	return m


func _stalk(a: Vector3, b: Vector3, m: Material) -> void:
	var n := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.006
	c.bottom_radius = 0.010
	c.height = a.distance_to(b)
	c.radial_segments = 5
	n.mesh = c
	n.material_override = m
	_bunch.add_child(n)
	n.position = (a + b) * 0.5
	n.basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))


func _ball(at: Vector3, r: Vector3, m: Material, turn: float) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 1.0
	s.height = 2.0
	s.radial_segments = 8
	s.rings = 4
	n.mesh = s
	n.material_override = m
	n.scale = r
	n.rotation.y = -turn
	_bunch.add_child(n)
	n.position = at
	return n


func tick(dt: float) -> void:
	var h := lv.hero
	if not on:
		if h.position.distance_to(position) < 1.9 and h.mover.grounded():
			lv.tip = "[s_interact]  Pick some flowers"
			if Input.is_action_just_pressed("s_interact") and h.input_enabled:
				var to := position - h.position
				h.facing = atan2(to.x, to.z)
				h.play_action("PickUp_Table", 0.8, 0.15)
				_t = -1.1
				_picked()
				lv.audio.play_at("step", position, -8.0)
				finish()
		return
	if _i >= d.lines.size():
		return
	_t += dt
	if _t >= 0.0:
		var l: Array = d.lines[_i]
		_i += 1
		_t = -float(l[2]) - 0.6
		lv.hud.say(l[0], l[1], l[2], _of(l[0]))


func _of(who: String) -> Node3D:
	if who == "Angada":
		return lv.hero
	return lv.allies.one(who.to_lower())


func _picked() -> void:
	for n in _bunch.get_children():
		if n.get_meta("bloom", false):
			n.visible = false


func sign_at() -> Vector3:
	return position + Vector3(0, 1.4, 0)


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		_i = 99
		_picked()
