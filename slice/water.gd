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
## rock: the stone of the cliff (SliceBoulders.material). With it the fall brings its own mouth: a bed worn into the rock
## `back` metres long, banks, rocks that part the water, a round edge. open: a brook joins it from behind, else it rises in a pool.
static func fall(lip: Vector3, way: Vector3, high: float, wide: float, rock: Material = null, back := 5.0, open := false) -> Fall:
	return Fall.new(lip, way, high, wide, rock, back, open)


class Fall:
	extends Node3D
	var run := 1.0: set = _set_run
	var _mats: Array[ShaderMaterial] = []
	var _spray: Array[GPUParticles3D] = []
	var _foot: MeshInstance3D
	var mouth: MeshInstance3D # the rock it comes out of; stays when the water stops

	var _back := 0.8 # metres it runs over the rock before it drops
	var _stones: Array[Vector4] = [] # what parts it: x, z, half as wide, height over the bed
	var _no := FastNoiseLite.new()

	func _init(lip: Vector3, way: Vector3, high: float, wide: float, rock: Material, back: float, open: bool) -> void:
		position = lip
		rotation.y = atan2(way.x, way.z) # from here on it falls towards its own +z
		_no.seed = int(absf(lip.x * 7.0 + lip.z * 13.0)) + 3
		_no.frequency = 0.5
		if rock:
			_back = back
			var big := clampf(wide * 0.13, 0.22, 0.55)
			_stones.append(Vector4(wide * 0.17, -0.25, big, 0.75))
			if wide > 2.0:
				_stones.append(Vector4(-wide * 0.27, -0.05, big * 0.62, 0.55))
				_stones.append(Vector4(-wide * 0.10, -back * 0.42, big * 0.8, 0.62))
				_stones.append(Vector4(wide * 0.36, -back * 0.62, big * 0.7, 0.66))
			_mouth(wide, high, rock, open)
		var reach := 0.85 * sqrt(high / 4.9)
		# the body and what tears loose in front of it
		for q: Array in [[wide, 1.0, 0.0, 0.0], [wide * 0.94, 1.45, 1.0, 0.37]]:
			var m := SliceWater.mat("fall.gdshader", "spring")
			var n := SliceWater._show(self, _sheet(q[0], high, reach * q[1], q[2], m), m)
			n.custom_aabb = AABB(Vector3(-wide, -high - 1.0, -_back - 2.0), Vector3(wide * 2.0, high + 2.0, _back + 5.0))
			m.set_shader_parameter("seed", q[3])
			m.set_shader_parameter("shred", q[2])
			m.set_shader_parameter("tears", clampf(high * 0.55, 1.6, 4.5) * (0.5 if wide < 1.0 else 1.0))
			var parts := PackedVector4Array()
			for i in 2:
				var on := i < _stones.size()
				parts.append(Vector4(_stones[i].x, _stones[i].z * 1.05, high * (0.62 if i == 0 else 0.34), 0) if on else Vector4(0, 0, 1, 0))
			m.set_shader_parameter("parts", parts)
			m.render_priority = int(q[2]) + 1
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
		wet.albedo_mix = 0.5
		wet.upper_fade = 0.02
		wet.lower_fade = 0.02
		wet.distance_fade_enabled = true
		wet.distance_fade_begin = 60.0
		add_child(wet)

	## How far the worn edge stands out or in at x.
	func _edge(x: float) -> float:
		return 0.55 * _no.get_noise_1d(x * 1.3) + 0.22 * _no.get_noise_1d(x * 4.0 + 50.0) if _back > 1.0 else 0.0

	## Half the width of the water z metres before the edge: broad behind, drawn together at the edge.
	func _half(wide: float, z: float) -> float:
		var k := smoothstep(0.4, _back, -z)
		return wide * 0.5 * (1.0 + 0.30 * k) + 0.30 * k * _no.get_noise_2d(z * 1.6, 9.0) * wide

	## The surface of the water z metres before the edge: nearly level, then it bends down faster and faster.
	func _level(z: float) -> float:
		return 0.16 * smoothstep(0.0, 1.6, -z) + 0.05 * maxf(-z - 1.6, 0.0) if _back > 1.0 else 0.0

	## The rock it has worn for itself: bed, banks, rocks in the way, and the round edge down to 3 m below.
	func _mouth(wide: float, high: float, rock: Material, open: bool) -> void:
		const GRAIN := 0.14
		const ROUND := 0.55
		var line: Array[Vector4] = [] # z, y of the bed's own line; which way is out: z, y
		var from := -_back - (0.0 if open else 2.6)
		var rows := int((-ROUND - from) / GRAIN)
		for i in rows:
			line.append(Vector4(lerpf(from, -ROUND, float(i) / rows), 0, 0, 1))
		for i in 7:
			var a := PI * 0.5 * i / 6.0
			line.append(Vector4(-ROUND + ROUND * sin(a), -ROUND + ROUND * cos(a), sin(a), cos(a)))
		var deep := minf(3.0, high * 0.5)
		for i in range(1, int(deep / GRAIN) + 1):
			line.append(Vector4(0.0, -ROUND - i * GRAIN, 1, 0))
		var half := wide * 0.65 + 3.2
		var cols := int(half * 2.0 / GRAIN)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_smooth_group(0)
		for q in line:
			var down := clampf((-ROUND - q.y) / deep, 0.0, 1.0)
			for j in cols + 1:
				var x := lerpf(-half, half, float(j) / cols)
				var off := absf(x) - _half(wide, q.x) # metres outside the water
				if not open and q.x < -_back + 1.6: # behind it closes round
					off = maxf(off, Vector2(x / maxf(_half(wide, q.x), 0.1), (q.x + _back - 1.6) / 1.6).length() * 1.6 - 1.6)
				off += 0.35 * _no.get_noise_3d(x * 1.5, q.y * 1.5, q.x * 1.5) + 0.12 * _no.get_noise_3d(x * 5.0, q.y * 5.0, q.x * 5.0)
				var bank := 0.55 + 0.45 * _no.get_noise_3d(x * 1.1 + 20.0, q.y, q.x * 1.1)
				var h := lerpf(-0.42, -0.10, smoothstep(-0.8, 0.0, off)) # the bed
				h = lerpf(h, bank, smoothstep(-0.05, 0.45, off))
				h = lerpf(h, -1.1, smoothstep(0.7, 2.1, off)) # and into the land again
				h = lerpf(h, minf(h, 0.22), smoothstep(-0.9, 0.3, q.x) * q.z) # no swellings beside it on the face
				h += 0.16 * _no.get_noise_3d(x * 3.0, q.y * 3.0, q.x * 3.0) + 0.07 * _no.get_noise_3d(x * 8.0, q.y * 8.0, q.x * 8.0)
				h -= 1.0 * smoothstep(0.45, 1.0, down) # its foot sinks into the cliff
				for s in _stones:
					var along := q.x - s.y - (q.y if q.w < 0.99 else 0.0)
					var near := Vector2((x - s.x) / s.z, along / (s.z * (2.0 if along > 0.0 else 1.25))).length()
					near += 0.25 * _no.get_noise_3d(x * 4.0, q.y * 4.0, q.x * 4.0)
					h = maxf(h, -0.42 + (s.w + 0.12) * (1.0 - pow(clampf(near, 0.0, 1.0), 2.6)) if near < 1.0 else h)
				h += _level(q.x) * q.w
				var e := _edge(x) * smoothstep(-1.6, -0.3, q.x)
				st.add_vertex(Vector3(x, q.y + h * q.w, q.x + e + h * q.z))
		for i in line.size() - 1:
			for j in cols:
				var k := i * (cols + 1) + j
				for t in [k, k + 1, k + cols + 1, k + 1, k + cols + 2, k + cols + 1]:
					st.add_index(t)
		st.generate_normals()
		var n := SliceWater._show(self, st.commit(), rock)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		n.create_trimesh_collision()
		mouth = n

	## One hanging sheet: runs over the rock, bends over the lip, leaves the wall, bulges in the middle.
	func _sheet(wide: float, high: float, reach: float, loose: float, m: ShaderMaterial) -> ArrayMesh:
		var line: Array[Vector3] = [] # z, y, dropped
		var steps := maxi(6, int(_back / 0.2))
		for i in steps:
			var z := -_back + _back * i / steps
			line.append(Vector3(z, _level(z) + (0.0 if _back > 1.0 else -0.06 + 0.15 * i / steps), 0.0))
		var n := maxi(12, int(high / 0.28))
		for i in range(0, n + 1):
			var down := high * pow(float(i) / n, 1.25)
			line.append(Vector3(reach * sqrt(down / high) + 0.04 + loose * 0.05, (0.0 if _back > 1.0 else 0.10) - down, down))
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
				var x := c * wide * 0.5 * (1.0 - 0.10 * k)
				if line[i].x < 0.0:
					x = c * (_half(wide, line[i].x) + 0.25 * smoothstep(0.0, 0.6, -line[i].x) * smoothstep(0.8, 1.1, _back))
				v.append(Vector3(x, line[i].y, line[i].x + bulge * k + _edge(x) * smoothstep(-1.6, -0.3, line[i].x)) + out * (bulge * (1.0 - k)))
				no.append((out + Vector3(c * 0.8 * k, 0, 0)).normalized())
				uv.append(Vector2(u, along))
				uv2.append(Vector2(wide, line[i].z))
				if i > 0 and j > 0:
					var e := v.size() - 1
					idx.append_array([e, e - 1, e - cols - 2, e, e - cols - 2, e - cols - 1])
		m.set_shader_parameter("long", along)
		m.set_shader_parameter("lip", _back)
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
		for n in get_children():
			n.visible = run > 0.01 or n == mouth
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
