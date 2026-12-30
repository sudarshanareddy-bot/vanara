class_name SliceNightRing
extends SliceExtra
## The night round the two who lie bound. Fires stand in a ring, and the serpents of Indrajit shun them; where a fire has
## burnt down they come in out of the dark. Angada feeds a fire, or he strikes a serpent: he cannot stand everywhere.
##   "fires": how many, "r": how far out they stand, "ring": where the backs of the vanaras are
##   "rounds": [{"flag": id of an extra "flag", "after": facts, "secs", "serpents": seconds between two, "burn": seconds a fire lasts,
##              "foes": [[second, kind, degrees], ...], "arrows": seconds between two arrows out of the dark (0: none), "low": how many fires are low at the start}]
##   "herb": facts; if they hold, the healer of Lanka has sent an herb: once a round, when he is badly hurt, it heals him

const FAR := 27.0
const MOST := 6 ## so many serpents reach the ring, and a quarter of a minute is lost

var fires: Array = []
var snakes: Array = []
var _round := -1
var _t := 0.0
var _next := 0.0
var _arrow := 0.0
var _sent := 0
var _through := 0
var _herb := false
var _men: Array = []
var _feeding := -1
var _fed := 0.0


func first() -> Dictionary:
	return {"fires": 6, "r": 13.0, "ring": 10.0, "rounds": [], "herb": [], "seen": []}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 24.0


func begin() -> void:
	position = lv.ground(d.at)
	for i in int(d.fires):
		var a: float = TAU * (i + 0.5) / float(d.fires)
		var at := lv.ground([d.at[0] + sin(a) * d.r, d.at[1] + cos(a) * d.r])
		var n := Node3D.new()
		add_child(n)
		n.global_position = at
		var c := SliceCarver.new()
		c.turned([[0.5, -0.4], [0.5, 0.12, "petals", 1.0], [0.24, 0.3], [0.24, 0.55], [0.72, 0.85, "beads", 1.0], [0.76, 1.0], [0.6, 0.92], [0.0, 0.8]], 12)
		var m := MeshInstance3D.new()
		m.mesh = c.mesh()
		m.material_override = SliceOrnate.stone("bronze", lv)
		n.add_child(m)
		var f := SliceFx.fire(0.9, true)
		f.position.y = 0.95
		n.add_child(f)
		n.visible = false
		fires.append({"at": at, "a": a, "node": n, "flame": f, "left": 1.0, "solid": false})


func _flag(id_: String) -> SliceExtra:
	for x in lv.extras:
		if x.id == id_:
			return x
	return self


func _which() -> int:
	for i in d.rounds.size():
		if not _flag(d.rounds[i].flag).on:
			return i if lv.story.holds(d.rounds[i].get("after", [])) else -1
	return -1


func _start(i: int) -> void:
	_round = i
	_t = 0.0
	_sent = 0
	_through = 0
	_herb = false
	_next = 3.0
	_arrow = 5.0
	_clear()
	if i < 0:
		return
	var q: Dictionary = d.rounds[i]
	for k in fires.size():
		fires[k].left = 0.28 if k < int(q.get("low", 1)) * 2 and k % 2 == 0 else 0.75 + 0.05 * k


func _clear() -> void:
	for s in snakes:
		s.node.queue_free()
	snakes = []
	for m in _men:
		if is_instance_valid(m):
			lv.demons.erase(m)
			m.queue_free()
	_men = []


func again() -> void:
	_start(-1)


