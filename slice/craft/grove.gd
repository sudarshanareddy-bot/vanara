class_name SliceGrove
extends Node3D
## Gathering. Every tree, banana plant and mossy rock of the land that gives
## something is known here by its kind (craft.json says what it gives). A blow,
## a stone from the sling, an arrow or the use button shakes it: the real tree
## sways, its fruit falls with weight and lands on whoever stands below, and
## what is left rolls to Angada by itself. Nothing has to be picked up by hand.

const CELL := 8.0
const REACH := 1.25 ## how near the bark he must stand for the use button
const WAYS := { ## how he does it: clip, from, the moment it gives, to, speed, both hands free?
	"kick": ["Kick_Front", 0.12, 0.38, 0.75, 1.5, false],
	"cut": ["Sword_Regular_A", 0.04, 0.24, 0.45, 1.1, false],
	"pluck": ["Knife_Throw", 0.05, 0.36, 0.6, 1.2, false],
	"break": ["Overhead_Slam", 0.3, 0.76, 1.1, 1.6, false],
	"pull": ["Rope_Pull", 0.0, 0.72, 1.0, 1.25, true],
	"pray": ["Land_Hero", 0.42, 2.6, 3.2, 1.0, true],
}
const BIG := {"mango": 1.25, "coconut": 1.35, "bamboo": 1.0} ## larger than life, to be seen from the game's camera
const FRUIT := {"mango": 0.2, "coconut": 0.2, "banana": 0.1}

var lv: SliceLevel
var trees: Array[Dictionary] = []
var kinds := {} ## plant model -> id in craft.json
var cells := {}
var drops: Array[Dictionary] = []
var bleeding := {} ## rakshasa -> [seconds left, harm per second, until the next drop]
var _swaying: Array[Dictionary] = []
var _by_place := {}
var _rng := RandomNumberGenerator.new()


func setup(level: SliceLevel) -> void:
	lv = level
	_rng.seed = 77
	var book := SliceBag.read()
	for id in book.trees:
		for k in book.trees[id].kinds:
			kinds[k] = id


## The level planted something. at: the spot its copy is drawn from; foot: where
## the trunk stands; crown: points its fruit can hang from.
func planted(model: String, at: Vector3, foot: Vector3, tall: float, thick: float, crown: Array) -> void:
	if not kinds.has(model) or lv.world.rim(foot.x, foot.z) > -1.5:
		return
	var n := {"id": kinds[model], "model": model, "at": foot, "tall": tall, "thick": thick, "crown": crown, "ripe": true, "wait": 0.0,
		"copies": [], "fruit": [], "sway": 0.0, "bend": 0.0, "way": Vector3.RIGHT, "born": 1.0}
	trees.append(n)
	_by_place["%s %.3f %.3f" % [model, at.x, at.z]] = n
	var c := Vector2i(floori(foot.x / CELL), floori(foot.z / CELL))
	cells.get_or_add(c, []).append(n)


## And drew it: this copy in this MultiMesh is that tree.
func drawn(model: String, at: Vector3, mm: MultiMesh, i: int) -> void:
	var n: Variant = _by_place.get("%s %.3f %.3f" % [model, at.x, at.z])
	if n != null:
		n.copies.append([mm, i, mm.get_instance_transform(i)])


func wants(model: String) -> bool:
	return kinds.has(model)


func info(n: Dictionary) -> Dictionary:
	return SliceBag.book.trees[n.id]


## Does anything in this land give it?
func grows(good: String) -> bool:
	if good == "iron":
		return true
	return trees.any(func(n): return info(n).gives.has(good))


## Fruit in the crowns, once everything stands.
func ripen_all() -> void:
	for n in trees:
		_bear(n, false)


func _bear(n: Dictionary, grow: bool) -> void:
	n.ripe = true
	for f in FRUIT:
		if not info(n).gives.has(f) or n.crown.is_empty():
			continue
		for i in int(info(n).gives[f]) + (2 if f == "mango" else 0):
			var p: Vector3 = n.crown[_rng.randi() % n.crown.size()]
			var m := SliceGoods.make(f)
			add_child(m)
			m.position = p + Vector3(_rng.randf_range(-0.3, 0.3), -_rng.randf_range(0.25, 0.5), _rng.randf_range(-0.3, 0.3))
			m.rotation.y = _rng.randf() * TAU
			var big: float = BIG.get(f, 1.0)
			for g: GeometryInstance3D in m.get_children():
				g.visibility_range_end = 38.0
				g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if grow:
				m.scale = Vector3.ONE * 0.01
				m.create_tween().tween_property(m, "scale", Vector3.ONE * big, 4.0)
			else:
				m.scale = Vector3.ONE * big
			n.fruit.append([f, m, m.position])


