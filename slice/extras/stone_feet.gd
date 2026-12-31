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
// Colours here are "linear": far darker numbers than they look. 0.47 grey came out as white cloth in the sun.
uniform float up = 0.0; // how high it has crept, metres above his soles
uniform vec3 here; // where he stands
uniform float turn = 0.0; // which way he faces
uniform float gone = 0.0; // 0 to 1: the share of the pieces that has broken off
uniform float fine = 6.5; // pieces to the metre
varying vec3 p;
vec3 h3(vec3 q) {
	q = vec3(dot(q, vec3(127.1, 311.7, 74.7)), dot(q, vec3(269.5, 183.3, 246.1)), dot(q, vec3(113.5, 271.9, 124.6)));
	return fract(sin(q) * 43758.5);
}
float soft(vec3 q) {
	vec3 c = floor(q); vec3 f = fract(q); f = f * f * (3.0 - 2.0 * f);
	vec2 e = vec2(0.0, 1.0);
	return mix(mix(mix(h3(c).x, h3(c + e.yxx).x, f.x), mix(h3(c + e.xyx).x, h3(c + e.yyx).x, f.x), f.y),
		mix(mix(h3(c + e.xxy).x, h3(c + e.yxy).x, f.x), mix(h3(c + e.xyy).x, h3(c + e.yyy).x, f.x), f.y), f.z);
}
// The piece of stone here: x = how near the crack round it is, y = which piece.
vec2 piece(vec3 u) {
	vec3 c = floor(u); vec3 f = fract(u);
	float d1 = 8.0; float d2 = 8.0; float id = 0.0;
	for (int k = -1; k <= 1; k++) for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		vec3 g = vec3(float(i), float(j), float(k));
		vec3 o = h3(c + g);
		float l = length(g + o - f);
		if (l < d1) { d2 = d1; d1 = l; id = o.y; } else if (l < d2) { d2 = l; }
	}
	return vec2(d2 - d1, id);
}
void vertex() { p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	// Measured from him and turned with him: the pattern does not slide over his legs when he walks or turns.
	vec3 q = p - here;
	float h = q.y;
	q = vec3(q.x * cos(turn) - q.z * sin(turn), q.y, q.x * sin(turn) + q.z * cos(turn));
	vec3 u = q * fine;
	vec2 pc = piece(u);
	float big = soft(u * 0.4);
	float small = soft(u * 4.0);
	// Every piece ends at its own height: a jagged, broken edge where it creeps up.
	float edge = up - 0.17 * pc.y - 0.05 * big;
	if (h > edge || pc.y < gone) { discard; }
	vec3 rock = mix(vec3(0.15, 0.10, 0.058), vec3(0.08, 0.06, 0.04), big); // the hill's grey-brown rock
	rock *= (0.7 + 0.6 * pc.y) * (0.75 + 0.5 * small);
	float moss = smoothstep(0.66, 0.78, soft(u * 0.5 + 7.0)) * smoothstep(0.3, 0.6, small + pc.y * 0.4);
	rock = mix(rock, vec3(0.045, 0.085, 0.015), moss * 0.7);
	float crack = 1.0 - smoothstep(0.01, 0.055, pc.x);
	crack = max(crack, 1.0 - smoothstep(0.0, 0.025, edge - h)); // dark broken rim at the top
	rock = mix(rock, vec3(0.012, 0.009, 0.007), crack * 0.9);
	ALBEDO = rock;
	ROUGHNESS = 1.0;
	SPECULAR = 0.02;
	METALLIC = 0.0;
	NORMAL = normalize(NORMAL + vec3(dFdx(small), dFdy(small), 0.0) * 0.5);
}
"""
const ROCK := [Color(0.30, 0.265, 0.22), Color(0.20, 0.185, 0.165), Color(0.13, 0.12, 0.11)]
static var _mat: ShaderMaterial
var stone := 0.0 ## seconds of it on him, up to FULL
var _held := 0.0
var _told := false
var _shown := 0 ## how often he has been told in a fight what shakes it off; -1: he has done it
var _again := 0.0
var _flew := false
var _worn := false ## the stone lies on his body
var _top := 0.0 ## how high the stone that is still on him reaches, in seconds of it
var _gone := 0.0 ## share of its pieces that has fallen off
var _was := 0.0
var _seen := 0.0


func first() -> Dictionary:
	return {"until": [], "free": [], "tells": "This ground turns him to stone. Trees and carved stone carry him"}


func begin() -> void:
	if lv.hero.parry:
		lv.hero.parry.met.connect(func(_foe, clean): if clean: _shown = -1 if stone > FREE else _shown; _cracks(); stone = 0.0)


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
	_again -= dt
	if stone > FREE * 2.5 and _shown >= 0 and _shown < 3 and _again <= 0.0 and lv.demons.any(func(q): return is_instance_valid(q) and not q.dead and not q.unaware() and q.state != "dormant" and q.position.distance_to(lv.hero.position) < 8.0):
		_shown += 1
		_again = 25.0
		lv.hud.toast("The stone slows you. Parry at the last moment and it falls off  [s_parry]", true)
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
	SliceBits.of(lv).throw("shard", 12, lv.hero.position + Vector3(0, 0.5, 0), {"spread": 80.0, "speed": [1.0, 3.0], "round": 0.8, "fall": 12.0, "life": [0.4, 0.8], "size": [0.04, 0.12], "colours": ROCK})


var _fell := 0.0

## Pieces that drop off his legs while it crumbles.
func _falls() -> void:
	if lv.elapsed - _fell < 0.12:
		return
	_fell = lv.elapsed
	var high := 1.05 * _top / FULL
	SliceBits.of(lv).throw("shard", 3, lv.hero.position + Vector3(0, randf_range(0.1, maxf(high, 0.2)), 0), {"spread": 70.0, "speed": [0.4, 1.6], "round": 0.8, "fall": 12.0, "life": [0.4, 0.8], "size": [0.04, 0.1], "colours": ROCK})


## The graphics card needs two to three seconds to prepare this cracked stone, so it is done behind the loading page (warm.gd).
static func paint() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = Shader.new()
		_mat.shader.code = GREY
	return _mat


## Stone on his legs, as high as it has crept: soles to hips.
func _paint() -> void:
	var show_ := stone > 0.05
	paint()
	# It creeps up as one skin; it leaves in pieces: the edge stays where it was and piece after piece drops out.
	var dt: float = clampf(lv.elapsed - _seen, 0.0, 0.1)
	_seen = lv.elapsed
	if not show_:
		_top = 0.0
		_gone = 0.0
	elif stone >= _was:
		_gone = move_toward(_gone, 0.0, dt * 1.5)
		_top = stone if _top <= stone else move_toward(_top, stone, dt * 3.0)
	else:
		_gone = clampf(1.0 - stone / maxf(_top, 0.01), 0.0, 1.0)
		_falls()
	_was = stone
	if show_:
		_mat.set_shader_parameter("up", 1.05 * _top / FULL + 0.17 * minf(_top, 1.0))
		_mat.set_shader_parameter("gone", _gone)
		_mat.set_shader_parameter("here", lv.hero.position)
		_mat.set_shader_parameter("turn", lv.hero.rotation.y)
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
