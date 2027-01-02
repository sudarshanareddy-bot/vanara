class_name SliceGifts
extends Node3D
## The gifts of the gods. A god lends Angada one power for a few levels; one
## button uses it. A level either begins with a gift ("gift" in its file, a
## name or a list of names) or lets him earn it (the step "gift").
##
## The powers also meet each other and his blows: water makes lightning leap,
## fire spreads in the wind, mud holds foes for a heavy blow. Those states are
## kept here too (ail).
##
## A step or a boss that cares for a power listens to `used`, or has a function
## on_gift(name, from, dir, reach).

signal used(what: String, from: Vector3, dir: Vector3, reach: float)

const FILE := "res://slice/gifts/gifts.json"

static var _book := {}

var lv: SliceLevel
var have: Array = [] ## names, in the order they were given
var at := 0 ## which of them the button uses
var wait := {} ## name -> seconds until it may be used again
var burns := 0.0 ## seconds his weapon still burns (Agni)
var wings := 0.0 ## seconds he still has wings (Garuda)
var twin: Node3D
var _twin_t := 0.0
var _ails: Array = [] ## {who, what, t, tick, fx}
var _made: Array = [] ## {box, node, t}: lotus leaves and raised stone
var _held: Array = [] ## {who, t, y, at, off}: hanging in the sea
var _wing_fx: Node3D
var _fire_fx: Node3D
var _hold_t := -1.0
var pad: SlicePadAim ## the spot he moves with the right stick, and what a quick press goes to
var _pad_t := -1.0 ## how long the button has been held without aiming yet
var _after := false ## the attack button that sent it is still down: it must not strike too
var _sight: SliceAim ## shows that spot, for the powers of this file (powers.gd has its own)
var news: SliceGiftNews ## null until a power grows in this level
var _age := 0.0 ## seconds this level has run: what a save brings back is not shown
var _grown := {} ## name -> step it has reached in this level
var silent := false ## the gods do not answer


static func book() -> Dictionary:
	if _book.is_empty():
		_book = (load(FILE) as JSON).data
	return _book


static func title(id: String) -> String:
	return book()[id].name


func setup(level: SliceLevel) -> void:
	lv = level
	pad = SlicePadAim.new(level)


## A journey begins or goes on: what does he hold?
func begin() -> void:
	clear()
	have = []
	var first: Variant = lv.plan.d.gift
	for g in first if first is Array else [first]:
		if book().has(g):
			have.append(g)
	for m in lv.missions:
		if m.done and book().has(m.d.get("gives")): # at an altar, or in a scene
			grant(m.d.gives, false)
			if int(m.d.get("to", 0)) > 0:
				grow(m.d.gives, int(m.d.to), false)
	at = 0


func grant(id: String, tell := true) -> void:
	if not id in have:
		have.append(id)
	at = have.find(id)
	wait[id] = 0.0
	if tell:
		lv.hud.toast("[s_gift]  " + does(id))


## This gift and no other: when the gods stand by and hand him one after another.
func lend(id: String) -> void:
	clear()
	have = [id]
	at = 0
	wait[id] = 0.0
	lv.audio.play("bell", -6.0)
	lv.hud.toast("%s %s you a hand.   [s_gift]  %s" % [book()[id].god, "lend" if String(book()[id].god).ends_with("Ashvins") else "lends", does(id)])


func now() -> String:
	if lv.hero and not lv.hero.me.gifts:
		return ""
	return have[at] if at < have.size() else ""


func col(id := now()) -> Color:
	return SliceRealm.col(book()[id].col) if id != "" else Color.WHITE


## What the gift does, in the words of this moment: the twin of a level that lets him grow is first only called back,
## then changes places, and strikes with him only at the end.
func does(id: String) -> String:
	if id == "ashvins" and lv.plan.d.grown.has("ashvins") and grown(id) < 3:
		return "A golden twin stands here. Again: " + ("call him back" if grown(id) < 2 else "change places. Hold: send him to a new place")
	return str(book()[id].does)


const QUICKER := 0.6 ## of the seconds in the book: a power is part of every fight, as in the playground

func again(id: String) -> float:
	return float(book()[id].again) * QUICKER


## 0 just used, 1 ready.
## How far this power has grown, 1 to 3: "grown": {"vayu": 2} in the level's file, or what a step has raised it to (grow).
func grown(id: String) -> int:
	return clampi(int(_grown.get(id, lv.plan.d.grown.get(id, 1))), 1, 3)


## It grows within a level. Whoever calls this calls it again when a save is read (an extra's recall).
## says: what a button does from now on, shown until he has done it once (gift_news.gd says what goes in it).
func grow(id: String, step: int, seen := true, says := {}) -> void:
	if step > grown(id) and seen and _age > 1.0:
		SliceGiftLight.grow(lv, id)
		if not says.is_empty():
			told().tell(id, says)
	_grown[id] = maxi(step, grown(id))


## The card that says what a grown power does now (gift_news.gd). Made when first needed.
func told() -> SliceGiftNews:
	if news == null:
		news = SliceGiftNews.new()
		news.setup(lv)
		lv.hud.root.add_child(news)
	return news


## It goes home to its god, and leaves its line in the mace. to: where he is (gift_light.gd).
func go_home(id: String, to := Vector3.INF) -> void:
	SliceGiftLight.home(lv, id, lv.hero.global_position + Vector3(0, 1.3, 0), to)
	have.erase(id)
	at = 0


func ready_share() -> float:
	var id := now()
	return 1.0 - clampf(wait.get(id, 0.0) / again(id), 0.0, 1.0) if id != "" else 0.0


func clear() -> void:
	if pad:
		_pad_stop()
	silent = false
	burns = 0.0
	wings = 0.0
	_drop_twin()
	for m in _made.duplicate():
		_unmake(m)
	_held.clear()
	for q in _seas:
		if is_instance_valid(q.node):
			q.node.queue_free()
	_seas.clear()
	for a in _ails:
		if is_instance_valid(a.fx):
			a.fx.queue_free()
	_ails.clear()
	for d in _mired.keys():
		_free(d)
	_muds.clear()
	_boss_mud = 0.0
	for n in [_wing_fx, _fire_fx]:
		if is_instance_valid(n):
			n.queue_free()
	_wing_fx = null
	_fire_fx = null


## Does he aim a power just now, so that the mouse is not for blows? (powers.gd)
func aiming() -> bool:
	return pad.on or _after


