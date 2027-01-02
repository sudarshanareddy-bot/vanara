extends "res://slice/tests/fight_tests.gd"
## Checks for the special rakshasas and the growth through the game (slice/ranks.gd): part=ranks.

func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	h = lv.hero
	lv.using_pad = true
	await t.main._begin()
	await _wait(0.1)
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()
	SliceDemon.doubles = 0.0
	lv.plan.d.mix = false
	SliceDifficulty.level = 1
	await _growth()
	await _shield()
	SliceRanks.two_kinds = false
	await _captain()
	await _stalker()
	await _ward()
	SliceRanks.two_kinds = true
	await _many()


## The two kinds: the many give no warning, hit weakly and fall quickly; the dangerous ones announce their blows.
func _many() -> void:
	for tier in [0.0, 1.0]:
		for k in ["grunt", "scout", "archer", "stalker", "ghoul"]:
			await _stand()
			lv.set_meta("tier", tier)
			var d := lv._spawn(k, Vector3(0, 0, 4.7), "test", false)
			d.visible = true
			var blows := 0
			d.state = "chase"
			while not d.dead and blows < 9:
				blows += 1
				d.take_hit([17.0, 19.0, 18.0, 34.0][mini(blows - 1, 3)], h.position, 1.0)
			t._check(not d.grave and blows <= 4, "%s, chapter tier %.0f: falls to %d light blows" % [k, tier, blows])
	for k in ["grunt", "captain", "bruiser"]:
		await _stand()
		var d := lv._spawn(k, Vector3(0, 0, 4.7), "test", false)
		d.visible = true
		d.state = "chase"
		d.cd = 0.0
		var warned := false
		var lost := 0.0
		for i in 60 * 6:
			h.hp = h.max_hp
			await t.get_tree().process_frame
			warned = warned or d._glinted or is_instance_valid(d.telegraph)
			lost = maxf(lost, h.max_hp - h.hp)
			if lost > 0.0 and (warned or k == "grunt"):
				break
		t._check(warned == (k != "grunt") and lost > 0.0 and (k != "grunt" or lost < 14.0), "%s: %s, and a blow costs %.0f" % [k, "warns" if warned else "does not warn", lost])
	await _stand()
	lv.set_meta("tier", 0.5)
	var some := [["warrior", Vector3(0, 0, 20)], ["captain", Vector3(4, 0, 20)], ["archer", Vector3(-4, 0, 22)]]
	var more := SliceRanks.fellows(lv, some)
	t._check(more.size() >= 2 and str(more) == str(SliceRanks.fellows(lv, some)), "a band of three is filled up, always with the same ones (%s)" % [more])


func _stand(at := Vector3(0, 0, 3), weapon := "gada") -> void:
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()
	await super(at, weapon)


func _one(k: String, p: Vector3, state := "chase") -> SliceDemon:
	var d := lv._spawn(k, p, "test", false)
	d.visible = true
	d.state = state
	d.cd = 0.0
	d.max_hp = 600.0
	d.hp = 600.0
	return d


func _growth() -> void:
	await _stand()
	lv.set_meta("tier", 0.0)
	var a := _one("grunt", Vector3(0, 0, 30))
	var weak: float = a.dmg
	var early := lv.at_once("test")
	lv.set_meta("tier", 1.0)
	var b := _one("grunt", Vector3(3, 0, 30))
	t._check(b.dmg > weak * 1.2 and lv.at_once("test") >= early, "late in the game they hit harder (%.0f, %.0f) and no fewer strike at once (%d, %d)" % [weak, b.dmg, early, lv.at_once("test")])
	SliceDifficulty.level = 0
	var easy := lv.at_once("test")
	SliceDifficulty.level = 2
	t._check(easy < lv.at_once("test"), "Easy sends fewer at once than Hard (%d, %d)" % [easy, lv.at_once("test")])
	SliceDifficulty.level = 1
	# six of them around him: more than two strike, and never two in the same moment
	await _stand()
	for i in 6:
		_one("grunt", Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 6.0) * 6.0)
	var most := 0
	var began: Array[float] = []
	var was := {}
	for i in 60 * 10:
		h.hp = h.max_hp
		await t.get_tree().process_frame
		most = maxi(most, lv.attackers())
		for d in lv.demons:
			if d.state == "windup" and was.get(d, "") == "chase":
				began.append(i / 60.0)
			was[d] = d.state
	var close := 9.0
	for i in range(1, began.size()):
		close = minf(close, began[i] - began[i - 1])
	t._check(most >= 3, "of six, more than two strike at the same time (%d)" % most)
	t._check(began.size() > 8 and close > 0.25, "but never in the same moment (%d blows, closest %.2f s)" % [began.size(), close])


