class_name SliceNameShield
extends Node3D
## The Rama Nama shield: his chant takes shape and circles him. Whatever is
## thrown, shot or conjured at him turns to petals when it meets the name.

const WIDE := 1.55 ## how far from him the names go round
const DOME := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled;
uniform float alpha = 0.0;
uniform float flash = 0.0;
uniform vec3 from = vec3(0.0, 1.0, 0.0); // where it was struck
varying vec3 n;
void vertex() { n = NORMAL; }
void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	float bands = 0.75 + 0.25 * sin(n.y * 26.0 - TIME * 5.0);
	float hit = smoothstep(0.55, 1.0, dot(normalize(n), normalize(from))) * flash;
	ALBEDO = mix(vec3(1.0, 0.55, 0.12), vec3(1.0, 0.86, 0.5), rim) * (rim * 0.8 * bands + 0.03 + hit * 1.3);
	ALPHA = alpha * clamp(rim + 0.12 + hit, 0.0, 1.0);
}
"""

var lv: SliceLevel
var left := 0.0
var _k := 0.0 ## 0 gone, 1 full
var _names: Array[Label3D] = []
var _turn := 0.0
var _dome: ShaderMaterial
var _ring: ShaderMaterial
var _light: OmniLight3D
var _petals := 0.0
var _flash := 0.0


static var _shader: Shader

static func dome_mat() -> ShaderMaterial:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = DOME
	var m := ShaderMaterial.new()
	m.shader = _shader
	return m


func setup(level: SliceLevel) -> void:
	lv = level
	visible = false
	for i in 8:
		var l := SliceNameStone.word(110, 0.0044)
		add_child(l)
		_names.append(l)
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = WIDE + 0.12
	s.height = s.radius * 2.0
	m.mesh = s
	_dome = dome_mat()
	m.material_override = _dome
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position.y = 0.95
	add_child(m)
	var r := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2.ONE * (WIDE + 0.25) * 2.0
	r.mesh = q
	_ring = SliceFx.ring_mat(Color(1.0, 0.7, 0.25), 0.1)
	_ring.set_shader_parameter("thick", 0.07)
	r.material_override = _ring
	r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.position.y = 0.09
	add_child(r)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.75, 0.38)
	_light.omni_range = 7.0
	_light.position.y = 1.6
	add_child(_light)


func raise(secs: float) -> void:
	left = secs
	visible = true
	_flash = 1.0
	lv.audio.play("conch", -7.0, 0.0)
	lv.audio.play("bell", -5.0, 0.0)
	SliceFx.burst(lv, lv.hero.position + Vector3(0, 0.4, 0), "gold", Vector3.UP, 1.2)
	lv.kick(0.08)


func lower() -> void:
	left = 0.0
	_k = 0.0
	visible = false


## A bolt at p: does the name catch it?
func catch_(p: Vector3) -> bool:
	var chest := lv.hero.global_position + Vector3(0, 0.95, 0)
	if p.distance_to(chest) > WIDE + 0.35:
		return false
	SliceFx.burst(lv, p + Vector3(0, 0.5, 0), "blessing", Vector3.UP, 1.0)
	SliceFx.burst(lv, p, "gold", Vector3.UP, 0.5)
	lv.audio.play_at("bell", p, -5.0, 1.5)
	struck(p)
	return true


func struck(from: Vector3) -> void:
	lv.styles.bhakta.answer(from)
	_flash = 1.0
	_dome.set_shader_parameter("from", from - lv.hero.global_position - Vector3(0, 0.95, 0))


func tick(dt: float) -> void:
	if left <= 0.0 and _k <= 0.0:
		visible = false
		return
	left = maxf(0.0, left - dt)
	_k = move_toward(_k, 1.0 if left > 0.0 else 0.0, dt * 4.0)
	_flash = maxf(0.0, _flash - dt * 3.0)
	global_position = lv.hero.global_position
	_turn += dt * 1.5
	var a := _k * (1.0 if left > 1.2 or left <= 0.0 else 0.6 + 0.4 * sin(left * 18.0)) # trembles before it goes
	for i in _names.size():
		var w := _turn + TAU * i / _names.size()
		var l := _names[i]
		l.visible = SliceDevotion.rama_known # before that only the still light
		l.position = Vector3(cos(w), 0, sin(w)) * WIDE * lerpf(0.3, 1.0, _k) + Vector3(0, 0.95 + 0.16 * sin(w * 2.0 + _turn), 0)
		l.modulate = Color(1.0, 0.4 + 0.15 * _flash, 0.02, a) # saffron: anything brighter turns white on pale ground
		l.outline_modulate = Color(0.24, 0.04, 0.0, 0.9 * a)
	_dome.set_shader_parameter("alpha", a * 0.8)
	_dome.set_shader_parameter("flash", _flash)
	_ring.set_shader_parameter("alpha", a * 0.8)
	_light.light_energy = 1.7 * a + 3.0 * _flash
	_petals -= dt
	if _petals <= 0.0 and left > 0.0:
		_petals = 0.7
		SliceFx.burst(lv, global_position + Vector3(0, 2.6, 0), "blessing", Vector3.DOWN, 0.5)
