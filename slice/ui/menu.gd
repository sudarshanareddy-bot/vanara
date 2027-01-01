class_name SliceMenu
extends CanvasLayer
## Every menu of the game: title, journey, moves, settings, credits, pause and
## the page after the last fight. main (slice_main.gd) keeps the settings and
## starts or stops the game; this only shows pages and asks it to.

const MOVES := [
	["Move", [
		["[move]", "Walk and run"],
		["[s_jump]", "Jump; again in the air for a double jump"],
		["[s_parry]", "Parry when his weapon flashes, then strike. Hold: block"],
		["[s_dodge]", "Dodge: nothing can hit you. Climbing: let go"],
		["[s_jump]", "Run at a tree: leap to its top, then on to the marked tree"],
		["[move]", "Walk into a cliff or ruin to climb it"],
		["[s_hang]", "Hang by your tail; swing, then jump to fly off"],
	]],
	["Fight", [
		["[s_attack]", "Light attack. Keep pressing for a combo"],
		["[s_heavy]", "Heavy attack. Hold it to charge"],
		["[s_attack] [s_heavy]", "Spin, and hit everyone around you"],
		["[s_attack] [s_attack] [s_heavy]", "Throw an enemy into the air"],
		["[s_jump] [s_attack]", "Slam down; harder from higher up"],
		["[s_interact]", "Finish a dazed enemy; tear out a young palm"],
		["[s_power]", "Bhakti Wave, for four petals of the lotus"],
		["[s_shield]", "Rama Nama shield, from Bhakti 2"],
		["[s_gift]", "A god's power. Controller: hold it to aim, tap it for the nearest target"],
		["[s_lock]", "Controller: keep your eye on one enemy"],
		["[s_ally]", "Companions: attack. No enemy near: wait, or follow"],
		["[s_interact]", "Help up a companion who is down"],
		["[s_interact]", "Let an enemy go who has given up"],
	]],
	["Weapons", [
		["[s_wheel]", "Hold: choose. Tap: another weapon"],
		["[s_heavy]", "Spear: throw it. Walk over it to pick it up"],
		["[s_heavy]", "Sling: hold for a far, hard shot"],
	]],
	["Stealth", [
		["[s_crouch]", "Crouch; among tall leaves nobody sees you"],
		["[s_call]", "Call like a koel: one guard comes to look"],
		["[s_interact]", "Silent takedown: from behind, leaves or above"],
	]],
	["Lift, throw, traps", [
		["[s_interact]", "Lift a stone, log, pot or body; again: set it down"],
		["[s_attack]", "Throw what you hold where you aim"],
		["[s_interact]", "Hold beside a trap to make it harmless"],
		["[s_trap]", "Set a trap of your own. Hold: choose which"],
	]],
	["Healing and making", [
		["[s_heal]", "Take medicine. Hold: sit down and meditate. Hold and point: choose a medicine"],
		["[s_interact]", "Shake or cut a tree for fruit, wood and herbs"],
		["[s_bag]", "Your satchel: make medicine and weapons"],
		["[s_interact]", "Light a diya, or rest at one: heals you and saves"],
		["[s_interact]", "Chant at a name stone: fills the lotus"],
	]],
]

var main: Node
var page := ""
var _back := Callable()
var _root: Control
var _first: Control
var _tab := 0
var _tabs: Array = []
var _waits: SliceRow
var _asked := "" ## a button that is taken: pressed a second time, the two change places
var _squeezed := "" ## a trigger or stick that has not been let go since it was taken for a press
var _map_rest := 0.0 ## where the list of steps on the map page ends
var _scroll: ScrollContainer
var _quiet := 0.0
var _hid := false ## the pause page has put away the signs of play


func _init() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("menu_sounds")


func tick_sound() -> void:
	if _quiet <= 0.0 and main.level.audio:
		main.level.audio.play("click", -18.0)


func press_sound() -> void:
	main.level.audio.play("click", -7.0)


func close() -> void:
	if page in ["satchel", "bhakti", "ways", "map"] and main.level.mode == "play" or _hid:
		main.hud.set_play_visible(true)
	if _hid:
		_news(1.0)
	_hid = false
	page = ""
	_waits = null
	if _root:
		_root.queue_free()
		_root = null


# ------------------------------------------------------------------ parts of a page
func _open(name_: String, back: Callable, shade := 0.0) -> void:
	close()
	page = name_
	_back = back
	_tabs = []
	_scroll = null
	_first = null
	_quiet = 0.2
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	var veil := Control.new()
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.draw.connect(func():
		var s := veil.size
		if shade > 0.0:
			veil.draw_rect(Rect2(Vector2.ZERO, s), Color(SliceUi.SHADE, shade))
		var a := Color(SliceUi.SHADE, 0.82)
		var b := Color(SliceUi.SHADE, 0.0)
		veil.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(s.x * 0.62, 0), Vector2(s.x * 0.5, s.y), Vector2(0, s.y)]), PackedColorArray([a, b, b, a])))
	if name_ in ["title", "wait"] or name_ != "journey" and main.level.mode == "title" and covers(): # the journey has its map
		_picture(name_ == "wait")
	_root.add_child(veil)
	var foot := Control.new()
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	SliceUi.pin(foot, Control.PRESET_BOTTOM_LEFT, Vector2(88 if name_ == "journey" else 100, -54), Vector2(900, 40))
	foot.draw.connect(func():
		var t := "" if page in ["moves", "credits", "map", "wait"] else "[code:%s]  Choose      " % ("b:0" if SliceKeys.pad else "k:%d" % KEY_ENTER)
		if _back.is_valid():
			t += "[code:%s]  Back" % ("b:1" if SliceKeys.pad else "k:%d" % KEY_ESCAPE)
		if page == "map":
			t += "      Drag to move, wheel to zoom" if not SliceKeys.pad else "      Sticks move, triggers zoom"
		if _tabs.size() > 1:
			var pair := ["b:9", "b:10"] if SliceKeys.pad else ["k:%d" % KEY_Q, "k:%d" % KEY_E]
			t += "      [code:%s] [code:%s]  %s" % [pair[0], pair[1], "Chapter" if page == "journey" else "Change page"]
		if page == "journey" and foot.get_viewport_rect().size.x > 0.0:
			var how := "Right stick moves the map, triggers zoom" if SliceKeys.pad else "Drag the map, wheel to zoom"
			SliceUi.draw_line(foot, Vector2(foot.get_viewport_rect().size.x * 0.5 - 88.0 - SliceUi.line_width(how, SliceUi.body_font(), 19) * 0.5, 20), how, SliceUi.body_font(), 19, SliceUi.IVORY, 5)
		SliceUi.draw_line(foot, Vector2(0, 20), t, SliceUi.body_font(), 21, SliceUi.IVORY, 5))
	foot.add_to_group("shows_buttons")
	_root.add_child(foot)
	if name_ == "wait": # whole at once: the picture stands still while the level is built
		return
	_root.modulate.a = 0.0
	create_tween().tween_property(_root, "modulate:a", 1.0, 0.18)