func _hit(d: SliceDemon, from: Vector3, power := 1.0, effect := "") -> float:
	var was := d.hp
	d.take_hit(20.0, from, power, effect)
	return was - d.hp


func _shield() -> void:
	await _stand()
	var d := _one("shield", Vector3(0, 0, 4))
	await _wait(0.1)
	var front := d.position + d.forward() * 2.0
	var behind := d.position - d.forward() * 2.0
	t._check(d.arms.has("L"), "he carries a shield")
	t._check(_hit(d, front) == 0.0, "a light blow from the front glances off")
	t._check(_hit(d, behind) > 0.0, "from behind he can be hurt")
	await _stand()
	d = _one("shield", Vector3(0, 0, 4))
	await _wait(0.1)
	front = d.position + d.forward() * 2.0
	t._check(_hit(d, front, 2.0) == 0.0 and d.state == "opened" and _hit(d, front) > 0.0, "one heavy blow breaks an ordinary one's shield and opens him (%s)" % d.state)
	await _stand()
	d = _one("shield", Vector3(0, 0, 4))
	d._set_state("opened")
	t._check(_hit(d, d.position + d.forward()) > 0.0, "a parry opens him")
	await _stand()
	d = _one("shield", Vector3(0, 0, 4))
	var hurt := await _hurts(6.0)
	t._check(hurt, "he strikes too")


func _hurts(secs: float) -> bool:
	for i in int(60 * secs):
		h.hp = maxf(h.hp, 50.0)
		var was := h.hp
		await t.get_tree().process_frame
		if h.hp < was:
			return true
	return false


func _captain() -> void:
	await _stand()
	lv.set_meta("tier", 0.6)
	var before := lv.at_once("test")
	var c := _one("captain", Vector3(0, 0, 5))
	var g := _one("grunt", Vector3(4, 0, 8))
	await _wait(0.4)
	t._check(lv.at_once("test") == before + 1, "while he lives one more strikes at once (%d, %d; %s %s %s)" % [before, lv.at_once("test"), c.state, c.unaware(), c.group])
	var run := 0
	var most := 0
	var was := ""
	g.cd = 99.0
	for i in 60 * 8:
		h.hp = h.max_hp
		await t.get_tree().process_frame
		if c.state != was:
			if c.state == "strike":
				run += 1
				most = maxi(most, run)
			elif c.state in ["chase", "recover"]:
				run = 0
			was = c.state
	t._check(most == 3, "he strikes three times running (%d)" % most)
	g._set_state("chase")
	c.take_hit(9999.0, h.position, 3.0)
	await _wait(0.3)
	if not c.dead:
		c.take_hit(9999.0, h.position, 3.0)
	t._check(c.dead and g.state == "dazed", "he falls and the others falter (%s, %s)" % [c.state, g.state])


func _stalker() -> void:
	for steps_aside in [false, true]:
		await _stand()
		var d := _one("stalker", Vector3(0, 0, 7))
		var marked := false
		var stuck := false
		var lost := 0.0
		var struck := false # his health alone does not tell: a petal of somebody slain may mend him in the same moment
		var before: float = h.last_hit
		var moved := false
		for i in 60 * 4:
			var was := h.hp
			await t.get_tree().process_frame
			lost += maxf(0.0, was - h.hp)
			struck = struck or h.last_hit != before
			if d.move_name == "pounce" and d.state == "windup" and d.telegraph:
				marked = true
			if steps_aside and d.pouncing and not moved:
				moved = true
				h.position += Vector3(3.5, 0, 0)
				h.mover.pos = h.position
			if marked and d.state == "recover":
				stuck = true
				break
		t._check(marked and stuck, "a stalker marks the ground, leaps and is stuck")
		if struck and lost == 0.0:
			print("MENDED in the same frame")
		t._check(struck != steps_aside, "the leap %s (%.0f)" % ["misses who steps aside" if steps_aside else "hits who stays", lost])


func _ward() -> void:
	await _stand()
	lv.set_meta("tier", 0.5)
	var s := _one("spy", Vector3(0, 0, 14))
	var g := _one("grunt", Vector3(0, 0, 9))
	for i in 60 * 7:
		await t.get_tree().process_frame
		if g.warded_by:
			break
	h.hp = h.max_hp
	t._check(g.warded_by == s, "a sorcerer holds his ward over another (%s %s %.1f %.1f %s)" % [s.state, g.state, s.ward_cd, SliceRanks.tier(lv), s.kind])
	var held := _hit(g, h.position)
	_hit(s, h.position)
	t._check(held > 0.0 and held < 8.0 and g.warded_by == null and _hit(g, h.position) > held * 2.0, "the ward keeps most from him (%.1f), until the sorcerer is struck" % held)
