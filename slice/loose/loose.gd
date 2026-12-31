class_name SliceLoose
extends Node3D
## Things that lie about and can be lifted, carried overhead and thrown:
## stones, boulders, logs, clay pots, fire pots, and rakshasas taken in silence.
## What each one weighs and does is a line in loose.json. A level places them
## with "loose": [[kind, x, z], ...] in its file. Anybody may also lay one down
## while the game runs: lay(kind, at).

const FILE := "res://slice/loose/loose.json"
const REACH := 1.7
const LIES := 45.0 ## seconds a silently slain rakshasa lies before he burns away
const GRAVITY := 20.0
const DOTS := 16
const BELLY := 0.24 ## how far before his spine a held thing begins
const CROWN := 1.97 ## how high the under side of a thing is that he carries overhead

static var book: Dictionary = {}


## One of them.
class Thing:
	var kind := ""
	var d: Dictionary ## its line in the book
	var node: Node3D
	var home := Vector3.ZERO
	var placed := false ## part of the level: it comes back
	var state := "lies" ## lies, held, flies, rolls, gone
	var vel := Vector3.ZERO
	var t := 0.0
	var spin := 0.0
	var turn := 0.0
	var struck: Array = [] ## whom it has hit on this throw
	var who: SliceDemon ## the body it is
	var seen_by: Array = [] ## who has found this body
	var bulk := Vector2(-1, 0) ## half as wide, and how high; measured when it is first asked for
	var box := AABB() ## its true size round its own middle, as it lies in his hands; measured when he lifts it


var lv: SliceLevel
var all: Array[Thing] = []
var held: Thing ## what he carries now
var _lift_t := 0.0
var _throw_t := -1.0
var _after := 0.0 ## his hands stay empty until the throw is over
var _aim_to := Vector3.ZERO
var _prey: SliceDemon ## whom he means to hit, if anybody
var _prey_at := Vector3.ZERO ## where that one stood last frame
var _prey_v := Vector3.ZERO ## and how fast he runs
var _from := Vector3.ZERO
var _dots: Array[MeshInstance3D] = []
var _ring: MeshInstance3D
var fires: Array = [] ## {node, at, r, t, tick}: burning ground


static func read() -> Dictionary:
	if book.is_empty():
		book = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	return book


func setup(level: SliceLevel) -> void:
	lv = level
	read()
	for q in lv.plan.d.loose:
		if book.has(q[0]) and q[0] != "_":
			var th := lay(q[0], lv.ground([q[1], q[2]]))
			th.placed = true
	if lv.plan.d.loose.is_empty() and not lv.plan.d.realm in ["court"]:
		_strew.call_deferred()
	_build_aim()


## Puts one down here.
func lay(kind: String, at: Vector3) -> Thing:
	var th := Thing.new()
	th.kind = kind
	th.d = book[kind]
	th.home = at
	th.turn = fposmod(at.x * 1.7 + at.z * 2.3, TAU)
	th.node = SliceLooseModels.make(kind)
	add_child(th.node)
	_rest(th, at)
	all.append(th)
	return th


## What lives, or is holy, or would spill, is held in his arms and set down. It is never thrown.
const GENTLE := {"flame": [1.02, 0.5, 0.05], "child": [1.0, 0.42, 0.13], "chick": [1.12, 0.36, 0.1], "turtle": [0.92, 0.62, 0.34], "jar": [0.98, 0.42, 0.25], "water": [0.98, 0.42, 0.25],
	"honey": [0.98, 0.42, 0.25], "diya": [1.12, 0.42, 0.09], "herb": [1.08, 0.4, 0.09], "sandalwood": [0.98, 0.42, 0.3]} ## how high, how far before him, half as wide


## Something a step wants carried (tasks/carry.gd): it is never lost, and does little harm when thrown.
func cargo(what: String, name_: String, at: Vector3, pace_: float) -> Thing:
	var th := Thing.new()
	th.kind = "cargo"
	th.d = {"name": name_, "lift": 0.45, "pace": pace_, "leap": true, "far": 7, "speed": 11, "dmg": 6, "power": 1.0, "effect": "", "poise": 4, "wide": 0, "noise": [6, 0.3], "r": 0.12, "again": 0}
	if GENTLE.has(what):
		th.d.arms = GENTLE[what]
	th.home = at
	th.turn = fposmod(at.x * 1.7, TAU)
	th.node = SliceProps.make(what, true)
	add_child(th.node)
	_rest(th, at)
	all.append(th)
	return th


func _rest(th: Thing, at: Vector3) -> void:
	th.state = "lies"
	th.t = 0.0
	th.vel = Vector3.ZERO
	if th.kind == "body":
		if is_instance_valid(th.who):
			th.who.model.transform.basis = Basis.from_scale(th.who.model.scale)
			th.who.position = at
			th.who.fly = Vector3.ZERO
		return
	th.node.visible = true
	if th.node is SliceKid:
		th.node.carried(false)
	th.node.global_position = at + Vector3(0, float(th.d.r) * 0.92, 0)
	th.node.rotation = Vector3(0, th.turn, 0)
	th.node.scale = Vector3.ONE


func place_of(th: Thing) -> Vector3:
	if th.kind == "body":
		return th.who.position if is_instance_valid(th.who) else Vector3.INF
	return th.node.global_position - Vector3(0, float(th.d.r) * 0.92, 0)


## Stones and logs that lie in the way: [where, half as wide, how high]. What is small is stepped over.
func in_the_way() -> Array:
	var out := []
	for th in all:
		if th.state != "lies" or th.kind == "body" or not is_instance_valid(th.node):
			continue
		if th.bulk.x < 0.0:
			var box := _box(th.node)
			th.bulk = Vector2(minf(box.size.x, box.size.z) * 0.5, box.size.y) # a long log is passed at its ends
		if th.bulk.x > 0.25 and th.bulk.y > 0.45:
			out.append([place_of(th), th.bulk.x, th.bulk.y])
	return out


