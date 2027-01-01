class_name SliceBout
extends SliceTask
## The step "bout": a wrestling match with somebody who must not be hurt (chapter 7: Dadhimukha, his father's old uncle; Valmiki,
## Sundara Kanda 62). Angada lays his mace down and moves freely. The other comes in one of three ways:
##   stick   up it goes, a white flash, and down: turn it aside, and he stands open
##   twice   the same, but the second blow follows at once
##   arms    he comes with open arms to take hold: step aside, and he stumbles past and stands open
## Open: go to him, [s_interact] takes hold, hold it, and he goes over. "falls" times. Whoever fails is thrown himself and loses
## nothing but the moment; the bout cannot be lost.
## call: the goal before it begins. who: whose body and way of moving. name: as the screen calls him. from: [x, z] where he comes from. rounds: [[ways in turn], ...]
## for each fall. sits: when it is over he sits down and eats with them. says: {"begin", "blow" (Angada, when he wants to strike), "fall": [after each fall]}, each [who, words].

const REACH := 2.1 ## how near his stick reaches
const GRIP := 2.6 ## how near Angada must be to take hold
const FLIGHT := 0.55 ## seconds he is in the air when he is thrown
const FLAT := 1.05 ## where in "Hit_Knockback" he lies flat
const DOWN := 2.1 ## seconds from the throw till he gets up
const PUSH := 0.85 ## seconds he must be held till he goes over
const OPEN := 2.4 ## seconds he stands open

var him: SliceVanara
var state := "" ## come, round, rush, swing, arms, past, open, clinch, down, up
var wins := 0
var thrown := 0 ## how often Angada himself was thrown
var turned := 0 ## blows of the stick turned aside
var _t := 0.0
var _n := 0 ## which way he comes next in this round
var _again := false ## a second blow follows
var _flashed := false
var _run := Vector3.ZERO
var _push := 0.0
var _round := 1.0
var _told := false
var _sitting: SliceVanara ## "sits": where he stays when it is over


func first() -> Dictionary:
	return {"goal": "Throw him three times without hurting him", "call": "Go to him", "falls": 3, "who": "dadhimukha", "name": "Dadhimukha", "from": [], "sits": false, "says": {},
		"rounds": [["stick"], ["arms", "stick"], ["twice", "arms"]]}


func start() -> void:
	super()
	_leave()


func goals() -> Array:
	return [] if done or waits() or him else [_at(d.area)]


func reset() -> void:
	super()
	_leave()


func _leave() -> void:
	if him:
		him.queue_free()
		lv.hero.bare_hands(false)
		if state == "clinch":
			_let_go()
	him = null
	state = ""
	wins = 0


func _go(what: String, secs := 0.0) -> void:
	state = what
	_t = secs


func _begin() -> void:
	_enter()
	him = SliceVanara.new()
	him.set_meta("who", d.who)
	add_child(him)
	him.setup("runner")
	him.position = _at(d.from if not d.from.is_empty() else d.area)
	lv.hero.bare_hands(true)
	_n = 0
	_say("begin")
	_go("come")


func _say(what: String, i := -1) -> void:
	var w: Array = d.says.get(what, [])
	if i >= 0:
		w = w[i] if i < w.size() else []
	if not w.is_empty():
		lv.hud.say(w[0], w[1], 3.6)


func tick(dt: float) -> bool:
	if done or waits():
		return false
	var h := lv.hero
	if him == null:
		if area_dist(h.position) > 0.0 or not h.mover.grounded():
			lv.hud.objective(d.call)
			return true
		_begin()
	if area_dist(h.position) > 14.0 and state != "clinch": # he has run away from it: begin again when he comes back
		_leave()
		return true
	lv.hud.objective("%s    %d / %d" % [d.goal, wins, d.falls])
	h.bare_hands(true)
	_t -= dt
	him.tick_common(dt)
	var to := (h.position - him.position) * Vector3(1, 0, 1)
	var far := to.length()
	var dir := to / maxf(far, 0.01)
	_words(far)
	if Input.is_action_just_pressed("s_attack") and not _told:
		_told = true
		_say("blow")
	call("_on_" + state, dt, dir, far)
	if him and state != "clinch":
		him.position = lv.world.collide(him.position, 0.45).p
		him.position.y = lv.height_at(him.position.x, him.position.z) + _air()
	return true


func _words(far: float) -> void:
	var now := 0
	if state == "arms":
		now = 1
	elif state in ["open", "past", "clinch"]:
		now = 2
	lv.guide.steps(["He lifts his stick, white flash:  [s_parry]", "He comes with open arms:  step aside  [s_dodge]", "He is open:  go to him and hold  [s_interact]"], now)
	if state == "open" and far < GRIP or state == "clinch":
		lv.guide.hold("s_interact", "Throw him" if state == "clinch" else "Take hold of him", _push / PUSH)


