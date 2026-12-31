extends SliceExtra
## A great feather lies in the rock. Whoever finds it takes it with him; when somebody whom it concerns is carried home
## ("carried": the id of a person of the extra "bearer"), it is given to him and he says "says".
##   "when": facts before it can be found; "tint"; "after": fact when it is given

var n: Node3D
var found := false
var _given := false
var _t := 0.0


func first() -> Dictionary:
	return {"when": [], "carried": "", "name": "", "says": "", "tint": "7a4a2c", "toast": "A great brown feather", "words": "It is as long as his arm. No bird that lives here has such feathers."}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(d.at[0] - x, d.at[1] - z).length() < 2.5


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	n = Node3D.new()
	add_child(n)
	var p := lv.ground(d.at)
	n.position = p + Vector3(0, 0.10, 0)
	n.rotation = Vector3(-0.5, 0.7, 0.12) # it leans in the grass, so that it is seen
	var mi := MeshInstance3D.new()
	mi.mesh = quill(1.25, 0.17, Color(d.tint))
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.75
	mi.material_override = mat
	n.add_child(mi)


## A flight feather: a pale shaft that bends, and a vane on each side, torn here and there.
static func quill(long: float, wide: float, c: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const MANY := 26
	var mid := func(k: float) -> Vector3: return Vector3(0.10 * k * k, 0.12 * sin(k * PI) * 0.6, long * k)
	for i in MANY:
		var k0 := float(i) / MANY
		var k1 := float(i + 1) / MANY
		var a: Vector3 = mid.call(k0)
		var b: Vector3 = mid.call(k1)
		var r0 := lerpf(0.013, 0.003, k0)
		var r1 := lerpf(0.013, 0.003, k1)
		for s in [0, 1, 2]:
			var u := Vector3.RIGHT.rotated(Vector3.BACK, TAU * s / 3.0)
			var v := Vector3.RIGHT.rotated(Vector3.BACK, TAU * (s + 1) / 3.0)
			st.set_color(Color(0.86, 0.78, 0.62))
			for q in [a + u * r0, b + u * r1, b + v * r1, a + u * r0, b + v * r1, a + v * r0]:
				st.add_vertex(q)
		if k0 < 0.18:
			continue
		for side in [-1.0, 1.0]:
			var w := func(k: float) -> float: return wide * (0.55 if side < 0.0 else 1.0) * pow(sin(clampf((k - 0.16) / 0.86, 0.0, 1.0) * PI), 0.45)
			var torn := 0.55 if (i * 7 + int(side)) % 9 == 0 else 1.0
			var o0: Vector3 = a + Vector3(side * w.call(k0) * torn, -0.02, 0.09)
			var o1: Vector3 = b + Vector3(side * w.call(k1), -0.02, 0.09)
			var bar := 0.72 if i % 5 < 2 else 1.0
			for q in [[a, 1.15], [b, 1.15], [o1, bar], [a, 1.15], [o1, bar], [o0, bar]]:
				st.set_color(Color(c.r * q[1], c.g * q[1], c.b * q[1]))
				st.add_vertex(q[0])
	st.generate_normals()
	return st.commit()


func _bearer() -> SliceExtra:
	for x in lv.extras:
		if x.has_method("lift") and x.folk.any(func(m): return m.q.id == d.carried):
			return x
	return null


func tick(dt: float) -> void:
	n.visible = not found and lv.story.holds(d.when)
	_t += dt
	var h := lv.hero
	if n.visible:
		if fmod(_t, 2.2) < dt and h.position.distance_to(n.position) < 25.0:
			SliceBits.of(lv).throw("puff", 2, n.position + Vector3(0, 0.5, 0.4), {"dir": Vector3.UP, "spread": 50.0, "speed": [0.1, 0.35], "fall": 0.0, "life": [1.0, 1.8], "size": [0.02, 0.04], "colours": [Color(1.0, 0.86, 0.55)]})
		if h.position.distance_to(n.position) < 1.9 and h.mover.grounded() and h.bears == null:
			lv.tip = "[s_interact]  Pick up the feather"
			if Input.is_action_just_pressed("s_interact"):
				found = true
				lv.hud.toast(d.toast)
				lv.hud.say("", d.words, 4.0)
		return
	if found and not _given:
		var b := _bearer()
		if b and b.folk.any(func(m): return m.q.id == d.carried and m.home):
			_t = minf(_t, 0.0) if not has_meta("waits") else _t
			set_meta("waits", true)
			if _t > 5.0: # after his own words
				_given = true
				lv.hud.say(d.name, d.says, 5.5)
				finish()


func memory() -> Dictionary:
	return {"on": on, "found": found, "given": _given}


func recall(m: Dictionary) -> void:
	super(m)
	found = m.get("found", false)
	_given = m.get("given", false)
