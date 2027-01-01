class_name SliceCoach
extends Control
## Teaches the moves while he plays: one small palm leaf at a time, shown when
## the move is useful, gone once he has done it. What he has learned is kept,
## so nobody is taught twice (Settings can start it afresh).
##
## To add a lesson, add a line to LESSONS and its two questions below:
## _useful (is now a good moment?) and _done (did he just do it?).

const LESSONS := [ ## the first useful one is shown
	["parry", "[s_parry]  Parry when his weapon flashes white, then strike"],
	["dodge", "[s_dodge]  Dodge just before the blow lands"],
	["heal", "[s_heal]  Use a neem salve to heal"],
	["light", "[s_attack]  Strike. Keep pressing for a combo"],
	["heavy", "[s_heavy]  Heavy blow. Hold it to hit harder"],
	["wave", "[s_power]  Bhakti Wave throws them all back"],
	["shield", "[s_shield]  Raise the Rama Nama shield"],
	["ally", "[s_ally]  Call your companions to your side"],
	["revive", "Stand beside your companion. [s_interact]  helps them up"],
	["spare", "He has given up. [s_interact]  lets him go"],
	["slam", "Leap at them, then [s_attack]  in the air to slam"],
	["move", "[move]  Walk"],
	["jump", "[s_jump]  Jump. Press it again in the air"],
	["tree", "Run at a tree and [s_jump]  leap to its top. Then on to the marked one"],
	["climb", "Walk into a cliff or ruin to climb it"],
	["crouch", "[s_crouch]  Crouch among tall leaves to hide"],
	["call", "[s_call]  Call like a koel: one guard comes to look"],
	["gather", "[s_interact]  Shake the tree for fruit and herbs"],
	["bag", "[s_bag]  Open your satchel and make something"],
	["lift", "[s_interact]  Lift the stone or pot"],
	["throw", "[s_attack]  Throw it. The noise draws guards, too"],
	["body", "[s_interact]  Carry him into the leaves before he is found"],
	["disarm", "Hold [s_interact]  to make the trap harmless"],
	["set_trap", "[s_trap]  Set a trap at your feet. Hold it to choose"],
	["cure", "Hold [s_heal]  and point to choose another medicine"],
	["meditate", "Hold [s_heal]  to sit down and meditate: focus fills, and heals you"],
	["wheel", "Hold [s_wheel]  to choose another weapon"],
	["moves", "[s_moves]  See every move, at any time"],
]
const FIGHT := ["parry", "dodge", "heal", "light", "heavy", "wave", "shield", "ally", "revive", "spare", "slam"]

static var learned := {}
static var enabled := true

var hud: SliceHud
var shown := "" ## the lesson on the screen
var _line := ""
var _k := 0.0
var _foot := 0.0 ## how high the hint hangs
var _shown_t := 0.0
var _idle_t := 0.0
var _rest := {} ## lesson -> when it may be shown again
var _times := {} ## lesson -> how often it went away unlearned
var _clock := 0.0
var _good := 0.0 ## the tick after he has done it
var _from := Vector3.INF
var _walked := 0.0
var _weapon := ""
var _leaf_box: Control
var first_parry := SliceParryLesson.new() ## the first one, led by the hand


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_leaf_box = Control.new()
	_leaf_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	SliceUi.leaf(_leaf_box, 24.0, false, 5.0)
	_leaf_box.draw.connect(_draw_leaf)
	add_child(_leaf_box)
	_leaf_box.modulate.a = 0.0


func learn(id: String) -> void:
	if learned.has(id):
		return
	learned[id] = true
	get_tree().call_group("keeps_settings", "save_settings")