func _box(node: Node3D) -> AABB:
	var box := AABB()
	var back := node.global_transform.affine_inverse()
	for m: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false) + ([node] if node is MeshInstance3D else []):
		var b: AABB = back * m.global_transform * m.get_aabb()
		box = b if box.size == Vector3.ZERO else box.merge(b)
	return box


# ------------------------------------------------------------------ bodies
## Slain without a sound: he lies here for a while, to be hidden or found.
func body(d: SliceDemon) -> void:
	var th := Thing.new()
	th.kind = "body"
	th.d = book.body
	th.who = d
	th.home = d.position
	th.t = -0.9 # not before he has come to rest
	d.lies = LIES
	all.append(th)


## A guard who comes upon a slain comrade.
func _watch_bodies() -> void:
	for th: Thing in all:
		if th.kind != "body" or not is_instance_valid(th.who) or th.state != "lies" or th.t < 0.5:
			continue
		var p := th.who.position
		var hid := lv.world.cover_at(p.x, p.z)
		for o in lv.demons:
			if not is_instance_valid(o) or o.dead or not o.calm() or o in th.seen_by or absf(o.position.y - p.y) > 3.0:
				continue
			var to: Vector3 = p - o.position
			var far := Vector2(to.x, to.z).length()
			if far > (1.2 if hid else 9.0):
				continue
			if far > 1.6 and absf(angle_difference(o.facing, atan2(to.x, to.z))) > deg_to_rad(SliceSenses.of(o).arc * 0.5):
				continue
			if not hid and not lv.world.sees(o.eye(), p + Vector3(0, 0.35, 0)):
				continue
			for q in lv.demons: # his whole watch is told, once
				if is_instance_valid(q) and q.group == o.group:
					th.seen_by.append(q)
			o.wary = SliceSenses.WARY
			o.aware = maxf(o.aware, 0.8)
			o.suspect(p)
			o.find_body(p)
			lv.hud.toast("They have found a body")
			break


# ------------------------------------------------------------------ in his hands
## What he could lift here, or null.
func near(h: SliceHero) -> Thing:
	if held or not h.mover.grounded() or h.mover.floor_kind in ["limb", "perch"] or h.attacking() or not h.takedown.is_empty():
		return null
	var best: Thing = null
	var least := REACH
	var later := [] # what a step that has not come yet will ask for
	for m in lv.missions:
		if m is SliceCarry and m.waits():
			later.append_array(m._things)
	var wanted := all.any(func(t): return t.kind == "cargo" and not t in later and t.state == "lies" and place_of(t).distance_to(h.position) < 3.2)
	for th: Thing in all:
		if th in later:
			continue
		if wanted and not th.kind in ["cargo", "body"]: # beside what the step asks for, no pot offers itself
			continue
		if th.state != "lies" or th.t < 0.0 or th.kind == "body" and (not is_instance_valid(th.who) or th.who.lies <= 0.6):
			continue
		var to := place_of(th) - h.position
		if absf(to.y) > 1.2:
			continue
		to.y = 0
		var far := to.length() - (0.2 if th.kind != "body" else 0.7) # a body is meant before a stone beside it
		if th.kind == "cargo": # what the step asks for is meant before a log beside it
			far -= 0.6
		if far > 0.5 and h.forward().dot(to.normalized()) < 0.0:
			far += 0.5
		if far < least:
			least = far
			best = th
	if best and (lv.grove._other_use(h.position) or lv.busy_hands(h.position)):
		return null
	return best


func say(th: Thing) -> String:
	var n: String = th.d.name
	for a in ["A ", "An ", "The "]:
		n = n.trim_prefix(a)
	if th.kind == "cargo": # the level's file writes it as a title
		n = n.left(1).to_lower() + n.substr(1)
	return "[s_interact]  %s the %s" % ["Take up" if th.d.has("arms") else "Lift", n]


func lift(h: SliceHero, th: Thing) -> void:
	h._end_attack()
	h.stop_action()
	held = th
	th.state = "held"
	if th.node is SliceKid:
		th.node.carried(true)
	th.struck = []
	_lift_t = 0.0
	_throw_t = -1.0
	_from = place_of(th)
	var to := _from - h.position
	if Vector2(to.x, to.z).length() > 0.15:
		h.facing = atan2(to.x, to.z)
	if th.kind == "body":
		th.who.carried = true
	elif not th.node is SliceKid:
		th.box = _box(th.node)
	h._hands_free(true)
	lv.audio.play_at("step", h.position, -8.0, 0.7)
	if th.kind in ["boulder", "log"]:
		SliceFx.burst(lv, _from + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.6)


func busy() -> bool:
	return held != null or _after > 0.0 or yoke < 1.0


## Under 1: his hands belong to something else that slows him so much (a log on two shoulders, a flame): extras/long_log.gd.
var yoke := 1.0


## Both hands are taken: how fast he goes.
var slow := 1.0 ## somebody slow walks beside him (extras/slow_walk.gd)


func pace() -> float:
	if held == null:
		return yoke * slow
	if _lift_t < 1.0 or _throw_t >= 0.0:
		return 0.12
	if held.kind == "cargo" and lv.solemn(): # nobody runs to a pyre
		return minf(held.d.pace, 0.36)
	return held.d.pace


