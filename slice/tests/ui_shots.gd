extends "res://slice/tests/fight_shots.gd"
## Pictures of every screen, sign and hint, as the player sees them.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-ui scene=title,journey,settings,moves,credits,pause,end,wheel,signs,play,fight,sneak,shrine [quick] [pad|ps] [text=1.3] [clean|over] [size=1600x900]
## Saved in shots/moves/<scene>/. "quick" thins the jungle far away.


## "clean": the land alone, saved in shots/bg/. "over": draw no land at all, but
## lay that picture behind the signs, which takes seconds instead of minutes.
var over: TextureRect


func _ready() -> void:
	step = 1000
	DirAccess.make_dir_recursive_absolute("res://shots/bg")
	if "over" in OS.get_cmdline_user_args():
		get_viewport().disable_3d = true
		var back := CanvasLayer.new()
		back.layer = -10
		over = TextureRect.new()
		over.set_anchors_preset(Control.PRESET_FULL_RECT)
		back.add_child(over)
		add_child(back)
	super()
	if "pad" in OS.get_cmdline_user_args() or "ps" in OS.get_cmdline_user_args():
		SliceKeys.pad = true
		if "ps" in OS.get_cmdline_user_args():
			SliceKeys.style = "ps"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("text="):
			get_window().content_scale_factor = float(a.substr(5))


func _snap(what: String) -> void:
	var clean := "clean" in OS.get_cmdline_user_args()
	var file := "res://shots/bg/%s_%s.png" % [folder, what]
	if over and not FileAccess.file_exists(file):
		file = "res://shots/bg/play_play.png"
	if clean:
		for c in get_parent().get_children():
			if c is CanvasLayer:
				c.hide()
	if over and FileAccess.file_exists(file):
		over.texture = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(file)))
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if clean:
		get_viewport().get_texture().get_image().save_png(file)
		print("clean ", file)
		return
	var im := get_viewport().get_texture().get_image()
	im.save_png("res://shots/moves/%s/%s.png" % [folder, what])
	print("snap ", folder, "/", what)


func _still(secs: float) -> void:
	for i in int(secs * 24.0):
		await get_tree().process_frame


func _page(call_: Callable, what: String, secs := 0.6) -> void:
	lv.mode = "title"
	get_parent().hud.set_play_visible(false)
	call_.call()
	await _still(secs)
	await _snap(what)
	get_parent().menu.close()
	lv.mode = "play"
	get_parent().hud.set_play_visible(true)


func _menu() -> SliceMenu:
	return get_parent().menu


func _title() -> void:
	await _page(func(): _menu().title(), "title")


func _more() -> void:
	await _page(func(): _menu().more(_menu().title), "more")


func _settings() -> void:
	for i in ([4] if "controller" in OS.get_cmdline_user_args() else [0, 1, 2, 3, 4]):
		await _page(func(): _menu().settings(_menu().title, i), "settings%d" % i)


func _moves() -> void:
	await _page(func(): _menu().moves(_menu().title), "moves")


func _journey() -> void:
	for a in OS.get_cmdline_user_args(): # chapter=5,8 has only those
		if a.begins_with("chapter="):
			for n in a.trim_prefix("chapter=").split(","):
				await _page(func(): _menu().journey(int(n)), "journey" + n, 3.0)
			return
	await _page(func(): _menu().journey(), "journey", 3.0)
	await _page(func(): _menu().journey(5), "journey5", 3.0)


func _credits() -> void:
	await _page(func(): _menu().credits(_menu().title), "credits")


func _pause() -> void:
	await _spot()
	await _page(func(): _menu().pause(), "pause")


## The ways to play: nothing learned yet, and in the middle of it.
func _ways() -> void:
	var st: SliceStyles = lv.styles
	st.d = SliceStyles.SHAPE.duplicate(true)
	st.d.points = 40
	st.d.flowers = 1
	await _page(func(): _menu().ways(Callable()), "ways0")
	st.d.points = 200
	st.d.flowers = 3
	st.d.known = ["v_whirl", "v_answer", "d_release", "d_three", "d_vine", "b_lights"]
	await _page(func(): _menu().ways(Callable(), "b_answer"), "ways1")
	await _page(func(): _menu().ways(Callable(), "v_whirl"), "ways2")


func _end() -> void:
	await _page(func(): _menu().finished({"time": 754.0, "kills": 17, "deaths": 2}), "end")


func _wheel() -> void:
	await _spot()
	var w: SliceWheel = get_parent().hud.wheel
	w.open = true
	w.pick = 1
	w._down = true
	Input.action_press("s_wheel")
	await _still(0.5)
	await _snap("wheel")
	Input.action_release("s_wheel")
	await _still(0.3)


