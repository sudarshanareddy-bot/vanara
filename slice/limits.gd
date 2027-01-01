class_name SliceLimits
extends Control
## Which moves he has in a place, and the strip at the foot of the screen that shows them. A level's "limits":
##   {"at": [x, z], "half": [across, deep], "yaw", or "wide": radius, or neither: the whole level
##    "off": ["double", "dash", "climb", "trees", "power", "ledges" (no pulling himself up on an edge from outside a side view)], "why": "The stone is wet and smooth", "when": [facts], "until": [facts]}
## A camera area ("views") may have "off" and "why" too; it always takes climbing unless it says "climb": true.
## Nothing here knows who the player is. A dodge in a fight is never taken away.

const ALL := [["jump", "[s_jump]  Jump"], ["double", "[s_jump][s_jump]  Double jump"], ["dash", "[s_dodge]  Dash"], ["climb", "Climb"], ["trees", "Leap to a tree"], ["strike", "[s_attack]  Strike"], ["power", "[s_gift]  God's gift"]]
const FIRST := {"at": [], "half": [], "yaw": 0.0, "wide": 0.0, "off": [], "why": "", "when": [], "until": []}
const SECS := [6.0, 25.0] ## shown at least and at most, when he comes into such a place
const SHARE := 0.1 ## or while he crosses the first tenth of it
const SIZE := 21

var lv: SliceLevel
var off: Array = [] ## what he has not here, now
var why := ""
var alpha := 0.0
var _rules: Array = []
var _here: Array = []
var _left := 0.0 ## seconds the strip still stays
var _t := 0.0
var _in := Vector3.ZERO
var _long := 0.0
var _shake := 0.0
var _no := "" ## the move he has just tried in vain


func setup(level: SliceLevel) -> void:
	lv = level
	_rules = lv.plan.d.limits.map(func(q): return SlicePlan.filled(q, FIRST))
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


static func covers(q: Dictionary, p: Vector3) -> bool:
	if q.at.is_empty():
		return true
	var by := Vector2(p.x - q.at[0], p.z - q.at[1])
	if not q.half.is_empty():
		by = by.rotated(deg_to_rad(q.yaw)).abs()
		return by.x < q.half[0] and by.y < q.half[1]
	return by.length() < q.wide


## What is off at a place: for the search robot too, which asks about places he is not in.
func off_at(p: Vector3) -> Array:
	var out := []
	for q in _rules:
		if covers(q, p) and lv.story.holds(q.when) and (q.until.is_empty() or not lv.story.holds(q.until)):
			for m in q.off:
				if not m in out:
					out.append(m)
	return out


func has(move: String) -> bool:
	return not move in off


func tick(dt: float) -> void:
	if get_parent() == null and lv.hud:
		lv.hud.root.add_child(self)
		lv.tree_exiting.connect(queue_free)
	var h := lv.hero
	var here := _rules.filter(func(q): return covers(q, h.position) and lv.story.holds(q.when) and (q.until.is_empty() or not lv.story.holds(q.until)))
	var v: Dictionary = lv.views.now
	if not v.is_empty() and (lv.views.ties() or not v.get("off", []).is_empty()):
		here.append(v)
	off = []
	why = ""
	for q in here:
		for m in q.get("off", []):
			if not m in off:
				off.append(m)
		if why == "":
			why = q.get("why", "")
	if lv.views.ties() and not "climb" in off:
		off.append("climb")
	if "climb" in off and lv.rock_holds(h.position) > 0: # here he can, whatever holds elsewhere
		off.erase("climb")
	var m := h.mover
	m.no_double = "double" in off
	m.no_climb = "climb" in off # until now this was only shown on the strip: he climbed all the same
	m.no_haul = "ledges" in off and not lv.views.on_line() # inside a side view the puzzle's own steps are his
	m.no_trees = "trees" in off
	if here != _here:
		_here = here
		if not off.is_empty():
			_left = SECS[1]
			_t = 0.0
			_in = h.position
			var q: Dictionary = here[0]
			_long = 2.0 * maxf(q.half[0], q.half[1]) if not q.get("half", []).is_empty() else q.get("wide", 0.0) * 2.0 if q.get("wide", 0.0) > 0.0 else lv.plan.half.y * 2.0
		else:
			_left = 0.0
	var talks: bool = not lv.story.talk.is_empty() # the box of words stands there, and nobody learns moves while he listens
	var hud := lv.hud
	var taught: bool = hud != null and (hud.coach.shown in SliceCoach.FIGHT or hud._eye > 0.05 or hud._prompt_k > 0.0 or lv.guide.asks()) # the foot of the screen holds one thing at a time
	if hud != null and hud.coach.shown != "" and alpha <= 0.0 or lv.gifts and lv.gifts.news and lv.gifts.news.up():
		taught = true
	if not talks and not taught:
		_t += dt
		_left -= dt
	if _t > SECS[0] and _left > 0.6 and h.position.distance_to(_in) > _long * SHARE:
		_left = 0.6
	if m.refused != "":
		tried(m.refused)
		m.refused = ""
	_shake = maxf(0.0, _shake - dt)
	alpha = move_toward(alpha, 1.0 if _left > 0.0 and not talks and not h.mounted and not taught and not lv.in_scene() and lv.stage != "won" else 0.0, dt * 3.0)
	if alpha > 0.0 or visible:
		visible = alpha > 0.0
		queue_redraw()


