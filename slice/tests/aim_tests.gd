extends "res://slice/tests/pad_tests.gd"
## A god's power with a gamepad: does the spot go anywhere within reach and stay there, and does a
## quick press go to the right thing by itself, for all nine powers? Real trigger and stick events.
##   godot --headless --fixed-fps 60 -- --slice-tests part=aim level=playground
##   part=aim on a level of the story tries the powers that need no such place.

const LT := JOY_AXIS_TRIGGER_LEFT


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	main = t.get_parent()
	h = lv.hero
	SliceKeys.reset()
	SliceKeys.pad = true
	if lv.mode != "play":
		lv.start_play()
	await t._frames(20)
	_alone()
	if lv.playground == null:
		await _old_powers()
		return
	if "shots" in OS.get_cmdline_user_args(): # with a screen: shots/aim
		await _shots()
		return
	await _free()
	await _quick()
	await _pieces()
	await _changing()
	await _anew()


func _stand(x: float, z: float, look := Vector3.BACK) -> void:
	lv.gifts.clear()
	h.mover.place(lv.ground([x, z]) + Vector3(0, 0.1, 0))
	h.position = h.mover.pos
	h.bhakti = 0.0
	await _calm(0.3)
	_look(look.normalized())
	await t._frames(2)


func _look(way: Vector3) -> void:
	h.facing = atan2(way.x, way.z)
	h.mover.face = way


func _own(id: String) -> void:
	lv.gifts.at = lv.gifts.have.find(id)


func _tap() -> void:
	await _lean(LT, 1.0)
	await _lean(LT, 0.0)


func _clear_foes() -> void:
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _free() -> void:
	var g := lv.gifts as SlicePowers
	_clear_foes()
	for id: String in ["varuna", "agni", "indra", "surya", "ashvins", "vishvakarma"]:
		await _stand(38, 27)
		_clear_foes()
		_own(id)
		await _lean(LT, 1.0)
		await t._frames(16)
		t._check(g.pad.on and g.aim.on, "%s: LT held shows where it will go" % id)
		var seen: Array[float] = []
		await _lean(JOY_AXIS_RIGHT_X, -0.6)
		var last := g.pad.off
		var jump := 0.0
		for i in 60:
			await t._frames(1)
			jump = maxf(jump, last.distance_to(g.pad.off))
			last = g.pad.off
			seen.append(snappedf(last.length(), 0.1))
		await _lean(JOY_AXIS_RIGHT_X, 0.0)
		var kinds := {}
		for s in seen:
			kinds[s] = true
		t._check(jump < 0.5 and kinds.size() > 12, "%s: it glides, no fixed distances (%d different ones, largest step %.2f m)" % [id, kinds.size(), jump])
		t._check(g.pad.off.length() <= SlicePowers.REACH[id] + 0.01, "%s: never beyond its reach" % id)
		var stays := g.pad.off
		await t._frames(40)
		t._check(g.pad.on and g.pad.off.distance_to(stays) < 0.05, "%s: it stays where the stick left it" % id)
		g.pad.off = Vector3(-3.3, 0, 2.1) # a place near by, and any other
		await t._frames(2)
		if id != "surya": # light stops at whatever stands in its way
			t._check(_flat(g.aim.spot, h.position + g.pad.off) < 0.3, "%s: and lies exactly there (%.2f m off)" % [id, _flat(g.aim.spot, h.position + g.pad.off)])
		var got := []
		var hear := func(what, from, _d, _r): got.append([what, from])
		g.used.connect(hear)
		var made := g.stones().size()
		await _lean(LT, 0.0)
		g.used.disconnect(hear)
		t._check(not g.pad.on and not g.aim.on and (not got.is_empty() or g.stones().size() > made or is_instance_valid(g.twin) or not g._balls.is_empty()), "%s: letting go sends it" % id)
	await _stand(38, 27)
	_own("indra")
	await _lean(LT, 1.0)
	await t._frames(16)
	await _button(JOY_BUTTON_B)
	t._check(not g.pad.on and h.dodge_t <= 0.0, "B puts it away without a dodge")
	await _lean(LT, 0.0)
	await _lean(LT, 1.0)
	await t._frames(16)
	await _button(JOY_BUTTON_RIGHT_SHOULDER)
	t._check(not g.pad.on and not h.attacking(), "RB sends it too, and strikes no blow")
	await _lean(LT, 0.0)
	await t._frames(3)
	await _calm(0.5)


