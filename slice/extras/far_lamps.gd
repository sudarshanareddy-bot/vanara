extends SliceExtra
## The lamps of a city far away at night: small warm lights on its hill, thicker towards the middle, in one draw.
##   at: [x, z] its middle; r: metres round it; count; when: facts before they are lit
## Half of them burn on the walls and ledges of its towers, where the country's place "at" has buildings (far.gd).

var _n: MultiMeshInstance3D
var _k := 0.0
var _mat: StandardMaterial3D


func first() -> Dictionary:
	return {"r": 90.0, "count": 300, "when": []}


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	var dice := RandomNumberGenerator.new()
	dice.seed = 11
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	_mat = StandardMaterial3D.new()
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_mat.billboard_keep_scale = true
	_mat.disable_fog = true
	_mat.vertex_color_use_as_albedo = true
	var soft := GradientTexture2D.new()
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(1.0, 0.5)
	soft.width = 32
	soft.height = 32
	soft.gradient = Gradient.new()
	soft.gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)])
	soft.gradient.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	_mat.albedo_texture = soft
	quad.material = _mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = quad
	mm.instance_count = int(d.count)
	var walls := _walls()
	for i in mm.instance_count:
		if not walls.is_empty() and i % 2 == 0:
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * dice.randf_range(1.2, 2.6)), walls[dice.randi() % walls.size()]))
			mm.set_instance_color(i, Color(1.0, dice.randf_range(0.50, 0.72), dice.randf_range(0.18, 0.34)))
			continue
		var a := dice.randf() * TAU
		var far := float(d.r) * pow(dice.randf(), 0.75)
		var x: float = d.at[0] + cos(a) * far
		var z: float = d.at[1] + sin(a) * far
		var up := 7.0 + (dice.randf() * 26.0 if far < float(d.r) * 0.5 and dice.randf() < 0.45 else dice.randf() * 5.0) # windows high in the towers
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * dice.randf_range(1.0, 2.4)), Vector3(x, lv.world.country.lie(x, z) + up, z)))
		mm.set_instance_color(i, Color(1.0, dice.randf_range(0.50, 0.72), dice.randf_range(0.18, 0.34)))
	_n = MultiMeshInstance3D.new()
	_n.multimesh = mm
	_n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_n.visible = false
	add_child(_n)


## Places on the city's buildings, a little before the stone on the side that looks to the level.
func _walls() -> Array[Vector3]:
	var out: Array[Vector3] = []
	var mid := Vector3(d.at[0], 0, d.at[1])
	var here := lv.plan.start
	for far in lv.get_children().filter(func(n): return n is SliceFar):
		for b in far.get_children():
			if b is MeshInstance3D or not b is Node3D or Vector2(b.position.x - mid.x, b.position.z - mid.z).length() > float(d.r) * 1.3:
				continue
			for m: MeshInstance3D in SliceActor._all(b, "MeshInstance3D", []):
				if m.mesh == null:
					continue
				var pts := m.mesh.get_faces()
				for k in range(0, pts.size(), maxi(pts.size() / 150, 1)):
					var p: Vector3 = m.global_transform * pts[k]
					var to := here - p
					to.y = 0.0
					if (p - b.position).dot(to) > 0.0: # not at its back
						out.append(p + to.normalized() * 1.2)
	return out


## Not tick(): that rests while a scene plays, and a scene is what they are for.
func _process(dt: float) -> void:
	if _n == null or lv.story == null or lv.mode != "play":
		return
	_k = move_toward(_k, 1.0 if lv.story.holds(d.when) else 0.0, dt / 5.0)
	_n.visible = _k > 0.0
	_mat.albedo_color = Color(1, 1, 1, _k)
