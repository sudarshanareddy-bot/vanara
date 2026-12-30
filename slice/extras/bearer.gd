extends SliceExtra
## Somebody who cannot go on his own feet is carried in both arms. With him one walks: no blow, no climb, no double
## jump, and never over an edge. He can be set down and picked up again anywhere on firm ground, so the way has to be made for him.
##   folk: {"id", "look", "who": whose card and voice, "name", "at": [x, z], "yaw", "to": [x, z], "near": metres round it,
##          "heavy": true (no jump at all) | false (one jump), "sits": clip while he waits ("still:<clip>" = only its first picture), "lift": what the button says,
##          "says": his first words in the arms, "there": his words when he is brought home, "gone": true (somebody takes him from there)}
##   "when": facts before anybody can be lifted.  "why": the reason on the strip of moves
## Done, and "opens" hears of it, when all are where they should be.

const PACE := 0.5 ## of his run
const HOLD := {"up": 1.02, "ahead": 0.36}

var folk: Array = []
var held := {}
var _k := 0.0 ## 0..1: lifted
var _from := Vector3.ZERO
var _rule := {}
var _cool := 0.0
var _shown := false


func first() -> Dictionary:
	return {"folk": [], "when": [], "why": "He has somebody in his arms"}


func keeps_clear(x: float, z: float) -> bool:
	for q in d.folk:
		if Vector2(q.at[0] - x, q.at[1] - z).length() < 3.0 or Vector2(q.to[0] - x, q.to[1] - z).length() < 3.5:
			return true
	return false


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	for q in d.folk:
		q = SlicePlan.filled(q, {"who": q.id, "look": "runner", "name": "", "yaw": 0.0, "near": 2.6, "heavy": true, "sits": "Sit", "lift": "Lift him", "says": "", "there": "", "gone": false, "size": 1.0, "tint": "ffffff", "lie": [0.0, 0.0, 0.0]})
		var f := SliceVanara.new()
		f.set_meta("who", q.who)
		add_child(f)
		f.setup(q.look, Color(q.tint))
		f.scale = Vector3.ONE * float(q.size)
		f.position = lv.ground(q.at)
		f.rotation.y = deg_to_rad(q.yaw)
		folk.append({"q": q, "f": f, "home": false})
	_see()


func _see() -> void:
	_shown = lv.story.holds(d.when)
	for m in folk:
		m.f.visible = _shown and not (m.home and m.q.gone)


func pace() -> float:
	return PACE if held.q.heavy else PACE * 1.35


## Where people sit on the ground: a slab is not drawn over them.
func sitting() -> Array:
	return folk.filter(func(m): return _shown and not is_same(m, held) and m.f.visible).map(func(m): return m.f.position)


func tick(dt: float) -> void:
	if _shown != lv.story.holds(d.when):
		_see()
	if not _shown:
		return
	var h := lv.hero
	_cool = maxf(0.0, _cool - dt)
	if not held.is_empty():
		_carry(dt)
		return
	for m in folk:
		if not m.f.visible:
			continue
		_poses(m, m.q.sits if not m.home else m.q.get("sits_home", m.q.sits))
		var off: Vector3 = h.position - m.f.position
		if m.home or on or _cool > 0.0 or absf(off.y) > 1.2 or (off * Vector3(1, 0, 1)).length() > 2.0 or not h.mover.grounded() or h.attacking() or not h.input_enabled:
			continue
		lv.tip = "[s_interact]  " + m.q.lift
		if Input.is_action_just_pressed("s_interact"):
			lift(m)
			return


## "still:<clip>": held in the first picture of it.
func _poses(m: Dictionary, clip: String) -> void:
	if clip.begins_with("still:"):
		load("res://slice/extras/bird_on_ledge.gd").hold_still(m.f, clip.get_slice(":", 1))
	else:
		m.f.play_clip(clip, 0.4)


func lift(m: Dictionary) -> void:
	var h := lv.hero
	held = m
	_k = 0.0
	_cool = 0.4
	_from = m.f.position
	h.crouching = false
	h.stop_action()
	h.bears = self
	h.mover.careful = true
	var off := ["double", "climb", "trees", "dash", "strike", "power"]
	if m.q.heavy:
		off.push_front("jump")
	_rule = SlicePlan.filled({"off": off, "why": d.why}, SliceLimits.FIRST)
	lv.limits._rules.append(_rule)
	if m.q.says != "" and not m.has("spoke"):
		m.spoke = true
		lv.hud.say(m.q.name, m.q.says, 4.5, m.f)