# ------------------------------------------------------------------ what he does
func _step(dir: Vector3, speed: float, dt: float, clip := "Jog_Fwd") -> void:
	him.position += dir * speed * dt
	him.play_clip(clip, 0.15, him.stride_rate(clip, speed) if him.has_method("stride_rate") else 1.0)


func _on_come(dt: float, dir: Vector3, far: float) -> void:
	him.turn_towards(dir, dt, 8.0)
	_step(dir, 3.4, dt)
	if far < 4.6:
		_round = 1.0 if randf() < 0.5 else -1.0
		_go("round", 1.2)


## Round him, looking for a way in.
func _on_round(dt: float, dir: Vector3, far: float) -> void:
	him.turn_towards(dir, dt, 8.0)
	var side := dir.cross(Vector3.UP) * _round
	_step((side + dir * clampf((far - 4.2) * 0.6, -0.8, 1.6)).normalized(), 1.7, dt, "Walk")
	if _t <= 0.0 and not lv.in_scene():
		var ways: Array = d.rounds[mini(wins, d.rounds.size() - 1)]
		var way: String = ways[_n % ways.size()]
		_n += 1
		_again = way == "twice"
		if way == "arms":
			_arms(dir)
		else:
			_go("rush", 2.5)


func _on_rush(dt: float, dir: Vector3, far: float) -> void:
	him.turn_towards(dir, dt, 10.0)
	_step(dir, 4.6, dt)
	if far < 1.9:
		_swing(0.95)
	elif _t <= 0.0:
		_go("round", 0.6)


func _swing(secs: float) -> void:
	_go("swing", secs)
	_flashed = false
	var l: float = him.anim.get_animation("Sword_Attack").length
	him.play_action("Sword_Attack", l * 0.42 / secs, 0.12) # the stick is down when the time is up


func _on_swing(dt: float, dir: Vector3, far: float) -> void:
	var h := lv.hero
	if _t > 0.25:
		him.turn_towards(dir, dt, 7.0)
		if far > 1.5:
			him.position += dir * 1.6 * dt
	if not _flashed and _t <= h.parry.lead():
		_flashed = true
		var top := him.global_position + Vector3(0, him.tall() + 0.35, 0)
		SliceBits.of(lv).star(top + (lv.cam.global_position - top).normalized() * 0.4, 0.95, Color(3.2, 3.0, 2.4), 0.26)
	if _t > 0.0:
		return
	if far < REACH and h.parry.turns():
		turned += 1
		h.facing = atan2(-dir.x, -dir.z)
		h.parry.drop()
		h.play_action("Gada_Parry", 1.0, 0.0)
		h.invuln = maxf(h.invuln, 0.4)
		_clack()
		if _again:
			_again = false
			_swing(0.8)
			return
		him.play_action("Hit_Chest", 1.0, 0.05)
		him.position -= dir * 0.5
		return _go("open", OPEN)
	if far < REACH and h.dodge_t <= 0.0:
		return _he_throws(dir)
	_again = false # past him: he has to pull his stick back
	_go("open", OPEN * 0.6)


func _arms(dir: Vector3) -> void:
	_go("arms", 0.7)
	_run = Vector3.ZERO
	_flashed = false
	him.play_action("Talk_Loud", 1.6, 0.12)
	var at := him.global_position + Vector3(0, him.tall() + 0.3, 0)
	SliceBits.of(lv).star(at + (lv.cam.global_position - at).normalized() * 0.4, 0.8, Color(3.0, 0.5, 0.25), 0.3)


## First he gathers himself, then he runs straight on: he cannot turn any more.
func _on_arms(dt: float, dir: Vector3, far: float) -> void:
	var h := lv.hero
	if _t > 0.0:
		him.turn_towards(dir, dt, 9.0)
		return
	if _run == Vector3.ZERO:
		_run = dir
		him.stop_action()
	_step(_run, 7.4, dt)
	him.turn_towards(_run, dt, 12.0)
	if far < 1.05 and h.dodge_t <= 0.0 and h.mover.grounded():
		return _he_throws(_run)
	if _t < -0.55 and dir.dot(_run) < 0.0 or _t < -1.3: # past him
		_go("past", 0.35)
		him.play_action("Hit_Chest", 1.0, 0.1)
		SliceFx.burst(lv, him.position, "dust", _run, 0.8)