func _heading(t: String, kicker := "", top := 54.0) -> void:
	var y := top
	if kicker != "":
		var k := SliceUi.label(_root, kicker, SliceUi.body_font(), 23, SliceUi.GOLD)
		k.position = Vector2(102, y)
		y += 26.0
	var l := SliceUi.label(_root, t, SliceUi.title_font(), 58, SliceUi.IVORY, 6)
	l.position = Vector2(100, y - 6)


func _column(items: Array, at: Vector2, wide := 420.0) -> SliceLeafButton.Column:
	var c := SliceLeafButton.Column.new()
	var tale: Label = null
	var ground: Control = null
	for i in items:
		var b := c.put(SliceLeafButton.make(i[0], wide, i[1], i[2] if i.size() > 2 else "", i[3] if i.size() > 3 else false))
		if _first == null:
			_first = b
		if i.size() > 4: # what it is for, in a few plain words beside the lit leaf
			b.set_meta("tells", i[4])
			if tale == null:
				ground = Control.new() # quiet ground under the words, whatever picture lies behind
				ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_root.add_child(ground)
				ground.draw.connect(func():
					var l: Label = ground.get_meta("words")
					if l.text != "":
						SliceUi.veil(ground, Rect2(Vector2(-34, -10), l.get_minimum_size() + Vector2(130, 20)), 0.74))
				tale = SliceUi.label(_root, "", SliceUi.body_font(), 25, SliceUi.IVORY, 7)
				ground.set_meta("words", tale)
				tale.add_theme_constant_override("line_spacing", -4)
			b.focus_entered.connect(func():
				tale.text = b.get_meta("tells")
				tale.position = at + Vector2(wide + 52.0, b.home.y + SliceLeafButton.TALL * 0.5) * c.scale - Vector2(0, 17)
				ground.position = tale.position
				ground.queue_redraw())
	_root.add_child(c)
	c.position = at
	var all := c.get_children().filter(func(x: Node) -> bool: return x is SliceLeafButton and x.focus_mode == Control.FOCUS_ALL)
	if all.size() > 2: # from the last leaf down to the first again
		all[0].focus_neighbor_top = all[0].get_path_to(all[-1])
		all[-1].focus_neighbor_bottom = all[-1].get_path_to(all[0])
	# with large text a long menu is drawn a little smaller rather than cut off
	var room := _root.get_viewport_rect().size.y - at.y - 74.0
	c.scale = Vector2.ONE * minf(1.0, room / c.size.y)
	return c


## A large sheet to write on. Returns the box its lines go into.
func _sheet(left: float, top := 136.0, right := 90.0, foot := 88.0) -> VBoxContainer:
	var sheet := Control.new()
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheet.offset_left = left
	sheet.offset_top = top
	sheet.offset_right = -right
	sheet.offset_bottom = -foot
	SliceUi.leaf(sheet, -1.0, true, 17.0)
	_root.add_child(sheet)
	_scroll = ScrollContainer.new()
	_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scroll.offset_left = 34
	_scroll.offset_top = 32
	_scroll.offset_right = -30
	_scroll.offset_bottom = -32
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	var bar := _scroll.get_v_scroll_bar()
	bar.add_theme_stylebox_override("scroll", SliceUi.box(Color(SliceUi.INK, 0.18), 4))
	for s in ["grabber", "grabber_highlight", "grabber_pressed"]:
		bar.add_theme_stylebox_override(s, SliceUi.box(Color(SliceUi.RED, 0.75), 4))
	bar.custom_minimum_size.x = 8
	sheet.add_child(_scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 4)
	_scroll.add_child(box)
	# no longer than what is written on it
	var fit := func():
		if is_instance_valid(_root) and is_instance_valid(sheet) and sheet.is_inside_tree(): # the page may be closed by now
			var most: float = _root.size.y - top - foot
			sheet.size.y = clampf(box.get_combined_minimum_size().y + 68.0, 150.0, most)
	box.minimum_size_changed.connect(func(): fit.call_deferred())
	_root.resized.connect(func(): fit.call_deferred())
	return box


func _go(c: Control = null) -> void:
	if c:
		_first = c
	if _first:
		_first.grab_focus.call_deferred()


