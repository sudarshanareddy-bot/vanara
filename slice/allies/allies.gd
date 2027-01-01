class_name SliceAllies
extends Node3D
## Angada's companions as a band: who is with him, whom they fight, what they
## do when he calls, what they say, and where they must not go. One of them
## alone: ally.gd.
##
## A level's file says who comes along:
##   "allies": [{"who": "chapala", "when": ["said:meet"]},   he or she joins as soon as these facts hold (story.gd)
##              {"who": "hanuman", "at": [x, z]}]            stands there until Angada comes near
## Several lines may name the same one; any of them is enough. They never die
## and never give Angada away: guards take no notice of them. The last blow at
## a rakshasa is nearly always left to him.

const NEAR_FOE := 15.0

var lv: SliceLevel
var band: Array[SliceAlly] = []
var waiting := false
var quiet := false ## Angada keeps low, or guards are near who know nothing yet
var stones: Array = []
var helped_up := false ## Angada has lent one a hand
var _mouth := 0.0 ## seconds until one of them speaks again
var _back := 0.0 ## seconds until the next warning
var _look_t := 0.0
var _won := 0.0
var _fought := 0.0


func setup(level: SliceLevel) -> void:
	lv = level


func clear() -> void:
	for a in band:
		if is_instance_valid(a):
			a.queue_free()
	band.clear()
	for s in stones:
		s.node.queue_free()
	stones.clear()
	waiting = false
	quiet = false
	_look_t = 0.0
	_fought = 0.0


func has(who: String) -> bool:
	return one(who) != null


func one(who: String) -> SliceAlly:
	for a in band:
		if a.who == who and a.state != "post":
			return a
	return null


## Those who take up room.
func bodies() -> Array:
	return band.filter(func(a): return not a.leaping() and a.state != "down" and lv.story.talk.is_empty())


# ------------------------------------------------------------------ who is here
func _roll() -> void:
	for line in lv.plan.d.allies:
		if line.has("until") and lv.story.holds(line.until): # goes home, once nobody looks
			for a in band.duplicate():
				if a.who == line.who and (lv.hero.position.distance_to(a.position) > 14.0 or not lv.hero.input_enabled):
					band.erase(a)
					a.queue_free()
			continue
		if not SliceAlly.KINDS.has(line.who) or band.any(func(a): return a.who == line.who):
			continue
		var met: bool = "ally:" + line.who in lv.story.said
		if not met and not lv.story.holds(line.get("when", [])):
			continue
		if line.has("at") and not met:
			var at := lv.world.collide(lv.ground(line.at), 0.45).p as Vector3
			var a := _new(line.who, at)
			a._set_state("post")
			a.facing = deg_to_rad(line.get("yaw", 180.0))
			a.rotation.y = a.facing
		else:
			_join(line.who, met)


## Will he come along any moment now?
func wants(who: String) -> bool:
	return lv.plan.d.allies.any(func(l): return l.who == who and not l.has("at") and lv.story.holds(l.get("when", [])))


func _new(who: String, at: Vector3) -> SliceAlly:
	var a := SliceAlly.new()
	a.band = self
	add_child(a)
	a.begin(lv, who, at)
	band.append(a)
	return a


## He comes along from now on. Whoever stands here as a figure of the story
## goes on from where he stands; others come down from the trees.
func _join(who: String, met: bool) -> void:
	var fig := lv.story.take_over(who)
	var a: SliceAlly
	if fig and fig.position.distance_to(lv.hero.position) < 25.0:
		a = _new(who, fig.position)
		a.facing = fig.rotation.y
		a.rotation.y = a.facing
		fig.queue_free()
	else:
		if fig:
			fig.queue_free()
		a = _new(who, lv.hero.position + Vector3(0, 0, -3))
		var at := a.spot_by(lv.hero.position)
		if at == Vector3.INF:
			at = lv.world.collide(lv.hero.position + Vector3(-1.5, 0, -1.5), 0.45).p
		at.y = lv.world.floor_at(at + Vector3(0, 0.6, 0), 0.0, false).y
		if met: # a journey that goes on: he is simply there
			a.position = at
		else:
			a.position = lv.story._tree_by(at)
			a._bound(at, 1.1)
	if not met:
		lv.story._hear("ally:" + who)
		if not lv.solemn(): # no brave words on the way to a pyre
			say(a, "join", true)
	if waiting:
		a._set_state("wait")


