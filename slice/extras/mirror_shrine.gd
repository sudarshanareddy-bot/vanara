class_name SliceMirrorShrine
extends SliceExtra
## The flooded shrine at the end of the trench (The Stealer of Faces): a long yard of old slabs with pools in it, "broken mirrors
## of water". Fire dies in the pools; when Vajradamshtra breaks the wall, water covers the whole yard (boss/facetaker.gd).
##   half [x, z] of the yard; pools [[x, z, half x, half z], ...] from its middle; spring [x, z]: where the wall breaks

const DEEP := 0.42
var base := 0.0
var level_ := 0.0 ## 0 pools only, 1 the whole yard under water
var _to := 0.0
var _rate := 1.0
var _sheet: MeshInstance3D
var _fall: Node3D
var _rng := RandomNumberGenerator.new()


func first() -> Dictionary:
	return {"half": [11, 15], "pools": [], "spring": [10.5, 0]}


func _in(x: float, z: float, more: float) -> bool:
	return absf(x - d.at[0]) < d.half[0] + more and absf(z - d.at[1]) < d.half[1] + more


## The yard is one level floor, and the pools are let into it.
func shape(w: SliceWorld) -> void:
	base = w.height(d.at[0], d.at[1])
	const SOFT := 7.0
	for z in range(int(d.at[1] - d.half[1] - SOFT - 2), int(d.at[1] + d.half[1] + SOFT + 3)):
		for x in range(int(d.at[0] - d.half[0] - SOFT - 2), int(d.at[0] + d.half[0] + SOFT + 3)):
			var i := (z - w.z0) * (w.wide + 1) + x - w.x0
			if x < w.x0 or z < w.z0 or x > w.x0 + w.wide or i < 0 or i >= w.heights.size():
				continue
			var off := maxf(absf(x - d.at[0]) - d.half[0] - 1.0, absf(z - d.at[1]) - d.half[1] - 1.0)
			var y := lerpf(base, w.heights[i], smoothstep(0.0, SOFT, off))
			for p in d.pools:
				if absf(x - d.at[0] - p[0]) <= p[2] - 0.6 and absf(z - d.at[1] - p[1]) <= p[3] - 0.6:
					y = base - DEEP
			w.heights[i] = y


func no_trees(x: float, z: float) -> bool:
	return _in(x, z, 6.0)


func keeps_clear(x: float, z: float) -> bool:
	return _in(x, z, 3.0)


func no_grass(x: float, z: float) -> bool:
	return _in(x, z, 0.5)


