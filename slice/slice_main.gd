extends Node
## Entry point of the dark build: title screen over the live burning grove,
## options, pause menu, the Prologue level and the end card.
##   --slice-shots   save review screenshots to shots/slice/
##   --slice-wildlife   save shots of the jungle animals
##   --old-angada   play with the old stand-in body
##   --slice-angada   save shots of the new Angada in the jungle
##   --slice-autoplay   play the first fight by itself and save the frames
##   --slice-lush   save stills of the land from fixed places
##   --slice-moves   film running, climbing, leaping and striking
##   --slice-fight   film the weapons, finishers and the tail hang
##   --slice-ui   save a picture of every screen, sign and hint
##   --slice-map   draw the level from above as a plan
##   --slice-stealth   film sneaking and the Eight Watchers
##   --slice-tests   run the slice's automated checks
##   --run-tests / --screenshots   old 2D build checks (still kept)

const SETTINGS := "user://slice_settings.cfg"

var level: SliceLevel
var hud: SliceHud
var menu: CanvasLayer
var menu_box: VBoxContainer
var paused := false
var settings := {"master": 0.9, "music": 0.75, "effects": 0.9, "fullscreen": false, "shake": true, "quality": 1, "fps": false}
var font_title: Font
var font_body: Font


func _ready() -> void:
	font_title = load("res://slice/assets/fonts/Cinzel.ttf")
	font_body = load("res://slice/assets/fonts/CormorantGaramond.ttf")
	var args := OS.get_cmdline_user_args()
	if "--run-tests" in args or "--screenshots" in args:
		get_tree().change_scene_to_file.call_deferred("res://scenes/main.tscn")
		return
	setup_input()
	_load_settings()
	_apply_settings()
	process_mode = Node.PROCESS_MODE_ALWAYS
	SliceHero.new_look = not "--old-angada" in args
	SliceLevel.quality = int(settings.quality)
	level = SliceLevel.new()
	level.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(level)
	hud = SliceHud.new()
	hud.level = level
	add_child(hud)
	level.hud = hud
	level.shake_enabled = settings.shake
	hud.show_fps(settings.fps)
	hud.set_play_visible(false)
	level.finished.connect(_on_finished)
	if "--slice-tests" in args:
		add_child(load("res://slice/tests/slice_tests.gd").new())
		return
	if "--slice-map" in args:
		add_child(load("res://slice/tests/map_shot.gd").new())
		return
	if "--slice-closeup" in args:
		add_child(load("res://slice/tests/closeup.gd").new())
		return
	if "--slice-wildlife" in args:
		add_child(load("res://slice/tests/wildlife_shots.gd").new())
		return
	if "--slice-angada" in args:
		add_child(load("res://slice/tests/angada_shots.gd").new())
		return
	if "--slice-lush" in args:
		add_child(load("res://slice/tests/lush_shots.gd").new())
		return
	if "--slice-moves" in args:
		add_child(load("res://slice/tests/move_shots.gd").new())
		return
	if "--slice-stealth" in args:
		add_child(load("res://slice/tests/stealth_shots.gd").new())
		return
	if "--slice-ui" in args:
		add_child(load("res://slice/tests/ui_shots.gd").new())
		return
	if "--slice-fight" in args:
		add_child(load("res://slice/tests/fight_shots.gd").new())
		return
	if "--slice-autoplay" in args:
		add_child(load("res://slice/tests/autoplay.gd").new())
		return
	if "--slice-shots" in args:
		add_child(load("res://slice/tests/slice_shots.gd").new())
		return
	show_title()


