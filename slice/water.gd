class_name SliceWater
extends RefCounted
## The looks of all water: one set of pictures and colours for rivers, sea, ponds, bowls, streams and falls.
## SliceWater.mat() dresses a sheet; stream() makes the mesh of running water; Fall and Bowl are whole things to place.
## The shaders are river, sea, pool and stream.gdshader, all built on water.gdshaderinc.

const DIR := "res://slice/assets/env/water/"
## drinks: what a metre swallows of red, green, blue; body: its own colour when deep; milky: how soon the bottom is lost.
const KINDS := {
	"river": {"drinks": Vector3(0.70, 0.36, 0.46), "body": Vector3(0.008, 0.034, 0.026), "milky": 0.22},
	"flood": {"drinks": Vector3(3.0, 4.0, 6.0), "body": Vector3(0.088, 0.054, 0.026), "milky": 3.0},
	"sea": {"drinks": Vector3(0.55, 0.115, 0.085), "body": Vector3(0.004, 0.060, 0.085), "milky": 0.12},
	"pond": {"drinks": Vector3(1.10, 0.55, 0.85), "body": Vector3(0.012, 0.042, 0.022), "milky": 0.5},
	"spring": {"drinks": Vector3(0.85, 0.27, 0.24), "body": Vector3(0.004, 0.030, 0.034), "milky": 0.15},
}


static func mat(file: String, kind := "spring") -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://slice/" + file)
	m.set_shader_parameter("water_n", load(DIR + "water_n.png"))
	m.set_shader_parameter("water_f", load(DIR + "water_f.png"))
	for k in KINDS[kind]:
		m.set_shader_parameter(k, KINDS[kind][k])
	return m


## The line a brook takes from one place to another over the land, `over` metres above it: it goes round no hill, but it
## falls before a cliff and not through it. In the space of a node that stands at `from` and is not turned.
static func over_land(lv: SliceLevel, from: Vector3, to: Vector3, over := 0.0) -> PackedVector3Array:
	var flat := Vector3(to.x - from.x, 0, to.z - from.z)
	var n := maxi(4, int(flat.length() / 0.25))
	var high := PackedFloat32Array()
	var step := flat / n
	for i in n + 1:
		var p := from + step * i
		var y := lv.height_at(p.x, p.z)
		for near: float in [-0.9, -0.5, 0.5, 0.9]: # before a cliff the higher ground counts
			var q: Vector3 = p + flat.normalized() * near
			var h := lv.height_at(q.x, q.z)
			if absf(h - y) > 0.5:
				y = maxf(y, h)
		high.append(y)
	var out := PackedVector3Array()
	for i in n + 1:
		var y := (high[maxi(i - 1, 0)] + high[i] * 2.0 + high[mini(i + 1, n)]) * 0.25
		var p := step * i + Vector3(0, y - from.y + over, 0)
		if not out.is_empty(): # as fine where it falls as where it runs
			var last := out[-1]
			var parts := int(last.distance_to(p) / 0.45)
			for k in range(1, parts + 1):
				out.append(last.lerp(p, float(k) / (parts + 1)))
		out.append(p)
	return out


## The bed such a line runs in, dry and wet.
static func bed() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://slice/dry_bed.gdshader")
	for q in [["stones", "ganges_river_pebbles"], ["mud", "mud_cracked_dry_03"]]:
		m.set_shader_parameter(q[0], load("res://slice/assets/env/%s/%s_diff_1k.jpg" % [q[1], q[1]]))
		m.set_shader_parameter(q[0] + "_n", load("res://slice/assets/env/%s/%s_nor_gl_1k.jpg" % [q[1], q[1]]))
	m.set_shader_parameter("water_f", load(DIR + "water_f.png"))
	return m


