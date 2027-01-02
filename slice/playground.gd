class_name SlicePlayground
extends CanvasLayer
## The rules of the powers playground ("playground": true in a level's file):
## nine gods' powers at once, one chosen at a time, no wait between them, the
## fallen come back, and what a power has burnt or filled is whole again after a
## while. The powers are the ones made new (gifts/powers.gd); the story levels
## still have the older gifts.

const ORDER := ["surya", "indra", "vayu", "agni", "ashvins", "varuna", "vishvakarma", "ocean", "garuda"]
const BACK := 6.0 ## seconds until a beaten band, or a thing that was used, is there again
const FLOES := 96 ## so many lotus leaves at once
## where each power has something to work on: [x, z, what waits there]
const DOES := {
	"surya": "Light in the dark. It blinds, clears illusions and what is foul",
	"indra": "Lightning. It leaps between the wet, and through water they stand in",
	"vayu": "A gale: smoke, sails, arrows and foes go with it",
	"agni": "Click: a ball of fire. Hold the click: your weapon burns",
	"ashvins": "A twin who fights and draws their eyes. Press again to change places, hold to send him anew",
	"varuna": "Rain where you point. Mud holds foes, leaves on water bear you, roots grow",
	"vishvakarma": "Raise a stone where you point. Mouse wheel: how high. Four at most",
	"ocean": "Saagara is the ocean. By the sea: the tide draws back, and comes in over them",
	"garuda": "Wings, at once",
}
const SPOT := {
	"surya": [0, 109.5, "The dark cave: mirrors, a sun stone, a false wall, a black spring"],
	"indra": [-13, 16.5, "Guards stand in the shallow pool, and have not seen you"],
	"vayu": [-34, 134, "Smoke, a windmill that opens a gate. By the inlet a boat has a sail"],
	"agni": [38, 27, "Thorns and barrels. Hold [s_attack] while you aim to set your weapon alight"],
	"ashvins": [18, 9, "Two plates open the gate, and somebody must stand on each"],
	"varuna": [-28, 58, "Rain on the water: lotus leaves open, and you can cross"],
	"vishvakarma": [26, 146, "Garlands hang out of reach"],
	"ocean": [-35, 16, "A band on the beach, close to the water"],
	"garuda": [38, 60, "Garlands in the gorge"],
}

const GROVE := [27.5, 23.5, "A camp under the trees. [s_jump]  up into a tree. From above, [s_interact]  drops you on a guard"]

var lv: SliceLevel
var _row: Control
var spots: SlicePieces
var gallery: SlicePlaygroundGallery ## everybody of the game, to be looked at
var night := false
var _dark := false
var _boss_t := 0.0 ## seconds until the boss may be woken again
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
	spots = SlicePieces.new()
	lv.pieces = spots
	lv.add_child(spots)
	spots.setup(lv)
	(lv.gifts as SlicePowers).spots = spots
	if PolyGame.on:
		gallery = SlicePlaygroundGallery.new()
		lv.add_child(gallery)
		gallery.setup(lv)


func _unhandled_key_input(ev: InputEvent) -> void:
	if lv.mode != "play" or not ev.pressed or ev.echo:
		return
	var key: int = ev.physical_keycode
	if key >= KEY_1 and key <= KEY_9:
		choose(key - KEY_1)
		get_viewport().set_input_as_handled()
	elif key == KEY_T:
		var q: Array = SPOT[lv.gifts.now()]
		go_to(q)
		get_viewport().set_input_as_handled()
	elif key == KEY_Y:
		to_boss()
		get_viewport().set_input_as_handled()
	elif key == KEY_G:
		go_to(GROVE)
		get_viewport().set_input_as_handled()
	elif key == KEY_P and gallery:
		go_to(SlicePlaygroundGallery.ENTRY)
		get_viewport().set_input_as_handled()
	elif key == KEY_O and gallery and gallery.visible:
		gallery.next()
		get_viewport().set_input_as_handled()
	elif key == KEY_I and gallery and gallery.visible:
		gallery.look_closer(not gallery.closer)
		get_viewport().set_input_as_handled()
	elif key == KEY_N:
		turn_night()
		get_viewport().set_input_as_handled()
	elif key == KEY_BACKSPACE:
		afresh()
		get_viewport().set_input_as_handled()


## The same with a gamepad in hand has other words.
static func does(id: String) -> String:
	if SliceKeys.pad and id == "agni":
		return "A ball of fire. While you aim, hold [s_attack]: your weapon burns"
	if SliceKeys.pad and id == "vishvakarma":
		return "Raise a stone where you point. [s_pick_up] [s_pick_down] how high. Four at most"
	return DOES[id]


func to_boss() -> void:
	go_to([lv.plan.boss_at.x, lv.plan.boss_at.z - lv.plan.ring - 5.0, "Mahaparshva waits in the ring"])


func turn_night() -> void:
	night = not night
	lv.hud.toast("Night" if night else "Day")


func choose(i: int) -> void:
	lv.gifts.at = lv.gifts.have.find(ORDER[i])
	lv.audio.play("click", -6.0)
	lv.hud.toast(SliceGifts.title(ORDER[i]) + ".  " + does(ORDER[i]))