# ------------------------------------------------------------------ finding a tree
func around(p: Vector3, far: float) -> Array:
	var out := []
	var r := ceili(far / CELL)
	var c := Vector2i(floori(p.x / CELL), floori(p.z / CELL))
	for i in range(-r, r + 1):
		for j in range(-r, r + 1):
			for n in cells.get(c + Vector2i(i, j), []):
				if Vector2(n.at.x - p.x, n.at.z - p.z).length() - n.thick < far:
					out.append(n)
	return out


## The tree he could gather from with the use button, or {}.
func near(h: SliceHero) -> Dictionary:
	if not h.mover.grounded() or h.mover.floor_kind in ["limb", "perch"] or h.crouching or h.weapon == "tree":
		return {}
	var best := {}
	var least := INF
	for n in around(h.position, REACH):
		if not n.ripe or absf(n.at.y - h.position.y) > 1.6 or _bag_full(n):
			continue
		var to: Vector3 = (n.at - h.position) * Vector3(1, 0, 1)
		var cost: float = to.length() - n.thick + (0.8 if to.length() > 0.3 and h.forward().dot(to.normalized()) < 0.0 else 0.0)
		if info(n).get("low", false):
			cost += 0.5 # a tree is meant before a stone beside it
		if cost < least:
			least = cost
			best = n
	if best and (_other_use(h.position) or lv.lamps.any(func(l): return l.reach(h.position)) or not lv.bag.calm()):
		return {}
	return best


## The button already means something else here: a talk, a bundle of palm leaves.
func _other_use(p: Vector3) -> bool:
	return lv.story != null and (not lv.story._talk_here().is_empty() or lv.story._bundles.any(func(b): return p.distance_to(b.at) < 2.2))


## Nothing it gives would fit in the bag.
func _bag_full(n: Dictionary) -> bool:
	var g: Dictionary = info(n).gives
	return not g.is_empty() and g.keys().all(func(id): return lv.bag.full(id))


# ------------------------------------------------------------------ the use button
func begin(h: SliceHero, n: Dictionary) -> void:
	h._end_attack()
	var w: Array = WAYS[info(n).way]
	var to: Vector3 = (n.at - h.position) * Vector3(1, 0, 1)
	h.gather = {"n": n, "ct": w[1], "done": false}
	if to.length() > 0.1:
		h.facing = atan2(to.x, to.z)
	if w[5]:
		h._hands_free(true)
	h.play_action(w[0], w[4], 0.1)
	h.anim.seek(w[1], true)
	h.action_left = 99.0
	if info(n).way != "pray":
		lv.audio.play_at("swing1", h.position, -8.0, 0.9)


## Goes on until it is done. Returns false when it is over.
func work(h: SliceHero, dt: float) -> void:
	var g: Dictionary = h.gather
	var n: Dictionary = g.n
	var way: String = info(n).way
	var w: Array = WAYS[way]
	g.ct += dt * w[4]
	if way == "pray":
		_pray(h, g, dt)
	elif way == "pull" and not g.done:
		n.bend = 0.035 * smoothstep(0.0, w[2], g.ct)
		n.way = h.forward() * -1.0
		_stir(n, 0.004)
	if not g.done and g.ct >= w[2]:
		g.done = true
		if way == "pray":
			_blessed(h, n)
		else:
			if way == "kick" or way == "break":
				lv.kick(0.1)
				lv.audio.play_at("hit%d" % (_rng.randi() % 3), n.at, -5.0, 0.75)
			lv.noise(n.at, SliceSenses.LANDING)
			shake(n, h.position, 1.0)
	if g.ct >= w[3] or g.done and h._stick().length() > 0.3 and way != "pray":
		stop(h)


func stop(h: SliceHero) -> void:
	if h.gather.is_empty():
		return
	h.gather = {}
	PolyStance.rise(h.skel)
	h.stop_action()
	h.anim.speed_scale = 1.0


func _pray(h: SliceHero, g: Dictionary, dt: float) -> void:
	PolyStance.sit(h.skel) # on the ground, legs crossed, hands open
	if h.anim.current_animation_position > 0.55:
		h.anim.seek(0.55, true)
		h.anim.speed_scale = 0.0
	if not g.done and h._stick().length() > 0.5 and g.ct > 0.7:
		stop(h) # he gets up again
		return
	g.next = g.get("next", 0.0) - dt
	if g.next <= 0.0:
		g.next = 0.32
		SliceFx.burst(lv, h.position + Vector3(0, 3.0, 0), "blessing", Vector3.DOWN, 0.6)


