extends "res://slice/tests/fight_tests.gd"
## Checks gathering, making, medicine and the made weapons, through the real buttons.
##   godot --headless --fixed-fps 60 -- --slice-tests part=craft

var bag: SliceBag
var grove: SliceGrove
var pins := {} ## rakshasas held where they stand


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	h = lv.hero
	bag = lv.bag
	grove = lv.grove
	lv.using_pad = true # blows go where he looks, not to the mouse
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()
	_book()
	await _trees()
	await _blow()
	await _coconut()
	await _page()
	await _weapons()
	await _medicine()
	await _bamboo()
	_empty()


func _wait(sec: float) -> void:
	for i in int(round(sec * 60)):
		for d in pins:
			if is_instance_valid(d):
				d.position = pins[d]
		await t.get_tree().process_frame


## Every line of the book fits the others.
func _book() -> void:
	var b := SliceBag.read()
	for g in b.goods:
		t._check(FileAccess.file_exists("res://slice/ui/icons/%s.svg" % g), "%s has a picture" % g)
		t._check(SliceGoods.make(g).get_child_count() > 0, "%s has a model" % g)
	for id in b.trees:
		var tr: Dictionary = b.trees[id]
		t._check(SliceGrove.WAYS.has(tr.way) and ResourceLoader.exists("res://slice/ui/icons/%s.svg" % id), "%s has a way and a picture" % id)
		for g in tr.gives:
			t._check(b.goods.has(g) or b.medicines.has(g) or b.food.has(g), "%s gives %s, which is known" % [id, g])
		if id != "neem":
			var n: int = grove.trees.filter(func(x): return x.id == id).size()
			t._check(n > 0, "%d %s in the land" % [n, id])
	for r in b.recipes:
		t._check(r.needs.keys().all(func(g): return b.goods.has(g) or b.medicines.has(g)), "%s is made from known goods" % r.id)
		if r.has("weapon"):
			t._check(SliceMoves.KIT.has(r.id), "%s has its blows" % r.id)
	t._check(SliceMoves.ORDER == ["gada", "spear", "sling"], "he starts with three weapons")


func _stand_by(id: String) -> Dictionary:
	for n in grove.trees:
		if n.id != id or not n.ripe:
			continue
		if lv.lamps.any(func(l): return l.position.distance_to(n.at) < 8.0):
			continue
		for i in 12:
			var a := i * TAU / 12.0
			var p: Vector3 = n.at + Vector3(cos(a), 0, sin(a)) * (n.thick + 0.55)
			p.y = lv.world.floor_at(p + Vector3(0, 1, 0), 0.3, false).y
			if absf(p.y - n.at.y) > 0.5:
				continue
			h.revive(p)
			await _wait(0.2)
			if grove.near(h) == n and lv.loose.near(h) == null and not lv.traps.near():
				return n
	return {}


func _trees() -> void:
	for id in bag.book.trees:
		if id == "neem":
			continue
		h.bhakti = 0.0
		h.hp = h.max_hp
		var n := await _stand_by(id)
		t._check(not n.is_empty(), "he can stand by a %s and use it" % id)
		if n.is_empty():
			continue
		t._check(lv.tip.contains("s_interact"), "%s: %s" % [id, lv.tip])
		var gives: Dictionary = bag.book.trees[id].gives
		var had := {}
		for g in gives:
			had[g] = bag.has(g)
		var clock := 0.0
		await _press("s_interact")
		while not h.gather.is_empty() and clock < 4.0:
			await _wait(1.0 / 60.0)
			clock += 1.0 / 60.0
		t._check(clock < (3.0 if id == "peepal" else 0.9), "%s takes %.2f s" % [id, clock])
		await _wait(3.4)
		for g in gives:
			if not bag.book.food.has(g):
				t._check(bag.has(g) == mini(had[g] + int(gives[g]), bag.most(g)), "%s came to him: %d (had %d)" % [g, bag.has(g), had[g]])
		t._check(not n.ripe and id in bag.d.met, "%s is spent and written in the book" % id)
		if id == "peepal":
			t._check(h.bhakti >= 49.0, "the peepal gives Bhakti")


