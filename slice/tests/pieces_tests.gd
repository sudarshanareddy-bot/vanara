extends "res://slice/tests/hands_tests.gd"
## Level builder 4 (part=pieces): every puzzle piece and camera area is placed with the builder's own calls, linked,
## and then the level is played: links, lids, locked chests, mirrors behind walls, lightning through water, 2D.

static var _playing := false
static var _score4 := [0, 0]
var lv: SliceLevel


func run(from: Node, level: SliceLevel) -> void:
	t = from
	main = from.main
	if "look" in OS.get_cmdline_user_args():
		RenderingServer.render_loop_enabled = false
	SlicePlan.dir = "user://pieces_levels_%d/" % OS.get_process_id()
	if not _playing:
		_wipe(SlicePlan.dir)
		SliceDesk.by_itself = true
		SliceDesk.fresh()
		main.level.plan = SliceDesk.plan()
		ed = SliceEditor.new()
		main.menu.close()
		main.add_child(ed)
		await t._frames(3)
		ed.panel.close_page()
		ed.build()
		await t._frames(3)
		await _lay_all()
		_playing = true
		_score4 = [t.fails, t.checks]
		ed._go_play()
		return
	t.fails = _score4[0]
	t.checks = _score4[1]
	lv = level
	await _play()
	SliceDesk.by_itself = false
	SliceDesk.close()
	_wipe(SlicePlan.dir)
	t._done()


func _new(tool: String, x: float, z: float) -> SliceThings.Thing:
	ed.take(tool)
	ed.place(Vector2(x, z))
	return ed.chosen


func _link(a: String, b: String) -> void:
	for q in ed.things:
		if q.key == a:
			ed.choose(q)
	ed.begin_link()
	for q in ed.things:
		if q.key == b:
			ed._tie(q)


func _lay_all() -> void:
	ed.d.start = [0, 0]
	ed.d.plants = [{"mix": "clear", "all": true, "wide": 5.0, "thick": 100.0, "seed": 1, "way": [[0, 40]]}]
	ed.d.groves = [{"trees": [["k_mango", 0.0]]}]
	var made := 0
	for g in SliceThings.TOOLS:
		for q in g[1]:
			if q[0].begins_with("piece:") or q[0].begins_with("view:"):
				var had: int = ed.d.pieces.size() + ed.d.views.size()
				_new(q[0], 0, 40)
				made += int(ed.d.pieces.size() + ed.d.views.size() == had + 1 and ed.chosen != null)
				ed.waiting.show_shapes(ed, ed.picked)
				ed.panel.show_thing()
				ed.remove()
	t._check(made >= 23 and ed.d.pieces.is_empty() and ed.d.views.is_empty(), "every piece and camera area can be placed and taken away (%d)" % made)
	var keys := {}
	for q in [["plate", 10, 5], ["plate", 14, 5], ["gate", 12, 10], ["lever", -10, 5], ["chest", -14, 5], ["mirror", 0, 25], ["sunstone", 10, 25], ["spring", 10, 32], ["pillar", -20, 25], ["pillar", -14, 25], ["door", -17, 32], ["block", 0, 60], ["block", 5, 60], ["dark", 0, 25]]:
		var th := _new("piece:" + q[0], q[1], q[2])
		keys[q[0] + ("2" if keys.has(q[0]) else "")] = th.key
	ed.d.pieces[int(keys.mirror)].yaw = 90.0
	ed.d.pieces[int(keys.block2.get_slice("/", 1))].up = 2.0
	ed.d.ponds.append([-17, 25, 6.0, 0.6])
	for q: Array in [["plate", "gate"], ["plate2", "gate"], ["lever", "chest"], ["sunstone", "spring"], ["pillar", "door"], ["pillar2", "door"]]:
		_link(keys[q[0]], keys[q[1]])
	_link(keys.gate, keys.mirror)
	t._check(not "mirror" in str(ed.d.pieces[2].get("opens", [])) and ed.d.pieces[2].get("opens", []).is_empty(), "a mirror cannot be opened")
	var step := _new("step:solve", 10, 34)
	ed.d.pieces[7].opens = [step.item.id]
	var v := _new("view:side", 0, 60)
	v.item.half = [14.0, 4.0]
	v.item.yaw = 0.0
	ed.look_through(v.item)
	await t._frames(2)
	t._check(ed.cam.near > 5.0 and absf(ed.cam.global_position.x) < 1.0, "the builder looks through the camera area")
	ed.look_through({})
	ed.done("")
	ed.generate()
	await t._frames(3)
	t._check(ed.lv.pieces != null and ed.lv.pieces.list.size() == 14, "the pieces stand in the land")
	var bad := ed.check().filter(func(q): return q.bad)
	t._check(bad.is_empty(), "nothing is wrong with the level: %s" % str(bad.map(func(q): return q.says)))
	ed.d.gift = "vayu"
	t._check(ed.check().any(func(q): return q.bad and "needs" in q.says), "a power that is not there is noticed")
	ed.d.gift = ""