## Angada has come to one who stood waiting for him.
func meets(a: SliceAlly) -> void:
	a._set_state("with")
	lv.story._hear("ally:" + a.who)
	if not lv.solemn():
		say(a, "join", true)


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	fury = maxf(0.0, fury - dt)
	_mouth -= dt
	_back -= dt
	_look_t -= dt
	if _look_t <= 0.0:
		_look_t = 0.4
		if lv.story.talk.is_empty() and lv.stage != "won":
			_roll()
	if band.is_empty():
		return
	var live := lv._live_demons()
	quiet = live == 0 and (lv.hero.crouching or guard_near(lv.hero.position, 15.0))
	if live > 0:
		_fought += dt
	elif _fought > 0.0:
		if _fought > 8.0 and lv.stage == "roam" and not band[0].state in ["apart", "down"]:
			say(band.pick_random(), "won")
		_fought = 0.0
	for a in band:
		a.tick(dt)
	_tick_stones(dt)
	_warn()


## A guard who has noticed nothing, this close?
func guard_near(p: Vector3, far: float) -> bool:
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and d.unaware() and d.position.distance_to(p) < far:
			return true
	return false


## May they strike at this one? Not at those who know nothing yet, nor at one
## who lies, sways or is held: that one is Angada's.
func fair(d: Variant) -> bool:
	return is_instance_valid(d) and not d.dead and d.visible and d in lv.demons and (d.group != "boss" or lv.champion != null) and not d.seized and not d.unaware() and not d.quarry \
		and not d.state in ["dormant", "emerge", "blink", "stunned", "held", "pinned", "launched", "down", "yields", "leap", "lies", "carried"]


## The one Angada is busy with: whom he aims at, or whoever stands before him.
func busy_with() -> SliceDemon:
	var h := lv.hero
	if is_instance_valid(h.target) and not h.target.dead:
		return h.target
	var best: SliceDemon = null
	var least := 3.4
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and d.visible and not d.unaware():
			var far: float = d.position.distance_to(h.position) - d.radius
			if far < least:
				least = far
				best = d
	return best


## Whom should he fight? Whoever strikes at him first, then the nearest, but
## not the one Angada is busy with, nor another friend's, if there is one left.
func pick(a: SliceAlly, reach: float, but: SliceDemon = null) -> SliceDemon:
	var h := lv.hero
	var best: SliceDemon = null
	var least := INF
	var his := busy_with()
	for d in lv.demons:
		if not fair(d) or d == but:
			continue
		var far: float = d.position.distance_to(a.position)
		var from_him: float = d.position.distance_to(h.position)
		if minf(far, from_him) > reach or from_him > SliceAlly.TETHER or waiting and far > reach:
			continue
		var cost := far + 0.4 * from_him
		if d.prey == a.ward:
			cost -= 6.0
		if d == a.foe:
			cost -= 2.0
		if d == his:
			cost += 30.0
		for o in band:
			if o != a and o.foe == d:
				cost += 9.0
		if d.kind == "archer" or d.kind == "spy": # they trouble him from afar
			cost -= 2.5
		if cost < least:
			least = cost
			best = d
	return best


## A place where only Angada may go: Vikata's ring of smoke, an errand that must stay quiet.
func shut_out(_a: SliceAlly) -> bool:
	if lv.stage == "boss" and lv.champion == null:
		return true
	for m in lv.missions:
		if m.d.type == "sneak" and not m.done and m.area_dist(lv.hero.position) < 3.0:
			return true
	return false


## How badly he stands at p against d: 0 is well. Nobody stands between Angada and his
## foe, before the camera, or in another friend's place.
func ill_placed(a: SliceAlly, d: SliceDemon, p: Vector3) -> float:
	var h := lv.hero
	var bad := 0.0
	bad += 2.0 * maxf(0.0, 2.1 - Vector2(p.x - h.position.x, p.z - h.position.z).length())
	for o in band:
		if o != a and o.state != "down":
			bad += 1.5 * maxf(0.0, 1.9 - Vector2(p.x - o.position.x, p.z - o.position.z).length())
	var eye := lv.cam.global_position
	for who: Node3D in [d, h]: # does he hide one of them?
		var line := Vector2(eye.x - who.position.x, eye.z - who.position.z).normalized()
		var at := Vector2(p.x - who.position.x, p.z - who.position.z)
		var along := at.dot(line)
		if along > 0.0 and along < 3.5:
			bad += 1.6 * maxf(0.0, 1.15 - absf(at.cross(line)))
	return bad