## Every sign at once: the boss bar, words spoken, a story card, a toast, a hint.
func _signs() -> void:
	await _spot(lv.ground(lv.plan.lamp("shrine").at) + Vector3(-2, 0, -2))
	var hud: SliceHud = get_parent().hud
	h.hp = 26.0
	h.bhakti = 75.0
	h.salves = 2
	h.weapon = "spear"
	h.charge = 0.7
	hud.boss_bar("VIKATA", 0.62, false)
	hud.say("Vanara scout", "Prince! The others are held by the river. Go softly, there is a drum.", 9.0)
	hud.toast("Camp broken. Vikata will have fewer fighters to call")
	await _still(0.4)
	await _snap("signs")
	hud.boss_bar("", -1.0, false)
	hud._say_t = 0.0
	hud._toast.modulate.a = 0.0
	hud.story_box.visible = true
	hud.story("Prologue", "Fire in the Sacred Grove", "The sacred grove of lamps is burning. Shuka, Ravana's spy, has led rakshasas into Kishkindha, the kingdom of the vanaras.")
	await _still(1.2)
	await _snap("story")
	hud.story_box.modulate.a = 0.0
	hud._story_tw.kill()
	hud.death()
	await _still(1.2)
	await _snap("death")
	hud.revive()
	h.hp = 100.0


func _play() -> void:
	await _spot()
	await _wait(1.0)
	await _snap("play")


## A small card beside a goal that is too long for one row.
func _card() -> void:
	await _spot()
	await _still(1.0)
	var hud: SliceHud = get_parent().hud
	lv.process_mode = Node.PROCESS_MODE_DISABLED # nobody calls to him, and the goals stay as they are
	hud._say_t = 0.0
	hud._clear_toast()
	hud._toast_next = ""
	hud.story_box.visible = true
	hud._note_now = ["a small card, so the goals stay up"]
	hud.story("A new power", "Rama Nama shield", "Hold R and say the name of Rama. No blow and no arrow can reach you while it lasts", 6.0, false, true)
	for o in lv.objectives.list:
		o.goal = "Bring Vibhishana to the place where she fell"
	await _still(1.2)
	await _snap("card")
	lv.process_mode = Node.PROCESS_MODE_INHERIT


func _fight() -> void:
	await _spot()
	h.hp = 62.0
	_foe(Vector3(2.2, 0, 5.2))
	_foe(Vector3(0.6, 0, 5.8))
	await _press("s_attack", 2)
	await _wait(0.3)
	await _snap("fight")


func _shrine() -> void:
	await _spot(lv.ground(lv.plan.lamp("shrine").at) + Vector3(-2, 0, -2))
	await _wait(0.6)
	await _snap("shrine")


func _sneak() -> void:
	_clear()
	lv.trail.clear()
	h.mover._go("ground")
	h.mover.floor_kind = "land"
	await _at(Vector3(-3.0, 0, 2.4))
	h.crouching = true
	var d := lv._spawn("grunt", Vector3(1.5, 0, 7.5), "film", false)
	d.looks = [PI + 0.8]
	d.stand_guard()
	await _wait(0.8)
	await _snap("sneak")


## Places from which the title could be seen.
func _views() -> void:
	lv.mode = "still"
	lv.set_process(false)
	get_parent().hud.hide()
	h.visible = true
	var list := [ # camera, looks at, hero, his turn
		[Vector3(-3.5, 1.3, -4.5), Vector3(-1.0, 1.7, 3.0), Vector3(-3.6, 0, 0.6), 3.5],
		[Vector3(12.0, 2.2, 38.0), Vector3(12.0, 5.0, 52.0), Vector3(9.6, 0, 43.0), 3.4],
		[Vector3(4.0, 1.4, 42.0), Vector3(13.0, 4.5, 56.0), Vector3(5.6, 0, 46.8), 3.6],
		[Vector3(12.0, 1.6, 16.0), Vector3(22.0, 3.5, 27.0), Vector3(13.6, 0, 20.4), 3.6],
		[Vector3(-8.0, 1.5, 44.0), Vector3(-18.0, 2.6, 50.0), Vector3(-11.6, 0, 44.6), 1.6],
		[Vector3(6.0, 1.3, 6.0), Vector3(-6.0, 3.0, -4.0), Vector3(1.0, 0, 3.2), 0.9],
	]
	for i in list.size():
		var q: Array = list[i]
		h.position = Vector3(q[2].x, lv.height_at(q[2].x, q[2].z), q[2].z)
		h.mover.place(h.position)
		h.facing = q[3]
		for k in 8:
			h.tick(0.04)
			h.facing = q[3]
		lv.cam.global_position = q[0] + Vector3(0, lv.height_at(q[0].x, q[0].z), 0)
		lv.cam.look_at(q[1] + Vector3(0, lv.height_at(q[1].x, q[1].z), 0))
		lv.cam.fov = 48.0
		await _snap("v%d" % i)