## The buttons while he carries. True when this press was for it.
func buttons(h: SliceHero, _move: Vector3) -> bool:
	if held == null:
		return yoke < 1.0 # no jump, no blow, no dash; E is for whatever he carries
	if _lift_t < 1.0 or _throw_t >= 0.0:
		return true
	if Input.is_action_just_pressed("s_interact"):
		set_down()
		return true
	if Input.is_action_just_pressed("s_attack") or Input.is_action_just_pressed("s_heavy"):
		if held.d.has("arms"):
			set_down()
		else:
			begin_throw()
		return true
	if Input.is_action_just_pressed("s_dodge"):
		drop()
		return false
	if Input.is_action_just_pressed("s_jump") and not held.d.leap:
		lv.hud.toast("Too heavy to jump with", true)
		return true
	for a in ["s_power", "s_weapon1", "s_weapon2", "s_weapon3", "s_weapon4", "s_weapon5", "s_weapon6", "s_next", "s_prev"]:
		if Input.is_action_just_pressed(a):
			set_down()
			return false
	if SliceKeys.just("s_hang"):
		set_down()
	return false


## Gently, without a sound.
func set_down() -> void:
	if held == null:
		return
	var h := lv.hero
	var at := h.position + h.forward() * 0.8
	at = lv.world.collide(at, 0.35).p
	at.y = lv.world.floor_at(at + Vector3(0, 0.4, 0), 0.4, false).y
	var th := held
	if absf(at.y - h.position.y) > 0.8: # from a bough, a wall or a leap: it falls, and does not hang there
		at = h.position
		if not th.d.has("arms") and th.kind != "body":
			_let_go()
			_slips(th, h)
			return
		at.y = lv.world.floor_at(at + Vector3(0, 0.3, 0), 0.3, false).y
	_let_go()
	th.turn = h.facing
	if th.kind == "body" and is_instance_valid(th.who):
		th.who.facing = h.facing + PI * 0.5
	_rest(th, at)
	if th.kind == "body" and lv.world.cover_at(at.x, at.z):
		lv.rustle(at + Vector3(0, 0.6, 0), 0.6)
		lv.hud.toast("Nobody will find him here")


## Falls out of his hands: a blow, a dodge, a climb.
func drop() -> void:
	if held == null:
		return
	var th := held
	var h := lv.hero
	_let_go()
	if th.d.get("breaks", false):
		_slips(th, h)
		return
	var at := h.position + h.forward() * 0.6
	at.y = lv.world.floor_at(at + Vector3(0, 0.5, 0), 0.4, false).y
	if h.position.y - at.y > 0.8 and not th.d.has("arms"):
		_slips(th, h)
		return
	_rest(th, at)
	lv.audio.play_at("step", at, -3.0, 0.6)


func _slips(th: Thing, h: SliceHero) -> void:
	th.state = "flies"
	th.vel = Vector3.ZERO
	th.t = 0.0
	th.struck.clear()
	if th.kind != "body":
		th.node.global_position = h.position + h.forward() * 0.5 + Vector3(0, 1.6, 0)


func _let_go() -> void:
	var h := lv.hero
	if held.kind == "body" and is_instance_valid(held.who):
		held.who.carried = false
	held = null
	_throw_t = -1.0
	h.look.reach_to(h.position, 0.0)
	h._hands_free(false)
	_show_aim(false)


func begin_throw() -> void:
	var h := lv.hero
	h.crouch(false)
	_throw_t = 0.0
	_aim_to = target()
	var to := (_aim_to - h.position) * Vector3(1, 0, 1)
	if to.length() > 0.2:
		h.facing = atan2(to.x, to.z)
	h.play_action("Overhead_Slam", 1.0, 0.1)
	h.anim.seek(0.42, true)
	h.action_left = 9.0
	lv.audio.play_at("swing1", h.position, -5.0, 0.8)


## Where it would land: on the enemy he means, else where he points.
func target() -> Vector3:
	var h := lv.hero
	var far: float = held.d.far
	var a := lv.aim_point()
	var flat := (a - h.position) * Vector3(1, 0, 1)
	if lv.using_pad:
		var rs := Input.get_vector("s_aim_left", "s_aim_right", "s_aim_up", "s_aim_down")
		flat = flat.normalized() * far * (0.65 if rs.length() < 0.3 else rs.length())
	var mark: Vector3 = h.position + flat.limit_length(far)
	var prey: SliceDemon = null
	var least := 1.7 if not lv.using_pad else 3.4 # a little help, never much
	for d in lv.demons:
		if not is_instance_valid(d) or d.dead or not d.visible or d.state in ["dormant", "emerge", "blink"] or absf(d.position.y - h.position.y) > 6.0:
			continue
		var off: float = Vector2(d.position.x - mark.x, d.position.z - mark.z).length() - d.radius
		if lv.using_pad: # a stick only points: whoever stands nearest to that line
			var to: Vector3 = (d.position - h.position) * Vector3(1, 0, 1)
			var way := flat.normalized()
			if to.dot(way) < 0.5 or to.angle_to(way) > 0.5:
				continue
			off = (to - way * to.dot(way)).length() + to.length() * 0.12
		if off < least and Vector2(d.position.x - h.position.x, d.position.z - h.position.z).length() < far + 1.0:
			least = off
			prey = d
	if prey != _prey:
		_prey = prey
		_prey_v = Vector3.ZERO
		if prey:
			_prey_at = prey.position
	if prey:
		return prey.position + Vector3(0, prey.tall() * 0.45, 0)
	mark.y = lv.world.floor_at(Vector3(mark.x, h.position.y + 1.0, mark.z), 1.5, false).y + float(held.d.r)
	return mark


