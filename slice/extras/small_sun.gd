extends SliceExtra
## Surya's first step: a small sun he carries, or leaves behind, never both. One press leaves it hanging where he
## stands, the next calls it back to him in a straight line. Its light reaches R metres: stone lotuses open in it
## ("rows"), what lives in the dark stands still in it (dark_ones.gd), and his people walk only where it shines (party.gd).
## (rows with "strong": true only stir in it; they want the long ray, long_ray.gd)
##   rows: {"from": [x, z], "to": [x, z], "high": height of the edge, "deep": metres of stem, "gap": from middle to middle}

const R := 7.0
const HANGS := 1.9 ## metres above the ground
const FAST := 24.0
signal passed(from: Vector3, to: Vector3) ## it flies: from here to there in this moment
signal left(at: Vector3)

var how := "none" ## none, hand, left, home (it flies back to him), hands (somebody else holds it: long_ray.gd)
var at := Vector3.ZERO
var lotuses: Array[StoneLotus] = []
var rows: Array = [] ## the same, row by row
var reach := R
var _s := {}
var _pressed := -1.0
var _orb: MeshInstance3D
var _core: ShaderMaterial
var _pop := 0.0
var _motes: GPUParticles3D

const ORB := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable;
uniform float k = 1.0;
void vertex() { // it always turns its face to the camera
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float boil = texture(noise, p * 0.55 + vec2(TIME * 0.05, -TIME * 0.035)).r;
	float body = 1.0 - smoothstep(0.24, 0.275, r);
	vec3 c = mix(vec3(1.0, 0.72, 0.28), vec3(1.0, 0.95, 0.80), smoothstep(0.27, 0.0, r)) * (0.85 + 0.6 * boil);
	float ray = texture(noise, vec2(a * 0.6366 + TIME * 0.02, r * 0.25 - TIME * 0.06)).r;
	float corona = smoothstep(1.0, 0.24, r);
	corona = corona * corona * corona * (0.35 + 1.1 * ray * ray);
	ALBEDO = c * body * 1.8 + vec3(1.0, 0.58, 0.18) * corona * (1.0 - body) * 1.3;
	ALPHA = clamp(k, 0.0, 1.0);
}
"""


func first() -> Dictionary:
	return {"rows": [], "given": [], "reach": R}


func begin() -> void:
	reach = float(d.reach)
	for r: Dictionary in d.rows:
		var a := Vector2(r.from[0], r.from[1])
		var b := Vector2(r.to[0], r.to[1])
		var n := maxi(roundi(a.distance_to(b) / float(r.get("gap", 2.75))), 1)
		var line: Array = []
		for i in n + 1:
			var p := a.lerp(b, float(i) / n)
			var l := StoneLotus.new()
			add_child(l)
			l.top_level = true
			l.setup(lv, Vector3(p.x, r.high, p.y), float(r.get("deep", 12.0)) + 1.0, i * 0.5)
			l.strong = r.get("strong", false)
			lotuses.append(l)
			line.append(l)
		rows.append(line)
	_s = SliceGlory.sun(self, global_position, 1.0, 0.0, reach + 3.5)
	_s.disc.queue_free()
	_s.node.top_level = true
	var sh := Shader.new()
	sh.code = ORB
	_core = ShaderMaterial.new()
	_core.shader = sh
	_core.set_shader_parameter("noise", SliceArena._smoke())
	_orb = SliceGlory.put(_s.node, SliceGlory.quad(1.7), _core)
	_orb.extra_cull_margin = 2.0
	var l: OmniLight3D = _s.light
	l.shadow_enabled = true
	l.light_color = Color(1.0, 0.80, 0.52)
	l.omni_attenuation = 0.85
	l.light_volumetric_fog_energy = 2.4
	_s.node.visible = false


## Now it is his (a talk, a step of the story).
func give() -> void:
	if how == "none":
		how = "hand"
		at = _hand()
		_pop = 1.0


func shines() -> bool:
	return how != "none"


func lit(p: Vector3, more := 0.0) -> bool:
	return shines() and at.distance_to(p + Vector3(0, 1.0, 0)) < reach + more


func _hand() -> Vector3:
	var h := lv.hero
	var side := h.forward().cross(Vector3.UP)
	return h.position + Vector3(0, 2.15 + 0.06 * sin(lv.elapsed * 2.1), 0) + side * 0.5 - h.forward() * 0.2


func own_power(h: SliceHero, _dt: float) -> bool:
	if not shines():
		return false
	if Input.is_action_just_pressed("s_gift") and lv.elapsed > _pressed + 0.12:
		_pressed = lv.elapsed
		press(h)
	return true


func press(h: SliceHero) -> void:
	match how:
		"hand":
			var ray := other("long_ray")
			if ray and ray.takes(h):
				how = "hands"
				return
			leave(h.position + Vector3(0, HANGS, 0))
		"left", "hands":
			call_back()


func leave(p: Vector3) -> void:
	how = "left"
	at = p
	_pop = 1.0
	lv.audio.play_at("bell", p, -10.0, 1.5)
	left.emit(p)


func call_back() -> void:
	how = "home"
	lv.audio.play_at("ward", at, -8.0, 1.8)


func tick(dt: float) -> void:
	if how == "none" and not d.given.is_empty() and lv.story.holds(d.given):
		give()
	var was := at
	match how:
		"hand":
			at = at.lerp(_hand(), 1.0 - exp(-10.0 * dt))
		"home":
			at = at.move_toward(_hand(), FAST * dt)
			passed.emit(was, at)
			if at.distance_to(_hand()) < 0.6:
				how = "hand"
				_pop = 0.6
	_pop = maxf(_pop - dt * 2.2, 0.0)
	_s.node.visible = shines()
	if shines():
		_s.node.global_position = at
		var breath := 1.0 + 0.03 * sin(lv.elapsed * 3.1) + 0.02 * sin(lv.elapsed * 7.7)
		_s.light.light_energy = (3.6 + 3.0 * _pop) * breath
		_orb.scale = Vector3.ONE * ((0.85 if how == "hand" else 1.1) + 0.6 * _pop)
	var ray := other("long_ray")
	for l in lotuses:
		var by_ray: bool = ray != null and ray.lit(l.position)
		var by_me := lit(l.position)
		l.tick(dt, by_ray or by_me and not l.strong, by_me)


func again() -> void:
	if lv.extras.any(func(x): return x.has_method("stays") and x.stays()):
		return
	if shines():
		how = "hand"
		at = _hand()


func memory() -> Dictionary:
	return {"on": on, "has": shines()}


func recall(m: Dictionary) -> void:
	super.recall(m)
	if m.get("has", false):
		give()


func stands_open() -> void:
	for l in lotuses:
		l.box.y1 = l._top + 0.04
		l.box.y0 = -100.0
