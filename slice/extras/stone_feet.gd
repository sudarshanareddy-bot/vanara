extends SliceExtra
## Matanga's curse on Vali's son: on earth and bare rock stone creeps up his legs and makes them heavy. Trees, perches, carved
## stone and water carry him, and there it crumbles at once. A leap cracks a part of it, a blow that lands holds it where it
## is, a clean parry shakes all of it off. It only slows him: it never moves him, hurts him or holds him fast (Reddy, 30 December:
## he was set back every few seconds and could not get anywhere; tools/check.sh thrown:<level id>). "until": facts that end it. "free": [[x, z, radius], ...] ground outside the curse.

const FREE := 1.0 ## seconds before it weighs anything,
const FULL := 6.0 ## and until it is at its worst
const SLOWEST := 0.45 ## his pace then
const CRUMBLES := 9.0 ## how much quicker it goes than it came
const GREY := """
shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_never;
uniform float up = 0.0;
uniform float ground = 0.0;
varying vec3 p;
float hash(vec3 q) { return fract(sin(dot(q, vec3(12.9, 78.2, 37.7))) * 43758.5); }
void vertex() { p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 q = floor(p * 26.0);
	float rough = hash(vec3(q.xz, 1.0)) * 0.10;
	float grain = 0.82 + 0.30 * hash(q);
	ALBEDO = vec3(0.47, 0.45, 0.42) * grain;
	ROUGHNESS = 1.0;
	ALPHA = 0.94 * (1.0 - smoothstep(up - 0.05, up, p.y - ground + rough));
}
"""
static var _mat: ShaderMaterial
var stone := 0.0 ## seconds of it on him, up to FULL
var _held := 0.0
var _told := false
var _flew := false
var _worn := false ## the grey lies on his body


func first() -> Dictionary:
	return {"until": [], "free": [], "tells": "This ground turns him to stone. Trees and carved stone carry him"}


func begin() -> void:
	if lv.hero.parry:
		lv.hero.parry.met.connect(func(_foe, clean): if clean: _cracks(); stone = 0.0)


func bites() -> bool:
	if not d.until.is_empty() and lv.story.holds(d.until):
		return false
	if d.free.any(func(q): return Vector2(lv.hero.position.x - q[0], lv.hero.position.z - q[1]).length() < q[2]): # before the border
		return false
	if lv.extras.any(func(x): return x.has_method("carries") and x.carries(lv.hero.position)): # washed ground
		return false
	var m: SliceMover = lv.hero.mover
	return m.state == "ground" and m.floor_kind == "land" or m.state in ["wall", "cliff"] and m.floor_kind == "land"


func struck(_h: SliceHero, _c: Dictionary) -> void:
	_held = 0.6


func again() -> void:
	stone = 0.0


## How fast his feet still are.
func pace() -> float:
	return lerpf(1.0, SLOWEST, clampf((stone - FREE) / (FULL - FREE), 0.0, 1.0))


func tick(dt: float) -> void:
	if not lv.story.talk.is_empty(): # the curse waits while somebody speaks
		return
	var m: SliceMover = lv.hero.mover
	_held = maxf(_held - dt, 0.0)
	var flies: bool = m.state in ["air", "vault"]
	if flies and not _flew and stone > FULL * 0.5: # the leap cracks it
		stone -= 1.6
		_cracks()
	_flew = flies
	if bites():
		if _held <= 0.0:
			stone = minf(stone + dt, FULL)
	elif not flies or m.state == "vault":
		if stone > 2.0:
			_cracks()
		stone = maxf(stone - dt * CRUMBLES, 0.0)
	if stone > FREE and not _told:
		_told = true
		if d.tells != "":
			lv.hud.toast(d.tells)
	lv.hero.stone_pace = pace()
	_paint()


func _exit_tree() -> void:
	if lv and is_instance_valid(lv.hero):
		lv.hero.stone_pace = 1.0


var _dust := 0.0

func _cracks() -> void:
	if stone < 0.8 or lv.elapsed - _dust < 0.3:
		return
	_dust = lv.elapsed
	lv.audio.play_at("click", lv.hero.position, 0.0, 0.5)
	SliceBits.of(lv).throw("shard", 12, lv.hero.position + Vector3(0, 0.5, 0), {"spread": 80.0, "speed": [1.0, 3.0], "round": 0.8, "fall": 12.0, "life": [0.4, 0.8], "size": [0.04, 0.12], "colours": [Color(0.5, 0.48, 0.45), Color(0.38, 0.36, 0.34)]})


## Stone on his legs, as high as it has crept: soles to hips.
func _paint() -> void:
	var show_ := stone > 0.05
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = Shader.new()
		_mat.shader.code = GREY
	if show_:
		_mat.set_shader_parameter("up", 1.05 * stone / FULL)
		_mat.set_shader_parameter("ground", lv.hero.position.y)
	if show_ == _worn:
		return
	_worn = show_
	for q: MeshInstance3D in lv.hero.find_children("*", "MeshInstance3D", true, false):
		if q.skin == null: # only his body, not what he holds
			continue
		var over: Material = q.material_overlay
		if over == null or over == _mat:
			q.material_overlay = _mat if show_ else null
		elif over.next_pass == null or over.next_pass == _mat:
			over.next_pass = _mat if show_ else null
