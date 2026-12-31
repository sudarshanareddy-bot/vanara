extends "res://slice/tests/ui_tests.gd"
## Plays with an Xbox controller: real button, trigger and stick events, one
## for every move, in every situation where a button changes its meaning; then
## through every page of the menus without a key or a mouse.
##   godot --headless --fixed-fps 60 -- --slice-tests part=pad

const U := JOY_BUTTON_DPAD_UP
const D := JOY_BUTTON_DPAD_DOWN
const L := JOY_BUTTON_DPAD_LEFT
const R := JOY_BUTTON_DPAD_RIGHT


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	main = t.get_parent()
	h = lv.hero
	SliceKeys.reset()
	_layout()
	lv.start_play() if lv.mode != "play" else null
	await t._frames(20)
	_alone()
	await _moving()
	await _striking()
	await _aiming()
	await _powers()
	await _crouched()
	await _bags()
	await _leaks()
	await _tree()
	await _pages()
	_shiver()


func _alone() -> void:
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()
	main.menu.close()
	main.hud.set_play_visible(true)
	lv.mode = "play"
	h.input_enabled = true


func _dummy(at: Vector3) -> SliceDemon:
	var d := lv._spawn("grunt", at, "test", false)
	d.visible = true
	d.state = "chase"
	d.max_hp = 500.0
	d.hp = 500.0
	d.cd = 999.0
	return d