func _carry(dt: float) -> void:
	var h := lv.hero
	var f: SliceVanara = held.f
	_k = minf(1.0, _k + dt / 0.7)
	var ahead := h.forward()
	var k := smoothstep(0.0, 1.0, _k)
	var spine := h.skel.global_transform * h.skel.get_bone_global_pose(h.skel.find_bone("DEF-spine.003")).origin
	var lie: Array = held.q.lie
	var to := Vector3(h.position.x, maxf(spine.y - 0.2, h.position.y + 0.7), h.position.z) + ahead * (HOLD.ahead + float(lie[2])) + Vector3.UP * float(lie[1])
	var side := Vector3(ahead.z, 0, -ahead.x)
	var turn := Basis(Vector3.UP, atan2(side.x, side.z)) # he lies across, his head at the left arm
	if f.has_meta("poly") or held.q.look != "vulture":
		turn = turn * Basis(Vector3.RIGHT, -0.75)
		to -= turn * Vector3(0, 0.12, 0) * f.scale.y
	else:
		turn = Basis(Vector3.UP, h.facing) # the bird sits up against his chest and looks ahead
	f.global_transform = Transform3D((Basis(Vector3.UP, f.rotation.y).slerp(turn.orthonormalized(), k)).scaled(Vector3.ONE * float(held.q.size)), _from.lerp(to, k))
	_poses(held, held.q.sits)
	if h.dead:
		return put_down(true)
	var there := Vector2(h.position.x - held.q.to[0], h.position.z - held.q.to[1]).length() < float(held.q.near)
	if there and h.mover.grounded() and _k >= 1.0:
		held.home = true
		put_down()
		return
	lv.tip = "[s_interact]  Set %s down" % held.q.get("whom", "him")
	if Input.is_action_just_pressed("s_interact") and _cool <= 0.0 and h.mover.grounded() and h.input_enabled:
		put_down()


## On firm ground beside him; if there is none before him, then where he stands himself.
func put_down(fell := false) -> void:
	var h := lv.hero
	var m := held
	var at := h.position
	for turn in [0.0, 0.6, -0.6, 1.2, -1.2, 2.0, -2.0, PI]:
		var p := h.position + h.forward().rotated(Vector3.UP, turn) * 0.95
		if SliceMover.sure(lv.world, h.position, p) and lv.world.collide(p, 0.35).n == Vector3.ZERO:
			at = Vector3(p.x, lv.world.floor_at(Vector3(p.x, h.position.y, p.z), 0.5, false).y, p.z)
			break
	if fell:
		at = lv.ground(m.q.at)
	held = {}
	_cool = 0.4
	h.bears = null
	h.mover.careful = false
	lv.limits._rules.erase(_rule)
	m.f.global_transform = Transform3D(Basis(Vector3.UP, h.facing).scaled(Vector3.ONE * float(m.q.size)), at)
	m.f.facing = h.facing
	if m.home:
		if m.q.there != "":
			lv.hud.say(m.q.name, m.q.there, 4.5, m.f)
		if m.q.gone:
			var w := create_tween()
			w.tween_interval(4.0)
			w.tween_callback(func() -> void: m.f.visible = false)
		lv.progress.want()
		if folk.all(func(q): return q.home):
			finish()


func again() -> void:
	if not held.is_empty():
		put_down(true)


## Where the next one waits, or where he should be brought.
func sign_at() -> Vector3:
	if not held.is_empty():
		return lv.ground(held.q.to)
	for m in folk:
		if not m.home:
			return m.f.position
	return global_position


func memory() -> Dictionary:
	return {"on": on, "folk": folk.map(func(m): return [m.f.position.x, m.f.position.y, m.f.position.z, m.home] if not is_same(m, held) else [m.q.at[0], lv.height_at(m.q.at[0], m.q.at[1]), m.q.at[1], false])}


func recall(m: Dictionary) -> void:
	super(m)
	var all: Array = m.get("folk", [])
	for i in mini(all.size(), folk.size()):
		folk[i].f.position = Vector3(all[i][0], all[i][1], all[i][2])
		folk[i].home = all[i][3]
	_see()
