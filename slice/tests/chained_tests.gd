extends "res://slice/tests/ocean_tests.gd"
## Plays The Chained Sea Beasts by its puzzles: tools/check.sh chained:rw_chained_beasts. EXTRA="leg=2" begins at one of
## the four legs (first, horn, temple, makara). With a screen and "film": pictures of the great moments in shots/ocean.

var part := {}


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	g = lv.gifts as SlicePowers
	film = "film" in OS.get_cmdline_user_args()
	if film:
		DirAccess.make_dir_recursive_absolute("res://shots/ocean")
		t.get_window().size = Vector2i(640, 360)
		t.get_viewport().disable_3d = true
	await t.main._begin()
	await t._frames(20)
	oc = SliceOcean.of(lv)
	for x in lv.extras:
		if x is SliceChained:
			part[x.d.part] = x
		elif x is SliceMakaraBound:
			part["makara"] = x
	t._check(part.size() == 5, "the beasts lie in their chains")
	var leg := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("leg="):
			leg = int(a.substr(4))
	await _pass(["dark"])
	if leg <= 1:
		await _first()
		await _secs(1.0)
		t._check(lv.missions.any(func(m): return m.id == "first" and m.done), "the step first is done")
	await _pass(["first"])
	if leg <= 2:
		await _horn()
		await _secs(1.0)
		t._check(lv.missions.any(func(m): return m.id == "horn" and m.done), "the step horn is done")
	await _pass(["horn", "breath"])
	if leg <= 3:
		await _temple()
		await _secs(1.0)
		t._check(lv.missions.any(func(m): return m.id == "mother" and m.done), "the step mother is done")
	await _pass(["calf", "mother", "bank3"])
	if leg in [1, 4]:
		await _makara()
		await _secs(1.0)
		t._check(lv.missions.any(func(m): return m.id == "makara" and m.done), "the step makara is done")
	t._done()


func _pass(ids: Array) -> void:
	for id in ids:
		for m in lv.missions:
			if m.id == id:
				m.done = true
	await t._frames(3)


## Strikes until it is true, as a person does: again and again.
func _strike(at: Vector3, until: Callable, most := 14) -> void:
	for i in most:
		if until.call():
			return
		h.facing = atan2(at.x - h.position.x, at.z - h.position.z)
		for x in lv.extras:
			x.struck(h, {"dmg": 24.0})
		await _secs(0.5)


func _first() -> void:
	var one: SliceChained = part.first
	await _at(-15, 70)
	await cast(Vector3(0, 0, 73.5), "road")
	t._check(oc.ours.get("id", "") == "one", "the sea opens along the chain")
	await _secs(1.8)
	await _go(-3.5, 72.2)
	await snap("eye", 1.2)
	t._check(oc._in_road(h.position), "he walks on the sea floor")
	await _go(1.2, 71.6)
	await snap("ring", 0.6)
	await _strike(one._ring_at(one.rings[0]), func(): return one.rings[0].broken)
	t._check(one.rings[0].broken and not one.rings[1].broken, "the ring at its neck is open, the other is not")
	await _go(15.5, 76.3)
	await _go(20, 78)
	t._check(h.position.y > SliceCountry.WATER, "he comes out on the second sandbank")
	oc.close(oc.road.dir)
	await _secs(5.5)
	t._check(not one.beast.free, "it is still held")
	await _at(17.3, 81.7)
	await cast(Vector3(0, 0, 84.0), "road")
	await _secs(1.8)
	await _go(-0.6, 84.6)
	await snap("tail", 0.4)
	print("  tail ring %s him %s" % [one._ring_at(one.rings[1]), h.position])
	await _strike(one._ring_at(one.rings[1]), func(): return one.rings[1].broken)
	t._check(one.rings[1].broken, "the ring at its tail is open")
	await cast(h.position + Vector3(8, 0, -1.3), "shut")
	for i in 9:
		await _secs(1.0)
		if i in [4, 5, 6, 7, 8]:
			await snap("free")
	t._check(one.on and one.beast.free, "the sea closes, and it swims out")
	t._check(h.position.y > SliceCountry.WATER - 0.7, "the sea has set him down on the bank (%.1f)" % h.position.y)


func _horn() -> void:
	var q: SliceChained = part.horn
	await _at(24.6, 85.5)
	await cast(Vector3(23, 0, 105), "road")
	await _secs(1.5)
	await _go(23.6, 95)
	await snap("keepers", 0.3)
	t._check(q.foes.size() == 5 and oc.barred != "", "five keepers, and the horn holds the sea open")
	await _secs(1.0)
	g.wait.clear()
	g.aim.fixed = h.position + Vector3(0, 0, 8)
	t._check(not g.use(h), "it does not close while the horn sounds")
	q.bearer.die(Vector3.ZERO)
	await _secs(0.3)
	await cast(h.position + Vector3(0.3, 0, -8), "shut")
	await _secs(6.0)
	t._check(q.on and q.foes.all(func(x): return not is_instance_valid(x) or x.dead), "the sea takes the rest of them")