# ------------------------------------------------------------------ with a gamepad
const TAP := 0.2 ## a press shorter than this is a quick one
## How far each power of this file reaches when it is aimed at a place. Those not named need no aiming.
const SPAN := {"surya": 17.0, "indra": 14.0, "vayu": 9.0, "varuna": 9.0, "vishvakarma": 8.0, "ocean": 9.0}


## How far the power he holds now can be aimed, or 0 when it works at once.
func span() -> float:
	return SPAN.get(now(), 0.0)


## May he begin to aim, or would the power fail anyway?
func _ready_to(h: SliceHero) -> bool:
	return not h.dead and not silent and wait.get(now(), 0.0) <= 0.0


## Hold: the right stick moves the spot, letting go sends the power there (so does an attack).
## A quick press sends it by itself to the nearest foe or to what it is meant for.
## Dodge puts it away. With several gifts the D-pad changes them while the button is held.
func _pad_buttons(h: SliceHero, dt: float) -> void:
	var real := dt / maxf(Engine.time_scale, 0.01)
	if pad.on:
		pad.move(real)
		if have.size() > 1:
			var step := int(Input.is_action_just_pressed("s_pick_right")) - int(Input.is_action_just_pressed("s_pick_left"))
			if step != 0:
				_pad_change(step)
		if Input.is_action_just_pressed("s_dodge"):
			_pad_stop()
			lv.audio.play("click", -12.0)
		elif not Input.is_action_pressed("s_gift") or Input.is_action_just_pressed("s_attack") or Input.is_action_just_pressed("s_heavy"):
			_after = Input.is_action_pressed("s_attack") or Input.is_action_pressed("s_heavy")
			_pad_cast(h)
		return
	if Input.is_action_just_pressed("s_gift"):
		if have.size() == 1 and span() <= 0.0 and not sends_anew() or have.size() == 1 and not _ready_to(h):
			use(h) # nothing to aim, or it says itself why it cannot be
			return
		_pad_t = 0.0
	if _pad_t < 0.0:
		return
	_pad_t += real
	if not Input.is_action_pressed("s_gift"):
		_pad_t = -1.0
		_quick(h)
	elif _pad_t > TAP or Input.get_vector("s_aim_left", "s_aim_right", "s_aim_up", "s_aim_down").length() > 0.35:
		_pad_t = -1.0
		_pad_start()


## A power that stands already and can be sent to another place with the button held (powers.gd).
func sends_anew() -> bool:
	return false


func _pad_start() -> void:
	pad.start(maxf(span(), 1.0), pad.best(now(), span()))
	if span() > 0.0:
		_show_aim()


func _pad_change(step: int) -> void:
	at = posmod(at + step, have.size())
	lv.audio.play("click", -6.0)
	lv.hud.toast(title(now()) + ".  " + (SlicePlayground.does(now()) if self is SlicePowers and SlicePlayground.DOES.has(now()) and not lv.plan.d.grown.has(now()) else does(now())))
	_hide_aim()
	pad.far = maxf(span(), 1.0)
	pad.off = pad.off.limit_length(pad.far)
	if span() > 0.0:
		_show_aim()


func _pad_stop() -> void:
	pad.stop()
	_pad_t = -1.0
	_hide_aim()


func _pad_cast(h: SliceHero) -> void:
	pad.pinned = pad.at()
	_send(h)
	pad.pinned = SlicePadAim.NEVER
	_pad_stop()


func _quick(h: SliceHero) -> void:
	if span() > 0.0:
		pad.pinned = _quick_spot(h)
	if _send(h) and span() > 0.0 and pad.what != "":
		_mark_choice(pad.pinned)
	pad.pinned = SlicePadAim.NEVER


func _send(h: SliceHero) -> bool:
	return use(h)


func _quick_spot(h: SliceHero) -> Vector3:
	var p := pad.best(now(), span())
	return p if p != SlicePadAim.NEVER else h.position + h.forward() * minf(span() * 0.5, 5.0)


## One short ring where the quick press went, so that he sees what was chosen.
func _mark_choice(p: Vector3) -> void:
	SliceBits.of(lv).wave(Vector3(p.x, maxf(p.y, SliceCountry.WATER) + 0.1, p.z), 1.6, Color(col(), 1.0) * 1.5, 0.45, true, 0.5)


func _show_aim() -> void:
	if _sight == null:
		_sight = SliceAim.new()
		lv.add_child(_sight)
		_sight.setup(lv)
	_sight.start(now())
	var c := col()
	c.s = minf(1.0, c.s * 1.5 + 0.12)
	_sight.colour(c)


func _hide_aim() -> void:
	if _sight:
		_sight.stop()


func _tick_sight() -> void:
	if not pad.on:
		return
	var h := lv.hero
	if h.dead or lv.mode != "play" or lv.in_scene() or not h.input_enabled or not SliceKeys.pad:
		_pad_stop()
		return
	if _sight == null or not _sight.on:
		return
	var far := span()
	_sight.point(far, 0.5)
	_sight.reach(far)
	match now():
		"surya": _sight.area("fan", h.position, {"far": far, "arc": 26.0}, _sight.dir)
		"vayu": _sight.area("fan", h.position, {"far": far, "arc": 90.0}, _sight.dir)
		"indra": _sight.area("ring", _sight.spot, {"far": 3.0})
		"varuna": _sight.area("ring", _sight.spot, {"far": RAIN_R})
		"ocean": _sight.area("ring", _sight.spot, {"far": SEA_R})
		_: _sight.area("ring", _sight.spot, {"far": 1.2})


## A blow meant for him fell on what an enemy took for him.
func lure_hit(_dmg: float) -> void:
	pass


# ------------------------------------------------------------------ the button
func buttons(h: SliceHero, dt: float) -> void:
	if lv.extras.any(func(x: SliceExtra) -> bool: return x.own_power(h, dt)):
		return
	if have.is_empty():
		return
	if SliceKeys.pad:
		_pad_buttons(h, dt)
		return
	if Input.is_action_just_pressed("s_gift"):
		_hold_t = 0.0
	if _hold_t < 0.0:
		return
	if have.size() == 1 or not Input.is_action_pressed("s_gift"):
		_hold_t = -1.0
		use(h)
		return
	_hold_t += dt / maxf(Engine.time_scale, 0.01)
	if _hold_t > 0.3: # held: the next gift
		_hold_t = -1.0
		at = (at + 1) % have.size()
		lv.audio.play("click", -6.0)
		lv.hud.toast(title(now()) + ".  " + does(now()))


