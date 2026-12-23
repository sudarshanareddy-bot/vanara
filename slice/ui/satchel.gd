class_name SliceSatchel
extends RefCounted
## The satchel page: what he carries along the top, what can be made on the
## left, and on the right the chosen thing with what it needs. One press makes
## it. Below the recipes stand the trees he has met, with what they give.

var menu: SliceMenu
var back: Callable
var bag: SliceBag
var _side: Control
var _strip: Control
var _rows: Array = []
var _now := {} ## what the right-hand leaf shows
var _done_t := -10.0
var _sheet_size := Vector2.ZERO

const KINDS := {"weapon": "Weapons", "better": "Make a weapon better", "medicine": "Medicine", "trap": "Traps"}


func build(root: Control, at := "") -> void:
	bag = menu.main.level.bag
	_strip = Control.new()
	_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_strip.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_strip.offset_left = 330
	_strip.offset_top = 26
	_strip.offset_right = -60
	_strip.offset_bottom = 124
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
	for kind in KINDS:
		var list := bag.recipes().filter(func(r): return r.kind == kind)
		if list.is_empty():
			continue
		box.add_child(SliceRow.make("head", KINDS[kind]))
		for r in list:
			var row := _row(r)
			box.add_child(row)
			row.on_press = _make.bind(r.id, row)
			if first == null or r.id == at or at == "" and bag.bar(r.id) == "" and bag.bar(first.value.id) != "":
				first = row
	box.add_child(SliceRow.make("head", "Trees you know"))
	if bag.d.met.is_empty():
		box.add_child(SliceRow.make("note", "Shake one, and it is written here."))
	for id in SliceBag.book.trees:
		if id in bag.d.met:
			var row := _row({"id": id, "tree": true, "name": SliceBag.book.trees[id].name})
			box.add_child(row)
			if id == at:
				first = row
	menu._go(first)


func _row(r: Dictionary) -> SliceRow:
	var row := Row.new()
	row.kind = "good"
	row.value = r
	row.words = r.name
	row.page = self
	row.custom_minimum_size.y = 50.0
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.focus_mode = Control.FOCUS_ALL
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.focus_entered.connect(func():
		_now = r
		_done_t = -10.0
		_side.queue_redraw())
	_rows.append(row)
	return row


static func picture(r: Dictionary) -> String:
	if r.has("tree"):
		return r.id
	return r.improves if r.has("improves") else r.id


func _make(id: String, row: SliceRow) -> void:
	if not bag.make(id):
		return
	_done_t = Time.get_ticks_msec() / 1000.0
	menu.main.level.audio.play("bell", -8.0)
	menu.main.level.progress.save()
	for r in _rows:
		r.queue_redraw()
	_strip.queue_redraw()
	_side.queue_redraw()
	var tw := row.create_tween()
	tw.tween_method(func(_v): _side.queue_redraw(), 0.0, 1.0, 0.7)


## One line of the list: its picture, its name, and whether it can be made.
class Row extends SliceRow:
	var page: SliceSatchel

	func _draw() -> void:
		var y := size.y * 0.5
		if _lit > 0.0:
			draw_style_box(SliceUi.box(Color(1.0, 0.94, 0.74, 0.75 * _lit), 8, Color(SliceUi.RED, 0.75 * _lit), 2), Rect2(Vector2(2, 2), size - Vector2(4, 4)))
		var r: Dictionary = value
		var bar: String = page.bag.bar(r.id) if not r.has("tree") else ""
		var able := bar == ""
		var done := bar == "Made"
		SliceUi.draw_icon(self, SliceSatchel.picture(r), Vector2(36, y), 42.0, Color(1, 1, 1, 1.0 if able or done else 0.6))
		if r.has("improves"):
			SliceUi.draw_line(self, Vector2(48, y + 12), "+", SliceUi.title_font(), 30, SliceUi.RED, 0)
		SliceUi.draw_line(self, Vector2(72, y), words, SliceUi.title_font(), 24, SliceUi.INK.lerp(SliceUi.RED, _lit) if able or done else SliceUi.INK_SOFT)
		if r.has("tree"):
			return
		var c := Vector2(size.x - 26, y)
		if done:
			draw_polyline(PackedVector2Array([c + Vector2(-8, 0), c + Vector2(-2, 7), c + Vector2(9, -8)]), Color("2f6b1f"), 3.5, true)
		elif able:
			draw_circle(c, 9.0, SliceUi.SAFFRON, true, -1.0, true)
			draw_circle(c, 4.0, SliceUi.LEAF_LIT, true, -1.0, true)
		if r.kind in ["medicine", "trap"]:
			var t := "%d / %d" % [page.bag.has(r.id), page.bag.most(r.id)]
			SliceUi.draw_line(self, Vector2(size.x - 52 - SliceUi.line_width(t, SliceUi.body_font(), 20), y), t, SliceUi.body_font(), 20, SliceUi.INK_SOFT)


