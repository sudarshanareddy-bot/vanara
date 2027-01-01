class_name SliceGuide
extends Node3D
## Leads the player by the hand: which button to hold or press right now (large, with a ring that fills), the steps of what
## he has to do as a short list under the goal, and the place to stand as a bright ring on the ground. Any step, extra or
## boss uses it as `lv.guide`. Everything is said again every frame by whoever wants it on the screen; what nobody
## says any more is gone by itself, so nothing can be left standing.
##   lv.guide.hold("s_interact", "Keep your foot on the floor", filled)   the button to HOLD; filled 0 to 1 while he holds it
##   lv.guide.press("s_interact", "Stamp on the golden peak")             the button to press now
##   lv.guide.steps(["Hide behind the wall", "Run", ...], 1)              the list; the number is the one he is at (0 is the first)
##   lv.guide.spot(place, 1.2, "Stand here")                              the place; the ring turns green when he stands in it, and the
##                                                                        goal's sign stands over it (objectives.gd); beside = true: not
## The rule for a new mechanic: all of it the first time, one new line the second time, nothing but the button after that.

const STAYS := 2 ## frames a word lives without being said again

var lv: SliceLevel
var ask := {} ## {"button", "words", "hold", "k", "down"}: for hud.gd
var list: Array = []
var at_step := 0
var till_step := 0
var fresh := 0.0 ## a step has just been done: the next one glows
var place := Vector3.INF
var reach := 1.0
var words := "" ## over the place
var aside := false ## the ring is an offer beside the goal: the goal's sign stays where it is
var of := "" ## the step (its id) whose own file gave the list; "": an extra or a boss
var kept := false ## there was a list when the game was paused: the pause page shows all of it
var _turn := 0 ## of several lines that are his business at once, the one on the screen
var _turn_t := 0.0
var _asked := -9
var _listed := -9
var _own := -9 ## when an extra or a boss last said its own list
var _placed := -9
var _ring: MeshInstance3D
var _paint: ShaderMaterial
var _in := 0.0
var _shows := 0.0
var _t := 0.0

const RING := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
uniform float in_it = 0.0;
uniform float shows = 0.0;
uniform float t = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	float a = atan(p.y, p.x);
	float edge = smoothstep(0.78, 0.84, d) * smoothstep(0.98, 0.92, d);
	float petals = smoothstep(0.62, 0.66, d) * smoothstep(0.80, 0.70, d) * smoothstep(0.1, 0.5, sin(a * 12.0 + t * 0.8));
	float run = fract(t * 0.6);
	float wave = smoothstep(0.10, 0.0, abs(d - (1.0 - run) * 0.8)) * run * (1.0 - in_it);
	vec3 gold = vec3(1.9, 1.15, 0.28);
	vec3 green = vec3(0.55, 1.7, 0.45);
	ALBEDO = mix(gold, green, in_it);
	ALPHA = clamp(edge + petals * 0.8 + wave * 0.6 + smoothstep(0.95, 0.0, d) * 0.16, 0.0, 0.95) * shows;
}
"""


func setup(level: SliceLevel) -> void:
	lv = level
	_ring = MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(2, 2)
	_ring.mesh = q
	_paint = ShaderMaterial.new()
	_paint.shader = Shader.new()
	_paint.shader.code = RING
	_ring.material_override = _paint
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.set_meta("hangs", true)
	_ring.visible = false
	add_child(_ring)


# ------------------------------------------------------------------ what others say, every frame
func hold(button: String, what: String, filled := 0.0) -> void:
	_say(button, what, true, filled)


func press(button: String, what: String) -> void:
	_say(button, what, false, 0.0)


func _say(button: String, what: String, long: bool, k: float) -> void:
	_asked = Engine.get_process_frames()
	ask = {"button": button, "words": what, "hold": long, "k": clampf(k, 0.0, 1.0), "down": Input.is_action_pressed(button)}
	lv.tip = ("Hold [%s]  %s" if long else "[%s]  %s") % [button, what] # the small line's place: hud.gd draws the large one instead


## soft: the lines of a step's own file ("how", tasks/task.gd); whatever an extra or a boss says itself comes before them.
## till: the last line that is lit with it (several may be his business at once).
func steps(lines: Array, now: int, soft := false, till := -1) -> void:
	if soft and _own >= Engine.get_process_frames() - STAYS:
		return
	if not soft:
		_own = Engine.get_process_frames()
		of = ""
	if _listed < Engine.get_process_frames() - STAYS or list != lines or now != at_step:
		fresh = 1.0
		_turn = 0
		_turn_t = 0.0
	_listed = Engine.get_process_frames()
	list = lines
	at_step = now
	till_step = maxi(now, till)


## p: on the ground or on a roof. Says whether he stands in it.
func spot(p: Vector3, r := 1.2, what := "", beside := false) -> bool:
	aside = beside
	_placed = Engine.get_process_frames()
	if place != p:
		_shows = 0.0
	place = p
	reach = r
	words = what
	return stands()


func stands() -> bool:
	var h := lv.hero.position
	return place != Vector3.INF and Vector2(h.x - place.x, h.z - place.z).length() < reach and absf(h.y - place.y) < 1.2


# ------------------------------------------------------------------ for the screen
func asks() -> bool:
	return _asked >= Engine.get_process_frames() - STAYS


func lists() -> bool:
	return _listed >= Engine.get_process_frames() - STAYS


## The one line that stands on the screen. Where several belong together they take turns, each long enough to be read.
func line() -> int:
	return clampi(at_step + _turn, 0, maxi(0, list.size() - 1))


func marks() -> bool:
	return _placed >= Engine.get_process_frames() - STAYS


func _process(dt: float) -> void:
	var real := dt / maxf(Engine.time_scale, 0.01)
	_t += real
	fresh = maxf(0.0, fresh - real * 0.7)
	kept = lists()
	if kept and till_step > at_step and not list.is_empty():
		_turn_t += real
		if _turn_t > 3.0 + 0.06 * str(list[line()]).length():
			_turn_t = 0.0
			_turn = (_turn + 1) % (mini(till_step, list.size() - 1) - at_step + 1)
	_shows = move_toward(_shows, 1.0 if marks() and not lv.in_scene() else 0.0, real * 4.0)
	_ring.visible = _shows > 0.0
	if not _ring.visible:
		place = Vector3.INF if not marks() else place
		return
	_in = move_toward(_in, 1.0 if stands() else 0.0, real * 6.0)
	_ring.global_position = place + Vector3(0, 0.06, 0)
	_ring.scale = Vector3.ONE * reach
	_paint.set_shader_parameter("in_it", _in)
	_paint.set_shader_parameter("shows", _shows)
	_paint.set_shader_parameter("t", _t)
