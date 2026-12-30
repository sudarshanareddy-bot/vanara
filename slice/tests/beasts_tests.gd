extends "res://slice/tests/doors_tests.gd"
## Plays The Chained Sea Beasts (puzzle pieces "bay" and "beast", slice/bay.gd) as a person would: empties the bay,
## runs out, strikes the rings, climbs a rock, calls the wave.
##   tools/check.sh beasts:c4_57_sea_beasts      (EXTRA="leg=3" plays only one of the four bays; "look" with a screen: pictures of each bay)

const LEVEL := "c4_57_sea_beasts"
var tide: SliceBay


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	g = lv.gifts as SlicePowers
	await t.main._begin()
	await t._frames(20)
	tide = lv.pieces.tide
	t._check(g != null and g.now() == "ocean", "Saagara's is his power")
	var bad := SlicePlanCheck.of(lv).filter(func(q): return q.bad)
	t._check(bad.is_empty(), "the builder finds nothing wrong: %s" % str(bad.map(func(q): return [q.says, q.at])))
	if "look" in OS.get_cmdline_user_args():
		await _look()
		return t._done()
	for m in lv.missions: # the talk
		if m.id == "word":
			m._finish()
	await _secs(0.5)
	for p in lv.pieces.all("beast"):
		var y := lv.height_at(p.at.x, p.at.z)
		t._check(y < -3.0 and y > -5.4, "%s lies under the high water, over the low: %.1f" % [p.id, y])
		for r in p.rings:
			var q: Vector3 = r.hub.global_position
			t._check(q.y > -5.6 and q.y < -2.8, "  its ring stands at %.1f" % q.y)
	for b in lv.plan.d.stacks:
		t._check(lv.height_at(b[0], b[1]) > -2.4, "the rock at %.0f, %.0f stands high: %.1f" % [b[0], b[1], lv.height_at(b[0], b[1])])
	var only := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("leg="):
			only = int(a.substr(4))
	const BEFORE := [[], ["look", "first"], ["wave"], ["bay"]]
	for i in 4:
		if only in [0, i + 1]:
			await call("_leg%d" % (i + 1))
		elif i + 1 < only:
			for m in lv.missions:
				if m.id in BEFORE[i + 1]:
					m._finish()
			await _secs(0.3)
	t._done()


func _leg1() -> void:
	# 1
	await _at(-6, 46)
	await _call()
	t._check(SliceCountry.WATER < -5.4 and lv.is_done("look"), "the sea leaves the bay: %.1f" % SliceCountry.WATER)
	var b1: Dictionary = lv.pieces.of("b1")
	await _walk(-26, 45)
	var secs := await _break(b1)
	t._check(b1.broken == 2 and not b1.on, "both rings are broken (%.0f s of the tide left)" % secs)
	await _at(-29, 52)
	h.hp = 100.0
	var had := h.hp
	_raw = true
	await _call()
	await _secs(6.0)
	_raw = false
	t._check(b1.on and lv.is_done("first"), "the wave carries the beast off")
	t._check(h.hp >= had, "and does not touch him on the rock")
	t._check(absf(SliceCountry.WATER + 1.9) < 0.1 and tide.out.is_empty(), "the sea stands as before: %.1f" % SliceCountry.WATER)
	await _secs(4.0)


func _leg2() -> void:
	# 2
	await _at(-1, 82)
	await _secs(1.0)
	var foes := lv.demons.filter(func(d): return not d.dead)
	t._check(foes.size() == 6, "six rakshasas on the beach: %d" % foes.size())
	await _at(-6, 95)
	await _call()
	await _walk(-25, 95)
	h.hp = 100.0
	await _secs(5.0)
	var wet := foes.filter(func(d): return is_instance_valid(d) and not d.dead and d.position.x < -13.0).size()
	t._check(wet >= 3, "they follow onto the sea floor: %d" % wet)
	await _at(-25, 86)
	await _call()
	await _secs(5.0)
	var still := foes.filter(func(d): return is_instance_valid(d) and not d.dead).size()
	t._check(still <= 6 - wet, "and the wave takes them: %d are left" % still)
	for d in foes:
		if is_instance_valid(d) and not d.dead:
			d.die(Vector3.ZERO)
	await _secs(2.0)
	t._check(lv.is_done("wave"), "the beach is won")


func _leg3() -> void:
	# 3: both in one tide or in two; here caught by the wave between them
	await _secs(2.0)
	await _at(-8, 140)
	await _call()
	await _break(lv.pieces.of("b2"))
	h.hp = 100.0
	await _walk(-40, 146)
	h.hp = 100.0
	var had := h.hp
	_raw = true
	await _call()
	await _secs(6.0)
	_raw = false
	t._check(h.hp < had, "whoever stands on the sea floor is thrown over by the wave: %.0f" % h.hp)
	t._check(lv.pieces.is_on("b2") and not lv.pieces.is_on("b3") and not lv.is_done("bay"), "one is free, the other waits")
	await _secs(3.0)
	await _at(-8, 153) # past the rock in the middle
	await _call()
	var secs := await _break(lv.pieces.of("b3"))
	await _at(-35, 145)
	await _call()
	await _secs(6.0)
	t._check(lv.is_done("bay"), "then the other (%.0f s left, %d rings broken)" % [secs, lv.pieces.of("b3").broken])