func _blessed(h: SliceHero, n: Dictionary) -> void:
	h.bhakti = minf(h.max_bhakti, h.bhakti + 50.0)
	SliceFx.burst(lv, h.position + Vector3(0, 0.6, 0), "gold", Vector3.UP, 1.0)
	lv.audio.play("bell", -8.0)
	lv.rustle(h.position + Vector3(0, 3.4, 0), 1.0)
	lv.devotion.deed("pray", "peepal")
	lv.hud.toast("The peepal hears you. The lotus fills")
	_spent(n)


# ------------------------------------------------------------------ blows and shots
## A blow of his reaches these trunks as well.
func struck(h: SliceHero, c: Dictionary, any: bool) -> void:
	var ahead := h.forward()
	var hit := false
	for n in around(h.global_position, c.range + 0.4):
		var to: Vector3 = (n.at - h.global_position) * Vector3(1, 0, 1)
		var off: float = to.length() - n.thick
		if absf(n.at.y - h.global_position.y) > 1.8 or off > minf(c.range, 3.4) or info(n).way == "pray":
			continue
		if c.shape in ["arc", "line", "slam"] and to.length() > 0.4 and rad_to_deg(ahead.angle_to(to)) > (62.0 if c.shape == "arc" else 38.0):
			continue
		if info(n).get("low", false) and (any or c.dmg < 14.0):
			continue # stones are broken on purpose, not in the middle of a fight
		var gave: bool = n.ripe
		shake(n, h.global_position, 1.0 + (0.6 if c.dmg >= 22.0 else 0.0))
		if gave and not hit and not any:
			lv.audio.play_at("hit%d" % (_rng.randi() % 3), n.at, -6.0, 0.7)
			lv.hitstop(0.05)
			lv.kick(0.08)
			SliceFx.burst(lv, h.global_position + to.normalized() * maxf(off, 0.4) + Vector3(0, 1.0, 0), "chips", -to.normalized() + Vector3.UP * 0.5, 0.8)
		hit = true


## A stone, spear or arrow flies past here. True if it struck fruit.
func shot(p: Vector3) -> bool:
	for n in around(p, 4.0):
		if not n.ripe or n.fruit.is_empty():
			continue
		for f in n.fruit:
			if (f[1] as Node3D).global_position.distance_to(p) < 0.6:
				shake(n, p - Vector3(0, 0, 0.1), 0.8)
				return true
	return false


## It stuck in wood or stone.
func shot_lands(p: Vector3) -> void:
	for n in around(p, 0.7):
		if p.y > n.at.y - 0.3 and info(n).way != "pray" and not info(n).get("low", false):
			shake(n, p + (p - n.at) * Vector3(1, 0, 1), 0.8)
			return


## It sways, sheds leaves and gives what it has.
func shake(n: Dictionary, from: Vector3, power: float) -> void:
	var push: Vector3 = (n.at - from) * Vector3(1, 0, 1)
	n.way = push.normalized() if push.length() > 0.05 else Vector3.RIGHT
	var soft: float = {"bamboo": 0.1, "areca": 0.06, "palm": 0.045, "banana": 0.16, "mango": 0.03, "neem": 0.03, "wild": 0.035, "banyan": 0.014, "peepal": 0.012}.get(n.id, 0.0)
	_stir(n, soft * power)
	var low: bool = info(n).get("low", false)
	if n.id == "lotus":
		SliceBits.of(lv).ripple(n.at + Vector3(0, 0.03, 0), 1.3)
	elif low:
		SliceFx.burst(lv, n.at + Vector3(0, 0.4, 0), "stones", Vector3.UP, power)
	else:
		lv.rustle(n.at + Vector3(0, clampf(n.tall * 0.55, 0.8, 5.0), 0), 1.3 * power)
	if not n.ripe:
		return
	var ff: Array = n.fruit
	var gives: Dictionary = info(n).gives
	for id in gives:
		for i in int(gives[id]):
			var at: Vector3
			var vel := Vector3(_rng.randf_range(-0.7, 0.7), 0, _rng.randf_range(-0.7, 0.7))
			var hung := ff.filter(func(f): return f[0] == id)
			if not hung.is_empty():
				at = (hung[0][1] as Node3D).position
				vel = vel * 0.35 - n.way * 0.2 # nearly straight down: he can drop them on a head
				if id == "coconut":
					vel = _over_a_head(at, vel)
				(hung[0][1] as Node3D).queue_free()
				ff.erase(hung[0])
			else: # torn or cut off, it springs away from the trunk towards him
				var back: Vector3 = (from - n.at) * Vector3(1, 0, 1)
				back = back.normalized() if back.length() > 0.1 else -n.way
				at = n.at + back * (n.thick + 0.25) + Vector3(0, 0.5 if low else minf(1.9, n.tall * 0.4), 0)
				vel = back.rotated(Vector3.UP, _rng.randf_range(-0.9, 0.9)) * _rng.randf_range(1.0, 2.2) + Vector3(0, _rng.randf_range(2.2, 3.6), 0)
			drop(id, at, vel, _rng.randf() * 0.18 if not hung.is_empty() else 0.0)
	for f in ff: # the rest of the fruit stays to be seen no more than it is worth
		(f[1] as Node3D).queue_free()
	n.fruit = []
	_spent(n)
	if lv.bag.meet(n.id):
		lv.progress.want()


