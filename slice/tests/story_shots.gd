extends "res://slice/tests/ui_shots.gd"
## Pictures of the story: talks, films, leaves.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-story scene=opening,ending,leaf,leaves,meet,shrinetalk,freedtalk,gatetalk,bundle [quick] [size=1600x900]
## opening, ending, leaf and leaves draw no land and take seconds.


func _ready() -> void:
	super()
	step = 9999 # only the pictures are drawn, not the frames between


func _snap(what: String) -> void:
	if "tell" in OS.get_cmdline_user_args():
		return print("snap ", what, "   talk: ", lv.story.talk.get("id", "-"), "   live: ", lv._live_demons())
	RenderingServer.render_loop_enabled = true
	get_viewport().disable_3d = false
	await get_tree().process_frame # the first one brings the sky, fog and shadows up to date
	await super(what)


func _film_of(name_: String) -> void:
	var main := get_parent()
	get_viewport().disable_3d = true
	main.hud.set_play_visible(false)
	main.film.play(lv.story.film(name_))
	for i in main.film.panels.size():
		await _still(1.0)
		await _snap("%s_%d_a" % [name_, i])
		main.film.t += main.film._stay() - 1.4
		main.film._pages[-1].t = main.film.t
		await _still(0.1)
		await _snap("%s_%d_b" % [name_, i])
		main.film._turn()
	await _still(1.2)
	get_viewport().disable_3d = false


func _opening() -> void:
	await _film_of("opening")


func _ending() -> void:
	lv.missions[0].done = true
	await _film_of("ending")


func _leaf() -> void:
	get_viewport().disable_3d = true
	for id in ["vanaras", "jatayu", "jewels", "shuka", "angada", "vali", "grove", "eight", "scouts", "name", "mercy", "trees"]:
		await _page(func(): _menu().leaf(id), "leaf_" + id)


func _leaves() -> void:
	get_viewport().disable_3d = true
	for id in ["vanaras", "vali", "jewels"]:
		lv.story.earn(id, false)
	await _page(func(): _menu().leaves(_menu().title), "leaves")
	await _page(func(): _menu().title(), "title")
	await _page(func(): _menu().pause(), "pause")


func _talk(id: String, at: Vector3, nth := 0) -> void:
	h.mover._go("ground")
	h.mover.floor_kind = "land"
	await _at(at)
	h.position = at
	lv.snap_camera()
	h.facing = PI * 0.25
	await _wait(2.2)
	await _snap(id + "_before")
	var talks: Array = lv.story.d.talks.filter(func(t): return t.id == id)
	lv.story._start(talks[nth])
	await _wait(1.0)
	for i in lv.story.talk.lines.size():
		lv.story.box.write_all()
		if i < 4:
			await _wait(0.5)
			lv.story.box.write_all()
			await _snap("%s_%d" % [id, i])
		lv.story._next()
	await _wait(1.6)
	await _snap(id + "_after")


func _meet() -> void:
	await _talk("meet", Vector3(0.2, 0, 1.9))


func _shrinetalk() -> void:
	lv.story.said.append("meet")
	await _talk("shrine", Vector3(3.6, 0, 50.0))


func _freedtalk() -> void:
	lv.story.said.append("meet")
	lv.missions[0].recall({"entered": true, "done": true, "free": [0, 1, 2]})
	await _talk("freed", Vector3(-19.5, 0, 53.8))


func _gatetalk() -> void:
	lv.story.said.append_array(["meet", "freed"])
	lv.missions[0].recall({"entered": true, "done": true, "free": [0, 1, 2]})
	lv.camps_broken.append("a2")
	for d in lv.demons.duplicate(): # their camp has fallen
		if d.group == "a2":
			lv.demons.erase(d)
			d.queue_free()
	await _talk("gate", Vector3(-2.2, 0, 97.0))


func _bundle() -> void:
	for l in lv.story.d.leaves:
		await _at(Vector3(l.at[0] + 1.3, 0, l.at[1] - 1.1))
		lv.snap_camera()
		await _wait(0.6)
		await _snap("bundle_" + l.card)


## Where can two people stand and talk? Prints flat, open places that no guard
## sees: godot --headless --fixed-fps 24 -- --slice-story scene=spots box=x0,z0,x1,z1
func _spots() -> void:
	var box := [-26.0, 44.0, 12.0, 66.0]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("box="):
			box = Array(a.substr(4).split(",")).map(func(s): return float(s))
	var eyes := []
	for d in lv.demons:
		for p in [d.position] + d.beat:
			eyes.append([p, SliceSenses.KINDS[d.kind].far])
	var good := []
	for x in range(int(box[0]), int(box[2]) + 1):
		for z in range(int(box[1]), int(box[3]) + 1):
			var p := Vector3(x, lv.height_at(x, z), z)
			var bad := 0.0
			var room := INF
			for e in eyes:
				room = minf(room, (Vector2(x, z) - Vector2(e[0].x, e[0].z)).length() - e[1])
			if room < 1.0 or lv.world.pond_at(x, z) > -0.8:
				continue
			for i in 24:
				var q := p + Vector3.BACK.rotated(Vector3.UP, i * TAU / 8.0) * (1.0 + i / 8)
				q.y = lv.height_at(q.x, q.z)
				bad += absf(q.y - p.y) * 0.5
				if lv.world.in_stone(q + Vector3(0, 0.8, 0)) or lv.world.solid(q + Vector3(0, 0.8, 0)):
					bad += 2.0
				if lv.world.cover_at(q.x, q.z):
					bad += 0.6
				if absf(float(lv.world.floor_at(q + Vector3(0, 1.0, 0), 1.0).y) - q.y) > 0.25:
					bad += 2.0
			good.append([bad, x, z, room])
	good.sort_custom(func(a, b): return a[0] < b[0])
	for g in good.slice(0, 14):
		print("SPOT %d, %d   bad %.1f   %.1f m out of sight" % [g[1], g[2], g[0], g[3]])


## Any talk of any level, a picture twice a second: scene=heard level=c1_16_directions talk=ring at=0,0 [after=race]
func _heard() -> void:
	var o := {}
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	var at := Vector3(float(o.at.get_slice(",", 0)), 0, float(o.at.get_slice(",", 1)))
	if o.has("after"):
		for m in lv.missions:
			if m.d.id == o.after:
				m.recall({"entered": true, "done": true})
	at.y = lv.height_at(at.x, at.z)
	h.mover._go("ground")
	h.mover.floor_kind = "land"
	await _at(at)
	h.position = at
	lv.snap_camera()
	await _wait(2.2)
	lv.story._start(lv.story.d.talks.filter(func(t): return t.id == o.talk)[0])
	await _wait(1.0)
	var i := 0
	while not lv.story.talk.is_empty() and i < 40:
		if lv.story._pick >= 0 or lv.story._line_t > 3.0:
			lv.story._pick = -1
			lv.story._next()
		await _wait(0.6)
		await _snap("%s_%02d" % [o.talk, i])
		i += 1
