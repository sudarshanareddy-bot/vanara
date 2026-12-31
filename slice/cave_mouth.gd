class_name SliceCaveMouth
extends Node3D
## A cave to walk into: a hill of rock with a great dark mouth, torches beside it, and a hollow inside.
## From outside it is a hill. As he steps in, the hill over his head melts away, so the camera sees him,
## and the light turns to that of a cave (playground.gd asks `inside`).
## build(level, {"at": [x, z] the middle, "r": how wide, "high", "yaw": degrees its mouth looks to, "wide", "tall": the mouth})
## The land round the hollow should be steep already ("hills" in the level's file): this is what is seen, not what stops him.

const ROUND := 72
const UP := 18
const CODE := """
shader_type spatial;
render_mode cull_disabled;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/granite.gdshaderinc"
uniform sampler2D mask : repeat_enable, filter_linear_mipmap;
uniform float gone = 0.0;
varying vec3 wp;
varying vec3 wn;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = NORMAL;
	TANGENT = normalize(cross(vec3(0.0, 1.0, 0.001), NORMAL));
	BINORMAL = cross(NORMAL, TANGENT);
}
float grain(vec2 p) {
	return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}
void fragment() {
	if (gone > 0.001 && grain(floor(FRAGCOORD.xy)) < gone * 1.02) {
		discard;
	}
	vec3 n = normalize(wn);
	float moss;
	vec3 c = granite(wp, n, mask, moss);
	if (FRONT_FACING) {
		ALBEDO = c;
		NORMAL_MAP = granite_bumps(wp, n);
		NORMAL_MAP_DEPTH = 1.0;
	} else { // its inner side, seen through the mouth: deep shade
		ALBEDO = c * 0.05;
	}
	ROUGHNESS = 0.9;
}
"""

var dents := -INF ## how far the rock may dip inwards; a cave one looks into from within must not be pierced
var lv: SliceLevel
var mid := Vector3.ZERO
var r := 15.0
var high := 11.0
var wide := 5.0
var tall := 6.5
var inside := false
var _yaw := 0.0
var _gone := 0.0
var _hill: ShaderMaterial
var _dark: ShaderMaterial
var _lip: ShaderMaterial
var _shell: MeshInstance3D
var _black: MeshInstance3D
var _rough := FastNoiseLite.new()


func build(level: SliceLevel, d: Dictionary) -> void:
	lv = level
	mid = lv.ground(d.at)
	r = float(d.get("r", r))
	high = float(d.get("high", high))
	wide = float(d.get("wide", wide))
	tall = float(d.get("tall", tall))
	_yaw = deg_to_rad(float(d.get("yaw", 0.0)))
	position = mid
	_rough.seed = 7
	_rough.frequency = 0.16
	_rough.fractal_octaves = 3
	_hill = _stone()
	_shell = _put(_dome(), _hill)
	_lip = _stone()
	_put(_arch(), _lip)
	_throat()
	_shine()
	for s: float in [-1.0, 1.0]:
		var foot := _out() * (r + 0.9) + _side() * s * (wide * 0.5 + 0.9)
		var at := lv.ground([mid.x + foot.x, mid.z + foot.z])
		lv.world.add_box(Vector2(at.x, at.z), Vector2(0.95, 1.7), _yaw, at.y - 1.0, at.y + tall)
		var by := _out() * (r + 3.1) + _side() * s * (wide * 0.5 + 0.7)
		_torch(lv.ground([mid.x + by.x, mid.z + by.z]))
		var boulder := _put(SliceBoulders.models()[2 if s > 0.0 else 4], _stone()) # these stay when the arch melts away
		boulder.global_position = at + Vector3(0, 0.5, 0)
		boulder.scale = Vector3.ONE * 1.7
		boulder.rotation = Vector3(0.3, s * 1.3, 0.2)


