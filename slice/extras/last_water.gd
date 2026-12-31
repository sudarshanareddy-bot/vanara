extends SliceExtra
## The last mouthful of water, held up to the rising sun as his father did every morning. Before the sun is over the
## hills nothing happens: he has to wait for it. Then Surya speaks, and gives him the small sun (small_sun.gd).

const Flag := preload("res://slice/extras/flag.gd")
var _t := 0.0
var _pour := -1.0
var _thread: MeshInstance3D
var _mat: ShaderMaterial
var _said := 0.0
var _early := 0
var _line := 0
var _next := 0.0
const TALK := [["Surya", "Your father did that every day of his life. He was never late.", 5.2],
	["Angada", "You're Sugriva's father.", 3.0],
	["Surya", "I am. And still you gave me your last water.", 4.4],
	["Angada", "They need light in there. It isn't for me.", 3.8],
	["Surya", "Then hold out your hands. It will show you things as they are, Angada. You will not like all of them.", 6.6]]


func first() -> Dictionary:
	return {"after": [], "secs": 14.0, "up": "sun_up", "r": 4.0, "lines": []}


func begin() -> void:
	_mat = ShaderMaterial.new()
	_mat.shader = Shader.new()
	_mat.shader.code = """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled;
uniform float k = 0.0;
void vertex() { VERTEX.x += 0.02 * sin(UV.y * 9.0 + TIME * 14.0) * UV.y; }
void fragment() {
	float s = fract(UV.y * 5.0 - TIME * 3.0);
	float end = smoothstep(k * 0.80, k * 0.80 - 0.25, UV.y); // it never reaches the ground
	ALBEDO = vec3(1.0, 0.72, 0.28) * (1.2 + 1.6 * s * s);
	ALPHA = end * (1.0 - smoothstep(0.2, 0.5, abs(UV.x - 0.5)));
}
"""
	var q := QuadMesh.new()
	q.size = Vector2(0.09, 1.5)
	_thread = MeshInstance3D.new()
	_thread.mesh = q
	_thread.material_override = _mat
	_thread.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_thread.top_level = true
	_thread.visible = false
	add_child(_thread)


func tick(dt: float) -> void:
	if on or not d.after.is_empty() and not lv.story.holds(d.after):
		return
	_t += dt
	_said = maxf(_said - dt, 0.0)
	if _t > float(d.secs):
		Flag.raise(lv, d.up) # the sky follows this flag ("sky" in the level's file)
	var h := lv.hero
	if _pour >= 0.0:
		_pour += dt
		_mat.set_shader_parameter("k", smoothstep(0.0, 0.8, _pour) * 1.3)
		if _pour > 2.6 and _line <= TALK.size(): # Surya answers, before he gives
			_thread.visible = false
			_next -= dt
			if _next <= 0.0:
				if _line < TALK.size():
					lv.hud.say(TALK[_line][0], TALK[_line][1], TALK[_line][2])
					_next = TALK[_line][2] + 0.3
				_line += 1
			return
		if _pour > 2.6:
			var sun := other("small_sun")
			if sun:
				sun.give()
			lv.audio.play_at("bell", h.position, 0.0, 0.8)
			finish()
		return
	if h.position.distance_to(global_position) > float(d.r) or not h.mover.grounded():
		return
	lv.tip = "[s_interact]  Pour out the last water"
	if not Input.is_action_just_pressed("s_interact") or _said > 0.0:
		return
	h.facing = deg_to_rad(float(d.get("yaw", 45.0)))
	if _t < float(d.secs) + 6.0: # the light needs a moment to come over the hills
		_early += 1
		_said = 5.0
		lv.hud.say("Angada", "Not yet. The sun has to see it." if _early == 1 else "He always waited until it was over the hills.", 4.0)
		return
	h.play_action("Spell_Simple_Shoot", 0.45, 0.2)
	_pour = 0.0
	_thread.visible = true
	_thread.global_position = h.position + h.forward() * 0.75 + Vector3(0, 0.75, 0)
	_thread.global_rotation.y = deg_to_rad(225.0)


func sign_at() -> Vector3:
	return global_position