func begin() -> void:
	top_level = true
	global_position = Vector3(d.at[0], base, d.at[1])
	_rng.seed = 91
	var slab := BoxMesh.new()
	slab.size = Vector3(1.94, 0.3, 1.94)
	var at: Array[Transform3D] = []
	for i in range(-int(d.half[0] / 2.0), int(d.half[0] / 2.0) + 1):
		for j in range(-int(d.half[1] / 2.0), int(d.half[1] / 2.0) + 1):
			var p := Vector3(i * 2.0, 0, j * 2.0)
			if d.pools.any(func(q): return absf(p.x - q[0]) < q[2] + 0.75 and absf(p.z - q[1]) < q[3] + 0.75) or _rng.randf() < 0.07:
				continue
			at.append(Transform3D(Basis.from_euler(Vector3(_rng.randf_range(-0.008, 0.008), _rng.randf_range(-0.02, 0.02), _rng.randf_range(-0.008, 0.008))), p + Vector3(0, -0.12 + _rng.randf_range(-0.015, 0.01), 0)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = slab
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
	var floor_ := MultiMeshInstance3D.new()
	floor_.multimesh = mm
	floor_.material_override = stone(true)
	add_child(floor_)
	for p in d.pools: # a kerb round each, and still water in it
		var c := Vector3(p[0], 0, p[1])
		for s in [-1, 1]:
			for q in [[Vector3(p[2] * 2.0 + 0.5, 0.34, 0.5), Vector3(0, -0.1, s * p[3])], [Vector3(0.5, 0.34, p[3] * 2.0 - 0.5), Vector3(s * p[2], -0.1, 0)]]:
				var k := MeshInstance3D.new()
				var b := BoxMesh.new()
				b.size = q[0]
				k.mesh = b
				k.material_override = stone(false)
				k.position = c + q[1]
				add_child(k)
		var w := _water(p[2] * 2.0 - 0.4, p[3] * 2.0 - 0.4)
		w.position = c + Vector3(0, -0.1, 0)
	_sheet = _water(d.half[0] * 2.0, d.half[1] * 2.0)
	_sheet.position.y = -0.2
	_sheet.visible = false
	_fall = SliceWater.fall(Vector3(d.spring[0], 2.3, d.spring[1]), Vector3.LEFT, 2.2, 2.6)
	add_child(_fall)
	_fall.visible = false


## Plain worn slabs: the carved sheet of the walls would print its patterns on them.
static func stone(slab: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(SliceOrnate.DIR + "sandstone_cracks/sandstone_cracks_diff_1k.jpg")
	m.normal_enabled = true
	m.normal_texture = load(SliceOrnate.DIR + "sandstone_cracks/sandstone_cracks_nor_gl_1k.jpg")
	m.albedo_color = Color(0.46, 0.55, 0.66) if slab else Color(0.33, 0.38, 0.44)
	m.roughness = 0.9
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * 0.31
	return m


func _water(x: float, z: float) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var m := PlaneMesh.new()
	m.size = Vector2(x, z)
	n.mesh = m
	n.material_override = SliceWater.mat("pool.gdshader", "spring")
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n


## Would a fire go out here?
func wet(p: Vector3) -> bool:
	if not _in(p.x, p.z, 0.0):
		return false
	return level_ > 0.5 or d.pools.any(func(q): return absf(p.x - d.at[0] - q[0]) < q[2] + 0.1 and absf(p.z - d.at[1] - q[1]) < q[3] + 0.1)


func steam(at: Vector3) -> void:
	lv.audio.play_at("slam", at, -9.0, 1.9)
	SliceFx.splash(lv, at + Vector3(0, 0.1, 0), 1.2)
	SliceBits.of(lv).throw("puff", 22, at + Vector3(0, 0.3, 0), {"spread": 60.0, "speed": [0.8, 2.6], "round": 0.7, "fall": -0.7, "drag": 1.4, "life": [0.8, 1.8], "size": [0.5, 1.1], "colours": [Color(0.8, 0.84, 0.86), Color(0.62, 0.67, 0.7)]})


func flood(yes: bool, secs: float) -> void:
	if yes and _to < 1.0 and secs > 0.5:
		var at := global_position + Vector3(d.spring[0], 1.6, d.spring[1])
		SliceBits.of(lv).throw("shard", 60, at, {"spread": 60.0, "speed": [3.0, 9.0], "round": 1.0, "high": 1.2, "fall": 14.0, "life": [0.7, 1.4], "size": [0.12, 0.42], "spin": 2.0, "colours": [Color(0.42, 0.4, 0.37), Color(0.28, 0.26, 0.25)]})
		SliceFx.splash(lv, at - Vector3(2.0, 1.4, 0), 3.0)
		lv.audio.play_at("slam", at, 2.0, 0.7)
		lv.kick(0.5)
	_to = 1.0 if yes else 0.0
	_rate = 1.0 / maxf(secs, 0.05)


func tick(dt: float) -> void:
	if level_ == _to:
		return
	level_ = move_toward(level_, _to, dt * _rate)
	_sheet.visible = level_ > 0.0
	_fall.visible = _to > 0.5
	_sheet.position.y = lerpf(-0.2, 0.16, level_)


func again() -> void:
	if lv.stage != "boss":
		flood(false, 0.05)
