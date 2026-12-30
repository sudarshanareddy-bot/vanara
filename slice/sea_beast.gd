class_name SliceSeaBeast
extends Node3D
## A timingila, the great fish of the old books, about 11 m long at size 1; chapter 8. It looks along its own +z, y = 0 is
## the middle of its body. The spine bends in sea_beast.gdshader; eyes, lids, jaw and fins move here. Whoever owns it sets
## `mood` ("chained", "calm", "carried"), `watch` (what its eye follows), `gape`, and calls go(way): it swims out, blows and dives.

const TOP := Color(0.10, 0.19, 0.25)
const UNDER := Color(0.66, 0.66, 0.58)
const BODY := [[-6.3, 0.0, 0.10, 0.16, 0.14], [-5.6, 0.0, 0.20, 0.36, 0.30], [-4.6, 0.02, 0.44, 0.58, 0.48], [-3.0, 0.04, 0.98, 0.94, 0.84], [-1.2, 0.02, 1.46, 1.26, 1.22], [0.6, 0.0, 1.60, 1.34, 1.38], [2.0, 0.0, 1.42, 1.14, 0.85], [3.2, -0.02, 1.14, 0.80, 0.34], [4.1, -0.08, 0.76, 0.46, 0.22], [4.55, -0.14, 0.34, 0.20, 0.12], [4.7, -0.16, 0.05, 0.05, 0.04]]
const JAW := [[-0.7, -0.05, 1.20, 0.10, 0.90], [0.2, 0.02, 1.36, 0.10, 0.94], [1.3, 0.02, 1.14, 0.08, 0.74], [2.2, 0.0, 0.76, 0.06, 0.44], [2.62, 0.02, 0.36, 0.05, 0.20], [2.75, 0.02, 0.05, 0.03, 0.04]]
const HINGE := Vector3(0, -0.36, 1.85)

var lv: SliceLevel
var size := 1.0
var mood := "chained"
var watch: Variant = null ## a place in the world
var gape := 0.0
var fear := 0.0 ## 1: it throws itself against the chain
var free := false
var gone := false
var jaw := Node3D.new()
var _skin: ShaderMaterial
var _tail := Node3D.new()
var _arms: Array[Node3D] = []
var _eyes: Array = [] ## [ball, upper lid, lower lid, side]
var _t := randf() * 9.0
var _phase := 0.0
var _amp := 0.0
var _blink := 2.0
var _age := 0.0
var _out := Vector3.FORWARD
var _blown := false


func _init(level: SliceLevel, big := 1.0) -> void:
	lv = level
	size = big
	scale = Vector3.ONE * big
	set_meta("dressed", true)
	set_meta("hangs", true) # water bears it
	_skin = skin()
	_part(self, _loft(BODY, TOP, UNDER), _skin)
	jaw.position = HINGE
	add_child(jaw)
	_part(jaw, _loft(JAW, Color(0.42, 0.16, 0.15), UNDER, 0.55), skin())
	var plain := skin(0.0)
	add_child(_tail)
	for s in [-1.0, 1.0]:
		_part(_tail, _foil([Vector3(0, 0, 0.35), Vector3(s * 0.75, 0.05, -0.15), Vector3(s * 1.5, 0.12, -0.85), Vector3(s * 2.0, 0.20, -1.75)], [0.95, 0.85, 0.55, 0.04], 0.12, Vector3.UP), plain)
		var arm := Node3D.new()
		arm.position = Vector3(s * 1.25, -0.62, 1.05)
		add_child(arm)
		_arms.append(arm)
		_part(arm, _foil([Vector3(0, 0, 0), Vector3(s * 0.8, -0.18, -0.35), Vector3(s * 1.6, -0.28, -1.0), Vector3(s * 2.15, -0.30, -1.95)], [1.05, 0.95, 0.65, 0.05], 0.16, Vector3.UP), plain)
		var ball := _ball(0.19, load("res://slice/sea_eye.gdshader"))
		ball.position = Vector3(s * 1.235, 0.16, 2.35)
		ball.rotation.y = s * 1.25
		add_child(ball)
		var lids := []
		for up in [1.0, -1.0]:
			var lid := MeshInstance3D.new()
			var half := SphereMesh.new()
			half.radius = 0.225
			half.height = 0.225
			half.is_hemisphere = true
			half.radial_segments = 14
			half.rings = 5
			lid.mesh = half
			var m := StandardMaterial3D.new()
			m.albedo_color = TOP.darkened(0.25)
			m.roughness = 0.5
			lid.material_override = m
			ball.add_child(lid)
			lids.append(lid)
		_eyes.append([ball, lids[0], lids[1], s])
	_part(self, _foil([Vector3(0, 0.95, -2.6), Vector3(0, 1.45, -3.0), Vector3(0, 1.75, -3.5)], [1.2, 0.7, 0.05], 0.13, Vector3.RIGHT), plain)


