class_name SliceNotes
extends CanvasLayer
## The note key (F8): stops the game, keeps a picture of what was on the screen
## and lets the player say in a few seconds what was good or wrong there. Every
## note is two plain files in the folder "feedback" beside the game:
##   note_<date>_<time>.jpg    the picture
##   note_<date>_<time>.json   the words; see FORMAT below and docs/FEEDBACK.md
## Nothing is ever sent anywhere. "Pack my feedback" makes one zip to hand over.

const FORMAT := 1
const VERDICTS := ["Good", "Bad", "Broken", "Idea"]
const TINT := {"Good": Color("3f7d3a"), "Bad": Color("b0661a"), "Broken": Color("a3271a"), "Idea": Color("2f6a80")}
const AREAS := ["Models and textures", "Animation", "Movement and camera", "Fighting and bosses", "Objectives and map",
	"Story and text", "Difficulty", "Speed", "Sound", "Menus and controls", "Other"]
const WIDE := 1040.0
const TALL := 716.0

var main: Node
var open := false
var _picture: Image
var _facts := {}
var _verdict := ""
var _area := ""
var _root: Control
var _name: LineEdit
var _words: TextEdit
var _keep: Button
var _told: Label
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
		if f.begins_with("note_"):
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


func _process(dt: float) -> void:
	if open:
		return
	_slow_t += dt
	_slowest = maxf(_slowest, dt / maxf(Engine.time_scale, 0.05))
	if _slow_t > 6.0:
		_slow_t = 0.0
		_slowest = dt


func _input(ev: InputEvent) -> void:
	if not ev is InputEventKey or not ev.pressed or ev.echo:
		return
	if ev.keycode == KEY_F8:
		get_viewport().set_input_as_handled()
		if open:
			shut()
		else:
			begin()
	elif ev.keycode == KEY_F9: # a picture at once, the game goes on
		get_viewport().set_input_as_handled()
		if not open and not _snapping:
			snap()
	elif open and ev.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		shut()
	elif open and ev.keycode == KEY_ENTER and not ev.shift_pressed and _verdict != "":
		get_viewport().set_input_as_handled()
		keep()


func begin() -> void:
	if open:
		return
	open = true
	_facts = facts()
	_picture = null
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		_picture = get_viewport().get_texture().get_image()
		if _picture.get_width() > 1600:
			_picture.resize(1600, int(1600.0 * _picture.get_height() / _picture.get_width()), Image.INTERPOLATE_LANCZOS)
	_was_paused = get_tree().paused
	get_tree().paused = true
	_verdict = ""
	_area = ""
	_build()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func shut() -> void:
	if not open:
		return
	if _root:
		_root.queue_free()
		_root = null
	await get_tree().process_frame # the key that closed it must not reach the game
	await get_tree().process_frame
	open = false
	get_tree().paused = _was_paused
	main._pointer()


## F9: the picture and the facts of this moment as a note without words, kept at once. Nothing stops, in a fight, a
## scene or a menu; "Picture saved" comes after the picture is taken, so it is not in it.
func snap() -> void:
	_snapping = true
	var now := facts()
	var img: Image = null
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		img = get_viewport().get_texture().get_image()
		if img.get_width() > 1600:
			img.resize(1600, int(1600.0 * img.get_height() / img.get_width()), Image.INTERPOLATE_LANCZOS)
	var dir := folder()
	DirAccess.make_dir_recursive_absolute(dir)
	var id := "note_" + Time.get_datetime_string_from_system().replace("-", "").replace(":", "").replace("T", "_")
	var stem := id
	var n := 1
	while FileAccess.file_exists(dir.path_join(id + ".json")):
		n += 1
		id = "%s_%d" % [stem, n]
	var note := {"id": id, "player": player(), "verdict": "", "area": "", "words": ""}
	note.merge(now)
	note.picture = id + ".jpg" if img else ""
	var f := FileAccess.open(dir.path_join(id + ".json"), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(note, "\t", false))
		f.close()
		if img:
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
		"level": lv.plan.id, "level_name": lv.plan.title, "stage": lv.stage if lv.mode == "play" else "menu", "page": main.menu.page,
		"place": [snappedf(h.position.x, 0.1), snappedf(h.position.y, 0.1), snappedf(h.position.z, 0.1)], "objective": goal,
		"near": lv.demons.filter(func(d): return is_instance_valid(d) and d.global_position.distance_to(h.global_position) < 18.0).map(func(d): return str(d.title if "title" in d and d.title != "" else d.kind if "kind" in d else "")).slice(0, 8),
		"health": snappedf(h.hp / maxf(h.max_hp, 1.0), 0.01), "weapon": h.weapon, "falls": h.deaths, "minutes": snappedf(lv.elapsed / 60.0, 0.1),
		"frames_per_second": int(Engine.get_frames_per_second()), "slowest_frame_ms": int(_slowest * 1000.0),
		"graphics_card": RenderingServer.get_video_adapter_name(), "graphics": ["Low", "Medium", "High"][clampi(SliceLevel.quality, 0, 2)],
		"screen": [DisplayServer.window_get_size().x, DisplayServer.window_get_size().y], "pad": SliceKeys.pad}