func _writing(box: Control, t: String, size := 23, col := SliceUi.INK) -> Label:
	var l := SliceUi.label(box, t, SliceUi.body_font(), size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


# ------------------------------------------------------------------ input shared by all pages
func _process(dt: float) -> void:
	_quiet -= dt
	if page in ["moves", "credits"] and _scroll:
		var v := Input.get_axis("ui_up", "ui_down")
		_scroll.scroll_vertical += int(v * dt * 700.0)


func _input(ev: InputEvent) -> void:
	if page == "" or main.notes and main.notes.open:
		return
	if _waits:
		_catch(ev)
		return
	if SliceKeys.hit(ev, "ui_cancel") or SliceKeys.hit(ev, "s_pause") or (page == "moves" and SliceKeys.hit(ev, "s_moves")) or (page == "satchel" and SliceKeys.hit(ev, "s_bag")) or (page == "map" and SliceKeys.hit(ev, "s_map")):
		get_viewport().set_input_as_handled()
		if _back.is_valid():
			press_sound()
			_back.call()
	elif _tabs.size() > 1:
		var turn := 0
		if ev is InputEventJoypadButton and ev.pressed:
			turn = {JOY_BUTTON_LEFT_SHOULDER: -1, JOY_BUTTON_RIGHT_SHOULDER: 1}.get(ev.button_index, 0)
		elif ev is InputEventKey and ev.pressed and not ev.echo:
			turn = {KEY_Q: -1, KEY_E: 1}.get(ev.physical_keycode, 0)
		if turn != 0:
			get_viewport().set_input_as_handled()
			_tabs[posmod(_tab + turn, _tabs.size())].grab_focus()


# ------------------------------------------------------------------ the title
func title() -> void:
	_open("title", Callable())
	var logo := Control.new()
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	SliceUi.pin(logo, Control.PRESET_TOP_LEFT, Vector2(100, 70), Vector2(620, 250))
	logo.draw.connect(func():
		var f := SliceUi.title_font()
		SliceUi.draw_line(logo, Vector2(4, 26), "वानर", f, 46, SliceUi.SAFFRON)
		logo.draw_string_outline(f, Vector2(0, 158), "Vanara", HORIZONTAL_ALIGNMENT_LEFT, -1, 148, 12, Color(SliceUi.SHADE, 0.7))
		logo.draw_string(f, Vector2(3, 163), "Vanara", HORIZONTAL_ALIGNMENT_LEFT, -1, 148, Color("8a2416"))
		logo.draw_string(f, Vector2(0, 158), "Vanara", HORIZONTAL_ALIGNMENT_LEFT, -1, 148, SliceUi.LEAF_LIT)
		SliceUi.draw_line(logo, Vector2(6, 196), "Angada's journey through the Ramayana", SliceUi.body_font(), 25, SliceUi.IVORY, 5))
	_root.add_child(logo)
	var k := minf(1.0, _root.get_viewport_rect().size.y / 860.0)
	logo.position *= k
	logo.scale = Vector2.ONE * k
	var on: bool = main.level.progress.can_continue()
	var now: String = SliceCampaign.now() if SliceCampaign.begun() else SliceCampaign.first()
	var items := []
	if on:
		items = [["Continue", main.begin_from.bind("continue"), "", false, ""], ["New game", anew.bind("start", SliceCampaign.first()), "", false, "Start the story from its first level."]]
	elif SliceCampaign.begun():
		items = [["Continue", main.begin_from.bind("start", now), "", false, _named(now, SliceCampaign.title(now))]]
	else:
		items = [["Play", main.begin_from.bind("start", SliceCampaign.first()), "", false, "The story begins in a burning grove."]]
	if PolyGame.on and not PolyGame.old_land(): # the whole journey needs no level to try things in
		items.append(["Test level", anew.bind("start", "blocky_kishkindha") if on else main.begin_from.bind("start", "blocky_kishkindha"), "", false, "Angada and the four armies: every new thing in one place."])
	_column(items + [
		["Levels", journey, "", false, "Choose a level to play."],
		["Powers playground", main.begin_from.bind("start", "playground"), "", false, "Every power of the gods, no waiting, and enemies on nine kinds of ground."],
		["Level builder", levels.bind(title), "", false, "Build levels and boss battles of your own, and play them."],
		["Settings", settings.bind(title), "", false, "Buttons, picture, sound and text size."],
		["More", more.bind(title), "", false, "How to play, the stories, credits."],
		["Quit", func(): get_tree().quit(), "", false, "Leave the game. Your progress is saved."],
	], Vector2(100, (330 if not on else 318) * k), 380.0)
	if on:
		_first.set_meta("tells", _stands())
	var v := SliceUi.label(_root, "Playtest version %s" % ProjectSettings.get_setting("application/config/version"), SliceUi.body_font(), 18, Color(SliceUi.IVORY, 0.8), 5)
	SliceUi.pin(v, Control.PRESET_BOTTOM_RIGHT, Vector2(-460, -52), Vector2(430, 30))
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_go()


## The picture behind the home and loading screen. Any other picture may take its place:
## slice/ui/art/home.jpg (and loading.jpg, if the loading screen should have its own),
## 16:9, the left third quiet, for the menu lies there. Without one, the land itself is seen.
const HOME := "res://slice/ui/art/home.jpg"
func covers() -> bool:
	return PolyGame.on and ResourceLoader.exists(HOME)


func _picture(waits: bool) -> void:
	var file := "res://slice/ui/art/loading.jpg"
	if not waits or not ResourceLoader.exists(file):
		file = HOME
	if not covers():
		return
	var pic := TextureRect.new()
	pic.texture = load(file)
	pic.set_anchors_preset(Control.PRESET_FULL_RECT)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(pic)


## While another level is being built.
func wait_for(name_: String) -> void:
	_open("wait", Callable(), 0.0 if PolyGame.on and ResourceLoader.exists("res://slice/ui/art/home.jpg") else 1.0)
	_heading(name_, "Loading")


## What is not needed to play, on a page of its own.
func more(back: Callable) -> void:
	var home := more.bind(back)
	_open("more", back, 0.3)
	_heading("More", "", 96)
	var list := [
		["How to play", moves.bind(home), "", false, "Every move and its button."],
		["Stories", leaves.bind(home), "", false, "The people and places of the Ramayana, as you discover them."],
	]
	if back == title:
		list += [
			["Credits", credits.bind(home), "", false, "Who made this game."],
		]
	list.append(["My notes", feedback.bind(home), "", false, "Read, change or delete your notes and fun scores."])
	_column(list + [["Back", back, "", false, ""]], Vector2(100, 196), 440.0)
	_go()


# ------------------------------------------------------------------ the levels (level_page.gd)
func journey(at := -1) -> void:
	_open("journey", title)
	SliceLevelPage.new().build(self, at)


## Where he is: the level, the last lamp, how long he has played.
## "Chapter 3: Four Months of Rain"
func _named(id: String, title_: String) -> String:
	return "%s: %s" % [SliceChapters.called(SliceChapters.of(id)), title_] if SliceCampaign.has(id) else title_


func _stands() -> String:
	var r := SliceSave.fit(main.level.progress.run(), SliceProgress.RUN)
	return "%s\n%s   ·   %s played" % [_named(r.level, SlicePlan.open(r.level).title), r.place, clock(r.time)]


static func clock(secs: float) -> String:
	return "%d:%02d" % [int(secs) / 60, int(secs) % 60]


## One place in the story is kept at a time: ask before another takes it.
func anew(place: String, level := "") -> void:
	var pr: SliceProgress = main.level.progress
	if not pr.can_continue():
		main.begin_from(place, level)
		return
	var on := SlicePlan.open(pr.run().level)
	var to := SlicePlan.open(level if level != "" else "prologue")
	var new_game := page == "title"
	var back: Callable = title if new_game else journey.bind(maxi(1, int(to.d.chapter)))
	_open("anew", back, 0.35)
	_heading("Start a new game?" if new_game else "Start this level over?" if to.id == on.id else "Play another level?", "", 96)
	var box := _sheet(100.0, 190.0, 620.0, 300.0)
	box.add_theme_constant_override("separation", 10)
	_writing(box, "You are in the middle of a level. This place in it will be lost:", 24)
	_writing(box, _stands(), 25, SliceUi.RED)
	_writing(box, "You keep your satchel, your weapons, your blessings and every level you have finished.", 24)
	_column([["Keep my place", back], ["New game" if new_game else "Start over" if to.id == on.id else "Play " + to.title, main.begin_from.bind(place, level)]], Vector2(100, 516), 560.0)
	_go()


## A line at the foot of the title that fades by itself.
func say(t: String) -> void:
	var l := SliceUi.label(_root, t, SliceUi.body_font(), 22, SliceUi.GOLD, 6)
	SliceUi.pin(l, Control.PRESET_BOTTOM_RIGHT, Vector2(-760, -92), Vector2(730, 34))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var tw := l.create_tween()
	tw.tween_interval(9.0)
	tw.tween_property(l, "modulate:a", 0.0, 1.5)


# ------------------------------------------------------------------ the moves
func moves(back: Callable) -> void:
	_open("moves", back, 0.3)
	SliceCoach.learned["moves"] = true
	main.save_settings()
	_heading("How to play")
	var box := _sheet(90.0, 136.0, 90.0)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 30)
	box.add_child(cols)
	var sides: Array[VBoxContainer] = []
	for i in 2 if _root.get_viewport_rect().size.x >= 1500.0 else 1:
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.size_flags_stretch_ratio = 1.0
		v.add_theme_constant_override("separation", 0)
		cols.add_child(v)
		sides.append(v)
	for i in MOVES.size():
		var v := sides[0 if i < 2 or _root.get_viewport_rect().size.x < 1500.0 else 1]
		v.add_child(SliceRow.make("head", MOVES[i][0]))
		for m in MOVES[i][1]:
			var r := Control.new()
			r.custom_minimum_size.y = 43
			r.draw.connect(func():
				var w := SliceUi.line_width(m[0], SliceUi.body_font(), 21)
				SliceUi.draw_line(r, Vector2(150 - w, 22), m[0], SliceUi.body_font(), 21, SliceUi.INK)
				SliceUi.draw_line(r, Vector2(170, 22), SliceDevotion.plain(m[1]), SliceUi.body_font(), 22, SliceUi.INK))
			r.add_to_group("shows_buttons")
			v.add_child(r)
	if not back.is_valid():
		_back = main.toggle_pause


