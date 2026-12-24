class_name SliceBeast
extends Node3D
## Makara, the beast of the deep: a crocodile's jaws, an elephant's trunk, a
## fish's scales. Only the neck and head rise from the water. Made of rings
## along a curve that is drawn anew every frame.

const RINGS := 26
const SIDES := 14

var down := 0.0 ## 1: the head lies on the ground
var _want := 0.0
var _spot := Vector3.ZERO ## where it lies
var _t := 0.0
var _mesh: ArrayMesh
var _body: MeshInstance3D
var _head: Node3D
var _pts: Array[Vector3] = []


func _ready() -> void:
	_body = MeshInstance3D.new()
	_mesh = ArrayMesh.new()
	_body.mesh = _mesh
	var m := ShaderMaterial.new() # scales in rows, each with a dark rim and a wet edge
	m.shader = Shader.new()
	m.shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D stone_a : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
void fragment() {
	vec2 q = UV;
	q.x += 0.5 * mod(floor(q.y), 2.0);
	vec2 f = fract(q) - vec2(0.5, 0.0);
	float d = length(f * vec2(1.0, 0.85));
	float rim = smoothstep(0.62, 0.42, d);
	float one = fract(sin(dot(floor(q), vec2(12.99, 78.23))) * 43758.5);
	float g = dot(texture(stone_a, UV * 0.31).rgb, vec3(0.33));
	ALBEDO = COLOR.rgb * mix(0.28, 1.0, rim) * mix(0.75, 1.25, one) * mix(0.55, 1.5, g);
	ROUGHNESS = mix(0.8, 0.42, rim);
	SPECULAR = 0.4;
}
"""
	m.set_shader_parameter("stone_a", load("res://slice/assets/env/granite/rock_boulder_dry_diff_1k.jpg"))
	_body.material_override = m
	_body.top_level = true
	add_child(_body)
	_head = Node3D.new()
	_head.top_level = true
	add_child(_head)
	var hide := Color(0.12, 0.3, 0.27)
	for q in [["ball", 1.35, Vector3(0, 0.1, 0.2), Vector3(0.9, 0.75, 1.1), hide], ["ball", 1.0, Vector3(0, 0.1, 1.9), Vector3(0.66, 0.36, 1.55), hide.lightened(0.05)], ["ball", 1.0, Vector3(0, -0.5, 1.6), Vector3(0.58, 0.24, 1.45), Color(0.46, 0.43, 0.33)],
			["ball", 0.27, Vector3(0.62, 0.72, 0.75), Vector3.ONE, Color(1.0, 0.62, 0.08)], ["ball", 0.27, Vector3(-0.62, 0.72, 0.75), Vector3.ONE, Color(1.0, 0.62, 0.08)], ["ball", 0.13, Vector3(0.7, 0.74, 0.96), Vector3.ONE, Color(0.02, 0.02, 0.02)], ["ball", 0.13, Vector3(-0.7, 0.74, 0.96), Vector3.ONE, Color(0.02, 0.02, 0.02)]]:
		_part(q)
	for i in 6: # the trunk curls up over the snout
		var a := i / 5.0 * 3.4
		_part(["ball", 0.36 - i * 0.035, Vector3(0, 0.3 + sin(a) * 0.85, 3.1 + (1.0 - cos(a)) * 0.55), Vector3.ONE, hide.lightened(0.02 * i)])
	for s in [-1.0, 1.0]:
		for i in 6:
			_part(["cone", 0.1, Vector3(s * 0.52, -0.27, 1.1 + i * 0.36), Vector3.ONE, Color(0.95, 0.92, 0.8)])
		_part(["cone", 0.17, Vector3(s * 0.62, -0.1, 3.0), Vector3(1, 2.4, 1), Color(0.95, 0.92, 0.8)])
		for i in 4: # a frill of fins behind the jaw
			_part(["fin", 1.0, Vector3(s * (1.15 + i * 0.12), 0.75 - i * 0.42, -0.25 - i * 0.05), Vector3(1, 1, 1), Color(0.45, 0.17, 0.12), Vector3(0.0, s * 0.7, s * -(0.75 + i * 0.42))])
	for i in 5: # and a crest of horn
		_part(["horn", 0.16, Vector3(0, 1.05 - i * 0.02, 0.7 - i * 0.42), Vector3.ONE * (0.8 + i * 0.12), Color(0.5, 0.46, 0.36), Vector3(-0.5, 0, 0)])


func _part(q: Array) -> void:
	var m := MeshInstance3D.new()
	match q[0]:
		"ball":
			var s := SphereMesh.new()
			s.radius = q[1]
			s.height = q[1] * 2.0
			m.mesh = s
		"box":
			var b := BoxMesh.new()
			m.mesh = b
		"fin":
			var f := PrismMesh.new()
			f.size = Vector3(0.62, 1.35, 0.07)
			m.mesh = f
		"horn":
			var h := CylinderMesh.new()
			h.bottom_radius = q[1]
			h.top_radius = 0.0
			h.height = 0.75
			m.mesh = h
		"cone":
			var c := CylinderMesh.new()
			c.bottom_radius = 0.0
			c.top_radius = q[1]
			c.height = 0.34
			m.mesh = c
	m.position = q[2]
	if q.size() > 5:
		m.rotation = q[5]
	m.scale = q[3]
	m.material_override = SliceProps._mat(q[4]) if q[4].v > 0.6 or q[4].v < 0.05 else _hide(q[4])
	_head.add_child(m)


static func _hide(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c.lightened(0.12)
	m.albedo_texture = load("res://slice/assets/env/granite/rock_boulder_dry_diff_1k.jpg")
	m.normal_enabled = true
	m.normal_texture = load("res://slice/assets/env/granite/rock_boulder_dry_nor_gl_1k.jpg")
	m.normal_scale = 1.4
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * 0.8
	m.roughness = 0.6
	return m


func lay(at: Vector3) -> void:
	_spot = at
	_want = 1.0


func lift() -> void:
	_want = 0.0


## The places to climb over: from the snout up to the back of the head... the
## chain sits half way down the neck, where the water ends.
func way() -> Array[Vector3]:
	var out: Array[Vector3] = [_head.global_position]
	for i in [20, 15, 10]:
		out.append(_pts[i] + Vector3(0, 0.7, 0) if _pts.size() > i else global_position)
	return out


func tick(dt: float, state: String, st_t: float, wind: float) -> void:
	_t += dt
	down = move_toward(down, _want, dt * (4.5 if _want > down else 1.1))
	var root := get_parent() as Node3D
	var f := Vector3(sin(root.rotation.y), 0, cos(root.rotation.y))
	var base := Vector3(root.position.x, SliceCountry.WATER - 3.0, root.position.z)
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
		var r := lerpf(2.1, 1.05, smoothstep(0.0, 1.0, s)) * (1.0 + 0.05 * (i % 2))
		for j in SIDES + 1:
			var a := TAU * j / SIDES
			var o := x * cos(a) + y * sin(a)
			var ridge := 1.0 + 0.24 * float(i % 2) * smoothstep(0.93, 1.0, o.y)
			v.append(_pts[i] + o * r * ridge)
			uv.append(Vector2(j / float(SIDES) * 18.0, i * 1.6))
			n.append(o)
			var belly := smoothstep(0.2, 0.8, -o.y + 0.2)
			c.append(Color(0.1, 0.27, 0.25).lerp(Color(0.5, 0.48, 0.34), belly) * (0.95 + 0.1 * ((i + j) % 2)))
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
