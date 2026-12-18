extends Node
## Automatic checks:  godot --headless --path . -- --run-tests
## 1. Every level file loads and passes the level check.
## 2. Every level runs for a few seconds without script errors.
## 3. A robot "pilot" finishes every level's story steps in order, which proves
##    each level can be completed (it cheats on the fighting).
## 4. The level editor can open, paint, place, undo and save a level.

var failures := []
var checked := 0


func _ready() -> void:
	await get_tree().process_frame
	Game.testing = true
	Game.progress.settings.sound = false
	for lv in Game.levels:
		await _test_level(lv.file)
	await _test_moves()
	await _test_editor()
	print("")
	print("Levels checked: %d" % checked)
	if failures.is_empty():
		print("ALL TESTS PASSED")
		get_tree().quit(0)
	else:
		for f in failures:
			print("FAIL: " + f)
		print("%d FAILURES" % failures.size())
		get_tree().quit(1)


func _fail(s: String) -> void:
	failures.append(s)
	push_error(s)


func _test_level(file: String) -> void:
	var data: Variant = Game.load_level(file)
	if not (data is Dictionary):
		_fail(file + ": does not load")
		return
	checked += 1
	for p in LevelCheck.check(data):
		_fail(file + ": " + p)
	var w := World.new()
	add_child(w)
	w.load_level(data.duplicate(true), file, false)
	var dt := 1.0 / 30.0
	# idle for 2 seconds: enemies act, nothing should crash
	for i in 60:
		w._process(dt)
	# walk the player in each direction a bit
	for d in [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]:
		for i in 10:
			w.move_body(w.player, d * 8.0, false)
			w._process(dt)
	# pilot: satisfy each story step
	var guard := 0
	while not w.won and guard < 40:
		guard += 1
		var steps: Array = w.steps()
		if w.step >= steps.size():
			break
		var when := str(steps[w.step].get("when", ""))
		_satisfy(w, when)
		for i in 5:
			w.player.hp = w.player.max_hp
			w.player.dead = false
			w._process(dt)
	if not w.won:
		var st: Array = w.steps()
		_fail("%s: robot could not finish story step %d (%s)" % [file, w.step + 1, st[w.step].get("when", "") if w.step < st.size() else "?"])
	w.queue_free()
	await get_tree().process_frame


func _satisfy(w: World, when: String) -> void:
	var parts := when.split(":")
	var verb: String = parts[0]
	var arg: String = parts[1] if parts.size() > 1 else ""
	match verb:
		"talk":
			for e in w.ents:
				if e.tag == arg and e.has_method("on_talk_done"):
					e.on_talk_done()
		"reach":
			for e in w.ents:
				if e.tag == arg or (arg == "exit" and e.data.get("type") == "exit"):
					if not e.active:
						continue
					w.player.position = e.position
					w.story_event("reach", arg)
		"defeat":
			for e in w.ents:
				if e is Enemy and e.tag == arg:
					e.active = true
					var n := 0
					while e.hostile() and n < 200:
						n += 1
						e.solid_t = 1.0
						e.smoke_form = false
						e.st = "tired"
						e.face = (w.player.position - e.position).normalized()
						e.hit(5, e.position, 0.0, "grip")
		"defeat_all":
			for e in w.ents:
				if e is Enemy and e.hostile():
					e.hp = 0
					e.hit(99, e.position, 0.0, "grip")
		"light":
			for e in w.ents:
				if e is PropEnt and e.kind == "shrine" and not e.lit:
					e.interact()
		"collect":
			var need := int(parts[2]) if parts.size() > 2 else 1
			for i in need:
				w.story_event("collect", arg)
		"survive":
			w.step_t += float(arg) + 1.0
		"break":
			for e in w.ents:
				if e.tag == arg:
					e.hit(99, e.position)


func _hold(w: World, action: String, seconds: float) -> void:
	Input.action_press(action)
	for i in int(seconds * 30):
		w.player.hp = w.player.max_hp
		w._process(1.0 / 30.0)
	Input.action_release(action)


