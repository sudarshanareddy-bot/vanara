extends RefCounted
## Plays the Serpent Towers with the real buttons (part=walk level=rw_serpent_towers): glides, drives serpents out, rides
## the warm air, dives. What it proves: every tower can be reached from the one before it, and each riddle has its answer.

var w
var x: SliceSkyTowers
var lv: SliceLevel
var h: SliceHero


func play(walker, towers: SliceSkyTowers, m: SliceTask) -> bool:
	if m.id == "watchers": # the others come to where he stands
		w = walker
		x = towers
		lv = x.lv
		h = lv.hero
		if "from=watchers" in OS.get_cmdline_user_args():
			for f in ["first_tower", "bigger_ones", "smallest"]:
				x._done(f, true)
			for i in 400:
				if h.position.y > 19.0:
					break
				await w.t._frames(1)
			await w.t._frames(60)
			x.wings._put(x.tops["high"])
			await w.t._frames(40)
		var were := m.foes().size()
		await fly("nest", true)
		w.t._check(m.foes().size() < were or m.foes().any(func(f): return f.hp < f.max_hp * 0.9), "the dive strikes those who stand below")
		return false
	if not m.id in ["t1", "t2", "t3", "t4"]:
		return false
	w = walker
	x = towers
	lv = x.lv
	h = lv.hero
	for a in OS.get_cmdline_user_args(): # from=t4: the towers before it are given to him
		if a.begins_with("from=t") and m.id < a.substr(5):
			x._done({"t1": "first_tower", "t2": "bigger_ones", "t3": "smallest"}.get(m.id, "smallest"), true)
			x.wings._put(x.tops["high"])
			await w.t._frames(20)
			return true
	for i in 240:
		if h.position.y > 19.0:
			break
		await w.t._frames(1)
	w.t._check(h.position.y > 19.0, "Garuda sets him on the first tower")
	match m.id:
		"t1":
			await fly("b")
			await _drive("s1", "h1")
			w.t._check(x.gone.has("s1"), "shut in: the first serpent is gone")
			await fly("c")
			await _knock(x.posts[0].node.position)
			await _knock(x.posts[0].node.position)
			w.t._check(x.holes.h4.covered, "the stone lamp covers a hole")
			await _drive("s2", "h2")
			if not x.gone.has("s3"): # the last hole is under his own feet
				await _walk(x.holes.h3.at + (x.snakes.s3.home - x.holes.h3.at).normalized() * 0.8)
				await _flare("s3")
			w.t._check(x.gone.has("s3"), "no hole left: over the edge")
		"t2":
			await fly("nest")
			await _drive("s4", "h5")
			await _ask(x.spot(x.d.nest) + Vector3(0, 0, -2.0), func(): return is_instance_valid(x.wings.carries))
			await fly("safe")
			w.t._check(x.gone.has("young0") and x.gone.has("young1"), "two are safe")
		"t3":
			for i in 400:
				if h.position.distance_to(x.tops.nest) < 9.0:
					break
				await w.t._frames(1)
			await _ask(x.spot(x.d.nest) + Vector3(0, 0, -2.6), func(): return x._bitten)
			h.facing = PI
			for i in 600:
				if is_instance_valid(x.wings.carries):
					break
				await w.t._frames(1)
			w.t._check(lv.gifts.grown("garuda") == 2, "the wings have grown: warm air")
			await fly("k1")
			await _knock(x.vents.v1.at)
			w.t._check(x.vents.v1.open and not x.vents.v2.open, "one fire, one shaft: the other falls shut")
			await _ride("v1", 45.0)
			await fly("k2")
			await _knock(x.vents.v2.at)
			await _ride("v2", 70.0)
			await fly("high")
		"t4":
			for i in 600: # Garuda carries him up from the nest
				if h.position.y > 54.0 and h.mover.grounded():
					break
				await w.t._frames(1)
			await w.t._frames(60)
			w.t._check(lv.gifts.grown("garuda") == 3, "the wings have grown: the dive")
			await fly("g1")
			await _ride("v3", 88.0)
			await _dive(1)
			await fly("g2", true)
			if not x.vents.v4.open:
				w.t._check(false, "the dive breaks the stone lid")
				return false
			await _ride("v4", 88.0)
			await _dive(2)
			await fly("g3")
			for k in 4:
				if x.gone.has("s5"):
					break
				await _drive("s5", "h7")
			await _knock(x.vents.v5.at)
			await _ride("v5", 88.0)
			await _dive(3)
			for i in 700:
				if m.done:
					break
				await w.t._frames(1)
	for i in 90:
		if m.done:
			break
		await w.t._frames(1)
	return true


func _stick(v: Vector2) -> void:
	for q in [["s_left", -v.x], ["s_right", v.x], ["s_up", v.y], ["s_down", -v.y]]:
		if q[1] > 0.05:
			Input.action_press(q[0], clampf(q[1], 0, 1))
		else:
			Input.action_release(q[0])


func _spread() -> void:
	for i in 40:
		if x.wings.spread:
			return
		lv.gifts.wait["garuda"] = 0.0
		await w._press("s_gift")
		await w.t._frames(2)