## He tried a move that he has not here: the strip comes back for a moment, and that move shivers.
func tried(move: String) -> void:
	_no = move
	if _shake <= 0.0:
		SliceKeys.feel("no") if SliceKeys.FEEL.has("no") else null
		lv.audio.play("click", -14.0)
	_shake = 0.35
	_left = maxf(_left, 3.0)
	_t = SECS[0] - 3.0
	_in = lv.hero.position


## May he dash now? In a fight always.
func dash() -> bool:
	if has("dash") or lv.demons.any(func(e): return is_instance_valid(e) and not e.dead and e.state != "dormant" and e.position.distance_to(lv.hero.position) < 14.0 and e.state != "guard"):
		return true
	tried("dash")
	return false


func power() -> bool:
	if has("power"):
		return true
	tried("power")
	return false


func _draw() -> void:
	if lv.hero.laden: # somebody lies in his arms: no strip under this
		return
	if alpha <= 0.0:
		return
	var f := SliceUi.body_font()
	var mine := []
	for q in ALL:
		if q[0] == "strike" and has("strike"):
			continue
		if q[0] == "power" and (lv.gifts == null or lv.gifts.have.is_empty()):
			continue
		if q[0] == "trees" and has("trees") and lv.world.perches.is_empty():
			continue
		mine.append([q[0], q[1], SliceUi.line_width(q[1], f, SIZE)])
	var gap := 34.0
	var w := -gap
	for q in mine:
		w += q[2] + gap
	var s := size
	var y := s.y - 40.0
	if lv.hud.gift_edge > 0.0 and s.x * 0.5 - w * 0.5 - 34.0 < lv.hud.gift_edge * s.x / maxf(lv.hud.board.size.x, 1.0) + 24.0:
		y -= 96.0 # the god's sign and what its button does stand there: the strip goes above them, never over them
	var rect := Rect2(s.x * 0.5 - w * 0.5 - 34.0, y - 26.0, w + 68.0, 52.0)
	SliceUi.veil(self, rect, 0.72 * alpha)
	if why != "":
		var ww := SliceUi.line_width(why, f, SIZE - 2)
		SliceUi.draw_line(self, Vector2(s.x * 0.5 - ww * 0.5, y - 42.0), why, f, SIZE - 2, Color(SliceUi.GOLD, alpha), 6)
	var x := s.x * 0.5 - w * 0.5
	for q in mine:
		var gone: bool = q[0] in off
		var at := Vector2(x + (sin(_shake * 60.0) * 5.0 * _shake / 0.35 if q[0] == _no else 0.0), y)
		SliceUi.draw_line(self, at, q[1], f, SIZE, Color(SliceUi.IVORY, alpha * (0.38 if gone else 1.0)), 4)
		if gone:
			draw_line(at + Vector2(-3, 1), at + Vector2(q[2] + 3, 1), Color(SliceUi.SAFFRON, alpha * 0.9), 2.5, true)
		x += q[2] + gap
