class_name SliceNotes
extends CanvasLayer
## Notes on a level (F8, or "Add a note" in the pause menu): the game stops, the player looks round with a free camera,
## clicks a spot, taps Reddy's short words (note_words.gd) or types, and plays on where he was. Also the fun score after
## a level, and changing or deleting older notes. In the folder "feedback" beside the game: a picture and a .json for
## each note, and all of them in "My notes.txt". See docs/FEEDBACK.md. Nothing is ever sent anywhere.
## The page itself: ui/note_page.gd; the free camera: note_eye.gd.

signal answered

const FORMAT := 2
var main: Node
var open := false
var eye: SliceNoteEye ## only while a land can be looked at
var page: SliceNotePage
var note := SliceNoteWords.empty() ## what is being said, see note_words.gd
var pin := {} ## {at, thing, part}
var wanted := {} ## the camera as he wants it, and "picture"
var old := {} ## an older note that is being changed
var pins: Array = [] ## the older notes that have a place in this level
var _picture: Image
var _facts := {}
var _hidden: Array = [] ## what was put away meanwhile
var _paused_page := false ## it was begun from the pause menu
var _after := Callable()
var _fun: Control
var _skipped := {} ## levels whose score was not given when he left: not asked again today
var _flash: Label
var _above: Control ## the pins, seen in the level builder
var _busy := false
var _film_mode := -1
var _was_paused := false
var _slowest := 0.0 ## the longest frame of the last few seconds
var _slow_t := 0.0
var _snapping := false
var last_snap := "" ## id of the last picture note (F9)


## Where the notes lie: beside the game, or in the player's own folder if that
## may not be written to.
static func folder() -> String:
	if Array(OS.get_cmdline_user_args()).any(func(a): return a.begins_with("--slice-")):
		return "user://test_feedback"
	if not OS.has_feature("editor"):
		var beside := OS.get_executable_path().get_base_dir().path_join("feedback")
		DirAccess.make_dir_recursive_absolute(beside)
		var probe := FileAccess.open(beside.path_join(".try"), FileAccess.WRITE)
		if probe:
			probe.close()
			DirAccess.remove_absolute(beside.path_join(".try"))
			return beside
	return "user://feedback"


static func count() -> int:
	if not DirAccess.dir_exists_absolute(folder()):
		return 0
	return Array(DirAccess.get_files_at(folder())).filter(func(f): return f.begins_with("note_") and f.ends_with(".json")).size()


## One zip with every note, to send to whoever makes the game. "" when it fails.
static func pack() -> String:
	var from := folder()
	var who := "".join(Array(player().to_lower().split("")).filter(func(c): return c in "abcdefghijklmnopqrstuvwxyz0123456789"))
	var to := from.path_join("Vanara feedback %s %s.zip" % [who if who != "" else "player", Time.get_date_string_from_system()])
	var zip := ZIPPacker.new()
	if zip.open(to) != OK:
		return ""
	for f in DirAccess.get_files_at(from):
		if f.begins_with("note_") or f == "My notes.txt":
			zip.start_file(f)
			zip.write_file(FileAccess.get_file_as_bytes(from.path_join(f)))
			zip.close_file()
	zip.close()
	return ProjectSettings.globalize_path(to)


static func show_folder() -> void:
	DirAccess.make_dir_recursive_absolute(folder())
	OS.shell_show_in_file_manager(ProjectSettings.globalize_path(folder()))


## Asked once, and kept beside the notes.
static func player() -> String:
	return FileAccess.get_file_as_string(folder().path_join("player.txt")).strip_edges() if FileAccess.file_exists(folder().path_join("player.txt")) else ""


func _init() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	var under := CanvasLayer.new() # below the builder's own pages
	under.layer = 4
	add_child(under)
	_above = Control.new()
	_above.set_anchors_preset(Control.PRESET_FULL_RECT)
	_above.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_above.draw.connect(func(): SliceNotePage.draw_pins(_above, get_viewport().get_camera_3d(), pins))
	under.add_child(_above)
	look_up()


func _building() -> bool:
	return SliceDesk.on and not SliceDesk.trying


## The older notes of this level; a copy made in the builder shows those of the level it was made from.
func look_up() -> void:
	pins = []
	if main == null or main.level == null or main.level.plan == null:
		return
	var of := [main.level.plan.id, str(main.level.plan.d.get("from", ""))]
	pins = SliceNoteWords.all(folder()).filter(func(n): return n.has("pin") and n.get("level", "") in of)
	_above.visible = _building() and not pins.is_empty()
	_above.queue_redraw()