func _process(dt: float) -> void:
	var lv := hud.level
	if lv == null or lv.hero == null or lv.mode != "play" or get_tree().paused:
		return
	visible = hud.board.visible and lv.stage != "won" and not hud._in_scene and not (lv.arena and lv.arena.intro_on()) and (lv.story == null or lv.story.talk.is_empty() and lv.story._k < 0.05) # not while the camera is still on its way back from a talk
	var real := dt / maxf(Engine.time_scale, 0.01)
	_clock += real
	var h := lv.hero
	if _from != Vector3.INF:
		_walked += minf(h.position.distance_to(_from), 0.5)
	_from = h.position
	# he may well find a move before he is told of it
	for q in LESSONS:
		if not learned.has(q[0]) and _done(q[0], h, lv):
			learn(q[0])
			if shown == q[0]:
				_good = 0.9
	_weapon = h.weapon
	first_parry.tick(real, visible, _shown_t if shown == "parry" else 0.0, h, lv)
	if first_parry.on and shown != "parry" and shown != "" and _good <= 0.0:
		shown = ""
		_idle_t = 1.0
	if _good > 0.0:
		_good -= real
		if _good <= 0.0:
			shown = ""
			_idle_t = -0.6
	elif learned.has(shown):
		shown = ""
	elif shown != "":
		_shown_t += real
		if not _useful(shown, h, lv):
			_idle_t += real
		else:
			_idle_t = 0.0
		var sooner := _next(h, lv)
		if hud._say_t > 0.3 and not shown in FIGHT: # two leaves never lie over each other
			_rest[shown] = _clock + 1.0
			shown = ""
			_idle_t = 0.0
			return
		if _idle_t > 2.5 or _shown_t > 10.0 and not (shown == "parry" and first_parry.on) or not enabled or h.dead:
			_rest[shown] = _clock + (90.0 if _shown_t > 10.0 else 6.0)
			_times[shown] = int(_times.get(shown, 0)) + 1
			if _times[shown] >= 2 and not shown in FIGHT: # told twice is enough: it does not come back a third time in this level
				_rest[shown] = INF
			shown = ""
			_idle_t = 0.0
		elif sooner != shown and sooner in FIGHT and not shown in FIGHT:
			shown = "" # a fight cannot wait
			_idle_t = 1.0
	else:
		_idle_t += real
		if _idle_t > 0.9 and enabled and hud.story_box.modulate.a < 0.05 and hud._say_t <= 0.0 and not h.dead:
			var id := _next(h, lv)
			if id != "":
				_show(id)
	_k = move_toward(_k, 1.0 if shown != "" and enabled else 0.0, real * 5.0)
	_leaf_box.modulate.a = _k
	if _k > 0.0:
		var foot := size.y - 250.0
		if hud.speaking() and Rect2(6.0, foot, _leaf_box.size.x + 20.0, 56.0).grow(10.0).intersects(hud.say_box.get_rect()): # words are being said there: he hangs above them
			foot = minf(foot, hud.say_box.position.y - 82.0)
		_foot = foot if _k < 0.05 else lerpf(_foot, foot, 0.2)
		_leaf_box.position = Vector2(lerpf(6.0, 26.0, ease(_k, 0.4)), _foot)
		_leaf_box.size = Vector2(SliceUi.line_width(_line, SliceUi.body_font(), 24) + 86.0, 56)
		_leaf_box.queue_redraw()


func _next(h: SliceHero, lv: SliceLevel) -> String:
	if lv.plan.d.at_rest and learned.has("move"): # nobody fights here, and there is nothing left to learn
		return ""
	if lv.plan.peace() and lv.plan.d.ending.get("quiet", false): # no lessons at a funeral
		return ""
	var chase := lv.quarry() != null
	for q in LESSONS:
		var asks: String = {"jump": "double", "tree": "trees", "climb": "climb"}.get(q[0], "")
		if asks != "" and lv.limits and not lv.limits.has(asks): # never taught where the place forbids it
			continue
		if lv.limits and lv.limits.alpha > 0.0 and not q[0] in FIGHT: # the strip of his moves is up: one lesson at a time
			continue
		if chase and q[0] != "jump": # breathless: only what helps him follow
			continue
		if not learned.has(q[0]) and _rest.get(q[0], 0.0) <= _clock and _useful(q[0], h, lv):
			return q[0]
	return ""


func _show(id: String) -> void:
	shown = id
	_shown_t = 0.0
	_idle_t = 0.0
	for q in LESSONS:
		if q[0] == id:
			_line = SliceDevotion.plain(q[1] as String).replace("[s_shield]", hud.level.devotion.shield_button()).replace("[s_ally]", hud.level.allies.button())


func _draw_leaf() -> void:
	var col := SliceUi.INK.lerp(Color("2f6b1f"), 1.0 if _good > 0.0 else 0.0)
	SliceUi.draw_line(_leaf_box, Vector2(46, _leaf_box.size.y * 0.5), _line, SliceUi.body_font(), 24, col)
	if _good > 0.0:
		var c := Vector2(24, _leaf_box.size.y * 0.5)
		_leaf_box.draw_circle(c, 15.0, Color("2f6b1f"), true, -1.0, true)
		_leaf_box.draw_polyline(PackedVector2Array([c + Vector2(-6, 0), c + Vector2(-1.5, 5), c + Vector2(7, -6)]), SliceUi.IVORY, 3.0, true)


# ------------------------------------------------------------------ the two questions
## Enemies near him; roused: only those who are after him.
func _near(h: SliceHero, lv: SliceLevel, far: float, roused: bool) -> int:
	var n := 0
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and d.visible and d.unaware() != roused and d.state != "dormant" and d.position.distance_to(h.position) < far:
			n += 1
	return n