## What lights the hollow: a torch at its far end, and stones that shine by themselves.
func _shine() -> void:
	var far := mid - _out() * (r - 7.5)
	_torch(lv.ground([far.x, far.z]))
	for q in [[-0.55, 0.45, Color(0.25, 0.85, 0.80)], [0.62, 0.30, Color(0.35, 0.60, 1.0)], [0.35, -0.42, Color(0.60, 0.45, 1.0)]]:
		var p: Vector3 = mid + _side() * (float(q[0]) * (r - 5.0)) + _out() * (float(q[1]) * (r - 5.0))
		var at := lv.ground([p.x, p.z])
		var m := StandardMaterial3D.new()
		m.albedo_color = (q[2] as Color).darkened(0.3)
		m.emission_enabled = true
		m.emission = q[2]
		m.emission_energy_multiplier = 1.3
		m.roughness = 0.25
		for i in 5:
			var c := CylinderMesh.new()
			c.top_radius = 0.0
			c.bottom_radius = 0.13 + 0.05 * (i % 3)
			c.height = 0.7 + 0.35 * ((i * 2) % 4)
			c.radial_segments = 5
			c.rings = 1
			var n := _put(c, m)
			n.global_position = at + Vector3(0.28 * cos(i * 1.9), c.height * 0.4, 0.28 * sin(i * 1.9))
			n.rotation = Vector3(0.35 * sin(i * 1.9), i * 0.8, -0.35 * cos(i * 1.9))
		var l := OmniLight3D.new()
		l.light_color = q[2]
		l.light_energy = 1.6
		l.omni_range = 6.5
		add_child(l)
		l.global_position = at + Vector3(0, 1.1, 0)


func _out() -> Vector3: # where its mouth looks
	return Vector3(sin(_yaw), 0, cos(_yaw))


func _side() -> Vector3:
	return Vector3(cos(_yaw), 0, -sin(_yaw))


func _stone() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = CODE
	m.set_shader_parameter("mask", lv.ground_mask)
	SliceBoulders.dress(m)
	return m


func _put(mesh: Mesh, m: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = m
	n.set_meta("dressed", true)
	add_child(n)
	return n


## The hill: half a ball of split rock, without the piece where the mouth is.
func _dome() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1) # every face for itself, as the rock of the land
	var at := func(i: int, k: int) -> Vector3:
		var a := TAU * i / ROUND
		var t := PI * 0.5 * k / UP
		var dir := Vector3(sin(a), 0, cos(a))
		var p := dir * cos(t) * r + Vector3.UP * sin(t) * high
		var n := _rough.get_noise_3dv(p * 1.0) * 2.6 + _rough.get_noise_3dv(p * 2.7 + Vector3.ONE * 40.0) * 0.8
		p += (dir * cos(t) + Vector3.UP * sin(t)) * maxf(n, dents) * (1.0 if k < UP else 0.0)
		if k == 0:
			p.y = lv.height_at(mid.x + p.x, mid.z + p.z) - mid.y - 1.2
		return p
	for k in UP:
		for i in ROUND:
			var q: Array = [at.call(i, k), at.call(i + 1, k), at.call(i + 1, k + 1), at.call(i, k + 1)]
			var c: Vector3 = (q[0] + q[1] + q[2] + q[3]) * 0.25
			if c.dot(_out()) > 0.0 and absf(c.dot(_side())) < wide * 0.5 + 0.6 and c.y < tall + 0.3:
				continue
			for v in [q[0], q[2], q[1], q[0], q[3], q[2]]:
				st.add_vertex(v)
	st.generate_normals()
	return st.commit()


## The lip of the mouth: a thick arch of rough rock that stands out of the hill.
func _arch() -> ArrayMesh:
	const ALONG := 22
	const ABOUT := 9
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var at := func(i: int, j: int) -> Vector3:
		var k := i / float(ALONG)
		var a := PI * k
		var bone := _side() * cos(a) * (wide * 0.5 + 0.9) + Vector3.UP * (sin(a) * (tall + 0.8) - 0.6) + _out() * (r + 0.6)
		var away := (_side() * cos(a) + Vector3.UP * sin(a)).normalized()
		var b := TAU * (j % ABOUT) / ABOUT
		var thick := 1.35 + 0.5 * sin(a)
		var dir := away * cos(b) + _out() * sin(b) * 1.5
		return bone + dir * thick * (1.0 + _rough.get_noise_3dv((bone + dir) * 2.2) * 0.55)
	for i in ALONG:
		for j in ABOUT:
			for v in [at.call(i, j), at.call(i + 1, j + 1), at.call(i + 1, j), at.call(i, j), at.call(i, j + 1), at.call(i + 1, j + 1)]:
				st.add_vertex(v)
	st.generate_normals()
	return st.commit()


