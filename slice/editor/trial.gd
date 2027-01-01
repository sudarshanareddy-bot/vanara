class_name SliceEditorTrial
extends CanvasLayer
## While a level of one's own is being played: all nine gods' powers, one chosen at a time with 1 to 9 and no
## wait between them, the notes written on the map, and one key (F5) that goes back to building.

var lv: SliceLevel
var _row: Control
var _notes: Array[Label3D] = []
var _signs := {} ## rakshasa -> what stands over his head
var signs := true ## what every rakshasa sees and thinks is shown
var beaten := false ## the boss has fallen, and the level goes on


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
	lv.view.everybody = signs
	if not lv.plan.boss.is_empty():
		lv.arena.reached = _begins()
	for j: Dictionary in lv.plan.d.jots:
		var l := _sign(j.says, 64)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.width = 620.0
		l.position = lv.ground(j.at) + Vector3(0, 2.6, 0)
		_notes.append(l)


func _sign(says: String, size: int) -> Label3D:
	var l := Label3D.new()
	l.text = says
	l.font = SliceUi.body_font()
	l.font_size = size
	l.outline_size = 18
	l.pixel_size = 0.0065
	l.modulate = SliceUi.LEAF_LIT
	l.outline_modulate = Color(SliceUi.SHADE, 0.95)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.visibility_range_end = 60.0
	lv.add_child(l)
	return l


## The phase the fight is to begin with.
func _begins() -> int:
	return clampi(int(lv.plan.boss.get("begins", 0)), 0, lv.plan.boss_book().stages.size() - 1)


## The boss battle from its beginning, at once.
func fight() -> void:
	if lv.plan.boss.is_empty() or lv.hero.dead or lv.in_scene():
		return
	beaten = false
	SliceDesk.whole_way = false
	_clear_boss()
	(lv.gifts as SlicePowers).stop_aim()
	lv.gifts.clear()
	var ring: float = lv.plan.ring
	lv.hero.mover.place(lv.world.collide(lv.ground([lv.plan.boss_at.x, lv.plan.boss_at.z - ring + 3.5]) + Vector3(0, 0.2, 0), 0.5).p)
	lv.hero.position = lv.hero.mover.pos
	lv.hero.hp = lv.hero.max_hp
	lv.checkpoint = lv.hero.position
	lv.arena.reached = _begins()
	lv.arena.falls = 0
	lv.arena.told["intro"] = true
	lv.snap_camera()
	lv._start_boss()


func _clear_boss() -> void:
	lv.stage = "roam"
	lv.arena.drop()
	lv.boss_started = false
	lv.hud.boss_bar("", -1.0, false)
	for d in lv.demons.duplicate():
		if is_instance_valid(d) and d.group == "boss":
			if d.telegraph:
				d.telegraph.queue_free()
			lv.demons.erase(d)
			d.queue_free()
	lv.boss = null


## He has fallen, and there is still something to do in the level.
func boss_fell() -> void:
	beaten = true
	lv.stage = "roam"
	lv.arena.drop()
	lv.hud.boss_bar("", -1.0, false)
	lv.hud.toast("He falls. The way goes on")
	lv.slow_motion(1.2, 0.25)
	for d in lv.demons:
		if is_instance_valid(d) and d.group == "boss" and not d.dead and d != lv.boss:
			d.die(Vector3.UP)


const SAYS := {"calm": ["Calm", Color("bfe8a0")], "doubt": ["Heard something", Color("ffc24a")], "search": ["Searching", Color("ff9a30")], "hunt": ["Hunting", Color("ff5a40")], "back": ["Going back", Color("d9d2c4")]}


static func mind(d: SliceDemon) -> String:
	if d.state == "search":
		return "search"
	if d.state == "return":
		return "back"
	if d.unaware():
		return "doubt" if d.state == "suspect" or d.aware > 0.1 else "calm"
	return "hunt"


