extends RefCounted
## Chapter 7's fire in level=test_fires: part=fires. With a screen it also films: shots/fires/<n>.jpg every 6th frame of
## what "take=" names (a, b, c, d, e).

var t
var lv: SliceLevel
var f: SliceExtra
const GAP := 200 ## frames between two pictures

var _n := 0
var _film := ""


func run(from, level: SliceLevel) -> void:
	t = from
	lv = level
	f = lv.extras[0]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("take="):
			_film = a.substr(5)
	if _film != "":
		RenderingServer.render_loop_enabled = false
		DirAccess.make_dir_recursive_absolute("res://shots/fires")
	lv.hero.max_hp = 9999.0
	lv.hero.hp = 9999.0
	if _want("a"):
		await _a()
	if _want("b"):
		await _b()
	if _want("c"):
		await _c()
	if _want("d"):
		await _d()
	if _want("e"):
		await _e()
	if _want("sea"):
		await _sea()
	t._done()


func _want(what: String) -> bool:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			return what in a.substr(5).split(",")
	return _film == "" or _film == what


func _wait(secs: float) -> void:
	for i in int(secs * 60.0):
		_n += 1
		if _film != "" and _n % GAP == 0 and DisplayServer.get_name() != "headless":
			await shot("res://shots/fires/%s_%03d.jpg" % [_film, _n / GAP])
		await t._frames(1)


## Nothing is drawn between two pictures (a frame costs a second without a graphics card). The needles, flames and smoke
## only move while something is drawn, so they run faster for the few frames before each picture. Needs --fixed-fps 60.
func shot(file: String) -> void:
	RenderingServer.render_loop_enabled = true
	lv.get_parent().hud.visible = false
	var all: Array = t.get_tree().root.find_children("*", "GPUParticles3D", true, false)
	for p in all:
		p.speed_scale = 9.0
	await t._frames(5)
	await RenderingServer.frame_post_draw
	t.get_viewport().get_texture().get_image().save_jpg(file, 0.88)
	for p in all:
		if is_instance_valid(p):
			p.speed_scale = 1.0
	RenderingServer.render_loop_enabled = false


func _at(x: float, z: float) -> void:
	lv.stand_at(lv.ground([x, z]))
	await _wait(2.2 if _film != "" else 0.3)


## He points there and lets go, as with the mouse button.
func _fire(p: Vector3) -> bool:
	var g: SlicePowers = lv.gifts
	g.wait["agni"] = 0.0
	g.aim.fixed = p
	if _film != "":
		g.choose_aim()
		await _wait(0.7)
		g.stop_aim()
	var ok := g.use(lv.hero)
	g.aim.fixed = Vector3.INF
	await _wait(1.2)
	return ok


func _a() -> void:
	await _at(16, 20)
	await _fire(f.top(f.bowls.a))
	t._check(not f.burning("a"), "a small flame does not reach the bowl or light it")
	await _fire(f.lines.la.pts[0])
	t._check(f.lines.la.live_hi, "the line has caught")
	await _wait(f.lines.la.long / 4.0 + 1.0)
	t._check(f.burning("a"), "the fire ran %.0f m and lit the bowl" % f.lines.la.long)
	await _wait(3.0)


func _b() -> void:
	await _at(14, 58)
	await _fire(f.lines.lb.pts[0])
	await _wait(3.0)
	t._check(not f.burning("b") and not f.lines.lb.live_hi, "the wet rope puts it out")
	await _wait(5.5)
	await _fire(f.top(f.bowls.heap))
	t._check(f.burning("heap"), "the driftwood burns")
	await _wait(6.5)
	t._check(not f.lines.lb.wet, "it has dried the rope")
	await _fire(f.lines.lb.pts[0])
	await _wait(f.lines.lb.long / 4.0 + 1.0)
	t._check(f.burning("b"), "now it runs to the bowl")
	await _wait(2.0)


func _c() -> void:
	await _at(16, 106)
	await _fire(f.lines.lc2.pts[0])
	await _wait(1.0)
	await _fire(f.lines.lc1.pts[0])
	await _wait(f.lines.lc1.long / 4.0 + 1.5)
	t._check(f.burning("c1") and f.burning("c2") and f.on, "both burn at once (lines %.0f and %.0f m)" % [f.lines.lc1.long, f.lines.lc2.long])
	await _wait(2.0)


func _d() -> void:
	lv.gifts.grow("agni", 2)
	await _at(15, 150)
	await _fire(f.top(f.bowls.d2))
	t._check(not f.burning("d2"), "without a line it cannot be lit")
	await _fire(f.lines.ld.pts[0])
	await _wait(f.lines.ld.long / 4.0 + 1.0)
	t._check(f.burning("d1"), "the first bowl burns")
	await _fire(f.top(f.bowls.d1))
	await _wait(1.0)
	t._check(not f.burning("d1") and not f.held.is_empty(), "the fire came home into his mace")
	await _fire(f.top(f.bowls.d2))
	await _wait(1.5)
	t._check(f.burning("d2") and f.held.is_empty(), "and he threw it to the bowl that has no line")
	await _fire(f.lines.ld.pts[0])
	await _wait(f.lines.ld.long / 4.0 + 1.0)
	t._check(f.burning("d1") and f.burning("d2"), "the line burns a second time: both are lit")
	await _wait(1.5)


func _e() -> void:
	lv.gifts.grow("agni", 3)
	var s: SliceExtra = lv.extras[1]
	await _at(20, 190)
	await _wait(1.5)
	t._check(s.watch.all(func(c): return c.held and c.wet), "their shadows lie in the water and they stand like stone")
	await _at(27.5, 190)
	lv.gifts._kindle(lv.hero)
	await _wait(3.0)
	t._check(s.on, "the ring throws their shadows inland, and they are free")
	await _wait(1.5)


func _sea() -> void:
	await _at(24, 190)
	var was := lv.hero.position
	await _wait(0.5)
	for i in 7: # out to sea as a swimmer goes: whoever is set down there at one stroke counts as moved by a scene
		if i > 1 and lv.hero.position.x < 26.0: # carried back already
			break
		lv.hero.position = Vector3(28 + i * 3.5, SliceCountry.WATER - 1.7, 190)
		lv.hero.mover.place(lv.hero.position)
		await _wait(0.2)
	await _wait(1.5)
	t._check(lv.hero.position.distance_to(was) < 4.0, "the open sea carries him back (%.1f m off)" % lv.hero.position.distance_to(was))
