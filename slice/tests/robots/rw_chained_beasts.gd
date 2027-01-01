extends RefCounted
## The robot's way through The Chained Sea Beasts with the real buttons: he walks on his own feet over the sea floor, points and presses.
## What he does where is taken from chained_tests.gd, which sets him down.

const STEPS := ["first", "horn", "calf", "mother", "bank3", "makara", "cross", "bears"]
var walker: Variant
var w: Variant
var t: Node
var lv: SliceLevel
var h: SliceHero
var oc: SliceOcean
var part := {}


func solve(who: Variant, m: SliceTask) -> Variant:
	w = who
	t = w.t
	lv = w.lv
	h = lv.hero
	oc = SliceOcean.of(lv)
	for x in lv.extras:
		if x is SliceChained:
			part[x.d.part] = x
		elif x is SliceMakaraBound:
			part["makara"] = x
	match m.id:
		"first": await first()
		"horn": await horn(m)
		"calf": await calf()
		"mother": await mother()
		"bank3": await bank3(m)
		"makara": await makara()
		"cross", "bears":
			await go(-31.0, 121.0, 1.0)
			for z in range(118, 74, -4):
				await go(-26, z)
	for i in 100:
		if m.done:
			break
		await secs(0.1)
	return true


func secs(s: float) -> void:
	await t._frames(maxi(int(s * 60.0), 1))


func go(x: float, z: float, near := 0.6, most := 14.0) -> bool:
	var p := Vector3(x, 0, z)
	var still := 0
	var was := h.position
	for i in int(most * 30.0):
		if w._flat(p, h.position) < near:
			break
		if not oc._ride.is_empty() or lv.in_scene():
			w._stop()
		else:
			w._steer(p)
		await t._frames(2)
		still = still + 1 if h.position.distance_to(was) < 0.03 else 0
		was = h.position
		if still > 20: # something low is in his way
			still = 0
			await w._press("s_jump")
	w._stop()
	var there: bool = w._flat(p, h.position) < near + 0.4
	if not there:
		print("    not there: he wants to %.1f, %.1f and is at %s (%s)" % [x, z, h.position.snappedf(0.1), h.mover.state])
	return there


## Points there and presses, when the power is ready again. The level must understand it as `want`.
func cast(p: Vector3, want: String) -> bool:
	for tries in 5:
		while lv.gifts.wait.get("ocean", 0.0) > 0.0:
			await t._frames(2)
		if want == "road" and not oc.road.is_empty():
			return true
		lv.gifts.aim.fixed = p
		h.facing = atan2(p.x - h.position.x, p.z - h.position.z)
		await w._press("s_gift", 2)
		await t._frames(4)
		if lv.gifts.aim.on:
			await w._press("s_attack", 2)
			await t._frames(4)
		lv.gifts.aim.fixed = Vector3.INF
		if lv.gifts.wait.get("ocean", 0.0) > 0.0:
			if oc.mode != want:
				print("    he wanted %s, the water did %s" % [want, oc.mode])
			return oc.mode == want
		print("    no %s from %s to %s: %s" % [want, h.position.snappedf(0.1), p.snappedf(0.1), lv.gifts.why])
		await secs(0.5)
	return false


func close_road() -> void:
	if not oc.road.is_empty():
		var out: Vector3 = h.position + oc.road.dir * 6.0
		await cast(out, "shut")
		await secs(6.0)
		await carried()


func carried() -> void:
	for i in 100:
		if oc._ride.is_empty():
			return
		await secs(0.1)


func strike(at: Callable, until: Callable, most := 16) -> void:
	for i in most:
		if until.call():
			return
		var p: Vector3 = at.call()
		h.facing = atan2(p.x - h.position.x, p.z - h.position.z)
		await w._press("s_attack", 2)
		await secs(0.45)


## Opens this road at the end that lies nearer to him and goes in.
func open(id: String) -> bool:
	await close_road()
	var e: Dictionary = oc.way_end(id)
	await go(e.at.x - e.dir.x * 1.5, e.at.z - e.dir.z * 1.5, 0.8)
	var ok := await cast(h.position + e.dir * 9.0, "road")
	await secs(1.8)
	return ok


func first() -> void:
	var one: SliceChained = part.first
	for turn in 4:
		if one.rings[0].broken:
			break
		await open("one")
		await go(-3.5, 72.2)
		await go(1.2, 71.6)
		await strike(func(): return one._ring_at(one.rings[0]), func(): return one.rings[0].broken)
	t._check(one.rings[0].broken, "the ring at its neck is open")
	if h.position.x < 14.0:
		if oc.road.is_empty():
			await open("one")
			await go(-3.5, 72.2)
		await go(15.5, 76.3)
		await go(22.5, 78.5)
	await close_road()
	for turn in 4:
		if one.rings[1].broken:
			break
		await open("two")
		await go(-0.6, 84.6)
		await strike(func(): return one._ring_at(one.rings[1]), func(): return one.rings[1].broken)
	t._check(one.rings[1].broken, "the ring at its tail is open")
	await cast(h.position + Vector3(8, 0, -1.3), "shut")
	await secs(9.0)
	print("    the sea has set him down at %s" % h.position.snappedf(0.1))


