extends RefCounted
## Checks saving: -- --slice-tests part=save
## The checks that need the game to really close and open again are in
## tools/test_saves.sh, which calls this with part=save1, save2, ...

var t: Node
var main: Node
var lv: SliceLevel
var h: SliceHero


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	main = t.main
	lv = level
	h = lv.hero
	_files()
	_old_saves()
	await _lamps()
	await _menus()


func _put(file: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(SliceSave.dir)
	var f := FileAccess.open(SliceSave.dir + file, FileAccess.WRITE)
	f.store_string(text)
	f.close()


# ------------------------------------------------------------------ the file itself
func _files() -> void:
	SliceSave.wipe()
	SliceSave.open()
	t._check(SliceSave.data.format == SliceSave.FORMAT and SliceSave.trouble == "", "no save yet is no trouble")
	var p := SliceSave.part("bag", {"wood": 0, "seen": {}, "name": "x"})
	p.wood = 7
	t._check(SliceSave.write(), "it writes")
	SliceSave.data = {}
	SliceSave.open()
	p = SliceSave.part("bag", {"wood": 0, "seen": {}, "name": "x", "teak": 3})
	t._check(p.wood == 7 and p.wood is int and p.teak == 3, "it reads back whole numbers, and a new thing starts at its first value")
	SliceSave.write()

	_put("journey.json", "{\"format\": 1, \"bag\": {\"wo")
	SliceSave.open()
	t._check(SliceSave.part("bag", {"wood": 0}).wood == 7 and SliceSave.trouble != "", "a torn save: the one before it is used")
	t._check(FileAccess.file_exists(SliceSave.dir + "journey.damaged.json"), "and the torn one is kept aside")

	for junk in ["", "[]", "null", "{}", "\u0001\u0002", "{\"format\": \"x\", \"bag\": 5, \"run\": [], \"levels\": \"no\"}"]:
		SliceSave.wipe()
		_put("journey.json", junk)
		SliceSave.open()
		t._check(SliceSave.part("bag", {"wood": 0}).wood == 0 and not lv.progress.can_continue(), "junk does no harm (%s)" % junk.left(12).c_escape())
	SliceSave.wipe()
	_put("journey.json", "{\"format\": 1, \"bag\": {\"wood\": \"many\", \"seen\": 4}}")
	SliceSave.open()
	p = SliceSave.part("bag", {"wood": 0, "seen": {}})
	t._check(p.wood == 0 and p.seen is Dictionary, "a value of the wrong kind falls back")

	SliceSave.wipe()
	_put("journey.json", "{\"format\": 99, \"game\": \"9.0\", \"flying\": {\"height\": 4}, \"bag\": {\"wood\": 2, \"gems\": 5}}")
	SliceSave.open()
	SliceSave.part("bag", {"wood": 0}).wood = 3
	SliceSave.write()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SliceSave.dir + "journey.json"))
	t._check(d.bag.wood == 3 and d.bag.gems == 5 and d.flying.height == 4 and d.format == 99, "a save from a later game keeps what this one does not know")
	t._check(Array(DirAccess.get_files_at(SliceSave.dir)).any(func(f): return f.begins_with("journey.before-")), "and is copied before another version writes over it")
	SliceSave.wipe()
	SliceSave.open()


## Every save ever made by a released game must still open: add one file per
## format to slice/tests/saves/ and never change the old ones.
func _old_saves() -> void:
	var dir := "res://slice/tests/saves/"
	var n := 0
	for f in DirAccess.get_files_at(dir):
		if not f.ends_with(".json"):
			continue
		n += 1
		SliceSave.wipe()
		_put("journey.json", FileAccess.get_file_as_string(dir + f))
		SliceSave.open()
		t._check(SliceSave.trouble == "" and lv.progress.can_continue(), "old save opens: " + f)
	t._check(n > 0, "there are old saves to try")
	SliceSave.wipe()
	SliceSave.open()


