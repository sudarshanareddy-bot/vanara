extends SliceExtra
## Rakshasas who fight as shadows ("groups": the steps they belong to). In the dark a blow goes through them like smoke;
## where light falls on them, of the small sun or better of the long ray, they have a body, and keep it for a moment
## longer. In the ray itself they stagger, so a mirror turned at the right time is worth more than any blow.

const HOLDS := 12.0 ## seconds he stays solid when the light is gone
const NEAR := 2.6 ## metres beside the ray where its light still finds him
const SHADE := """
shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, shadows_disabled, ambient_light_disabled, specular_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX += NORMAL * 0.03 * sin(wp.y * 7.0 + TIME * 5.0);
}
void fragment() {
	float n = texture(noise, wp.xy * 0.5 + vec2(wp.z * 0.4, -TIME * 0.35)).r;
	float rim = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.2);
	ALBEDO = vec3(0.004, 0.004, 0.010);
	EMISSION = vec3(0.16, 0.10, 0.42) * rim * (0.35 + 0.9 * n);
	ALPHA = clamp(0.62 + 0.45 * rim - 0.35 * smoothstep(0.35, 0.75, n), 0.25, 1.0);
}
"""

var _mat: ShaderMaterial
var _all := {} ## demon -> {t: seconds he still has a body, ray: seconds in the ray}
var _said := 0.0


func first() -> Dictionary:
	return {"groups": []}


func begin() -> void:
	_mat = ShaderMaterial.new()
	_mat.shader = Shader.new()
	_mat.shader.code = SHADE
	_mat.set_shader_parameter("noise", SliceRakshasa.noise())


func tick(dt: float) -> void:
	_said = maxf(_said - dt, 0.0)
	var sun := other("small_sun")
	var ray := other("long_ray")
	for one in lv.demons:
		if not is_instance_valid(one) or not one.group in d.groups:
			continue
		var x: SliceDemon = one
		if x.dead:
			if x.get_meta("shade", false):
				_flesh(x, true)
			continue
		if not _all.has(x):
			_all[x] = {"t": 0.0, "ray": 0.0}
			_flesh(x, false)
		var q: Dictionary = _all[x]
		var in_ray: bool = ray != null and ray.lit(x.position)
		if in_ray or ray != null and ray.lit(x.position, NEAR) or sun != null and sun.lit(x.position, -1.0):
			q.t = HOLDS
		else:
			q.t -= dt
		if (q.t > 0.0) == bool(x.get_meta("shade", false)):
			_flesh(x, q.t > 0.0)
		q.ray = q.ray + dt if in_ray else 0.0
		if q.ray > 0.15 and not x.get_meta("dazzled", false):
			x.set_meta("dazzled", true)
			x.daze(1.8)
			SliceBits.of(lv).throw("glow", 16, x.position + Vector3(0, 1.2, 0), {"spread": 180.0, "speed": [0.5, 2.2], "round": 0.4, "high": 0.8, "fall": -0.6, "life": [0.4, 1.1], "size": [0.03, 0.07], "colours": [Color(3.0, 2.0, 0.7)]})
		elif not in_ray and q.t <= 0.0:
			x.set_meta("dazzled", false)
	for x in _all.keys():
		if not is_instance_valid(x):
			_all.erase(x)


func _flesh(x: SliceDemon, yes: bool) -> void:
	x.set_meta("shade", not yes)
	for m in x.meshes:
		if is_instance_valid(m):
			m.material_override = null if yes else _mat
	if x.is_inside_tree():
		SliceFx.burst(lv, x.global_position + Vector3(0, 1.0, 0), "dust", Vector3.UP, 0.4)
		lv.audio.play_at("ward", x.global_position, -16.0, 1.4 if yes else 0.7)


func struck(h: SliceHero, _c: Dictionary) -> void:
	for x in _all: # no type here: one who is gone already may still stand in the list
		if is_instance_valid(x) and not x.dead and x.get_meta("shade", false) and h.position.distance_to(x.position) < 2.8:
			SliceBits.of(lv).throw("puff", 8, x.position + Vector3(0, 1.1, 0), {"spread": 120.0, "speed": [0.6, 1.8], "round": 0.4, "high": 0.6, "fall": -0.3, "life": [0.4, 0.9], "size": [0.2, 0.5], "colours": [Color(0.05, 0.04, 0.12)], "thick": 0.7})
			if _said <= 0.0: # one sentence, the first time the mace goes through one
				_said = 60.0
				lv.hud.say("Angada", "There's nothing there! It went straight through him.", 3.5, h)
			return
