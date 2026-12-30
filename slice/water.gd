class_name SliceWater
extends RefCounted
## The looks of all water: one set of pictures and colours for rivers, sea, ponds, bowls, streams and falls.
## SliceWater.mat() dresses a sheet; stream() makes the mesh of running water; Fall and Bowl are whole things to place.
## The shaders are river, sea, pool and stream.gdshader, all built on water.gdshaderinc.

const DIR := "res://slice/assets/env/water/"
## drinks: what a metre swallows of red, green, blue; body: its own colour when deep; milky: how soon the bottom is lost.
const KINDS := {
	"river": {"drinks": Vector3(0.70, 0.36, 0.46), "body": Vector3(0.008, 0.034, 0.026), "milky": 0.22},
	"flood": {"drinks": Vector3(3.0, 4.0, 6.0), "body": Vector3(0.135, 0.075, 0.034), "milky": 3.0},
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
	var _long := 1.0
	var _shut := 0.0 ## after it is turned off the last of it falls

	func _init(lip: Vector3, way: Vector3, high: float, wide: float) -> void:
		position = lip
		way = Vector3(way.x, 0, way.z).normalized()
		for q in 2: # the body of it, and a thinner curtain in front
			var pts := PackedVector3Array()
			for i in 5: # it comes over the rock
				pts.append(way * (-1.3 + i * 0.3) + Vector3(0, 0.10 + 0.02 * (4 - i), 0))
			var leaves := 1.0 + 0.55 * q
			var n := maxi(10, int(high / 0.45))
			for i in range(1, n + 1):
				var down := high * i / n
				pts.append(way * (-0.1 + leaves * 0.45 * sqrt(down / 4.9) * 1.55) + Vector3(0, 0.10 - down, 0))
			var m := SliceWater.mat("stream.gdshader", "spring")
			var long := SliceWater.length(pts)
			_long = maxf(_long, long)
			m.set_shader_parameter("long", long)
			m.set_shader_parameter("veil", float(q))
			m.render_priority = q
			SliceWater._show(self, SliceWater.stream(pts, wide * (1.0 - 0.18 * q), -0.10, 12), m)
			_mats.append(m)
		var foot := way * (0.45 * sqrt(high / 4.9) * 1.7) - Vector3(0, high - 0.06, 0)
		_spray.append(_cloud(foot, wide, high, false))
		_spray.append(_cloud(foot, wide, high, true))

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
		var a := 0.75 if drops else 0.30
		fade.gradient.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, a), Color(1, 1, 1, 0)])
		pm.color_ramp = fade
		if not drops:
			var grow := CurveTexture.new()
			grow.curve = Curve.new()
			grow.curve.add_point(Vector2(0, 0.35))
			grow.curve.add_point(Vector2(1, 1.0))
			pm.scale_curve = grow
		p.process_material = pm
		p.amount = int((26 if drops else 9) * wide * hard) + 6
		p.lifetime = 0.85 if drops else 2.6
		p.preprocess = p.lifetime
		var quad := QuadMesh.new()
		quad.size = Vector2.ONE * ((0.055 if drops else 1.9) * hard)
		var m := StandardMaterial3D.new()
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.vertex_color_use_as_albedo = true
		m.albedo_color = Color(0.84, 0.90, 0.92)
		m.albedo_texture = SliceWater._puff()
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
		var way := Vector3(_spray[0].position.x, 0, _spray[0].position.z)
		for p in _spray:
			p.rotation.y = atan2(way.x, way.z)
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
