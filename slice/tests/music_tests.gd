extends RefCounted
## The music: which piece sounds when, that every one is there, in step and passes softly.
##   tools/check.sh music:mango_groves music:c5_65_court
## With "record" it runs in real time and writes what is heard to /tmp/music_<level>.wav:
##   godot --headless -- --slice-tests part=music record level=mango_groves

var t: Node
var lv: SliceLevel
var s: SliceScore
var heard: AudioEffectRecord
var from := 0


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	s = lv.audio.score
	if "record" in OS.get_cmdline_user_args():
		heard = AudioEffectRecord.new()
		AudioServer.add_bus_effect(AudioServer.get_bus_index("Music"), heard)
		heard.set_recording_active(true)
		from = Time.get_ticks_msec()
	_files()
	await _is(s._rule("title"), "the title", 7.0)
	await t.main._begin()
	s = t.main.level.audio.score
	lv = s.lv
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()
	lv.trail.clear()
	lv.hero.max_hp = 9999.0
	lv.hero.hp = 9999.0
	if lv.plan.d.id == "c5_65_court":
		await _foot()
	else:
		await _road()
	if heard:
		heard.set_recording_active(false)
		heard.get_recording().save_to_wav("/tmp/music_%s.wav" % lv.plan.d.id)


func _files() -> void:
	var book: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://slice/music.json"))
	var names := ["om", "rest", "near", "tabla", "foot", "foot_end", "battle", "wild", "wild_near", "war"]
	for part in ["realms", "levels"]:
		for place in book[part]:
			if part == "levels":
				t._check(ResourceLoader.exists("res://slice/levels/%s.json" % place) or FileAccess.file_exists("res://slice/levels/%s.json" % place), "music for a level that exists: " + place)
			for n in book[part][place].values():
				if n != "" and not n in names:
					names.append(n)
	for n: String in names:
		if n in book.off:
			continue
		var y := s._stream(n)
		var ok := y != null and y.get_length() > 5.0
		if y is AudioStreamSynchronized:
			for i in y.stream_count:
				ok = ok and is_equal_approx(y.get_sync_stream(i).get_length(), y.get_sync_stream(0).get_length()) and y.get_sync_stream(i).loop
		else:
			ok = ok and y.loop == (n in SliceScore.LOOPS)
		t._check(ok, "piece %s, %.0f s" % [n, y.get_length() if y else 0.0])


## Waits until this piece is wanted and the only one heard, at full strength.
func _is(n: String, when: String, secs := 9.0) -> void:
	n = s._real(n)
	var left := secs
	while left > 0.0:
		await t.get_tree().process_frame
		left -= t.get_process_delta_time()
		if s.piece == n and ((n == "" and s.on.is_empty()) or (s.on.size() == 1 and s.on[0].name == n and s.on[0].k > 0.98)):
			break
	var now := s.on.map(func(e: Dictionary) -> String: return "%s %.1f" % [e.name, e.k])
	t._check(left > 0.0, "%s: %s (wanted %s, heard %s)%s" % [when, n if n != "" else "silence", s.piece, now, " [dead %s, scene %s %s, mode %s]" % [lv.hero.dead, lv.in_scene(), lv.hud._in_scene, lv.mode] if left <= 0.0 else " at %.1f s" % ((Time.get_ticks_msec() - from) / 1000.0) if heard else ""])


func _wait(secs: float) -> void:
	while secs > 0.0:
		await t.get_tree().process_frame
		secs -= t.get_process_delta_time()


func _road() -> void:
	var left := 240.0 # the level may open with a scene: he listens to its end
	while left > 0.0 and (lv.in_scene() or lv.hud._in_scene or not lv.story.talk.is_empty() or left > 237.0):
		await t.get_tree().process_frame
		left -= t.get_process_delta_time()
		if Engine.get_process_frames() % 30 == 0:
			Input.action_press("interact")
		elif Engine.get_process_frames() % 30 == 4:
			Input.action_release("interact")
	t._check(left > 0.0, "the opening scene ends")
	var calm := s._rule("calm")
	await _is(calm, "nobody near", 14.0)
	var p := lv.hero.position
	var g := lv._spawn("grunt", p + Vector3(14, 0, 14), "x", false)
	g.state = "guard"
	g.set_physics_process(false)
	g.set_process(false)
	await _is(s._rule("near"), "a guard who has not seen him")
	g.state = "chase"
	await _is(s._rule("fight"), "seen", 3.0)
	t._check(s.on[-1].layers.is_empty() or s.on[-1].layers[1] < 0.05, "no second layer without a boss")
	var boss := lv.boss
	lv.boss = g
	lv.boss_started = true
	await _wait(3.0)
	t._check(s.piece in SliceScore.DRUMS and s.on[-1].layers.size() == 2 and s.on[-1].layers[1] > 0.95, "a boss brings in the second layer")
	lv.boss = boss
	lv.boss_started = false
	g.dead = true
	await _wait(3.0)
	t._check(s.piece == s._real(s._rule("fight")), "the drums ring on a little after the last foe")
	lv.demons.erase(g)
	g.queue_free()
	await _is(calm, "calm again, after a breath", 22.0)
	s.om(lv.hero.position)
	await _is("om", "a lamp", 4.0)
	await _is("rest", "beside the lamp, after the Om", 26.0)
	lv.hero.position = p + Vector3(20, 0, 0)
	await _wait(0.2)
	t._check(s.piece == s._real(calm), "he walks on")
	lv.hero.position = p
	lv.story.talk = {"who": "rama", "lines": []}
	t._check(s.wish() == s._real("rama"), "Rama speaks")
	lv.story.talk = {"who": "ravana", "lines": []}
	t._check(s.wish() == s._real("ravana"), "Ravana speaks")
	lv.story.talk = {}
	lv.hero.dead = true
	await _is("", "he falls", 9.0)
	lv.hero.dead = false
	if not lv.missions.is_empty():
		for m in lv.missions:
			if m is SliceChase:
				var after: String = m.d.after
				m.d.after = ""
				m.entered = true
				await _is("tabla", "a chase", 9.0)
				m.d.after = after
				m.entered = false
	await _wait(0.2)
	s._wait = 0.0
	await _wait(4.0)
	if not s.on.is_empty() and not s.on[-1].name in SliceScore.LOOPS: # drums go on
		var pl: AudioStreamPlayer = s.on[-1].player
		pl.seek(pl.stream.get_length() - 0.3)
		var end := Time.get_ticks_msec() + 3000
		while Time.get_ticks_msec() < end and not s.on.is_empty():
			await t.get_tree().process_frame
		t._check(s.on.is_empty() and s._wait > 30.0, "a calm piece ends and leaves room (%s, %s, wait %.0f)" % [s.piece, s.on.map(func(e: Dictionary) -> String: return e.name), s._wait])
	t.main.leave()
	await _is(s._rule("title"), "back at the title", 9.0)


func _foot() -> void:
	var f: SliceTask
	for m in lv.missions:
		if m is SliceFoot:
			f = m
	t._check(f != null, "the task of the foot")
	if f == null:
		return
	f.begin()
	await _is("foot", "the foot is planted", 4.0)
	var full := []
	for r in f.d.rounds.size():
		f._round = r
		await _wait(2.0 if not heard else 5.0)
		full.append(s.on[-1].layers.reduce(func(a: float, b: float) -> float: return a + b))
	t._check(full[0] < full[-1] and full[-1] > 3.9, "each round is fuller than the last: %s" % [full])
	f._stop(false)
	f._finish()
	await _is("foot_end", "nobody could lift it", 3.0)