## The best place round d for him to strike from, not far from where he is.
func place_at(a: SliceAlly, d: SliceDemon) -> Vector3:
	var out: float = a.k.reach + d.radius - 0.75
	var best := a.position
	var least := INF
	for i in 12:
		var p := d.position + Vector3(out, 0, 0).rotated(Vector3.UP, i * TAU / 12.0)
		var bad := ill_placed(a, d, p) * 3.0 + 0.5 * p.distance_to(a.position)
		if bad < least and a._stand_there(p) != Vector3.INF:
			least = bad
			best = p
	return best


# ------------------------------------------------------------------ blows
func hurt(a: SliceAlly, d: SliceDemon, amount: float, power: float, effect: String, weight := 1.0) -> void:
	var at := d.global_position + Vector3(0, minf(d.tall() * 0.62, 1.5), 0)
	var before := d.hp
	if fury > 0.0:
		amount *= 2.0
	d.ally_hit(a.ward, amount * randf_range(0.9, 1.1), a.position, power, effect)
	var away := (d.global_position - a.position) * Vector3(1, 0, 1)
	SliceFx.burst(lv, at, SliceOutlaws.struck(d), (away.normalized() + Vector3.UP * 0.5).normalized(), 0.8)
	if before - d.hp > 0.5:
		# seen as a blow, yet always a little less than Angada's own
		SliceBits.of(lv).star(at + (lv.cam.global_position - at).normalized() * 0.35, 0.42 * weight)
		SliceFx.burst(lv, at, "sparks", Vector3.UP, 0.6 * weight)
		lv.audio.play_at("hit%d" % (randi() % 3), d.global_position, -7.0 + 3.0 * (weight - 1.0), 1.15 - 0.3 * (weight - 1.0))


## Rally cry: his Wave puts heart into whoever fights beside him.
var fury := 0.0


func rally() -> void:
	if band.is_empty():
		return
	fury = 12.0
	SliceBlaze.at(lv, lv.hero.position, 2.4, false)
	lv.audio.play_at("conch", lv.hero.position, -2.0, 1.3)
	for a in band:
		a.ward.mend(1.0)
		SliceBlaze.at(lv, a.position, 0.7, false)
		SliceFx.burst(lv, a.position + Vector3(0, 1.0, 0), "gold", Vector3.UP, 1.2)
	say(band[0], ["For Kishkindha!", "With you, prince!", "Again! Again!"].pick_random(), true)


## A pebble from the sling, in a shallow arc.
func throw_stone(a: SliceAlly, at: SliceDemon, dmg: float, effect: String) -> void:
	var m := MeshInstance3D.new()
	var q := SphereMesh.new()
	q.radius = 0.09
	q.height = 0.16
	q.radial_segments = 8
	q.rings = 5
	m.mesh = q
	m.material_override = SliceArsenal._mat(Color(0.42, 0.38, 0.33), 0.9)
	add_child(m)
	m.global_position = a.position + Vector3(0, a.tall() * 0.85, 0) + a.forward() * 0.4
	stones.append({"node": m, "from": m.global_position, "at": at, "t": 0.0, "secs": maxf(m.global_position.distance_to(at.position) / 24.0, 0.05), "by": a, "dmg": dmg, "effect": effect, "to": at.position + Vector3(0, 1.1, 0)})
	lv.audio.play_at("swing2", a.position, -9.0, 1.8)


func _tick_stones(dt: float) -> void:
	for s in stones.duplicate():
		s.t += dt
		if fair(s.at):
			s.to = s.at.position + Vector3(0, minf(s.at.tall() * 0.62, 1.5), 0)
		var f := clampf(s.t / s.secs, 0.0, 1.0)
		var p: Vector3 = (s.from as Vector3).lerp(s.to, f) + Vector3(0, sin(f * PI) * 0.25, 0)
		s.node.global_position = p
		if f < 1.0 and not (f > 0.1 and lv.world.solid(p)):
			continue
		if f >= 1.0 and fair(s.at):
			hurt(s.by, s.at, s.dmg, 0.6 if s.effect == "" else 1.6, s.effect)
		SliceFx.burst(lv, p, "dust", Vector3.UP, 0.25)
		s.node.queue_free()
		stones.erase(s)