func horn(m: SliceTask) -> void:
	var q: SliceChained = part.horn
	if h.position.x < 14.0: # on the near bank: through the first road again
		await open("one")
		for p in [[-3.5, 72.2], [1.2, 71.6], [15.5, 76.3], [22.5, 78.5]]:
			await go(p[0], p[1])
	await close_road()
	await w._slay_all(m.foes())
	for turn in 4:
		if q.on:
			break
		await open("keepers")
		await go(23.6, 95)
		var until: float = lv.elapsed + 60.0
		while is_instance_valid(q.bearer) and not q.bearer.dead and not h.dead and q._came and lv.elapsed < until:
			if await w.play._defends():
				continue
			w._steer(q.bearer.position)
			await t._frames(2)
			if w._flat(q.bearer.position, h.position) < q.bearer.radius + 2.0:
				w._stop()
				await w._press("s_attack", 2)
				await t._frames(8)
		w._stop()
		if is_instance_valid(q.bearer) and not q.bearer.dead:
			print("    the horn-bearer stands at %s %s hp %d, he is at %s" % [q.bearer.position.snappedf(0.1), q.bearer.state, q.bearer.hp, h.position.snappedf(0.1)])
		if oc.barred == "" and not oc.road.is_empty():
			await cast(h.position + Vector3(0.3, 0, -8), "shut")
			await secs(6.0)
			await carried()
		else:
			await w._slay_all(q.foes)
	print("    the keepers are gone: %s, he is at %s" % [q.on, h.position.snappedf(0.1)])
	if h.position.z < 106.0:
		await open("keepers")
		await go(22.2, 112)
	await go(20.6, 122.5)


func temple() -> void: # to the edge beside the temple
	if h.position.x < -20.0:
		return
	await close_road()
	await go(12.0, 126.6, 1.0)


func calf() -> void:
	var c: SliceChained = part.calf
	for turn in 5:
		if c.on:
			return
		await temple()
		await open("temple")
		if not c.loose_:
			await go(1.8, 126.4)
			await cast(c._lift_at(), "lift")
			await secs(2.0)
			print("    the slab is %.2f up" % c.tilt)
			if c.tilt < 0.45:
				continue
		lv.gifts.aim.fixed = Vector3.INF
		await cast(h.position + Vector3(-9, 0, 0.3), "shut")
		await secs(6.5)
		await carried()
		for i in 60:
			if c.on or c._goal == Vector3.INF:
				break
			await secs(0.2)
		print("    the calf is with her: %s" % c.on)


func mother() -> void:
	var q: SliceChained = part.mother
	for turn in 6:
		if q.rings.all(func(r): return r.broken):
			break
		if oc.road.is_empty():
			await open("temple")
		for r in q.rings:
			if r.broken or oc.road.is_empty():
				continue
			await go(r.anchor.x + 1.0, r.anchor.z + 1.7, 0.8, 20.0)
			await cast(q.beast.to_global(Vector3(0, 0, 2.2)), "lift")
			await secs(2.2)
			await strike(func(): return q._ring_at(r), func(): return r.broken, 12)
			print("    a chain of the mother: %s, up %.1f, he is at %s" % [r.broken, q._up, h.position.snappedf(0.1)])
			await secs(2.0)
	await go(-26, 127.4)
	if not oc.road.is_empty():
		await cast(h.position - oc.road.dir * 8.0, "shut")
	await secs(8.0)
	await carried()
	print("    mother and calf are free: %s, he is at %s" % [q.on, h.position.snappedf(0.1)])


## The same road leads on to the third sandbank.
func bank3(m: SliceTask) -> void:
	for turn in 4:
		if m.done:
			return
		if h.position.x > -20.0 or h.position.y < SliceCountry.WATER - 1.5:
			if oc.road.is_empty() or not oc._in_road(h.position):
				await close_road()
				await go(12.0, 126.6, 1.0)
				await open("temple")
			for x in [2, -6, -12, -20, -28]:
				if h.position.x > x:
					await go(x, 126.6)
		await go(-36.5, 125.5, 1.0)


func makara() -> void:
	var k: SliceMakaraBound = part.makara
	await close_road()
	for turn in 6:
		if k.chain > 0:
			break
		await go(-38.6, 118.2)
		for i in 60:
			if k.state == "aim":
				break
			await secs(0.1)
		await cast(Vector3(-31.5, 0, 106.5), "wave")
		for i in 40:
			if k.state == "held":
				break
			await secs(0.1)
		if k.state != "held":
			print("    the wave found him %s" % k.state)
			continue
		await go(-34.6, 118.0)
		await strike(func(): return k.body._pts[SliceBeast.CHAINS[0]], func(): return k.chain > 0)
	t._check(k.chain >= 1, "the first chain is open")
	await secs(3.0)
	var stone := Vector3(k.d.anchor[0], 0, k.d.anchor[1])
	for turn in 8:
		if k.chain > 1:
			break
		if oc.road.is_empty() or not oc._in_road(h.position):
			await close_road()
			await go(-35.2, 118.4)
			await cast(Vector3(-32, 0, 103), "road")
			await secs(1.8)
		await go(stone.x - 1.2, stone.z + 1.4)
		for n in 60:
			if k.state == "aim":
				break
			await secs(0.1)
		await secs(0.5)
		await go(stone.x + 0.4, stone.z + 6.0, 0.6, 3.0)
		await secs(0.8)
	t._check(k.chain == 2, "he bites through his own chain")
	await close_road()
	for turn in 6:
		if k.on:
			break
		await go(-33.6, 116.9)
		await cast(k._under(), "lift")
		await secs(1.6)
		if k.state == "lifted":
			await cast(k._neck(), "wave")
			await secs(12.0)
	print("    the Makara is free: %s, chain %d, %s" % [k.on, k.chain, k.state])
	await secs(4.0)
