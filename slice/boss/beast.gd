class_name SliceBeast
extends Node3D
## Makara, the beast of the deep: a crocodile's jaws, an elephant's trunk, a
## fish's scales. Only the neck and head rise from the water. Made of rings
## along a curve that is drawn anew every frame.

const RINGS := 26
const SIDES := 22

var down := 0.0 ## 1: the head lies on the ground
var _want := 0.0
var _spot := Vector3.ZERO ## where it lies
var _t := 0.0
var _mesh: ArrayMesh
var _body: MeshInstance3D
var _head: Node3D
var _pts: Array[Vector3] = []


const HIDE := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D stone_a : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec2 rows = vec2(1.0);
uniform float scaly = 1.0;
uniform float flat_ = 0.0;
varying vec3 at;
void vertex() { at = VERTEX; }
void fragment() {
	if (flat_ > 0.5) { NORMAL = normalize(cross(dFdy(VERTEX), dFdx(VERTEX))); }
	vec2 q = UV * rows;
	q.x += 0.5 * mod(floor(q.y), 2.0);
	vec2 f = fract(q) - vec2(0.5, 0.0);
	float d = length(f * vec2(1.0, 0.85));
	float rim = smoothstep(0.66, 0.4, d);
	float one = fract(sin(dot(floor(q), vec2(12.99, 78.23))) * 43758.5);
	vec3 n = abs(NORMAL);
	float g = dot(texture(stone_a, UV * rows * 0.11).rgb, vec3(0.33));
	float weed = smoothstep(0.35, 0.62, texture(stone_a, UV * rows * 0.017 + 0.3).g);
	vec3 c = pow(COLOR.rgb, vec3(2.2));
	c = mix(c, c * vec3(0.9, 1.25, 0.55), weed * 0.6);
	c *= mix(1.0, mix(0.42, 1.12, rim) * mix(0.8, 1.2, one), scaly) * mix(0.6, 1.5, g);
	ALBEDO = c;
	ROUGHNESS = mix(0.85, mix(0.75, 0.4, rim), scaly);
	SPECULAR = 0.3;
}
"""
const EYE := """
shader_type spatial;
varying vec3 at;
void vertex() { at = VERTEX / 0.24; }
void fragment() {
	float r = length(at.yz);
	float slit = smoothstep(0.17, 0.09, length(at.yz * vec2(0.28, 1.0)));
	vec3 c = mix(vec3(0.75, 0.3, 0.02), vec3(0.95, 0.62, 0.08), smoothstep(0.62, 0.15, r));
	c = mix(c, vec3(0.05, 0.03, 0.02), smoothstep(0.6, 0.72, r));
	ALBEDO = mix(c, vec3(0.0), slit);
	EMISSION = c * 0.35 * (1.0 - slit) * step(r, 0.68);
	ROUGHNESS = 0.08;
}
"""
const BACK := Color(0.11, 0.24, 0.23)
const BELLY := Color(0.52, 0.5, 0.38)

static var _hide_shader: Shader
var _jaw: Node3D
const CHAINS: Array[int] = [22, 18, 14] ## the rings of his neck that Ravana's chains hold
var _chains: Array[Node3D] = []
var freed := 0 ## chains already broken
var _spines: Array[MeshInstance3D] = []


func _ready() -> void:
	_body = MeshInstance3D.new()
	_mesh = ArrayMesh.new()
	_body.mesh = _mesh
	_body.material_override = _hide(Vector2(26.0, 2.5), 1.0)
	_body.top_level = true
	_body.set_meta("dressed", true) # drawn anew every frame: the polygon look may not keep a copy of it
	(_body.material_override as ShaderMaterial).set_shader_parameter("flat_", 1.0 if PolyGame.on else 0.0)
	add_child(_body)
	_head = Node3D.new()
	_head.top_level = true
	add_child(_head)
	_jaw = Node3D.new()
	_jaw.position = Vector3(0, -0.35, 0.1)
	_head.add_child(_jaw)
	# the skull runs on into a long flat snout: [z, y, half width, up, down]
	_loft(_head, [[-1.5, 0.0, 1.0, 1.0, 1.0], [-0.7, 0.05, 1.2, 1.02, 0.9], [0.1, 0.05, 1.26, 0.98, 0.62], [0.7, 0.04, 1.08, 0.82, 0.42], [1.2, 0.0, 0.82, 0.55, 0.3], [1.9, -0.04, 0.68, 0.4, 0.24], [2.6, -0.06, 0.64, 0.38, 0.22], [3.1, -0.06, 0.76, 0.5, 0.24], [3.5, -0.08, 0.66, 0.4, 0.22], [3.8, -0.1, 0.1, 0.08, 0.06]], BACK, Color(0.36, 0.33, 0.27))
	_loft(_jaw, [[-1.0, -0.15, 0.95, 0.2, 0.55], [0.0, -0.12, 0.98, 0.16, 0.5], [1.0, -0.06, 0.7, 0.12, 0.36], [2.0, -0.02, 0.56, 0.1, 0.28], [2.9, 0.0, 0.52, 0.1, 0.24], [3.3, 0.02, 0.1, 0.05, 0.08]], Color(0.34, 0.08, 0.07), BELLY)
	for side in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var b := SphereMesh.new()
		b.radius = 0.24
		b.height = 0.48
		eye.mesh = b
		var em := ShaderMaterial.new()
		em.shader = Shader.new()
		em.shader.code = EYE
		eye.material_override = em
		eye.position = Vector3(side * 0.92, 0.62, 0.62)
		eye.rotation = Vector3(0, -0.45 if side > 0.0 else 0.45 + PI, 0)
		_head.add_child(eye)
		# a heavy brow over it and a fold under it
		_tube(_head, [Vector3(side * 0.62, 0.86, -0.35), Vector3(side * 0.98, 0.98, 0.2), Vector3(side * 1.0, 0.9, 0.7), Vector3(side * 0.74, 0.62, 1.25)], [0.1, 0.25, 0.23, 0.06], BACK.darkened(0.15))
		_tube(_head, [Vector3(side * 1.12, 0.4, 0.1), Vector3(side * 1.12, 0.36, 0.65), Vector3(side * 0.84, 0.3, 1.15)], [0.08, 0.13, 0.04], BACK)
		for i in 11: # teeth: uneven, those at the end the longest
			var z := 1.0 + i * 0.235
			var wide := lerpf(0.78, 0.6, minf(i / 6.0, 1.0)) + (0.08 if i > 7 else 0.0)
			var long: float = [0.24, 0.34, 0.22, 0.3, 0.42, 0.24, 0.3, 0.26, 0.46, 0.62, 0.34][i]
			_tooth(_head, Vector3(side * wide, -0.2, z), long, side * 0.16, true)
			if i % 2 == 0 and i < 10:
				_tooth(_jaw, Vector3(side * (wide - 0.12), 0.02, z - 0.1), long * 0.9, side * -0.2, false)
		_tube(_head, [Vector3(side * 0.6, -0.12, 3.0), Vector3(side * 1.0, 0.0, 3.35), Vector3(side * 1.12, 0.5, 3.7), Vector3(side * 1.0, 0.95, 3.8)], [0.13, 0.12, 0.08, 0.01], Color(0.88, 0.82, 0.66), 0.0) # tusks
		_fan(side)
	# an elephant's trunk grows out of the snout and curls back over it
	var line := []
	var thick := []
	for i in 15:
		var t := i / 14.0
		var turn := t * t * 4.6
		var last: Vector3 = line[-1] if i > 0 else Vector3(0, 0.12, 3.3)
		line.append(last + Vector3(0, sin(turn), cos(turn)) * 0.2 if i > 0 else last)
		thick.append(lerpf(0.4, 0.11, t) * (1.0 + 0.06 * (i % 2)))
	_tube(_head, line, thick, BACK.lightened(0.06))
	for i in 9: # spines down the neck, longest behind the head
		var m := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.bottom_radius = 0.2
		c.top_radius = 0.0
		c.height = 1.15 - i * 0.08
		c.radial_segments = 6
		m.mesh = c
		m.material_override = SliceProps._mat(Color(0.3, 0.24, 0.17))
		m.top_level = true
		add_child(m)
		_spines.append(m)
	var iron := StandardMaterial3D.new() # Ravana's chains, still hot from the forge
	iron.albedo_color = Color(0.12, 0.1, 0.1)
	iron.metallic = 0.8
	iron.roughness = 0.4
	iron.emission_enabled = true
	iron.emission = Color(0.9, 0.2, 0.03)
	iron.emission_energy_multiplier = 0.22
	var ring := TorusMesh.new() # one link for all of them
	ring.inner_radius = 0.2
	ring.outer_radius = 0.36
	ring.rings = 14
	ring.ring_segments = 8
	for q in CHAINS:
		var c := Node3D.new()
		c.top_level = true
		add_child(c)
		_chains.append(c)
		for i in 18:
			var m := MeshInstance3D.new()
			m.mesh = ring
			m.material_override = iron
			var a := TAU * i / 18.0
			m.position = Vector3(cos(a), sin(a), 0) * 1.86
			m.rotation = Vector3(0, 0, a + PI * 0.5)
			m.rotate_object_local(Vector3.RIGHT, PI * 0.5 if i % 2 else 0.35)
			m.scale = Vector3(1.35, 1, 1)
			c.add_child(m)


static func _hide(rows: Vector2, scaly: float) -> ShaderMaterial:
	if _hide_shader == null:
		_hide_shader = Shader.new()
		_hide_shader.code = HIDE
	var m := ShaderMaterial.new()
	m.shader = _hide_shader
	m.set_shader_parameter("stone_a", load("res://slice/assets/env/granite/rock_boulder_dry_diff_1k.jpg"))
	m.set_shader_parameter("rows", rows)
	m.set_shader_parameter("scaly", scaly)
	return m


## A skin over cross-sections that follow each other along z: wide, higher than
## deep, and paler below.
static func _loft(on: Node3D, cuts: Array, top: Color, under: Color) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 20
	const FINE := 4
	var rows := []
	for i in (cuts.size() - 1) * FINE + 1:
		var k := mini(i / FINE, cuts.size() - 2)
		var t := i / float(FINE) - k
		var q := []
		for c in 5:
			q.append(cubic_interpolate(cuts[k][c], cuts[k + 1][c], cuts[maxi(k - 1, 0)][c], cuts[mini(k + 2, cuts.size() - 1)][c], t))
		rows.append(q)
	for i in rows.size():
		var q: Array = rows[i]
		for j in N + 1:
			var a := TAU * j / N
			var y := sin(a)
			st.set_color(top.lerp(under, smoothstep(0.15, -0.45, y)))
			st.set_uv(Vector2(j / float(N) * 20.0, i * 0.7))
			st.add_vertex(Vector3(cos(a) * q[2], q[1] + y * (q[3] if y > 0.0 else q[4]), q[0]))
	for i in rows.size() - 1:
		for j in N:
			var k := i * (N + 1) + j
			for x in [k, k + 1, k + N + 1, k + 1, k + N + 2, k + N + 1]:
				st.add_index(x)
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = _hide(Vector2.ONE, 0.75)
	on.add_child(m)


static func _tube(on: Node3D, line: Array, thick: Array, col: Color, scaly := 0.35) -> void:
	var curve := Curve3D.new()
	for i in line.size():
		var way: Vector3 = (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]) / 6.0
		curve.add_point(line[i], -way, way)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 12
	var rows := (line.size() - 1) * 3 + 1
	for i in rows:
		var f := i / 3.0
		var k := mini(int(f), line.size() - 2)
		var p := curve.sample(k, f - k)
		var d := (curve.sample(k, minf(f - k + 0.1, 1.0)) - curve.sample(k, maxf(f - k - 0.1, 0.0))).normalized()
		var x := d.cross(Vector3(0.2, 0.3, 1.0) if absf(d.z) < 0.9 else Vector3(1, 0.2, 0)).normalized()
		var y := x.cross(d)
		for j in N + 1:
			var a := TAU * j / N
			st.set_color(col)
			st.set_uv(Vector2(j / float(N) * 8.0, i * 0.8))
			st.add_vertex(p + (x * cos(a) + y * sin(a)) * lerpf(thick[k], thick[k + 1], f - k))
	for i in rows - 1:
		for j in N:
			var k := i * (N + 1) + j
			for q in [k, k + 1, k + N + 1, k + 1, k + N + 2, k + N + 1]:
				st.add_index(q)
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = _hide(Vector2.ONE, scaly)
	on.add_child(m)


func _tooth(on: Node3D, at: Vector3, long: float, lean: float, hangs: bool) -> void:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.bottom_radius = 0.0 if hangs else 0.085
	c.top_radius = 0.085 if hangs else 0.0
	c.height = long
	c.radial_segments = 7
	m.mesh = c
	m.material_override = SliceProps._mat(Color(0.8, 0.73, 0.54))
	m.position = at + Vector3(0, -long * 0.5 if hangs else long * 0.5, 0)
	m.rotation = Vector3(0.16 if hangs else -0.1, 0, lean)
	on.add_child(m)


## A fin behind the jaw: five rays with skin between them.
func _fan(side: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var root := Vector3(side * 1.1, -0.05, -0.45)
	var tips := []
	const RAYS := 6
	for i in RAYS:
		var a := lerpf(1.15, -0.75, i / float(RAYS - 1))
		var long: float = [1.35, 1.75, 1.9, 1.75, 1.4, 0.95][i]
		tips.append(root + Vector3(side * cos(a) * 0.62, sin(a), -cos(a) * 0.95).normalized() * long)
	for i in RAYS - 1:
		var between: Vector3 = root.lerp((tips[i] + tips[i + 1]) * 0.5, 0.78) # the skin hangs in between
		for tri in [[root, tips[i], between], [root, between, tips[i + 1]]]:
			for p: Vector3 in tri:
				st.set_color(Color(0.16, 0.2, 0.18).lerp(Color(0.55, 0.2, 0.12), clampf(p.distance_to(root) / 1.7, 0, 1)))
				st.set_uv(Vector2(p.y, p.z) * 3.0)
				st.add_vertex(p)
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = _hide(Vector2.ONE, 0.0)
	_head.add_child(m)
	for t in tips:
		_tube(_head, [root, root.lerp(t, 0.5) + Vector3(side * 0.05, 0, 0), root.lerp(t, 1.06)], [0.09, 0.055, 0.01], Color(0.3, 0.16, 0.11), 0.0)


func lay(at: Vector3) -> void:
	_spot = at
	_want = 1.0


## Half way down, to see who stands there.
func look_at_him(at: Vector3) -> void:
	_spot = at
	_want = 0.72


func lift() -> void:
	_want = 0.0


## The places to climb over: from the snout up to the back of the head... the
## chain sits half way down the neck, where the water ends.
func way() -> Array[Vector3]:
	var out: Array[Vector3] = [_head.global_position]
	for i in [20, 15, 10]:
		out.append(_pts[i] + Vector3(0, 0.7, 0) if _pts.size() > i else global_position)
	return out


## His skin as a ground to climb on (hide.gd): "neck" by ring, "head" by metres
## along the skull, the angle PI / 2 on top.
func core(part: String, t: float) -> Vector3:
	if part == "head":
		return _head.global_transform * Vector3(0, 0, t)
	var i := clampi(int(t), 0, _pts.size() - 2)
	return _pts[i].lerp(_pts[i + 1], clampf(t - i, 0.0, 1.0))


func skin(part: String, t: float, a: float) -> Vector3:
	if part == "head":
		var k := smoothstep(-1.5, 2.0, t)
		var y := sin(a)
		return _head.global_transform * Vector3(cos(a) * lerpf(1.22, 0.68, k), y * (lerpf(1.02, 0.42, k) if y > 0.0 else 0.6), t)
	var d := (core(part, t + 0.5) - core(part, t - 0.5)).normalized()
	var x := d.cross(Vector3(0.01, 0, 1)).normalized()
	var u := x.cross(d).normalized()
	if u.y < 0.0:
		u = -u
	return core(part, t) + (x * cos(a) + u * sin(a)) * _thick(int(t))


func find(part: String, p: Vector3, lo: float, hi: float) -> Vector2:
	if part == "head":
		var l := _head.global_transform.affine_inverse() * p
		return Vector2(clampf(l.z, lo, hi), atan2(l.y, l.x))
	var best := lo
	var t := lo
	while t < hi:
		if core(part, t).distance_squared_to(p) < core(part, best).distance_squared_to(p):
			best = t
		t += 0.25
	var way := p - core(part, best)
	var top := skin(part, best, PI * 0.5) - core(part, best)
	var side := skin(part, best, 0.0) - core(part, best)
	return Vector2(best, atan2(way.dot(top), way.dot(side)))


## Where he came up: the paving is broken open, slabs stand on end, and the sea boils round
## his neck. They burst up with him.
const BOIL := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D foam : repeat_enable, filter_linear_mipmap;
varying vec2 at;
void vertex() {
	at = VERTEX.xz;
	VERTEX.y += (0.09 * sin(at.x * 2.3 + TIME * 3.1) + 0.08 * sin(at.y * 2.9 - TIME * 2.6)) * smoothstep(4.4, 3.0, length(at));
}
void fragment() {
	float r = length(at);
	float turn = atan(at.y, at.x) + TIME * 0.35;
	vec2 q = vec2(turn * 1.6, r * 0.6 - TIME * 0.45); // it wells up at his neck and runs outwards
	float a = texture(foam, q * vec2(0.5, 0.4)).r;
	float b = texture(foam, q * vec2(1.1, 0.7) + 0.4).r;
	float net = 1.0 - smoothstep(0.02, 0.1, abs(a - b));
	float white = clamp(max(net * 0.8, smoothstep(0.5, 0.68, a * 0.5 + b * 0.5)) + smoothstep(2.7, 2.05, r) * 0.8, 0.0, 1.0);
	ALBEDO = mix(vec3(0.02, 0.11, 0.13), vec3(0.78, 0.86, 0.86), white);
	ROUGHNESS = mix(0.12, 0.8, white);
	SPECULAR = 0.5;
}
"""
var _breach: Node3D
var _burst := 0.0


