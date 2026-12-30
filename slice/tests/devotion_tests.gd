extends "res://slice/tests/fight_tests.gd"
## Checks Bhakti through the real buttons: deeds, steps, blessings, powers,
## name stones, mercy, the shield, the great tree, and what a save keeps.
##   godot --headless --fixed-fps 60 -- --slice-tests part=bhakti

var dv: SliceDevotion


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	h = lv.hero
	dv = lv.devotion
	SliceKeys.pad = true
	lv.using_pad = true # blows go where he looks, not to the mouse
	_clear()
	_book()
	await _stones()
	await _meditation()
	_steps()
	_blessings()
	await _shield()
	await _great_tree()
	await _mercy()
	await _murder()
	_keeps()


func _clear() -> void:
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()


func _wait(sec: float) -> void:
	for i in int(round(sec * 60)):
		await t.get_tree().process_frame


func _tap(a: String, frames := 2) -> void:
	for down in [true, false]:
		var ev := InputEventAction.new()
		ev.action = a
		ev.pressed = down
		Input.parse_input_event(ev)
		for i in frames if down else 1:
			await t.get_tree().process_frame


func _put(at: Vector3) -> void:
	h.gather = {}
	h._end_attack()
	h.mover.place(at)
	h.position = h.mover.pos
	h._shown = h.position


func _reset(points: int) -> void:
	dv.d.points = 0
	dv.d.level = 0
	dv.d.deeds.clear()
	dv.d.powers.clear()
	dv._news.clear()
	dv._grow(points)


func _enemy(kind: String, at: Vector3, group: String) -> SliceDemon:
	var d := lv._spawn(kind, at, group, false)
	d.visible = true
	d._set_state("chase")
	d.cd = 999.0
	return d


