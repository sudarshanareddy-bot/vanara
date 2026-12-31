extends SliceExtra
## The old dam below the fort (The Drowned Fort, scene "The dam"): courses of stone from bank to bank with one block missing,
## a frame of two leaning trunks over the gap, and one rope that runs over its wheel: the block hangs from it, somebody pulls
## at each end. While the scene plays, the rope follows the hands of "angada" and "sugriva" and the block "stone".
##   "at": [x, z] the middle of the gap, "from", "to": x of both ends, "crown": height of the top, "bed": height of the ground under it

const GAP := 1.55 ## half the gap
const THICK := 1.15

var _wheel_at: Vector3
var _ropes: Array = []
var _sheet: MeshInstance3D
var _night: SpotLight3D ## the moon behind thin cloud: so that stone, rope and both men are seen; only in the scene
var _river: Array = [] ## the water that stands above the dam and what runs on below it; only once the river is free


func first() -> Dictionary:
	return {"from": 0.0, "to": 20.0, "crown": 1.6, "bed": -2.7}


func keeps_clear(x: float, z: float) -> bool:
	return x > float(d.from) - 4.0 and x < float(d.to) + 4.0 and absf(z - d.at[1]) < 14.0


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 15
	var x0: float = d.from
	var x1: float = d.to
	var c: float = d.crown
	var z: float = d.at[1]
	var y: float = c
	var row := 0
	while y > float(d.bed) - 0.6: # course under course, each a little wider than the one above
		var high := 1.6 if row == 0 else 0.78
		var thick := THICK + row * 0.10
		var x := x0 - (0.0 if row % 2 else 0.7)
		while x < x1:
			var long := rng.randf_range(1.5, 2.3)
			var a := x
			var b := minf(x + long, x1)
			x += long
			if row == 0:
				if a > d.at[0] - GAP - 1.0 and a < d.at[0] + GAP: # the block that is missing
					a = maxf(a, d.at[0] + GAP)
				elif b > d.at[0] - GAP and a < d.at[0]:
					b = d.at[0] - GAP
				if b - a < 0.15:
					continue
			SliceBronze.block(st, Vector3((a + b) * 0.5, y - high * 0.5, z + rng.randf_range(-0.04, 0.04)), Vector3((b - a) * 0.5 - 0.012, high * 0.5 - 0.012, thick), 0.0, rng.randf_range(0.6, 0.95), 0.05)
		y -= high
		row += 1
	# the frame
	_wheel_at = Vector3(d.at[0], c + 4.1, z)
	for s in [-1.0, 1.0]:
		SliceBronze.block(st, Vector3(d.at[0] - GAP - 0.55, c + 0.12, z + s * 0.75), Vector3(0.3, 0.2, 0.3), 0.0, 0.8, 0.05)
		SliceBronze.block(st, Vector3(d.at[0] + GAP + 0.55, c + 0.12, z + s * 0.75), Vector3(0.3, 0.2, 0.3), 0.0, 0.8, 0.05)
	_mesh(st.commit(), SliceBronze.stone(lv))
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.17, 0.11, 0.07)
	wood.roughness = 0.7
	for s in [-1.0, 1.0]:
		for q in [-1.0, 1.0]:
			_rod(Vector3(d.at[0] + q * (GAP + 0.55), c + 0.2, z + s * 0.75), _wheel_at + Vector3(-q * 0.10, 0.35, s * 0.32), 0.12, wood)
	_rod(_wheel_at + Vector3(0, 0, -0.62), _wheel_at + Vector3(0, 0, 0.62), 0.07, wood)
	var disc := CylinderMesh.new()
	disc.top_radius = 0.34
	disc.bottom_radius = 0.34
	disc.height = 0.16
	_mesh(disc, SliceBronze.bronze(0.2), _wheel_at).rotation.x = PI / 2
	for q in [[(x0 + d.at[0] - GAP) * 0.5, (d.at[0] - GAP - x0) * 0.5], [(x1 + d.at[0] + GAP) * 0.5, (x1 - d.at[0] - GAP) * 0.5]]:
		lv.world.add_box(Vector2(q[0], z), Vector2(q[1], THICK), 0.0, float(d.bed) - 1.0, c)
	lv.world.add_box(Vector2(d.at[0], z), Vector2(GAP, THICK), 0.0, float(d.bed) - 1.0, c - 1.6)
	var hemp := StandardMaterial3D.new()
	hemp.albedo_color = Color(0.42, 0.33, 0.21)
	hemp.roughness = 0.95
	for i in 3:
		var n := _rod(Vector3.ZERO, Vector3.UP, 0.035, hemp)
		n.visible = false
		_ropes.append(n)
	_water_through(z, c)
	_lamps(wood)