func keep() -> void:
	var dir := folder()
	DirAccess.make_dir_recursive_absolute(dir)
	var who := _name.text.strip_edges() if _name else player()
	if who != "" and who != player():
		var p := FileAccess.open(dir.path_join("player.txt"), FileAccess.WRITE)
		if p:
			p.store_string(who)
			p.close()
	var id := "note_" + Time.get_datetime_string_from_system().replace("-", "").replace(":", "").replace("T", "_")
	var stem := id
	var n := 1
	while FileAccess.file_exists(dir.path_join(id + ".json")):
		n += 1
		id = "%s_%d" % [stem, n]
	var note := {"id": id, "player": who, "verdict": _verdict, "area": _area, "words": _words.text.strip_edges() if _words else ""}
	note.merge(_facts)
	note.picture = id + ".jpg" if _picture else ""
	var f := FileAccess.open(dir.path_join(id + ".json"), FileAccess.WRITE)
	if f == null:
		_told.text = "This note could not be saved. Is the disk full?"
		return
	f.store_string(JSON.stringify(note, "\t", false))
	f.close()
	if _picture:
		_picture.save_jpg(dir.path_join(id + ".jpg"), 0.85)
	main.hud.toast("Note %d saved. Thank you" % count())
	shut()


# ------------------------------------------------------------------ the page
func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	var shade := ColorRect.new()
	shade.color = Color(SliceUi.SHADE, 0.62)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(shade)
	var sheet := PanelContainer.new()
	var back := SliceUi.box(SliceUi.LEAF, 10, SliceUi.INK_SOFT, 3).duplicate() as StyleBoxFlat
	back.set_content_margin_all(26)
	sheet.add_theme_stylebox_override("panel", back)
	SliceUi.pin(sheet, Control.PRESET_CENTER, Vector2(-WIDE / 2, -TALL / 2), Vector2(WIDE, TALL))
	_root.add_child(sheet)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	sheet.add_child(box)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 22)
	box.add_child(top)
	if _picture:
		var pic := TextureRect.new()
		pic.texture = ImageTexture.create_from_image(_picture)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.custom_minimum_size = Vector2(300, 169)
		top.add_child(pic)
	var head := VBoxContainer.new()
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(head)
	SliceUi.label(head, "A note about this moment", SliceUi.title_font(), 34, SliceUi.RED)
	var where := SliceUi.label(head, "%s%s" % [_facts.level_name, ("  ·  " + _facts.objective) if _facts.objective != "" else ""], SliceUi.body_font(), 21, SliceUi.INK)
	where.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	SliceUi.label(head, "The picture, the place and the frame rate are kept with it.", SliceUi.body_font(), 18, SliceUi.INK_SOFT)
	var named := HBoxContainer.new()
	named.add_theme_constant_override("separation", 10)
	head.add_child(named)
	SliceUi.label(named, "Your name", SliceUi.body_font(), 20, SliceUi.INK)
	_name = LineEdit.new()
	_name.text = player()
	_name.placeholder_text = "asked only once"
	_name.max_length = 40
	_name.custom_minimum_size = Vector2(300, 38)
	_dress(_name)
	named.add_child(_name)
	SliceUi.label(box, "How is it?", SliceUi.title_font(), 24, SliceUi.RED)
	_row(box, VERDICTS, func(v): _verdict = v, 220.0, 56.0, 24)
	SliceUi.label(box, "What is it about?", SliceUi.title_font(), 24, SliceUi.RED)
	_row(box, AREAS, func(v): _area = v, 0.0, 44.0, 20)
	_words = TextEdit.new()
	_words.placeholder_text = "Say more, if you like"
	_words.custom_minimum_size = Vector2(0, 92)
	_words.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_dress(_words)
	box.add_child(_words)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 14)
	box.add_child(foot)
	_keep = _button("Save this note", 24, 260.0, 54.0)
	_keep.pressed.connect(keep)
	_keep.disabled = true
	foot.add_child(_keep)
	var no := _button("Never mind", 22, 170.0, 54.0)
	no.pressed.connect(shut)
	foot.add_child(no)
	_told = SliceUi.label(foot, "Enter saves, Esc goes back. %d kept so far." % count(), SliceUi.body_font(), 19, SliceUi.INK_SOFT)
	_told.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	(_root.find_children("*", "Button", true, false)[0] as Button).grab_focus()