## Does an arrow or a bolt strike one of them?
func stops(p: Vector3, dmg: float) -> bool:
	for a in band:
		if a.up() and not a.ward.spared and not a.leaping() and a.state != "post" and p.distance_to(a.position + Vector3(0, 1.0, 0)) < 0.65:
			a.ward.hit(dmg)
			return true
	return false


# ------------------------------------------------------------------ orders
## The button. In a fight: each does what he does best, now. Else: wait here, or come.
func order() -> void:
	var here := band.filter(func(a): return a.state != "post")
	if here.is_empty() or not lv.story.talk.is_empty() or lv.hero.dead:
		return
	if shut_out(null):
		say(here[0], "smoke" if lv.stage == "boss" else "hush", true)
		return
	var at := _aimed()
	if at:
		var any := false
		for a in here:
			if a.ready_to_call() and a.position.distance_to(at.position) < 22.0:
				a.called(at)
				any = true
				at = _other(at)
		if not any:
			lv.audio.play("click", -8.0)
		_mouth = maxf(_mouth, 1.0)
		return
	waiting = not waiting
	lv.audio.play("click", -4.0)
	for a in here:
		if a.up() and not a.state in ["blow", "call"]:
			a._set_state("wait" if waiting else "with")
	say(here[0], "wait" if waiting else "come", true)


## Whom he means: the one he strikes at, or the nearest before him.
func _aimed() -> SliceDemon:
	var h := lv.hero
	if fair(h.target):
		return h.target
	var best: SliceDemon = null
	var least := INF
	for d in lv.demons:
		if not fair(d):
			continue
		var to: Vector3 = (d.position - h.position) * Vector3(1, 0, 1)
		if to.length() > NEAR_FOE:
			continue
		var cost := to.length() * (1.0 if to.normalized().dot(h.forward()) > 0.3 else 1.8)
		if cost < least:
			least = cost
			best = d
	return best


## The next one asked takes another, if there is one.
func _other(than: SliceDemon) -> SliceDemon:
	var best := than
	var least := INF
	for d in lv.demons:
		if fair(d) and d != than and d.position.distance_to(lv.hero.position) < NEAR_FOE and d.position.distance_to(than.position) < least:
			least = d.position.distance_to(than.position)
			best = d
	return best


## One of them kneels here and could use a hand.
func fallen_by(p: Vector3) -> SliceAlly:
	for a in band:
		if a.state == "down" and a.st_t > 0.5 and a.position.distance_to(p) < 2.1:
			return a
	return null


## He woke at a lamp: they are there, whole again.
func regroup() -> void:
	waiting = false
	for s in stones:
		s.node.queue_free()
	stones.clear()
	for a in band:
		if a.state == "post":
			continue
		a._path.clear()
		a.stop_action()
		a.foe = null
		a.ordered = false
		a._left = 0
		a.call_cd = 0.0
		a.ward.mend()
		a._set_state("with")
		var at := a.spot_by(lv.hero.position)
		if at != Vector3.INF:
			a.position = at


# ------------------------------------------------------------------ words
func say(a: SliceAlly, what: String, sure := false) -> void:
	if a == null or not lv.story.talk.is_empty() or _mouth > 0.0 and not sure or lv.hud._say_t > 0.5 and not sure:
		return
	_mouth = 7.0
	lv.hud.say(a.title, a.k.says[what].pick_random(), 2.6)


## Somebody draws back to strike him from behind.
func _warn() -> void:
	if _back > 0.0 or _mouth > 0.0 or lv.hero.dead:
		return
	var h := lv.hero
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and d.state == "windup" and d.melee() and d.group != "boss":
			var to: Vector3 = (d.position - h.position) * Vector3(1, 0, 1)
			if to.length() < 4.0 and to.normalized().dot(h.forward()) < -0.35:
				for a in band.filter(func(o): return o.ward.spared) + band: # who only watches sees it first
					if a.up() and not a.state in ["post", "apart"] and a.position.distance_to(h.position) < 14.0:
						_back = 11.0 if a.ward.spared else 20.0
						say(a, "behind")
						return


## What the button does now, for the hint beside their names.
func button() -> String:
	return "Hold [s_next]" if SliceKeys.pad and SliceKeys.bound("s_ally", true) == "" else "[s_ally]"
