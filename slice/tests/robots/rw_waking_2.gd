extends RefCounted
## The robot's way with ropes and stones in The Waking Giant with the real buttons: the wagon, then Kumbhakarna's legs. He runs everywhere himself.

const STEPS := ["s_wagon"]
var w: Variant
var walker: Variant
var t: Node
var lv: SliceLevel
var h: SliceHero
var x: Variant
var _spoke := -99.0


func meet(who: Variant) -> void:
	w = who
	t = w.t
	lv = w.lv
	h = lv.hero


func solve(who: Variant, _m: SliceTask) -> Variant:
	meet(who)
	x = lv.extras.filter(func(q): return q.id == "wagon")[0]
	for i in 8:
		if x.on:
			break
		if x.stones[0].state != "stands":
			await heave(0)
		elif x.hold < 0:
			await near(x.end_of(0) + Vector3(0.8, 0, 0), 0.7)
			await w._press("s_interact")
		else:
			await near(x.stones[0].at + Vector3(1.6, 0, 1.0), 0.7)
			await w._press("s_interact")
		await t._frames(40)
	return true


## Beside the lying stone, on the side where he is, and the button when the screen offers it.
func heave(i: int) -> void:
	var q: Dictionary = x.stones[i]
	var mid: Vector3 = q.at + x._way3(q) * x.d.size * 0.5
	var out: Vector3 = ((h.position - x._by_stone(q, h.position)) * Vector3(1, 0, 1)).normalized()
	for tries in 3:
		await near(mid + out * 1.6, 0.6, 5.0)
		await t._frames(3)
		if "Heave" in lv.tip:
			break
		out = -out
	await w._press("s_interact")
	for n in 100:
		if q.state != "rises":
			return
		await t._frames(2)


## Runs there; gives up when it takes too long or he is thrown down.
func near(p: Vector3, r: float, secs := 9.0) -> bool:
	var until: float = lv.elapsed + secs
	while lv.elapsed < until and w._flat(p, h.position) > r and not h.dead:
		var to := p
		if not lv.world.open_way(h.position, p):
			for q in lv.world.way(h.position, p):
				to = q
				if w._flat(q, h.position) > 1.0:
					break
		w._steer(to)
		await t._frames(2)
		if lv.stage == "boss" and await w.play._defends():
			continue
	w._stop()
	return w._flat(p, h.position) <= r


## One thing at a time, asked again and again by honest_tests.gd. True: he did something.
func boss(who: Variant, b: Variant) -> bool:
	meet(who)
	x = lv.extras.filter(func(q): return q.id == "ropes")[0]
	var g: SliceGiant = b
	if lv.elapsed > _spoke + 10.0:
		_spoke = lv.elapsed
		print("      giant %s stage %d bound %s kneels %.1f, rope %d wound %s turned %.1f, stones %s teams %s" % [g.state, g.stage + 1, g.bound, g._kneels, x.hold, x.wound, x.turned, x.stones.map(func(q): return q.state + q.leg), x.teams.map(func(q): return q.state)])
	if g.rider or g._kneels > 0.0:
		await w._climb(g)
		return true
	for a in ["s_attack", "s_interact"]:
		Input.action_release(a)
	if await w.play._defends():
		return true
	var wants_tower: bool = g.stage == 2 and x.towers.any(func(o): return o.down <= 0.0 and o.at.distance_to(g.position) < 24.0)
	if g.stage == 2 and not wants_tower and x.hold < 0: # he is led to a tower first
		for o in x.towers:
			if o.down <= 0.0:
				await near(o.at + (g.position - o.at).normalized() * 6.0, 2.0, 2.0)
				await t._frames(4)
				return true
	if x.hold < 0:
		var i := stone_for(g)
		var ready: int = x.stones.filter(func(q): return q.state == "stands" and q.leg == "").size()
		if i >= 0 and ready + g.bound.size() < g.stage + 1 and not wants_tower: # first all the stones he needs, then the ropes
			await heave(i)
			return true
		var team := -1
		for k in x.teams.size():
			if x.teams[k].state == "lies" and (team < 0 or w._flat(x.end_of(k), h.position) < w._flat(x.end_of(team), h.position)):
				team = k
		if team < 0:
			await t._frames(4)
			return true
		if await near(x.end_of(team) + Vector3(0.6, 0, 0), 1.2):
			await w._press("s_interact")
		return true
	if not x.wound: # round the leg that stands
		var f: Vector3 = x._foot(x._stands())
		var off: Vector3 = (h.position - f) * Vector3(1, 0, 1)
		w._steer(f + off.normalized().rotated(Vector3.UP, 0.75) * 3.6)
		await t._frames(2)
		return true
	var to := Vector3.INF
	if wants_tower:
		for o in x.towers:
			if o.down <= 0.0 and (to == Vector3.INF or o.at.distance_to(g.position) < to.distance_to(g.position)):
				to = o.at
	else:
		for q in x.stones:
			if q.state == "stands" and q.leg == "" and (to == Vector3.INF or q.at.distance_to(h.position) < to.distance_to(h.position)):
				to = q.at
	if to == Vector3.INF:
		x.drop_rope()
		return true
	await near(to + ((h.position - to) * Vector3(1, 0, 1)).normalized() * (2.6 if wants_tower else 1.8), 0.5, 3.0)
	await w._press("s_interact")
	return true


func stone_for(g: SliceGiant) -> int:
	var best := -1
	for i in x.stones.size():
		var q: Dictionary = x.stones[i]
		if q.leg == "" and q.state == "lies" and (best < 0 or q.at.distance_to(g.position) < x.stones[best].at.distance_to(g.position)):
			best = i
	return best