static func setup_input() -> void:
	var map := {
		"s_up": [KEY_W, KEY_UP], "s_down": [KEY_S, KEY_DOWN], "s_left": [KEY_A, KEY_LEFT], "s_right": [KEY_D, KEY_RIGHT],
		"s_jump": [KEY_SPACE], "s_dodge": [KEY_SHIFT], "s_crouch": [KEY_CTRL], "s_call": [KEY_V], "s_heal": [KEY_F], "s_interact": [KEY_E], "s_power": [KEY_Q], "s_pause": [KEY_ESCAPE],
		"s_weapon1": [KEY_1], "s_weapon2": [KEY_2], "s_weapon3": [KEY_3], "s_hang": [KEY_C], "s_heavy": [], "s_next": [], "s_prev": [],
		"s_attack": [], "s_aim_left": [], "s_aim_right": [], "s_aim_up": [], "s_aim_down": [],
	}
	for a in map:
		if InputMap.has_action(a):
			InputMap.erase_action(a)
		InputMap.add_action(a, 0.2)
		for k in map[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)
	var mb := InputEventMouseButton.new()
	mb.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("s_attack", mb)
	var mr := InputEventMouseButton.new()
	mr.button_index = MOUSE_BUTTON_RIGHT
	InputMap.action_add_event("s_heavy", mr)
	for w in [["s_next", MOUSE_BUTTON_WHEEL_DOWN], ["s_prev", MOUSE_BUTTON_WHEEL_UP]]:
		var e := InputEventMouseButton.new()
		e.button_index = w[1]
		InputMap.action_add_event(w[0], e)
	var pads := {"s_attack": JOY_BUTTON_X, "s_jump": JOY_BUTTON_A, "s_dodge": JOY_BUTTON_B, "s_power": JOY_BUTTON_Y, "s_heal": JOY_BUTTON_LEFT_SHOULDER, "s_interact": JOY_BUTTON_RIGHT_SHOULDER, "s_pause": JOY_BUTTON_START,
		"s_next": JOY_BUTTON_DPAD_RIGHT, "s_prev": JOY_BUTTON_DPAD_LEFT, "s_crouch": JOY_BUTTON_LEFT_STICK, "s_call": JOY_BUTTON_DPAD_UP}
	for a in pads:
		var j := InputEventJoypadButton.new()
		j.button_index = pads[a]
		InputMap.action_add_event(a, j)
	var axes := {"s_left": [JOY_AXIS_LEFT_X, -1.0], "s_right": [JOY_AXIS_LEFT_X, 1.0], "s_up": [JOY_AXIS_LEFT_Y, -1.0], "s_down": [JOY_AXIS_LEFT_Y, 1.0],
		"s_aim_left": [JOY_AXIS_RIGHT_X, -1.0], "s_aim_right": [JOY_AXIS_RIGHT_X, 1.0], "s_aim_up": [JOY_AXIS_RIGHT_Y, -1.0], "s_aim_down": [JOY_AXIS_RIGHT_Y, 1.0]}
	for a in axes:
		var m := InputEventJoypadMotion.new()
		m.axis = axes[a][0]
		m.axis_value = axes[a][1]
		InputMap.action_add_event(a, m)
	var rt := InputEventJoypadMotion.new()
	rt.axis = JOY_AXIS_TRIGGER_RIGHT
	rt.axis_value = 1.0
	InputMap.action_add_event("s_heavy", rt)
	var lt := InputEventJoypadMotion.new()
	lt.axis = JOY_AXIS_TRIGGER_LEFT
	lt.axis_value = 1.0
	InputMap.action_add_event("s_hang", lt)


func _input(ev: InputEvent) -> void:
	if level == null:
		return
	if ev is InputEventJoypadButton or (ev is InputEventJoypadMotion and absf(ev.axis_value) > 0.4):
		level.using_pad = true
	elif ev is InputEventMouseMotion or ev is InputEventMouseButton or ev is InputEventKey:
		level.using_pad = false
	if ev.is_action_pressed("s_pause") and level.mode == "play":
		toggle_pause()


# ------------------------------------------------------------------ menus
func _clear_menu() -> void:
	if menu and is_instance_valid(menu):
		menu.queue_free()
	menu = CanvasLayer.new()
	menu.layer = 10
	menu.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(menu)


func _panel(dim: float) -> VBoxContainer:
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, dim)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.add_child(shade)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	box.offset_left = 140
	box.offset_top = -260
	box.offset_right = 840
	box.offset_bottom = 300
	box.add_theme_constant_override("separation", 10)
	menu.add_child(box)
	return box


func _text(box: Control, t: String, f: Font, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 8)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(l)
	return l


func _button(box: Control, t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", font_title)
	b.add_theme_font_size_override("font_size", 32)
	b.add_theme_color_override("font_color", Color(0.72, 0.62, 0.48))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.78, 0.4))
	b.add_theme_color_override("font_focus_color", Color(1.0, 0.78, 0.4))
	b.add_theme_color_override("font_pressed_color", Color(1.0, 0.6, 0.25))
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, empty)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(0.45, 0.18, 0.05, 0.25)
	hover.border_color = Color(0.85, 0.55, 0.2)
	hover.border_width_left = 3
	hover.content_margin_left = 14
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("focus", hover)
	b.pressed.connect(func():
		level.audio.play("click", -6.0)
		cb.call())
	box.add_child(b)
	return b


