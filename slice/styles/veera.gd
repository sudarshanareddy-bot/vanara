class_name SliceVeera
extends RefCounted
## Veera, the hero: whirlwind, shockwave, answering blow, elephant's charge, warrior's fire, no escape.
## The blows' own lines are in moveset.gd (v_whirl, v_rush).

const TURNS := 5 ## how often he goes round at most
const READY := 3.0 ## seconds in which the blow after a parry is charged
const FIRE := 8.0

var s: SliceStyles
var turns := 0
var ready := 0.0
var fire := 0.0
var _after_dodge := 0.0
var _wish := 0.0 ## a heavy blow asked for while he still rolls
var _parry: SliceParry
var _waves: Array[Dictionary] = []
var _met: Array = [] ## whom this charge has struck


func _init(styles: SliceStyles) -> void:
	s = styles


func clear() -> void:
	_waves.clear()
	ready = 0.0
	fire = 0.0
	turns = 0


func tick(dt: float) -> void:
	var h := s.lv.hero
	if h.parry != _parry:
		_parry = h.parry
		_parry.met.connect(_turned)
	ready = maxf(0.0, ready - dt)
	fire = maxf(0.0, fire - dt)
	_after_dodge = 0.3 if h.dodge_t > 0.0 else maxf(0.0, _after_dodge - dt)
	_wish = maxf(0.0, _wish - dt)
	if h.dodge_t > 0.0 and s.has("v_rush") and h.input_enabled and Input.is_action_just_pressed("s_heavy"):
		_wish = 0.45
	if _wish > 0.0 and h.dodge_t <= 0.3 and not h.attacking():
		_wish = 0.0
		h.start_attack(true)
	if h.move_id == "v_rush" and h.ct > 0.08:
		_plough(h)
	if fire > 0.0 and randf() < dt * 20.0:
		SliceFx.burst(s.lv, h.arsenal.tip(), "embers", Vector3.UP, 0.25)
	for w in _waves.duplicate():
		_run(w, dt)


func swap(id: String) -> String:
	var h := s.lv.hero
	if not h.finishing.is_empty() or not h.weapon in h.MACES:
		return id
	var kit: Dictionary = SliceMoves.KIT[h.weapon]
	if ready > 0.0 and (id == kit.heavy or id in kit.after):
		return kit.heavy
	if s.has("v_rush") and h.dodge_t <= 0.0 and _after_dodge > 0.0 and id == kit.heavy:
		return "v_rush"
	return id


## Out of a roll: heavy is not the same as light.
func out_of_dodge(heavy: bool) -> String:
	return "v_rush" if heavy and s.has("v_rush") and s.lv.hero.weapon in s.lv.hero.MACES else ""


func began() -> void:
	var h := s.lv.hero
	if h.move_id == "v_rush":
		_met.clear()
		h.lunge = h.aim * 15.0
		SliceFx.burst(s.lv, h.position, "dust", -h.aim, 1.4)
	elif ready > 0.0 and h.mv.has("hold"):
		ready = 0.0
		h.charge = 1.0
		h._charged_fx = true
		SliceFx.burst(s.lv, h.arsenal.tip(), "gold", Vector3.UP, 0.7)
	if h.move_id != "v_whirl":
		turns = 0


func haste() -> float:
	return 1.35 if fire > 0.0 and s.lv.hero.mv.get("shape", "") != "shot" else 1.0


## The spin has struck once. Held, the button sends him round again.
func round_again() -> bool:
	var h := s.lv.hero
	if not s.has("v_whirl") or not h.finishing.is_empty() or not h.move_id in ["g_spin", "c_whirl", "v_whirl"] or turns >= TURNS:
		return false
	if h.ct < (0.62 if h.move_id == "v_whirl" else 0.66) or not (Input.is_action_pressed("s_heavy") and h.input_enabled):
		return false
	turns += 1
	var aim := h.aim
	var face := h.facing
	h._begin_move("v_whirl", true)
	h.aim = aim
	h.facing = face
	h.lunge = Vector3.ZERO
	SliceFx.burst(s.lv, h.position, "dust", Vector3.UP, 0.5)
	return true


func landed(c: Dictionary) -> void:
	var h := s.lv.hero
	if s.has("v_shock") and c.shape == "slam" and float(c.get("charge", 0.0)) > 0.95 and h.weapon in h.MACES and s.bhakta.tree_t <= 0.0:
		_waves.append({"at": h.position + h.forward() * 2.0, "way": h.forward(), "went": 0.0, "next": 0.0, "hit": []})


func _run(w: Dictionary, dt: float) -> void:
	var lv := s.lv
	var step := 15.0 * dt
	w.at += w.way * step
	w.went += step
	var y: float = lv.world.floor_at(w.at + Vector3(0, 0.8, 0), 0.3, false).y
	if w.went > 11.0 or absf(y - w.at.y) > 1.2 or lv.world.solid(w.at + Vector3(0, 0.8, 0)):
		_waves.erase(w)
		return
	w.at.y = y
	if w.went >= w.next:
		w.next += 1.2
		SliceFx.crack(lv, w.at, 1.1)
		SliceFx.burst(lv, w.at + Vector3(0, 0.1, 0), "dust", Vector3.UP, 1.1)
		SliceFx.burst(lv, w.at + Vector3(0, 0.1, 0), "chips", Vector3.UP, 0.8)
	for e in s.near(w.at, 1.2):
		if not e in w.hit:
			w.hit.append(e)
			lv._hurt(e, {"dmg": 26.0, "power": 1.6, "effect": "down", "poise": 18.0, "shape": "wave"}, 1.0, w.at - w.way, e.global_position + Vector3(0, minf(e.tall() * 0.5, 1.2), 0))
			lv.hitstop(0.05)


func _turned(foe: SliceDemon, clean: bool) -> void:
	if not clean or not s.has("v_answer"):
		return
	var lv := s.lv
	var h := lv.hero
	ready = READY
	SliceGround.spread(lv, h.position, 4.5, Color(1.5, 1.0, 0.38), 0.25, 0.35, 0.12, true)
	for e in s.near(h.position, 4.5):
		if e != foe:
			e.take_hit(6.0, h.position, 2.4, "down", 10.0)


## He runs through them: whoever stands in his way is thrown aside, not only the first.
func _plough(h: SliceHero) -> void:
	for e in s.near(h.position + h.aim * 0.8, 1.3):
		if not e in _met:
			_met.append(e)
			s.lv._hurt(e, {"dmg": 24.0, "power": 2.6, "effect": "down", "poise": 18.0, "shape": "line"}, 1.0, h.position - h.aim, e.global_position + Vector3(0, minf(e.tall() * 0.6, 1.4), 0))
			s.lv.hitstop(0.06)
			s.lv.kick(0.2, "heavy")


## A finisher has ended one of them.
func finished(was: SliceDemon) -> void:
	var h := s.lv.hero
	if s.has("v_fire"):
		fire = FIRE
		SliceFx.burst(s.lv, h.arsenal.tip(), "embers", Vector3.UP, 1.0)
	if not s.has("v_escape"):
		return
	SliceGround.spread(s.lv, h.position, 5.5, Color(1.5, 0.7, 0.25), 0.3, 0.4, 0.12, true)
	for e in s.near(h.position, 5.5):
		if e == was or e.group == "boss" or e.hp > e.max_hp * 0.6 or e.state in ["launched", "stunned"]:
			continue
		e.laid_open()
