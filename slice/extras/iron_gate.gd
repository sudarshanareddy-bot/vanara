extends SliceExtra
## The iron gate that shuts the river: two bronze-bound leaves between towers, behind them the river stands `behind` metres
## high and spurts through every crack. When everything that opens it is done (its id is opened like a gate, or `after`
## facts hold), it breaks, falls, and the flood runs off.
##   "at", "yaw" (its outer side looks there), "wide", "tall", "behind": height of the water above the river, "long": how far it reaches back,
##   "holds": seconds it still stands after that (a scene begins meanwhile; it falls in the scene too)

var _leaves: Array = []
var _lake: MeshInstance3D
var _lake_mat: ShaderMaterial
var _jets: Array = []
var _t := -1.0
var _y := 0.0
var _wait := 0.0
var _boxes: Array = []
var _spray := 0.0
var _sheet: MeshInstance3D


func first() -> Dictionary:
	return {"yaw": 180.0, "wide": 20.0, "tall": 13.0, "behind": 6.0, "long": 60.0, "after": [], "holds": 0.0}


func _far(p: Vector3) -> Vector3:
	return p.rotated(Vector3.UP, deg_to_rad(float(d.yaw)))


func begin() -> void:
	top_level = true
	_y = SliceCountry.WATER
	global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(float(d.yaw))), Vector3(d.at[0], _y, d.at[1]))
	var w: float = d.wide
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.20, 0.17, 0.15)
	iron.metallic = 0.75
	iron.roughness = 0.55
	iron.albedo_texture = lv._tex("rusty_metal/rusty_metal_diff_1k.jpg") if ResourceLoader.exists("res://slice/assets/env/rusty_metal/rusty_metal_diff_1k.jpg") else null
	iron.vertex_color_use_as_albedo = true
	iron.uv1_triplanar = true
	for s in [-1.0, 1.0]:
		var hub := Node3D.new()
		add_child(hub)
		hub.position = Vector3(s * w * 0.5, -3.0, 0)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var hw := w * 0.25 - 0.05
		var high: float = d.tall + 3.0
		var mid: float = -s * hw
		SliceBronze.block(st, Vector3(mid, high * 0.5, 0), Vector3(hw, high * 0.5, 0.28), 0.0, 0.75, 0.06)
		for i in 7: # bands across
			SliceBronze.block(st, Vector3(mid, 0.6 + i * (high - 1.2) / 6.0, -0.34), Vector3(hw, 0.24, 0.10), 0.0, 1.25, 0.04)
			SliceBronze.block(st, Vector3(mid, 0.6 + i * (high - 1.2) / 6.0, 0.34), Vector3(hw, 0.24, 0.10), 0.0, 1.25, 0.04)
			for j in 9: # rivets
				SliceBronze.block(st, Vector3(mid - hw + (j + 0.5) * hw * 2.0 / 9.0, 0.6 + i * (high - 1.2) / 6.0, 0.46), Vector3(0.10, 0.10, 0.06), 0.0, 1.5, 0.04)
		for q in [-1.0, 1.0]:
			SliceBronze.block(st, Vector3(mid + q * (hw - 0.22), high * 0.5, 0.36), Vector3(0.20, high * 0.5, 0.09), 0.0, 1.15, 0.04)
		var n := _put(st.commit(), iron, hub)
		n.position = Vector3.ZERO
		_leaves.append(hub)
		var at := global_position + _far(Vector3(s * w * 0.25, 0, 0))
		_boxes.append(lv.world.add_box(Vector2(at.x, at.z), Vector2(w * 0.25, 0.5), deg_to_rad(float(d.yaw)), _y - 4.0, _y + float(d.tall)))
	var plane := PlaneMesh.new()
	plane.size = Vector2(w + 4.0, d.long)
	plane.subdivide_depth = 30
	plane.subdivide_width = 12
	_lake = MeshInstance3D.new()
	_lake.mesh = plane
	var sea := lv.get_node_or_null("Water") as MeshInstance3D
	_lake.material_override = sea.material_override if sea and sea.material_override else sea.mesh.surface_get_material(0) if sea and sea.mesh else null
	add_child(_lake)
	_lake.position = Vector3(0, d.behind, -float(d.long) * 0.5 - 0.3)
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	for i in 9: # where it spurts through
		_jets.append(Vector3(rng.randf_range(-w * 0.45, w * 0.45) if i > 2 else rng.randf_range(-0.2, 0.2), rng.randf_range(0.8, float(d.behind) - 0.6), 0.5))