## To the top of this tower; dive: straight down on its middle.
func fly(to: String, dive := false) -> void:
	var goal: Vector3 = x.tops[to]
	var from := h.position
	if not x.wings.spread:
		h.facing = atan2(goal.x - h.position.x, goal.z - h.position.z)
		await _spread()
	var low := INF
	var stands := 0
	var g := Vector2(x.d.great.at[0], x.d.great.at[1])
	for i in 2400:
		await w.t._frames(1)
		if i == 45 or i == 130:
			await _pic("fly_%s_%d" % [to, i])
		if i < 120 and x.wings.spread and Vector2(h.position.x, h.position.z).distance_to(g) < 14.0: # first out from beside the great tower
			var out := wrapf(atan2(h.position.x - g.x, h.position.z - g.y) - x.wings.heading, -PI, PI)
			_stick(Vector2(-clampf(out * 2.0, -1, 1), 0))
			continue
		var v := goal - h.position
		var far := Vector2(v.x, v.z).length()
		low = minf(low, h.position.y)
		if h.mover.grounded() and far < 9.0:
			break
		stands = stands + 1 if h.mover.grounded() else 0
		if stands > 40: # he fell short, and Garuda has set him back
			stands = 0
			_stick(Vector2.ZERO)
			h.facing = atan2(v.x, v.z)
			await _spread()
		if not x.wings.spread and h.mover.state == "air" and far > 9.0:
			await _spread()
		if h.mover.on_climb():
			await w._press("s_dodge")
			await _spread()
		var off := wrapf(atan2(v.x, v.z) - x.wings.heading, -PI, PI)
		var spare := -v.y - far / 5.5
		var s := Vector2(-clampf(off * 2.0, -1, 1), 1.0 if spare > 3.0 and absf(off) < 0.6 else 0.0)
		if far < (5.0 if dive or -v.y < 8.0 else 9.0) and x.wings.spread and h.mover.air_t > 0.5: # from high up the closed wings still carry him 10 m on
			_stick(Vector2.ZERO)
			if dive and far < 3.0 and -v.y > 8.0:
				await w._press("s_dodge")
				for k in 200:
					if h.mover.grounded():
						break
					await w.t._frames(1)
				break
			if not dive:
				await w._press("s_jump")
				for k in 420:
					if h.mover.grounded():
						break
					h.mover.fall_from = h.mover.pos.y
					await w.t._frames(1)
				break
		_stick(s)
	_stick(Vector2.ZERO)
	w.t._check(h.position.distance_to(goal) < 10.0, "he flies to %s (from %.0f high to %.0f, now at %.0f, %.0f m away)" % [to, from.y, goal.y, h.position.y, h.position.distance_to(goal)])


func _walk(p: Vector3) -> void:
	for i in 300:
		var v := p - h.position
		if Vector2(v.x, v.z).length() < 0.5:
			break
		w._steer(p)
		await w.t._frames(1)
	w._stop()


func _knock(p: Vector3) -> void:
	for i in 200:
		if Vector2(p.x - h.position.x, p.z - h.position.z).length() < 2.0:
			break
		w._steer(p)
		await w.t._frames(1)
	w._stop()
	h.facing = atan2(p.x - h.position.x, p.z - h.position.z)
	await _pic("knock")
	await w._press("s_attack")
	await w.t._frames(50)


func _flare(s: String) -> void:
	h.facing = atan2(x.snakes[s].home.x - h.position.x, x.snakes[s].home.z - h.position.z)
	lv.gifts.wait["garuda"] = 0.0
	x.wings.gifted("garuda", h.position, Vector3.ZERO, 0.0)
	x.wings._close()
	await w.t._frames(150)


func _drive(s: String, hole: String) -> void:
	if x.gone.has(s):
		return
	var at: Vector3 = x.snakes[s].home
	var to: Vector3 = x.holes[hole].at
	await _walk(at + (at - to).normalized() * 3.6)
	await _flare(s)
	if x.snakes[s].state == "in":
		await _knock(x.holes[x.snakes[s].hole].at)


func _ask(p: Vector3, until: Callable) -> void:
	await _walk(p)
	for i in 20:
		if until.call():
			return
		await w._press("s_interact")
		await w.t._frames(6)


func _ride(v: String, high: float) -> void:
	if not x.wings.spread:
		await _walk(x.vents[v].at)
		await _spread()
	_stick(Vector2.ZERO)
	for i in 1500:
		if h.position.y > high:
			break
		if i == 70:
			await _pic("ride_" + v)
		await w.t._frames(1)
	w.t._check(h.position.y > high, "the warm air of %s carries him to %.0f m (now %.0f)" % [v, high, h.position.y])


func _dive(nth: int) -> void:
	var c := x.crown()
	for i in 1500:
		c = x.crown()
		var v := c - h.position
		var far := Vector2(v.x, v.z).length()
		if far < 4.5:
			break
		_stick(Vector2(-clampf(wrapf(atan2(v.x, v.z) - x.wings.heading, -PI, PI) * 2.0, -1, 1), 0))
		await w.t._frames(1)
	_stick(Vector2.ZERO)
	var from := h.position.y
	await _pic("above_%d" % nth)
	await w._press("s_dodge")
	for i in 200:
		if i == 22:
			await _pic("dive_%d" % nth)
		if x._great.hits >= nth or not x.wings.folded:
			break
		c = x.crown()
		_stick(Vector2(-clampf(wrapf(atan2(c.x - h.position.x, c.z - h.position.z) - x.wings.heading, -PI, PI), -1, 1), -0.5))
		await w.t._frames(1)
	_stick(Vector2.ZERO)
	w.t._check(x._great.hits == nth, "dive %d strikes its head (from %.0f m, head at %.0f)" % [nth, from, c.y])


## A picture; with sky=ride,above only those whose names begin so (each one costs five seconds).
func _pic(name: String) -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("sky=") and not Array(a.substr(4).split(",")).any(func(q): return name.begins_with(q)):
			return
	RenderingServer.render_loop_enabled = true
	await w.t._frames(3)
	await w._shoot(name)
	RenderingServer.render_loop_enabled = not "sky=" in " ".join(OS.get_cmdline_user_args())
