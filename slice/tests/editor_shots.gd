extends Node
## Pictures of the level editor at work, in shots/editor.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-editor [only=whole,step,...] [level=mango_groves] [size=1600x900]

var main: Node
var ed: SliceEditor
var _only: Array = []


func _ready() -> void:
	main = get_parent()
	var id := "mango_groves"
	get_window().mode = Window.MODE_WINDOWED
	get_window().size = Vector2i(1600, 900)
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			_only = a.substr(5).split(",")
		if a.begins_with("level="):
			id = a.substr(6)
		if a.begins_with("size="):
			get_window().size = Vector2i(int(a.substr(5).get_slice("x", 0)), int(a.get_slice("x", 1)))
	DirAccess.make_dir_recursive_absolute("res://shots/editor")
	SlicePlan.dir = "user://test_levels/"
	if _wants("menu"):
		main.menu.levels(main.menu.title)
		await _shot("menu")
	SliceDesk.open(id)
	ed = SliceEditor.new()
	main.menu.close()
	main.add_child(ed)
	await get_tree().process_frame
	ed.build()
	if _wants("whole"):
		ed._want_far = 120.0
		ed.focus = Vector2(0, 40)
		await _shot("whole")
	if _wants("sky"):
		ed.lv.weather.show_now("night", "clear")
		ed.focus = Vector2(2, 74)
		ed._want_far = 46.0
		ed.choose(null)
		await get_tree().process_frame
		ed.panel._scroll.scroll_vertical = 900
		await _shot("sky")
	if _wants("land"):
		_pick("hills/2")
		ed._want_far = 45.0
		ed.panel.unfold("Single plants")
		await _shot("land")
	if _wants("step"):
		_pick("tasks/1")
		ed.focus = Vector2(-2, 36)
		ed._want_far = 60.0
		ed.panel.unfold("Story steps")
		await _shot("step")
	if _wants("place"):
		ed.panel.unfold("Village")
		ed._want_far = 34.0
		ed.focus = Vector2(0, 80)
		ed.choose(null)
		ed.take("building:hut")
		await _shot("place")
		ed.take("")
	if _wants("checks"):
		ed.d.tasks[1].path[3] = [200.0, 20.0]
		ed.d.tasks[4].secs = 9.0
		ed.done("")
		ed.panel.checks()
		await _shot("checks")
		ed.panel.close_page()
	if _wants("four"): # Level Builder 4: puzzle pieces with their links, camera areas, the look through one
		SliceDesk.fresh()
		ed.d = SliceDesk.now()
		var own := {}
		for q in [["plate", -9, 14], ["plate", 2, 14], ["lever", 9, 14], ["mirror", -13, 26], ["sunstone", 12, 27], ["spring", 5, 27], ["pillar", -6, 29], ["mill", 16, 36], ["gate", -4, 19], ["door", 6, 20], ["veil", -12, 34], ["smoke", 2, 38],
			["block", -8, 47], ["block", -1, 47], ["block", 6, 47], ["chest", 12, 20], ["sign", -14, 14], ["fire:campfire", 13, 14], ["fire:torch", -16, 20], ["fire:basket", 16, 22]]:
			var k := SliceThings.add(ed.d, "piece:" + q[0], Vector2(q[1], q[2]))
			own[q[0] + str(q[1])] = ed.d.pieces[int(k.get_slice("/", 1))]
		own["plate-9"].opens = [own["gate-4"].id]
		own["plate2"].opens = [own["gate-4"].id]
		own["lever9"].opens = [own["door6"].id, own["chest12"].id]
		own["sunstone12"].opens = [own["spring5"].id]
		own["block-1"].up = 1.6
		own["block6"].high = 3.2
		SliceThings.add(ed.d, "foe:warrior", Vector2(6, 44))
		SliceThings.add(ed.d, "view:side", Vector2(0, 47))
		ed.d.views[0].yaw = 0.0
		ed.d.trail.append([0, 10, 0, 50, 18.0])
		ed.done("")
		ed.build()
		ed.focus = Vector2(0, 26)
		ed._want_far = 58.0
		ed.panel.close_page()
		ed.panel.unfold("Puzzle pieces")
		for x in ed.things:
			if x.key == "pieces/2":
				ed.choose(x)
		await _shot("four_pieces")
		ed.choose(null)
		ed.focus = Vector2(0, 22)
		ed._want_far = 30.0
		await _shot("four_near")
		ed.look_through(ed.d.views[0])
		await _shot("four_side")
		ed.look_through({})
	if _wants("three"): # Level Builder 3: nothing chosen, many chosen with the menu, what waits, the history
		SliceDesk.fresh()
		ed.d = SliceDesk.now()
		for x in [-8, -4, 0, 4]:
			SliceThings.add(ed.d, "foe:warrior" if x != 4 else "foe:archer", Vector2(x, 16 + absi(x) * 0.5))
			SliceDesk.remember(ed.d)
		SliceThings.add(ed.d, "building:hut", Vector2(12, 24))
		ed.done("")
		ed.build()
		ed.focus = Vector2(0, 14)
		ed._want_far = 60.0
		await _shot("three_calm")
		ed.choose(ed.things.filter(func(q): return q.key == "camps/0/guards/0")[0])
		ed.pick(ed.alike(ed.chosen, "camp").map(func(q): return q.key))
		ed.panel.unfold("Rakshasas")
		ed._want_far = 32.0
		await _shot("three_many")
		ed.panel.menu_for(ed.chosen, ed._on_board(ed.chosen.at()))
		await _shot("three_menu")
		ed.panel._menu.hide()
		for q in [["shape:raise", [[-16, 8], [-10, 10]]], ["shape:smooth", [[-18, 18], [-10, 20]]]]:
			SliceThings.add(ed.d, q[0], Vector2.ZERO)
			ed.d.shape.back().way = q[1]
			SliceDesk.remember(ed.d)
		ed.d.lines = [{"do": "stone", "wide": 5.0, "way": [[2, 0, 100], [6, 10, 100], [14, 14, 100]]}]
		SliceDesk.remember(ed.d)
		SliceThings.add(ed.d, "building:house_a", Vector2(14, 6))
		ed.done("buildings/1")
		SliceDesk.card = true
		ed._want_far = 45.0
		await _shot("three_waits")
		SliceDesk.card = false
		ed.let_go()
		ed.focus = Vector2(0, 40)
		ed._want_far = 150.0
		await _shot("three_edge")
		ed.panel.history()
		await _shot("three_history")
		ed.panel.close_page()
		ed.look_at_sky(false)
		await _shot("three_level")
	if _wants("shape"):
		SliceDesk.fresh()
		ed.d = SliceDesk.now()
		SliceThings.add(ed.d, "foe:warrior", Vector2(-6, 12))
		SliceThings.add(ed.d, "foe:archer", Vector2(8, 16))
		SliceThings.add(ed.d, "friend:rama", Vector2(-3, 5))
		SliceThings.add(ed.d, "jot", Vector2(2, 9))
		ed.d.jots[0].says = "A bridge that breaks behind him"
		ed.d.shape = [{"do": "river", "wide": 4, "high": 1.8, "way": [[-38, 24], [0, 26], [38, 24]]}, {"do": "cliff", "wide": 7, "high": 6, "way": [[-30, 12], [-22, 4]]}, {"do": "gorge", "wide": 4, "high": 7, "way": [[20, -4], [22, 12]]}]
		ed.done("camps/0/guards/0")
		var ms := Time.get_ticks_msec()
		ed.build()
		print("built in ", Time.get_ticks_msec() - ms, " ms")
		ed.focus = Vector2(0, 12)
		ed._want_far = 52.0
		ed.panel.unfold("Shape and smooth")
		await _shot("shape")
		SliceDesk.card = false
		ed.focus = Vector2(-1, 8)
		ed._want_far = 17.0
		ed.panel.unfold("Rakshasas")
		await _shot("near")
		SliceThings.add(ed.d, "boss", Vector2(0, 40))
		ed.done("boss")
		ed.focus = Vector2(0, 40)
		SliceDesk.card = false
		SliceBossPage.tab = "phase1"
		ed.panel.show_thing()
		await _shot("boss")
	if _wants("plants"):
		SliceDesk.fresh()
		SliceDesk.card = false
		ed.d = SliceDesk.now()
		ed.d.shape = [{"do": "river", "wide": 4, "high": 1.8, "way": [[-38, 24], [0, 26], [38, 24]]}]
		for q in [["jungle", [[-26, 2], [-20, 14]]], ["river", [[-36, 33], [-10, 35]]], ["mango", [[20, 4], [28, 14]]], ["open", [[14, 40], [30, 46]]], ["light", [[-20, 48], [0, 54]]]]:
			SliceThings.add(ed.d, "plants:" + q[0], Vector2.ZERO)
			ed.d.plants.back().way = q[1]
			ed.d.plants.back().seed = 7
			ed.d.plants.back().wide = 9.0
		ed.done("")
		ed.build()
		ed.take("plants:mango")
		ed.panel.unfold("Paint plants")
		ed.focus = Vector2(0, 26)
		ed._want_far = 95.0
		await _shot("plants")
		ed.focus = Vector2(20, 8)
		ed._want_far = 30.0
		await _shot("plants_near")
		ed.take("plants:jungle")
		ed.fill("jungle")
		for i in 2:
			var ms := Time.get_ticks_msec()
			ed.build()
			print("filled land built in ", Time.get_ticks_msec() - ms, " ms")
		ed.focus = Vector2(0, 26)
		ed._want_far = 95.0
		await _shot("plants_all")
		ed.take("")
	if _wants("lines"):
		SliceDesk.fresh()
		SliceDesk.card = false
		ed.d = SliceDesk.now()
		ed.d.trail = []
		ed.d.lines = [{"do": "river", "wide": 9.0, "deep": 1.8, "way": [[-40, 14, 100], [-14, 24, 100], [6, 14, 100], [40, 26, 160]]},
			{"do": "stone", "wide": 5.0, "way": [[0, -6, 100], [-8, 12, 100], [2, 34, 100], [22, 44, 100]]}, {"do": "path", "wide": 4.0, "way": [[2, 34, 100], [-14, 40, 100], [-26, 56, 100]]}]
		ed.d.plants = [{"mix": "light", "all": true, "wide": 7.0, "thick": 100.0, "seed": 3, "way": [[0, 0]]}]
		ed.done("")
		ed.build()
		ed.panel.unfold("Roads")
		ed.focus = Vector2(0, 24)
		ed._want_far = 85.0
		ed.choose(ed.things.filter(func(q): return q.key == "lines/0/2")[0])
		await _shot("lines")
		ed.choose(ed.things.filter(func(q): return q.key == "lines/1/1")[0])
		ed.focus = Vector2(-6, 18)
		ed._want_far = 26.0
		await _shot("lines_near")
	if _wants("surround"):
		SliceDesk.fresh()
		SliceDesk.card = false
		ed.d = SliceDesk.now()
		ed.d.plants = [{"mix": "light", "all": true, "wide": 7.0, "thick": 100.0, "seed": 3, "way": [[0, 0]]}]
		ed.focus = Vector2(0, 14)
		ed._want_far = 34.0
		for q in SliceSurround.READY:
			SliceSurround.take(ed.d, q)
			ed.done("")
			ed.build()
			ed.look_at_sky(true)
			for i in 90:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/editor/sky_%s.jpg" % q[0].to_snake_case(), 0.92)
		SliceSurround.take(ed.d, SliceSurround.READY[0])
		ed.look_at_sky(false)
	if _wants("notebook"):
		ed.d.notebook = {"idea": "Angada sails up a jungle river with Vayu's wind while rakshasas hunt him from the banks.", "feeling": "Free at first, then hunted, then proud."}
		SliceNotebook.show(ed.panel)
		await _shot("notebook")
		ed.panel.close_page()
	if _wants("cave"): # a cliff with a way into it
		ed.d = SliceDesk.full({"name": "My cave", "land": {"middle": [0, 26], "half": [40, 46]}, "start": [0, 0], "trail": [[0, -2, 0, 20, 4], [0, 20, 0, 20, 7]],
			"shape": [{"do": "cliff", "wide": 9, "high": 9, "way": [[-24, 40], [-12, 38], [0, 40], [12, 38], [24, 40]]}], "buildings": [["cave", 0, 31, PI, 1.0]], "jots": [{"at": [6, 18], "says": "Bats fly out when he comes near"}]})
		ed.done("")
		ed.build()
		ed.focus = Vector2(0, 26)
		ed._want_far = 42.0
		ed.panel.unfold("Caves")
		await _shot("cave")
		ed.panel.name_it()
		await _shot("name")
		ed.panel.close_page()
		SliceDesk.by_itself = true
		await ed.hand_over()
		await _shot("handed")
		ed.panel.close_page()
	if _wants("help"):
		ed.panel.help()
		await _shot("help")
		ed.panel.close_page()
	if _wants("grown"):
		SliceLevel.quality = 1
		ed.choose(null)
		ed.focus = Vector2(0, 26)
		ed._want_far = 60.0
		await ed.grow(true)
		await _shot("grown")
	SliceDesk.close()
	get_tree().quit()


func _wants(what: String) -> bool:
	return _only.is_empty() or what in _only


func _pick(key: String) -> void:
	for t in ed.things:
		if t.key == key:
			ed.choose(t)
			ed.find()


func _shot(what: String) -> void:
	RenderingServer.render_loop_enabled = false
	for i in 40: # the camera comes to rest
		await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
	for i in 2:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/editor/%s.jpg" % what, 0.92)
	print("editor picture: ", what)