func _row(box: Control, names: Array, chosen: Callable, wide: float, tall: float, size: int) -> void:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 10)
	flow.add_theme_constant_override("v_separation", 10)
	box.add_child(flow)
	var one := ButtonGroup.new()
	for n in names:
		var b := _button(n, size, wide, tall, TINT.get(n, SliceUi.RED))
		b.toggle_mode = true
		b.button_group = one
		b.pressed.connect(func():
			chosen.call(n)
			_keep.disabled = _verdict == "")
		flow.add_child(b)


func _button(t: String, size: int, wide: float, tall: float, tint := SliceUi.RED) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(wide, tall)
	b.add_theme_font_override("font", SliceUi.body_font())
	b.add_theme_font_size_override("font_size", size)
	for s in [["normal", SliceUi.LEAF_LIT, SliceUi.INK_SOFT, 2], ["hover", Color.WHITE, tint, 2], ["pressed", tint, tint, 2], ["hover_pressed", tint.lightened(0.1), tint, 2], ["disabled", Color(SliceUi.LEAF_LIT, 0.35), Color(SliceUi.INK_SOFT, 0.4), 2], ["focus", Color(0, 0, 0, 0), SliceUi.SAFFRON, 4]]:
		var q := SliceUi.box(s[1], 8, s[2], s[3]).duplicate() as StyleBoxFlat
		q.content_margin_left = 16
		q.content_margin_right = 16
		b.add_theme_stylebox_override(s[0], q)
	for c in [["font_color", SliceUi.INK], ["font_hover_color", SliceUi.INK], ["font_focus_color", SliceUi.INK], ["font_pressed_color", SliceUi.IVORY], ["font_hover_pressed_color", SliceUi.IVORY], ["font_disabled_color", Color(SliceUi.INK, 0.4)]]:
		b.add_theme_color_override(c[0], c[1])
	return b


func _dress(e: Control) -> void:
	for s in [["normal", SliceUi.INK_SOFT], ["focus", SliceUi.SAFFRON]]:
		var q := SliceUi.box(Color("fff8e6"), 6, s[1], 2).duplicate() as StyleBoxFlat
		q.set_content_margin_all(8)
		e.add_theme_stylebox_override(s[0], q)
	e.add_theme_font_override("font", SliceUi.body_font())
	e.add_theme_font_size_override("font_size", 21)
	for c in [["font_color", SliceUi.INK], ["font_placeholder_color", Color(SliceUi.INK, 0.45)], ["caret_color", SliceUi.INK]]:
		e.add_theme_color_override(c[0], c[1])