func show_title() -> void:
	get_tree().paused = false
	level.mode = "title"
	hud.set_play_visible(false)
	_clear_menu()
	var box := _panel(0.25)
	_text(box, "VANARA", font_title, 128, Color(0.85, 0.66, 0.38))
	_text(box, "PROLOGUE  ·  THE BURNED GROVE", font_title, 26, Color(0.62, 0.36, 0.22))
	_text(box, "Ravana's shadow falls on Kishkindha. As Angada, son of Vali, walk into the burning grove and answer the rakshasas.", font_body, 28, Color(0.75, 0.7, 0.62))
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 26)
	box.add_child(sp)
	var first := _button(box, "Begin the Prologue", _begin)
	_button(box, "Controls", show_controls)
	_button(box, "Options", show_options.bind(show_title))
	_button(box, "Old 2D build (v0.2)", func(): get_tree().change_scene_to_file("res://scenes/main.tscn"))
	_button(box, "Quit", func(): get_tree().quit())
	_text(box, "Vertical slice v0.10.2 · stand-in art", font_body, 20, Color(0.45, 0.4, 0.35))
	first.grab_focus.call_deferred()


func show_controls() -> void:
	_clear_menu()
	var box := _panel(0.55)
	_text(box, "CONTROLS", font_title, 54, Color(0.85, 0.66, 0.38))
	for line in [
		"WASD or left stick: move",
		"Mouse: aim your swing",
		"Left click or X: light blows, which run on into a combo",
		"Right click or RT: heavy blow, hold to charge it. After one light blow it whirls, after two it launches",
		"1, 2, 3, mouse wheel or D-pad: gada, spear (heavy throws it), sling (heavy is a charged shot)",
		"E or RB: finish a stunned enemy, silent takedown from above, tear out a young palm, light a diya",
		"C or LT: hang by your tail from a branch, or catch one in mid-air; move to swing, jump to fly off",
		"Ctrl or press the left stick: crouch. In tall leaves nobody sees you; press E to take down a guard from there or from behind",
		"V or D-pad up: call like a koel, and the nearest guard comes to look",
		"Q or Y: Bhakti Wave (costs 40 Bhakti; earn it by fighting)",
		"Space or A: jump; press again in the air for a double jump",
		"Climb: run or jump at any tree, cliff or ruin. Then up, down and sideways; Space bounds up, or leaps off if you steer away",
		"Attack in the air: diving slam (stronger from higher up)",
		"Shift or B: dodge (you cannot be hit), or let go while climbing",
		"F or LB: Neem salve (heals; refilled at shrines)",
		"Esc or Start: pause",
	]:
		_text(box, line, font_body, 21, Color(0.8, 0.74, 0.66))
	_button(box, "Back", show_title).grab_focus.call_deferred()


func show_options(back: Callable) -> void:
	_clear_menu()
	var box := _panel(0.55)
	_text(box, "OPTIONS", font_title, 54, Color(0.85, 0.66, 0.38))
	for k in [["master", "Master volume"], ["music", "Music"], ["effects", "Effects"]]:
		var row := HBoxContainer.new()
		box.add_child(row)
		var l := _text(row, k[1], font_body, 28, Color(0.8, 0.74, 0.66))
		l.custom_minimum_size = Vector2(260, 0)
		var s := HSlider.new()
		s.min_value = 0
		s.max_value = 1
		s.step = 0.05
		s.value = settings[k[0]]
		s.custom_minimum_size = Vector2(320, 30)
		s.value_changed.connect(func(v): settings[k[0]] = v; _apply_settings(); _save_settings())
		row.add_child(s)
	var fs := CheckButton.new()
	fs.text = "Fullscreen"
	fs.button_pressed = settings.fullscreen
	fs.add_theme_font_override("font", font_body)
	fs.add_theme_font_size_override("font_size", 28)
	fs.toggled.connect(func(v): settings.fullscreen = v; _apply_settings(); _save_settings())
	box.add_child(fs)
	var sh := CheckButton.new()
	sh.text = "Camera kick on heavy hits"
	sh.button_pressed = settings.shake
	sh.add_theme_font_override("font", font_body)
	sh.add_theme_font_size_override("font_size", 28)
	sh.toggled.connect(func(v): settings.shake = v; level.shake_enabled = v; _save_settings())
	box.add_child(sh)
	var qrow := HBoxContainer.new()
	box.add_child(qrow)
	var ql := _text(qrow, "Graphics", font_body, 28, Color(0.8, 0.74, 0.66))
	ql.custom_minimum_size = Vector2(260, 0)
	var q := OptionButton.new()
	for n in ["Low (fastest)", "Medium", "High"]:
		q.add_item(n)
	q.selected = int(settings.quality)
	q.add_theme_font_override("font", font_body)
	q.add_theme_font_size_override("font_size", 26)
	q.item_selected.connect(func(i): settings.quality = i; level.apply_quality(i); _save_settings())
	qrow.add_child(q)
	_text(box, "Plant density changes the next time you start the game.", font_body, 20, Color(0.55, 0.5, 0.45))
	var fp := CheckButton.new()
	fp.text = "Show FPS"
	fp.button_pressed = settings.fps
	fp.add_theme_font_override("font", font_body)
	fp.add_theme_font_size_override("font_size", 28)
	fp.toggled.connect(func(v): settings.fps = v; hud.show_fps(v); _save_settings())
	box.add_child(fp)
	_button(box, "Back", back).grab_focus.call_deferred()


