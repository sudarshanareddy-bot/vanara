extends SliceExtra
## "Nobody will thank him": a green shoot between two stones, and one mouthful left in his water skin. He may give it, drink it,
## or walk on. "extra:<id>" is true once he has given it. The deed "help:<level>/shoot" is kept with the journey, so that a later
## level can show the small tree: lv.devotion.did("help", "shoot").

var _shoot: Node3D
var _spent := false
var _grown := 0.0


func begin() -> void:
	var at := lv.ground(d.at)
	for q: Array in [[-0.42, 0.1, 0.5, 0.4], [0.46, -0.06, 0.6, 2.1]]:
		var n := MeshInstance3D.new()
		n.mesh = SliceBoulders.models()[int(q[3])]
		n.material_override = SliceBoulders.material(lv.ground_mask)
		lv.add_child(n)
		n.scale = Vector3.ONE * q[2] * 0.42
		n.position = at + Vector3(q[0], -0.06, q[1])
		n.rotation.y = q[3]
	_shoot = Node3D.new()
	lv.add_child(_shoot)
	_shoot.position = at + Vector3(0, -0.01, 0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stem := func(a: Vector3, b: Vector3, r: float) -> void:
		for i in 5:
			var p := Vector3(cos(TAU * i / 5.0), 0, sin(TAU * i / 5.0)) * r
			var q := Vector3(cos(TAU * (i + 1) / 5.0), 0, sin(TAU * (i + 1) / 5.0)) * r
			for v in [a + p, b + p * 0.6, a + q, a + q, b + p * 0.6, b + q * 0.6]:
				st.set_color(Color(0.30, 0.46, 0.14))
				st.add_vertex(v)
	stem.call(Vector3.ZERO, Vector3(0.02, 0.30, 0.01), 0.013)
	for i in 4:
		var a := i * 2.4
		var out := Vector3(cos(a), 0.42 + 0.1 * i, sin(a)).normalized()
		var side := out.cross(Vector3.UP).normalized()
		var root := Vector3(0.01, 0.13 + 0.055 * i, 0.0)
		var long := 0.19 - 0.02 * i
		for s: float in [-1.0, 1.0]:
			for v in [root, root + out * long * 0.5 + side * s * long * 0.27, root + out * long]:
				st.set_color(Color(0.36, 0.66, 0.16).lightened(0.12 * (i % 2)))
				st.add_vertex(v)
	st.generate_normals()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.6
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = m
	n.set_meta("dressed", true)
	_shoot.add_child(n)
	SliceLife.of(lv).wake(at, 0.9, true, 0.8)


func tick(dt: float) -> void:
	if on and _grown < 1.0:
		_grown = minf(_grown + dt / 3.0, 1.0)
		_shoot.scale = Vector3.ONE * lerpf(1.0, 1.7, smoothstep(0.0, 1.0, _grown))
	var h := lv.hero
	if _spent or not h.mover.grounded() or h.position.distance_to(_shoot.position) > 1.8 or lv.tip != "" or lv._live_demons() > 0 and lv._in_a_fight():
		return
	lv.tip = "[s_interact]  Give it your last mouthful of water      [s_heal]  Drink it yourself"
	if Input.is_action_just_pressed("s_interact"):
		_spent = true
		h.turn_towards((_shoot.position - h.position) * Vector3(1, 0, 1), 1.0, 20.0)
		PolyStance.sit(h.skel, 1.6)
		h._hands_free(true)
		get_tree().create_timer(1.7).timeout.connect(func() -> void:
			PolyStance.rise(h.skel)
			h._hands_free(false))
		SliceBits.of(lv).throw("drop", 26, _shoot.position + Vector3(0, 0.75, 0), {"dir": Vector3.DOWN, "spread": 14.0, "speed": [0.4, 1.4], "round": 0.07, "fall": 8.0, "life": [0.3, 0.7], "size": [0.02, 0.05], "colours": [Color(0.8, 0.91, 1.0)]})
		SliceLife.of(lv).wake(_shoot.position, 2.4)
		lv.devotion.deed("help", "shoot", true)
		finish()
	elif Input.is_action_just_pressed("s_heal"):
		_spent = true
		lv.audio.play("click", -8.0)


func memory() -> Dictionary:
	return {"on": on, "spent": _spent}


func recall(m: Dictionary) -> void:
	super(m)
	_spent = m.get("spent", false)