# ------------------------------------------------------------------ the map
func chart(back: Callable) -> void:
	_open("map", back, 0.55)
	main.hud.set_play_visible(false)
	_heading("Map", _named(main.level.plan.id, main.level.plan.title), 34.0)
	var side := Control.new()
	side.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	side.offset_left = 102
	side.offset_right = 520
	side.offset_top = 150
	var font := SliceUi.body_font()
	side.draw.connect(func():
		var y := 14.0
		for o in main.level.objectives.list:
			SliceChart.sign_(side, Vector2(14, y), 11.0, o.kind)
			SliceUi.draw_line(side, Vector2(42, y), o.goal, SliceUi.title_font(), 25, SliceUi.IVORY)
			if o.state != "":
				SliceUi.draw_line(side, Vector2(42, y + 29), o.state, font, 20, SliceUi.GOLD)
				y += 26.0
			y += 44.0
		y += 18.0
		SliceUi.divider(side, Vector2(150, y), 140.0, SliceUi.LEAF)
		_map_rest = y + 26.0)
	_root.add_child(side)
	var tale := VBoxContainer.new()
	tale.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tale.add_theme_constant_override("separation", 8)
	SliceUi.pin(tale, Control.PRESET_TOP_LEFT, Vector2(102, 330), Vector2(410, 400))
	_root.add_child(tale)
	var name_ := SliceUi.label(tale, "", SliceUi.title_font(), 28, SliceUi.GOLD, 0)
	var kind := SliceUi.label(tale, "", font, 19, SliceUi.LEAF_LIT, 0)
	var text := SliceUi.label(tale, "", font, 22, SliceUi.IVORY, 0)
	for l: Label in [name_, kind, text]:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 410
	var tell := func(o: Dictionary):
		if o.is_empty():
			var f: float = main.level.finds.share()
			name_.text = "The land you have seen"
			kind.text = "%d%% of this land found" % int(f * 100.0)
			text.text = "Point at a sign to read about it. Bare paper is land you have not seen yet. Climb to a high place with a flag to reveal much of it at once."
		else:
			name_.text = o.name
			kind.text = {"look": "Lookout", "stone": "For Bhakti", "place": "A place to climb", "far": "Beyond this land"}.get(o.kind, SliceObjectives.KINDS.get(o.kind, {"name": ""}).name) + ("  ·  done" if o.done and o.kind in ["quiet", "side", "story", "camp"] else "")
			text.text = o.tells
	var sheet := SliceAtlas.new()
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheet.offset_left = 550
	sheet.offset_top = 34
	sheet.offset_right = -50
	sheet.offset_bottom = -34
	_root.add_child(sheet)
	sheet.setup(main.hud.chart)
	sheet.picked.connect(tell)
	tell.call({})
	side.item_rect_changed.connect(func(): tale.position.y = maxf(300.0, _map_rest + 150.0))


