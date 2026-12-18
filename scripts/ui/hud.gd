class_name Hud
extends CanvasLayer
## On-screen display while playing: health petals, Bhakti meter, objective,
## messages, the "[E] Talk" bubble, powers, inventory, speech boxes,
## the crafting bench and the pause menu.

signal pause_action(what: String)

var world: World
var canvas: Control
var toasts: Array = []
var dialog := {}            # {who, lines, i, done}
var craft_panel: PanelContainer
var pause_panel: PanelContainer
var paused := false
var _font: Font
const INK := Color("2b1d14")
const PAPER := Color("fffdf4")


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_font = ThemeDB.fallback_font
	canvas = Control.new()
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(_draw_hud)
	add_child(canvas)


func blocking() -> bool:
	return not dialog.is_empty() or (craft_panel != null and craft_panel.visible) or paused


func toast(s: String, t := 3.0) -> void:
	toasts.append({"s": s, "t": t})
	if toasts.size() > 4:
		toasts.pop_front()


func show_dialog(who: String, lines: Array, done: Callable) -> void:
	dialog = {"who": who, "lines": lines, "i": 0, "done": done, "t": 0.0}
	Sfx.play("talk")


func _process(dt: float) -> void:
	for t in toasts:
		t.t -= dt
	toasts = toasts.filter(func(t): return t.t > 0.0)
	if not dialog.is_empty():
		dialog.t += dt
	canvas.queue_redraw()


func _unhandled_input(ev: InputEvent) -> void:
	if world == null or world.edit_mode:
		return
	if not dialog.is_empty():
		var adv: bool = ev.is_action_pressed("use") or ev.is_action_pressed("jump") or ev.is_action_pressed("attack") \
			or (ev is InputEventKey and ev.pressed and ev.keycode == KEY_ENTER)
		if adv:
			get_viewport().set_input_as_handled()
			var line: String = dialog.lines[dialog.i]
			if dialog.t * 60.0 < line.length():
				dialog.t = 999.0   # show the whole line at once
				return
			dialog.i += 1
			dialog.t = 0.0
			Sfx.play("talk")
			if dialog.i >= dialog.lines.size():
				var cb: Callable = dialog.done
				dialog = {}
				if cb.is_valid():
					cb.call()
		return
	if ev.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if craft_panel and craft_panel.visible:
			craft_panel.visible = false
		else:
			set_paused(not paused)
	elif ev.is_action_pressed("craft") and not paused:
		if craft_panel and craft_panel.visible:
			craft_panel.visible = false
		else:
			var near: bool = world.nearest_ent(world.player.position, 90.0, func(e): return e.data.get("type") == "bench") != null
			if near:
				open_crafting()
			else:
				toast("Find a workbench to craft (look for the bench with tools)", 2.0)


# ------------------------------------------------------------------ pause
func set_paused(on: bool) -> void:
	paused = on
	if pause_panel == null:
		pause_panel = _panel("Paused")
		var box: VBoxContainer = pause_panel.get_child(0)
		for item in [["Resume", "resume"], ["Restart level", "restart"], ["Options (volume, screen)", "options"], ["Controls", "controls"], ["Open this level in the editor", "editor"], ["Quit to main menu", "menu"]]:
			var b := _button(item[0])
			var what: String = item[1]
			b.pressed.connect(func(): _pause_pick(what))
			box.add_child(b)
		add_child(pause_panel)
	pause_panel.visible = on
	if on:
		(pause_panel.get_child(0).get_child(1) as Button).grab_focus()


func _pause_pick(what: String) -> void:
	Sfx.play("click")
	if what == "resume":
		set_paused(false)
	elif what == "options":
		var op := Options.make(func(): pass)
		add_child(op)
	elif what == "controls":
		show_dialog("Controls", [
			"Move: WASD, arrow keys, gamepad stick, or hold the right mouse button to walk toward the pointer.",
			"Space: jump (press again in the air to double jump). Jump near a swing branch to tail-swing. Jump into a tree to hide.",
			"J or left click: attack with the weapon in your hand (melee: 3-hit combo; sling and bow: shoot where the mouse points, or where you face). Attack in the air: ground slam. Shift: dodge roll.",
			"R / F or mouse wheel (gamepad: D-pad left/right): switch weapon. Craft new weapons at a workbench with C; they appear in the weapon bar, bottom right.",
			"E: talk, shake trees, pick up stones, light diyas, spare enemies. Attack while carrying a stone throws it.",
			"Q: use power, Tab: change power. 1, 2, 3: medicines. C: craft at a workbench. F2: level editor. Esc: pause.",
		], Callable())
	else:
		set_paused(false)
		pause_action.emit(what)


