extends "res://slice/tests/fight_shots.gd"
## Films gathering, the made weapons, the satchel and the medicine wheel.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-craft scene=trees,club,hammer,bow,page,cures [tree=mango,palm] [quick|near] [every=3] [size=640x360]


func _ready() -> void:
	if "flat" in OS.get_cmdline_user_args(): # signs and pages alone, without the land: seconds, not minutes
		get_viewport().disable_3d = true
	super()


func _tree_of(id: String) -> Dictionary:
	var best := {}
	var least := INF
	for n in lv.grove.trees:
		if n.id != id or lv.demons.any(func(d): return is_instance_valid(d) and d.position.distance_to(n.at) < 20.0):
			continue
		var c: float = n.at.distance_to(Vector3(0, 0, 3))
		if c < least:
			least = c
			best = n
	return best


func _by(n: Dictionary) -> void:
	var p: Vector3 = n.at
	for i in 12: # where the camera sees him, if he can stand there
		var a := deg_to_rad(-135.0 + 25.0 * (i / 2 + i % 2) * (1 if i % 2 else -1))
		var q: Vector3 = n.at + Vector3(sin(a), 0, cos(a)) * (n.thick + 0.75)
		q.y = lv.world.floor_at(q + Vector3(0, 1, 0), 0.3, false).y
		if absf(q.y - n.at.y) < 0.5 and lv.world.clear_wood(q + Vector3(0, 0.9, 0), 0.35).distance_to(q + Vector3(0, 0.9, 0)) < 0.05:
			p = q
			break
	await _spot(p)
	var to: Vector3 = n.at - h.position
	h.facing = atan2(to.x, to.z) + 0.7


func _trees() -> void:
	var ids: Array = SliceBag.book.trees.keys()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("tree="):
			ids = Array(a.substr(5).split(","))
	for id in ids:
		var t := _tree_of(id)
		if t.is_empty():
			print("no ", id)
			continue
		await _by(t)
		if id == "mango" or id == "banana":
			h.hp = 70.0
		print("%s from frame %d at %s: tip %s" % [id, n, h.position, lv.tip])
		await _wait(0.4)
		await _press("s_interact")
		await _wait(3.4 if id in ["peepal", "palm", "mango"] else 2.6)
	print("bag ", lv.bag.d.goods, lv.bag.d.cures)


func _own(w: String) -> void:
	for id in [w, "spikes"] if w == "club" else [w]:
		if not lv.bag.made(id):
			lv.bag.d.made.append(id)
	lv.bag.arm()
	h.equip(w)


func _fight(w: String, far: float) -> void:
	await _spot()
	_own(w)
	foe = _foe(h.position + Vector3(1, 0, 1).normalized() * far, 900.0)
	_foe(h.position + Vector3(1.3, 0, 0.8).normalized() * (far + 2.0), 900.0)
	await _wait(0.4)
	for i in 6:
		await _press("s_attack")
		await _wait(0.3)
	await _wait(0.5)
	print("heavy from frame ", n)
	await _press("s_heavy", 20)
	await _wait(1.3)


func _club() -> void:
	await _fight("club", 2.2)


func _hammer() -> void:
	await _fight("hammer", 2.6)


func _bow() -> void:
	await _fight("bow", 6.5)


## A few large pictures to show to people.
func _show_() -> void:
	step = 1000
	var bag := lv.bag
	bag.d.goods = {"softwood": 3, "rope": 4, "hardwood": 1, "stone": 2, "bamboo": 5, "iron": 2, "sap": 3, "leaf": 4}
	await _by(_tree_of("palm"))
	foe = _foe(h.position + Vector3(-1.6, 0, 1.6), 900.0)
	await _wait(0.3)
	await _press("s_interact")
	for i in 5:
		await _wait(0.2)
		await _still("palm%d" % i)
	await _spot()
	_own("hammer")
	foe = _foe(h.position + Vector3(1, 0, 1).normalized() * 2.4, 900.0)
	_foe(h.position + Vector3(1.6, 0, 0.4), 900.0)
	await _wait(0.2)
	await _press("s_attack")
	for i in 4:
		await _wait(0.13)
		await _still("hammer%d" % i)
	await _spot()
	get_parent().toggle_pause(false, true)
	for i in 14:
		await get_tree().process_frame
	await _still("satchel")


## One arrow and one full draw, every frame, to see the arrow fly.
func _arrow() -> void:
	await _spot()
	_own("bow")
	h.facing = PI * 0.25
	_foe(h.position + Vector3(1, 0, 1).normalized() * 8.0, 900.0)
	await _press("s_attack")
	await _wait(0.6)
	await _press("s_heavy", 18)
	await _wait(0.4)


func _look() -> void: # the three made weapons in his hand, standing, running and shown off
	for w in ["club", "hammer", "bow"]:
		await _spot()
		_own(w)
		h.facing = PI * 1.2
		await _wait(0.4)
		h.show_off(w)
		await _wait(1.3)
		await _hold(Vector3(-0.7, 0, -0.7), 0.5)


func _page() -> void:
	await _spot()
	var bag := lv.bag
	bag.d.goods = {"softwood": 3, "rope": 4, "hardwood": 1, "stone": 2, "bamboo": 5, "iron": 2, "sap": 3, "leaf": 4}
	bag.d.met = ["mango", "banyan", "bamboo", "palm"]
	bag.d.made = ["club"]
	bag.d.cures = {"mango": 3, "balm": 1}
	bag.arm()
	for at in ["", "balm", "hammer", "mango", "club"]:
		get_parent().menu.satchel(get_parent().toggle_pause, at)
		for i in 14:
			await get_tree().process_frame
		await _still("page_" + (at if at else "first"))
		get_parent().menu.close()
	bag.feed.clear()
	h.equip("club")
	bag.take("rope", 2)
	bag.take("sap")
	bag.take("banana")
	h.hp = 45.0
	bag.mend_left = 40.0
	bag.swift = 12.0
	bag.choose("mango")
	for w in ["spikes", "hammer", "bow"]:
		bag.d.made.append(w)
	bag.arm()
	h.equip("bow")
	for i in 14:
		await get_tree().process_frame
	await _still("signs")


func _cures() -> void:
	await _spot()
	lv.bag.d.cures = {"mango": 3, "balm": 1, "coconut": 2}
	for pair in [["s_heal", "cures"], ["s_wheel", "weapons"]]:
		if pair[1] == "weapons":
			for w in ["club", "hammer", "bow"]:
				_own(w)
		var ev := InputEventAction.new()
		ev.action = pair[0]
		ev.pressed = true
		Input.parse_input_event(ev)
		for i in 22:
			await get_tree().process_frame
		await _still(pair[1])
		ev = ev.duplicate()
		ev.pressed = false
		Input.parse_input_event(ev)
		await _wait(0.4)


func _still(what: String) -> void:
	RenderingServer.render_loop_enabled = true
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://shots/moves/%s/%s.png" % [folder, what])
	print("snap ", what)