func _process(dt: float) -> void:
	if _above.visible and not open:
		_above.queue_redraw()
	if open:
		if page:
			page.tick(dt / maxf(Engine.time_scale, 0.01))
		return
	_slow_t += dt
	_slowest = maxf(_slowest, dt / maxf(Engine.time_scale, 0.05))
	if _slow_t > 6.0:
		_slow_t = 0.0
		_slowest = dt


func _input(ev: InputEvent) -> void:
	if open:
		if SliceKeys.notice(ev):
			get_tree().call_group("shows_buttons", "queue_redraw")
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if SliceKeys.pad else Input.MOUSE_MODE_VISIBLE
		if _fun:
			_fun_key(ev)
		elif page:
			page.key(ev)
		return
	if not ev is InputEventKey or not ev.pressed or ev.echo:
		return
	if ev.keycode == KEY_F8:
		get_viewport().set_input_as_handled()
		begin()
	elif ev.keycode == KEY_F9: # a picture at once, the game goes on
		get_viewport().set_input_as_handled()
		if not _snapping:
			snap()


func begin() -> void:
	if open or main.menu.page == "wait":
		return
	open = true
	note = SliceNoteWords.empty()
	pin = {}
	wanted = {}
	old = {}
	_after = Callable()
	_facts = facts()
	_was_paused = get_tree().paused
	get_tree().paused = true
	_film_mode = main.film.process_mode
	main.film.process_mode = Node.PROCESS_MODE_DISABLED # a story in pictures waits as well
	_paused_page = main.menu.page == "pause"
	if _paused_page: # the picture shows the game, not the menu
		main.menu.close()
		for i in 3: # behind the menu the land was not drawn (ui/still.gd): it needs a moment to come back
			await RenderingServer.frame_post_draw if DisplayServer.get_name() != "headless" else get_tree().process_frame
	_picture = await _shot()
	look_up()
	var from := get_viewport().get_camera_3d()
	if from and main.menu.page == "" and not main.film.playing() and main.level.mode != "title":
		_put_away()
		eye = SliceNoteEye.new()
		eye.building = _building()
		add_child(eye)
		eye.begin(main.level, from)
		_facts.camera = eye.numbers(from)
	_open_page()


## An older note once more, to change or to delete; `after` is called when that is done.
func change(n: Dictionary, after: Callable) -> void:
	if open:
		return
	open = true
	old = n
	note = SliceNoteWords.read(n.get("typed", n.get("words", "")))
	if n.has("about"):
		note = {"about": n.about.duplicate(true), "ruins": n.get("ruins", false), "fun": int(n.get("fun", 0))}
	pin = {}
	wanted = {}
	_after = after
	_was_paused = get_tree().paused
	_paused_page = false
	var file := folder().path_join(str(n.get("picture", "")))
	_picture = Image.load_from_file(file) if n.get("picture", "") != "" and FileAccess.file_exists(file) else null
	_open_page()


func _open_page() -> void:
	page = SliceNotePage.new()
	page.notes = self
	add_child(page)
	page.build(_picture if eye == null else null)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if SliceKeys.pad else Input.MOUSE_MODE_VISIBLE
		Input.set_custom_mouse_cursor(load("res://slice/ui/icons/arrow.svg"), Input.CURSOR_ARROW, Vector2(5, 3))


## Health, map, words and the builder's pages: nothing stands before the land.
func _put_away() -> void:
	_hidden = []
	for c: CanvasLayer in main.find_children("*", "CanvasLayer", true, false):
		if c.visible and c.layer >= 0 and c != self and c != main.menu and not is_ancestor_of(c) and not main.menu.is_ancestor_of(c):
			_hidden.append(c)
			c.visible = false


func shut(kept := false) -> void:
	if not open or _busy:
		return
	_busy = true
	if _film_mode >= 0:
		main.film.process_mode = _film_mode
		_film_mode = -1
	if page:
		page.queue_free()
		page = null
	if eye:
		eye.end()
		eye.queue_free()
		eye = null
	for c in _hidden:
		if is_instance_valid(c):
			c.visible = true
	_hidden = []
	look_up()
	await get_tree().process_frame # the key that closed it must not reach the game
	await get_tree().process_frame
	open = false
	_busy = false
	get_tree().paused = _was_paused
	if _building():
		Input.set_custom_mouse_cursor(null)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		main._pointer()
	if _paused_page:
		if kept:
			main.toggle_pause() # straight back into the game
		else:
			main.menu.pause()
	if _after.is_valid():
		_after.call()


## What is on the screen now, not larger than a note needs. Null where nothing is drawn.
func _shot() -> Image:
	if DisplayServer.get_name() == "headless":
		return null
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img.get_width() > 1600:
		img.resize(1600, int(1600.0 * img.get_height() / img.get_width()), Image.INTERPOLATE_LANCZOS)
	return img