func _hold(b: int, down: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = b as JoyButton
	e.pressed = down
	e.pressure = 1.0 if down else 0.0
	Input.parse_input_event(e)
	await t._frames(3)


func _lean(axis: int, v: float) -> void:
	var m := InputEventJoypadMotion.new()
	m.axis = axis as JoyAxis
	m.axis_value = v
	Input.parse_input_event(m)
	await t._frames(3)


func _calm(secs := 1.6) -> void:
	for a in 6:
		var m := InputEventJoypadMotion.new()
		m.axis = a as JoyAxis
		m.axis_value = 0.0
		Input.parse_input_event(m)
	await t._frames(int(secs * 60.0))
	h.stop_action()


func _layout() -> void:
	var want := {"s_attack": "RB", "s_heavy": "RT", "s_dodge": "B", "s_jump": "A", "s_interact": "Y", "s_heal": "X", "s_crouch": "L3", "s_power": "D-pad up", "s_gift": "LT", "s_shield": "D-pad left", "s_ally": "D-pad down", "s_hang": "L3", "s_lock": "R3", "s_wheel": "D-pad right", "s_bag": "hold View", "s_map": "View", "s_pause": "Menu", "s_call": "crouched, D-pad down", "s_trap": "crouched, D-pad left"}
	SliceKeys.style = "xbox"
	for a in want:
		t._check(SliceKeys.words(a, true) == want[a], "%s is on %s (%s)" % [SliceKeys.title(a), want[a], SliceKeys.words(a, true)])
	for q in SlicePadPage.PLACES:
		t._check(SlicePadPage.says(q[0]) != "", "the picture of the controller says what %s does" % SliceKeys.button_words(q[0]))


func _moving() -> void:
	await _calm(1.0)
	await _lean(JOY_AXIS_LEFT_X, 0.14)
	var at := h.position
	await t._frames(40)
	t._check(h.position.distance_to(at) < 0.05, "a drifting stick does not move him")
	await _lean(JOY_AXIS_LEFT_X, 1.0)
	await t._frames(40)
	t._check(SliceKeys.pad and lv.using_pad and h.position.distance_to(at) > 1.5, "the left stick walks him (%.1f m)" % h.position.distance_to(at))
	await _calm(0.6)
	await _hold(JOY_BUTTON_A, true)
	await _hold(JOY_BUTTON_A, false)
	t._check(h.mover.state == "air", "A jumps")
	await _calm()
	await _hold(JOY_BUTTON_B, true)
	t._check(h.dodge_t > 0.0, "B dodges")
	await _hold(JOY_BUTTON_B, false)
	await _calm()


func _striking() -> void:
	h.equip("gada")
	await _calm()
	await _hold(JOY_BUTTON_RIGHT_SHOULDER, true)
	t._check(h.attacking() and h.move_id != "", "RB strikes (%s)" % h.move_id)
	await _hold(JOY_BUTTON_RIGHT_SHOULDER, false)
	await _calm(2.4)
	await _lean(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await t._frames(70)
	t._check(h.attacking() and h.charge > 0.4, "RT held charges the heavy blow (%.2f)" % h.charge)
	await _lean(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	await _calm(2.4)
	var was := h.weapon
	await _button(R)
	await t._frames(4)
	t._check(h.weapon != was, "a tap of D-pad right takes the next weapon (%s, %s)" % [was, h.weapon])
	await _hold(R, true)
	await t._frames(16)
	t._check(main.hud.wheel.open, "D-pad right held opens the wheel")
	await _lean(JOY_AXIS_LEFT_Y, -1.0)
	await _hold(R, false)
	await _calm(0.3)
	t._check(not main.hud.wheel.open and h.weapon == SliceMoves.ORDER[0], "the stick chooses in it (%s)" % h.weapon)
	h.equip("gada")


func _aiming() -> void:
	h.mover.place(Vector3(0, 0, 3)) # open ground, no bough above
	h.position = h.mover.pos
	await _calm()
	var way := h.forward()
	var a := _dummy(h.position + way * 6.0)
	var b := _dummy(h.position + way * 6.0 + way.cross(Vector3.UP) * 5.0)
	await t._frames(4)
	await _button(JOY_BUTTON_RIGHT_STICK)
	t._check(lv.mark.foe == a, "R3 marks the foe he faces")
	await t._frames(40)
	t._check(lv.mark.foe == a, "and he stays marked with no button held")
	var to := ((b.position - a.position) * Vector3(1, 0, 1)).normalized()
	var stick := Vector2(to.dot(Vector3(-1, 0, 1).normalized()), -to.dot(Vector3(1, 0, 1).normalized()))
	await _lean(JOY_AXIS_RIGHT_X, stick.x)
	await _lean(JOY_AXIS_RIGHT_Y, stick.y)
	await t._frames(4)
	t._check(lv.mark.foe == b, "a flick of the right stick marks the next")
	await _lean(JOY_AXIS_RIGHT_X, 0.0)
	await _lean(JOY_AXIS_RIGHT_Y, 0.0)
	await _button(JOY_BUTTON_RIGHT_SHOULDER)
	t._check(h.aim.angle_to((b.position - h.position) * Vector3(1, 0, 1)) < 0.2, "and blows go to the one he marked")
	await _button(JOY_BUTTON_RIGHT_STICK)
	await t._frames(4)
	t._check(not lv.mark.on(), "R3 again lets go of him")
	lv.demons.clear()
	a.queue_free()
	b.queue_free()
	await _calm(2.0)
	await _lean(JOY_AXIS_RIGHT_Y, -1.0) # up; left and right turn the picture (gaze.gd)
	await t._frames(50)
	t._check(lv.mark._peek.length() > 3.0, "with no foe the right stick looks ahead")
	await _calm()


func _powers() -> void:
	var dv := lv.devotion
	dv.d.level = 7
	h.bhakti = 100.0
	h.power_cd = 0.0
	await _button(U)
	t._check(h.power_cd > 0.0, "D-pad up is the Bhakti Wave")
	await _calm()
	h.bhakti = 100.0
	await _button(L)
	t._check(dv.shield.left > 0.0, "D-pad left raises the shield")
	dv.shield.lower()
	lv.gifts.have = ["vayu"]
	lv.gifts.wait.clear()
	await _calm(0.6)
	await _lean(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await _lean(JOY_AXIS_TRIGGER_LEFT, 0.0)
	t._check(lv.gifts.wait.get("vayu", 0.0) > 0.0, "a tap of LT uses the gift of a god")
	lv.gifts.have = []
	await _calm()


func _crouched() -> void:
	var dv := lv.devotion
	await _button(JOY_BUTTON_LEFT_STICK)
	t._check(h.crouching, "pressing the left stick crouches")
	var calls := h.call_cd
	await _button(D)
	t._check(h.call_cd > calls, "crouched, D-pad down calls like a koel")
	h.bhakti = 100.0
	lv.bag.d.traps = {}
	await _calm(0.4)
	await _button(L)
	t._check(dv.shield.left > 0.0, "crouched without a trap, D-pad left is still the shield")
	dv.shield.lower()
	if not h.crouching:
		await _button(JOY_BUTTON_LEFT_STICK)
	await _button(JOY_BUTTON_LEFT_STICK)
	t._check(not h.crouching, "and he stands up again")


func _bags() -> void:
	h.salves = 2
	h.hp = 30.0
	await _button(JOY_BUTTON_X)
	await t._frames(6)
	t._check(h.salves == 1 or h.heal_left > 0.0 or h.hp > 31.0, "X takes medicine")
	h.salves = 2
	await _hold(JOY_BUTTON_X, true)
	await t._frames(20)
	t._check(main.hud.cures.open or lv.bag.cures().size() < 2, "X held opens the choice")
	await _hold(JOY_BUTTON_X, false)
	for q in [[JOY_BUTTON_BACK, "satchel"], [JOY_BUTTON_BACK, "map"], [JOY_BUTTON_START, "pause"]]:
		if q[1] == "satchel":
			await _hold(q[0], true)
			await t._frames(24)
			await _hold(q[0], false)
		else:
			await _button(q[0])
		await t._frames(6)
		t._check(main.paused and main.menu.page == q[1], "%s opens the %s (%s)" % [SliceKeys.button_words("b:%d" % q[0]), q[1], main.menu.page])
		await _button(JOY_BUTTON_B)
		await t._frames(6)
		t._check(not main.paused, "and B closes it")
		t._check(h.dodge_t <= 0.0, "without a dodge")


## Every leaf of the pause menu and of the title, down with the D-pad, in with A, out with B.
func _pages() -> void:
	for from: String in ["pause", "title"]:
		if from == "pause":
			await _button(JOY_BUTTON_START)
		else:
			main.show_title()
		await t._frames(10)
		var names: Array[String] = []
		for i in 14:
			var w := _focus()
			if w in names or w == "":
				break
			names.append(w)
			await _button(D)
		t._check(names.size() >= 6, "the %s is walked with the D-pad: %s" % [from, ", ".join(names)])
		for w: String in ["Map", "Satchel", "Bhakti", "Settings", "Levels", "More"]:
			if not w in names:
				continue
			for i in 14:
				if _focus() == w:
					break
				await _button(D)
			await _button(JOY_BUTTON_A)
			await t._frames(8)
			var inside: bool = main.menu.page != from
			t._check(inside, "%s, %s opens with A (%s)" % [from, w, main.menu.page])
			if not inside:
				continue
			if w == "Settings":
				for i in 4:
					await _button(JOY_BUTTON_RIGHT_SHOULDER)
				t._check(_focus() == "Xbox controller", "RB turns the pages of the settings (%s)" % _focus())
				await _button(JOY_BUTTON_A)
				var row := main.get_viewport().gui_get_focus_owner() as SliceRow
				t._check(row != null, "A steps into the page")
				if row:
					var v: Variant = row.value
					await _button(L)
					t._check(row.value != v, "the D-pad changes a setting")
					await _button(R)
			await _button(JOY_BUTTON_B)
			await t._frames(8)
			if main.menu.page != from:
				await _button(JOY_BUTTON_B)
				await t._frames(8)
			t._check(main.menu.page == from, "and B leads back (%s)" % main.menu.page)
		if from == "pause":
			await _button(JOY_BUTTON_B)
			await t._frames(6)
	_alone()


## Resume with A must not make him jump; a stick or a tree changes what L3 does; a knock against the desk is no mouse.
func _leaks() -> void:
	await _calm()
	await _button(JOY_BUTTON_START)
	await t._frames(8)
	var high := h.position.y
	await _button(JOY_BUTTON_A)
	await t._frames(12)
	t._check(not main.paused and h.mover.state == "ground" and h.position.y - high < 0.2, "Resume with A goes on without a jump")
	await _calm(0.4)
	var m := InputEventMouseMotion.new()
	m.screen_relative = Vector2(9, 4)
	Input.parse_input_event(m)
	await t._frames(3)
	t._check(SliceKeys.pad, "a small knock of the mouse does not take the pad away (%s)" % SliceKeys._nudged)
	for i in 12:
		var e := InputEventMouseMotion.new()
		e.screen_relative = Vector2(9, 4)
		Input.parse_input_event(e)
		await t._frames(1)
	t._check(not SliceKeys.pad, "a real movement gives him the mouse")
	await _button(JOY_BUTTON_X)
	t._check(SliceKeys.pad, "and a button the pad again")
	await _hold(JOY_BUTTON_A, true)
	await _hold(JOY_BUTTON_A, false)
	await _button(JOY_BUTTON_LEFT_STICK)
	t._check(not h.crouching, "L3 in the air does not crouch")
	await _calm()


## Up into a tree with A, down on the tail and up again with L3, off with B.
func _tree() -> void:
	var seat: SliceWorld.Perch = null
	for p in lv.world.perches:
		if p.gives() and not p.limbs.is_empty() and (seat == null or p.foot.distance_to(h.position) < seat.foot.distance_to(h.position)):
			seat = p
	t._check(seat != null, "there is a tree to sit on")
	if seat == null:
		return
	var way := (h.position - seat.foot) * Vector3(1, 0, 1)
	way = way.normalized() if way.length() > 0.1 else Vector3.RIGHT
	h.mover.place(seat.foot + way * 3.0 + Vector3(0, 0.2, 0))
	h.position = h.mover.pos
	await _calm(0.4)
	SliceKeys._worn = 0.0
	SliceKeys.felt.clear()
	h.mover.vault(seat)
	for i in 180:
		await t._frames(1)
		if h.mover.perch == seat and h.mover.state == "ground":
			break
	t._check(h.mover.perch == seat, "he sits on the tree")
	await t._frames(20)
	t._check("tree" in SliceKeys.felt, "and the hands feel the branch give (%s)" % [SliceKeys.felt])
	await _button(JOY_BUTTON_LEFT_STICK)
	await t._frames(50)
	t._check(h.mover.state == "hang" and not h.crouching, "L3 hangs him by the tail (%s)" % h.mover.state)
	await _button(JOY_BUTTON_LEFT_STICK)
	await t._frames(90)
	t._check(h.mover.state != "hang" and h.in_crown(), "L3 again takes him up (%s)" % h.mover.state)
	lv.gifts.have = ["indra"]
	lv.gifts.wait.clear()
	await _lean(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await t._frames(16)
	t._check(lv.gifts.pad.on, "from the tree LT aims a god's power")
	await _lean(JOY_AXIS_TRIGGER_LEFT, 0.0)
	lv.gifts.have = []
	await _calm(0.5)
	await _button(JOY_BUTTON_B)
	await t._frames(90)
	t._check(h.mover.perch == null and not h.in_crown(), "B lets go")
	await _calm()


func _shiver() -> void:
	var was := SliceKeys.strength
	SliceKeys.pad = true
	SliceKeys.still()
	SliceKeys._worn = 0.0
	SliceKeys.felt.clear()
	SliceKeys.strength = 0.0
	SliceKeys.feel("parry")
	t._check(SliceKeys.felt.is_empty(), "with vibration off nothing is felt")
	SliceKeys.strength = 0.75
	SliceKeys.feel("light")
	SliceKeys.feel("parry")
	SliceKeys.feel("light")
	t._check(SliceKeys.felt == ["light", "parry"], "a parry breaks off a light blow, never the other way (%s)" % [SliceKeys.felt])
	SliceKeys.still()
	SliceKeys._weight = 0
	SliceKeys.felt.clear()
	for i in 60:
		SliceKeys._beat_end = 0
		SliceKeys._beats.clear()
		SliceKeys.feel("light")
	t._check(SliceKeys.felt.size() < 25, "many blows at once do not become a hum (%d of 60)" % SliceKeys.felt.size())
	for q in SliceKeys.FEEL:
		var secs := 0.0
		for b in SliceKeys.FEEL[q].slice(1):
			secs += b[2]
		if secs > 0.45:
			t._check(false, "%s is short (%.2f s)" % [q, secs])
	SliceKeys.still()
	SliceKeys.strength = was
	t._check(main.settings.has("vibration"), "the shiver has its own setting")