## A rakshasa nearly below: the coconut leans his way.
func _over_a_head(at: Vector3, vel: Vector3) -> Vector3:
	for e in lv.demons:
		if not is_instance_valid(e) or e.dead or not e.visible or e.state == "dormant":
			continue
		var to: Vector3 = e.global_position - at
		var flat := to * Vector3(1, 0, 1)
		if to.y < -1.5 and flat.length() < 2.4:
			return flat / sqrt(2.0 * (-to.y - e.tall()) / 17.0) if -to.y > e.tall() + 0.5 else vel
	return vel


func _spent(n: Dictionary) -> void:
	n.ripe = false
	n.wait = float(info(n).again)
	if lv.bag.meet(n.id):
		lv.progress.want()


func _stir(n: Dictionary, much: float) -> void:
	n.sway = maxf(n.sway, much)
	if not n in _swaying:
		n.t = 0.0
		_swaying.append(n)
	elif much > 0.005:
		n.t = 0.0


## The nearest bamboo to something he let go of: it springs back.
func spring(p: Vector3, way: Vector3) -> void:
	for n in around(p, 1.5):
		if n.id == "bamboo":
			n.way = way.normalized() if way.length() > 0.1 else Vector3.RIGHT
			_stir(n, 0.16)
			lv.rustle(p, 1.0)
			return


# ------------------------------------------------------------------ what falls
func drop(id: String, at: Vector3, vel := Vector3.ZERO, wait := 0.0) -> void:
	var m := SliceGoods.make(id)
	add_child(m)
	m.global_position = at
	m.rotation = Vector3(_rng.randf(), _rng.randf() * TAU, _rng.randf())
	m.scale = Vector3.ONE * BIG.get(id, 1.25)
	drops.append({"id": id, "node": m, "vel": vel, "wait": wait, "t": 0.0, "rest": -1.0, "from": at.y, "spin": Vector3(_rng.randf_range(-6, 6), _rng.randf_range(-3, 3), _rng.randf_range(-6, 6)), "hurt": id == "coconut" or id == "mango"})


func _tick_drops(dt: float) -> void:
	var h := lv.hero
	var chest := h.global_position + Vector3(0, 0.9, 0)
	for d in drops.duplicate():
		var m: Node3D = d.node
		d.wait -= dt
		if d.wait > 0.0:
			continue
		d.t += dt
		if d.has("fly"): # drawn to him, faster and faster
			d.fly += dt
			var to := chest - m.global_position
			var step: float = (5.0 + d.fly * 26.0) * dt
			m.scale = m.scale.lerp(Vector3.ONE * 0.55, clampf(dt * 5.0, 0, 1))
			if to.length() < step + 0.35:
				lv.bag.take(d.id)
				lv.audio.play_at("step", chest, -9.0, 1.9)
				_gone(d)
			elif h.dead:
				d.erase("fly")
			else:
				m.global_position += to.normalized() * step
			continue
		if d.rest < 0.0:
			var left := dt
			while left > 0.0:
				var s := minf(left, 1.0 / 60.0)
				left -= s
				d.vel.y -= 17.0 * s
				var p: Vector3 = m.global_position + d.vel * s
				var ground: float = lv.world.floor_at(p + Vector3(0, 0.3, 0), 0.3, false).y + 0.13
				if d.hurt and d.vel.y < -4.0:
					_bonk(d, p)
				if p.y < SliceWorld.WATER:
					SliceFx.burst(lv, p, "water", Vector3.UP, 0.5)
					_gone(d)
					break
				if p.y <= ground and d.vel.y < 0.0:
					p.y = ground
					if d.vel.y < -3.0:
						lv.audio.play_at("step", p, -3.0 if d.id == "coconut" else -9.0, 0.6 if d.id == "coconut" else 1.2)
						if d.from - p.y > 2.5 and d.id == "coconut":
							lv.noise(p, SliceSenses.STONE)
							SliceFx.burst(lv, p, "dust", Vector3.UP, 0.3)
					d.hurt = false
					d.vel = Vector3(d.vel.x * 0.55, -d.vel.y * 0.36, d.vel.z * 0.55)
					d.spin *= 0.5
					if d.vel.length() < 1.1:
						d.rest = 0.0
						m.global_position = p
						break
				m.global_position = p
			m.rotation += d.spin * dt
		else:
			d.rest += dt
		if not d in drops:
			continue
		# lies for a moment, so that he sees what he has won, then comes to him
		var far := m.global_position.distance_to(chest)
		if (d.rest > 0.25 or d.t > 1.6) and not h.dead and (far < 7.5 or d.t > 6.0 and far < 14.0) and not lv.bag.full(d.id):
			d.fly = 0.0
		elif d.t > 45.0:
			_gone(d)