func _quick() -> void:
	var g := lv.gifts as SlicePowers
	for id: String in ["surya", "indra", "vayu", "agni", "ashvins", "varuna", "vishvakarma"]:
		await _stand(38, 27)
		_clear_foes()
		_own(id)
		var near := _dummy(h.position + Vector3(-1.0, 0, 5.0))
		var far := _dummy(h.position + Vector3(2.0, 0, 9.0))
		await t._frames(3)
		var goes := g._quick_spot(h)
		var room := 2.0 if id == "ashvins" else 0.6
		t._check(g.pad.what == "foe" and _flat(goes, near.position) < room, "%s: a quick press goes to the nearest foe (%s, %.1f m off)" % [id, g.pad.what, _flat(goes, near.position)])
		var way := Vector3.FORWARD
		for i in [12, -12, 9, -9, 6, -6, 3, -3, 0]: # level ground on the other side
			var w := Vector3.FORWARD.rotated(Vector3.UP, i * 0.12)
			if absf(lv.height_at(h.position.x + w.x * 4.6, h.position.z + w.z * 4.6) - h.position.y) < 1.0:
				way = w
		_look(way) # his back to both
		var behind := _dummy(h.position + way * 4.6)
		await t._frames(1)
		_look(way)
		goes = g._quick_spot(h)
		t._check(_flat(goes, behind.position) < room, "%s: of two as near, to the one he faces (%s; he %s, looks %s; behind %s %s, near %s)" % [id, goes, h.position, h.forward(), behind.position, behind.state, near.position])
		var hp: float = behind.hp
		await _tap()
		await t._frames(70)
		if id in ["indra", "agni", "vayu"]:
			t._check(not is_instance_valid(behind) or behind.hp < hp, "%s: and strikes him" % id)
		for d in [near, far, behind]:
			if is_instance_valid(d):
				d.queue_free()
		lv.demons.clear()
	await _stand(38, 27)
	_clear_foes()
	_own("vishvakarma")
	for i in 2:
		await _tap()
		await t._frames(30)
	t._check(g.stones().size() == 2, "with no foe, two quick presses raise two stones, one behind the other (%d)" % g.stones().size())
	await _stand(38, 27)
	_own("garuda")
	await _tap()
	await t._frames(6)
	t._check(g.wings > 0.0, "Garuda's wings open at a press")
	await _calm(1.0)


## The things a power is meant for, where nobody stands about.
func _pieces() -> void:
	var g := lv.gifts as SlicePowers
	var s := lv.playground.spots
	for q in [
		["surya", -5, 116, Vector3.LEFT, "veil", func(): return s.of("pg_veil").goes or s.of("pg_veil").box == null],
		["surya", 0, 110, Vector3(1, 0, 0.6), "spring", func(): return s.of("pg_spring").goes or s.of("pg_spring").clean > 0.1],
		["vayu", -34, 136, Vector3.BACK, "smoke", func(): return s.of("pg_smoke").puffs.any(func(p): return p.back > 0.0)],
		["vayu", -41, 144, Vector3(-0.5, 0, 1), "mill", func(): return s.of("pg_gate").up > 0.0 or s.all("mill").any(func(p): return p.spin > 0.0)],
		["ashvins", 18, 9, Vector3.RIGHT, "plate", func(): return is_instance_valid(g.twin)],
	]:
		await _stand(q[1], q[2], q[3])
		_clear_foes()
		_own(q[0])
		g._quick_spot(h)
		var chose := g.pad.what
		await _tap()
		await t._frames(12)
		t._check(chose == q[4] and q[5].call(), "%s: with no foe about, a quick press finds the %s (%s)" % [q[0], q[4], chose])
	await _stand(-35, 16, Vector3.LEFT)
	_clear_foes()
	_own("ocean")
	await _tap()
	await t._frames(20)
	t._check(not g._tide.is_empty(), "ocean: by the sea a quick press calls the tide")
	await _calm(1.0)