func _leg4() -> void:
	# 4
	await _secs(2.0)
	await _at(0, 178)
	await _secs(1.5)
	for d in lv.demons.duplicate():
		if is_instance_valid(d) and not d.dead:
			d.die(Vector3.ZERO)
	await _secs(2.0)
	t._check(lv.is_done("keepers"), "the last guard is beaten: %s" % str(lv.demons.filter(func(d): return is_instance_valid(d) and not d.dead).map(func(d): return d.position)))
	var b4: Dictionary = lv.pieces.of("b4")
	var tides := 0
	while not b4.on and tides < 5:
		tides += 1
		await _at(-14, 195)
		await _call()
		await _break(b4)
		if not tide.coming and not tide.out.is_empty():
			await _at(-28, 184)
			await _call()
		await _secs(9.0)
	t._check(b4.on and tides in [2, 3], "the largest is free after %d tides, %d rings broken" % [tides, b4.broken])
	t._check(lv.is_done("great"), "and the step is done")


var _raw := false ## his wounds are left as they are


func _secs(s: float) -> void:
	if not _raw:
		await super._secs(s)
	else:
		await t._frames(int(s * 60.0))


func _call() -> void:
	h.hp = maxf(h.hp, 60.0)
	t._check(g.use(h), "the sea listens")
	await _secs(SliceBay.GOES + 0.2 if not tide.coming else 0.1)


## Runs to each ring round the body and strikes it, as long as the sea is away. Seconds that were left.
func _break(p: Dictionary) -> float:
	for r in p.rings:
		if r.off:
			continue
		var spot: Vector3 = r.hub.global_position
		var side := (spot - p.at as Vector3) * Vector3(1, 0, 1)
		var by := spot + side.normalized() * 1.5
		await _round(p, by)
		var tries := 0
		while not r.off and tries < 12 and not tide.coming:
			tries += 1
			h.facing = atan2(spot.x - h.position.x, spot.z - h.position.z)
			await _secs(0.45) # one light blow
			tide.struck(h, SliceMoves.M.values()[0])
		if not r.off:
			print("  not broken: ring at %s, he stands at %s, wanted %s, %d hits" % [spot, h.position, by, r.hits])
		if tide.coming:
			return 0.0
	return tide.left()


## Round the beast, never through it: by way of its nose or its tail.
func _round(p: Dictionary, to: Vector3) -> void:
	var a: Vector3 = (h.position - p.at as Vector3).rotated(Vector3.UP, -p.yaw)
	var b: Vector3 = (to - p.at as Vector3).rotated(Vector3.UP, -p.yaw)
	var s: float = p.d.size
	if absf(a.x) < 2.9 * s and absf(a.z) > 3.4 * s: # before its nose: first to the side he wants
		var q: Vector3 = p.at + Vector3(b.x, 0, signf(a.z) * maxf(absf(a.z), 5.2 * s)).rotated(Vector3.UP, p.yaw)
		await _walk(q.x, q.z)
	elif a.x * b.x < 0.0 and absf(a.z) < 5.0 * s:
		var end := 5.2 * s if a.z + b.z > 0.0 else -5.2 * s
		for x in [a.x, b.x]:
			var q: Vector3 = p.at + Vector3(x, 0, end).rotated(Vector3.UP, p.yaw)
			await _walk(q.x, q.z)
	await _walk(to.x, to.z)


func _look() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots/look")
	t.get_window().size = Vector2i(960, 540)
	for m in lv.missions:
		if m.id == "word":
			m._finish()
	for q in [["1", -6, 46, -24, 44], ["2", -6, 95, -20, 95], ["3", -8, 145, -30, 143], ["4", -14, 195, -20, 195]]:
		await _at(q[1], q[2])
		await t.get_tree().create_timer(2.5).timeout
		_shot(q[0] + "_a_full")
		g.use(h)
		await t.get_tree().create_timer(3.2).timeout
		await _at(q[3], q[4])
		await t.get_tree().create_timer(1.0).timeout
		_shot(q[0] + "_b_empty")
		for p in lv.pieces.all("beast"):
			if SliceBay.inside(tide.out, p.at):
				for r in p.rings:
					if not r.off:
						tide._snap(p, r)
		g.use(h)
		await t.get_tree().create_timer(1.3).timeout
		_shot(q[0] + "_c_wave")
		await t.get_tree().create_timer(4.6).timeout
		_shot(q[0] + "_d_free")
		await t.get_tree().create_timer(5.0).timeout
	t._check(true, "pictures taken")


func _shot(name_: String) -> void:
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/look/beasts_%s.jpg" % name_, 0.9)
