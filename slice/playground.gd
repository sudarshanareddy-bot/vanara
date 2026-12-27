class_name SlicePlayground
extends CanvasLayer
## The rules of the powers playground ("playground": true in a level's file):
## all ten gifts at once, no wait between them, nothing that lasts runs out, the
## fallen come back, and what a power has burnt or frozen is whole again after a
## while. The gifts themselves are left as they are (gifts/gifts.gd), so that
## they are seen here as they are in the story.

const ORDER := ["surya", "indra", "vayu", "agni", "ashvins", "varuna", "vishvakarma", "ocean", "garuda", "kubera"]
const BACK := 6.0 ## seconds until a beaten band, or a thing that was used, is there again
const FLOES := 96 ## so many plates of ice at once

var lv: SliceLevel
var _row: Control
var _gone := {} ## camp or step -> seconds since it was beaten or done


func setup(level: SliceLevel) -> void:
	lv = level
	layer = 3
	for i in 6: # the numbers choose powers here; weapons keep the wheel. SliceKeys.setup gives them back
		InputMap.action_erase_events("s_weapon%d" % (i + 1))
	_row = Control.new()
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	_row.draw.connect(_draw_row)
	add_child(_row)


func _unhandled_key_input(ev: InputEvent) -> void:
	if lv.mode != "play" or not ev.pressed or ev.echo:
		return
	var key: int = ev.physical_keycode
	if key >= KEY_0 and key <= KEY_9:
		choose((key - KEY_1 + 10) % 10)
		get_viewport().set_input_as_handled()
	elif key == KEY_BACKSPACE:
		afresh()
		get_viewport().set_input_as_handled()


func choose(i: int) -> void:
	lv.gifts.at = lv.gifts.have.find(ORDER[i])
	lv.audio.play("click", -6.0)
	lv.hud.toast(SliceGifts.title(ORDER[i]) + ".  " + SliceGifts.book()[ORDER[i]].does)


## Every power put out, every band whole and at its post.
func afresh() -> void:
	lv.gifts.clear()
	for g in lv.plan.camps:
		_fill(g)
	for m in lv.missions.duplicate():
		_renew(m)
	_gone.clear()
	lv.hero.hp = lv.hero.max_hp
	lv.hud.toast("Everything is as it was")


func _process(dt: float) -> void:
	_row.visible = lv.mode == "play" and not lv.in_scene()
	_row.queue_redraw()
	if lv.mode != "play" or lv.hero.dead:
		return
	_powers()
	if lv.hero.hp < lv.hero.max_hp * 0.35:
		lv.hero.hp = lv.hero.max_hp
	for g in lv.plan.camps:
		if lv._group_left(g) > 0:
			_gone.erase(g)
		elif _due(g, dt):
			_fill(g)
	for m in lv.missions.duplicate():
		if m.done and _due(m.id, dt):
			_renew(m)


func _due(what: String, dt: float) -> bool:
	_gone[what] = float(_gone.get(what, 0.0)) + dt
	if _gone[what] < BACK:
		return false
	_gone.erase(what)
	return true


## All ten, no wait, and what lasts goes on lasting.
func _powers() -> void:
	var g := lv.gifts
	if g.have != ORDER:
		g.have = ORDER.duplicate()
	g.wait.clear()
	if g.burns > 0.0:
		g.burns = 9.0
	if g.wings > 0.0 and g.wings < 4.0: # they still fold when he lands
		g.wings = 4.0
	if g.twin:
		g._twin_t = 24.0
	var ice := 0
	for i in range(g._made.size() - 1, -1, -1):
		var m: Dictionary = g._made[i]
		if m.ice:
			ice += 1
		if not m.ice or ice <= FLOES:
			m.t = maxf(m.t, 5.0)


func _fill(camp: String) -> void:
	for d in lv.demons.duplicate():
		if is_instance_valid(d) and d.group == camp and not d.dead:
			lv.demons.erase(d)
			d.queue_free()
	for q in lv.plan.camps[camp].guards:
		lv._guard(q, camp)


## The same step, new from the file: what it left behind goes with the old one.
func _renew(old: SliceTask) -> void:
	var i := lv.missions.find(old)
	var m := SliceTask.open(lv.plan.d.tasks[i])
	lv.missions[i] = m
	lv.add_child(m)
	m.plant(lv)
	m.build()
	m.start()
	old.queue_free()


# ------------------------------------------------------------------ on the screen
func _draw_row() -> void:
	const STEP := 58.0
	var f := SliceUi.body_font()
	var x := _row.size.x * 0.5 - STEP * 4.5
	for i in ORDER.size():
		var id: String = ORDER[i]
		var at := Vector2(x + STEP * i, 40)
		var on: bool = lv.gifts.now() == id
		var c := SliceRealm.col(SliceGifts.book()[id].col)
		_row.draw_circle(at, 25.0, Color(SliceUi.SHADE, 0.84), true, -1.0, true)
		_row.draw_texture_rect(lv.hud._god_sign(id), Rect2(at - Vector2(17, 17), Vector2(34, 34)), false, Color(c.lightened(0.25), 1.0 if on else 0.6))
		_row.draw_arc(at, 25.0, 0, TAU, 40, c if on else Color(SliceUi.IVORY, 0.25), 4.0 if on else 1.5, true)
		var n := str((i + 1) % 10)
		SliceUi.draw_line(_row, at + Vector2(-f.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x * 0.5, 38), n, f, 19, SliceUi.IVORY if on else Color(SliceUi.IVORY, 0.75), 5)
	if lv.hud._title_up(): # the name of the place has the word
		return
	var t := "1 to 0: choose a power.   [s_gift]  Use it.   [code:k:%d]  Start afresh" % KEY_BACKSPACE
	SliceUi.draw_line(_row, Vector2(_row.size.x * 0.5 - 235, 106), t, f, 19, Color(SliceUi.IVORY, 0.85), 5)