func _changing() -> void:
	var g := lv.gifts as SlicePowers
	await _stand(38, 27)
	_clear_foes()
	_own("surya")
	h.bhakti = 100.0
	h.power_cd = 0.0
	await _lean(LT, 1.0)
	await t._frames(16)
	var seen: Array[String] = [g.now()]
	for i in 8:
		await _button(R)
		seen.append(g.now())
	var all := {}
	for id in seen:
		all[id] = true
	t._check(all.size() == 9 and g.pad.on, "while LT is held the D-pad goes through all nine powers (%s)" % ", ".join(seen))
	for i in 9:
		if g.now() == "vishvakarma":
			break
		await _button(L)
	var high := g.height
	await _button(U)
	await _button(U)
	t._check(g.height > high or high == 2, "and D-pad up makes the stone higher")
	t._check(h.power_cd <= 0.0 and h.bhakti >= 99.0 and lv.devotion.shield.left <= 0.0 and not main.hud.wheel.open, "without the wave, the shield or the weapon wheel")
	await _button(JOY_BUTTON_B)
	await _calm(0.6)
	await _button(U)
	t._check(h.power_cd > 0.0, "afterwards D-pad up is the wave again")
	await _calm()


## Levels whose powers work at once (gifts.gd).
## The twin who stands already: a tap changes places with him, held he is sent somewhere else.
func _anew() -> void:
	var g := lv.gifts as SlicePowers
	_clear_foes()
	await _stand(38, 27)
	_own("ashvins")
	g.wait.clear()
	await _tap()
	await t._frames(90)
	var first: Node3D = g.twin
	var stood := h.position
	await _tap()
	await t._frames(6)
	t._check(is_instance_valid(first) and g.twin == first and _flat(h.position, stood) > 1.0, "a tap changes places with the twin")
	g.wait.clear()
	await _lean(LT, 1.0)
	await t._frames(24)
	t._check(g.pad.on and g.aim.on and g.twin == first, "LT held chooses a new place for him while he still stands")
	await _lean(LT, 0.0)
	await t._frames(4)
	t._check(is_instance_valid(g.twin) and g.twin != first, "let go, he is sent there")
	g._drop_twin()


func _old_powers() -> void:
	var g := lv.gifts
	g.have = ["indra", "varuna", "vishvakarma", "vayu", "agni"]
	for id: String in ["indra", "varuna", "vishvakarma"]:
		h.mover.place(Vector3(0, lv.height_at(0, 3), 3))
		h.position = h.mover.pos
		_own(id)
		g.wait.clear()
		await _calm(0.6)
		await _lean(LT, 1.0)
		await t._frames(16)
		t._check(g.pad.on and g._sight and g._sight.on, "%s: LT held shows where it will go" % id)
		var got := []
		g.pad.off = Vector3(3.1, 0, 2.2)
		var hear := func(what, from, dir, reach): got.append([what, from + dir * reach])
		g.used.connect(hear)
		await _lean(LT, 0.0)
		g.used.disconnect(hear)
		t._check(not got.is_empty() and got[0][0] == id, "%s: letting go sends it" % id)
		if id in ["indra", "varuna"] and not got.is_empty():
			t._check(_flat(got[0][1], h.position + Vector3(3.1, 0, 2.2)) < 0.4, "%s: exactly there (%.2f m off)" % [id, _flat(got[0][1], h.position + Vector3(3.1, 0, 2.2))])
	g.have = []


## Pictures of aiming with the pad, as the player sees it.
func _shots() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots/aim")
	t.get_window().size = Vector2i(1280, 720)
	for q in [["indra", -13, 16.5, Vector3(4.0, 0, 3.0)], ["varuna", 38, 27, Vector3(-4.5, 0, 5.0)]]:
		await _stand(q[1], q[2])
		_own(q[0])
		lv.snap_camera()
		await _lean(LT, 1.0)
		await t._frames(14)
		lv.gifts.pad.off = q[3]
		await t._frames(90)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_png("res://shots/aim/%s.png" % q[0])
		print("snap ", q[0])
		await _button(JOY_BUTTON_B)
		await _lean(LT, 0.0)