# ------------------------------------------------------------------ in play
func _lamps() -> void:
	await main._begin("start")
	await t._frames(5)
	t._check(lv.lamps.size() == 3, "three lamps on the way")
	for l in lv.lamps:
		var free: Vector3 = lv.world.collide(l.at, 0.45).p
		t._check(Vector2(free.x - l.at.x, free.z - l.at.z).length() < 0.05, "nothing stands where %s wakes him" % l.title)
		t._check(_wood_before(l.at) == 0 and _wood_before(l.position, 12) == 0, "no trunk hides %s from the camera (%d, %d)" % [l.title, _wood_before(l.at), _wood_before(l.position, 12)])
	var gate: SliceLamp = lv.progress.lamp("smoke")
	gate.kindle(true)
	h.mover.place(gate.at)
	h.position = h.mover.pos
	for d in lv.demons: # they all look his way
		if d.group == "a2":
			d.looks = [atan2(h.position.x - d.position.x, h.position.z - d.position.z)]
			d.facing = d.looks[0]
	await t._frames(600)
	t._check(lv._live_demons() == 0, "at the gate he can stand and breathe, though the second camp is near (%d)" % lv._live_demons())
	h.mover.place(gate.at + Vector3(0, 0, -4.0))
	h.position = h.mover.pos
	await t._frames(300)
	t._check(lv._live_demons() > 0, "but not a few steps further")
	for d in lv.demons.duplicate():
		if d.group == "a2":
			d.go_home()
	var l: SliceLamp = lv.lamps[0]
	h.mover.place(l.at)
	h.position = h.mover.pos
	h.hp = 30.0
	h.salves = 0
	await t._frames(3)
	t._check("Light" in main.hud._prompt, "he is asked to light it (%s)" % main.hud._prompt)
	Input.action_press("s_interact")
	await t._frames(2)
	Input.action_release("s_interact")
	await t._frames(3)
	t._check(l.lit and h.hp == h.max_hp and h.salves == h.max_salves and lv.checkpoint.distance_to(l.at) < 0.1, "a lamp lights, heals and is his way back")
	t._check(FileAccess.file_exists(SliceSave.dir + "journey.json") and lv.progress.can_continue(), "and it is saved")
	h.hp = 30.0
	await t._frames(2)
	t._check("Rest" in main.hud._prompt, "a lit lamp offers rest (%s)" % main.hud._prompt)
	var foe := lv._spawn("grunt", h.position + Vector3(4, 0, 0), "film", false)
	foe.wake()
	foe.state = "chase"
	await t._frames(2)
	t._check(not "Rest" in main.hud._prompt, "but not with a rakshasa at his heels (%s)" % main.hud._prompt)
	lv.demons.erase(foe)
	foe.queue_free()
	await t._frames(2)
	Input.action_press("s_interact")
	await t._frames(2)
	Input.action_release("s_interact")
	t._check(h.hp == h.max_hp, "rest heals")


## Trunks and thick boughs between the camera and this place.
func _wood_before(p: Vector3, from := 1) -> int:
	var up := deg_to_rad(SliceLevel.CAM_PITCH)
	var a := p + Vector3(0, 1.0, 0)
	var b := a + Vector3(-0.7071 * cos(up), sin(up), -0.7071 * cos(up)) * SliceLevel.CAM_DIST
	var n := 0
	for i in range(from, 40): # from 12: past the shrine itself
		var q := a.lerp(b, i / 40.0) - Vector3(0, 0.8, 0)
		n += int((lv.world.collide(q, 0.35).p as Vector3).distance_to(q) > 0.02)
	return n