## A plain blow does it too, and sways the tree.
func _blow() -> void:
	bag.d.goods.clear()
	var n := await _stand_by("bamboo")
	if n.is_empty():
		return t._check(false, "found another bamboo")
	t._check(n.copies.size() > 0, "the drawn stems are known (%d)" % n.copies.size())
	var to: Vector3 = n.at - h.position
	h.facing = atan2(to.x, to.z)
	h.equip("gada")
	await _press("s_attack")
	var moved := false
	for i in 40:
		await _wait(1.0 / 60.0)
		moved = moved or n in grove._swaying
	t._check(not n.ripe and moved, "a blow cuts the bamboo and it sways")
	await _wait(5.0)
	t._check(bag.has("bamboo") == 2, "both poles came to him")
	t._check(not n in grove._swaying, "the bamboo stands still again")


func _coconut() -> void:
	var n: Dictionary = await _stand_by("palm")
	if n.is_empty():
		return t._check(false, "found another palm")
	var under: Vector3 = (n.fruit.filter(func(f): return f[0] == "coconut")[0][1] as Node3D).global_position
	under.y = lv.world.floor_at(Vector3(under.x, h.position.y + 1.0, under.z), 0.3, false).y
	var d := _foe(under)
	await _wait(0.1)
	pins = {d: under}
	grove.shake(n, h.position, 1.0)
	await _wait(2.0)
	t._check(d.hp < d.max_hp - 20.0, "a coconut lands on the rakshasa below (%d)" % int(d.max_hp - d.hp))
	_empty()


func _page() -> void:
	bag.d.goods = {"softwood": 4, "rope": 9, "hardwood": 4, "stone": 6, "bamboo": 9, "iron": 9, "sap": 2, "leaf": 2}
	h.revive(Vector3(0, 0, 3))
	await _wait(0.5)
	var ui = load("res://slice/tests/ui_tests.gd").new()
	ui.t = t
	ui.lv = lv
	ui.main = t.main
	ui.h = h
	await ui._key(KEY_B)
	t._check(t.main.menu.page == "satchel" and t.main.paused, "B opens the satchel")
	await ui._key(KEY_ENTER)
	t._check("club" in SliceMoves.ORDER, "Enter makes the club")
	await ui._key(KEY_B)
	t._check(not t.main.paused and t.main.hud.board.visible, "B closes it, and the signs are back")
	await _wait(0.4)
	t._check(h.weapon == "club", "and the club is in his hand")
	await _wait(1.5)
	t._check(h.flourish <= 0.0 and h.anim.speed_scale == 1.0, "he goes on")
	_foe(h.position + Vector3(6, 0, 0))
	await _wait(0.1)
	t._check(not bag.calm() and not bag.make("hammer"), "no making with a rakshasa at his heels")
	_empty()
	for id in ["hammer", "bow", "spikes", "bound_gada", "javelins", "staff_sling"]:
		bag.d.goods = {"softwood": 12, "rope": 12, "hardwood": 12, "stone": 12, "bamboo": 12, "iron": 12, "sap": 8, "leaf": 8}
		t._check(bag.make(id), "%s is made" % id)
	t._check(SliceMoves.ORDER.size() == 6 and bag.spears() == 6, "six weapons, six spears")
	bag.fresh = ""
	await _press("s_weapon6")
	await _wait(0.1)
	t._check(h.weapon == "bow", "6 takes the bow")


func _empty() -> void:
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()
	pins = {}


func _weapons() -> void:
	for w in ["club", "hammer", "bow"]:
		for heavy in [false, true]:
			h.revive(Vector3(0, 0, 3))
			h.facing = 0.0
			lv.using_pad = true
			h.equip(w)
			var d := _foe(Vector3(0, 0, 9.0 if w == "bow" else 4.8), 900.0)
			var d2 := _more(Vector3(0, 0, 11.5), 900.0)
			pins = {d: d.position, d2: d2.position}
			await _wait(0.2)
			if heavy:
				await _press("s_heavy", 1.5)
				await _wait(1.4)
			else:
				for i in 5:
					await _press("s_attack")
					await _wait(0.38)
			t._check(d.hp < d.max_hp, "%s %s hits for %d" % [w, "heavy" if heavy else "light", int(d.max_hp - d.hp)])
			if w == "bow" and heavy:
				t._check(d2.hp < d2.max_hp, "a full draw goes through to the next (%d)" % int(d2.max_hp - d2.hp))
			if w == "bow" and not heavy:
				t._check(h.arrows < SliceMoves.QUIVER or h.arrow_back > 0.0, "arrows are spent (%d)" % h.arrows)
			if w == "club" and not heavy:
				t._check(grove.bleeding.has(d), "the spiked club leaves a bleeding wound")
			await _wait(0.8)
	h.arrows = 2
	await _wait(14.0)
	t._check(h.arrows == SliceMoves.QUIVER, "and come back")
	_empty()


