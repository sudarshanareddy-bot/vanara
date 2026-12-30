extends SliceExtra
## Matanga's curse on Vali's son: on earth and bare rock stone creeps up his feet. Trees, perches, carved stone and
## water carry him. A blow that lands holds the stone where it is, a clean parry shakes it off. "until": facts that end it.

const SLOW := 2.0 ## seconds until he is slow,
const STUCK := 5.0 ## and until he cannot move
const GREY := """
shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_never;
uniform float up = 0.0; // metres of him that are stone
uniform float ground = 0.0;
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 at;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 c = texture(rock, vec2(at.x + at.z, at.y) * 0.9).rgb;
	float rough = (c.g - 0.4) * 0.35; // it does not climb in a straight line
	float y = at.y - ground + rough;
	ALBEDO = mix(c * 0.9, vec3(1.0, 0.72, 0.3), smoothstep(up - 0.05, up, y) * 0.5);
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
	ALPHA = 1.0 - smoothstep(up - 0.02, up + 0.01, y);
}
"""
var stone := 0.0 ## seconds he has stood on forbidden ground
var _safe := Vector3.INF
var _held := 0.0
var _seen := 0.0 ## how high the stone is drawn, a little behind the truth
var _skin: ShaderMaterial
var _told := false
var asleep := false ## for the walking robot, who knows nothing of trees (tests/walk_tests.gd)


func first() -> Dictionary:
	return {"until": [], "costs": 10.0}


func begin() -> void:
	if lv.hero.parry:
		lv.hero.parry.met.connect(func(_foe, clean): if clean: stone = 0.0)


## The stone lies over him as a second skin, from the soles up.
func _show(dt: float) -> void:
	var was := _seen
	_seen = move_toward(_seen, stone / STUCK * 1.9, dt * (1.2 if stone / STUCK * 1.9 > _seen else 5.0))
	if was == 0.0 and _seen == 0.0:
		return
	if _skin == null:
		_skin = ShaderMaterial.new()
		_skin.shader = Shader.new()
		_skin.shader.code = GREY
		_skin.set_shader_parameter("rock", load("res://slice/assets/env/granite/rock_boulder_dry_diff_1k.jpg"))
	_skin.set_shader_parameter("up", _seen)
	_skin.set_shader_parameter("ground", lv.hero.position.y)
	if (was == 0.0) != (_seen == 0.0):
		for m in lv.hero.meshes:
			if is_instance_valid(m):
				var last: Material = m.material_overlay
				if last == null:
					m.material_overlay = _skin
				elif last == _skin:
					m.material_overlay = null
				else:
					last.next_pass = _skin if _seen > 0.0 else null


func bites() -> bool:
	if asleep:
		return false
	if not d.until.is_empty() and lv.story.holds(d.until):
		return false
	if lv.extras.any(func(x): return x.has_method("carries") and x.carries(lv.hero.position)): # washed ground
		return false
	var m: SliceMover = lv.hero.mover
	return m.state == "ground" and m.floor_kind == "land" or m.state in ["wall", "cliff"] and m.floor_kind == "land"


func struck(_h: SliceHero, _c: Dictionary) -> void:
	_held = 0.6


func again() -> void:
	stone = 0.0


func tick(dt: float) -> void:
	var m: SliceMover = lv.hero.mover
	_held = maxf(_held - dt, 0.0)
	if bites() or m.state == "air" and stone > 0.0:
		stone += dt if _held <= 0.0 else 0.0
	else:
		if m.state == "ground" or m.perch:
			_safe = lv.hero.position
		stone = 0.0
	_show(dt)
	m.heavy = clampf((stone - SLOW) / (STUCK - SLOW), 0.0, 1.0) * 0.75
	if stone > SLOW and not _told:
		_told = true
		lv.hud.toast("The ground turns you to stone. Trees and carved stone carry you")
		lv.audio.play_at("slam", lv.hero.position, -10.0, 0.6)
	if stone > STUCK and _safe != Vector3.INF:
		stone = 0.0
		lv.hero.hp = maxf(lv.hero.hp - float(d.costs), 1.0)
		lv.stand_at(_safe)
