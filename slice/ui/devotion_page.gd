class_name SliceDevotionPage
extends RefCounted
## The Bhakti page: seven lamps along the top, one for every blessing; below
## them on the left the blessings, the powers of the epic and the ways his
## devotion grows, on the right the chosen one with what it does and where it
## comes from. Nothing can be bought here. It only tells.

var menu: SliceMenu
var dv: SliceDevotion
var _side: Control
var _strip: Control
var _now := {}


func build(root: Control, at := "") -> void:
	dv = menu.main.level.devotion
	var book := SliceDevotion.read()
	_strip = Control.new()
	_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_strip.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_strip.offset_left = 330
	_strip.offset_top = 20
	_strip.offset_right = -60
	_strip.offset_bottom = 128
	_strip.draw.connect(_draw_strip)
	root.add_child(_strip)
	_strip.set_meta("page", self) # keeps this alive as long as the page
	var wide := root.get_viewport_rect().size.x
	var mid := clampf(wide * 0.42, 560.0, 700.0)
	var box := menu._sheet(70.0, 140.0, wide - mid, 84.0)
	_side = Control.new()
	_side.set_anchors_preset(Control.PRESET_FULL_RECT)
	_side.offset_left = mid + 30.0
	_side.offset_top = 140.0
	_side.offset_right = -60.0
	_side.offset_bottom = -84.0
	SliceUi.leaf(_side, -1.0, true, 9.0)
	_side.draw.connect(_draw_side)
	_side.add_to_group("shows_buttons")
	root.add_child(_side)
	var first: Control
	box.add_child(SliceRow.make("head", "Blessings"))
	for i in book.levels.size():
		var l: Dictionary = book.levels[i]
		var row := _row({"sort": "level", "id": "level%d" % (i + 1), "n": i + 1, "icon": "diya", "name": l.name, "have": dv.d.level > i, "tell": l.tell, "lore": l.lore})
		box.add_child(row)
		if first == null or i == dv.d.level - 1 or row.value.id == at:
			first = row
	box.add_child(SliceRow.make("head", "Powers from the epic"))
	for p in book.powers:
		var built: bool = p.get("built", true)
		if not built: # nothing the game cannot do yet
			continue
		if not dv.has(p.id) and str(p.by.get("done", "")).begins_with("level:"): # its name would tell what is to come
			box.add_child(_row({"sort": "power", "id": p.id, "icon": "lotus", "name": "Not found yet", "have": false, "later": "", "tell": "The story still has to bring him this one.", "lore": "", "p": p, "secret": true}))
			continue
		var row := _row({"sort": "power", "id": p.id, "icon": p.get("icon", "lotus"), "name": p.name, "have": dv.has(p.id), "later": "" if built else p.when, "tell": p.tell, "lore": p.get("lore", ""), "p": p})
		box.add_child(row)
		if p.id == at:
			first = row
	box.add_child(SliceRow.make("head", "How devotion grows"))
	for k in book.deeds:
		var q: Dictionary = book.deeds[k]
		var row := _row({"sort": "deed", "id": k, "icon": q.icon, "name": q.name, "have": true, "count": dv.count(k), "tell": "", "lore": q.lore, "q": q})
		box.add_child(row)
		if k == at:
			first = row
	menu._go(first)


func _row(r: Dictionary) -> SliceRow:
	var row := Row.new()
	row.kind = "good"
	r.name = SliceDevotion.plain(r.name)
	r.tell = SliceDevotion.plain(r.get("tell", ""))
	r.lore = SliceDevotion.lore_of(r.get("lore", ""))
	row.value = r
	row.words = r.name
	row.custom_minimum_size.y = 50.0
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.focus_mode = Control.FOCUS_ALL
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.focus_entered.connect(func():
		_now = r
		_side.queue_redraw())
	return row