func _break_open(dt: float) -> void:
	var boss := get_parent() as SliceBoss
	if _breach == null:
		_breach = Node3D.new()
		_breach.top_level = true
		add_child(_breach)
		_breach.global_position.y = boss.level.height_at(boss.position.x, boss.position.z)
		var water := MeshInstance3D.new()
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 32: # a flat ring, so that nothing shows through his neck
			for k in 4:
				var pts := []
				for c in [[0, 0], [0, 1], [1, 0], [1, 0], [0, 1], [1, 1]]:
					pts.append(Vector3.RIGHT.rotated(Vector3.UP, TAU * (i + c[0]) / 32.0) * (0.2 + (k + c[1]) * 1.0))
				for q: Vector3 in pts:
					st.set_normal(Vector3.UP)
					st.add_vertex(q)
		water.mesh = st.commit()
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = BOIL
		m.set_shader_parameter("foam", SliceArena._smoke())
		water.material_override = m
		water.set_meta("dressed", true)
		water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		water.position.y = 0.14
		_breach.add_child(water)
		var stone := SliceCauseway.stone(boss.level)
		stone.set_shader_parameter("tide", -0.35 + _breach.global_position.y)
		var block := SliceCauseway._block()
		var rng := RandomNumberGenerator.new()
		rng.seed = 58
		for i in 26:
			var b := MeshInstance3D.new()
			b.mesh = block
			b.material_override = stone
			b.set_meta("dressed", true) # stone of the bridge, not part of his body
			var inner := i < 15
			var a := TAU * (i / 15.0 if inner else (i - 15) / 11.0) + rng.randf_range(-0.14, 0.14)
			var r := rng.randf_range(3.55, 3.95) if inner else rng.randf_range(4.6, 5.1)
			var size := Vector3(rng.randf_range(1.3, 2.0), rng.randf_range(0.4, 0.55), rng.randf_range(1.1, 1.6)) if inner else Vector3(rng.randf_range(0.8, 1.5), 0.4, rng.randf_range(0.7, 1.2))
			var out := Vector3(sin(a), 0, cos(a))
			# pushed up from below: the edge towards him stands high
			var lean := rng.randf_range(0.35, 0.8) if inner else rng.randf_range(0.06, 0.2)
			b.transform = Transform3D(Basis(out.cross(Vector3.UP).normalized(), -lean) * Basis(Vector3.UP, a + rng.randf_range(-0.25, 0.25)) * Basis.from_scale(size), out * r + Vector3(0, 0.12 if inner else -0.08, 0))
			_breach.add_child(b)
	_breach.global_position = Vector3(boss.position.x, _breach.global_position.y, boss.position.z)
	var was := _burst
	_burst = move_toward(_burst, 1.0 if position.y > -9.0 else 0.0, dt * 4.0)
	_breach.visible = _burst > 0.0
	if _burst != was:
		_breach.scale = Vector3(1, maxf(0.02, _burst), 1)


