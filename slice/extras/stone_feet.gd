extends SliceExtra
## Matanga's curse on Vali's son: on earth and bare rock stone creeps up his feet. Trees, perches, carved stone and
## water carry him. A blow that lands holds the stone where it is, a clean parry shakes it off. "until": facts that end it.

const SLOW := 1.0 ## seconds until he is slow,
const STUCK := 3.0 ## and until he cannot move
const GREY := """
shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_never;
uniform float up = 0.0;
varying float y;
uniform float ground = 0.0;
void vertex() { y = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y; VERTEX += NORMAL * 0.012; }
void fragment() { ALBEDO = vec3(0.46, 0.44, 0.41); ROUGHNESS = 1.0; ALPHA = 1.0 - smoothstep(up - 0.08, up, y - ground); }
"""
var stone := 0.0 ## seconds he has stood on forbidden ground
var _safe := Vector3.INF
var _held := 0.0


func first() -> Dictionary:
	return {"until": [], "costs": 10.0}


func begin() -> void:
	if lv.hero.parry:
		lv.hero.parry.met.connect(func(_foe, clean): if clean: stone = 0.0)


func bites() -> bool:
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
	if stone > STUCK and _safe != Vector3.INF:
		stone = 0.0
		lv.hero.hp = maxf(lv.hero.hp - float(d.costs), 1.0)
		lv.stand_at(_safe)
