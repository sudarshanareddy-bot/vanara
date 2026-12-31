extends SliceExtra
## Rows of sharpened logs along the edge of a trench or a camp. Solid, and low enough to leap over.
##   rows: [[[x, z], [x, z], how high], ...]; gaps: [[x, z, radius]] where a path goes through


func first() -> Dictionary:
	return {"rows": [], "gaps": []}


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	var log_ := CylinderMesh.new()
	log_.top_radius = 0.11
	log_.bottom_radius = 0.12
	log_.height = 1.0
	log_.radial_segments = 7
	log_.rings = 1
	var tip := CylinderMesh.new()
	tip.top_radius = 0.0
	tip.bottom_radius = 0.11
	tip.height = 1.0
	tip.radial_segments = 7
	tip.rings = 1
	var logs: Array[Transform3D] = []
	var tips: Array[Transform3D] = []
	for r: Array in d.rows:
		var a := Vector2(r[0][0], r[0][1])
		var b := Vector2(r[1][0], r[1][1])
		var high := float(r[2])
		var way := (b - a).normalized()
		var yaw := atan2(-way.y, way.x)
		var n := int(a.distance_to(b) / 0.27)
		for i in n:
			var p := a + way * (i + 0.5) * 0.27
			if d.gaps.any(func(g): return p.distance_to(Vector2(g[0], g[1])) < float(g[2])):
				continue
			var tall := high + dice.randf_range(-0.16, 0.12)
			var foot := Vector3(p.x, lv.height_at(p.x, p.y) - 0.35, p.y)
			var lean := Basis(Vector3(way.x, 0, way.y), dice.randf_range(-0.05, 0.05)) * Basis(Vector3.UP, dice.randf() * TAU)
			logs.append(Transform3D(lean * Basis.from_scale(Vector3(1, tall + 0.35, 1)), foot + lean.y * (tall + 0.35) * 0.5))
			tips.append(Transform3D(lean * Basis.from_scale(Vector3(1, 0.32, 1)), foot + lean.y * (tall + 0.35 + 0.16)))
			if i % 4 == 2:
				lv.world.add_box(p, Vector2(0.54, 0.13), yaw, foot.y, foot.y + tall + 0.35)
	var wood := StandardMaterial3D.new()
	wood.albedo_texture = load(SliceOrnate.DIR + "dark_wooden_planks/dark_wooden_planks_diff_1k.jpg")
	wood.albedo_color = Color(1.25, 1.1, 0.95)
	wood.roughness = 0.95
	wood.uv1_triplanar = true
	for q in [[log_, logs], [tip, tips]]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = q[0]
		mm.instance_count = q[1].size()
		for i in q[1].size():
			mm.set_instance_transform(i, q[1][i])
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = wood
		add_child(n)