func tick(dt: float) -> void:
	var there: bool = lv.story.holds(d.seen)
	for f in fires:
		f.node.visible = there
		if there and not f.solid:
			f.solid = true
			lv.world.add_box(Vector2(f.at.x, f.at.z), Vector2(0.5, 0.5), 0.0, f.at.y - 0.2, f.at.y + 1.0)
		var much: float = clampf(f.left, 0.0, 1.0)
		f.flame.visible = much > 0.02
		f.flame.scale = Vector3.ONE * (0.35 + 0.75 * much)
	if not there:
		return
	var i := _which()
	if i != _round:
		_start(i)
	if i < 0:
		return
	var q: Dictionary = d.rounds[i]
	_t += dt
	for f in fires:
		f.left -= dt / float(q.burn)
	_feed(dt)
	_next -= dt
	if _next <= 0.0 and _t < q.secs - 6.0:
		_next = q.serpents
		_comes()
	for s in snakes.duplicate():
		if s in snakes:
			_crawl(s, dt)
	while _sent < q.get("foes", []).size() and q.foes[_sent][0] < _t:
		var e: Array = q.foes[_sent]
		var a := deg_to_rad(float(e[2]))
		_men.append(lv._spawn(SlicePlan.rakshasa(e[1]), position + Vector3(sin(a), 0, cos(a)) * 22.0, "night", true))
		_sent += 1
	if q.get("arrows", 0.0) > 0.0 and _t < q.secs:
		_arrow -= dt
		if _arrow <= 0.0:
			_arrow = q.arrows
			var a := randf() * TAU
			var from := lv.hero.position + Vector3(sin(a) * 19.0, 2.6, cos(a) * 19.0)
			lv.audio.play_at("swing1", from, 3.0, 1.6)
			lv.loose_arrow(from, lv.hero.position + Vector3(0, 1.1, 0), 9.0)
	if not _herb and not d.herb.is_empty() and lv.hero.hp < lv.hero.max_hp * 0.4 and lv.story.holds(d.herb):
		_herb = true
		lv.hero.hp = minf(lv.hero.max_hp, lv.hero.hp + lv.hero.max_hp * 0.45)
		lv.hud.toast("The healer's herb. She sent it out to you through the wall", true)
	if _t > q.secs + 4.0: # it is growing light: whoever still keeps away from him goes
		for m in _men:
			if is_instance_valid(m) and not m.dead and m.position.distance_to(lv.hero.position) > 11.0:
				SliceFx.burst(lv, m.position + Vector3(0, 1.0, 0), "smoke", Vector3.UP, 1.0)
				lv.demons.erase(m)
				m.queue_free()
	if _t > q.secs and snakes.is_empty() and not _men.any(func(m): return is_instance_valid(m) and not m.dead):
		_flag(q.flag).finish()
		for f in fires:
			f.left = maxf(f.left, 0.7)


func _feed(dt: float) -> void:
	var h := lv.hero
	var by := -1
	for k in fires.size():
		if h.position.distance_to(fires[k].at) < 2.4:
			by = k
	if by < 0:
		_feeding = -1
		return
	if fires[by].left < 0.8:
		lv.tip = "[s_interact]  Feed the fire"
		if Input.is_action_just_pressed("s_interact") and _feeding < 0:
			_feeding = by
			_fed = 0.7
			h.play_action("Take", 1.4, 0.1) if h.anim.has_animation("Take") else null
	if _feeding == by:
		_fed -= dt
		if _fed <= 0.0:
			fires[by].left = 1.0
			_feeding = -1
			for s in snakes: # the flames leap up, and what lay in wait there flinches back into the dark
				if absf(angle_difference(s.a, fires[by].a)) < 0.6 and s.r > d.ring + 1.0:
					s.r = maxf(s.r, d.r + 9.0)
			SliceFx.burst(lv, fires[by].at + Vector3(0, 1.2, 0), "sparks", Vector3.UP, 1.2)
			lv.audio.play_at("fire", fires[by].at, 0.0, 1.0)


## A serpent comes out of the dark, towards the fire that burns lowest.
func _comes() -> void:
	var a := randf() * TAU
	var n := Node3D.new()
	n.set_meta("hangs", true)
	add_child(n)
	var b := SliceSerpent.flying(3.4, 0.17, 0.32)
	b.position.y = 0.2
	n.add_child(b)
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.55, 0.9, 0.35)
	glow.light_energy = 1.1
	glow.omni_range = 3.6
	glow.position.y = 0.8
	n.add_child(glow)
	var s := {"node": n, "a": a, "r": FAR, "hp": 1}
	snakes.append(s)
	_place(s, a, FAR, 1.0)


func _fire_at(a: float) -> Dictionary:
	var best: Dictionary = fires[0]
	for f in fires:
		if absf(angle_difference(a, f.a)) < absf(angle_difference(a, best.a)):
			best = f
	return best


func _place(s: Dictionary, a: float, r: float, k: float) -> void:
	var was: Vector3 = s.node.global_position
	s.a = a
	s.r = r
	var p := lv.ground([d.at[0] + sin(a) * r, d.at[1] + cos(a) * r])
	s.node.global_position = p
	var way := (p - was) * Vector3(1, 0, 1)
	if way.length() > 0.001:
		s.node.rotation.y = lerp_angle(s.node.rotation.y, atan2(way.x, way.z), k)