func _medicine() -> void:
	h.revive(Vector3(0, 0, 3))
	bag.d.cures = {}
	bag.d.cure = "salve"
	h.salves = 2
	h.hp = 30.0
	await _press("s_heal")
	await _wait(2.5)
	t._check(h.salves == 1 and h.hp > 80.0, "one press takes a salve (%d)" % int(h.hp))
	bag.d.goods = {"sap": 2, "leaf": 2}
	t._check(bag.make("balm"), "balm is made")
	h.hp = 30.0
	await _press("s_heal", 0.6) # held without pointing: he sits down to meditate
	t._check(h.salves == 1, "holding it takes nothing")
	t._check(lv.devotion.calm.sitting(), "held without pointing, he sits down to meditate")
	lv.devotion.calm.rise(h)
	await _wait(0.6)
	h.hp = 30.0
	bag.choose("balm")
	await _press("s_heal")
	await _wait(6.0)
	t._check(h.hp > 50.0 and h.hp < 70.0, "the balm mends slowly (%d)" % int(h.hp))
	await _press("s_heal")
	await _wait(0.5)
	t._check(h.salves == 0, "with the balm used up the button takes a salve")
	bag.mend_left = 0.0
	h.hp = 90.0
	h.heal_left = 0.0
	bag.take("mango")
	await _wait(0.6)
	t._check(bag.has("mango") == 0 and h.hp > 95.0, "a wounded hero eats a mango at once")
	h.hp = h.max_hp
	bag.take("mango")
	t._check(bag.has("mango") == 1, "a healthy one keeps it")
	bag.d.goods = {"lotus": 2, "leaf": 1, "softwood": 1, "sap": 1}
	t._check(bag.make("lotus_cooler") and bag.make("bark"), "a cooler of lotus and a paste of mango bark are made")
	h.poison = 20.0
	h.bhakti = 10.0
	t._check(bag.use("lotus_cooler") and h.poison <= 0.0 and h.bhakti >= 44.0, "the lotus ends poison and brings Bhakti back")
	h.hp = h.max_hp
	h.invuln = 0.0
	h.dodge_t = 0.0
	t._check(bag.use("bark"), "he puts the bark paste on")
	h.take_hit(30.0, h.position + Vector3(1, 0, 0))
	t._check(absf(h.max_hp - h.hp - 20.0) < 1.5, "and a blow of 30 costs him %.0f" % (h.max_hp - h.hp))
	bag.ward = 0.0
	h.revive(h.position)
	await _wait(0.3)
	bag.take("coconut")
	bag.choose("coconut")
	await _press("s_heal")
	t._check(bag.swift > 18.0, "coconut water gives quick feet")
	bag.swift = 0.0


## Leaping off bamboo throws him farther than off another tree.
func _bamboo() -> void:
	var speed := {}
	for p: SliceWorld.Perch in lv.world.perches:
		var k := "bamboo" if p.kind == "k_bamboo" else "other"
		if speed.has(k):
			continue
		h.revive(p.top)
		h.mover._sit(p)
		h.mover.pos = p.top
		for i in 16: # some way where no tree waits
			var d := Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 16)
			if h.mover.perch_ahead(d) == null:
				h.jump(d)
				speed[k] = h.mover.vel.length()
				break
	t._check(speed.get("bamboo", 0.0) > speed.get("other", 99.0) * 1.2, "bamboo flings him: %s" % speed)
	h.revive(Vector3(0, 0, 3))
