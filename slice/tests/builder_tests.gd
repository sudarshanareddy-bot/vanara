extends RefCounted
## Checks of the level builder's own parts: saving by itself, the name of the file, the notebook, what is handed to
## Claude, and every boss fought in a level made with the builder (built, begun, wounded, beaten).
##   --slice-tests part=builder [who=vikata,asura]      without who=: everything but the bosses

const DIR := "user://builder_levels/"
static var _who: Array = []
static var _leg := -1
static var _score := [0, 0]
var t: Node
var main: Node


func run(from: Node, lv: SliceLevel) -> void:
	t = from
	main = from.main
	t.fails = _score[0]
	t.checks = _score[1]
	SlicePlan.dir = DIR
	if _leg == -1:
		for a: String in OS.get_cmdline_user_args():
			if a.begins_with("who="):
				_who = Array(a.substr(4).split(","))
		if _who.is_empty():
			await _desk()
			return t._done()
	else:
		await _boss(lv, _who[_leg])
	_leg += 1
	_score = [t.fails, t.checks]
	if _leg >= _who.size():
		SliceDesk.on = false
		return t._done()
	_lay(_who[_leg])
	main.get_tree().reload_current_scene.call_deferred()


func _lay(file: String) -> void:
	SliceDesk.fresh()
	var d := SliceDesk.now()
	if file == "guards":
		return _lay_guards(d)
	d.tasks = [SliceThings.finish([0, 62])]
	if file.begins_with("sky"): # sky3: the fourth of the ready-made surroundings, as it is while playing
		SliceSurround.take(d, SliceSurround.READY[int(file.trim_prefix("sky"))])
		SliceDesk.remember(d)
		SliceDesk.trying = true
		return
	if file.begins_with("plants"): # plants0: nothing painted; plants100, plants200: jungle over the whole land, so thick
		if file != "plants0":
			d.plants = [{"mix": "jungle", "all": true, "wide": 7.0, "thick": float(file.trim_prefix("plants")), "seed": 3, "way": [[0, 0]]}]
		SliceDesk.remember(d)
		SliceDesk.trying = true
		return
	SliceThings.add(d, "boss", Vector2(0, 28))
	d.boss.file = file
	d.boss.helpers = 2
	SliceBossPage.own(d.boss).hp = 1000.0
	SliceDesk.remember(d)
	SliceDesk.trying = true
	SliceDesk.fight = true


## Two warriors, as far away as each other: one notices little, the other much.
func _lay_guards(d: Dictionary) -> void:
	d.tasks = [SliceThings.finish([0, 62])]
	SliceThings.add(d, "foe:warrior", Vector2(-9, 14))
	SliceThings.add(d, "foe:warrior", Vector2(7, 14))
	var g: Array = d.camps[0].guards
	g[0].merge({"sees": 5.0, "looks": [180]}, true)
	g[1].merge({"sees": 26.0, "looks": [180]}, true)
	SliceThings.add(d, "friend:rama", Vector2(-3, 7))
	SliceThings.add(d, "jot", Vector2(2, 9))
	d.lines = [{"do": "stone", "wide": 5.0, "way": [[2, 4, 100], [-3, 12, 100], [4, 20, 100], [2, 40, 100]]}]
	for q in [["plants:jungle", [[-24, 30], [-10, 34]]], ["plants:clear", [[24, 34], [12, 40]]]]:
		SliceThings.add(d, q[0], Vector2.ZERO)
		d.plants.back().way = q[1]
	d.plants[0].seed = 5
	d.jots[0].says = "A bridge that breaks behind him"
	d.shape = [{"do": "river", "wide": 4, "high": 1.8, "way": [[-38, 24], [0, 26], [38, 24]]}, {"do": "cliff", "wide": 7, "high": 6, "way": [[-30, 12], [-22, 4]]}, {"do": "gorge", "wide": 4, "high": 7, "way": [[20, -4], [22, 12]]}]
	SliceDesk.remember(d)
	SliceDesk.trying = true
	SliceDesk.fight = false