## Straight to a place where a power has something to work on.
func go_to(q: Array) -> void:
	if lv.hero.dead or lv.in_scene():
		return
	_leave_boss()
	if gallery:
		gallery.look_closer(false)
	(lv.gifts as SlicePowers).stop_aim()
	lv.hero.mover.place(lv.ground(q) + Vector3(0, 0.2, 0))
	lv.hero.position = lv.hero.mover.pos
	lv.checkpoint = lv.ground(q)
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and not d.unaware() and d.group != "boss" and d.state != "dormant":
			d.go_home()
	lv.snap_camera()
	lv.hud.toast(q[2])


## Every power put out, every band whole and at its post.
func afresh() -> void:
	_leave_boss()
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
	_sky()
	_boss(dt)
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


## All nine, and no wait.
func _powers() -> void:
	var g := lv.gifts
	if g.have != ORDER:
		g.have = ORDER.duplicate()
		g.at = clampi(g.at, 0, ORDER.size() - 1)
	g.wait.clear()
	if g.wings > 0.0 and g.wings < 4.0: # they still fold when he lands
		g.wings = 4.0


## The cave is dark whatever the hour is.
func _sky() -> void:
	var p := lv.hero.position
	var far := Vector2(p.x, p.z - 118.0).length()
	_dark = far < (14.5 if _dark else 12.0)
	var under := spots.cave != null and spots.cave.inside
	lv.weather.hold = ["dark" if _dark else "cave" if under else "night" if night else "day", "clear", 1.4]


func _boss(dt: float) -> void:
	_boss_t -= dt
	var p := lv.hero.position - lv.plan.boss_at
	if lv.stage == "roam" and _boss_t <= 0.0 and Vector2(p.x, p.z).length() < lv.plan.ring - 2.5 and lv.hero.mover.state == "ground":
		lv.arena.reached = 0
		lv.arena.told["intro"] = true # he is only here to be fought
		lv._start_boss()


## He falls, and can be fought again.
func boss_fell() -> void:
	lv.stage = "roam"
	lv.arena.drop()
	lv.arena.reached = 0
	lv.hud.boss_bar("", -1.0, false)
	lv.hud.toast("He falls. Come back to the ring to fight him again")
	lv.slow_motion(1.2, 0.25)
	_boss_t = 12.0
	for d in lv.demons:
		if is_instance_valid(d) and d.group == "boss" and not d.dead and d != lv.boss:
			d.die(Vector3.UP)


func _leave_boss() -> void:
	if lv.stage != "boss":
		return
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
	_boss_t = 1.0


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
	var x := _row.size.x * 0.5 - STEP * 4.0
	for i in ORDER.size():
		var id: String = ORDER[i]
		var at := Vector2(x + STEP * i, 40)
		var on: bool = lv.gifts.now() == id
		var c := SliceRealm.col(SliceGifts.book()[id].col)
		_row.draw_circle(at, 25.0, Color(SliceUi.SHADE, 0.84), true, -1.0, true)
		_row.draw_texture_rect(lv.hud._god_sign(id), Rect2(at - Vector2(17, 17), Vector2(34, 34)), false, Color(c.lightened(0.25), 1.0 if on else 0.6))
		_row.draw_arc(at, 25.0, 0, TAU, 40, c if on else Color(SliceUi.IVORY, 0.25), 4.0 if on else 1.5, true)
		if SliceKeys.pad: # there are no numbers on it
			continue
		var n := str(i + 1)
		SliceUi.draw_line(_row, at + Vector2(-f.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x * 0.5, 38), n, f, 19, SliceUi.IVORY if on else Color(SliceUi.IVORY, 0.75), 5)
	if lv.hud._title_up(): # the name of the place has the word
		return
	if SliceKeys.pad:
		_row.draw_rect(Rect2(_row.size.x * 0.5 - 395, 84, 790, 62), Color(SliceUi.SHADE, 0.55), true)
		for q in [[106, 19, "Tap [s_gift]  nearest target.   Hold [s_gift]  and [aim]  aim, let go to cast"], [134, 17, "While you hold it:  [s_pick_left] [s_pick_right]  another power,  [s_dodge]  put it away.   [s_pause]  more to try"]]:
			SliceUi.draw_line(_row, Vector2(_row.size.x * 0.5 - SliceUi.line_width(q[2], f, q[1]) * 0.5, q[0]), q[2], f, q[1], Color(SliceUi.IVORY, 0.85), 5)
		return
	var t := "1 to 9: choose a power.   [s_gift]  Aim, then click.   [code:k:%d]  Where to try it.   [code:k:%d]  The trees.   [code:k:%d]  The boss" % [KEY_T, KEY_G, KEY_Y]
	_row.draw_rect(Rect2(_row.size.x * 0.5 - 395, 84, 790, 86), Color(SliceUi.SHADE, 0.55), true)
	SliceUi.draw_line(_row, Vector2(_row.size.x * 0.5 - 370, 106), t, f, 19, Color(SliceUi.IVORY, 0.85), 5)
	var u := "[code:k:%d]  Day or night.   [code:k:%d]  Start afresh.   Right mouse button puts a power away" % [KEY_N, KEY_BACKSPACE]
	SliceUi.draw_line(_row, Vector2(_row.size.x * 0.5 - 330, 134), u, f, 17, Color(SliceUi.IVORY, 0.7), 5)
	if gallery:
		var w := "[code:k:%d]  Gallery of every character. There:  [code:k:%d]  Look closer.   [code:k:%d]  Stand, run, strike" % [KEY_P, KEY_I, KEY_O]
		SliceUi.draw_line(_row, Vector2(_row.size.x * 0.5 - 330, 160), w, f, 17, Color(SliceUi.IVORY, 0.85), 5)