## The speed that brings it from a to b.
func _arc(a: Vector3, b: Vector3, speed: float) -> Vector3:
	var flat := (b - a) * Vector3(1, 0, 1)
	var t := maxf(flat.length() / speed, 0.28)
	return flat / t + Vector3.UP * ((b.y - a.y) / t + 0.5 * GRAVITY * t)


## Where the thing's own middle is while he carries it: whatever its size, its near side is
## before his belly, or its under side above his crown, and never within him.
func _over_head(h: SliceHero) -> Vector3:
	if held.d.has("arms"):
		return h.position + Vector3(0, float(held.d.arms[0]) - (0.4 if h.crouching else 0.0), 0) + h.forward() * maxf(float(held.d.arms[1]), BELLY - held.box.position.z)
	var up := 1.72 + float(held.d.r) * 1.4 if held.kind == "body" else maxf(1.72 + float(held.d.r), CROWN - held.box.position.y)
	return h.position + Vector3(0, up - (0.62 if h.crouching else 0.0), 0) + h.forward() * 0.1


func _throw() -> void:
	var h := lv.hero
	var th := held
	if is_instance_valid(_prey) and not _prey.dead: # he throws to where the runner will be
		var secs := maxf(h.position.distance_to(_prey.position) / float(th.d.speed), 0.28)
		_aim_to = _prey.position + Vector3(0, _prey.tall() * 0.45, 0) + _prey_v * secs * 0.9
		var to := (_aim_to - h.position) * Vector3(1, 0, 1)
		if to.length() > 0.2:
			h.facing = atan2(to.x, to.z)
	var at := _over_head(h) + h.forward() * 0.35
	var v := _arc(at, _aim_to, th.d.speed)
	_let_go()
	th.state = "flies"
	th.t = 0.0
	th.vel = v
	th.spin = 7.0 if th.kind != "log" else 3.0
	th.turn = h.facing
	_pose(th, at, 0.0)
	h.action_left = 0.4
	_after = 0.45
	h._hands_free(true)
	lv.audio.play_at("swing2", h.position, -3.0, 0.8)


## Turns the thing (or the body) in the air, lying across his way.
func _pose(th: Thing, at: Vector3, roll: float) -> void:
	if th.kind != "body":
		th.node.global_position = at
		var b := Basis(Vector3.UP, th.turn)
		th.node.basis = b * Basis(Vector3.RIGHT, roll)
		return
	if not is_instance_valid(th.who):
		return
	# he lies on his back in his own clip, a metre and a bit behind his feet
	th.who.facing = th.turn + PI * 0.5
	th.who.position = at - Vector3(sin(th.who.facing), 0, cos(th.who.facing)) * -th.who.tall() * 0.42 - Vector3(0, 0.12, 0)


# ------------------------------------------------------------------ every frame
var _runs := Vector3.ZERO ## how fast he goes, in truth
var _ran_from := Vector3.INF


func tick(dt: float) -> void:
	if dt > 0.0:
		_runs = ((lv.hero.position - _ran_from) / dt).limit_length(12.0) if _ran_from != Vector3.INF else Vector3.ZERO
		_ran_from = lv.hero.position
	_tick_held(dt)
	for th: Thing in all.duplicate():
		th.t += dt
		if th.kind == "body" and (not is_instance_valid(th.who) or th.who.lies <= 0.0 and th.state != "flies"):
			if th == held:
				_let_go()
			all.erase(th)
			continue
		match th.state:
			"flies":
				_fly(th, dt)
			"rolls":
				_roll(th, dt)
			"lies":
				if th.kind != "body" and th.t > 0.3:
					_nudged(th, dt)
			"gone":
				if th.t > float(th.d.again) and th.placed and lv.hero.position.distance_to(th.home) > 9.0:
					_rest(th, th.home)
	_watch_bodies()
	_tick_fires(dt)
	_in_plants()


## What rolls, lands or lies presses the plants under it; what burns scorches them (slice/brush.gd).
func _in_plants() -> void:
	for th: Thing in all:
		if th.state == "rolls" and th.node:
			var r := maxf(float(th.d.get("r", 0.3)), 0.25)
			lv.brush.touch(th.node.global_position, th.vel, r, 1.0)
			lv.brush.press(th.node.global_position, r, 0.85)
		elif th.state == "lies" and th.kind == "body" and is_instance_valid(th.who):
			lv.brush.press(th.who.global_position, 0.6, 1.0, 0.5)
	for f in fires:
		lv.brush.scorch(f.at, f.r)


const WEIGHT := {"stone": 0.5, "pot": 0.35, "firepot": 0.35, "log": 2.2, "boulder": 6.0}


## Whoever runs into a thing pushes it: a pot rolls off, a boulder holds him up.
func _nudged(th: Thing, _dt: float) -> void:
	var at := th.node.global_position
	if at.distance_squared_to(lv.hero.position) > 900.0:
		return
	var heavy: float = WEIGHT.get(th.kind, 0.0)
	if heavy <= 0.0:
		return
	var r: float = float(th.d.r)
	var h := lv.hero
	if h.mover.grounded() and h.takedown.is_empty() and not busy():
		_met_by(th, h.position, h.radius, _runs, at, r, heavy, func(v: Vector3) -> void: h.mover.shove(v))
	for d in lv.demons:
		if th.state == "lies" and is_instance_valid(d) and not d.dead and d.visible and d.fly == Vector3.ZERO and d.state in ["chase", "windup", "strike", "recover"]:
			_met_by(th, d.position, d.radius, d.forward() * d.speed, at, r, heavy * (0.4 if d.heavy() else 1.0), func(v: Vector3) -> void: d.nudge(v))


