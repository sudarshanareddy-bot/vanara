extends "res://slice/tests/fight_shots.gd"
## Films devotion: name stones, mercy, the shield, the great tree, the pages.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-bhakti scene=stone,mercy,shield,tree,hurl,signs,page,om,omnight [quick|near] [every=3] [size=640x360]
## Pages alone take seconds: scene=page flat every=9999 size=1600x900

var dv: SliceDevotion


func _ready() -> void:
	if "flat" in OS.get_cmdline_user_args():
		get_viewport().disable_3d = true
	dv = get_parent().level.devotion
	super()


func _have(points: int, tree := false) -> void:
	for k in ["points", "level"]:
		dv.d[k] = 0
	dv.d.deeds.clear()
	dv.d.powers.clear()
	dv._grow(points)
	if tree:
		dv.d.powers.append("tree")
	dv._news.clear()
	dv.shown = dv.share()


func _by_stone(i: int) -> void:
	var s := dv.stones[i]
	await _spot(lv.world.collide(s.position + Vector3(-1.5, 0, -0.5), 0.5).p)
	h.facing = PI * 0.4


func _stone() -> void:
	_have(26)
	await _by_stone(0)
	await _wait(0.5)
	await _press("s_interact")
	await _wait(4.2)
	await _hold(Vector3(-0.7, 0, 0.3), 0.8)
	await _wait(3.5)


func _stones() -> void: # how each of them stands in the land
	_have(5)
	for i in dv.stones.size():
		await _by_stone(i)
		await _wait(0.3)
		await _still("stone%d" % i)


func _mercy() -> void:
	_have(26)
	await _spot(Vector3(0, 0, 25))
	lv.camps_broken.clear()
	dv._gave.clear()
	foe = lv._spawn("grunt", Vector3(1.6, 0, 26.8), "a1", false)
	foe.visible = true
	foe.state = "chase"
	foe.cd = 0.4
	foe.hp = foe.max_hp
	await _wait(0.2)
	for i in 8:
		if not foe in lv.demons:
			break
		await _press("s_attack")
		await _wait(0.42)
	print("gave up at frame ", n, " ", foe.state if is_instance_valid(foe) else "?")
	await _wait(1.6)
	await _press("s_interact")
	await _wait(4.0)


func _shield() -> void:
	_have(40)
	await _spot(Vector3(0, 0, 25))
	h.bhakti = 90.0
	for q in [["archer", 5, 7], ["archer", -4, 8], ["spy", 8, 1]]:
		var d := lv._spawn(q[0], h.position + Vector3(q[1], 0, q[2]), "film", false)
		d.visible = true
		d.state = "chase"
		d.cd = 0.2 + 0.2 * absf(q[1]) * 0.2
	await _wait(0.5)
	await _press("s_shield")
	await _wait(3.4)
	await _hold(Vector3(0.7, 0, 0.7), 1.2)
	await _wait(1.8)


func _tree() -> void:
	_have(60, true)
	var q: Dictionary = lv.palms.filter(func(p): return p.great)[1]
	await _spot(lv.world.collide(q.at + Vector3(-1.2, 0, -0.5), 0.5).p)
	lv.camps_broken = ["a1", "a2"]
	h.facing = PI * 0.4
	for i in 3:
		_foe(h.position + Vector3(-1.0 + i * 1.1, 0, 5.0 + i * 1.6), 130.0)
	await _wait(0.4)
	await _press("s_interact")
	await _wait(2.2)
	await _press("s_attack")
	await _wait(1.4)
	h.facing = 0.0
	await _press("s_heavy", 30)
	await _wait(2.6)


func _signs() -> void: # what the corner of the screen says
	get_viewport().disable_3d = true # the land behind them would only cost minutes
	get_parent().hud.story_box.visible = true
	_have(0)
	await _spot()
	await _wait(0.2)
	await _still("none")
	h.max_hp = 110.0
	_have(28)
	h.hp = 80.0
	dv.deed("lamp", "x")
	h.bhakti = 70.0
	await _wait(0.6)
	await _still("deed")
	for i in 200: # the title waits until nobody speaks
		if dv._news.is_empty():
			break
		await _wait(0.05)
	await _wait(1.0)
	await _still("news")
	await _wait(7.0)
	await _still("news2")
	h.bhakti = 90.0
	await _press("s_shield")
	await _wait(1.6)
	await _still("shield")
	dv._break_code()
	await _wait(0.5)
	await _still("broken")


func _page() -> void:
	await _spot()
	for q in [["level2", 58], ["shield", 58], ["tree", 58], ["kama", 58], ["chant", 58], ["level7", 4000]]:
		_have(q[1])
		for x in ["lamp:prologue/a", "lamp:prologue/b", "chant:prologue/trail", "lore:sita", "lore:x", "free:prologue/1"]:
			dv.d.deeds.append(x)
		get_parent().menu.bhakti(get_parent().toggle_pause, q[0])
		for i in 14:
			await get_tree().process_frame
		await _still("page_" + q[0])
		get_parent().menu.close()


func _still(what: String) -> void:
	RenderingServer.render_loop_enabled = true
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://shots/moves/%s/%s.png" % [folder, what])
	print("snap ", what)


## He sits down and meditates, the Om over his head; then he gets up. scene=om by day, scene=omnight at night;
## in a cave: scene=om level=rw_c2_25_cave (there he sits by the third lamp, in the lightless hall).
func _om(sky := "day") -> void:
	_have(26)
	var at: Vector3 = lv.lamps[2].at if dv.stones.is_empty() else dv.stones[0].position + Vector3(-3.0, 0, -2.0)
	if dv.stones.is_empty():
		sky = "lightless"
	await _spot(lv.world.collide(at, 0.5).p)
	lv.weather.hold = [sky, "clear", 999.0]
	lv.weather.show_now(sky, "clear")
	h.facing = PI * 0.4
	h.hp = 45.0
	h.bhakti = 5.0
	await _wait(1.0)
	await _press("s_heal", 16)
	for i in 18: # nobody comes by while he sits
		_clear()
		await _wait(0.5)
	await _hold(Vector3(-0.7, 0, 0.3), 0.8)
	await _wait(1.6)


func _omnight() -> void:
	await _om("dark") # the game's own "night" is a bright moonlit one