## Running water along a line (points in the node's own space), `wide` metres across. sag: how much lower its edges lie. ground: how high the land is at (x, z) there: the edges then end on it.
static func stream(pts: PackedVector3Array, wide: float, sag := 0.06, across := 8, ground := Callable()) -> ArrayMesh:
	var pos := PackedVector3Array()
	var nor := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var col := PackedColorArray()
	var run := 0.0
	var side := Vector3.RIGHT
	for i in pts.size():
		var d := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var flat := Vector3(d.x, 0, d.z)
		if flat.length() > 0.12: # straight down it keeps the side it had
			side = flat.normalized().cross(Vector3.UP)
		var up := side.cross(d).normalized()
		if i > 0:
			run += pts[i].distance_to(pts[i - 1])
		var w := wide * (1.0 + 0.10 * sin(run * 0.9) + 0.06 * sin(run * 2.3 + 1.0))
		var steep := clampf((-d.y - 0.12) / 0.62, 0.0, 1.0)
		for j in across + 1:
			var s := float(j) / across * 2.0 - 1.0
			var p := pts[i] + side * s * w * 0.5 - up * sag * s * s
			if ground.is_valid() and steep < 0.35:
				p.y = lerpf(p.y, ground.call(p.x, p.z) - sag, pow(absf(s), 3.0))
			pos.append(p)
			nor.append((up + side * s * 0.25).normalized())
			uv.append(Vector2(float(j) / across, run))
			uv2.append(Vector2(w, steep))
			col.append(Color(d.x * 0.5 + 0.5, d.y * 0.5 + 0.5, d.z * 0.5 + 0.5))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = nor
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_COLOR] = col
	var order := SliceSea._weave(across + 1, pts.size())
	order.reverse() # its face is up
	arr[Mesh.ARRAY_INDEX] = order
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out


static func length(pts: PackedVector3Array) -> float:
	var run := 0.0
	for i in range(1, pts.size()):
		run += pts[i].distance_to(pts[i - 1])
	return run


