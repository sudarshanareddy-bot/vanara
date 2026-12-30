class_name SideTests
extends RefCounted
## part=side level=test_side: a side goal (slice/side.gd) is offered only at its place, stands small under the main
## goal, gives what it promises, and the level ends without it.


static func run(t, lv: SliceLevel) -> void:
	var h := lv.hero
	var put := func(x: float, z: float) -> void:
		var p := lv.ground([x, z]) + Vector3(0, 0.1, 0)
		h.position = p
		h.mover.place(p)
	var of := func(id: String) -> SliceTask: return lv._mission(id)
	var list := func() -> Array: return lv.objectives.list
	await t._frames(30)
	t._check(list.call().size() == 1 and list.call()[0].id == "done:end", "far from every offer only the main goal is shown (%d)" % list.call().size())
	t._check(not of.call("thieves").offered and not of.call("ledge").offered, "nothing is offered from afar")
	var stone: Node3D = of.call("thieves")._waystone
	t._check(stone != null and absf(stone.position.y - lv.height_at(-8, 12)) < 0.05, "the waystone stands on the ground")
	put.call(-8, 15)
	await t._frames(40)
	var l: Array = list.call()
	t._check(of.call("thieves").offered, "at the waystone the side goal is offered")
	t._check(l.size() == 2 and l[0].id == "done:end" and l[1].id == "done:thieves" and l[1].get("small", false), "it stands small under the main goal")
	put.call(-20, 14)
	await t._frames(90)
	l = list.call()
	t._check(l.size() == 2 and l[0].id == "done:end" and l[1].id == "done:thieves", "in the middle of it the main goal still stands on top (%s)" % str(l.map(func(o): return o.id)))
	t._check(lv.demons.filter(func(d): return is_instance_valid(d) and not d.dead).size() == 3, "three foes, no more")
	h.hp = 20.0
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead:
			d.take_hit(9999.0, h.position)
	await t._frames(240)
	t._check(of.call("thieves").done, "the fight is won")
	t._check(h.hp > h.max_hp - 1.0, "it gave his health back (%.0f of %.0f)" % [h.hp, h.max_hp])
	t._check(not stone.get_node("cloth").visible, "the cloth is gone from the stone")
	var was := h.max_hp
	put.call(-6, 35)
	await t._frames(30)
	t._check(of.call("ledge").offered, "the second one is offered at its stone")
	put.call(-14, 36)
	await t._frames(120)
	t._check(of.call("ledge").done, "the ledge is reached")
	t._check(h.max_hp == was + 10.0, "a petal for good (%.0f to %.0f)" % [was, h.max_hp])
	t._check(lv.bag.has("balm") == 2, "two balms in the satchel (%d)" % lv.bag.has("balm"))
	t._check(list.call().size() == 1, "nothing but the main goal is left")
	of.call("ledge").done = false # a level ends without its side goals
	put.call(0, 56)
	await t._frames(120)
	t._check(of.call("end").done and lv._main_done(), "the level ends with a side goal left undone")