func use(h: SliceHero) -> bool:
	var id := now()
	if id == "" or h.dead:
		return false
	if silent:
		lv.hud.toast("The gods are silent")
		return false
	if wait.get(id, 0.0) > 0.0 and not (id == "ashvins" and twin):
		lv.audio.play("click", -16.0)
		return false
	wait[id] = again(id)
	if news != null:
		news.used(id)
	h.crouch(false)
	var dir := (lv.aim_point() - h.position) * Vector3(1, 0, 1)
	dir = dir.normalized() if dir.length() > 0.2 else h.forward()
	if h.mover.grounded() and not h.attacking():
		h.facing = atan2(dir.x, dir.z)
		h.play_action("Spell_Simple_Shoot", 1.7, 0.08)
	SliceGodFx.sign_of(h, id, col(id))
	SliceKeys.feel(id if SliceKeys.FEEL.has(id) else "wave")
	var reach: float = call("_use_" + id, h, dir)
	var from := h.position
	if id == "varuna": # it happens where the cloud bursts, on every side of it
		from = _rain_at
		dir = Vector3.ZERO
	used.emit(id, from, dir, reach)
	for d in lv.demons.duplicate():
		if is_instance_valid(d) and not d.dead and d.has_method("on_gift"):
			d.on_gift(id, from, dir, reach)
	lv.noise(h.position, SliceSenses.FIGHT)
	return true


## Foes in front of him: nearest first.
func _before(h: SliceHero, dir: Vector3, reach: float, arc: float) -> Array:
	var out := []
	for d in lv.demons:
		if not is_instance_valid(d) or d.dead or d.state in ["dormant", "emerge", "blink"]:
			continue
		var to: Vector3 = d.position - h.position
		if absf(to.y) > 5.0:
			continue
		to.y = 0.0
		if to.length() - d.radius < reach and (to.length() < 1.2 or rad_to_deg(dir.angle_to(to)) < arc * 0.5):
			out.append(d)
	out.sort_custom(func(a, b): return a.position.distance_squared_to(h.position) < b.position.distance_squared_to(h.position))
	return out


func _blow(d: SliceDemon, dmg: float, from: Vector3, power := 1.0, effect := "", poise := 12.0) -> void:
	lv._hurt(d, {"dmg": dmg, "power": power, "effect": effect, "poise": poise, "gift": true}, 1.0, from, d.position + Vector3(0, minf(d.tall() * 0.6, 1.6), 0))


# ------------------------------------------------------------------ the ten
func _use_surya(h: SliceHero, dir: Vector3) -> float:
	const LONG := 17.0
	var from := h.position + Vector3(0, 1.35, 0) + dir * 0.6
	var to := h.position + Vector3(0, 0.9, 0) + dir * LONG
	for i in 3: # a fan of three shafts, the middle one the strongest
		_streak(from, from + (to - from).rotated(Vector3.UP, (i - 1) * 0.13), 1.5 if i == 1 else 0.8, col("surya"), 0.95 if i == 1 else 0.75)
	SliceBits.of(lv).star(from, 0.8, Color(2.6, 1.8, 0.7), 0.16)
	_sunlit(from, to)
	SliceGodFx.dawn(lv, h.position, dir, LONG, 10.0, Color(col("surya"), 1.0), 1.5)
	for i in 6:
		SliceBits.of(lv).throw("glow", 7, from + dir * (i * 2.6 + 1.0), {"spread": 180.0, "speed": [0.2, 1.4], "round": 0.6, "high": 0.8, "fall": -0.6, "drag": 1.2, "life": [0.6, 1.4], "size": [0.03, 0.07], "delay": 0.1, "colours": [Color(3.0, 2.2, 0.8), Color(2.4, 1.4, 0.4)]})
	lv.audio.play_at("ward", h.position, 0.0, 1.5)
	for d in _before(h, dir, LONG, 26.0):
		SliceBits.of(lv).star(d.position + Vector3(0, d.tall() * 0.6, 0), 0.8, Color(2.6, 1.7, 0.6), 0.16)
		SliceFx.burst(lv, d.position + Vector3(0, d.tall() * 0.6, 0), "embers", Vector3.UP, 0.8) # it burns where it lands
		if has(d, "wet"): # steam
			SliceFx.burst(lv, d.position + Vector3(0, 1, 0), "dust", Vector3.UP, 1.4)
			_cure(d, "wet")
			_blow(d, 20.0, h.position, 1.0, "daze", 20.0)
		_blow(d, 20.0, h.position, 0.8, "daze", 24.0)
	return LONG


## The light of it runs along the ground and over everyone it reaches.
func _sunlit(from: Vector3, to: Vector3) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.74, 0.34)
	l.light_energy = 5.0
	l.omni_range = 7.0
	lv.add_child(l)
	l.global_position = from + Vector3(0, 0.9, 0)
	var w := l.create_tween()
	w.tween_property(l, "global_position", from.lerp(to, 0.7) + Vector3(0, 0.9, 0), 0.35).set_ease(Tween.EASE_OUT)
	w.tween_property(l, "light_energy", 0.0, 0.6)
	w.tween_callback(l.queue_free)


func _use_indra(h: SliceHero, dir: Vector3) -> float:
	var to := lv.aim_point() - h.position
	to.y = 0.0
	var spot := h.position + (dir * clampf(to.length(), 2.0, 14.0))
	bolt(spot)
	var first: Array = lv.demons.filter(func(d): return is_instance_valid(d) and not d.dead and d.position.distance_to(spot) < 3.0 + d.radius)
	var done := []
	for d in first:
		_shock(d, done, 3)
	return h.position.distance_to(spot)


## Indra answers his grandson's slam (the lasting power, not the gift).
func thunder(at: Vector3) -> void:
	bolt(at)
	var done := []
	for d in lv.demons.duplicate():
		if is_instance_valid(d) and not d.dead and d.position.distance_to(at) < 4.5 + d.radius:
			_shock(d, done, 2)


