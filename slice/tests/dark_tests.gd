extends RefCounted
## Vikarala's own moves: part=dark level=rw_stranger. Each answer to his question, one after another.

var t
var lv: SliceLevel
var v: SliceVikarala


func _secs(s: float) -> void:
	await t._frames(roundi(s * 60.0))


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	await t.main._begin()
	await t._frames(20)
	for e in lv.demons:
		e.set_physics_process(false)
	var h := lv.hero
	var mid := lv.plan.boss_at
	h.max_hp = 9999.0
	h.hp = 9999.0
	lv.plan.boss.erase("when")
	lv.plan.boss.when = []
	lv.stand_at(lv.ground([mid.x, mid.z - 6.0]))
	await _secs(0.4)
	for m in lv.missions:
		if m.id == "nose": # the scene at the beginning is not watched
			m.reset()
			m._finish()
	await _secs(0.5)
	lv._start_boss()
	v = lv.boss as SliceVikarala
	t._check(v != null and v.lamps.size() == 3, "he comes, and three lamps stand in the yard")
	await _secs(12.0)
	h.input_enabled = true
	t._check(v.state in ["chase", "windup", "strike", "recover", "blind", "paw", "rush", "exposed"], "he fights (%s)" % v.state)
	v.light = 0.0
	v._sky_in = 99.0
	await _secs(1.2)
	t._check(v.in_dark() or v._all_lamps().any(func(n): return n.shows(v.position)), "without light he is not seen (%.2f)" % v.dark)
	v._flash_sky()
	await _secs(0.4)
	t._check(not v.in_dark(), "lightning shows him")
	# a lamp
	var lamp := v.lamps[0]
	lv.gifts.used.emit("indra", lamp.global_position, Vector3.ZERO, 2.2)
	t._check(lamp.lit > 10.0, "a struck lamp burns")
	await _secs(13.0)
	t._check(lamp.lit <= 0.0, "and goes out again")
	# the wall
	var least: float = v.max_hp * v.plan.stages[1].from
	v._set_state("chase")
	v.dark = 0.0
	v.broken = 9.0
	v.take_hit(v.hp - least + 1.0, h.position)
	await _secs(0.2)
	t._check(v.stage == 1, "second part")
	var up := false
	for i in 900:
		await t._frames(1)
		h.hp = 9999.0
		if v.state == "onwall":
			up = true
			break
	t._check(up and v.lift > 3.0, "he climbs the wall, %.1f m up" % v.lift)
	await _secs(1.6)
	t._check(v._things.size() > 0 or v._thrown > 0, "he throws stones")
	lv.gifts.used.emit("indra", v.lamps[1].global_position, Vector3.ZERO, 2.2)
	await _secs(0.3)
	t._check(v.state == "exposed" and v.lift < 0.1, "the lamp's light brings him down (%s)" % v.state)
	t._check((lv.gifts as SlicePowers).in_water(v.position), "into the pool")
	await _secs(6.0)
	v.begin("wall")
	var sent := false
	for i in 1200:
		await t._frames(1)
		h.hp = 9999.0
		if v.state == "onwall" and not v._things.is_empty() and v._things[0].t > v._things[0].secs - 0.12 and h.parry.t < 0.0:
			lv.stand_at(v._things[0].to)
			h.parry.press()
		if not v._sent.is_empty():
			sent = true
			break
		if v.state in ["leaps", "recover"]:
			break
	await _secs(0.9)
	t._check(sent and v.state == "exposed", "a parried stone knocks him off the wall (%s)" % v.state)
	await _secs(6.0)
	v.begin("wall")
	for i in 1200:
		await t._frames(1)
		h.hp = 9999.0
		if v.state == "recover":
			break
	t._check(v.lift < 0.1 and v.state in ["recover", "chase"], "unanswered he leaps down by himself (%s)" % v.state)
	# the last part
	v._set_state("chase")
	v.dark = 0.0
	v.broken = 9.0
	v.take_hit(v.hp - v.max_hp * v.plan.stages[2].from + 1.0, h.position)
	for i in 900:
		await t._frames(1)
		h.hp = 9999.0
		if v._felled >= v._all_lamps().size() and v.state != "fells":
			break
	t._check(v._all_lamps().all(func(n): return n.fallen), "all lights are torn down")
	await _secs(3.0)
	var g := lv.gifts as SlicePowers
	g.bolt_held.left = 20.0
	lv.stand_at(lv.world.in_ring(v.position + Vector3(0, 0, -3.0), 1.0))
	await _secs(0.5)
	t._check(not v.in_dark(), "the bolt in the mace shows him")
	v._set_state("chase")
	g.bolt_held.left = 20.0
	g.bolt_held.strikes(v)
	await _secs(0.2)
	t._check(v.state == "exposed", "and its blow opens him (%s)" % v.state)
	await _secs(6.0)
	v.begin("drag")
	await _secs(4.0)
	t._check(v.tally.has("drag"), "he drags towards the pool")
	v._set_state("chase")
	v.dark = 0.0
	v.broken = 9.0
	v.take_hit(v.hp - 0.1, h.position)
	v.take_hit(50.0, h.position)
	await _secs(1.0)
	t._check(v.state in ["stunned", "held", "dead"], "he can be beaten (%s)" % v.state)