func _gone(d: Dictionary) -> void:
	drops.erase(d)
	d.node.queue_free()


## Fruit falls on somebody's head.
func _bonk(d: Dictionary, p: Vector3) -> void:
	for e in lv.demons:
		if not is_instance_valid(e) or e.dead or not e.visible or e.state in ["dormant", "emerge", "blink", "turn"]:
			continue
		var to: Vector3 = p - e.global_position
		if to.y > 0.4 and to.y < e.tall() + 0.25 and Vector2(to.x, to.z).length() < e.radius + 0.25:
			var hard: bool = d.id == "coconut"
			var fell: float = clampf(d.from - p.y, 0.0, 8.0)
			lv._hurt(e, {"dmg": 22.0 + fell * 4.0 if hard else 5.0, "power": 0.4, "effect": "down" if hard and not e.heavy() else "", "poise": 12.0 if hard else 2.0}, 1.0, p + Vector3(0.05, 0, 0), p)
			d.hurt = false
			d.vel = Vector3(_rng.randf_range(-2, 2), 2.5, _rng.randf_range(-2, 2))
			return


## Iron from the armour of the fallen.
func spoils(d: SliceDemon) -> void:
	var s: Dictionary = SliceBag.book.spoils
	for i in int(s.get(d.kind, s["else"])):
		drop("iron", d.global_position + Vector3(0, 1.0, 0), Vector3(_rng.randf_range(-1.6, 1.6), 3.0, _rng.randf_range(-1.6, 1.6)), 0.25)


func bleed(d: SliceDemon, harm: float) -> void:
	bleeding[d] = [4.0, harm, 0.5]


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	_tick_drops(dt)
	for n in _swaying.duplicate():
		n.t += dt
		var k: float = n.sway * exp(-n.t * 1.9)
		var a: float = k * sin(n.t * (9.0 if n.id in ["bamboo", "banana", "areca"] else 7.0) + 0.6) + n.bend
		n.bend = move_toward(n.bend, 0.0, dt * 0.25)
		if k < 0.0008 and n.bend <= 0.0:
			a = 0.0
			n.sway = 0.0
			_swaying.erase(n)
		var axis: Vector3 = Vector3.UP.cross(n.way).normalized()
		var turn := Transform3D(Basis(axis, a), n.at) * Transform3D(Basis(), -n.at)
		for c in n.copies:
			(c[0] as MultiMesh).set_instance_transform(c[1], turn * (c[2] as Transform3D))
		for f in n.fruit:
			(f[1] as Node3D).position = turn * (f[2] as Vector3)
	for n in trees:
		if not n.ripe:
			n.wait -= dt
			if n.wait <= 0.0 and lv.hero.position.distance_to(n.at) > 5.0:
				_bear(n, true)
	for d in bleeding.keys():
		if not is_instance_valid(d) or d.dead:
			bleeding.erase(d)
			continue
		var b: Array = bleeding[d]
		b[0] -= dt
		b[2] -= dt
		if b[2] <= 0.0:
			b[2] = 0.5
			# it wears him down but never strikes the last blow
			var harm: float = minf(b[1] * 0.5, d.hp - 1.0)
			if harm > 0.2:
				d.hp -= harm
				d.last_hit = Time.get_ticks_msec() / 1000.0
				SliceFx.burst(lv, d.global_position + Vector3(0, d.tall() * 0.6, 0), SliceOutlaws.struck(d), Vector3.UP, 0.25)
		if b[0] <= 0.0:
			bleeding.erase(d)


## A new journey: the land bears again, nothing lies about.
func clear() -> void:
	for d in drops.duplicate():
		_gone(d)
	bleeding.clear()
	for n in trees:
		if not n.ripe:
			_bear(n, false)