## Lightning goes on to every wet foe within reach.
func _shock(d: SliceDemon, done: Array, more: int) -> void:
	if d in done or d.dead:
		return
	done.append(d)
	var wet := has(d, "wet")
	_blow(d, 52.0 if wet else 36.0, d.position + Vector3(0.1, 0, 0.1), 1.6, "daze", 34.0)
	if more <= 0:
		return
	for o in lv.demons.duplicate():
		if is_instance_valid(o) and not o.dead and not o in done and o.position.distance_to(d.position) < 6.5 and (wet or has(o, "wet")):
			SliceGodFx.stroke(lv, d.position + Vector3(0, 1.2, 0), o.position + Vector3(0, 1.2, 0), 0.22, col("indra"), 0.45, 1)
			_shock(o, done, more - 1)


## A stroke of lightning out of the sky.
func bolt(spot: Vector3) -> void:
	spot.y = lv.height_at(spot.x, spot.z)
	SliceWonder.bolt(lv, spot)
	lv.ground_impact(spot, 1.6)
	SliceFx.stain(lv, spot, 1.6, true)
	lv.audio.play_at("slam", spot, 3.0, 1.35)
	lv.audio.play_at("bolt", spot, 2.0, 0.6)


func _use_vayu(h: SliceHero, dir: Vector3) -> float:
	const LONG := 9.0
	lv.audio.play_at("swing2", h.position, 2.0, 0.5)
	if not h.mover.grounded() and h.mover.state == "air":
		h.mover.vel.y = maxf(h.mover.vel.y, 11.5)
		h.mover.lift = 0.45
		SliceGodFx.updraft(lv, h.position - Vector3(0, 1.2, 0), 5.5, col("vayu"))
	SliceGodFx.gust(lv, h.position + dir * 0.4, dir, LONG, 90.0, Color(col("vayu"), 0.95))
	lv.kick(0.12)
	lv.loose.blast(h.position + dir * 4.5, 5.0, 24.0)
	var hit := _before(h, dir, LONG, 90.0)
	var fire: bool = hit.any(func(d): return has(d, "fire"))
	for d in hit:
		if fire: # the wind carries it from one to the next
			ail(d, "fire", 5.0)
		_blow(d, 12.0, h.position, 3.0, "down", 30.0)
	return LONG


func _use_agni(h: SliceHero, _dir: Vector3) -> float:
	burns = 9.0
	SliceFx.burst(lv, h.position + Vector3(0, 1, 0), "embers", Vector3.UP, 1.6)
	lv.audio.play_at("ward", h.position, 0.0, 0.7)
	if not is_instance_valid(_fire_fx):
		_fire_fx = SliceFx.fire(0.13)
		h.add_child(_fire_fx)
	SliceBits.of(lv).throw("flame", 30, h.position + Vector3(0, 0.1, 0), {"spread": 20.0, "speed": [0.4, 1.6], "ring": 0.7, "out": [3.0, 6.0], "fall": -1.0, "drag": 2.6, "life": [0.3, 0.6], "size": [0.25, 0.45], "colours": [SliceWonder.FIRE]})
	for d in _before(h, h.forward(), 3.2, 360.0):
		ail(d, "fire", 4.0)
		_blow(d, 10.0, h.position, 1.6)
	lv.loose.burn(h.position + h.forward() * 1.6, 1.3, 3.0)
	return 3.2