func _test_moves() -> void:
	## Real movement on level 15: mud slide, river leap, vine climb, tail swing.
	var file := ""
	for lv in Game.levels:
		if lv.number == 15:
			file = lv.file
	var w := World.new()
	add_child(w)
	w.load_level(Game.load_level(file), file, false)
	var pl := w.player
	for e in w.ents:
		if e is Enemy or e is TrapEnt:
			e.active = false   # no interruptions
	# river: stand on the north bank and walk south
	pl.position = Vector2(870, 1120)
	_hold(w, "move_down", 2.5)
	if pl.position.y < 1360:
		_fail("moves: could not leap across the river stones (y=%d)" % pl.position.y)
	# mud: start at the top of the slope and do nothing; should slide down
	pl.position = Vector2(772, 720)
	pl.vel = Vector2.ZERO
	for i in 45:
		w._process(1.0 / 30.0)
	if pl.position.y < 800:
		_fail("moves: mud slide did not slide (y=%d)" % pl.position.y)
	# vine: climb from the bottom of the vines up onto the plateau
	pl.position = Vector2(2000, 1440)
	_hold(w, "move_up", 3.0)
	if w.terrain.kind(pl.position) != Terrain.HIGH:
		_fail("moves: vine climb did not reach the plateau (at %s, %s)" % [pl.position, Terrain.KIND_NAMES[w.terrain.kind(pl.position)]])
	# swing: stand by the branch and jump
	pl.position = Vector2(1600, 1530)
	pl.elev = 0.0
	Input.action_press("jump")
	w._process(1.0 / 30.0)
	Input.action_release("jump")
	for i in 40:
		w._process(1.0 / 30.0)
	if pl.position.x < 1900:
		_fail("moves: tail swing did not cross the ravine (x=%d)" % pl.position.x)
	# double jump: pressing jump in the air gives a second boost
	pl.position = Vector2(1200, 1520)
	pl.z = 50.0
	pl.vz = -50.0
	pl.jumps = 1
	await get_tree().process_frame
	Input.action_press("jump")
	w._process(1.0 / 30.0)
	Input.action_release("jump")
	if pl.vz < 150.0 or pl.jumps != 2:
		_fail("moves: double jump did not trigger (vz=%d)" % pl.vz)
	# weapons: crafted weapons can be selected, and the bow shoots arrows
	Game.progress.gear = {"bow": true, "salgada": true}
	Game.progress.weapon = "gada"
	pl.z = 0.0
	pl.cycle_weapon(1)
	if Game.owned_weapons().size() != 3 or str(Game.progress.weapon) == "gada":
		_fail("weapons: switching did not change the weapon (%s)" % Game.progress.weapon)
	Game.progress.weapon = "bow"
	var before: int = w.fx.shots.size()
	pl.atk_cd = 0.0
	pl._attack()
	if w.fx.shots.size() != before + 1 or str(w.fx.shots[-1].kind) != "arrow":
		_fail("weapons: the bow did not shoot an arrow")
	Game.progress.gear = {}
	Game.progress.weapon = "gada"
	w.queue_free()
	await get_tree().process_frame


func _test_editor() -> void:
	var main_script: Script = load("res://scripts/main.gd")
	var m: Node = main_script.new()
	m.set_meta("test", true)
	add_child(m)
	await get_tree().process_frame
	m.open_editor(Game.levels[0].file)
	await get_tree().process_frame
	var ed: Node = m.editor
	var w: World = m.world
	var n_before: int = w.level.entities.size()
	ed.place_type = "tree"
	ed.place_variant = "banyan"
	ed.tool = "place"
	ed._press(Vector2(500, 500))
	if w.level.entities.size() != n_before + 1:
		_fail("editor: placing a tree did not add it")
	ed.tool = "paint"
	ed.paint_kind = "water"
	var t_before: int = w.level.terrain.size()
	ed._press(Vector2(700, 700))
	ed._release(Vector2(700, 700))
	if w.level.terrain.size() != t_before + 1:
		_fail("editor: painting did not add a stroke")
	ed.undo()
	ed.undo()
	if m.world.level.entities.size() != n_before:
		_fail("editor: undo did not remove the tree")
	var probs: Array = LevelCheck.check(m.world.level)
	if probs.size() > 0:
		_fail("editor: level has problems after undo: " + str(probs))
	# save to a scratch file and read it back
	var err: String = Game.save_level("_test/scratch.json", m.world.level)
	if err != "":
		_fail("editor: save failed: " + err)
	var back: Variant = Game.load_level("_test/scratch.json")
	if not (back is Dictionary) or back.entities.size() != n_before:
		_fail("editor: saved level did not read back")
	var dir := Game.external_dir("levels")
	DirAccess.remove_absolute(dir.path_join("_test/scratch.json"))
	DirAccess.remove_absolute(dir.path_join("_test"))
	var idx: Variant = Game.read_json("res://levels/index.json", [])
	if idx is Array and idx.has("_test/scratch.json"):
		idx.erase("_test/scratch.json")
		var f := FileAccess.open(ProjectSettings.globalize_path("res://levels/index.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify(idx, "  "))
	Game.scan_levels()
	m.queue_free()
	await get_tree().process_frame