func _useful(id: String, h: SliceHero, lv: SliceLevel) -> bool:
	var fight := _near(h, lv, 9.0, true)
	var calm := fight == 0 and lv.loose.held == null # with full hands he can try nothing of it
	if h.caught != null: # the sign at the foot tells him how to get free, and nothing else matters now
		return false
	match id:
		"parry": return first_parry.on or h.me.fights and lv.demons.any(func(d): return is_instance_valid(d) and not d.dead and d.state == "windup" and d.parries() and d.position.distance_to(h.position) < 5.0)
		"dodge":
			for d in lv.demons:
				if is_instance_valid(d) and not d.dead and d.state == "windup" and d.position.distance_to(h.position) < 5.0:
					return true
			return false
		"lift":
			var th := lv.loose.near(h)
			return calm and th != null and th.who == null
		"throw": return lv.loose.held != null and lv.loose.held.kind != "cargo" and lv.loose.held.who == null and not lv.loose.held.d.has("arms")
		"body":
			var th := lv.loose.near(h)
			return calm and th != null and th.who != null and _near(h, lv, 26.0, false) > 0
		"disarm": return calm and lv.traps.near()
		"set_trap": return not lv.bag.traps().is_empty()
		"heal": return h.hp < h.max_hp * 0.5 and h.salves > 0
		"light": return fight > 0 and not (is_instance_valid(lv.boss) and lv.boss is SliceTen and lv.boss._stage().get("father", false)) # there a blow is the wrong thing
		"heavy": return fight > 0 and not (is_instance_valid(lv.boss) and lv.boss is SliceTen) and learned.has("light")
		"wave": return h.bhakti >= SliceHud.WAVE and _near(h, lv, 6.0, true) >= 2 and learned.has("heavy")
		"shield": return lv.devotion.has("shield") and h.bhakti >= 30.0 and (not lv.bolts.is_empty() or fight > 2)
		"ally": return fight > 1 and learned.has("light") and lv.allies.band.any(func(a): return a.ready_to_call())
		"revive": return lv.allies.band.any(func(a): return a.state == "down")
		"spare": return lv.devotion.spared.any(func(s): return not s.gone and is_instance_valid(s.e) and s.e.position.distance_to(h.position) < 7.0)
		"slam": return h.in_crown() and h.mover.state != "hang" and fight > 0
		"move": return _walked < 3.0
		"jump": return calm and h.bears == null and not h.flying and learned.has("move")
		"tree": return calm and h.bears == null and learned.has("jump") and not h.crouching and h.mover.perch == null and h.mover.perch_ahead(h.forward()) != null
		"climb": return calm and h.bears == null and not (h.level.limits and "climb" in h.level.limits.off) and learned.has("jump") and h.mover.state == "ground" and not h.crouching
		"crouch": return calm and h.mover.grounded() and _near(h, lv, 17.0, false) > 0
		"call": return calm and h.hidden() and _near(h, lv, 16.0, false) > 0
		"wheel": return calm and learned.has("heavy") and learned.has("climb")
		"gather": return calm and h.gather.is_empty() and not lv.grove.near(h).is_empty()
		"bag": return calm and not lv.bag.could().is_empty()
		"meditate": return calm and (h.hp < h.max_hp * 0.8 or h.bhakti < h.max_bhakti * 0.4) and h.salves < h.max_salves
		"cure": return calm and lv.bag.cures().size() > 1 and learned.has("bag")
		"moves": return calm and learned.has("wheel") and SliceKeys.words("s_moves") != "" # on a gamepad: Pause, More
	return false


func _done(id: String, h: SliceHero, lv: SliceLevel) -> bool:
	match id:
		"parry": return h.parry.count > 0
		"dodge": return h.dodge_t > 0.0
		"ally": return lv.allies.band.any(func(a): return a.call_cd > 0.0)
		"revive": return lv.allies.helped_up
		"heal": return h.heal_left > 0.0
		"lift": return lv.loose.held != null
		"throw": return lv.loose.held != null and lv.loose.held.kind != "cargo" and lv.loose._throw_t >= 0.0
		"body": return lv.loose.held != null and lv.loose.held.who != null
		"disarm": return lv.traps.undone > 0
		"set_trap": return lv.traps.setting()
		"light": return h.combo_i >= 2 or h.attacking() and h.weapon == "sling"
		"heavy": return h.attacking() and h.mv.has("charge") or h.charge > 0.3
		"wave": return h.power_cd > 0.5
		"shield": return lv.devotion.shield.left > 0.0
		"spare": return lv.devotion.did("spare")
		"slam": return h.mover.plunging
		"move": return _walked > 4.0
		"jump": return h.mover.state == "air" and (h.mover.jumps_left <= 0 or shown == "jump" and _shown_t > 3.0)
		"tree": return h.mover.perch != null
		"climb": return h.mover.on_climb()
		"crouch": return h.crouching
		"call": return h.call_cd > 0.0
		"wheel": return _weapon != "" and _weapon != h.weapon and h.weapon != "tree" and _weapon != "tree"
		"gather": return not h.gather.is_empty()
		"bag": return false # nor this
		"meditate": return lv.devotion.calm.sitting()
		"cure": return lv.bag.d.cure != "salve"
		"moves": return false # the menu says so itself
	return false