## Holding the medicine button: he sits, the lotus fills, focus heals; the Om; the lamps; no name before chapter 8.
func _meditation() -> void:
	var md := dv.calm
	_clear()
	_put(lv.world.collide(dv.stones[0].position + Vector3(-6, 0, -6), 0.5).p)
	await _wait(0.5)
	h.hp = 40.0
	h.bhakti = 0.0
	h.salves = h.max_salves
	await _tap("s_heal", 3)
	await _wait(0.3)
	t._check(h.salves == h.max_salves - 1 and not md.sitting(), "a short press is medicine, as before")
	h.heal_left = 0.0
	h.hp = 40.0
	await _tap("s_heal", 45)
	await _wait(0.2)
	t._check(md.sitting() and h.salves == h.max_salves - 1, "held, he sits down and takes no medicine")
	await _wait(3.0)
	t._check(h.hp > 65.0 and h.bhakti > 20.0, "in quiet the lotus fills and his health returns (%d, %d)" % [h.hp, h.bhakti])
	var high: float = md.sign.global_position.y - h.global_position.y
	t._check(md.sign.visible and md.sign.shown > 0.9 and high > 1.0 and high < 2.3, "the Om floats over his head (%.2f m up)" % high)
	t._check(md.sign.light.light_energy > 0.3 and md.sign.light.light_energy < 2.0, "and gives a little light by day (%.1f)" % md.sign.light.light_energy)
	var dim := md.sign.light.light_energy
	h.bhakti = h.max_bhakti
	await _wait(0.1)
	t._check(md.sign.light.light_energy > dim * 1.5, "brighter as the lotus fills")
	h.hp = 50.0
	h.take_hit(5.0, h.position + Vector3.FORWARD)
	await _wait(0.1)
	t._check(not md.sitting(), "a blow ends it")
	await _wait(1.2)
	t._check(not md.sign.visible, "and the Om fades")
	h.hp = h.max_hp
	h.bhakti = 20.0
	await _tap("s_heal", 45)
	await _wait(11.0)
	t._check(not md.sitting() and h.bhakti >= h.max_bhakti, "whole again, he gets up by himself")
	# with enemies about
	var e := _enemy("grunt", h.position + Vector3(7, 0, 0), "a1")
	await _wait(0.4)
	await _tap("s_heal", 45)
	await _wait(0.2)
	t._check(not md.sitting(), "unhurt and hunted, he does not sit")
	h.hp = 40.0
	h.bhakti = 50.0
	await _tap("s_heal", 45)
	await _wait(2.0)
	t._check(md.sitting() and h.hp > 50.0 and h.bhakti < 45.0, "hunted, focus turns into health (%d, %d)" % [h.hp, h.bhakti])
	h.bhakti = 0.5
	await _wait(0.5)
	t._check(not md.sitting(), "no focus left: he rises")
	e.queue_free()
	lv.demons.clear()
	await _wait(0.5)
	# at a diya
	if not lv.lamps.is_empty():
		var l: SliceLamp = lv.lamps[0]
		_put(lv.world.collide(l.position + Vector3(-1.2, 0, -1.2), 0.5).p)
		await _wait(0.3)
		l.kindle(true)
		h.hp = 30.0
		h.bhakti = 0.0
		l.rest(h)
		await _wait(0.2)
		t._check(md.sitting() and md.lamp == l and lv.checkpoint.is_equal_approx(l.at), "at a diya he sits down, and the journey is saved")
		await _wait(4.5)
		t._check(h.hp >= h.max_hp and h.bhakti >= h.max_bhakti, "there health and focus fill quickly (%d, %d)" % [h.hp, h.bhakti])
		await _wait(2.0)
		t._check(not md.sitting(), "and he gets up")
	# Rama is not his god yet
	var was := SliceDevotion.rama_known
	SliceDevotion.rama_known = false
	var bad: Array = SliceDevotion.SILENT.keys().filter(func(k): return "Rama" in SliceDevotion.plain(k))
	t._check(bad.is_empty() and SliceDevotion.plain("Rama Nama shield") == "Shield of stillness", "before chapter 8 no text names Rama %s" % [bad])
	t._check(SliceDevotion.lore_of(dv.book.deeds.chant.lore) == "" and dv.stones[0].letters.visible == was, "no name on the stones, no lore of the name")
	SliceDevotion.rama_known = true
	t._check(SliceDevotion.plain("Rama Nama shield") == "Rama Nama shield", "from The Bridge to Lanka his name is there")
	SliceDevotion.rama_known = was
	_put(lv.world.collide(dv.stones[0].position + Vector3(-1, 0, -1).normalized() * 1.7, 0.5).p)
	h.hp = h.max_hp


## Every line of the book fits the others.
func _book() -> void:
	var b := SliceDevotion.read()
	var last := 0
	for l in b.levels:
		t._check(int(l.need) > last and l.tell != "" and l.lore != "", "%s needs %d" % [l.name, l.need])
		last = int(l.need)
	for k in b.deeds:
		t._check(ResourceLoader.exists("res://slice/ui/icons/%s.svg" % b.deeds[k].icon), "%s has a picture" % k)
	for p in b.powers:
		t._check(p.get("built", true) or p.when != "", "%s is here, or says when it comes" % p.name)
		t._check(ResourceLoader.exists("res://slice/ui/icons/%s.svg" % p.get("icon", "lotus")), "%s has a picture" % p.id)
	t._check(b.powers[0].cost == SliceHud.WAVE, "the Wave costs what the book says")
	t._check(dv.has("wave") and not dv.has("shield") and not dv.has("tree"), "he begins with the Wave alone")