## Where a lamp could stand (only to choose a place: part=lampmap).
func lamp_map(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	for z in range(85, 96):
		var row := "%3d " % z
		for x2 in range(-14, 15):
			var p := Vector3(x2 * 0.5, lv.height_at(x2 * 0.5, z), z)
			var free: Vector3 = lv.world.collide(p, 1.0).p
			row += "#" if free.distance_to(p) > 0.05 else ("t" if _wood_before(p) > 0 else ".")
		print(row, "   x -7 .. 7")
	for b in lv.world.boxes:
		if Vector2(b.c.x + 1, b.c.y - 90).length() < 9:
			print("box ", b.c, " half ", b.h, " y ", b.y0, " ", b.y1)
	t._check(true, "map")


# ------------------------------------------------------------------ menus
func _leaves() -> Array:
	var out := []
	for n in main.menu._root.find_children("*", "", true, false):
		if n is SliceLeafButton or n is SliceRow:
			out.append(n.words)
	return out


func _menus() -> void:
	main.menu.title()
	await t._frames(2)
	t._check(main.menu._first.words == "Continue" and "New game" in _leaves(), "with a save, the title offers Continue first")
	main.menu.anew("start")
	await t._frames(2)
	t._check(main.menu.page == "anew" and main.menu._first.words == "Keep my place", "a new journey asks before it replaces the old")
	main.menu.close()
	lv.progress.won()
	t._check(not lv.progress.can_continue() and lv.progress.level_record().done == 1, "a finished level has no Continue, but is remembered")
	main.menu.title()
	await t._frames(2)
	t._check(not SliceCampaign.has(lv.plan.id) or main.menu._first.get_meta("tells").begins_with("Chapter 1: "), "then the title offers the next level (%s)" % main.menu._first.get_meta("tells"))
	main.menu.close()


# ------------------------------------------------------------------ across closing and opening (tools/test_saves.sh)
func across(tests: Node, level: SliceLevel, step: String) -> void:
	t = tests
	main = t.main
	lv = level
	h = lv.hero
	var m := (lv.missions[0] as SliceMission)
	match step:
		"save1": # plays, then is killed without any goodbye
			await main._begin("start")
			await t._frames(5)
			lv.lamps[0].kindle()
			for d in lv.demons.duplicate():
				if d.group == "a1":
					d.take_hit(d.hp + 1, h.position)
			for i in 2:
				for d in lv.demons.duplicate():
					if is_instance_valid(d) and d.group == "a2" and not d.dead:
						d.take_hit(d.hp + 1, h.position)
						break
			await t._frames(5)
			h.weapon = "spear"
			h.bhakti = 61.0
			lv.elapsed = 300.0
			m.entered = true
			m._cut_drum()
			m._free(m.captives[1])
			await t._frames(5)
			print("SAVED")
			OS.kill(OS.get_process_id())
		"save2": # continues, looks, plays on and closes the window
			t._check(lv.progress.can_continue(), "after a hard kill there is a journey to continue")
			await main._begin("continue")
			await t._frames(5)
			t._check(h.position.distance_to(m.captives[1].at) < 6.0, "he wakes near the scout he freed")
			t._check(h.weapon == "spear" and absf(h.bhakti - 81.0) < 12.0, "same weapon, same Bhakti (%s, %.0f)" % [h.weapon, h.bhakti])
			t._check(lv.camps_broken == ["a1"] and lv._group_left("a1") == 0, "the broken camp stays broken")
			t._check(lv._group_left("a2") == lv.plan.camps.a2.guards.size() - 2, "the slain stay slain (%d left)" % lv._group_left("a2"))
			t._check(m.drum_cut and m.captives[1].free and m.left_to_free() == 2 and not m.done, "the mission goes on where it was")
			t._check(lv.elapsed >= 300.0 and lv.elapsed < 320.0 and h.kills == 7, "time and count go on (%.0f s, %d)" % [lv.elapsed, h.kills])
			t._check(lv.lamps[0].lit and not lv.lamps[1].lit, "the lit lamp burns, the others wait")
			for c in m.captives:
				if not c.free:
					m._free(c)
			await t._frames(3)
			t._check(h.max_salves == 4, "never seen: a fourth salve")
			lv.checkpoint = lv.lamps[2].at
			h.kills = 9
			main.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
		"save3": # the mission's gift stays, also on a new journey; wins
			await main._begin("continue")
			await t._frames(5)
			t._check(m.done and lv.scouts_freed and h.max_salves == 4 and h.salves == 4, "the finished mission and its gift are kept")
			t._check(h.kills == 9 and h.position.distance_to(lv.lamps[2].at) < 1.0, "what he did after the last lamp is kept too")
			h.position = Vector3(-3, 0, 112)
			h.mover.place(h.position)
			await t._frames(5)
			t._check(lv.stage == "boss", "Vikata wakes")
			lv.progress.save()
		"save4": # closed in the middle of the boss fight
			await main._begin("continue")
			await t._frames(5)
			t._check(lv.stage == "roam" and lv.world.ring_r == 0.0 and h.position.z > 86.0, "closed in the boss fight, he wakes before it")
			h.mover.place(Vector3(-3, 0, 112))
			h.position = h.mover.pos
			await t._frames(5)
			await t._frames(240) # his entrance
			for i in 14: # each stage, his knees, the last blow; some land while nothing hurts him
				lv.boss.take_hit(lv.boss.hp + 1, h.position)
				await t._frames(150)
				if lv.stage == "won":
					break
			t._check(lv.stage == "won", "Vikata falls")
		"save5":
			t._check(not lv.progress.can_continue() and lv.progress.level_record().done == 1, "closed in the last scene, the win still counts")
			await main._begin("start")
			await t._frames(5)
			t._check(h.max_salves == 4 and lv.demons.size() > 15 and not m.done, "a new journey: rakshasas are back, the gift stays")
			m.entered = true
			for c in m.captives:
				m._free(c)
			t._check(h.max_salves == 4, "and the gift is given only once")