static func _show(on: Node3D, mesh: Mesh, m: Material, at := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = m
	n.position = at
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	on.add_child(n)
	return n


## Water that leaves a rock and falls. `lip`: the edge it goes over, `way`: whereto it leaves (level), high: how deep it
## falls, wide: 1 to 6 m. `run` 0 to 1 says how far it has come; it can start and stop. Spray rises where it lands.
static func fall(lip: Vector3, way: Vector3, high: float, wide: float) -> Fall:
	return Fall.new(lip, way, high, wide)


class Fall:
	extends Node3D
	var run := 1.0: set = _set_run
	var _mats: Array[ShaderMaterial] = []
	var _spray: Array[GPUParticles3D] = []
	var _foot: MeshInstance3D

	func _init(lip: Vector3, way: Vector3, high: float, wide: float) -> void:
		position = lip
		rotation.y = atan2(way.x, way.z) # from here on it falls towards its own +z
		var reach := 0.85 * sqrt(high / 4.9)
		# the body, what tears loose in front of it, and two thin threads that find their own way down the rock
		for q: Array in [[0.0, wide, 1.0, 0.0, 0.0], [0.0, wide * 0.94, 1.45, 1.0, 0.37], [wide * 0.60, wide * 0.16, 0.45, 0.0, 0.61], [-wide * 0.66, wide * 0.09, 0.35, 0.0, 0.83]]:
			var m := SliceWater.mat("fall.gdshader", "spring")
			var n := SliceWater._show(self, _sheet(q[1], high, reach * q[2], q[3], m), m, Vector3(q[0], 0, 0))
			n.custom_aabb = AABB(Vector3(-wide, -high - 1.0, -2.0), Vector3(wide * 2.0, high + 2.0, 5.0))
			m.set_shader_parameter("seed", q[4])
			m.set_shader_parameter("shred", q[3])
			m.set_shader_parameter("tears", clampf(high * 0.55, 1.6, 4.5) * (0.5 if q[1] < wide * 0.5 else 1.0))
			m.render_priority = int(q[3]) + 1
			_mats.append(m)
		var foot := Vector3(0, 0.06 - high, reach * 0.95)
		var flat := PlaneMesh.new()
		flat.size = Vector2(wide + 5.0, 5.0 + high * 0.12)
		flat.subdivide_width = 24
		flat.subdivide_depth = 18
		var b := SliceWater.mat("boil.gdshader", "spring")
		b.set_shader_parameter("half", Vector2(wide * 0.42, 1.0 + high * 0.05))
		_foot = SliceWater._show(self, flat, b, foot)
		_mats.append(b)
		_spray.append(_cloud(foot, wide, high, false))
		_spray.append(_cloud(foot, wide, high, true))
		var wet := Decal.new() # the rock beside it is dark and shines
		wet.texture_albedo = load("res://slice/assets/env/water/wet.png")
		wet.texture_orm = load("res://slice/assets/env/water/wet_orm.png")
		wet.size = Vector3(wide * 1.25 + 2.4, 5.0, high * 1.06)
		wet.position = Vector3(0, -high * 0.5, -0.6)
		wet.rotation.x = PI / 2
		wet.albedo_mix = 0.72
		wet.upper_fade = 0.02
		wet.lower_fade = 0.02
		wet.distance_fade_enabled = true
		wet.distance_fade_begin = 60.0
		add_child(wet)

	## One hanging sheet: runs over the rock, bends over the lip, leaves the wall, bulges in the middle.
	func _sheet(wide: float, high: float, reach: float, loose: float, m: ShaderMaterial) -> ArrayMesh:
		const LIP := 0.8
		var line: Array[Vector3] = [] # z, y, dropped
		for i in 6:
			line.append(Vector3(-LIP + LIP * i / 6.0, -0.06 + 0.15 * i / 5.0, 0.0))
		var n := maxi(12, int(high / 0.28))
		for i in range(0, n + 1):
			var down := high * pow(float(i) / n, 1.25)
			line.append(Vector3(reach * sqrt(down / high) + 0.04 + loose * 0.05, 0.10 - down, down))
		var cols := maxi(5, int(wide / 0.16))
		var v := PackedVector3Array()
		var no := PackedVector3Array()
		var uv := PackedVector2Array()
		var uv2 := PackedVector2Array()
		var idx := PackedInt32Array()
		var along := 0.0
		for i in line.size():
			if i > 0:
				along += Vector2(line[i].x, line[i].y).distance_to(Vector2(line[i - 1].x, line[i - 1].y))
			var a := line[maxi(0, i - 1)]
			var b := line[mini(line.size() - 1, i + 1)]
			var out := Vector3(0, b.x - a.x, a.y - b.y).normalized()
			var k := smoothstep(0.0, 1.0, line[i].z / minf(high, 3.0))
			for j in cols + 1:
				var u := float(j) / cols
				var c := u * 2.0 - 1.0
				var bulge := (1.0 - c * c) * minf(wide * 0.16, 0.45) * k - 0.10 * (1.0 - k) * c * c
				v.append(Vector3(c * wide * 0.5 * (1.0 - 0.10 * k), line[i].y, line[i].x + bulge * k) + out * (bulge * (1.0 - k)))
				no.append((out + Vector3(c * 0.8 * k, 0, 0)).normalized())
				uv.append(Vector2(u, along))
				uv2.append(Vector2(wide, line[i].z))
				if i > 0 and j > 0:
					var e := v.size() - 1
					idx.append_array([e, e - 1, e - cols - 2, e, e - cols - 2, e - cols - 1])
		m.set_shader_parameter("long", along)
		m.set_shader_parameter("lip", LIP)
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = no
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_TEX_UV2] = uv2
		arr[Mesh.ARRAY_INDEX] = idx
		var out_ := ArrayMesh.new()
		out_.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		return out_

	## Mist that drifts, or drops that leap.
	func _cloud(at: Vector3, wide: float, high: float, drops: bool) -> GPUParticles3D:
		var p := GPUParticles3D.new()
		var pm := ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = Vector3(wide * 0.5, 0.05, 0.35)
		pm.direction = Vector3(0, 1, 0)
		pm.spread = 55.0 if drops else 35.0
		var hard := clampf(sqrt(high) * 0.45, 0.7, 1.7)
		pm.initial_velocity_min = (1.6 if drops else 0.3) * hard
		pm.initial_velocity_max = (3.8 if drops else 1.1) * hard
		pm.gravity = Vector3(0, -9.0 if drops else -0.15, 0)
		pm.scale_min = 0.6
		pm.scale_max = 1.3
		var fade := GradientTexture1D.new()
		fade.gradient = Gradient.new()
		fade.gradient.offsets = PackedFloat32Array([0.0, 0.18, 1.0])
		var a := 0.6 if drops else 0.17
		fade.gradient.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, a), Color(1, 1, 1, 0)])
		pm.color_ramp = fade
		if not drops:
			pm.angle_min = -180.0
			pm.angle_max = 180.0
			var grow := CurveTexture.new()
			grow.curve = Curve.new()
			grow.curve.add_point(Vector2(0, 0.35))
			grow.curve.add_point(Vector2(1, 1.0))
			pm.scale_curve = grow
		p.process_material = pm
		p.amount = int((44 if drops else 8) * wide * hard) + 6
		p.lifetime = 0.85 if drops else 2.6
		p.preprocess = p.lifetime
		var quad := QuadMesh.new()
		quad.size = Vector2.ONE * ((0.034 if drops else 2.1) * hard)
		var m := StandardMaterial3D.new()
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.vertex_color_use_as_albedo = true
		m.albedo_color = Color(0.84, 0.90, 0.92)
		m.albedo_texture = SliceWater._puff() if drops else load("res://slice/assets/env/water/puff.png")
		m.roughness = 1.0
		m.disable_receive_shadows = true
		if not drops:
			m.proximity_fade_enabled = true
			m.proximity_fade_distance = 0.8
		quad.material = m
		p.draw_pass_1 = quad
		p.position = at
		p.visibility_range_end = 60.0
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.visibility_aabb = AABB(Vector3(-wide - 3, -2, -5), Vector3(wide * 2 + 6, 8, 10))
		p.rotation.y = 0.0
		add_child(p)
		return p

	func _ready() -> void:
		_set_run(run)

	func _set_run(v: float) -> void:
		run = clampf(v, 0.0, 1.0)
		visible = run > 0.01
		for m in _mats:
			m.set_shader_parameter("full", run)
		for p in _spray:
			p.emitting = run > 0.93