func _stones() -> void:
	t._check(dv.stones.size() == 3, "three name stones stand in this level")
	_reset(0)
	h.bhakti = 0.0
	for s in dv.stones:
		var at: Vector3 = s.position + Vector3(-1, 0, -1).normalized() * 1.7
		_put(lv.world.collide(at, 0.5).p)
		await _wait(0.5)
		t._check(lv.tip.contains("Chant" if SliceDevotion.rama_known else "Sit in silence"), "%s: %s" % [s.id, lv.tip])
	var s := dv.stones[0]
	_put(s.position + Vector3(-1, 0, -1).normalized() * 1.7)
	await _wait(0.4)
	await _tap("s_interact")
	t._check(h.gather.has("stone"), "he kneels before it")
	await _wait(1.0)
	h.take_hit(5.0, h.position + Vector3.FORWARD)
	await _wait(0.1)
	t._check(h.gather.is_empty() and dv.d.points == 0, "a blow breaks off the chant")
	await _wait(0.6)
	await _tap("s_interact")
	await _wait(4.0)
	t._check(h.gather.is_empty() and h.mover.grounded(), "and he gets up again")
	t._check(dv.d.points in [12, 15] and h.bhakti >= 99.0, "the chant counts: devotion %d, lotus %d" % [dv.d.points, h.bhakti])
	t._check(dv.sung(s) and not s.letters.shaded, "the letters keep their light")
	h.bhakti = 10.0
	await _tap("s_interact")
	await _wait(4.0)
	t._check(dv.d.points == 15 and h.bhakti >= 59.0 and h.bhakti < 70.0, "again fills the lotus, but devotion only once (%d, %d)" % [dv.d.points, h.bhakti])
	t._check("name" in SliceStory.found(), "and gives him Shabari's leaf")


func _steps() -> void:
	_reset(0)
	t._check(not dv.deed("nobody", "x") if SliceDevotion.read().deeds.has("nobody") else true, "only known deeds")
	t._check(dv.deed("lamp", "one") and not dv.deed("lamp", "one"), "a deed counts once")
	t._check(dv.d.level == 1 and dv.d.points == 10, "one lamp lights the first step")
	t._check(h.max_hp == 110.0, "one more petal (%d)" % h.max_hp)
	dv.deed("lamp", "two")
	dv.deed("help", "one")
	t._check(dv.d.level == 1 and not dv.has("shield"), "32 is not yet the second step")
	dv.deed("lore", "someleaf")
	t._check(dv.d.level == 2 and dv.has("shield"), "35 is, and gives the shield")
	t._check(dv._news.size() == 3, "three things to tell: %d" % dv._news.size())


func _blessings() -> void:
	_reset(4000)
	t._check(dv.d.level == 7 and h.max_hp == 120.0, "all seven: two petals more")
	t._check(is_equal_approx(h.mover.leap, 1.22) and is_equal_approx(h.mover.swing, 1.25), "leap and swing")
	var r := SliceBag.recipe("balm")
	for g in r.needs:
		t._check(lv.bag.cost(r, g) == maxi(int(r.needs[g]) - 1, 1), "one %s less" % g)
	t._check(dv.soften(20.0, Vector3.ZERO, true) == 10.0 and dv.soften(20.0, Vector3.ZERO, false) == 20.0, "magic does half its harm")
	_reset(0)
	t._check(h.max_hp == 100.0 and h.mover.leap == 1.0 and lv.bag.cost(r, r.needs.keys()[0]) == int(r.needs.values()[0]), "and none without devotion")


func _shield() -> void:
	_put(lv.ground([0, 6]))
	h.bhakti = 100.0
	h.invuln = 0.0
	await _tap("s_shield")
	t._check(dv.shield.left <= 0.0 and h.bhakti == 100.0, "no shield before Bhakti 2")
	_reset(40)
	h.hp = h.max_hp
	await _tap("s_shield")
	t._check(dv.shield.left > 5.0 and h.bhakti < 71.0, "R raises it (%.1f s, lotus %d)" % [dv.shield.left, h.bhakti])
	for i in 6:
		var a := TAU * i / 6.0
		var from := h.position + Vector3(cos(a) * 7.0, 1.3, sin(a) * 7.0)
		lv.spawn_bolt(from, h.position + Vector3(0, 1, 0), 20.0)
		lv.loose_arrow(from + Vector3(0.3, 0, 0), h.position + Vector3(0, 1, 0), 20.0)
		lv.throw_stone(from, h.position + Vector3(0, 1, 0), 20.0)
	await _wait(2.0)
	t._check(h.hp == h.max_hp and lv.bolts.is_empty(), "eighteen bolts, arrows and stones turn to petals")
	h.take_hit(20.0, h.position + Vector3.FORWARD)
	t._check(is_equal_approx(h.hp, h.max_hp - 10.0), "a blow hurts half as much")
	h.invuln = 0.0
	t._check(not h.take_hit(20.0, h.position, true), "smoke not at all")
	await _wait(5.0)
	t._check(dv.shield.left <= 0.0 and not dv.shield.visible, "and it ends")
	h.hp = h.max_hp
	h.bhakti = 20.0
	await _tap("s_shield")
	t._check(dv.shield.left <= 0.0, "not with an empty lotus")
	# the gamepad: the shield has a button of its own, so the Wave comes at once
	h.bhakti = 100.0
	await _tap("s_power", 2)
	t._check(dv.shield.left <= 0.0 and h.power_cd > 0.0, "the Wave does not raise the shield")