func _crawl(s: Dictionary, dt: float) -> void:
	var stop: float = d.r + 4.0
	var r: float = s.r
	var a: float = s.a
	if _t > float(d.rounds[_round].secs): # the hour is over: they go back into the dark
		r += 5.0 * dt
		if r > FAR:
			snakes.erase(s)
			s.node.queue_free()
			return
	elif r > stop:
		r -= 3.6 * dt
	elif _fire_at(a).left > 0.12 and r > d.r - 0.5: # it burns: along the edge of the light to the lowest one
		var low: Dictionary = fires[0]
		for f in fires:
			if f.left < low.left:
				low = f
		var to := angle_difference(a, low.a)
		a += signf(to) * minf(absf(to), 2.4 / r * dt) if absf(to) > 0.05 else sin(_t * 1.3) * 0.1 * dt
	else:
		r -= 2.7 * dt
	_place(s, a, r, clampf(dt * 8.0, 0, 1))
	var h := lv.hero
	if h.position.distance_to(s.node.global_position) < 1.3 and s.get("bit", 0.0) <= 0.0:
		s.bit = 1.6
		h.take_hit(7.0, s.node.global_position)
	s.bit = float(s.get("bit", 0.0)) - dt
	if r <= d.ring:
		snakes.erase(s)
		s.node.queue_free()
		_through += 1
		lv.kick(0.4)
		if _through >= MOST:
			lv.hud.toast("Too many have come through. The host closes the ring again. Feed the fires!", true)
			_t = maxf(_t - 15.0, 0.0) # a quarter of a minute is lost, not the whole watch
			_through = 0
			for q in snakes:
				q.node.queue_free()
			snakes = []
			for f in fires:
				f.left = maxf(f.left, 0.6)
		else:
			lv.hud.toast("A serpent is through! Where a fire is low, they come in", true)


func struck(h: SliceHero, c: Dictionary) -> void:
	var fwd := Vector3(sin(h.facing), 0, cos(h.facing))
	for s in snakes.duplicate():
		var to: Vector3 = (s.node.global_position - h.position) * Vector3(1, 0, 1)
		if to.length() < maxf(3.2, float(c.get("range", 0.0)) + 0.6) and (to.length() < 1.6 or to.normalized().dot(fwd) > 0.2):
			SliceFx.burst(lv, s.node.global_position + Vector3(0, 0.4, 0), "smoke", Vector3.UP, 0.8)
			lv.audio.play_at("hit0", s.node.global_position, 0.0, 1.3)
			snakes.erase(s)
			s.node.queue_free()


func sign_at() -> Vector3:
	var low: Dictionary = fires[0]
	for f in fires:
		if f.left < low.left:
			low = f
	return low.at + Vector3(0, 3.0, 0)


## The robot goes to whatever is most urgent, with real buttons.
func robot(w: Object, m: SliceTask) -> bool:
	if m.d.type != "solve":
		return false
	var i := _which()
	if i < 0 or not m.id in _flag(d.rounds[i].flag).d.opens:
		return false
	var h := lv.hero
	for n in 90 * 60:
		if _flag(d.rounds[i].flag).on or h.dead:
			break
		var near: Dictionary = {}
		for s in snakes:
			if s.r < d.r + 2.5 and (near.is_empty() or s.r < near.r):
				near = s
		var low: Dictionary = fires[0]
		for f in fires:
			if f.left < low.left:
				low = f
		if not near.is_empty() and low.left > -0.2:
			var p: Vector3 = near.node.global_position
			if h.position.distance_to(p) < 2.2:
				w._stop()
				h.facing = atan2(p.x - h.position.x, p.z - h.position.z)
				await w._press("s_attack")
			else:
				w._steer(p)
		elif low.left < 0.5:
			if h.position.distance_to(low.at) < 2.1:
				w._stop()
				await w._press("s_interact")
				await w.t._frames(45)
			else:
				w._steer(low.at + (h.position - low.at) * Vector3(1, 0, 1) * 0.1)
		else:
			w._stop()
		if n % 40 == 0:
			w._slay()
		await w.t._frames(2)
	w._stop()
	if not _flag(d.rounds[i].flag).on:
		print("    night: %.0f s, %d through, %d serpents, he is dead: %s, left: %s" % [_t, _through, snakes.size(), h.dead, _men.filter(func(x): return is_instance_valid(x) and not x.dead).map(func(x): return [x.kind, x.position])])
	return true