func _guards(lv: SliceLevel) -> void:
	await main._begin()
	await t._frames(5)
	var a: SliceDemon = lv.demons[0] if lv.demons[0].position.x < lv.demons[1].position.x else lv.demons[1]
	var b: SliceDemon = lv.demons[1] if a == lv.demons[0] else lv.demons[0]
	t._check(is_equal_approx(SliceSenses.of(a).far, 5.0) and is_equal_approx(SliceSenses.of(b).far, 26.0), "each rakshasa notices as far as he was told (%s %s, %s)" % [SliceSenses.of(a).far, SliceSenses.of(b).far, lv.plan.d.camps])
	t._check(lv.world.height(0, 26) < SliceWorld.WATER and lv.world.height(-26, 8) > lv.world.height(-26, -14) + 3.0 and lv.world.height(21, 4) < lv.world.height(12, 4) - 4.0, "river, cliff and gorge are in the land")
	t._check(lv.plants.mix_at(-17, 32) == "jungle" and lv.tree_kinds.any(func(q): return Vector2(q[1], q[2]).distance_to(Vector2(-17, 32)) < 9.0), "painted plants are there while playing")
	t._check(not lv.tree_kinds.any(func(q): return Vector2(q[1], q[2]).distance_to(Vector2(18, 37)) < 5.0), "and the cleared place is bare")
	t._check(lv.plan.stone_dist(Vector2(-3, 12)) < -2.0 and lv.world.height(3.7, 25.5) > SliceWorld.WATER - 0.7, "the stone road is there and goes through the river by a ford")
	t._check(lv.gifts.have.size() == 9, "every power is there")
	for i in 9:
		lv.own_trial.choose(i)
		t._check(lv.gifts.now() == SlicePlayground.ORDER[i], "%d chooses %s" % [i + 1, SlicePlayground.ORDER[i]])
	var far := false
	var near := false
	for i in 40:
		await t._frames(10)
		if i == 8:
			await _picture("play")
		far = far or SliceEditorTrial.mind(b) == "hunt"
		near = near or SliceEditorTrial.mind(a) == "hunt"
		lv.hero.hp = lv.hero.max_hp
		if far:
			break
	await _picture("hunted")
	t._check(far and not near, "the one who notices far hunts him, the other does not yet")
	t._check(lv.own_trial._signs.size() == 2 and lv.own_trial._signs[b].text == "Hunting", "and the sign over his head says so")


## How heavy the painted plants are to draw. Start it in a window with --disable-vsync.
func _speed(lv: SliceLevel, who: String) -> void:
	await main._begin()
	lv.hero.position = Vector3(4, lv.height_at(4, 20) + 0.2, 20)
	await t._frames(90)
	t._check(lv.tree_kinds.size() > 0, "%s: %d trees, %d hiding places" % [who, lv.tree_kinds.size(), lv.thickets])
	if DisplayServer.get_name() == "headless":
		return
	await _picture(who)
	var rid := main.get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	await t._frames(10)
	var from := Time.get_ticks_usec()
	var n := 0
	var card := 0.0
	while Time.get_ticks_usec() - from < 4e6:
		await main.get_tree().process_frame
		n += 1
		card += RenderingServer.viewport_get_measured_render_time_gpu(rid)
	print("    SPEED %s: %.0f pictures a second, card %.2f ms, %d draw calls, %.2f M triangles" % [who, n / 4.0, card / n, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6])