class Row extends SliceRow:
	func _draw() -> void:
		var y := size.y * 0.5
		if _lit > 0.0:
			draw_style_box(SliceUi.box(Color(1.0, 0.94, 0.74, 0.75 * _lit), 8, Color(SliceUi.RED, 0.75 * _lit), 2), Rect2(Vector2(2, 2), size - Vector2(4, 4)))
		var r: Dictionary = value
		SliceUi.draw_icon(self, r.icon, Vector2(36, y), 42.0, Color.WHITE if r.have else Color(0.62, 0.55, 0.45, 0.55))
		var right := ""
		if r.sort == "deed":
			right = str(r.count) if r.count > 0 else ""
		elif r.get("later", "") != "":
			right = r.later
		elif r.sort == "level":
			right = str(r.n)
		var w := SliceUi.line_width(right, SliceUi.body_font(), 20)
		var big := 24
		while big > 17 and SliceUi.line_width(words, SliceUi.title_font(), big) > size.x - 72 - w - (56 if r.have and r.sort != "deed" else 26):
			big -= 1
		SliceUi.draw_line(self, Vector2(72, y), words, SliceUi.title_font(), big, SliceUi.INK.lerp(SliceUi.RED, _lit) if r.have else SliceUi.INK_SOFT)
		if r.have and r.sort != "deed":
			var c := Vector2(size.x - 26, y)
			draw_polyline(PackedVector2Array([c + Vector2(-8, 0), c + Vector2(-2, 7), c + Vector2(9, -8)]), Color("2f6b1f"), 3.5, true)
		else:
			SliceUi.draw_line(self, Vector2(size.x - 16 - w, y), right, SliceUi.body_font(), 20, SliceUi.INK_SOFT)


# ------------------------------------------------------------------ along the top: seven lamps
func _draw_strip() -> void:
	var levels: Array = SliceDevotion.read().levels
	var s := _strip.size
	SliceUi.veil(_strip, Rect2(0, 0, s.x, 104), 0.72)
	var step := minf((s.x - 90.0) / levels.size(), 150.0)
	var x := s.x - step * levels.size() - 20.0
	var y := 40.0
	for i in levels.size():
		var c := Vector2(x + step * (i + 0.5), y)
		var on: bool = dv.d.level > i
		if i > 0: # the way from lamp to lamp fills
			var a := c - Vector2(step - 32, -18)
			var b := c + Vector2(-32, 18)
			_strip.draw_line(a, b, Color(SliceUi.GOLD, 0.25), 3.0, true)
			var k: float = 1.0 if on else dv.share() if dv.d.level == i else 0.0
			if k > 0.01:
				_strip.draw_line(a, a.lerp(b, k), SliceUi.SAFFRON, 4.0, true)
		if on:
			_strip.draw_circle(c, 32.0, Color(SliceUi.GOLD, 0.16), true, -1.0, true)
		SliceUi.draw_icon(_strip, "diya", c, 52.0, Color.WHITE if on else Color(0.5, 0.6, 0.58, 0.42))
	var line: String
	if dv.d.level < levels.size():
		line = "Devotion %d. %d more to %s" % [dv.d.points, int(levels[dv.d.level].need) - dv.d.points, SliceDevotion.plain(levels[dv.d.level].name)]
	else:
		line = "Devotion %d. All seven lamps burn" % dv.d.points
	var w := SliceUi.line_width(line, SliceUi.body_font(), 21)
	SliceUi.draw_line(_strip, Vector2(s.x - 24 - w, 86), line, SliceUi.body_font(), 21, SliceUi.IVORY)