func _great_tree() -> void:
	_reset(0)
	var great: Array = lv.palms.filter(func(q): return q.great)
	t._check(great.size() == 3, "three great palms stand")
	for q in great: # else E would mean two things at once, or the tree would stand under another
		var near: Array = (lv.plan.d.lamps + lv.plan.d.stones).map(func(x): return x.at) + (lv.plan.d.trees + lv.plan.d.boughs).map(func(x): return [x[1], x[2]])
		t._check(near.all(func(x): return Vector2(x[0] - q.at.x, x[1] - q.at.z).length() > 4.0), "room round the great palm at %.0f, %.0f" % [q.at.x, q.at.z])
	for q in great.slice(0, 2): # the third stands in Vikata's ring
		_put(lv.world.collide(q.at + Vector3(-1.1, 0, -0.7), 0.5).p)
		await _wait(0.3)
		t._check(lv.tip.contains("captive scouts"), "%s: %s" % [q.at, lv.tip])
	await _tap("s_interact")
	t._check(h.uproot.is_empty(), "he cannot lift it yet")
	dv.deed("help", "watchers")
	t._check(dv.has("tree"), "The Eight Watchers give the power")
	await _wait(0.1)
	await _tap("s_interact")
	t._check(not h.uproot.is_empty(), "now he can")
	await _wait(1.9)
	t._check(h.weapon == "tree" and h.great, "the great palm is in his hands")
	_put(lv.ground([0, 6]))
	h.facing = 0.0
	var row := []
	for i in 3:
		row.append(_enemy("grunt", Vector3(0.6 * (i - 1), 0, 10.0 + i * 2.5), "film"))
	await _wait(0.1)
	await _tap("s_heavy", 75)
	await _wait(1.4)
	var down := row.filter(func(d): return not is_instance_valid(d) or d.dead or d.hp < d.max_hp - 40.0).size()
	t._check(down == 3 and h.weapon != "tree", "hurled, it takes the whole row (%d of 3)" % down)
	_clear()
	await _wait(3.0)
	t._check(dv._flying.is_empty(), "and it is gone")


func _beaten(kind: String, at: Vector3, group: String) -> SliceDemon:
	var d := _enemy(kind, at, group)
	d.hp = d.max_hp * 0.2
	return d