func _met_by(th: Thing, who: Vector3, thick: float, v: Vector3, at: Vector3, r: float, heavy: float, back: Callable) -> void:
	var to := (at - who) * Vector3(1, 0, 1)
	var far := to.length()
	if far > thick + r * 0.8 or absf(who.y - (at.y - r)) > 0.7:
		return
	var out := to / far if far > 0.01 else Vector3.BACK
	var into := v.dot(out)
	if heavy > 4.0: # he goes round it
		back.call(-out * (thick + r * 0.8 - far))
		if into < 5.0:
			return
	elif into < 0.8:
		return
	knock(th, out * into * clampf(1.25 / (0.7 + heavy * 0.6), 0.12, 1.2), 0.9 / (0.6 + heavy))


## A thing that lay there is on its way: pushed, struck, or hit by another.
func knock(th: Thing, v: Vector3, up := 1.0) -> void:
	if th.state != "lies" or not WEIGHT.has(th.kind):
		return
	th.struck.clear()
	th.vel = v + Vector3(0, up, 0)
	th.state = "rolls"
	th.t = 0.0
	th.home = th.home if th.placed else th.node.global_position
	if v.length() > 1.5:
		lv.audio.play_at("step", th.node.global_position, -8.0, 1.5 if th.kind in ["pot", "firepot"] else 0.8)


## His blow reaches what lies there too: a clay pot flies to pieces, a stone flies off.
func hit(h: SliceHero, c: Dictionary) -> void:
	for th: Thing in all.duplicate():
		if th.state != "lies" or not WEIGHT.has(th.kind):
			continue
		var to: Vector3 = (th.node.global_position - h.position) * Vector3(1, 0, 1)
		var far := to.length() - float(th.d.r)
		if far > minf(float(c.range), 3.4) or absf(th.node.global_position.y - h.position.y) > 1.6:
			continue
		if c.shape in ["arc", "line"] and to.length() > 0.5 and rad_to_deg(h.forward().angle_to(to)) > (75.0 if c.shape == "arc" else 35.0):
			continue
		_blown(th, to.normalized(), float(c.dmg))


## Something strong goes over the place: wind, a boss's blow on the ground, the sea.
func blast(at: Vector3, r: float, power: float) -> void:
	for th: Thing in all.duplicate():
		if th.state == "lies" and WEIGHT.has(th.kind):
			var to: Vector3 = (th.node.global_position - at) * Vector3(1, 0, 1)
			if to.length() < r and absf(th.node.global_position.y - at.y) < 2.0:
				_blown(th, to.normalized() if to.length() > 0.1 else Vector3.BACK, power * (1.3 - to.length() / r))


func _blown(th: Thing, out: Vector3, power: float) -> void:
	if th.d.get("breaks", false) and power > 9.0:
		th.struck.clear()
		th.vel = out * 6.0
		return _land(th, th.node.global_position, true)
	var heavy: float = WEIGHT[th.kind]
	knock(th, out * clampf(power * 0.32 / (0.5 + heavy * 0.5), 0.0, 10.0), clampf(power * 0.14 / heavy, 0.3, 4.5))
	if th.kind in ["stone", "boulder"]:
		SliceFx.burst(lv, th.node.global_position, "chips", -out + Vector3.UP, 0.5)


const WILD := ["cliffs", "cursed", "cave", "field"] ## where nobody lives


## Nothing in the level's file lies about? Then the land has its own: pots where
## people live or camp, stones and logs along the way, now and then a boulder.
func _strew() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(lv.plan.d.get("seed", 1)) * 31 + 7
	var spots := []
	for t in lv.plan.d.tasks:
		if t is Dictionary and t.get("area", []).size() > 2 and t.get("type", "") in ["fight", "defend", "escort", "talk", "marks", "stand"]:
			spots.append([t.area[0], t.area[1], t.area[2], t.type])
		if t is Dictionary and t.get("what", "") in ["cage", "pen"]:
			_cages.append_array(t.marks)
	for x in lv.plan.d.extras: # somebody will lie in a giant's footprint: no stone on his feet
		for q in x.get("prints", []) if x is Dictionary else []:
			if q.size() > 4:
				_cages.append_array([[q[0], q[1] - 1.3], [q[0], q[1]], [q[0], q[1] + 1.3]])
	for l in lv.plan.d.lamps:
		if l.has("at"):
			spots.append([l.at[0], l.at[1], 4.0, "lamp"])
	for c in lv.plan.d.camps:
		if c.has("at"):
			spots.append([c.at[0], c.at[1], 6.0, "fight"])
	var prayers: Array = lv.plan.d.tasks.filter(func(q): return q is Dictionary and q.get("type", "") == "gift" and q.get("area", []).size() > 1).map(func(q): return Vector2(q.area[0], q.area[1]))
	var seen := []
	for s in spots:
		var c := Vector2(s[0], s[1])
		if seen.any(func(q): return q.distance_to(c) < 9.0) or seen.size() > 9:
			continue
		seen.append(c)
		var wants: Array = {"talk": ["pot", "pot", "pot", "stone"], "lamp": ["pot", "pot"], "fight": ["pot", "pot", "stone", "stone", "log", "boulder", "firepot"]}.get(s[3], ["pot", "stone", "stone", "log"])
		if lv.plan.d.windows != "": # a street that has been swept for a king
			wants = ["pot", "pot"]
		elif lv.plan.d.town: # no logs and boulders in a street
			wants = ["pot", "pot", "pot", "firepot"] if s[3] == "fight" else ["pot", "pot"]
		if lv.plan.realm.id in WILD: # nobody has carried a pot up here
			wants = wants.filter(func(k: String) -> bool: return k != "firepot").map(func(k: String) -> String: return "stone" if k == "pot" else k)
		var corner := rng.randf() * TAU
		for kind: String in wants:
			for tries in 12:
				var a := corner + rng.randf_range(-0.35, 0.35) + (0.0 if kind == "pot" else rng.randf() * TAU) # pots stand together
				var r: float = s[2] * rng.randf_range(0.72, 1.05)
				var p := Vector3(c.x + sin(a) * r, 0, c.y + cos(a) * r)
				if kind in ["boulder", "log"] and prayers.any(func(q: Vector2): return q.distance_to(c + Vector2(sin(a), cos(a)) * r) < 10.0):
					continue # a god is called here, and the camera stands low: nothing big before him
				if _free(p, float(book[kind].r)):
					var th := lay(kind, lv.ground([p.x, p.z]))
					th.placed = true
					break


