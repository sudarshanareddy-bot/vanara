class_name SliceMeditation
extends Node3D
## He sits down with crossed legs and is still: the one piece every level uses.
## Hold the medicine button. In a quiet moment the lotus fills and his health
## returns. With enemies about he can only turn the focus he has into health,
## and a blow ends it. At a lit diya (lamp.gd) both fill quickly and the
## journey is saved. Over his head floats the Om (om_sign.gd). It is silent:
## no name and no chant; only the lamps sound the Om.

const FILLS := 10.0 ## focus a second, in quiet
const MENDS := 12.0 ## health a second
const COSTS := 1.25 ## focus for one point of health when it is not quiet
const AT_LAMP := 34.0 ## both, a second, at a diya
const WAKES := 3.4 ## seconds until a dark diya lights before him
const LEAST := 5.0 ## focus he needs to begin among enemies

var lv: SliceLevel
var sign: SliceOmSign
var lamp: SliceLamp
var _done := 0.0
var _sent := 0 ## sparks of his devotion on their way to the wick


func setup(level: SliceLevel) -> void:
	lv = level
	name = "Meditation"
	sign = SliceOmSign.new()
	add_child(sign)


func sitting() -> bool:
	return lv.hero != null and lv.hero.gather.has("om")


## Is this a quiet moment? Nobody hunts him, and no boss stands before him.
func quiet() -> bool:
	return lv.stage == "roam" and lv.bag.calm()


## "" if he may sit down now; otherwise what to tell the player.
func why_not(h: SliceHero) -> String:
	if h.dead or not h.input_enabled or not h.gather.is_empty() or not h.uproot.is_empty() or h.attacking() or h.dodge_t > 0.0 or lv.in_scene():
		return "-"
	if not h.mover.grounded() or h.mover.floor_kind in ["limb", "perch"] or lv.loose.busy() or lv.traps.setting():
		return "-"
	if quiet():
		return ""
	if h.hp >= h.max_hp:
		return "Enemies are near"
	return "" if h.bhakti >= LEAST else "No focus left"


## The held button. True if he sat down.
func ask(h: SliceHero) -> bool:
	var why := why_not(h)
	if why != "":
		if why != "-":
			lv.hud.toast(why, true)
		return false
	sit(h)
	return true


func sit(h: SliceHero, at: SliceLamp = null) -> void:
	lamp = at
	_done = 0.0
	_sent = 0
	h._end_attack()
	h.gather = {"om": true, "ct": 0.0}
	h.play_action("Meditate_Sit", 1.45, 0.25)
	h.action_left = 99.0


func rise(h: SliceHero) -> void:
	var face := SliceFace.of(h.skel)
	if face:
		face.shut = false
		face.mood = 0.0
	if lamp != null and not lamp.lit:
		lamp.kindle()
	lamp = null
	if sitting():
		var down: bool = h.action == "Meditate_Breathe"
		lv.grove.stop(h)
		if down:
			h.land_lock = h.play_action("Meditate_Rise", 1.7, 0.1) * 0.8
		else: # not yet on the ground
			h.stop_action()


## A blow ends it.
func broken() -> void:
	if sitting():
		rise(lv.hero)


## From hero.gd, every frame while he sits.
func seated(h: SliceHero, dt: float) -> void:
	var g := h.gather
	g.ct += dt
	if h.action == "Meditate_Sit" and h.anim.current_animation_position > 3.4:
		h.play_action("Meditate_Breathe", 1.0, 0.1)
		h.action_left = 99.0
	var face := SliceFace.of(h.skel)
	if face:
		face.shut = g.ct > 1.6
		face.mood = 0.6 if g.ct > 1.6 else 0.0
	if lamp != null and not lamp.lit: # from his heart to the wick, then the flame
		var heart := h.global_position + Vector3(0, 0.75, 0)
		while _sent < 6 and g.ct > WAKES - 0.9 + _sent * 0.15:
			SliceFx.burst(lv, heart.lerp(lamp.wick(), _sent / 5.0) + Vector3(0, sin(PI * _sent / 5.0) * 0.35, 0), "gold", Vector3.UP, 0.22)
			_sent += 1
		if g.ct > WAKES:
			lamp.kindle()
			_done = 0.0
	if g.ct > 0.5 and (h._stick().length() > 0.5 or SliceKeys.just("s_heal") or Input.is_action_just_pressed("s_attack") or Input.is_action_just_pressed("s_dodge") or Input.is_action_just_pressed("s_jump")):
		return rise(h)
	if g.ct < 0.6: # first he has to be down
		return
	var calm := quiet()
	if lamp != null and calm:
		h.hp = minf(h.max_hp, h.hp + AT_LAMP * dt)
		h.bhakti = minf(h.max_bhakti, h.bhakti + AT_LAMP * dt)
	elif calm:
		h.hp = minf(h.max_hp, h.hp + MENDS * dt)
		h.bhakti = minf(h.max_bhakti, h.bhakti + FILLS * dt)
	else: # the focus he has becomes health; nothing new comes while they are near
		var gives := minf(minf(MENDS * dt, h.max_hp - h.hp), h.bhakti / COSTS)
		h.hp += gives
		h.bhakti = maxf(0.0, h.bhakti - gives * COSTS)
		if h.hp >= h.max_hp or h.bhakti <= 0.01:
			return rise(h)
	if h.hp >= h.max_hp:
		h.poison = 0.0
	if h.hp >= h.max_hp and h.bhakti >= h.max_bhakti and (lamp == null or lamp.lit): # whole again: a breath longer, then he gets up by himself
		_done += dt
		if _done > 1.6:
			rise(h)


func tick(dt: float) -> void:
	var h := lv.hero
	if h == null:
		return
	var on: bool = sitting() and not h.dead and h.gather.get("ct", 0.0) > 0.45
	var crown := h.global_position + Vector3(0, 1.0, 0)
	if on and h.skel:
		var b := h.skel.find_bone("DEF-head")
		if b >= 0:
			crown = h.skel.global_transform * h.skel.get_bone_global_pose(b).origin + Vector3(0, 0.2, 0)
	var dark: float = clampf(float(lv.weather.now.get("night", 0.0)) * 1.6, 0.0, 1.0) # caves have a sky of their own, "cave" or "lightless"
	sign.tick(dt, on, h.bhakti / h.max_bhakti, crown, dark)
	# the camera comes nearer and lower, slowly; and is back at once when he rises or is hit
	lv.om_view = move_toward(lv.om_view, 1.0 if on else 0.0, dt * (0.3 if on else 3.5))