func _use_ashvins(h: SliceHero, _dir: Vector3) -> float:
	if twin: # change places
		var there := twin.position
		twin.position = h.position
		h.position = lv.world.collide(there, 0.5).p
		h.mover.place(h.position)
		SliceWonder.change_places(lv, twin.position, there)
		wait.ashvins = 0.8
		return 0.0
	var v := SliceVanara.new()
	lv.add_child(v)
	v.set_meta("who", "angada")
	v.setup("hanuman", Color(1.7, 1.25, 0.5))
	v.position = h.position
	v.facing = h.facing
	twin = v
	# he steps out of Angada's own body, gold at every edge, the same mace in his hand
	for m in v.meshes:
		(m as MeshInstance3D).material_overlay = _gilt()
	if v.has_meta("poly"):
		var mace := PolyArms.make("angada_gada")
		SliceRakshasa.hold(v.skel, mace, "R")
		mace.material_overlay = _gilt()
	var beside := h.forward().cross(Vector3.UP) * (1.0 if randf() < 0.5 else -1.0)
	var to := h.position
	for i in 8: # a step at a time, so that he never comes out behind a wall
		var next: Vector3 = lv.world.walk(to, to + beside * 0.24, 0.5).p
		if lv.views.on_line() or absf(lv.world.floor_at(next + Vector3(0, 0.1, 0), 0.6, false).y - h.position.y) > 0.8:
			break # nor off the edge of what they stand on
		to = next
	if absf(to.y - h.position.y) < 0.8:
		v.create_tween().tween_property(v, "position", to, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_twin_t = 24.0
	var l := OmniLight3D.new()
	l.light_color = col("ashvins")
	l.light_energy = 1.6
	l.omni_range = 5.0
	l.position.y = 1.4
	v.add_child(l)
	SliceFx.burst(lv, h.position + Vector3(0, 1, 0), "gold", Vector3.UP, 1.5)
	lv.audio.play_at("ward", h.position, 0.0, 1.2)
	return 0.0


var _gold: ShaderMaterial

func _gilt() -> ShaderMaterial:
	if _gold == null:
		var s := Shader.new()
		s.code = "shader_type spatial;\nrender_mode unshaded, blend_add, depth_draw_never;\nvoid fragment() {\n\tfloat e = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);\n\tALBEDO = vec3(1.0, 0.68, 0.22) * (0.06 + e * (0.5 + 0.1 * sin(TIME * 5.0)));\n}"
		_gold = ShaderMaterial.new()
		_gold.shader = s
	return _gold


func _drop_twin() -> void:
	if is_instance_valid(twin):
		SliceFx.burst(lv, twin.position + Vector3(0, 1, 0), "gold", Vector3.UP, 1.0)
		twin.queue_free()
	twin = null


## The twin strikes with him.
func struck(h: SliceHero, c: Dictionary) -> void:
	if twin == null or c.get("gift", false):
		return
	var best: SliceDemon = null
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and not d.state in ["dormant", "emerge", "blink"] and d.position.distance_to(twin.position) < 3.2 + d.radius and (best == null or d.position.distance_to(twin.position) < best.position.distance_to(twin.position)):
			best = d
	var same: String = h.anim.current_animation # the same blow in the same breath
	var his := twin as SliceVanara
	his.play_action(same if his.anim.has_animation(same) else "Sword_Regular_A", 1.4, 0.05)
	if best:
		var to := best.position - twin.position
		(twin as SliceVanara).facing = atan2(to.x, to.z)
		_blow(best, float(c.dmg) * 0.7, twin.position, float(c.power), "", float(c.get("poise", 5.0)))
		if twin == null or not is_instance_valid(best): # his blow has ended what the twin was lent for
			return
		if absf(angle_difference(atan2(h.position.x - best.position.x, h.position.z - best.position.z), atan2(-to.x, -to.z))) > 2.0:
			_blow(best, float(c.dmg) * 0.5, twin.position, 1.0) # from both sides at once


const RAIN_R := 4.0 ## metres round the place where the cloud bursts
const MUD_SECS := 9.0 ## so long the ground stays soft
var _rain_at := Vector3.ZERO
var _muds: Array = [] ## soft ground: {at, t, had: who has been stuck in it}
var _mired := {} ## foe -> {t, at, fx}
var _boss_mud := 0.0 ## seconds until a boss can be held again


func _use_varuna(h: SliceHero, dir: Vector3) -> float:
	var to := (lv.aim_point() - h.position) * Vector3(1, 0, 1)
	var spot := h.position + dir * clampf(to.length(), 0.5 if pad.pointing() else 3.0, 9.0)
	spot.y = maxf(lv.height_at(spot.x, spot.z), SliceCountry.WATER)
	rain_on(spot)
	return RAIN_R


## The cloud bursts here: mud under foes, leaves on water, and all that grows or fills.
func rain_on(at: Vector3) -> void:
	_rain_at = at
	lv.audio.play_at("ward", at, 0.0, 0.8)
	lv.audio.play_at("ignite", at, 0.0, 0.55)
	SliceDownpour.burst(lv, at, RAIN_R, MUD_SECS)
	_muds.append({"at": at, "t": MUD_SECS, "had": []})
	const STEP := 1.65
	for j in range(-3, 4): # on water: leaves he can walk on
		for i in range(-3, 4):
			var p := at + Vector3((i + 0.5 * (absi(j) % 2)) * STEP, 0, j * STEP * 0.87)
			if Vector2(p.x - at.x, p.z - at.z).length() < RAIN_R and lv.height_at(p.x, p.z) < SliceCountry.WATER - 0.2:
				_float_leaf(p, randf() * TAU)
	for d in lv.demons.duplicate():
		if _soaks(d, at):
			_cure(d, "fire")
			ail(d, "wet", 8.0)
			ail(d, "mud", 6.0)
			_muds[-1].had.append(d)
			if not d is SliceBoss:
				d.hp = maxf(1.0, d.hp - 6.0)
	if lv.pieces:
		lv.pieces.rained(at, RAIN_R)


func _soaks(d: Variant, at: Vector3) -> bool:
	return is_instance_valid(d) and not d.dead and d.visible and not d.state in ["dormant", "emerge"] and absf(d.position.y - at.y) < 4.0 \
		and Vector2(d.position.x - at.x, d.position.z - at.z).length() < RAIN_R + d.radius * 0.6


func _float_leaf(p: Vector3, turn: float) -> void:
	var y := SliceCountry.WATER
	if _made.any(func(m): return m.leaf and Vector2(m.node.position.x - p.x, m.node.position.z - p.z).length() < 0.9):
		return
	var n := SliceDownpour.leaf(RandomNumberGenerator.new(), 2.1)
	lv.add_child(n)
	n.position = Vector3(p.x, y - 0.02, p.z)
	n.rotation.y = turn
	n.scale = Vector3.ONE * 0.05
	n.create_tween().tween_property(n, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(randf() * 0.3)
	var b := lv.world.add_box(Vector2(p.x, p.z), Vector2(0.78, 0.88), turn, y - 0.6, y + 0.14)
	_made.append({"box": b, "node": n, "t": 18.0, "leaf": true})


## His feet are stuck. He can still strike at whoever comes near.
func _mire(d: SliceDemon, secs: float) -> void:
	if d.dead or d.aloft > 0.5 or _mired.has(d):
		return
	if d is SliceBoss:
		if _boss_mud > 0.0:
			return
		_boss_mud = 9.0
		d.strain += 30.0
		secs = 4.0
	elif d.heavy():
		secs *= 0.65
	if not d is SliceBoss and d.unaware(): # he does not forget who did this
		d.rouse()
	_mired[d] = {"t": secs, "at": d.position, "fx": SliceDownpour.clod(d, maxf(d.radius * 1.3, 0.55))}


func _free(d: Variant) -> void:
	if not _mired.has(d):
		return
	var f: Dictionary = _mired[d]
	_mired.erase(d)
	if is_instance_valid(f.fx):
		f.fx.queue_free()
	if is_instance_valid(d) and not d is SliceBoss:
		d.anim.speed_scale = 1.0


func _tick_mud(dt: float) -> void:
	_boss_mud -= dt
	for m in _muds.duplicate():
		m.t -= dt
		if m.t <= 0.0:
			_muds.erase(m)
			continue
		for d in lv.demons: # who comes after them sinks in too, once
			if m.t < MUD_SECS - 1.0 and _soaks(d, m.at) and not d in m.had and not d is SliceBoss:
				m.had.append(d)
				ail(d, "mud", 3.0)
	for d in _mired.keys():
		if not is_instance_valid(d) or d.dead or d.seized:
			_free(d)
			continue
		var f: Dictionary = _mired[d]
		f.t -= dt
		d.position = Vector3(f.at.x, d.position.y, f.at.z)
		if not d is SliceBoss:
			d.fly = Vector3.ZERO
			d._slide = Vector3.ZERO
			d.anim.speed_scale = 0.55
		if f.t <= 0.0:
			_free(d)


func _slab(size: Vector3, c: Color, rough := 0.9) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	var mat := StandardMaterial3D.new()
	mat.albedo_color = c
	mat.roughness = rough
	if c.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	else:
		mat.albedo_texture = lv._tex("mossy_rock/mossy_rock_diff_1k.jpg")
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3.ONE * 0.5
	m.material_override = mat
	return m


func _use_vishvakarma(h: SliceHero, dir: Vector3) -> float:
	var p := h.position + dir * (1.9 if not pad.pointing() else clampf(((lv.aim_point() - h.position) * Vector3(1, 0, 1)).length(), 1.9, SPAN.vishvakarma))
	var floor_y: float = lv.world.floor_at(p + Vector3(0, 1.6, 0), 0.0, false).y
	var top := maxf(floor_y, h.position.y) + 1.25
	if top - lv.height_at(p.x, p.z) > 6.5 or top - floor_y < 0.4:
		wait.vishvakarma = 0.3
		return 0.0
	var tall := top - floor_y + 0.6
	var n := _slab(Vector3(1.7, tall, 1.7), Color(0.92, 0.86, 0.76))
	lv.add_child(n)
	n.position = Vector3(p.x, floor_y - tall * 0.5, p.z)
	n.rotation.y = atan2(dir.x, dir.z)
	n.create_tween().tween_property(n, "position:y", top - tall * 0.5, 0.16).set_trans(Tween.TRANS_BACK)
	var b := lv.world.add_box(Vector2(p.x, p.z), Vector2(0.85, 0.85), n.rotation.y, floor_y - 0.4, top)
	_made.append({"box": b, "node": n, "t": 26.0, "leaf": false})
	var stones := _made.filter(func(m): return not m.leaf)
	if stones.size() > 6:
		_unmake(stones[0])
	SliceFx.burst(lv, Vector3(p.x, floor_y, p.z), "dust", Vector3.UP, 1.5)
	lv.audio.play_at("slam", p, -2.0, 0.8)
	lv.kick(0.25)
	for d in lv.demons.duplicate():
		if is_instance_valid(d) and not d.dead and Vector2(d.position.x - p.x, d.position.z - p.z).length() < 1.5 + d.radius and absf(d.position.y - floor_y) < 1.5:
			_blow(d, 30.0, h.position, 3.0, "launch", 30.0)
	return 1.9


func _unmake(m: Dictionary) -> void:
	_made.erase(m)
	lv.world.boxes.erase(m.box)
	lv.world.raised.erase(m.box)
	if is_instance_valid(m.node):
		SliceFx.burst(lv, m.node.position, "water" if m.leaf else "dust", Vector3.UP, 0.6)
		m.node.queue_free()


func _use_ocean(h: SliceHero, dir: Vector3) -> float:
	var to := (lv.aim_point() - h.position) * Vector3(1, 0, 1)
	var spot := h.position + dir * clampf(to.length(), SEA_R + 0.7, 9.0) # before him, never round him
	var parts: bool = lv.missions.any(func(m): return m is SliceSurge and m.parts(h.position, dir))
	if parts: # the sea itself is there, and it opens
		return clampf(to.length(), 4.0, 9.0)
	_raise_sea(spot, h.position)
	var ahead: Vector3 = _seas.back().ahead
	lv.audio.play_at("ward", spot, 1.0, 0.6)
	lv.kick(0.25)
	for b in lv.bolts: # arrows and fire stop in the air
		if b.node.position.distance_to(spot) < 6.0:
			b.life = 0.0
	for d in lv.demons.duplicate():
		if is_instance_valid(d) and not d.dead and d.position.distance_to(spot) < SEA_R + 0.6 + d.radius and not d.state in ["dormant", "emerge", "blink", "held"]:
			ail(d, "wet", 9.0)
			if d is SliceBoss:
				_blow(d, 14.0, h.position, 1.0, "", 30.0)
				d.slowed = maxf(d.slowed, SEA_SECS) # it does not lift him, but he wades
				continue
			if _held.any(func(q): return q.who == d):
				continue
			_held.append({"who": d, "t": SEA_SECS - 0.12, "y": d.position.y, "at": spot, "ahead": ahead, "off": (d.position - spot) * Vector3(1, 0, 1)})
	return h.position.distance_to(spot)


const SEA_SECS := 4.0 ## how long the ocean holds
const SEA_R := 3.4

var _seas: Array = [] ## {node, t, at}


func _raise_sea(spot: Vector3, from: Vector3) -> void:
	var at := Vector3(spot.x, lv.world.floor_at(spot + Vector3(0, 1.0, 0), 0.3, false).y - 0.1, spot.z)
	var ahead := (spot - from) * Vector3(1, 0, 1)
	ahead = ahead.normalized() if ahead.length() > 0.1 else Vector3.BACK
	_seas.append({"node": SliceGodFx.sea(lv, at, SEA_R, from), "t": 0.0, "at": at, "wash": 0.0, "ahead": ahead, "broke": false})


## The wave rears up behind them, holds them on its face, falls, and runs out over the ground.
func _tick_sea(dt: float) -> void:
	const FOAM := [Color(0.86, 0.95, 0.95), Color(0.60, 0.82, 0.84)]
	for q in _seas.duplicate():
		q.t += dt
		q.wash -= dt
		SliceGodFx.sea_level(q.node, SEA_SECS - q.t, q.t)
		if not q.broke and q.t > SEA_SECS - 0.1: # the crest comes down
			q.broke = true
			SliceBits.of(lv).throw("drop", 60, q.at + Vector3(0, 0.9, 0), {"dir": Vector3.UP - q.ahead * 0.6, "spread": 40.0, "speed": [3.0, 7.5], "round": SEA_R * 0.7, "fall": 13.0, "drag": 0.5, "life": [0.6, 1.2], "size": [0.05, 0.14], "long": 0.9, "floor": q.at.y + 0.1, "colours": FOAM})
			SliceBits.of(lv).throw("puff", 16, q.at + Vector3(0, 0.9, 0), {"spread": 60.0, "speed": [0.6, 1.8], "round": SEA_R * 0.7, "fall": 1.4, "drag": 1.6, "life": [0.5, 0.9], "size": [0.25, 0.55], "colours": [Color(0.86, 0.95, 0.95)]})
			lv.audio.play_at("slam", q.at, -2.0, 0.6)
			lv.kick(0.3)
		if q.wash <= 0.0 and q.t > 0.25 and q.t < SEA_SECS - 0.3: # drops off its crest
			q.wash = 0.12
			var a := randf_range(-0.75, 0.75)
			SliceBits.of(lv).throw("drop", 5, q.at + (q.ahead as Vector3).rotated(Vector3.UP, a) * (SEA_R - 1.2) + Vector3(0, 3.1 * cos(a), 0), {"dir": Vector3.UP - q.ahead, "spread": 30.0, "speed": [1.0, 3.0], "round": 0.6, "fall": 12.0, "life": [0.4, 0.8], "size": [0.04, 0.09], "long": 0.6, "floor": q.at.y + 0.1, "colours": FOAM})
		if q.t >= SEA_SECS + 0.7:
			_seas.erase(q)
			q.node.queue_free()


func _use_garuda(h: SliceHero, _dir: Vector3) -> float:
	wings = 5.5
	if h.mover.grounded():
		h.mover.jump(Vector3.ZERO)
	h.mover.vel.y = 13.0
	h.mover.lift = 0.6
	h.poison = 0.0
	if not is_instance_valid(_wing_fx):
		_wing_fx = wear_wings(h, col("garuda"))
	SliceFx.burst(lv, h.position + Vector3(0, 1, 0), "gold", Vector3.UP, 1.4)
	lv.audio.play_at("swing2", h.position, 2.0, 0.45)
	if lv.elapsed >= _storm_at:
		_storm_at = lv.elapsed + 5.0
		storm(h, 7.0, 28.0)
	return 0.0


var _storm_at := 0.0


## Garuda's wings beat down: whoever stands close is thrown back and off his feet; on a tower, over its edge. A dive strikes harder (extras/wings.gd).
func storm(h: SliceHero, r: float, dmg: float) -> int:
	var hit := _before(h, h.forward(), r, 360.0)
	SliceBits.of(lv).wave(h.position + Vector3(0, 0.15, 0), r, Color(2.4, 1.7, 0.6), 0.5, true, 1.2)
	lv.loose.blast(h.position, r, 24.0)
	for d: SliceDemon in hit:
		_blow(d, dmg, h.position, 3.4, "down", 60.0)
	if not hit.is_empty():
		lv.kick(0.35, "finish")
		lv.hitstop(0.08)
	return hit.size()


## The wings on his back: they grow out of his shoulder blades and go with his chest, whatever he does.
static func wear_wings(h: SliceHero, c: Color) -> Node3D:
	var n := wing_pair(c)
	var sk := h.skel
	var bone := sk.find_bone("DEF-spine.003")
	var on := BoneAttachment3D.new()
	on.name = "Wings"
	on.bone_name = "DEF-spine.003"
	sk.add_child(on)
	var rest := sk.get_bone_global_rest(bone)
	var arms := (sk.get_bone_global_rest(sk.find_bone("DEF-upper_arm.L")).origin + sk.get_bone_global_rest(sk.find_bone("DEF-upper_arm.R")).origin) * 0.5
	n.transform = rest.affine_inverse() * Transform3D(Basis(), Vector3(0, arms.y - 0.06, rest.origin.z - 0.135)) # a finger deep in his back
	on.add_child(n)
	n.tree_exited.connect(on.queue_free)
	return n


## Two broad wings of light, also used by the step "flight".
static func wing_pair(c: Color) -> Node3D:
	var n := Node3D.new()
	n.position = Vector3(0, 1.35, -0.22)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.7
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 0.28
	for side in [-1.0, 1.0]:
		var wing := Node3D.new()
		wing.name = "L" if side < 0 else "R"
		n.add_child(wing)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var arm := func(k: float) -> Vector3: return Vector3(side * (0.12 + 1.75 * k), 0.30 * sin(k * PI * 0.85), 0.16 * sin(k * PI) - 0.10 * k)
		for row in 3: # the long flight feathers, and two shorter rows lying over them
			var many: int = [13, 11, 9][row]
			for i in many:
				var k := (i + 0.5) / many
				var root: Vector3 = arm.call(k) + Vector3(0, 0.014 * row, 0)
				var long: float = (0.62 + 0.62 * smoothstep(0.35, 0.95, k)) * [1.0, 0.56, 0.3][row]
				var out := deg_to_rad(lerpf(4.0, 74.0, k * k)) # the last ones point outwards
				var dir := Vector3(side * sin(out), -0.05, -cos(out))
				var col := c.darkened(0.42 - 0.18 * row).lerp(Color(1, 0.93, 0.72) if row == 2 else c, 0.25 * row)
				_plume(st, root, root + dir * long, 0.092 + 0.012 * row, col.darkened(0.10 * (i % 2)), col.lightened(0.22))
		for i in 6: # the arm that carries them
			var a: Vector3 = arm.call(i / 6.0)
			var b: Vector3 = arm.call((i + 1) / 6.0)
			var w := 0.055 * (1.0 - i / 8.0)
			for q in [[Vector3(0, w, 0), Vector3(0, 0, w)], [Vector3(0, 0, w), Vector3(0, -w, 0)], [Vector3(0, -w, 0), Vector3(0, 0, -w)], [Vector3(0, 0, -w), Vector3(0, w, 0)]]:
				_tri(st, a + q[0], b + q[0], b + q[1], c.lightened(0.12))
				_tri(st, a + q[0], b + q[1], a + q[1], c.lightened(0.12))
		var f := MeshInstance3D.new()
		f.mesh = st.commit()
		f.material_override = m
		wing.add_child(f)
	return n


## One feather: a blade folded a little along its quill, pointed at the end.
static func _plume(st: SurfaceTool, a: Vector3, b: Vector3, wide: float, col: Color, tip: Color) -> void:
	var dir := b - a
	var side := dir.cross(Vector3.UP).normalized() * wide
	var mid := a + dir * 0.62 + Vector3(0, 0.02, 0)
	for s in [-1.0, 1.0]:
		var low: Vector3 = side * s - Vector3(0, 0.012, 0)
		_tri(st, a, a + low * 0.5, mid, col)
		_tri(st, a + low * 0.5, mid + low, mid, col)
		_tri(st, mid, mid + low, b, tip)


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var up := (b - a).cross(c - a).normalized()
	for p in [a, b, c]:
		st.set_color(col)
		st.set_normal(up if up.y >= 0.0 else -up)
		st.add_vertex(p)


static func flap(w: Node3D, t: float, much := 0.35) -> void:
	if is_instance_valid(w):
		for side in [["L", 1.0], ["R", -1.0]]:
			(w.get_node(side[0]) as Node3D).rotation.z = side[1] * (sin(t * 5.0) * much - 0.12)


# ------------------------------------------------------------------ states of a foe
func has(d: SliceDemon, what: String) -> bool:
	return _mired.has(d) if what == "mud" else _ails.any(func(a): return a.who == d and a.what == what)


## fire: burns for so long; wet: lightning finds him; mud: his feet are held.
func ail(d: SliceDemon, what: String, secs: float) -> void:
	if d.dead:
		return
	if what == "mud":
		return _mire(d, secs)
	for a in _ails:
		if a.who == d and a.what == what:
			a.t = maxf(a.t, secs)
			return
	var fx: Node3D = null
	match what:
		"fire":
			if has(d, "wet"):
				_cure(d, "wet")
				return
			fx = SliceFx.carried_fire(d, Vector3(0, d.tall() * 0.45, 0))
	_ails.append({"who": d, "what": what, "t": secs, "tick": 0.4, "fx": fx})


func _cure(d: SliceDemon, what: String) -> void:
	if what == "mud":
		return _free(d)
	for a in _ails.duplicate():
		if a.who == d and a.what == what:
			_ails.erase(a)
			if is_instance_valid(a.fx):
				a.fx.queue_free()


## How much harder a blow lands because of what a god has done to him.
func share(d: SliceDemon, c: Dictionary) -> float:
	if c.get("gift", false):
		return 1.0
	if has(d, "mud") and c.dmg >= 20.0:
		_cure(d, "mud")
		SliceBits.of(lv).throw("shard", 40, d.position + Vector3(0, 0.3, 0), {"spread": 75.0, "speed": [2.5, 7.0], "out": [1.0, 4.0], "round": 0.6, "high": 0.6, "fall": 14.0, "drag": 0.5, "life": [0.5, 1.0], "size": [0.06, 0.2], "spin": 2.4, "floor": d.position.y + 0.03, "colours": [Color(0.17, 0.10, 0.055), Color(0.25, 0.16, 0.09), Color(0.36, 0.42, 0.44)]})
		lv.audio.play_at("hit1", d.position, 2.0, 0.7)
		lv.hud.toast("Caught in the mud!")
		for o in lv.demons.duplicate():
			if is_instance_valid(o) and o != d and not o.dead and o.position.distance_to(d.position) < 3.2:
				_blow(o, 16.0, d.position, 1.6)
		return 1.9
	if burns > 0.0:
		ail(d, "fire", 4.0)
		return 1.2
	return 1.0


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	_age += dt
	var real := dt / maxf(Engine.time_scale, 0.01)
	_tick_sight()
	if _after and not Input.is_action_pressed("s_attack") and not Input.is_action_pressed("s_heavy"):
		_after = false
	for k in wait:
		wait[k] = maxf(0.0, wait[k] - real)
	var raining: bool = lv.weather.now.get("rain", 0.0) > 0.4
	for a in _ails.duplicate():
		if not is_instance_valid(a.who) or a.who.dead:
			if is_instance_valid(a.fx):
				a.fx.queue_free()
			_ails.erase(a)
			continue
		a.t -= dt
		a.tick -= dt
		if a.what == "fire" and a.tick <= 0.0:
			a.tick = 0.5
			if a.who.hp > 4.0 or not a.who is SliceBoss:
				a.who.take_hit(3.5, a.who.position + Vector3(0.05, 0, 0), 0.0, "", 0.0)
		if a.t <= 0.0:
			if is_instance_valid(a.fx):
				a.fx.queue_free()
			_ails.erase(a)
	if raining and have.has("indra"): # everybody out here is wet
		for d in lv.demons:
			if is_instance_valid(d) and not d.dead and d.position.distance_to(lv.hero.position) < 25.0:
				ail(d, "wet", 1.0)
	_tick_mud(dt)
	for m in _made.duplicate():
		m.t -= dt
		if m.t <= 0.0 or m.leaf and SliceCountry.WATER > m.box.y1 + 0.4:
			_unmake(m)
	for q in _held.duplicate():
		q.t -= dt
		if not is_instance_valid(q.who) or q.who.dead or q.t <= 0.0:
			_held.erase(q)
			if is_instance_valid(q.who) and not q.who.dead:
				_blow(q.who, 24.0, q.who.position + Vector3(0.1, 0, 0), 1.5, "down", 30.0)
				lv.ground_impact(q.who.position, 1.2)
			continue
		# it lifts them on to its face, and they roll there, helpless, until it falls
		var rose := smoothstep(0.1, 0.8, SEA_SECS - q.t)
		var up := rose * (1.15 - 0.3 * smoothstep(1.0, 0.0, q.t))
		var side: Vector3 = (q.ahead as Vector3).cross(Vector3.UP)
		var to: Vector3 = (q.ahead as Vector3) * (1.25 + 0.2 * sin(q.t * 2.1)) + side * clampf((q.off as Vector3).dot(side), -2.1, 2.1)
		var off: Vector3 = (q.off as Vector3).lerp(to, rose)
		q.who.position = Vector3(q.at.x + off.x, q.y + up + sin(q.t * 3.0 + q.off.x) * 0.16, q.at.z + off.z)
		q.who.held_still()
	_tick_sea(dt)
	burns = maxf(0.0, burns - dt)
	if is_instance_valid(_fire_fx):
		_fire_fx.global_position = lv.hero.arsenal.hot_end()
		if burns <= 0.0:
			_fire_fx.queue_free()
	_tick_wings(dt)
	if twin:
		_twin_t -= dt
		(twin as SliceVanara).tick_common(dt)
		if (twin as SliceVanara).action == "":
			(twin as SliceVanara).play_clip("Idle", 0.2)
		if _twin_t <= 0.0:
			_drop_twin()


func _tick_wings(dt: float) -> void:
	if wings <= 0.0:
		if is_instance_valid(_wing_fx):
			_wing_fx.queue_free()
			_wing_fx = null
		return
	wings -= dt
	var h := lv.hero
	flap(_wing_fx, lv.elapsed)
	if h.mover.state == "air": # held jump rises a little, else a long glide
		if Input.is_action_pressed("s_jump") and h.input_enabled and h.position.y - lv.height_at(h.position.x, h.position.z) < 9.0:
			h.mover.vel.y = move_toward(h.mover.vel.y, 4.5, dt * 30.0)
		else:
			h.mover.vel.y = maxf(h.mover.vel.y, -2.4)
	elif h.mover.grounded() and wings < 4.8:
		wings = 0.0


# ------------------------------------------------------------------ light in the air
func _streak(a: Vector3, b: Vector3, wide: float, c: Color, secs: float) -> void:
	streak(lv, a, b, wide, c, secs)


static func streak(on: Node3D, a: Vector3, b: Vector3, wide: float, c: Color, secs: float) -> void:
	SliceGodFx.beam(on, a, b, wide, c, secs)