# ------------------------------------------------------------------ the satchel
func satchel(back := Callable(), at := "") -> void:
	if not back.is_valid():
		back = main.toggle_pause
	_open("satchel", back, 0.42)
	main.hud.set_play_visible(false) # its strip of goods lies where the signs are
	SliceCoach.learned["bag"] = true
	main.save_settings()
	_heading("Satchel", "", 34.0)
	var p := SliceSatchel.new()
	p.menu = self
	p.back = back
	p.build(_root, at)


# ------------------------------------------------------------------ devotion
func bhakti(back: Callable, at := "") -> void:
	_open("bhakti", back, 0.42)
	main.hud.set_play_visible(false)
	_heading("Bhakti", "", 34.0)
	var p := SliceDevotionPage.new()
	p.menu = self
	p.build(_root, at)


## The ways to play: Veera, Dhanvin, Bhakta (slice/styles).
func ways(back: Callable, at := "") -> void:
	_open("ways", back, 0.42)
	main.hud.set_play_visible(false)
	_heading("Your way", "", 34.0)
	var p := SliceStylesPage.new()
	p.menu = self
	p.build(_root, at)


# ------------------------------------------------------------------ settings
func settings(back: Callable, tab := 0) -> void:
	_open("settings", back, 0.3)
	_heading("Settings")
	var box: VBoxContainer
	var col := _column([["Help and comfort", Callable()], ["Buttons", Callable()], ["Picture", Callable()], ["Sound", Callable()], ["Xbox controller", Callable()]], Vector2(70, 146), 320.0)
	box = _sheet(470.0)
	_tabs = col.get_children().filter(func(x): return x is SliceLeafButton)
	for i in _tabs.size():
		_tabs[i].focus_entered.connect(_settings_page.bind(box, i))
		_tabs[i].pressed.connect(func():
			for r in box.get_children():
				if r is SliceRow and r.focus_mode == Control.FOCUS_ALL:
					r.grab_focus()
					return)
	_tab = -1
	_go(_tabs[tab])


func _settings_page(box: VBoxContainer, i: int) -> void:
	if _tab == i:
		return
	_tab = i
	_scroll.scroll_vertical = 0
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	var s: Dictionary = main.settings
	var put := func(kind: String, t: String, key: String, options := []) -> SliceRow:
		var v: Variant = s[key]
		var r := SliceRow.make(kind, t, int(v) if kind == "choice" else v, options)
		r.changed.connect(func(x): main.change(key, bool(x) if s[key] is bool else x))
		box.add_child(r)
		return r
	match i:
		0:
			box.add_child(SliceRow.make("head", "How hard it is"))
			var hard: SliceRow = put.call("choice", "Difficulty", "difficulty", SliceDifficulty.KINDS.map(func(k): return k.name))
			box.add_child(SliceRow.make("note", "How hard enemies hit and how much they endure. Change it whenever you like."))
			var timing: SliceRow = put.call("slider", "Parry timing", "parry_timing", [1, SliceDifficulty.TIMING.size()])
			hard.changed.connect(func(_x):
				timing.value = s.parry_timing
				timing.queue_redraw())
			box.add_child(SliceRow.make("note", "1 is easy, 10 is very hard. Choosing a difficulty sets it (%s). Then move it as you like." % ", ".join(SliceDifficulty.KINDS.map(func(k): return "%s %d" % [k.name, k.timing]))))
			box.add_child(SliceRow.make("head", "Help while you play"))
			put.call("choice", "Teach me the moves as I play", "hints", ["No", "Yes"])
			put.call("choice", "Button hints on screen", "buttons", ["Hidden", "Shown"])
			var again := SliceRow.make("go", "Show all lessons again")
			again.on_press = func():
				SliceCoach.learned.clear()
				main.save_settings()
				again.words = "Done. The lessons will appear again as you play"
				again.queue_redraw()
			box.add_child(again)
			box.add_child(SliceRow.make("head", "Comfort"))
			put.call("choice", "Text size", "text", ["Normal", "Large", "Largest"])
			put.call("choice", "Crouch button", "hold_crouch", ["Press once", "Hold down"])
			put.call("choice", "Calm camera (slow turns, no shake)", "calm", ["Off", "On"])
			put.call("choice", "Turn the camera a little (right stick, or middle mouse button held)", "free_look", ["Off", "On"])
			put.call("choice", "Camera shake on heavy hits", "shake", ["Off", "On"])
			put.call("choice", "Lightning flashes", "flashes", ["Off", "On"])
		1:
			_layout_row(box, false)
			_layout_row(box, true)
			box.add_child(SliceRow.make("note", "Every layout remembers what you change in it, so you can go back and forth between them."))
			box.add_child(SliceRow.make("head", "Change a button"))
			box.add_child(SliceRow.make("note", "Choose a move, then press its new button. %s leaves it as it was." % ("Menu" if SliceKeys.pad else "Esc")))
			for a in SliceKeys.ACTIONS:
				if not a[4]:
					continue
				var r := SliceRow.make("keys", SliceDevotion.plain(a[1]), a[0])
				r.part = 1 if SliceKeys.pad else 0
				r.on_press = _wait_for.bind(r)
				box.add_child(r)
			var reset := SliceRow.make("go", "Restore the original buttons of these two layouts")
			reset.on_press = func():
				SliceKeys.restore()
				_new_buttons(box)
			box.add_child(reset)
		2:
			put.call("choice", "Display", "fullscreen", ["Windowed", "Full screen"])
			put.call("choice", "Graphics", "quality", ["Low, fastest", "Medium", "High"])
			box.add_child(SliceRow.make("note", "Low is for weaker computers. The number of plants changes when the next level opens, the rest at once."))
			put.call("slider", "Camera distance", "camera")
			box.add_child(SliceRow.make("note", "50 is the usual distance. Lower is closer to Angada, higher shows more of the land."))
			put.call("choice", "Show frames per second", "fps", ["No", "Yes"])
		3:
			put.call("slider", "Master volume", "master")
			put.call("slider", "Music", "music")
			put.call("slider", "Effects", "effects")
		4:
			_layout_row(box, true)
			box.add_child(SlicePadPage.new())
			put.call("choice", "Vibration", "vibration", ["Off", "Gentle", "Normal", "Strong"])
			put.call("choice", "Stick dead zone", "dead_zone", ["Small", "Normal", "Large"])
			put.call("slider", "Right stick speed when aiming", "aim_speed")
			put.call("choice", "Right stick up and down", "aim_invert", ["Normal", "Turned over"])
			box.add_child(SliceRow.make("note", "Change any button under Buttons. A drifting stick needs a larger dead zone."))