## A minute of learning by doing, for a film: every=2 clip size=960x540
func _demo() -> void:
	_clear()
	SliceCoach.learned.clear()
	SliceKeys.pad = "pad" in OS.get_cmdline_user_args()
	await _spot(Vector3(-1, 0, 0))
	await _wait(1.6)
	await _hold(Vector3(0.7, 0, 0.7), 1.5)
	await _wait(1.6)
	await _press("s_jump", 3)
	await _wait(0.25)
	await _press("s_jump", 3)
	await _wait(1.3)
	_foe(h.position + Vector3(2.0, 0, 2.6), 90.0)
	_foe(h.position + Vector3(0.2, 0, 3.4), 90.0)
	await _wait(1.3)
	for i in 4:
		await _press("s_attack", 2)
		await _wait(0.24)
	await _wait(0.9)
	_send("s_wheel", true)
	var w: SliceWheel = get_parent().hud.wheel
	for i in 40:
		if i > 12:
			w._point = (w._way(1) * 80.0).lerp(Vector2.ZERO, maxf(0.0, 1.0 - (i - 12) / 8.0))
		await _frame(Vector3.ZERO)
	_send("s_wheel", false)
	await _wait(0.5)
	await _press("s_heavy", 14)
	await _wait(1.6)


func _send(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


## A journey to go on with: the title, the question, the Journey page.
func _saves() -> void:
	SliceSave.data = JSON.parse_string(FileAccess.get_file_as_string("res://slice/tests/saves/format1.json"))
	SliceSave.data.levels.prologue.merge({"done": 1.0, "best": 754.0, "lamps": ["edge", "shrine"]}, true)
	var going := lv.progress.going
	lv.progress.going = false
	await _page(func(): _menu().title(), "title")
	await _page(func():
		_menu().title()
		_menu().anew("start"), "anew")
	await _page(func(): _menu().journey(), "journey")
	SliceSave.data.levels["c5_65_court"] = {"done": 1.0, "best": 611.0, "falls": 0.0, "lamps": []}
	await _page(func(): _menu().journey(5), "journey5")
	await _page(func(): _menu().anew("start", "c1_08_duel"), "anew_other")
	SliceSave.data.run = {}
	await _page(func(): _menu().journey(), "journey_after")
	await _page(func(): _menu().title(), "title_after")
	lv.progress.going = going


## The two small lamp shrines and the great one, dark and lit, with the sign that it is saved.
func _lamps() -> void:
	for id in ["edge", "smoke", "shrine"] if not "small" in OS.get_cmdline_user_args() else ["edge", "smoke"]:
		var l := lv.progress.lamp(id)
		await _spot(l.at)
		h.hp = 50.0
		await _still(0.3)
		await _snap(id + "_dark")
		l.kindle()
		await _still(1.0)
		await _snap(id + "_lit")


## Where to go: the list, the marks, the small map and the large one.
func _goals() -> void:
	SliceCoach.learned.clear()
	for d in lv.demons:
		if is_instance_valid(d):
			d.set_process(false)
	h.input_enabled = false
	lv.story.said.append("meet")
	for q in [["camp", Vector3(-1, 0, 9)], ["two", Vector3(6, 0, 46)], ["quiet", Vector3(-42.5, 0, 50)]]:
		if q[0] == "two":
			lv.light_shrine()
			lv.story.said.append("shrine")
		lv.stand_at(q[1])
		await _still(1.0)
		lv.hud.story_box.modulate.a = 0.0
		await _snap(q[0])
	get_parent().hud.chart.tick()
	await _page(func(): _menu().chart(_menu().pause), "map")


## A side goal: the card that offers it and the small line under the main goal. level=test_side
## Draws the land only for the pictures (a 3440 wide frame takes seconds without a graphics card).
func _side() -> void:
	get_viewport().disable_3d = true
	for d in lv.demons:
		if is_instance_valid(d):
			d.process_mode = Node.PROCESS_MODE_DISABLED
	h.mover.pos = Vector3(-3.5, 0, 7.5)
	await _at(Vector3(-3.5, 0, 7.5))
	await _still(3.0)
	var hud: SliceHud = lv.hud
	hud._say_t = 0.0
	hud._clear_toast()
	hud._toast_next = ""
	hud._notes.clear()
	for t in lv.missions: # the card exactly as slice/side.gd writes it
		if not t.d.side.is_empty() and not t.done:
			hud.story_box.visible = true
			hud.story("Side goal, if you like", t.d.title, str(t.d.side.get("asks", "")) + "\nIt gives: " + str(t.d.side.get("reward", "")), 6.0, false, true)
			break
	await _still(1.2)
	get_viewport().disable_3d = false
	await _still(0.25)
	await _snap("offer")
	get_tree().quit()