func _put(m: Mesh, mat: Material, on_: Node3D) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat
	n.set_meta("dressed", true)
	on_.add_child(n)
	return n


func _spurt(from: Vector3, hard: float, many: int) -> void:
	SliceBits.of(lv).throw("drop", many, to_global(from), {"dir": global_basis * Vector3(0, 0.12, 1), "spread": 9.0, "speed": [hard * 0.7, hard], "round": 0.15, "fall": 9.0, "life": [0.7, 1.3], "size": [0.05, 0.14], "long": 2.4, "colours": [Color(0.74, 0.70, 0.62), Color(0.86, 0.84, 0.80)]})


func tick(dt: float) -> void:
	var near := lv.hero.position.distance_to(global_position) < 90.0
	if _t < 0.0:
		_spray += dt
		if near and _spray > 0.07:
			_spray = 0.0
			for j in 2:
				_spurt(_jets[randi() % _jets.size()], 6.5, 4)
		if not d.after.is_empty() and lv.story.holds(d.after):
			_t = -0.5
			_wait += dt
			if _wait < float(d.holds):
				return
			_t = 0.0
			finish()
		return
	if _t > 14.0:
		return
	var was := _t
	_t += dt
	if was < 0.2 and _t >= 0.2:
		lv.audio.play_at("slam", global_position, 6.0, 0.5)
		lv.kick(0.8)
	for i in 2: # first they shudder, then they go down before the water
		var k := smoothstep(0.9, 2.6, _t)
		var shake := sin(_t * 47.0 + i) * 0.012 * (1.0 - k) * minf(_t * 2.0, 1.0)
		_leaves[i].rotation = Vector3(k * k * 1.46 + shake, 0, 0)
	if was < 2.5 and _t >= 2.5:
		for b in _boxes:
			b.y1 = b.y0 + 0.1
		lv.audio.play_at("slam", global_position, 6.0, 0.35)
		lv.kick(1.0)
	if _t > 0.8:
		var hard := 1.0 - smoothstep(7.0, 13.0, _t)
		for i in int(ceil(14.0 * hard)):
			_spurt(Vector3(randf_range(-0.48, 0.48) * float(d.wide), randf_range(0.0, float(d.behind)) * hard, 0.6), 15.0, 4)
			if i % 3 == 0:
				SliceBits.of(lv).throw("puff", 1, to_global(Vector3(randf_range(-0.5, 0.5) * float(d.wide), 0.6, randf_range(1.0, 9.0))), {"dir": global_basis * Vector3(0, 0.4, 1), "spread": 40.0, "speed": [2.0, 6.0], "fall": 0.6, "drag": 1.0, "life": [0.8, 1.7], "size": [0.8, 2.2], "colours": [Color(0.80, 0.78, 0.74, 0.5)]})
	_lake.position.y = lerpf(float(d.behind), -0.05, smoothstep(1.4, 13.0, _t))


## The story may speak while it falls.
func _process(dt: float) -> void:
	if lv and is_instance_valid(lv.played) and lv.played.on:
		tick(dt)


func recall(m: Dictionary) -> void:
	on = m.get("on", false)
	if on:
		_t = 99.0
		_lake.position.y = -0.05
		for b in _boxes:
			b.y1 = b.y0 + 0.1
		for l in _leaves:
			l.rotation = Vector3(1.46, 0, 0)


func sign_at() -> Vector3:
	return global_position + Vector3(0, float(d.tall) + 1.0, 0)