func _minds() -> void:
	for d in _signs.keys():
		if not is_instance_valid(d) or d.dead:
			_signs[d].queue_free()
			_signs.erase(d)
	for d in lv.demons:
		if not is_instance_valid(d) or d.dead or d.group == "boss":
			continue
		if not _signs.has(d):
			_signs[d] = _sign("", 44)
		var l: Label3D = _signs[d]
		l.visible = signs and d.visible
		if l.visible:
			var m: Array = SAYS[mind(d)]
			l.text = m[0]
			l.modulate = m[1]
			l.position = d.position + Vector3(0, 3.2 if d.kind == "bruiser" else 2.5, 0)


func _unhandled_key_input(ev: InputEvent) -> void:
	if lv.mode != "play" or not ev.pressed or ev.echo:
		return
	var key: int = ev.physical_keycode
	if key >= KEY_1 and key <= KEY_9:
		choose(key - KEY_1)
	elif key == KEY_F5:
		lv.get_parent().leave()
	elif key == KEY_F7:
		fight()
	elif key == KEY_F6:
		signs = not signs
		lv.view.everybody = signs
	elif key == KEY_N:
		for l in _notes:
			l.visible = not l.visible
	else:
		return
	if is_inside_tree():
		get_viewport().set_input_as_handled()


func choose(i: int) -> void:
	var id: String = SlicePlayground.ORDER[i]
	if lv.plan.d.gift is String and lv.plan.d.gift in SlicePlayground.ORDER and id != lv.plan.d.gift:
		return
	lv.gifts.at = lv.gifts.have.find(id)
	lv.audio.play("click", -6.0)
	lv.hud.toast(SliceGifts.title(id) + ".  " + SlicePlayground.does(id))


func _process(_dt: float) -> void:
	_row.visible = lv.mode == "play" and not lv.in_scene()
	_row.queue_redraw()
	_minds()
	if lv.mode != "play" or lv.hero.dead:
		return
	var g := lv.gifts
	if g.have != SlicePlayground.ORDER:
		g.have = SlicePlayground.ORDER.duplicate()
		g.at = clampi(g.at, 0, g.have.size() - 1)
	var only: String = str(lv.plan.d.gift) if lv.plan.d.gift is String else ""
	if only in g.have: # this level is made for one god's power
		g.at = g.have.find(only)
	g.wait.clear()
	if g.wings > 0.0 and g.wings < 4.0: # they still fold when he lands
		g.wings = 4.0


## Down the left side, where neither the boss's health nor what the game says is in the way.
func _draw_row() -> void:
	var f := SliceUi.body_font()
	var says := [[KEY_F5, "Back to building" if not SliceDesk.only_play else "Main menu"]]
	if not lv.plan.boss.is_empty():
		says.append([KEY_F7, "Fight the boss again"])
	if not lv.demons.is_empty() or not lv.plan.camps.is_empty():
		says.append([KEY_F6, "What they notice"])
	if not _notes.is_empty():
		says.append([KEY_N, "Your notes"])
	var y := 30.0
	for s in says:
		SliceUi.draw_line(_row, Vector2(16, y), "[code:k:%d]  %s" % s, f, 18, Color(SliceUi.IVORY, 0.9), 5)
		y += 29.0
	y += 24.0
	for i in SlicePlayground.ORDER.size():
		var id: String = SlicePlayground.ORDER[i]
		if lv.plan.d.gift is String and lv.plan.d.gift in SlicePlayground.ORDER and id != lv.plan.d.gift:
			continue
		var at := Vector2(38, y + 47.0 * i)
		var on: bool = lv.gifts.now() == id
		var c := SliceRealm.col(SliceGifts.book()[id].col)
		_row.draw_circle(at, 21.0, Color(SliceUi.SHADE, 0.84), true, -1.0, true)
		_row.draw_texture_rect(lv.hud._god_sign(id), Rect2(at - Vector2(15, 15), Vector2(30, 30)), false, Color(c.lightened(0.25), 1.0 if on else 0.6))
		_row.draw_arc(at, 21.0, 0, TAU, 40, c if on else Color(SliceUi.IVORY, 0.25), 4.0 if on else 1.5, true)
		SliceUi.draw_line(_row, at + Vector2(28, 0), ("" if SliceKeys.pad else str(i + 1)) + ("   [s_gift]  " + ("Hold: aim" if SliceKeys.pad else "Aim, then click") if on else ""), f, 18, SliceUi.IVORY if on else Color(SliceUi.IVORY, 0.75), 5)