func _panel(title: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.theme = Game.ui_theme()
	var sb := StyleBoxFlat.new()
	sb.bg_color = PAPER
	sb.border_color = INK
	sb.set_border_width_all(5)
	sb.set_corner_radius_all(18)
	sb.content_margin_left = 30
	sb.content_margin_right = 30
	sb.content_margin_top = 20
	sb.content_margin_bottom = 24
	p.add_theme_stylebox_override("panel", sb)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	p.add_child(box)
	var l := Label.new()
	l.text = title
	l.add_theme_font_size_override("font_size", 40)
	l.add_theme_color_override("font_color", INK)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(l)
	return p


static func _button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(380, 50)
	b.add_theme_font_size_override("font_size", 26)
	return b


# ------------------------------------------------------------------ crafting
func open_crafting() -> void:
	if craft_panel:
		craft_panel.queue_free()
	craft_panel = _panel("Workbench")
	var box: VBoxContainer = craft_panel.get_child(0)
	var inv: Dictionary = Game.progress.inventory
	var items: Dictionary = Game.catalog.get("items", {})
	var have := Label.new()
	var parts := []
	for k in inv:
		if int(inv[k]) > 0:
			parts.append("%s x%d" % [items.get(k, k), int(inv[k])])
	have.text = "You have: " + (", ".join(parts) if parts.size() else "nothing yet. Shake trees for wood!")
	have.autowrap_mode = TextServer.AUTOWRAP_WORD
	have.custom_minimum_size = Vector2(640, 0)
	have.add_theme_color_override("font_color", INK)
	box.add_child(have)
	for r in Game.catalog.get("recipes", []):
		var need := []
		for k in r.need:
			need.append("%s x%d" % [items.get(k, k), int(r.need[k])])
		var owned: bool = Game.progress.gear.get(r.id, false)
		var b := _button("%s%s  (%s)" % [r.name, "  [made]" if owned else "", ", ".join(need)])
		b.custom_minimum_size = Vector2(640, 44)
		b.add_theme_font_size_override("font_size", 20)
		b.tooltip_text = r.desc
		b.disabled = owned or not _can_craft(r)
		b.pressed.connect(func(): _craft(r))
		box.add_child(b)
	var close := _button("Close (Esc)")
	close.pressed.connect(func(): craft_panel.visible = false)
	box.add_child(close)
	add_child(craft_panel)


func _can_craft(r: Dictionary) -> bool:
	if r.has("bhakti") and Game.bhakti_level() < int(r.bhakti):
		return false
	for k in r.need:
		if k == "stone":
			if not world.player.carry:
				return false
		elif int(Game.progress.inventory.get(k, 0)) < int(r.need[k]):
			return false
	return true


func _craft(r: Dictionary) -> void:
	for k in r.need:
		if k == "stone":
			world.player.carry = false
		else:
			Game.progress.inventory[k] = int(Game.progress.inventory[k]) - int(r.need[k])
	Game.progress.gear[r.id] = true
	if Game.catalog.get("weapons", {}).has(r.id):
		Game.progress.weapon = r.id
		toast("Crafted and equipped: %s. Switch weapons with R / F or the mouse wheel." % r.name, 4.0)
	else:
		toast("Crafted: %s. %s" % [r.name, r.desc], 3.0)
	Game.save_progress()
	Sfx.play("power")
	open_crafting()


# ------------------------------------------------------------------ drawing
func _txt(at: Vector2, s: String, size: int, c := INK, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	canvas.draw_string(_font, at, s, align, width, size, c)


func _box(r: Rect2, fill := PAPER) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = INK
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(10)
	canvas.draw_style_box(sb, r)


func _draw_weapons(vs: Vector2, pl: Player) -> void:
	## Weapon bar (bottom right): every weapon slot, the one in hand highlighted.
	var all: Dictionary = Game.catalog.get("weapons", {})
	var cur := str(pl.weapon().get("id", "gada"))
	var n := all.size()
	var slot := 64.0
	var x0 := vs.x - 24.0 - n * (slot + 6.0)
	var y0 := vs.y - 24.0 - slot
	var pop := pl.weapon_flash / 0.6
	_box(Rect2(x0 - 10, y0 - 44, n * (slot + 6.0) + 14, slot + 54), Color(1, 0.99, 0.95, 0.92))
	var w: Dictionary = all.get(cur, {})
	_txt(Vector2(x0, y0 - 16), "%s  ·  %s" % [w.get("name", cur), "ranged: aim with the mouse" if w.get("kind", "") == "ranged" else "melee"], 20)
	var hint := "switch: R / F / wheel"
	_txt(Vector2(vs.x - 30 - _font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x, y0 - 16), hint, 16, Color("8a7060"))
	var i := 0
	for id in all:
		var r := Rect2(x0 + i * (slot + 6.0), y0, slot, slot)
		var owned: bool = Game.owns_weapon(id)
		var on: bool = id == cur
		if on:
			r = r.grow(3.0 + pop * 4.0)
		_box(r, Color("ffd98a") if on else (Color("fff4d8") if owned else Color("d8d0c0")))
		if owned:
			var wi: Dictionary = all[id]
			var look := str(wi.get("look", "gada"))
			var st := {"weapon_color": wi.get("weapon_color", "#f3c23f")}
			Look.weapon_icon(canvas, r.get_center(), look, st)
		else:
			_txt(r.get_center() + Vector2(0, 9), "?", 26, Color("9a9080"), HORIZONTAL_ALIGNMENT_CENTER, 0)
		i += 1


func _draw_hud() -> void:
	if world == null or world.edit_mode or world.player == null:
		return
	var vs := canvas.size
	var pl := world.player
	# health petals
	for i in pl.max_hp:
		var c := Vector2(34 + i * 30, 36)
		var full := i < pl.hp
		var pts := PackedVector2Array()
		for k in 16:
			var a := TAU * k / 16.0
			pts.append(c + Vector2(cos(a) * 9, sin(a) * 13).rotated(0.5))
		canvas.draw_colored_polygon(pts, Color("ff8a2a") if full else Color(1, 1, 1, 0.35))
		pts.append(pts[0])
		canvas.draw_polyline(pts, INK, 2.5, true)
	if pl.poison > 0.0:
		_txt(Vector2(24, 76), "Poisoned! (2: neem paste)", 18, Color("4a8a2a"))
	# bhakti
	var lv := Game.bhakti_level()
	var pts_now := int(Game.progress.bhakti)
	var lo: int = Game.BHAKTI_LEVELS[lv - 1]
	var hi: int = Game.BHAKTI_LEVELS[mini(lv, Game.BHAKTI_LEVELS.size() - 1)]
	var frac := 1.0 if hi <= lo else clampf(float(pts_now - lo) / (hi - lo), 0.0, 1.0)
	_box(Rect2(20, 92, 220, 22), Color("fff4d8"))
	canvas.draw_rect(Rect2(23, 95, 214 * frac, 16), Color("ffb12e"))
	_txt(Vector2(26, 134), "Bhakti %d  (%d)" % [lv, pts_now], 20)
	# objective
	var ob := world.objective()
	if ob[0] != "":
		var w := 470.0
		_box(Rect2(vs.x - w - 20, 18, w, 74))
		_txt(Vector2(vs.x - w - 6, 46), ob[0], 26)
		_txt(Vector2(vs.x - w - 6, 78), ob[1], 18, Color("5a4030"), HORIZONTAL_ALIGNMENT_LEFT, w - 20)
	# level name
	_txt(Vector2(vs.x - 20 - 470, 116), "%d. %s" % [int(world.level.get("number", 0)), world.level.get("name", "")], 18, Color(1, 1, 1, 0.9))
	# power + inventory
	var owned := Game.owned_powers()
	if owned.size() > 0:
		var pw: String = owned[pl.power_i % owned.size()]
		var cdv: float = pl.cds.get(pw, 0.0)
		_box(Rect2(20, vs.y - 86, 260, 64), Color("fff4d8") if cdv <= 0 else Color("e8e0d0"))
		_txt(Vector2(32, vs.y - 58), "Q: " + Game.POWER_INFO[pw].name, 22)
		_txt(Vector2(32, vs.y - 32), ("ready" if cdv <= 0 else "%.0fs" % cdv) + ("   Tab: next" if owned.size() > 1 else ""), 16, Color("5a4030"))
	var inv: Dictionary = Game.progress.inventory
	var meds := [["sap", "1 Sap"], ["neem", "2 Neem"], ["resin", "3 Resin"]]
	var x := 300.0
	for m in meds:
		var n := int(inv.get(m[0], 0))
		_box(Rect2(x, vs.y - 60, 92, 38), Color("fff4d8") if n > 0 else Color("e0d8c8"))
		_txt(Vector2(x + 10, vs.y - 33), "%s x%d" % [m[1], n], 18)
		x += 100
	if pl.carry:
		_txt(Vector2(x + 10, vs.y - 33), "Carrying a stone: attack to throw", 18, Color.WHITE)
	_draw_weapons(vs, pl)
	# interaction bubble
	if world.focus and not blocking():
		var e := world.focus
		var sp: Vector2 = world.get_viewport().get_canvas_transform() * (e.position + Vector2(0, -e.elev - 100))
		var label := "[E] " + e.interact_label()
		var tw := _font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 22
		var bob := sin(Game.clock * 4.0) * 2.0
		_box(Rect2(sp.x - tw / 2, sp.y - 18 + bob, tw, 34))
		_txt(Vector2(sp.x - tw / 2 + 11, sp.y + 6 + bob), label, 22)
	# boss bar
	for e in world.ents:
		if e is Enemy and e.is_boss and e.active and not e.dead and e.noticed:
			var bw := 600.0
			var bx := vs.x / 2 - bw / 2 - 60
			_box(Rect2(bx, 58, bw, 26), Color("3a2a20"))
			canvas.draw_rect(Rect2(bx + 3, 61, (bw - 6) * maxf(0, e.hp) / e.max_hp, 20), Color("c0402a"))
			_txt(Vector2(bx, 48), str(e.info.get("name", "Boss")), 26, Color.WHITE)
			break
	# toasts
	var ty := vs.y - 130.0
	for i in range(toasts.size() - 1, -1, -1):
		var t: Dictionary = toasts[i]
		var tw2 := minf(900.0, _font.get_string_size(t.s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 30)
		var a := minf(1.0, t.t * 2.0)
		_box(Rect2(vs.x / 2 - tw2 / 2, ty - 26, tw2, 36), Color(1, 0.99, 0.96, a))
		_txt(Vector2(vs.x / 2 - tw2 / 2 + 15, ty), t.s, 22, Color(INK, a))
		ty -= 44
	# dialog
	if not dialog.is_empty():
		var r := Rect2(vs.x / 2 - 520, vs.y - 230, 1040, 190)
		_box(r)
		_box(Rect2(r.position + Vector2(24, -26), Vector2(_font.get_string_size(dialog.who, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x + 30, 42)), Color("ffd98a"))
		_txt(r.position + Vector2(39, 4), dialog.who, 26)
		var line: String = dialog.lines[dialog.i]
		var shown := line.substr(0, int(dialog.t * 60.0))
		canvas.draw_multiline_string(_font, r.position + Vector2(30, 60), shown, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 60, 26, -1, INK)
		_txt(r.position + Vector2(r.size.x - 260, r.size.y - 14), "E / Space: next  (%d/%d)" % [dialog.i + 1, dialog.lines.size()], 18, Color("8a7060"))
	if paused:
		canvas.draw_rect(Rect2(Vector2.ZERO, vs), Color(0.17, 0.11, 0.08, 0.45))