var _cages: Array = [] ## where they stand or will stand: nothing lies in them


func _free(p: Vector3, r: float) -> bool:
	if _cages.any(func(m): return Vector2(m[0] - p.x, m[1] - p.z).length() < 1.4 + r):
		return false
	p.y = lv.height_at(p.x, p.z)
	if p.y < SliceWorld.WATER + 0.3 or lv.world.pond_at(p.x, p.z) > -0.6 or lv.world.grad(p.x, p.z).length() > 0.35 or lv.world.rim(p.x, p.z) > -2.0:
		return false
	if lv.world.collide(p, r + 0.35).n != Vector3.ZERO or lv.world.floor_at(p + Vector3(0, 2.0, 0), 0.0, false).y > p.y + 0.1:
		return false
	return not all.any(func(q): return q.kind != "body" and q.node.global_position.distance_to(p) < r + float(q.d.r) + 0.12)


func _tick_held(dt: float) -> void:
	_after -= dt
	lv.hero.mover.laden = held != null or lv.hero.bears != null or yoke < 1.0
	if held == null:
		return
	var h := lv.hero
	if h.dead or not h.takedown.is_empty() or h.mover.state in ["hang", "swim", "hoist"] or h.mover.on_climb():
		return drop()
	if is_instance_valid(_prey) and dt > 0.0:
		_prey_v = _prey_v.lerp(((_prey.position - _prey_at) / dt * Vector3(1, 0, 1)).limit_length(9.0), minf(1.0, dt * 14.0))
		_prey_at = _prey.position
	_lift_t = minf(1.0, _lift_t + dt / float(held.d.lift))
	var k := smoothstep(0.35, 1.0, _lift_t)
	var top := _over_head(h)
	var at := (_from + Vector3(0, float(held.d.r), 0)).lerp(top, k)
	at += h.forward() * sin(k * PI) * 0.35 # out and up, not through his chest
	if _throw_t >= 0.0:
		_throw_t += dt
		var back := sin(clampf(_throw_t / 0.2, 0, 1) * PI) # draws back, then flings
		at -= h.forward() * 0.35 * back
		if _throw_t >= 0.2:
			return _throw()
	held.turn = h.facing
	_pose(held, at, 0.0)
	if held.d.has("arms"):
		h.look.reach_to(at + Vector3(0, 0.06, 0), smoothstep(0.0, 0.3, _lift_t), float(held.d.arms[2]))
		h.model.position.y = -0.28 * sin(clampf(_lift_t * 1.15, 0, 1) * PI) if h.mover.grounded() else 0.0
		return
	var wide: float = {"boulder": 0.42, "log": 0.5, "body": 0.38}.get(held.kind, 0.22)
	var grip := at - Vector3(0, float(held.d.r) * 0.55, 0)
	if held.box.size.x > 0.0: # his palms are under its two sides
		grip.y = at.y + held.box.position.y + minf(0.08, held.box.size.y * 0.25)
		wide = clampf(minf(held.box.size.x, held.box.size.z) * 0.42, 0.12, 0.42) if held.kind == "cargo" else wide
	h.look.reach_to(grip, smoothstep(0.0, 0.3, _lift_t), wide)
	h.model.position.y = -0.28 * sin(clampf(_lift_t * 1.15, 0, 1) * PI) if h.mover.grounded() else 0.0
	_show_aim(_lift_t >= 1.0 and _throw_t < 0.0)


func _fly(th: Thing, dt: float) -> void:
	var left := dt
	var p := th.who.position if th.who else th.node.global_position
	var mid := Vector3.ZERO
	if th.who: # where his middle is
		mid = Vector3(sin(th.who.facing), 0, cos(th.who.facing)) * -th.who.tall() * 0.42 + Vector3(0, 0.12, 0)
		p += mid
	while left > 0.0:
		var s := minf(left, 1.0 / 90.0)
		left -= s
		th.vel.y -= GRAVITY * s
		var to := p + th.vel * s
		for d in _touching(th, to, 0.25 + float(th.d.r)):
			_strike(th, d, to)
			if th.d.get("breaks", false) or th.kind in ["stone", "body"]:
				return _land(th, to, true)
			th.vel *= Vector3(0.6, 1.0, 0.6)
		if lv.traps.hit_by(to, 0.3 + float(th.d.r), th.kind):
			return _land(th, to, true)
		if lv.grove.shot(to):
			th.vel *= 0.5
		var floor_y: float = lv.world.floor_at(Vector3(to.x, maxf(to.y, p.y) + 0.2, to.z), 0.3, false).y
		if to.y - float(th.d.r) <= floor_y and th.vel.y < 0.0:
			to.y = floor_y + float(th.d.r)
			return _land(th, to, false)
		if to.y < SliceWorld.WATER:
			SliceFx.burst(lv, to, "water", Vector3.UP, 1.2)
			lv.noise(to, SliceSenses.SPLASH)
			return _gone(th)
		if th.t > 0.06 and lv.world.solid(to):
			th.vel = Vector3(-th.vel.x * 0.25, minf(th.vel.y, 0.0), -th.vel.z * 0.25)
			lv.grove.shot_lands(to)
			if th.d.get("breaks", false):
				return _land(th, p, true)
			to = p
		p = to
	if th.kind == "body":
		_pose(th, p, 0.0)
	else:
		_pose(th, p, th.t * th.spin)