## What runs through the gap, over the course below it and down the outer side.
func _water_through(z: float, c: float) -> void:
	var mat := SliceDownpour.mat((load("res://slice/extras/fort_water.gd") as GDScript).get_script_constant_map().WATER)
	mat.set_shader_parameter("noise", SliceArena._smoke())
	mat.set_shader_parameter("front", 99.0)
	mat.set_shader_parameter("speed", 5.0)
	var vs := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	var line := [[1.6, -1.10], [0.4, -1.12], [-1.0, -1.16], [-1.4, -1.36], [-1.62, -2.0], [-1.72, -3.0], [-1.78, -4.4]]
	for i in line.size():
		for s in [-1.0, 1.0]:
			vs.append(Vector3(d.at[0] + s * (GAP - 0.05 + i * 0.03), c + line[i][1], z + line[i][0]))
			uv.append(Vector2(s * 0.5 + 0.5, i * 0.9))
		if i > 0:
			var v := i * 2
			ix.append_array([v - 2, v - 1, v, v - 1, v + 1, v])
	_sheet = _mesh(SliceAim._mesh(vs, uv, ix), mat)
	for r in [[z + 0.6, z + 150.0, c - 1.12], [z - 24.0, z - 0.6, c - 3.75]]:
		var q := PlaneMesh.new()
		q.size = Vector2(36.0, r[1] - r[0])
		var m := SliceWater.mat("river.gdshader", "flood")
		m.set_shader_parameter("silt", 1.0)
		_river.append(_mesh(q, m, Vector3(37.0, r[2], (r[0] + r[1]) * 0.5)))
		_river[-1].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_river[-1].visible = false


func _mesh(m: Mesh, mat: Material, at := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat
	n.position = at
	n.set_meta("dressed", true)
	add_child(n)
	return n


func _rod(a: Vector3, b: Vector3, r: float, mat: Material) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = r
	m.bottom_radius = r
	m.height = 1.0
	m.radial_segments = 8
	var n := _mesh(m, mat)
	_span(n, a, b)
	return n


static func _span(n: Node3D, a: Vector3, b: Vector3) -> void:
	var way := b - a
	if way.length() < 0.01:
		return
	var turn := Basis(Quaternion(Vector3.UP, way.normalized())) if way.normalized().dot(Vector3.UP) > -0.999 else Basis(Vector3.RIGHT, PI)
	n.transform = Transform3D(turn * Basis.from_scale(Vector3(1, way.length(), 1)), (a + b) * 0.5)


## Two covered lamps on posts at the far edge, one for each who pulls, and the moon from the side the pictures look from.
func _lamps(wood: Material) -> void:
	var z: float = d.at[1]
	var c: float = d.crown
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.72, 0.36)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.58, 0.22)
	glow.emission_energy_multiplier = 3.0
	for q in [-1.0, 1.0]:
		var foot := Vector3(d.at[0] + q * (GAP + 1.35), c - 0.1, z + 0.92)
		var top := foot + Vector3(0, 2.55, 0)
		var hook := top + Vector3(q * 0.42, 0.02, -0.12)
		_rod(foot, top + Vector3(0, 0.12, 0), 0.055, wood)
		_rod(top, hook, 0.035, wood)
		_rod(hook, hook - Vector3(0, 0.22, 0), 0.012, wood)
		var roof := CylinderMesh.new() # the rain runs off it
		roof.top_radius = 0.02
		roof.bottom_radius = 0.19
		roof.height = 0.13
		_mesh(roof, SliceBronze.bronze(0.2), hook - Vector3(0, 0.27, 0))
		var light := CylinderMesh.new()
		light.top_radius = 0.075
		light.bottom_radius = 0.06
		light.height = 0.17
		_mesh(light, glow, hook - Vector3(0, 0.42, 0))
		var dish := CylinderMesh.new()
		dish.top_radius = 0.11
		dish.bottom_radius = 0.05
		dish.height = 0.05
		_mesh(dish, SliceBronze.bronze(0.2), hook - Vector3(0, 0.53, 0))
		var l := FlickerLight.new()
		l.light_color = Color(1.0, 0.64, 0.32)
		l.base_energy = 2.4
		l.omni_range = 8.5
		add_child(l)
		l.global_position = hook - Vector3(0, 0.45, 0.1)
	_night = SpotLight3D.new()
	_night.light_color = Color(0.62, 0.74, 1.0)
	_night.light_energy = 7.0
	_night.spot_range = 34.0
	_night.spot_angle = 38.0
	_night.spot_attenuation = 0.6
	_night.visible = false
	add_child(_night)
	_night.look_at_from_position(Vector3(d.at[0] - 5.0, c + 11.0, z - 13.0), Vector3(d.at[0], c, z))


func _process(_dt: float) -> void:
	var s: SliceScene = lv.played if lv and is_instance_valid(lv.played) and lv.played is SliceScene else null
	var here := s != null and s.figs.has("stone") and is_instance_valid(s.figs.stone)
	if _night:
		_night.visible = here
	if not here:
		for r in _ropes:
			r.visible = false
		return
	for r in _river:
		r.visible = true
	var stone: Node3D = s.figs.stone
	var hung := stone.global_position.y + 0.8 > float(d.crown) + 0.05
	_ropes[0].visible = stone.visible
	_span(_ropes[0], stone.global_position + Vector3(0, 0.85, 0), _wheel_at + Vector3(0, -0.3, 0))
	_sheet.visible = hung
	var i := 1
	for who in ["angada", "sugriva"]:
		var f: Node3D = s.figs.get(who)
		var hands := _hands(f)
		_ropes[i].visible = f != null and hands != Vector3.INF and str(f.anim.current_animation).get_slice("/", 1 if "/" in str(f.anim.current_animation) else 0).begins_with("Tow")
		if _ropes[i].visible:
			_span(_ropes[i], hands, _wheel_at + Vector3(0.3 * signf(f.global_position.x - _wheel_at.x), 0.12, 0))
		i += 1


func _hands(f: Node3D) -> Vector3:
	if f == null or not "skel" in f or f.skel == null:
		return Vector3.INF
	var k: Skeleton3D = f.skel
	var b := k.find_bone("DEF-hand.R")
	return k.global_transform * k.get_bone_global_pose(b).origin if b >= 0 else Vector3.INF