# ------------------------------------------------------------------ the chosen one
func _draw_side() -> void:
	if _now.is_empty():
		return
	var s := _side.size
	var f := SliceUi.body_font()
	var t := SliceUi.title_font()
	var r := _now
	var c := Vector2(118, 116)
	_side.draw_circle(c, 74.0, Color(SliceUi.SHADE, 0.93), true, -1.0, true)
	_side.draw_arc(c, 74.0, 0, TAU, 64, SliceUi.GOLD, 2.5, true)
	for i in 18:
		_side.draw_circle(c + Vector2(0, -66).rotated(TAU * i / 18.0), 1.9, Color(SliceUi.GOLD, 0.6), true, -1.0, true)
	SliceUi.draw_icon(_side, r.icon, c, 102.0, Color.WHITE if r.have else Color(0.6, 0.66, 0.62, 0.5))
	var kicker := ""
	match r.sort:
		"level": kicker = "Bhakti %d" % r.n
		"power": kicker = "A power" if r.later == "" else "Comes in " + r.later
		"deed": kicker = "Done once" if r.count == 1 else "Done %d times" % r.count if r.count > 0 else "Not done yet"
	SliceUi.draw_line(_side, Vector2(216, 58), kicker, f, 22, SliceUi.INK_SOFT)
	var big := 40
	while big > 26 and SliceUi.line_width(r.name, t, big) > s.x - 250:
		big -= 1
	_side.draw_string(t, Vector2(216, 108), r.name, HORIZONTAL_ALIGNMENT_LEFT, s.x - 236, big, SliceUi.RED)
	var y := 222.0
	if r.tell != "":
		y += _para(r.tell, y, 26, SliceUi.INK, s.x - 96) + 16.0
	if r.sort == "power":
		y = _power_lines(r, y, s, f, t)
	elif r.sort == "deed":
		y = _deed_lines(r, y, s, f)
	if r.lore != "":
		y += 8.0
		SliceUi.divider(_side, Vector2(s.x * 0.5, y), 190.0, SliceUi.RED, 7.0)
		y += 34.0
		y += _para(r.lore, y, 22, SliceUi.INK, s.x - 96)
	var say := ""
	if r.sort == "level":
		var need := int(SliceDevotion.read().levels[r.n - 1].need)
		say = "This lamp burns" if r.have else "Lit at devotion %d. He has %d" % [need, dv.d.points]
	elif r.sort == "power":
		say = "Angada has this power" if r.have else "Not in the game yet" if r.later != "" else dv.how(r.id)
	if say != "":
		var w := SliceUi.line_width(say, t, 25)
		var foot := Rect2(s.x * 0.5 - w * 0.5 - 34, s.y - 80, w + 68, 52)
		_side.draw_style_box(SliceUi.box(Color("2f6b1f") if r.have else Color(SliceUi.INK_SOFT, 0.75), 10, Color(SliceUi.GOLD, 0.8), 2), foot)
		SliceUi.draw_line(_side, foot.position + Vector2(34, 26), say, t, 25, SliceUi.LEAF_LIT)


func _power_lines(r: Dictionary, y: float, s: Vector2, f: Font, _t: Font) -> float:
	var p: Dictionary = r.p
	if r.later != "" or r.get("secret", false):
		return y
	var use: String = dv.shield_button() if r.id == "shield" else p.use
	SliceUi.draw_line(_side, Vector2(48, y + 8), use, f, 28, SliceUi.INK)
	var x := 48.0 + SliceUi.line_width(use, f, 28) + 34.0
	if p.cost > 0: # what it takes of the lotus, in petals
		for i in int(p.cost / 10):
			_side.draw_colored_polygon(SliceUi.petal(Vector2(x + i * 22, y + 24), 32.0, 18.0), SliceUi.SAFFRON)
			_side.draw_colored_polygon(SliceUi.petal(Vector2(x + i * 22, y + 21), 18.0, 9.0), SliceUi.GOLD)
		SliceUi.draw_line(_side, Vector2(x + int(p.cost / 10) * 22 + 4, y + 8), "of the lotus", f, 22, SliceUi.INK_SOFT)
	elif r.id == "tree":
		SliceUi.draw_line(_side, Vector2(x, y + 8), "beside a great palm", f, 22, SliceUi.INK_SOFT)
	return y + 50.0


func _deed_lines(r: Dictionary, y: float, s: Vector2, _f: Font) -> float:
	var q: Dictionary = r.q
	y += _para("Devotion grows by %d, once for every %s." % [q.grows, q.each], y, 26, SliceUi.INK, s.x - 96) + 8.0
	if q.fills > 0:
		y += _para("The lotus fills." if q.fills >= 100 else "The lotus fills a little.", y, 22, SliceUi.INK_SOFT, s.x - 96) + 8.0
	return y + 8.0


func _para(what: String, y: float, size: int, col: Color, wide: float) -> float:
	var f := SliceUi.body_font()
	_side.draw_multiline_string(f, Vector2(48, y + f.get_ascent(size) * 0.5), what, HORIZONTAL_ALIGNMENT_LEFT, wide, size, 7, col)
	return f.get_multiline_string_size(what, HORIZONTAL_ALIGNMENT_LEFT, wide, size, 7).y