# ------------------------------------------------------------------ along the top: what he carries
func _draw_strip() -> void:
	var goods: Dictionary = SliceBag.book.goods
	var ids := goods.keys().filter(func(g): return bag.has(g) > 0 or bag.lv.grove.grows(g))
	var step := minf(_strip.size.x / ids.size(), 142.0)
	var x := _strip.size.x - step * ids.size()
	SliceUi.veil(_strip, Rect2(x - 40, 0, step * ids.size() + 80, 98), 0.72)
	for g in ids:
		var c := Vector2(x + step * 0.5, 34)
		var n := bag.has(g)
		SliceUi.draw_icon(_strip, g, c + Vector2(-14, 0), 56.0, Color.WHITE if n > 0 else Color(0.6, 0.7, 0.68, 0.4))
		SliceUi.draw_line(_strip, c + Vector2(20, 4), str(n), SliceUi.title_font(), 30, Color(SliceUi.GOLD if n >= bag.most(g) else SliceUi.IVORY, 1.0 if n > 0 else 0.5))
		var w := SliceUi.line_width(goods[g].name, SliceUi.body_font(), 17)
		SliceUi.draw_line(_strip, Vector2(c.x - w * 0.5, 80), goods[g].name, SliceUi.body_font(), 17, Color(SliceUi.IVORY, 0.95 if n > 0 else 0.55))
		x += step


