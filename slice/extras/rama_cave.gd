extends SliceExtra
## Rama's cave on Prasravana hill: a hill of rock with a wide mouth, dry inside, a fire, two beds of grass, and on a flat
## stone the golden bundle. "at": its middle, "yaw": where the mouth looks (degrees), "r", "wide", "tall".

var _rock: Rock
var _lights: Array = []


func first() -> Dictionary:
	return {"yaw": 220.0, "r": 8.5, "wide": 7.0, "tall": 4.2, "high": 8.0}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < float(d.r) + 3.0


## Dry earth inside: nothing green grows without rain.
func no_grass(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < float(d.r) + 0.6


func roofs() -> Rect2:
	return Rect2(d.at[0], d.at[1], 0, 0).grow(float(d.r) + 1.0)


func covers(x: float, z: float) -> float:
	return lv.height_at(d.at[0], d.at[1]) + float(d.high) if Vector2(x - d.at[0], z - d.at[1]).length() < float(d.r) + 0.8 else -INF


## From the cave's own directions (z: out of the mouth) to the land's.
func here(x: float, z: float) -> Vector3:
	var p := position + Vector3(x, 0, z).rotated(Vector3.UP, deg_to_rad(float(d.yaw)))
	return lv.ground([p.x, p.z])


func begin() -> void:
	_rock = Rock.new()
	add_child(_rock)
	_rock.top_level = true
	_rock.build(lv, {"at": d.at, "r": d.r, "high": d.high, "yaw": d.yaw, "wide": d.wide, "tall": d.tall})
	var yaw := deg_to_rad(float(d.yaw))
	var many := 26 # the rock holds him, the mouth does not
	for i in many:
		var a := TAU * i / many
		if absf(wrapf(a, -PI, PI)) > asin(clampf(float(d.wide) * 0.5 / float(d.r), 0.0, 1.0)) + 0.1:
			var p := here(sin(a) * (float(d.r) - 0.4), cos(a) * (float(d.r) - 0.4))
			lv.world.add_box(Vector2(p.x, p.z), Vector2(1.2, 0.9), yaw + a, p.y - 1.5, p.y + float(d.high) * 0.7)
	_fire(here(0.0, 0.3))
	_bed(here(3.6, -3.4), yaw + 0.5)
	_bed(here(-3.9, -3.0), yaw - 0.6)
	_earth()
	var slab := here(-1.75, -1.7)
	_put(SliceRockwork.slab(Vector3(1.05, 0.5, 0.75), 4, 0.1), SliceBronze.stone(lv), slab + Vector3(0, 0.085, 0), 0.2)
	var gold := SliceStageThings.make("golden_bundle")
	add_child(gold)
	gold.global_position = slab + Vector3(0, 0.375, 0)
	if lv.weather:
		for n in lv.weather.find_children("*", "SliceRain", true, false):
			n.again(lv)


func _put(m: Mesh, mat: Material, at: Vector3, turn := 0.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat
	n.set_meta("dressed", true)
	add_child(n)
	n.global_position = at
	n.global_rotation = Vector3(0, turn, 0)
	return n


func _fire(at: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9: # a ring of stones
		var a := TAU * i / 9.0
		SliceBronze.block(st, Vector3(cos(a) * 0.55, 0.06, sin(a) * 0.55), Vector3(0.15, 0.13, 0.11), -a + 0.3 * sin(i * 2.0), 0.55 + 0.12 * (i % 3), 0.05)
	_put(st.commit(), SliceBronze.stone(lv), at)
	var wood := SurfaceTool.new()
	wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		var a := TAU * i / 5.0 + 0.4
		var foot := Vector3(cos(a) * 0.42, 0.05, sin(a) * 0.42)
		LEAN._tube(wood, [foot, foot * 0.5 + Vector3(0, 0.17, 0), Vector3(0, 0.34, 0) - foot * 0.15], [0.055, 0.05, 0.035], 6, 0.12)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.10, 0.07, 0.05)
	m.roughness = 1.0
	_put(wood.commit(), m, at)
	var f := SliceFx.fire(0.55, false)
	add_child(f)
	f.global_position = at + Vector3(0, 0.16, 0)
	for q in [[Vector3(0, 0.95, 0), 3.4, 9.5], [Vector3(0, 2.4, 0), 1.0, 12.0]]:
		var l := FlickerLight.new()
		l.light_color = Color(1.0, 0.60, 0.28)
		l.base_energy = q[1]
		l.omni_range = q[2]
		l.shadow_enabled = q[1] > 2.0
		add_child(l)
		l.global_position = at + (q[0] as Vector3)


## The floor: trodden earth, over whatever grows on the hill. It ends in an uneven edge where the rain begins.
func _earth() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var at := func(i: int, k: int) -> Vector3:
		var a := TAU * i / 48.0
		var far := float(d.r) + 0.2 + (0.35 * sin(a * 9.0) + 0.2 * sin(a * 23.0 + 1.0)) * (1.0 if cos(a) > 0.5 else 0.0)
		var p := here(sin(a) * far * k / 14.0, cos(a) * far * k / 14.0)
		return p + Vector3.UP * (0.035 if k < 14 else -0.05)
	for k in 14:
		for i in 48:
			for v: Vector3 in [at.call(i, k), at.call(i + 1, k + 1), at.call(i, k + 1), at.call(i, k), at.call(i + 1, k), at.call(i + 1, k + 1)]:
				st.set_color(Color.WHITE)
				st.set_uv(Vector2(v.x, v.z))
				st.add_vertex(v)
	st.generate_normals()
	var m: StandardMaterial3D = SliceRockwork.stuff(Color(0.44, 0.37, 0.29)).duplicate()
	m.uv1_scale = Vector3.ONE * 0.5
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = m
	n.top_level = true
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	n.global_transform = Transform3D.IDENTITY


## Cut grass, pressed down by nights of lying on it.
func _bed(at: Vector3, turn: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(at)
	for i in 420:
		var x := rng.randf_range(-0.46, 0.46)
		var z := rng.randf_range(-0.98, 0.98)
		var edge := maxf(absf(x) / 0.46, absf(z) / 0.98)
		var a := rng.randf_range(-0.5, 0.5) + (PI * 0.5 if rng.randf() < 0.12 else 0.0)
		var long := rng.randf_range(0.18, 0.42)
		var way := Vector3(sin(a), rng.randf_range(-0.05, 0.12), cos(a)) * long
		var side := Vector3(cos(a), 0, -sin(a)) * 0.012
		var p := Vector3(x, lerpf(0.16, 0.03, edge * edge) * rng.randf_range(0.6, 1.1), z)
		var c := Color(0.62, 0.53, 0.27).lerp(Color(0.40, 0.42, 0.18), rng.randf()) * rng.randf_range(0.7, 1.1)
		for v in [p - way - side, p + way, p - way + side, p - way + side, p + way, p - way - side]:
			st.set_color(c)
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_put(st.commit(), m, at, turn)


const LEAN := preload("res://slice/extras/leaning_tree.gd")


## The same rock as any cave of the game, but it never melts away: the picture looks in from the front.
class Rock extends SliceCaveMouth:
	func build(level: SliceLevel, q: Dictionary) -> void:
		lv = level
		mid = lv.ground(q.at)
		r = q.r
		high = q.high
		wide = q.wide
		tall = q.tall
		_yaw = deg_to_rad(float(q.yaw))
		position = mid
		_rough.seed = 11
		_rough.frequency = 0.16
		_rough.fractal_octaves = 3
		dents = -0.15
		_hill = _stone()
		_shell = _put(_dome(), _hill)
		_put(_arch(), _hill)
		_put(_vault(), _hill)
		for s: float in [-1.0, 1.0]:
			var foot := _out() * (r + 0.7) + _side() * s * (wide * 0.5 + 1.2)
			var at := lv.ground([mid.x + foot.x, mid.z + foot.z])
			lv.world.add_box(Vector2(at.x, at.z), Vector2(0.95, 1.5), _yaw, at.y - 1.0, at.y + tall)
			var b := _put(SliceBoulders.models()[2 if s > 0.0 else 4], _hill)
			b.global_position = at + Vector3(0, 0.35, 0)
			b.scale = Vector3.ONE * 1.6
			b.rotation = Vector3(0.3, s * 1.3, 0.2)

	## What one sees from inside: its own vault, a little smaller than the hill, open to the front.
	func _vault() -> ArrayMesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_smooth_group(-1)
		var rr := r - 1.1
		var hh := tall + 1.6
		var at := func(i: int, k: int) -> Vector3:
			var a := TAU * i / 48.0
			var t := PI * 0.5 * k / 12.0
			var dir := Vector3(sin(a), 0, cos(a))
			var p := dir * pow(cos(t), 0.6) * rr + Vector3.UP * sin(t) * hh
			p += (dir * cos(t) + Vector3.UP * sin(t)) * clampf(_rough.get_noise_3dv(p * 1.6 + Vector3.ONE * 9.0) * 1.5, -1.0, 0.2) * (1.0 if k < 12 else 0.0)
			if k == 0:
				p.y = -0.6
			return p
		for k in 12:
			for i in 48:
				var q: Array = [at.call(i, k), at.call(i + 1, k), at.call(i + 1, k + 1), at.call(i, k + 1)]
				var c: Vector3 = (q[0] + q[1] + q[2] + q[3]) * 0.25
				if c.dot(_out()) > 0.0 and absf(c.dot(_side())) < wide * 0.5 + 0.7 and c.y < tall + 0.4:
					continue
				for v in [q[0], q[1], q[2], q[0], q[2], q[3]]:
					st.add_vertex(v)
		st.generate_normals()
		return st.commit()

	func _process(_dt: float) -> void:
		pass