static func skin(stars := 1.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://slice/sea_beast.gdshader")
	m.set_shader_parameter("stars", stars)
	return m


static func _ball(r: float, sh: Shader) -> MeshInstance3D:
	var out := MeshInstance3D.new()
	var b := SphereMesh.new()
	b.radius = r
	b.height = r * 2.0
	out.mesh = b
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("r", r)
	out.material_override = m
	out.set_meta("dressed", true)
	return out


func _part(on: Node3D, mesh: Mesh, m: Material) -> void:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = m
	n.custom_aabb = AABB(Vector3(-5, -5, -10), Vector3(10, 10, 18))
	n.set_meta("dressed", true)
	on.add_child(n)


## A skin over cross-sections along z: [z, y, half as wide, up, down]. line: where the back's colour ends (sine).
static func _loft(cuts: Array, top: Color, under: Color, line := -0.12) -> ArrayMesh:
	const N := 28
	const FINE := 5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := (cuts.size() - 1) * FINE + 1
	for i in rows:
		var k := mini(i / FINE, cuts.size() - 2)
		var u := i / float(FINE) - k
		var q := range(5).map(func(c): return cubic_interpolate(cuts[k][c], cuts[k + 1][c], cuts[maxi(k - 1, 0)][c], cuts[mini(k + 2, cuts.size() - 1)][c], u))
		for j in N + 1:
			var a := TAU * j / N
			var y := sin(a)
			var w := smoothstep(line + 0.12, line - 0.22, y)
			var c := top.lerp(under, w)
			c.a = w
			st.set_color(c)
			st.set_uv(Vector2(j / float(N), 0))
			st.add_vertex(Vector3(cos(a) * q[2], q[1] + y * (q[3] if y > 0.0 else q[4]), q[0]))
	for i in rows - 1:
		for j in N:
			var k := i * (N + 1) + j
			for x in [k, k + 1, k + N + 1, k + 1, k + N + 2, k + N + 1]:
				st.add_index(x)
	st.generate_normals()
	return st.commit()


## A fin: a line of places from the root to the tip, how deep it is at each, how thick; flat: the way its broad side looks.
static func _foil(line: Array, deep: Array, thick: float, flat: Vector3) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := []
	for i in line.size():
		var d := Vector3(0, 0, deep[i] * 0.5)
		var h: Vector3 = flat * thick * deep[i] * 0.55
		rows.append([line[i] + d, line[i] + h, line[i] - d * 1.1, line[i] - h])
	for i in rows.size() - 1:
		for j in 4:
			var c := TOP.darkened(0.1).lerp(TOP.lightened(0.18), float(i) / rows.size())
			c.a = 0.0
			for p in [rows[i][j], rows[i][(j + 1) % 4], rows[i + 1][j], rows[i][(j + 1) % 4], rows[i + 1][(j + 1) % 4], rows[i + 1][j]]:
				st.set_color(c)
				st.add_vertex(p)
	st.generate_normals()
	return st.commit()


## Sore: the place of the ring along the body, in metres at size 1.
func sore(z: float) -> void:
	_skin.set_shader_parameter("sore", z)


func eye_at() -> Vector3:
	return to_global(Vector3(1.2 * (1.0 if watch == null or to_local(watch).x > 0.0 else -1.0), 0.16, 2.35))


## Nothing holds it any more, and the sea is back.
func go(way: Vector3) -> void:
	free = true
	mood = "calm"
	_age = 0.0
	_out = Vector3(way.x, 0, way.z).normalized()


func _process(dt: float) -> void:
	if gone or lv == null or lv.hero == null or lv.hero.position.distance_to(global_position) > 130.0:
		return
	_t += dt
	var want := {"chained": 0.10, "calm": 0.13, "carried": 0.05}.get(mood, 0.1) as float
	want = lerpf(want, 0.42, fear)
	if free:
		want = 0.30
	_amp = lerpf(_amp, want, 1.0 - exp(-1.5 * dt))
	_phase += dt * (3.0 if free else lerpf(1.1, 4.6, fear))
	var turn := 0.35 * sin(_t * 0.31) + fear * 0.8 * sin(_t * 2.1)
	var arch := 0.0
	if free:
		arch = _swim(dt)
		turn = 0.0
	_skin.set_shader_parameter("amp", _amp)
	_skin.set_shader_parameter("phase", _phase)
	_skin.set_shader_parameter("turn", turn)
	_skin.set_shader_parameter("arch", arch)
	_skin.set_shader_parameter("breath", sin(_t * (1.1 + fear * 2.0)))
	var z := -6.1 # the tail hangs on the end of the bent spine
	var k := 1.6 - z
	var w := minf(k / 7.9, 1.0)
	_tail.position = Vector3(turn * k * k * 0.05, _amp * w * w * sin(_phase + z * 0.42) * 2.2 - arch * k * k * 0.05, z)
	_tail.rotation.x = -_amp * 1.1 * cos(_phase + z * 0.42 - 0.6) - arch * 0.55
	_tail.rotation.y = -turn * 0.7
	jaw.rotation.x = lerpf(jaw.rotation.x, 0.04 + gape * 0.5 + 0.03 * sin(_t * 1.1), 1.0 - exp(-5.0 * dt))
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		_arms[i].rotation = Vector3(0.12 * sin(_t * 0.9 + i), 0, s * (-0.18 + (0.16 + fear * 0.25) * sin(_t * (0.9 + fear * 3.0) + i * 0.4)))
	_look(dt)


func _look(dt: float) -> void:
	_blink -= dt
	if _blink < -0.32:
		_blink = randf_range(2.2, 5.5)
	var shut := sin(clampf(-_blink / 0.32, 0.0, 1.0) * PI)
	if mood == "carried":
		shut = maxf(shut, 0.45)
	for e in _eyes:
		var ball: MeshInstance3D = e[0]
		var to := Vector2.ZERO
		if watch != null:
			var l: Vector3 = ball.global_transform.affine_inverse() * (watch as Vector3)
			if l.z > 0.0:
				to = Vector2(clampf(l.x / maxf(l.z, 0.5), -0.5, 0.5), clampf(l.y / maxf(l.z, 0.5), -0.3, 0.45))
		var had: Vector2 = ball.get_meta("to", Vector2.ZERO)
		had = had.lerp(to, 1.0 - exp(-4.0 * dt))
		ball.set_meta("to", had)
		(ball.material_override as ShaderMaterial).set_shader_parameter("to", had)
		var open := lerpf(0.95 + 0.25 * fear, 0.0, shut)
		e[1].rotation.x = -open
		e[2].rotation.x = PI + open * 1.05


## A whale's way: down and out, up to breathe, a long back, and the tail last of all. Returns how its back is bent.
func _swim(dt: float) -> float:
	_age += dt
	var pace := minf(_age * 2.2, 8.0)
	rotation.y = lerp_angle(rotation.y, atan2(_out.x, _out.z), 1.0 - exp(-0.9 * dt))
	var ahead := Vector3(sin(rotation.y), 0, cos(rotation.y))
	position += ahead * pace * dt
	var sea := SliceCountry.WATER
	var k := (_age - 4.5) / 3.6
	var deep := -2.1 * size
	var y := sea + deep
	var tilt := 0.0
	if k > 0.0 and k < 1.0:
		y = sea + deep + sin(k * PI) * 2.3 * size
		tilt = -0.42 * cos(k * PI)
	elif k >= 1.0:
		y = sea + deep - (k - 1.0) * 6.0
		tilt = minf(0.42 + (k - 1.0) * 0.8, 0.9)
	position.y = lerpf(position.y, y, 1.0 - exp(-3.0 * dt))
	rotation.x = lerp_angle(rotation.x, tilt, 1.0 - exp(-3.0 * dt))
	if k > 0.3 and not _blown:
		_blown = true
		lv.audio.play_at("slam", position, -2.0, 0.5)
		for i in 3: # its breath
			SliceBits.of(lv).throw("drop", 40, to_global(Vector3(0, 1.3, 2.4)), {"dir": Vector3.UP, "spread": 12.0, "speed": [6.0, 11.0], "fall": 9.0, "life": [0.8, 1.7], "size": [0.05, 0.16], "delay": i * 0.12, "colours": SliceOcean.FOAM})
	if k > 0.05 and k < 1.5 and randf() < dt * 14.0:
		SliceFx.splash(lv, Vector3(position.x, sea + 0.05, position.z) + ahead * randf_range(-3, 3) * size, 1.6 * size)
	if k > 2.4:
		gone = true
		hide()
	return clampf(k * 1.1, 0.0, 1.0) if k < 1.6 else 0.6