## The land alone, with the pin if there is one.
func _land_shot() -> Image:
	if DisplayServer.get_name() == "headless":
		return null
	page.bare = true
	page.queue_redraw()
	await get_tree().process_frame
	var img := await _shot()
	page.bare = false
	return img


## "I want it like this": the camera as it stands now is kept with the note.
func want() -> void:
	if eye == null or _busy:
		return
	_busy = true
	wanted = eye.numbers(eye.cam)
	var was := pin
	pin = {} # the view alone
	wanted.picture = await _land_shot()
	pin = was
	_busy = false
	if not note.about.any(func(a): return a.what == "cam"):
		SliceNoteWords.press(note, "cam")
	page.show_note()


## F9: the picture and the facts of this moment as a note without words, kept at once. Nothing stops, in a fight, a
## scene or a menu; "Picture saved" comes after the picture is taken, so it is not in it.
func snap() -> void:
	_snapping = true
	var now := facts()
	var img := await _shot()
	var dir := folder()
	DirAccess.make_dir_recursive_absolute(dir)
	var id := _new_id(dir)
	var n := {"id": id, "player": player(), "verdict": "", "area": "", "words": ""}
	n.merge(now)
	n.picture = id + ".jpg" if img else ""
	var f := SliceNoteWords.put(dir, n)
	if f and img:
		img.save_jpg(dir.path_join(id + ".jpg"), 0.85)
	if main.hud:
		main.hud.toast("Picture saved" if f else "The picture could not be saved", true)
	_snapping = false
	last_snap = id if f else ""


## What the game knows about this moment.
func facts() -> Dictionary:
	var lv: SliceLevel = main.level
	var h := lv.hero
	var goal := ""
	if not lv.objectives.list.is_empty():
		goal = SliceUi.plain(str(lv.objectives.list[0].get("goal", "")))
	return {"format": FORMAT, "when": Time.get_datetime_string_from_system(), "version": ProjectSettings.get_setting("application/config/version"),
		"level": lv.plan.id, "level_name": lv.plan.title, "stage": lv.stage if lv.mode == "play" else "builder" if _building() else "menu", "page": main.menu.page,
		"place": [snappedf(h.position.x, 0.1), snappedf(h.position.y, 0.1), snappedf(h.position.z, 0.1)], "objective": goal, "step": str(lv.objectives.list[0].get("id", "")) if not lv.objectives.list.is_empty() else "",
		"near": lv.demons.filter(func(d): return is_instance_valid(d) and d.global_position.distance_to(h.global_position) < 18.0).map(func(d): return str(d.title if "title" in d and d.title != "" else d.kind if "kind" in d else "")).slice(0, 8),
		"health": snappedf(h.hp / maxf(h.max_hp, 1.0), 0.01), "weapon": h.weapon, "falls": h.deaths, "minutes": snappedf(lv.elapsed / 60.0, 0.1),
		"frames_per_second": int(Engine.get_frames_per_second()), "slowest_frame_ms": int(_slowest * 1000.0),
		"graphics_card": RenderingServer.get_video_adapter_name(), "graphics": ["Low", "Medium", "High"][clampi(SliceLevel.quality, 0, 2)],
		"screen": [DisplayServer.window_get_size().x, DisplayServer.window_get_size().y], "pad": SliceKeys.pad, "own_version": lv.plan.own or lv.plan.mine}


static func _new_id(dir: String) -> String:
	var stem := "note_" + Time.get_datetime_string_from_system().replace("-", "").replace(":", "").replace("T", "_")
	var id := stem
	var n := 1
	while FileAccess.file_exists(dir.path_join(id + ".json")):
		n += 1
		id = "%s_%d" % [stem, n]
	return id


static func _sign(who: String) -> void:
	DirAccess.make_dir_recursive_absolute(folder())
	var p := FileAccess.open(folder().path_join("player.txt"), FileAccess.WRITE)
	if p:
		p.store_string(who)
		p.close()


## The words of a note as they go into its file.
static func _said(n: Dictionary) -> Dictionary:
	var out := {"verdict": SliceNoteWords.verdict(n), "area": SliceNoteWords.area(n), "typed": SliceNoteWords.short(n), "says": SliceNoteWords.says(n),
		"words": ". ".join(n.about.map(func(a): return a.words).filter(func(w): return w != "")), "about": n.about, "ruins": n.ruins}
	if n.fun > 0:
		out.fun = n.fun
	return out


