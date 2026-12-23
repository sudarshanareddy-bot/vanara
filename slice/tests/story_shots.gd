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
	for id in ["vanaras", "jatayu", "jewels", "shuka", "angada", "vali", "grove", "eight", "scouts"]:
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
	await _talk("freed", Vector3(-15.6, 0, 54.2))


func _gatetalk() -> void:
	lv.story.said.append_array(["meet", "freed"])
	lv.missions[0].recall({"entered": true, "done": true, "free": [0, 1, 2]})
	lv.camps_broken.append("a2")
	for d in lv.demons.duplicate(): # their camp has fallen
		if d.group == "a2":
			lv.demons.erase(d)
			d.queue_free()
	await _talk("gate", Vector3(-2.2, 0, 83.0))


func _bundle() -> void:
	for l in lv.story.d.leaves:
		await _at(Vector3(l.at[0] - 1.0, 0, l.at[1] - 0.8))
		lv.snap_camera()
		await _wait(0.6)
		await _snap("bundle_" + l.card)