## Darkness behind the mouth, which gives way when he comes in.
func _throat() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(wide + 1.0, tall)
	_dark = ShaderMaterial.new()
	_dark.shader = Shader.new()
	_dark.shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform float gone = 0.0;
void fragment() {
	ALBEDO = mix(vec3(0.004, 0.006, 0.012), vec3(0.03, 0.05, 0.08), smoothstep(0.55, 1.0, UV.y));
	ALPHA = 0.93 * (1.0 - gone) * smoothstep(1.02, 0.80, UV.y);
}
"""
	_black = _put(q, _dark)
	_black.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_black.position = _out() * (r - 2.2) + Vector3.UP * (tall * 0.5 - 0.1)
	_black.rotation.y = _yaw


func _torch(at: Vector3) -> void:
	var t := SliceProps.make("flame", true)
	add_child(t)
	t.global_position = at
	t.scale = Vector3.ONE * 1.5
	var l := FlickerLight.new()
	l.light_color = Color(1.0, 0.58, 0.24)
	l.base_energy = 3.2
	l.omni_range = 9.0
	add_child(l)
	l.global_position = at + Vector3(0, 2.2, 0) + _out() * 0.4


func _process(dt: float) -> void:
	if lv.hero == null:
		return
	var p := (lv.hero.position - mid) * Vector3(1, 0, 1)
	var ahead := p.dot(_out()) - r # how far before the mouth he stands
	var sees := smoothstep(19.0, 11.0, ahead) * smoothstep(2.0, 5.0, ahead) * smoothstep(9.0, 5.0, absf(p.dot(_side())))
	lv.mouth_view = lerpf(lv.mouth_view, sees if lv.mode == "play" and not lv.hero.attacking() else 0.0, clampf(dt * 2.2, 0.0, 1.0))
	if lv.mouth_view < 0.002:
		lv.mouth_view = 0.0
	inside = p.length() < r - (1.0 if inside else 2.5)
	var want := 1.0 if p.length() < r + 2.6 else 0.0
	if want == _gone:
		return
	_gone = move_toward(_gone, want, dt * 2.6)
	_hill.set_shader_parameter("gone", _gone)
	_dark.set_shader_parameter("gone", _gone)
	_lip.set_shader_parameter("gone", _gone)
	_shell.visible = _gone < 0.999
	_black.visible = _shell.visible


## A post with a board that points the way. `to`: where it points.
static func sign_to(on: Node3D, level: SliceLevel, at: Array, to: Array, words: String) -> void:
	var n := Node3D.new()
	on.add_child(n)
	n.global_position = level.ground(at)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.36, 0.22, 0.12)
	wood.roughness = 0.9
	var post := BoxMesh.new()
	post.size = Vector3(0.14, 2.0, 0.14)
	var board := PrismMesh.new() # its point shows the way
	board.size = Vector3(0.62, 0.6, 0.1)
	var plank := BoxMesh.new()
	plank.size = Vector3(1.7, 0.62, 0.1)
	var way := atan2(-(float(to[1]) - float(at[1])), float(to[0]) - float(at[0])) # +x of the board looks there
	for q in [[post, Vector3(0, 1.0, 0), 0.0], [plank, Vector3(0.1, 1.75, 0), 0.0], [board, Vector3(1.25, 1.75, 0), -PI / 2]]:
		var m := MeshInstance3D.new()
		m.mesh = q[0]
		m.material_override = wood
		m.position = q[1]
		m.rotation.z = q[2]
		n.add_child(m)
	n.rotation.y = way
	var l := Label3D.new()
	l.text = words
	l.font = load("res://slice/assets/fonts/Eczar.ttf")
	l.font_size = 72
	l.outline_size = 18
	l.pixel_size = 0.005
	l.modulate = Color(1.0, 0.90, 0.66)
	l.outline_modulate = Color(0.08, 0.04, 0.02, 0.9)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	n.add_child(l)
	l.position = Vector3(0.1, 2.55, 0)
	level.world.add_box(Vector2(float(at[0]), float(at[1])), Vector2(0.12, 0.12), 0.0, n.global_position.y - 0.3, n.global_position.y + 2.0)