## Choosing among the ready-made layouts (SliceKeys.LAYOUTS).
func _layout_row(box: VBoxContainer, on_pad: bool) -> void:
	var kind := "pad" if on_pad else "kb"
	var r := SliceRow.make("choice", "Controller layout" if on_pad else "Keyboard and mouse layout", SliceKeys.slot[kind], SliceKeys.LAYOUTS[kind].map(func(l): return l.name))
	r.changed.connect(func(n: int):
		SliceKeys.choose(n, on_pad)
		_new_buttons(box))
	box.add_child(r)


func _new_buttons(box: Control) -> void:
	main.save_settings()
	get_tree().call_group("shows_buttons", "queue_redraw")
	for q in box.get_children():
		q.queue_redraw()


func _wait_for(r: SliceRow) -> void:
	_waits = r
	_asked = ""
	_squeezed = ""
	r.waiting = true
	r.add_to_group("menu_waits")
	_quiet = 0.25


## The next button pressed becomes the new one. If another move has it, the
## row says which, and the same button once more makes the two change places. Esc or Start leaves it as it was.
func _catch(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion:
		return
	get_viewport().set_input_as_handled()
	if _squeezed != "" and ev is InputEventJoypadMotion and ev.axis == int(_squeezed.substr(2).left(-1)):
		if absf(ev.axis_value) < 0.3:
			_squeezed = ""
		return
	if _quiet > 0.0:
		return
	var out: bool = ev is InputEventKey and ev.pressed and ev.physical_keycode == KEY_ESCAPE or ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_START
	var code := "" if out else SliceKeys.from_event(ev, _waits.part == 1)
	if not out and code == "":
		return
	if code != "":
		var p := SliceKeys.plan(_waits.value, code, _waits.part == 1)
		if p.has("no") or not p.with.is_empty() and _asked != code:
			_asked = "" if p.has("no") else code
			_squeezed = code if code.begins_with("a:") else ""
			_waits.warn = p.no + " Press another." if p.has("no") else "%s %s it. Press again to swap." % [" and ".join(p.with.map(SliceKeys.title)), "has" if p.with.size() == 1 else "have"]
			_waits.queue_redraw()
			tick_sound()
			return
		SliceKeys.rebind(_waits.value, code, _waits.part == 1)
		main.save_settings()
		get_tree().call_group("shows_buttons", "queue_redraw")
		press_sound()
	var r := _waits
	r.warn = ""
	r.waiting = false
	r.remove_from_group("menu_waits")
	for q in r.get_parent().get_children():
		q.queue_redraw()
	_quiet = 0.2
	_let_go.call_deferred()


func _let_go() -> void:
	_waits = null


# ------------------------------------------------------------------ who made it
func credits(back: Callable) -> void:
	_open("credits", back, 0.3)
	_heading("Credits")
	var box := _sheet(90.0, 136.0, 90.0)
	box.add_theme_constant_override("separation", 7)
	_writing(box, "Vanara is made by Reddy with Claude. The Ramayana it tells is Valmiki's.", 25, SliceUi.RED)
	_writing(box, "Shuka is Ravana's spy in Valmiki's Ramayana. The fight in the grove is a side story written for this game.", 22)
	var f := FileAccess.open("res://slice/assets/credits.json", FileAccess.READ)
	var d: Variant = JSON.parse_string(f.get_as_text()) if f else null
	var seen := {}
	for p in SliceStory.read("pictures").values():
		if p is Dictionary and not seen.has(p.source):
			seen[p.source] = true
			_writing(box, "Painting:  %s  (public domain, %s)" % [p.source, p.line], 19, SliceUi.INK)
	if d is Dictionary:
		for a in d.assets:
			_writing(box, "%s:  %s  (%s)" % [str(a.use).left(1).to_upper() + str(a.use).substr(1), a.source, a.licence], 19, SliceUi.INK)


# ------------------------------------------------------------------ leaves of lore
## Every leaf found so far, and how many are still out there.
func leaves(back: Callable) -> void:
	_open("leaves", back, 0.45)
	var all: Array = SliceStory.read("cards").order
	var have := SliceStory.found()
	_heading("Stories", "%d of %d found" % [all.filter(func(id): return id in have).size(), all.size()], 40.0)
	var items := []
	for id in all:
		items.append([SliceStory.card(id).title if id in have else "Not found yet", Callable(), "", not id in have])
	var col := _column(items, Vector2(70, 148), 400.0)
	var box := _sheet(540.0, 60.0, 70.0, 76.0)
	var kids := col.get_children().filter(func(x): return x is SliceLeafButton)
	for i in kids.size():
		kids[i].focus_entered.connect(_leaf_page.bind(box, all[i]))
	_go(kids[maxi(0, all.find_custom(func(id): return id in have))])


func _leaf_page(box: VBoxContainer, id: String) -> void:
	_scroll.scroll_vertical = 0
	if id in SliceStory.found():
		return SliceLoreLeaf.write(box, id, 316.0)
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	_writing(box, "You have not found this story yet. Look for palm leaves tied with a red cord, speak with people, and finish what you begin.", 24)


## One leaf, just picked up.
func leaf(id: String) -> void:
	_open("leaf", main.toggle_pause, 0.45)
	var wide := minf(980.0, _root.get_viewport_rect().size.x - 160.0)
	var side := (_root.get_viewport_rect().size.x - wide) * 0.5
	SliceLoreLeaf.write(_sheet(side, 56.0, side, 124.0), id, 276.0)
	_column([["Return to the game", main.toggle_pause]], Vector2(side, _root.get_viewport_rect().size.y - 118.0), 300.0)
	_go()


# ------------------------------------------------------------------ pause
func pause() -> void:
	_open("pause", main.toggle_pause, 0.35)
	_heading("Paused", "", 96)
	var last := ["Main menu", "Your progress is saved."] if not SliceDesk.trying else ["Main menu", ""] if SliceDesk.only_play else ["Back to building", ""]
	_column([
		["Resume", main.toggle_pause, "", false, "Back to the game."],
		["Add a note", func(): main.notes.begin(), "F8", false, "What is wrong here, or good? Point at it and tap a few words. F8 does it at any moment."],
		["Map", chart.bind(pause), SliceKeys.words("s_map"), false, "Where you are and where to go."],
		["Satchel", satchel.bind(pause), SliceKeys.words("s_bag"), false, "Make medicine, traps and weapons."],
		["Your way", ways.bind(pause), "", false, "Learn new moves, and fight your own way."],
		["Bhakti", bhakti.bind(pause), "", false, "Your good deeds and blessings."],
		["Settings", settings.bind(pause), "", false, "Buttons, picture, sound and text size."],
		["More", more.bind(pause), "", false, "Your notes, how to play, the stories."],
		["Try things here", ground, "", false, "The boss, day or night, start afresh, the gallery."] if main.level.playground else ["Return to the last lamp", main.last_light, "", false, "Go back to the last lamp you lit."],
		[last[0], main.leave, "", false, last[1]],
	], Vector2(100, 196), 440.0)
	if main.level.mode == "play":
		if main.hud.board.visible: # in a great moment it is hidden already, and stays so afterwards
			main.hud.set_play_visible(false)
			_hid = true
			_news(0.0)
		_to_do()
	_go()


## The card of a grown power lies where the words beside the buttons are.
func _news(a: float) -> void:
	if main.level.gifts and main.level.gifts.news:
		main.level.gifts.news.modulate.a = a


## All he has to do, at the right: each goal, and the whole list of steps of which the screen shows only the present one.
func _to_do() -> void:
	var goals: Array = main.level.objectives.list
	if goals.is_empty():
		return
	var g: SliceGuide = main.level.guide
	var lines: Array = g.list if g and g.kept else []
	var under := maxi(0, goals.find_custom(func(o): return g != null and o.id == "done:" + g.of))
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	const WIDE := 380.0
	SliceUi.pin(c, Control.PRESET_TOP_RIGHT, Vector2(-WIDE - 90.0, 150), Vector2(WIDE + 90.0, 600))
	_root.add_child(c)
	c.draw.connect(func():
		var f := SliceUi.body_font()
		var all := [] # [row, size, colour, how far down, sign]
		for i in goals.size():
			var o: Dictionary = goals[i]
			var rows := SliceHud.rows_of(("Side goal: " if o.get("small", false) else "") + o.goal, SliceUi.title_font(), 26, WIDE)
			for k in rows.size():
				all.append([rows[k], 26, SliceUi.IVORY, 32.0, o.kind if k == 0 else ""])
			if o.state != "":
				all.append([o.state, 20, SliceUi.GOLD, 28.0, ""])
			if i == under:
				for n in lines.size():
					var own := SliceHud.rows_of(lines[n], f, 21, WIDE)
					var here: bool = n >= g.at_step and n <= g.till_step
					for k in own.size():
						all.append([own[k], 21, SliceUi.GOLD if here else Color(SliceUi.IVORY, 0.6 if n < g.at_step else 0.85), 30.0 if k < own.size() - 1 else 38.0, ("_done" if n < g.at_step else "_now" if here else "_next") if k == 0 else ""])
			all[-1][3] += 18.0
		var tall := 40.0
		for q in all:
			tall += q[3]
		var small := minf(1.0, (c.get_viewport_rect().size.y - 230.0) / tall)
		c.draw_set_transform(Vector2(c.size.x * (1.0 - small), 0), 0.0, Vector2.ONE * small)
		SliceUi.veil(c, Rect2(-50, -36, c.size.x + 50, tall + 16.0), 0.8, true, false)
		var y := 0.0
		for q in all:
			var at := Vector2(20, y)
			match q[4]:
				"": pass
				"_done": c.draw_polyline(PackedVector2Array([at + Vector2(-7, 0), at + Vector2(-2, 6), at + Vector2(8, -7)]), SliceUi.GREEN, 3.0, true)
				"_now": c.draw_circle(at, 7.0, SliceUi.GOLD, true, -1.0, true)
				"_next": c.draw_arc(at, 6.0, 0.0, TAU, 20, Color(SliceUi.IVORY, 0.6), 2.0, true)
				_: SliceChart.sign_(c, at, 11.0, q[4])
			SliceUi.draw_line(c, Vector2(46, y), q[0], SliceUi.title_font() if q[1] == 26 else f, q[1], q[2], 5)
			y += q[3])


## What the keys T, Y, N, P and Backspace do in the playground, for whoever holds a gamepad.
func ground() -> void:
	_open("ground", pause, 0.35)
	_heading("Powers playground")
	var pg: SlicePlayground = main.level.playground
	var go := func(what: Callable) -> Callable: return func():
		main.toggle_pause()
		what.call()
	var items := [
		["Where to try this power", go.call(func(): pg.go_to(SlicePlayground.SPOT[pg.lv.gifts.now()])), "", false, "Takes you to a place made for the power you hold."],
		["The camp under the trees", go.call(func(): pg.go_to(SlicePlayground.GROVE)), "", false, "Leap from crown to crown and drop on the guards."],
		["The boss", go.call(pg.to_boss), "", false, "Mahaparshva waits in the ring."],
		["Day or night", go.call(pg.turn_night), "", false, ""],
		["Start afresh", go.call(pg.afresh), "", false, "Everything as it was."],
	]
	if pg.gallery:
		items.append(["Gallery of every character", go.call(func(): pg.go_to(SlicePlaygroundGallery.ENTRY)), "", false, ""])
	_column(items, Vector2(100, 196), 440.0)
	_go()


## The notes he has made with F8 and his fun scores: to read, change, delete, and to hand over.
func feedback(back: Callable) -> void:
	_open("feedback", back, 0.45)
	_heading("My notes", "Kept beside the game, in the folder \"feedback\"")
	var here: Callable = feedback.bind(back)
	var acts := [
		["Pack my notes", func():
			var to := SliceNotes.pack() if SliceNotes.count() > 0 else ""
			if to == "":
				say("There are no notes yet" if SliceNotes.count() == 0 else "The zip could not be made")
			else:
				say("Packed: " + to.get_file())
				OS.shell_show_in_file_manager(to)],
		["Open the folder", SliceNotes.show_folder], ["Back", back],
	]
	if main.level.mode == "play":
		acts.push_front(["Add a note here", func():
			pause()
			main.notes.begin()])
	_column(acts, Vector2(100, 200), 380.0)
	var box := _sheet(540.0, 150.0, 90.0)
	var all := SliceNoteWords.all(SliceNotes.folder())
	if all.is_empty():
		_writing(box, "No notes yet. Press F8 at any moment of the game, or choose \"Add a note\" in the pause menu: the game stops, you click what you mean, and tap a few words.", 24)
	for n in all.slice(0, 300):
		var t: String = SliceNoteWords.line(n)
		var r := SliceRow.make("go", t if t.length() < 62 else t.left(60) + "...", null, [], "%s   %s" % [n.get("level_name", ""), str(n.get("when", "")).replace("T", " ").left(16)])
		r.on_press = func(): main.notes.change(n, here)
		box.add_child(r)
	_go()


# ------------------------------------------------------------------ the last page
func finished(stats: Dictionary) -> void:
	_open("finished", main.leave, 0.35)
	var bye: Dictionary = main.level.plan.farewell()
	_heading(bye.page, bye.kicker)
	var box := _sheet(740.0, 150.0, 90.0, 200.0)
	box.add_theme_constant_override("separation", 10)
	_writing(box, bye.says, 26)
	for r in [] if bye.get("quiet", false) else [["Time", clock(stats.time)], ["Enemies defeated", str(stats.kills)], ["Falls", str(stats.deaths)]]:
		var row := Control.new()
		row.custom_minimum_size.y = 46
		row.draw.connect(func():
			SliceUi.draw_line(row, Vector2(4, 23), r[0], SliceUi.body_font(), 25, SliceUi.INK)
			var w := SliceUi.line_width(r[1], SliceUi.title_font(), 32)
			SliceUi.draw_line(row, Vector2(row.size.x - w - 8, 23), r[1], SliceUi.title_font(), 32, SliceUi.RED))
		box.add_child(row)
	var next := SliceCampaign.after(main.level.plan.id) if not SliceDesk.trying else ""
	var on: Array = [["Next: " + SliceCampaign.title(next), main.begin_from.bind("start", next)]] if next != "" else []
	_column(on + [["Main menu" if not SliceDesk.trying else "Main menu" if SliceDesk.only_play else "Back to building", main.leave], ["Credits", credits.bind(finished.bind(stats))]], Vector2(100, 200), 600.0)
	# he may still be jumping about: that must not choose anything
	var first := _first
	get_tree().create_timer(0.9).timeout.connect(func():
		if is_instance_valid(first) and page == "finished":
			first.grab_focus())


# ------------------------------------------------------------------ the level editor's list
var _doomed := "" ## the level that goes when it is asked for once more


func levels(back: Callable) -> void:
	_open("levels", back)
	_heading("Level builder", "Make levels of your own, with mouse and keyboard")
	_column([["A new level", main.edit.bind("")], ["Back", back]], Vector2(100, 200), 380.0)
	var box := _sheet(540.0, 150.0, 90.0)
	var own := []
	for id in SlicePlan.list().filter(func(i): return i.begins_with("my_")):
		own.append(SlicePlan.open(id))
	box.add_child(SliceRow.make("head", "Your levels"))
	if own.is_empty():
		box.add_child(SliceRow.make("note", "None yet. Begin a new one, or change a copy of one below."))
	for p: SlicePlan in own:
		var r := SliceRow.make("go", p.title, null, [], "Edit" if p.trouble == "" else p.trouble)
		r.on_press = main.edit.bind(p.id)
		box.add_child(r)
		if p.trouble == "":
			var play := SliceRow.make("go", "      Play it")
			play.on_press = main.edit.bind(p.id, true)
			box.add_child(play)
			var again := SliceRow.make("go", "      Copy it")
			again.on_press = func():
				SliceDesk.copy(p.id)
				levels(back)
			box.add_child(again)
		var gone := SliceRow.make("go", "      Delete it", null, [], "" if _doomed != p.id else "Press again to delete it")
		gone.on_press = func():
			if _doomed == p.id:
				SliceDesk.discard(p.id)
				_doomed = ""
			else:
				_doomed = p.id
			levels(back)
		box.add_child(gone)
	box.add_child(SliceRow.make("head", "The game's levels"))
	box.add_child(SliceRow.make("note", "You change a copy. The original stays as it is, and can always be brought back."))
	for n in range(1, SliceChapters.ALL.size() + 1): # those of the journey, in its order
		box.add_child(SliceRow.make("head", "%s. %s" % [SliceChapters.called(n), SliceChapters.ALL[n - 1].name]))
		for l: Dictionary in SliceChapters.ALL[n - 1].levels:
			for id: String in l.parts:
				var own_ := SliceOwnLevels.has(id)
				var r := SliceRow.make("go", l.name + ("" if l.parts.size() == 1 else ", part %d" % (l.parts.find(id) + 1)), null, [], "Edit a copy" if not own_ else "Your version is in the game now. Edit a new copy of the original")
				r.on_press = main.edit.bind(id)
				box.add_child(r)
				if own_:
					var home := SliceRow.make("go", "      Bring the original back into the game")
					home.on_press = func():
						if not main.original_back(id):
							say("This could not be saved. Is the disk full?")
						levels(back)
					box.add_child(home)
	_go()