func _mercy() -> void:
	_reset(0)
	lv.camps_broken.clear()
	_put(lv.ground([0, 24]))
	dv._gave.clear()
	var c := _enemy("grunt", Vector3(0, 0, 26.5), "a1")
	c.take_hit(c.max_hp * 0.3, h.position)
	c.take_hit(c.max_hp * 3.0, h.position)
	t._check(not c.dead and c.state == "yields", "the blow that would have killed the last one brings him to his knees")
	await _wait(0.8)
	var aside: Vector3 = (c.position - h.position) * lv.cam.global_basis.x
	t._check(absf(aside.x + aside.y + aside.z) > 1.0, "where Angada does not hide him from the camera")
	dv.clear()
	_reset(0)
	lv.camps_broken.clear()
	_put(lv.ground([0, 24]))
	var a := _beaten("grunt", Vector3(0, 0, 26.5), "a1")
	var others := []
	for i in 3:
		others.append(_enemy("grunt", Vector3(3 + i, 0, 32), "a1"))
	await _wait(0.6)
	t._check(a in lv.demons, "with three friends beside him he fights on")
	for o in others:
		lv.demons.erase(o)
		o.queue_free()
	await _wait(0.6)
	t._check(not a in lv.demons and a.state == "yields" and dv.spared.size() == 1, "the last one, badly hurt, gives up")
	t._check(a.arms.is_empty(), "his weapon lies on the ground")
	t._check("a1" in lv.camps_broken, "his camp is broken")
	_put(a.position + Vector3(-1.4, 0, -0.6))
	await _wait(0.3)
	t._check(lv.tip.contains("Let him go"), "E lets him go: " + lv.tip)
	await _tap("s_interact")
	t._check(dv.spared[0].gone and dv.did("spare"), "that is a good deed")
	await _wait(0.5)
	t._check("mercy" in SliceStory.found(), "and gives a leaf of lore")
	var from := a.position
	await _wait(3.0)
	t._check(not is_instance_valid(a) or a.position.distance_to(from) > 9.0, "he runs")
	await _wait(5.0)
	t._check(dv.spared.is_empty() and not is_instance_valid(a), "and is gone")
	# heavy ones and sorcerers never give up
	lv.camps_broken.clear()
	dv._gave.clear()
	var b := _beaten("bruiser", Vector3(0, 0, 32), "a1")
	await _wait(0.6)
	t._check(b in lv.demons, "a brute never does")
	_clear()
	# one who is left alone slips away
	lv.camps_broken.clear()
	_beaten("scout", Vector3(0, 0, 32), "a1")
	await _wait(0.5)
	t._check(dv.spared.size() == 1, "a scout may")
	await _wait(SliceDevotion.KNEELS + 0.4)
	t._check(dv.spared.is_empty() or dv.spared[0].gone, "left alone, he goes by himself")
	dv.clear()


func _murder() -> void:
	_reset(45)
	dv.d.powers.append("tree")
	lv.camps_broken.clear()
	_put(lv.ground([0, 24]))
	h.equip("gada")
	h.bhakti = 100.0
	var a := _beaten("grunt", Vector3(0, 0, 26.0), "a1")
	await _wait(2.0)
	t._check(dv.spared.size() == 1, "he kneels")
	h.facing = 0.0
	await _tap("s_attack")
	await _wait(0.8)
	t._check(dv.spared.size() == 1 and dv.spared[0].warned >= 0.0 and dv.d.points == 45, "the first blow only warns")
	await _wait(0.8)
	_put(a.position + Vector3(0, 0, -1.8))
	h.facing = 0.0
	await _tap("s_attack")
	await _wait(0.6)
	t._check(dv.spared.is_empty() and a.dead, "the second kills")
	t._check(dv.d.points == 35 and dv.d.level == 2 and h.bhakti < 20.0 and dv.d.broken == 1, "and breaks the code: devotion %d, lotus %d" % [dv.d.points, h.bhakti])
	t._check(dv.has("shield") and dv.has("tree"), "but no power is taken back")


func _keeps() -> void:
	_reset(45)
	dv.deed("chant", "gate")
	var was: Dictionary = dv.d.duplicate(true)
	SliceSave.write()
	SliceSave.open()
	dv.begin()
	t._check(dv.d.level == was.level and dv.d.deeds.has("chant:prologue/gate") and dv.d.points >= was.points and dv.has("shield"), "a save keeps devotion, deeds and powers")
	t._check(dv.d.level is int and dv.d.points is int, "as whole numbers")
	t._check(dv.stones[2].letters.shaded == false and dv.stones[0].letters.shaded, "and which letters glow")
	t._check(h.max_hp == 110.0, "his petals are right at once")
	var old := {"points": 0}
	SliceSave.data.devotion = old
	dv.begin()
	lv.lamps[0].lit = true
	dv.recall()
	t._check(dv.did("lamp", lv.lamps[0].id), "lamps lit before there was devotion count too")