func _touching(th: Thing, p: Vector3, r: float) -> Array:
	var half := 1.2 if th.kind == "log" else 0.7 if th.kind == "body" else 0.0
	var across := Vector3(cos(th.turn), 0, -sin(th.turn))
	return lv.demons.filter(func(d):
		if not is_instance_valid(d) or d.dead or not d.visible or d in th.struck or d.state in ["dormant", "emerge", "blink"]:
			return false
		var to: Vector3 = p - d.global_position
		if to.y < -0.2 or to.y > d.tall() + r:
			return false
		var side := clampf(-to.dot(across), -half, half)
		to += across * side
		return Vector2(to.x, to.z).length() < d.radius + r)


func _strike(th: Thing, d: SliceDemon, at: Vector3, share := 1.0) -> void:
	th.struck.append(d)
	var c: Dictionary = {"dmg": th.d.dmg * (2.0 if lv.devotion.has("boulder") else 1.0), "power": th.d.power * (1.6 if lv.devotion.has("boulder") else 1.0), "effect": th.d.effect if th.d.effect != "daze" else "", "poise": th.d.poise, "bhakti": 2.0}
	var calm: bool = d.unaware()
	lv._hurt(d, c, share, at - th.vel * 0.05, at)
	lv.hitstop(0.08 if th.d.dmg < 30 else 0.13)
	lv.kick(0.15 if th.d.dmg < 30 else 0.35)
	if th.d.effect == "daze" and not d.dead and not d.heavy():
		d.daze(1.8 if not calm else 3.0)


func _land(th: Thing, at: Vector3, struck: bool) -> void:
	var wide: float = th.d.get("wide", 0.0)
	lv.brush.press(at, maxf(float(th.d.get("r", 0.3)) + 0.15, 0.4), 1.0, 1.0)
	lv.brush.touch(at, th.vel, maxf(float(th.d.get("r", 0.3)) + 0.3, 0.5), 1.0)
	if wide > 0.0 and th.vel.length() > 3.0:
		for d in _touching(th, at + Vector3(0, 0.4, 0), wide):
			_strike(th, d, at + Vector3(0, 0.5, 0), 0.6)
	if th.vel.length() > 3.0:
		lv.noise(at, th.d.noise)
	if th.d.get("breaks", false):
		SliceFx.burst(lv, at, "shards", Vector3.UP, 1.0)
		lv.audio.play_at("hit2", at, 0.0, 1.9)
		lv.audio.play_at("step", at, 0.0, 1.6)
		if th.d.has("fire"):
			burn(at, th.d.wide, th.d.fire)
		return _gone(th)
	if th.kind == "body":
		at.y = lv.world.floor_at(at + Vector3(0, 0.5, 0), 0.6, false).y
		_rest(th, at)
		SliceFx.burst(lv, at + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.9)
		lv.audio.play_at("slam", at, -10.0, 1.4)
		return
	SliceFx.burst(lv, at, "dust", Vector3.UP, 0.4 if th.kind == "stone" else 1.1)
	lv.audio.play_at("step" if th.kind == "stone" else "slam", at, 0.0 if th.kind == "stone" else -4.0, 0.7 if th.kind == "stone" else 1.1)
	if th.kind != "stone":
		lv.kick(0.2)
	th.vel = th.vel * Vector3(0.55, 0, 0.55) + Vector3(0, minf(-th.vel.y * 0.25, 3.0), 0)
	if struck:
		th.vel *= 0.4
	th.state = "rolls"
	th.t = 0.0


func _roll(th: Thing, dt: float) -> void:
	var long: float = th.d.get("rolls", 0.45)
	var n := th.node
	th.vel.y -= GRAVITY * dt
	var flat := Vector3(th.vel.x, 0, th.vel.z)
	var p := n.global_position + th.vel * dt
	var c := lv.world.collide(p, float(th.d.r))
	if c.n != Vector3.ZERO:
		p = Vector3(c.p.x, p.y, c.p.z)
		th.vel = th.vel.bounce(c.n) * 0.3
	var y: float = lv.world.floor_at(p + Vector3(0, 0.5, 0), 0.4, false).y + float(th.d.r) * 0.92
	if p.y < y:
		p.y = y
		th.vel.y = maxf(th.vel.y, -th.vel.y * 0.25)
		# downhill it goes on
		var g := lv.world.grad(p.x, p.z).limit_length(1.0)
		th.vel -= Vector3(g.x, 0, g.y) * 9.0 * dt
	if flat.length() > 1.2: # it meets the other things that lie there
		for o: Thing in all:
			if o != th and o.state == "lies" and WEIGHT.has(o.kind) and o.node.global_position.distance_to(p) < float(o.d.r) + float(th.d.r):
				var out := (o.node.global_position - p) * Vector3(1, 0, 1)
				out = out.normalized() if out.length() > 0.01 else flat.normalized()
				var share: float = WEIGHT.get(th.kind, 1.0) / (float(WEIGHT.get(th.kind, 1.0)) + float(WEIGHT[o.kind]))
				if o.d.get("breaks", false) and flat.length() * share > 3.2:
					_land.call_deferred(o, o.node.global_position, true)
				else:
					knock(o, out * flat.length() * share * 1.3, 0.6)
				th.vel -= out * flat.length() * (1.0 - share)
	if flat.length() > 2.5 and th.d.has("rolls"):
		for d in _touching(th, p, float(th.d.r) + 0.1):
			_strike(th, d, p, 0.6)
	th.vel *= Vector3(1, 1, 1) - Vector3(1, 0, 1) * clampf(dt * 1.9 / long, 0, 1)
	n.global_position = p
	if flat.length() > 0.2 and th.kind != "log":
		n.global_rotate(Vector3.UP.cross(flat.normalized()).normalized(), flat.length() * dt / float(th.d.r))
	elif th.kind == "log":
		n.rotate_object_local(Vector3.RIGHT, flat.length() * dt / float(th.d.r))
	if p.y < SliceWorld.WATER:
		return _gone(th)
	if flat.length() < 0.35 and th.t > 0.25 or th.t > 3.5:
		th.state = "lies"
		th.t = 0.0