## Saves it. An empty note with a pin or a wanted view is a note too.
func keep() -> void:
	if not open or _busy or page == null or not page.ready_to_keep():
		return
	var dir := folder()
	if page.who() != "" and page.who() != player():
		_sign(page.who())
	if not old.is_empty():
		var n := old.duplicate(true)
		n.erase("fun")
		n.merge(_said(note), true)
		if not SliceNoteWords.put(dir, n):
			return page.tell("This could not be saved. Is the disk full?")
		_say("Note changed")
		shut(true)
		return
	_busy = true
	var pinned: Image = await _land_shot() if eye and not pin.is_empty() else null
	_busy = false
	var id := _new_id(dir)
	var n := {"id": id, "player": player()}
	n.merge(_said(note))
	n.merge(_facts)
	if not pin.is_empty():
		n.pin = SliceNoteEye._round(pin.at)
		n.thing = pin.thing
		n.part = pin.part
	var shots := {}
	if pinned:
		shots[id + ".jpg"] = pinned
		shots[id + "__game.jpg"] = _picture
		n.picture_of_the_game = id + "__game.jpg"
	elif _picture:
		shots[id + ".jpg"] = _picture
	n.picture = id + ".jpg" if not shots.is_empty() else ""
	if not wanted.is_empty():
		n.camera_wanted = wanted.duplicate()
		n.camera_wanted.erase("picture")
		if wanted.picture:
			shots[id + "__wanted.jpg"] = wanted.picture
			n.camera_wanted.picture = id + "__wanted.jpg"
	if not SliceNoteWords.put(dir, n):
		return page.tell("This note could not be saved. Is the disk full?")
	for f in shots:
		if shots[f]:
			shots[f].save_jpg(dir.path_join(f), 0.85)
	_say("Note %d saved" % count())
	shut(true)


func drop() -> void:
	if old.is_empty():
		return
	SliceNoteWords.drop(folder(), old.id)
	_say("Note deleted")
	shut(true)


## A few words at the top for a moment, whatever else is on the screen.
func _say(t: String) -> void:
	if is_instance_valid(_flash):
		_flash.queue_free()
	_flash = SliceUi.label(self, t, SliceUi.title_font(), 30, SliceUi.IVORY, 8)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 40)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := _flash
	get_tree().create_timer(1.8, true, false, true).timeout.connect(func():
		if is_instance_valid(l):
			l.queue_free())


# ------------------------------------------------------------------ the fun score
static func _scored(id: String) -> bool:
	return SliceNoteWords.all(folder()).any(func(n): return n.get("level", "") == id and n.get("stage", "") == "score" and n.get("version", "") == ProjectSettings.get_setting("application/config/version"))


## "How much fun was this level?" At the end always; to one who leaves only after a while of play, and once.
func ask(ended: bool) -> void:
	var lv: SliceLevel = main.level
	if open or SliceDesk.on or lv.plan.d.playground or main._testing and not "fun" in OS.get_cmdline_user_args():
		return
	if not ended and (lv.mode != "play" or SlicePassage.of(lv).played < 90.0 or _skipped.has(lv.plan.id) or _scored(lv.plan.id)):
		return
	_facts = facts()
	_facts.stage = "score"
	_facts.finished = ended
	open = true
	get_viewport().gui_release_focus() # the line of the menu that led here must not be pressed again
	_fun = SliceNotePage.fun_page(self, lv.plan.title, lv.plan.farewell().get("quiet", false), ended)
	add_child(_fun)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if SliceKeys.pad else Input.MOUSE_MODE_VISIBLE
		Input.set_custom_mouse_cursor(load("res://slice/ui/icons/arrow.svg"), Input.CURSOR_ARROW, Vector2(5, 3))
	await answered


## 1 to 10; 0 when he does not want to say.
func score(k: int) -> void:
	if _fun == null or _busy or not _fun.get_meta("awake", false):
		return
	_busy = true
	if k > 0:
		var n := {"id": _new_id(folder()), "player": player()}
		var one := SliceNoteWords.empty()
		one.fun = k
		n.merge(_said(one))
		n.merge(_facts)
		n.picture = ""
		_say("Thank you" if SliceNoteWords.put(folder(), n) else "The score could not be saved. Is the disk full?")
	else:
		_skipped[main.level.plan.id] = true
	_fun.queue_free()
	_fun = null
	await get_tree().process_frame
	await get_tree().process_frame
	_busy = false
	open = false
	answered.emit()


func _fun_key(ev: InputEvent) -> void:
	if SliceKeys.hit(ev, "ui_cancel"):
		get_viewport().set_input_as_handled()
		score(0)
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		var k: int = ev.physical_keycode if ev.physical_keycode != 0 else ev.keycode
		k = k - KEY_0 if k >= KEY_0 and k <= KEY_9 else k - KEY_KP_0 if k >= KEY_KP_0 and k <= KEY_KP_9 else -1
		if k >= 0:
			get_viewport().set_input_as_handled()
			score(10 if k == 0 else k)