func tick(dt: float, state: String, st_t: float, wind: float) -> void:
	_t += dt
	_break_open(dt)
	down = move_toward(down, _want, dt * (4.5 if _want > down else 1.1))
	var root := get_parent() as Node3D
	var f := Vector3(sin(root.rotation.y), 0, cos(root.rotation.y))
	var base := Vector3(root.position.x, -4.9 + position.y, root.position.z)
	var rear := clampf(st_t / wind, 0, 1) if state == "palm" else 0.0
	var top := base + Vector3(0, 11.5 + rear * 2.0 + sin(_t * 0.9) * 0.5, 0) + f * (2.0 - rear * 2.5) + f.cross(Vector3.UP) * sin(_t * 0.6) * 1.2
	var nose := top + f * 3.2 + Vector3(0, -1.0 + sin(_t * 1.3) * 0.2, 0)
	if down > 0.0:
		var k := smoothstep(0.0, 1.0, down)
		nose = nose.lerp(_spot + Vector3(0, 0.9, 0) - f * 1.6, k)
		top = top.lerp(base.lerp(_spot, 0.5) + Vector3(0, 7.5, 0), k)
	_pts.clear()
	for i in RINGS + 1:
		var s := i / float(RINGS)
		var a := base.lerp(top, s)
		var b := top.lerp(nose, s)
		_pts.append(a.lerp(b, s))
	_draw_neck()
	var dir := (_pts[RINGS] - _pts[RINGS - 2]).normalized()
	dir = (dir + f * 1.5 * (1.0 - down)).normalized()
	_head.global_position = _pts[RINGS]
	_head.look_at(_pts[RINGS] - dir, Vector3.UP)
	var gape := 0.55 if state == "palm" else 0.42 if state in ["volley", "pull"] else 0.3 if state == "rest" else 0.12 + 0.05 * sin(_t * 1.1)
	_jaw.rotation.x = lerpf(_jaw.rotation.x, gape, clampf(dt * 6.0, 0, 1))
	for i in _spines.size():
		var at := RINGS - 1 - i * 2
		var along := (_pts[at + 1] - _pts[at - 1]).normalized()
		var x := along.cross(Vector3(0.01, 0, 1)).normalized()
		var out := x.cross(along).normalized()
		if out.y < 0.0:
			out = -out
		var lean := (out * 1.0 - along * 0.75).normalized()
		_spines[i].global_transform = Transform3D(Basis(Quaternion(Vector3.UP, lean)), _pts[at] + out * (_thick(at) + 0.25))
	for i in _chains.size():
		var at := CHAINS[i]
		var hold := (_pts[at + 1] - _pts[at - 1]).normalized()
		_chains[i].visible = i >= freed and not state in ["held", "dead", "stunned"]
		_chains[i].global_transform = Transform3D(Basis(Quaternion(Vector3.BACK, hold)).scaled(Vector3.ONE * (_thick(at) + 0.12) / 1.86), _pts[at])


static func _thick(i: int) -> float:
	return lerpf(2.1, 1.05, smoothstep(0.0, 1.0, i / float(RINGS)))


func _draw_neck() -> void:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	for i in RINGS + 1:
		var s := i / float(RINGS)
		var d := (_pts[mini(i + 1, RINGS)] - _pts[maxi(i - 1, 0)]).normalized()
		var x := d.cross(Vector3(0.01, 0, 1)).normalized()
		var y := x.cross(d).normalized()
		var r := _thick(i)
		for j in SIDES + 1:
			var a := TAU * j / SIDES
			var o := x * cos(a) + y * sin(a)
			v.append(_pts[i] + o * r)
			uv.append(Vector2(j / float(SIDES), i))
			n.append(o)
			var belly := smoothstep(0.2, 0.8, -o.y + 0.2)
			c.append(BACK.lerp(BELLY, belly) * (0.86 + 0.2 * sin(s * 40.0) * (1.0 - belly)))
			if i < RINGS and j < SIDES:
				var k := i * (SIDES + 1) + j
				ix.append_array([k, k + 1, k + SIDES + 1, k + 1, k + SIDES + 2, k + SIDES + 1])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_INDEX] = ix
	_mesh.clear_surfaces()
	_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