# ------------------------------------------------------------------ the chosen thing
func _draw_side() -> void:
	if _now.is_empty():
		return
	var s := _side.size
	var f := SliceUi.body_font()
	var t := SliceUi.title_font()
	var r := _now
	var just := Time.get_ticks_msec() / 1000.0 - _done_t
	var pop := 1.0 + 0.25 * maxf(0.0, 1.0 - just * 2.2)
	var c := Vector2(118, 116)
	_side.draw_circle(c, 74.0, Color(SliceUi.SHADE, 0.93), true, -1.0, true)
	_side.draw_arc(c, 74.0, 0, TAU, 64, SliceUi.GOLD, 2.5, true)
	for i in 18:
		_side.draw_circle(c + Vector2(0, -66).rotated(TAU * i / 18.0), 1.9, Color(SliceUi.GOLD, 0.6), true, -1.0, true)
	if just < 0.7:
		_side.draw_arc(c, 74.0 + just * 70.0, 0, TAU, 64, Color(SliceUi.SAFFRON, 1.0 - just / 0.7), 6.0, true)
	SliceUi.draw_icon(_side, picture(r), c, 106.0 * pop)
	_side.draw_string(t, Vector2(216, 96), r.name, HORIZONTAL_ALIGNMENT_LEFT, s.x - 240, 40, SliceUi.RED)
	var tree: Dictionary = SliceBag.book.trees[r.id] if r.has("tree") else {}
	_side.draw_multiline_string(f, Vector2(216, 134), tree.get("tells", r.get("tell", "")), HORIZONTAL_ALIGNMENT_LEFT, s.x - 256, 23, 3, SliceUi.INK)
	var y := 236.0
	var needs: Dictionary = tree.gives if tree else r.needs
	SliceUi.draw_line(_side, Vector2(48, y), "It gives" if tree else "It takes", t, 26, SliceUi.RED)
	_side.draw_line(Vector2(170, y + 2), Vector2(s.x - 40, y + 2), Color(SliceUi.RED, 0.35), 1.5)
	y += 46.0
	if needs.is_empty():
		SliceUi.draw_line(_side, Vector2(48, y - 8), "Bhakti", f, 24, SliceUi.INK)
	var x := 48.0
	var step := clampf((s.x - 80.0) / maxi(needs.size(), 1), 150.0, 250.0)
	for g in needs:
		var have := bag.has(g)
		var need := int(needs[g]) if tree else bag.cost(r, g)
		var ok: bool = tree or have >= need or bag.made(r.id)
		var b := Rect2(x, y - 20, step - 14, 92)
		_side.draw_style_box(SliceUi.box(Color(1.0, 0.95, 0.78, 0.6) if ok else Color(0.45, 0.3, 0.15, 0.13), 9, Color(SliceUi.RED if not ok else SliceUi.INK_SOFT, 0.45), 1), b)
		SliceUi.draw_icon(_side, g, Vector2(x + 38, y + 16), 58.0, Color(1, 1, 1, 1.0 if ok else 0.65))
		var line := "× %d" % need if tree or bag.made(r.id) else "%d / %d" % [have, need]
		SliceUi.draw_line(_side, Vector2(x + 76, y + 16), line, t, 27, Color("2f6b1f") if ok and not tree else (SliceUi.INK if tree else SliceUi.RED))
		var name_ := SliceBag.name_of(g)
		SliceUi.draw_line(_side, Vector2(x + 12, y + 56), name_, f, 18, SliceUi.INK)
		x += step
	y += 98.0
	if not tree:
		var from := _where(needs, r)
		if from != "":
			y += _para(from, y, 20, SliceUi.INK_SOFT, s.x - 96)
	y += 16.0
	SliceUi.divider(_side, Vector2(s.x * 0.5, y), 190.0, SliceUi.RED, 7.0)
	y += 34.0
	y += _para(tree.get("lore", r.get("lore", "")), y, 21, SliceUi.INK, s.x - 96)
	if tree:
		return
	# what a press does now
	var bar := bag.bar(r.id)
	var say := "[code:%s]  Make it" % ("b:0" if SliceKeys.pad else "k:%d" % KEY_ENTER)
	var col := SliceUi.LEAF_LIT
	var back_ := SliceUi.RED
	if just < 1.6 and r.kind in ["medicine", "trap"]:
		say = "Made. You carry %d" % bag.has(r.id)
		back_ = Color("2f6b1f")
	elif bar == "Made":
		say = "Yours, on the weapon wheel" if r.has("weapon") else "Yours"
		back_ = Color("2f6b1f")
	elif bar != "":
		say = bar
		back_ = Color(SliceUi.INK_SOFT, 0.75)
	elif not bag.calm():
		say = "Not with rakshasas at your heels"
		back_ = Color(SliceUi.INK_SOFT, 0.75)
	var w := SliceUi.line_width(say, t, 27)
	var foot := Rect2(s.x * 0.5 - w * 0.5 - 36, s.y - 82, w + 72, 54)
	_side.draw_style_box(SliceUi.box(back_, 10, Color(SliceUi.GOLD, 0.8), 2), foot)
	SliceUi.draw_line(_side, foot.position + Vector2(36, 27), say, t, 27, col)


func _para(what: String, y: float, size: int, col: Color, wide: float) -> float:
	var f := SliceUi.body_font()
	_side.draw_multiline_string(f, Vector2(48, y + f.get_ascent(size) * 0.5), what, HORIZONTAL_ALIGNMENT_LEFT, wide, size, 5, col)
	return f.get_multiline_string_size(what, HORIZONTAL_ALIGNMENT_LEFT, wide, size, 5).y


## Where to find what is still missing.
func _where(needs: Dictionary, r: Dictionary) -> String:
	if bag.made(r.id):
		return ""
	var out := []
	for g in needs:
		if bag.has(g) >= bag.cost(r, g):
			continue
		if g == "iron":
			out.append("iron from fallen rakshasas")
			continue
		var from := []
		for id in SliceBag.book.trees:
			var tr: Dictionary = SliceBag.book.trees[id]
			if tr.gives.has(g) and bag.lv.grove.trees.any(func(n): return n.id == id):
				from.append(tr.name.to_lower())
		out.append("%s from the %s" % [SliceBag.name_of(g).to_lower(), " or ".join(from)])
	return "Still to find: %s." % "; ".join(out) if out else ""