func _on_past(dt: float, _dir: Vector3, _far: float) -> void:
	him.position += _run * 3.0 * maxf(0.0, _t / 0.35) * dt
	if _t <= 0.0:
		_go("open", OPEN)


func _he_throws(dir: Vector3) -> void:
	thrown += 1
	lv.hero.invuln = 0.0
	lv.hero.knock(dir)
	lv.hero.mover.shove(dir * 1.2)
	lv.kick(0.25)
	lv.audio.play_at("hit0", lv.hero.global_position, -4.0, 0.8)
	_again = false
	_go("round", 1.9)
	if thrown in [2, 4]:
		lv.hud.toast("Red flash: step aside. White flash: turn the stick aside")


func _on_open(dt: float, dir: Vector3, far: float) -> void:
	him.turn_towards(dir, dt, 1.5)
	him.play_clip("Idle", 0.2)
	if far < GRIP and Input.is_action_pressed("s_interact") and lv.hero.mover.grounded():
		_push = 0.0
		lv.hero._end_attack()
		lv.hero.mounted = true
		lv.audio.play_at("swing0", him.global_position, -6.0, 0.8)
		return _go("clinch", 3.0)
	if _t <= 0.0:
		_go("round", 0.9)


## Chest to chest. Held long enough he goes over Angada's hip; let go, and the old man is free again.
func _on_clinch(dt: float, dir: Vector3, far: float) -> void:
	var h := lv.hero
	var gap := far - 0.95
	him.position += dir * gap * minf(1.0, dt * 9.0)
	him.position.y = lv.height_at(him.position.x, him.position.z)
	h.facing = atan2(-dir.x, -dir.z)
	h.rotation.y = h.facing
	him.rotation.y = atan2(dir.x, dir.z)
	h.play_clip("Push", 0.12)
	him.play_clip("Push", 0.12)
	if not Input.is_action_pressed("s_interact"):
		_let_go()
		return _go("round", 0.8)
	_push += dt
	if _push < PUSH:
		return
	_let_go()
	wins += 1
	_n = 0
	h.play_action("Gada_Parry", 0.9, 0.05)
	him.play_action("Hit_Knockback", FLAT / FLIGHT * 0.9, 0.05)
	_run = dir.rotated(Vector3.UP, 0.5) * -1.0
	lv.kick(0.35)
	lv.hitstop(0.08)
	lv.audio.play_at("swing0", him.global_position, -2.0, 0.7)
	_go("down", DOWN)


func _let_go() -> void:
	lv.hero.mounted = false
	lv.hero.mover.place(lv.hero.position)


## How high he is on his way through the air.
func _air() -> float:
	var k := (DOWN - _t) / FLIGHT
	return 4.0 * 0.95 * k * (1.0 - k) if state == "down" and k > 0.0 and k < 1.0 else 0.0


## He flies out of Angada's arms, lands on his back in the grass and stays there for a moment.
func _on_down(dt: float, _dir: Vector3, _far: float) -> void:
	var gone := DOWN - _t
	if gone < FLIGHT:
		him.position += _run * 5.4 * dt
	elif gone - dt < FLIGHT:
		lv.kick(0.35)
		lv.audio.play_at("slam", him.global_position, -4.0, 1.2)
		SliceFx.burst(lv, him.global_position + Vector3(0, 0.2, 0), "dust", Vector3.UP, 1.3)
		_say("fall", wins - 1)
	if him.anim.current_animation == "Hit_Knockback" and him.anim.current_animation_position >= FLAT:
		him.anim.speed_scale = 0.0 # flat on his back
		him.action_left = maxf(him.action_left, 0.2)
	if _t > 0.0:
		return
	if wins >= int(d.falls):
		lv.hero.bare_hands(false)
		if d.sits: # he has had enough: he sits down in the grass and eats with them
			him.play_clip("Sit_Eat", 0.3)
			_sitting = him
		else:
			him.queue_free() # the scene that follows has him on his feet
		him = null
		return _finish()
	him.play_action("Get_Up", 1.2, 0.15)
	_go("up", 1.4)


func _on_up(dt: float, dir: Vector3, _far: float) -> void:
	him.turn_towards(dir, dt, 3.0)
	if _t <= 0.0:
		_go("round", 0.9)


func _clack() -> void:
	var at := (him.global_position + lv.hero.global_position) * 0.5 + Vector3(0, 1.5, 0)
	SliceBits.of(lv).star(at, 0.5, Color(2.8, 1.5, 0.35), 0.07)
	SliceFx.burst(lv, at, "dust", Vector3.UP, 0.6)
	lv.hitstop(0.07)
	lv.audio.play_at("hit0", at, -2.0, 1.5)