func _secs(s: float) -> void:
	await t._frames(int(s * 60.0))


func _to(x: float, z: float) -> void:
	lv.hero.mover.place(lv.ground([x, z]))
	lv.hero.position = lv.hero.mover.pos
	await t._frames(8)


## With the word "look" (and a picture card, not --headless) what he sees now is kept in shots/look.
func _see(what: String) -> void:
	if not "look" in OS.get_cmdline_user_args():
		return
	DirAccess.make_dir_recursive_absolute("res://shots/look")
	RenderingServer.render_loop_enabled = true # nothing is drawn between two pictures: a computer without a card is slow
	for i in 3:
		await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/look/%s.jpg" % what, 0.9)


func _kind(kind: String, k := 0) -> Dictionary:
	return lv.pieces.all(kind)[k]


func _play() -> void:
	await _secs(0.5)
	lv.mode = "play"
	lv.hero.visible = true
	lv.hero.input_enabled = true
	var g := lv.gifts as SlicePowers
	t._check(g.spots == lv.pieces, "the powers know the pieces")
	await _to(10, 5)
	await _secs(2.0)
	t._check(_kind("gate").up < 0.1, "one plate of two does not open the gate")
	_kind("plate").d.stay = -1.0
	await _secs(0.2)
	await _to(14, 5)
	await _secs(2.0)
	t._check(_kind("gate").up > 0.9, "both plates open it")
	await _to(-14, 6.6)
	t._check("held shut" in lv.tip, "the chest is shut")
	lv.pieces.pull(_kind("lever"))
	await t._frames(4)
	t._check("Open" in lv.tip, "the lever frees it: " + lv.tip)
	var had := lv.bag.has("rope")
	lv.pieces.open_chest(_kind("chest"))
	t._check(lv.bag.has("rope") == had + 2, "what was in it is his")
	await _to(0, 16)
	await _secs(1.0)
	t._check(lv.weather.time == "dark", "the dark place is dark")
	var spring := _kind("spring")
	t._check(spring.has("cover"), "a lid lies on the spring")
	g.at = g.have.find("surya")
	lv.pieces.lit([], spring.at, 4.0)
	t._check(not spring.goes, "under the lid no light clears it")
	var wall: Object = lv.world.add_box(Vector2(5, 25), Vector2(0.4, 3.0), 0.0, 0.0, 9.0)
	g.aim.fixed = lv.ground([0, 25])
	g.use(lv.hero)
	t._check(not _kind("sunstone").on and _kind("sunstone").lit <= 0.0, "a wall stops the light")
	wall.y1 = -90.0
	await _secs(0.3)
	g.use(lv.hero)
	t._check(_kind("sunstone").lit > 0.0, "without it, over the mirror, the sun stone wakes")
	await _secs(2.5)
	t._check(spring.lid > 0.9, "and the lid slides away")
	lv.pieces.lit([], spring.at, 4.0)
	await _secs(2.0)
	t._check(spring.on and lv.is_done("step1"), "the clean spring ends the step")
	lv.pieces.struck(lv.ground([-20, 25]), true)
	await _secs(1.8)
	t._check(_kind("pillar", 1).on and _kind("door").up > 0.9, "one stroke through the water charges both pillars, and the door opens")
	# the picture from the side
	await _to(-9, 61.5)
	await _secs(2.5)
	t._check(not lv.views.now.is_empty() and lv.cam.near > 5.0, "inside the area the camera stands to the side")
	var eye := lv.cam.global_position
	Input.action_press("s_right")
	await _secs(1.0)
	Input.action_release("s_right")
	await t._frames(4)
	var h := lv.hero.position
	t._check(h.x < -11.5 and absf(h.z - 60.0) < 0.6, "right on the screen is right, on one line: %s" % h)
	t._check(lv.cam.global_position.distance_to(eye) < 0.3, "and the camera stands still")
	Input.action_press("s_up")
	await _secs(0.7)
	Input.action_release("s_up")
	t._check(absf(lv.hero.position.z - 60.0) < 0.6, "up does not lead him off the line")
	lv.hero.mover.place(Vector3(5, lv.height_at(5, 60) + 3.3, 60))
	lv.hero.position = lv.hero.mover.pos
	await _secs(0.7)
	t._check(lv.hero.position.y > lv.height_at(5, 60) + 2.7, "he stands on the block that hangs")
	await _to(0, 45)
	await _secs(2.5)
	t._check(lv.views.now.is_empty() and lv.cam.near < 1.0 and absf(lv.cam.fov - 40.0) < 0.1 and lv.views.turn == 0.0, "outside, all is as it was")