func _temple() -> void:
	var c: SliceChained = part.calf
	var m: SliceChained = part.mother
	await _at(11, 126.6)
	t._check(oc.step() == 3, "the power has grown twice (%d)" % oc.step())
	await cast(Vector3(-6, 0, 127.2), "road")
	await _secs(1.8)
	await _go(-13, 126.6)
	await _secs(1.4)
	t._check(h.position.x > -13.5, "she drives him away before her calf is back (%.1f)" % h.position.x)
	await _go(1.8, 126.4)
	await snap("calf", 0.6)
	await cast(c._lift_at(), "lift")
	await _secs(2.0)
	await snap("slab")
	t._check(c.tilt > 0.45, "the water lifts the slab (%.2f)" % c.tilt)
	g.aim.fixed = h.position + Vector3(-9, 0, 0.3)
	oc.pick = "shut"
	oc.close(oc.road.dir)
	await _secs(6.5)
	for i in 60:
		if oc._ride.is_empty():
			break
		await _secs(0.1)
	t._check(c.on, "the closing sea carries the calf to its mother")
	await _at(9.5, 126.6)
	await cast(Vector3(-6, 0, 127.2), "road")
	await _secs(1.8)
	for r in m.rings:
		if oc.road.is_empty():
			await _at(9.5, 126.6)
			await cast(Vector3(-6, 0, 127.2), "road")
			await _secs(1.8)
		if h.position.x > -7.0: # he leaps over the fallen slab
			h.mover.place(lv.ground([-9, 126.3]))
		await _go(r.anchor.x + 1.0, r.anchor.z + 1.7)
		await snap("mother", 0.3)
		await cast(m.beast.to_global(Vector3(0, 0, 2.2)), "lift")
		await _secs(2.2)
		await snap("lifted")
		print("  mother ring %s him %s dry %s" % [m._ring_at(r), h.position, oc._in_road(h.position)])
		await _strike(m._ring_at(r), func(): return r.broken, 8)
		t._check(r.broken, "a chain of the mother breaks while the water bears her (%.1f up)" % m._up)
		await _secs(9.5)
	if not oc.road.is_empty():
		oc.close(-oc.road.dir)
	for i in 10:
		await _secs(0.9)
		if i > 5:
			await snap("both")
	t._check(m.on, "mother and calf swim away together")


func _makara() -> void:
	var k: SliceMakaraBound = part.makara
	await _at(-36, 121)
	await _secs(1.5)
	await snap("makara")
	t._check(k.state != "sleep", "the Makara rises")
	await _secs(3.6)
	await snap("aims")
	await _secs(1.2)
	await snap("bites")
	await _at(-38.6, 118.2)
	await cast(Vector3(-31.5, 0, 106.5), "wave")
	for i in 40:
		if k.state == "held":
			break
		await _secs(0.1)
	t._check(k.state == "held", "he bites the wreck (%s)" % k.state)
	await _secs(1.2)
	await _at(-34.6, 118.0)
	await snap("held")
	print("  ring %s him %s shore depth %.1f" % [k.body._pts[SliceBeast.CHAINS[0]], h.position, lv.height_at(-34.6, 117.0)])
	await _strike(k.body._pts[SliceBeast.CHAINS[0]], func(): return k.chain > 0)
	t._check(k.chain == 1, "the first chain is open")
	await _secs(3.0)
	await _at(-35.2, 118.4)
	await cast(Vector3(-32, 0, 103), "road")
	await _secs(1.8)
	var stone := Vector3(k.d.anchor[0], 0, k.d.anchor[1])
	for i in 6:
		if k.chain == 2:
			break
		await _go(stone.x - 1.2, stone.z + 1.4)
		for n in 60:
			if k.state == "aim":
				break
			await _secs(0.1)
		await _secs(0.5)
		await snap("lunge")
		await _go(stone.x + 0.4, stone.z + 6.0)
		await _secs(0.8)
	t._check(k.chain == 2, "he bites through his own chain")
	oc.close(-oc.road.dir)
	await _secs(6.5)
	await _at(-33.6, 116.9)
	await cast(k._under(), "lift")
	await _secs(1.6)
	t._check(k.state == "lifted", "the water bears his neck (%s)" % k.state)
	await snap("neck")
	oc.pick = "wave"
	g.aim.on = true
	oc.send(h.position, (k._neck() - h.position).normalized() * Vector3(1, 0, 1))
	for i in 7:
		await _secs(1.2)
		await snap("hand")
	await _secs(6.0)
	t._check(k.on and k.chain == 3, "the whole sea opens the last ring")
	await _at(-30, 119)
	await snap("carries", 2.0)
	await _at(-26, 74)
	await _secs(1.0)
	for z in range(76, 118, 2): # the bridge closes before his feet, over the Makara's back
		await _go(-26, z)
		if z == 90:
			await snap("back")
	await _secs(1.0)
	t._check(lv.missions.any(func(m): return m.id == "cross" and m.done), "he walks across the closed bridge (%.1f)" % h.position.y)