static var _round: GradientTexture2D


static func _puff() -> GradientTexture2D:
	if not _round:
		_round = GradientTexture2D.new()
		_round.gradient = Gradient.new()
		_round.gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		_round.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.45), Color(1, 1, 1, 0)])
		_round.fill = GradientTexture2D.FILL_RADIAL
		_round.fill_from = Vector2(0.5, 0.5)
		_round.fill_to = Vector2(0.5, 0.0)
		_round.width = 64
		_round.height = 64
	return _round


## Still water that fills a hollow of the land itself, however it is shaped: a level sheet, as wide as the hollow at
## most. The ground cuts its shore. Move it up and down to fill and empty it.
static func pool(wide: float) -> MeshInstance3D:
	var disc := PlaneMesh.new()
	disc.size = Vector2.ONE * wide
	var n := MeshInstance3D.new()
	n.mesh = disc
	n.material_override = mat("pool.gdshader", "spring")
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


## A bowl worn into a ledge by a thousand years of water: no rim of blocks. It rises about 0.7 m out of the ground on
## its low side and is about 0.6 m deep. level 0 to 1. rock: the material of its stone (the land's own granite).
static func bowl(wide: float, rock: Material, seed_ := 1) -> Bowl:
	return Bowl.new(wide, rock, seed_)


class Bowl:
	extends Node3D
	const RIM := 0.70
	var level := 0.0: set = _set_level
	var water: MeshInstance3D
	var mat: ShaderMaterial

	func _init(wide: float, rock: Material, seed_: int) -> void:
		var no := FastNoiseLite.new()
		no.seed = seed_
		no.frequency = 0.55
		var r := wide * 0.5
		# out from the middle: how far (in radii), how high
		var cut := [[0.0, 0.10], [0.35, 0.12], [0.62, 0.22], [0.80, 0.42], [0.90, 0.60], [0.97, 0.69], [1.06, 0.70], [1.18, 0.62], [1.34, 0.42], [1.55, 0.18], [1.85, -0.12], [2.2, -0.5]]
		var around := 44
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_smooth_group(0)
		for i in cut.size():
			for j in around + 1:
				var a := TAU * (j % around) / around
				var d := Vector3(cos(a), 0, sin(a))
				var out_: float = cut[i][0] * r * (1.0 + 0.17 * no.get_noise_2d(d.x * 1.7 * r, d.z * 1.7 * r) * 2.0 + (0.10 * no.get_noise_2d(d.x * 5.0 * r, d.z * 5.0 * r)))
				var p := d * out_
				var up: float = cut[i][1] + 0.10 * no.get_noise_3d(p.x * 2.4, 7.0, p.z * 2.4) * smoothstep(0.2, 0.7, cut[i][0])
				if i in [5, 6]:
					up = maxf(up, 0.665) # nowhere lower than the water may stand
				st.add_vertex(Vector3(p.x, up, p.z))
		for i in cut.size() - 1:
			for j in around:
				var k := i * (around + 1) + j
				for q in [k, k + around + 1, k + 1, k + 1, k + around + 1, k + around + 2]:
					st.add_index(q)
		st.generate_normals()
		var stone := MeshInstance3D.new()
		stone.mesh = st.commit()
		stone.material_override = rock
		add_child(stone)
		mat = SliceWater.mat("pool.gdshader", "spring")
		var disc := CylinderMesh.new()
		disc.top_radius = r * 1.10
		disc.bottom_radius = r * 1.10
		disc.height = 0.002
		disc.radial_segments = 32
		disc.rings = 0
		disc.cap_bottom = false
		water = SliceWater._show(self, disc, mat)
		_set_level(0.0)

	func _set_level(v: float) -> void:
		level = clampf(v, 0.0, 1.0)
		water.visible = level > 0.02
		water.position.y = lerpf(0.14, 0.645, level)