func _picture(what: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://shots/editor")
	main.get_viewport().get_texture().get_image().save_jpg("res://shots/editor/%s.jpg" % what, 0.92)


func _boss(lv: SliceLevel, who: String) -> void:
	if who.begins_with("sky"):
		await main._begin()
		await t._frames(150)
		var want: Array = SliceSurround.READY[int(who.trim_prefix("sky"))]
		t._check(lv.weather.time == want[1] and lv.weather.weather == want[2] and lv.weather.wish == want[3], "%s is there while playing" % want[0])
		await _picture(who)
		return
	if who.begins_with("plants"):
		await _speed(lv, who)
		return
	if who == "guards":
		await _guards(lv)
		return
	await main._begin()
	await t._frames(5)
	t._check(lv.boss != null and lv.boss_started and lv.boss.max_hp == 1000.0, "%s: Fight now goes straight to him, with the numbers of the level" % who)
	if lv.boss == null:
		return
	var h := lv.hero
	h.max_hp = 1e7
	var b = lv.boss
	var worst := 0.0
	var frames := 0
	var used := {}
	while frames < 4200 and is_instance_valid(b) and not b.dead:
		h.hp = 1e7
		await t._frames(10)
		frames += 10
		if not is_instance_valid(b) or b.dead:
			break
		worst = maxf(worst, Vector2(b.position.x, b.position.z - 28.0).length())
		if b.move_id != "":
			used[b.move_id] = true
		if frames == 400:
			await _picture("boss_" + who)
		if frames > 1500 and frames % 100 == 0: # first he is left to fight
			b.take_hit(99999.0, h.position)
	t._check(used.size() >= 2 and h.hp < 1e7 or used.size() >= 2, "%s attacks (%s)" % [who, ", ".join(used.keys())])
	t._check(worst < lv.plan.ring + 6.0, "%s stays in his ring (%.0f m of %.0f)" % [who, worst, lv.plan.ring])
	t._check(not is_instance_valid(b) or b.dead, "%s can be beaten" % who)
	await t._frames(200)
	t._check(lv.own_trial.beaten and lv.stage == "roam", "%s: the level goes on behind him (beaten %s, stage %s, he is %s)" % [who, lv.own_trial.beaten, lv.stage, str(b.state) if is_instance_valid(b) else "gone"])
	lv.own_trial.fight()
	await t._frames(120)
	t._check(lv.boss != null and is_instance_valid(lv.boss) and not lv.boss.dead, "%s: the fight can be begun again" % who)


func _desk() -> void:
	_wipe(DIR)
	SliceDesk.by_itself = true
	# where levels live
	var root := ProjectSettings.globalize_path("user://builder_home/")
	DirAccess.make_dir_recursive_absolute(root + "game code/slice")
	DirAccess.make_dir_recursive_absolute(root + "Build 7")
	t._check(SliceDesk.home([root + "Build 7"]) == root + "My levels/" and SliceDesk.home([root + "game code/slice/"]) == root + "My levels/", "a build and the code find the same folder")
	_wipe(root)
	# a new level: named, then saved without being asked
	SliceDesk.fresh()
	main.level.plan = SliceDesk.plan()
	var ed := SliceEditor.new()
	main.menu.close()
	main.add_child(ed)
	await t._frames(3)
	t._check(ed.panel.page == "name", "a new level asks for its name")
	ed.panel.close_page()
	ed.build()
	await t._frames(60 * 3)
	t._check(SliceDesk.id == "" and SlicePlan.list().filter(func(i): return i.begins_with("my_")).is_empty(), "a level nobody touched is not saved")
	ed.d.name = "Smoke Harbour"
	ed.place(Vector2(4, 12)) if ed.tool != "" else ed.take("jot")
	ed.place(Vector2(4, 12))
	ed.d.jots[0].says = "A tower that falls when he climbs it"
	ed.d.notebook = {"idea": "He burns the \"boats\"\nand runs", "pages": [{"title": "Music", "text": "Drums"}]}
	ed.touched(false)
	await t._frames(60 * 4)
	t._check(SliceDesk.id == "my_smoke_harbour" and not SliceDesk.changed(), "two quiet seconds after a change it is on disk (%s)" % SliceDesk.id)
	t._check(FileAccess.file_exists(DIR + "my_smoke_harbour.json"), "under its own name")
	# every stroke
	for kind in SliceShape.KINDS:
		ed.take("shape:" + kind)
		ed._stroke = [Vector2(-20, 30), Vector2(-14, 32), Vector2(-8, 33)]
		ed._end_stroke()
	ed.take("")
	t._check(ed.d.shape.size() == SliceShape.KINDS.size(), "every way of shaping the ground lays a stroke")
	ed.build()
	for i in SliceShape.KINDS.size():
		ed.undo()
	t._check(ed.d.shape.is_empty() and ed.d.jots.size() == 1, "and each is undone by itself")
	# burning trees are made once and kept
	ed.take("burning")
	ed.place(Vector2(8, 20))
	ed.build()
	ed.build()
	t._check(ed.d.burning.size() == 1 and ed.lv._tree_spots.size() > 0, "a burning tree stands through every new building")
	await _plants(ed)
	_lines(ed)
	# another name: the file follows
	ed.d.name = "Ash Harbour"
	await ed.hand_over()
	var to := SliceHandOver.path_of("my_ash_harbour")
	t._check(SliceDesk.id == "my_ash_harbour" and not FileAccess.file_exists(DIR + "my_smoke_harbour.json"), "a new name renames the file")
	var says := FileAccess.get_file_as_string(to + "summary.md")
	var book := FileAccess.get_file_as_string(to + "notebook.md")
	t._check(says.contains("A tower that falls") and says.contains("(4, 12)"), "the summary has the notes and where they are")
	t._check(book.contains("and runs") and book.contains("Drums") and book.contains("Not answered"), "the notebook is written out")
	t._check(JSON.parse_string(FileAccess.get_file_as_string(to + "level.json")) is Dictionary, "the level lies beside them")
	t._check(ed.panel.page == "handed", "and it says what to tell Claude")
	ed.panel.close_page()
	# a boss with other numbers and a wish
	ed.take("boss")
	ed.place(Vector2(0, 30))
	SliceBossPage.own(ed.d.boss).hp = 777.0
	ed.d.boss.wishes = {"1": "I want him to throw the pillars"}
	ed.done("boss")
	await ed.hand_over()
	says = FileAccess.get_file_as_string(to + "summary.md")
	t._check(says.contains("now 777") and says.contains("throw the pillars") and says.contains("phase 2"), "changed bosses and wishes are told")
	var his: Dictionary = ed.d.boss.duplicate(true)
	for w in SliceBossPage.WHO.map(func(q): return q[0]) + ["kumbhakarna", "makara"]:
		ed.d.boss.file = w
		ed.d.boss.erase("own")
		for tab in ["fight", "phase0", "phase1", "moves", "place"]:
			SliceBossPage.tab = tab
			ed.panel.show_thing()
		t._check(ed.panel._side.get_child_count() > 3, "%s has his pages" % w)
	ed.d.boss = his
	ed.done("boss")
	for i in SliceNotebook.PAGES.size() + 1:
		SliceNotebook.open_at = i
		SliceNotebook.show(ed.panel)
		await t._frames(1)
	ed.panel.close_page()
	# closed and opened again, as after a restart
	SliceDesk.close()
	SliceDesk.open("my_ash_harbour")
	var d := SliceDesk.now()
	t._check(d.notebook.idea == "He burns the \"boats\"\nand runs" and d.jots.size() == 1 and d.boss.own.hp == 777 and SliceDesk.news == "", "opened again everything is there")
	SliceDesk.close()
	var twin := SliceDesk.copy("my_ash_harbour")
	t._check(twin != "" and SlicePlan.open(twin).title == "Ash Harbour, copy" and SliceDesk.discard(twin) and not SlicePlan.exists(twin), "it can be copied, and the copy taken away")
	SliceDesk.by_itself = false
	_wipe(DIR)


## Roads and rivers along points: the bed, the ford, the slope, the plants, and an older drawn river beside them.
func _lines(ed: SliceEditor) -> void:
	var before := SliceDesk.write(ed.d)
	ed.d.shape.append({"do": "river", "wide": 4, "high": 1.8, "way": [[-30, 56], [30, 56]]})
	ed.d.shape.append({"do": "cliff", "wide": 7, "high": 5, "way": [[24, 46], [24, 40]]})
	ed.d.lines = [{"do": "river", "wide": 8.0, "deep": 2.0, "way": [[-34, 22, 100], [0, 18, 100], [34, 24, 200]]},
		{"do": "stone", "wide": 5.0, "way": [[-6, 4, 100], [-4, 30, 100], [4, 44, 100], [36, 43, 100]]}]
	ed.d.plants = [{"mix": "jungle", "all": true, "wide": 7.0, "thick": 150.0, "seed": 3, "way": [[0, 0]]}]
	var ms := Time.get_ticks_msec()
	ed.build()
	print("    a road and a river are built in %d ms" % (Time.get_ticks_msec() - ms))
	var w := ed.lv.world
	t._check(w.height(14, 18.6) < SliceWorld.WATER - 1.0 and w.height(20, 56) < SliceWorld.WATER - 1.0, "the river has its bed, and one drawn by hand still has its own (%.1f %.1f %.1f)" % [w.height(14, 18.6), w.height(20, 56), SliceWorld.WATER])
	var f := SliceLines.field(ed.d.lines[1])
	var steep := 0.0
	var deepest := INF
	for i in range(1, f.pts.size()):
		var a := Vector2(f.pts[i - 1].x, f.pts[i - 1].y)
		var b := Vector2(f.pts[i].x, f.pts[i].y)
		steep = maxf(steep, absf(w.height(a.x, a.y) - w.height(b.x, b.y)) / a.distance_to(b))
		deepest = minf(deepest, w.height(b.x, b.y))
	t._check(steep < 0.75, "a road can be walked everywhere, also up a cliff (steepest %.2f)" % steep)
	t._check(deepest > SliceWorld.WATER - 0.7, "and crosses the river by a ford (%.2f under the water)" % (SliceWorld.WATER - deepest))
	t._check(ed.lv.tree_kinds.all(func(q): return ed.lv.plan.trail_dist(Vector2(q[1], q[2])) > 0.0 and SliceLines.gap_at(SliceLines.field(ed.d.lines[0]), Vector2(q[1], q[2])) > 0.0), "no tree stands on the road or in the river")
	ed.refresh()
	t._check("Stone road" in SliceHandOver.summary(ed, {}) and "River" in SliceHandOver.summary(ed, {}), "both are in the summary for Claude")
	ed.d.shape.resize(ed.d.shape.size() - 2)
	ed.d.lines = []
	ed.d.plants = []
	t._check(SliceDesk.write(ed.d) == before, "and nothing is left behind")
	ed.done("")
	ed.build()


## Painted plants: they stay where they are, keep off what matters, and another stroke changes only its own place.
func _plants(ed: SliceEditor) -> void:
	var grew := func() -> Array:
		ed.build()
		return ed.lv.tree_kinds.map(func(q): return "%s %.2f %.2f" % q)
	var was: Array = grew.call()
	ed.take("plants:jungle")
	t._check(ed.panel._side.get_child_count() > 6, "the brush has its settings")
	ed._stroke = [Vector2(14, 34), Vector2(24, 38)]
	ed._end_stroke()
	t._check(ed.tool == "plants:jungle" and ed.d.plants.size() == 1, "a stroke is painted and the brush stays in the hand")
	ed.d.plants[0].seed = 7 # the hand draws a new one each time
	var one: Array = grew.call()
	t._check(one.size() > was.size() + 2 and one == grew.call(), "trees grow there, the same ones each time (%d)" % (one.size() - was.size()))
	ed.take("plants:mango")
	ed._stroke = [Vector2(-14, 50), Vector2(10, 52)]
	ed._end_stroke()
	var two: Array = grew.call()
	t._check(two.size() > one.size() and one.all(func(q): return q in two), "painting elsewhere moves none of them")
	ed.fill("jungle")
	var ms := Time.get_ticks_msec()
	var all: Array = grew.call()
	print("    the whole land grown over is built in %d ms, %d trees" % [Time.get_ticks_msec() - ms, all.size()])
	var bad := []
	for q in ed.lv.tree_kinds.slice(was.size()):
		var p := Vector2(q[1], q[2])
		if ed.lv.shape_dist(p) < 0.3 or ed.lv.world.grad(p.x, p.y).length() > 0.9 or ed.lv.world.height(p.x, p.y) < SliceWorld.WATER or p.length() < 3.0 or p.distance_to(Vector2(ed.d.jots[0].at[0], ed.d.jots[0].at[1])) < 0.0:
			bad.append(q)
	t._check(all.size() > 25 and bad.is_empty(), "the whole land is filled, but no path, slope, water or start %s" % str(bad))
	ed.d.plants[0].seed += 1
	t._check(grew.call() != all, "it can be grown differently")
	ed.take("plants:clear")
	ed._stroke = [Vector2(14, 34), Vector2(24, 38)]
	ed._end_stroke()
	grew.call()
	t._check(not ed.lv.tree_kinds.slice(was.size()).any(func(q): return Vector2(q[1], q[2]).distance_to(Vector2(19, 36)) < 4.0), "what is cleared stays clear")
	ed.take("")
	ed.d.plants.clear()
	ed.done("")
	t._check(grew.call() == was, "and without paint the land is as before")


func _wipe(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	for f in DirAccess.get_directories_at(dir):
		_wipe(dir.path_join(f))
	DirAccess.remove_absolute(dir)