func _begin() -> void:
	if menu:
		menu.queue_free()
	hud.fade.color.a = 1.0
	level.start_play()
	hud.set_play_visible(true)
	hud.fade_to(0.0, 1.6)


func toggle_pause() -> void:
	paused = not paused
	get_tree().paused = paused
	if paused:
		_pause_menu()
	elif menu:
		menu.queue_free()


func _pause_menu() -> void:
	_clear_menu()
	var box := _panel(0.6)
	_text(box, "PAUSED", font_title, 64, Color(0.85, 0.66, 0.38))
	_button(box, "Resume", toggle_pause).grab_focus.call_deferred()
	_button(box, "Options", show_options.bind(_pause_menu))
	_button(box, "Controls", func():
		show_controls()
		menu.get_child(1).get_child(-1).pressed.connect(_pause_menu))
	_button(box, "Quit to title", _restart)


func _restart() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()


func _on_finished(stats: Dictionary) -> void:
	hud.fade_to(0.85, 1.5)
	await get_tree().create_timer(1.6).timeout
	_clear_menu()
	var box := _panel(0.0)
	_text(box, "END OF THE PROLOGUE", font_title, 64, Color(0.85, 0.66, 0.38))
	_text(box, "Time %d:%02d   ·   Rakshasas slain %d   ·   Falls %d" % [int(stats.time) / 60, int(stats.time) % 60, stats.kills, stats.deaths], font_body, 30, Color(0.8, 0.74, 0.66))
	_text(box, "Story note: Shuka is Ravana's spy in the Valmiki Ramayana. This grove battle is a side story written for the game.", font_body, 24, Color(0.6, 0.55, 0.5))
	_text(box, "Art: Poly Haven (CC0) scans; Angada model created with Meshy (CC BY 4.0); Quaternius (CC0) mannequin and animations as stand-ins; Mesh2Motion (CC0) animals and climbing moves; rakshasa model \"demon\" by Morgan Strauss (CC-BY 3.0). Fonts: Cinzel, Cormorant (OFL). Sound and music made for Vanara.", font_body, 22, Color(0.5, 0.46, 0.42))
	_button(box, "Return to title", _restart).grab_focus.call_deferred()


# ------------------------------------------------------------------ settings
func _load_settings() -> void:
	var c := ConfigFile.new()
	if c.load(SETTINGS) == OK:
		for k in settings:
			settings[k] = c.get_value("s", k, settings[k])


func _save_settings() -> void:
	var c := ConfigFile.new()
	for k in settings:
		c.set_value("s", k, settings[k])
	c.save(SETTINGS)


func _apply_settings() -> void:
	for pair in [["Master", "master"], ["Music", "music"], ["Effects", "effects"]]:
		var i := AudioServer.get_bus_index(pair[0])
		if i >= 0:
			AudioServer.set_bus_volume_db(i, linear_to_db(maxf(settings[pair[1]], 0.0001)))
	if not Engine.is_editor_hint() and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if settings.fullscreen else DisplayServer.WINDOW_MODE_MAXIMIZED)