func _gone(th: Thing) -> void:
	if th.kind == "cargo": # back where it lay
		return _rest(th, th.home)
	if th.kind == "body":
		if is_instance_valid(th.who):
			th.who.lies = 0.0
		all.erase(th)
		return
	th.node.visible = false
	th.state = "gone"
	th.t = 0.0
	if not th.placed or float(th.d.again) <= 0.0:
		th.node.queue_free()
		all.erase(th)


# ------------------------------------------------------------------ fire on the ground
func burn(at: Vector3, r: float, secs: float) -> void:
	var root := Node3D.new()
	add_child(root)
	at.y = lv.world.floor_at(at + Vector3(0, 0.3, 0), 0.3, false).y
	root.global_position = at
	var feet := []
	for i in ceili(r * 11.0):
		var q := at + Vector3(cos(i * 2.39996), 0, sin(i * 2.39996)) * r * 0.9 * sqrt((i + 0.5) / ceilf(r * 11.0))
		q.y = lv.world.floor_at(q + Vector3(0, 0.6, 0), 0.6, false).y + 0.05
		feet.append(q)
	var flames := SliceFlames.over(feet, 0.95)
	root.add_child(flames)
	flames.heat = 0.0
	var glow := SliceFlames.light(1.4)
	root.add_child(glow)
	glow.position.y = 0.8
	SliceFx.stain(lv, at, r * 2.2, true)
	SliceFx.burst(lv, at + Vector3(0, 0.3, 0), "embers", Vector3.UP, 2.0)
	fires.append({"node": root, "flames": flames, "light": glow, "at": at, "r": r, "left": secs, "tick": 0.0})


## Is this place burning? Fire asks nobody whose side he is on.
func _tick_fires(dt: float) -> void:
	for f in fires.duplicate():
		f.left -= dt
		f.tick -= dt
		f.flames.heat = minf(1.0, minf(f.left / 0.7, f.flames.heat + dt * 6.0))
		f.light.light_energy = 2.2 * f.flames.heat * (0.9 + 0.1 * sin(lv.elapsed * 13.0))
		if f.left <= 0.0:
			fires.erase(f)
			f.node.queue_free()
			continue
		if f.tick <= 0.0:
			f.tick = 0.5
			scorch(f.at, f.r, 6.0)


## One moment of flame: Angada and rakshasas alike. Sorcerers walk through it.
func scorch(at: Vector3, r: float, dmg: float) -> void:
	var h := lv.hero
	var to := h.position - at
	if Vector2(to.x, to.z).length() < r and to.y > -0.6 and to.y < 1.1:
		h.take_hit(dmg, at)
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and d.kind != "spy" and d.state not in ["dormant", "emerge", "blink"]:
			var off: Vector3 = d.position - at
			if Vector2(off.x, off.z).length() < r + d.radius * 0.5 and absf(off.y) < 1.2:
				d.take_hit(dmg * 1.4, at, 0.4)


# ------------------------------------------------------------------ where it will fall
func _build_aim() -> void:
	var m := SliceFx.billboard_mat(SliceFx.soft_dot(), true, Color(1.0, 0.85, 0.5, 0.8))
	m.no_depth_test = true
	for i in DOTS:
		var o := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2.ONE * (0.2 - i * 0.005)
		o.mesh = q
		o.material_override = m
		o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		o.visible = false
		add_child(o)
		_dots.append(o)
	_ring = MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2(1.5, 1.5)
	_ring.mesh = p
	_ring.material_override = SliceFx.ring_mat(Color(1.0, 0.78, 0.35))
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.visible = false
	add_child(_ring)


func _show_aim(on: bool) -> void:
	_ring.visible = on
	for o in _dots:
		o.visible = on
	if not on:
		return
	var h := lv.hero
	var a := _over_head(h) + h.forward() * 0.35
	var b := target()
	var v := _arc(a, b, held.d.speed)
	var t := maxf(((b - a) * Vector3(1, 0, 1)).length() / float(held.d.speed), 0.28)
	for i in DOTS:
		var s := t * (i + 1.0) / (DOTS + 1.0)
		_dots[i].global_position = a + v * s - Vector3(0, 0.5 * GRAVITY * s * s, 0)
	_ring.global_position = Vector3(b.x, lv.world.floor_at(Vector3(b.x, b.y + 0.5, b.z), 0.2, false).y + 0.08, b.z)
	_ring.scale = Vector3.ONE * maxf(1.0, float(held.d.wide) * 1.2)


## A new journey, or he has fallen: everything back in its place.
func clear() -> void:
	if held:
		var th := held
		_let_go()
		_rest(th, th.home if th.kind != "body" else lv.hero.position)
	for f in fires:
		f.node.queue_free()
	fires.clear()
	for th: Thing in all.duplicate():
		if th.placed:
			_rest(th, th.home)
