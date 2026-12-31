extends "res://slice/tests/fight_tests.gd"
## Checks the ways to play (slice/styles) through the real buttons: earning, learning, every move, and a camp won with each.
##   tools/check.sh styles          only=veera or only=camp_veera runs one part

var st: SliceStyles


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	h = lv.hero
	st = lv.styles
	lv.using_pad = true
	SliceKeys.pad = true
	var args := " ".join(OS.get_cmdline_user_args())
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()
	for w in ["learning", "page", "veera", "dhanvin", "bhakta"]:
		if not "only=" in args or "only=" + w in args:
			await call("_" + w)
	for w in ["veera", "dhanvin", "bhakta"]:
		if not "only=" in args or "only=camp_" + w in args:
			await _camp(w)
		if "only=first_" + w in args: # to compare: with the first move alone, and with none
			await _camp(w, 1)
			await _camp(w, 0)


func _know(ids: Array) -> void:
	st.d.known = ids


func _hold(a: String, on: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = a
	ev.pressed = on
	Input.parse_input_event(ev)


func _tap(a: String, sec := 0.05) -> void:
	_hold(a, true)
	await _wait(sec)
	_hold(a, false)
	await _wait(0.02)


func _free_all() -> void:
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()


func _learning() -> void:
	st.d = SliceStyles.SHAPE.duplicate(true)
	lv.devotion.d.points = 0
	t._check(st.bar("v_whirl") != "" and not st.learn("v_whirl"), "without a lesson nothing can be learned (%s)" % st.bar("v_whirl"))
	st._count("a", 6)
	st._count("a", 6)
	t._check(st.d.points == 6 and st.unused("lesson") == 1, "a feat counts once, and the first lesson comes at 6")
	t._check(st.unused("flower") == 0 and st.bar("b_lights") != "", "a lesson does not open Bhakta")
	t._check(st.bar("v_shock") != "" and st.learn("v_whirl") and st.unused("lesson") == 0, "Whirlwind first, the next after it")
	st._count("b", 200)
	t._check(st.learn("v_shock") and st.learn("v_answer") and st.bar("v_escape") != "", "the last move waits for four others")
	st.learn("v_rush")
	t._check(st.learn("v_escape"), "then it can be learned")
	t._check(st.bar("d_release") == "", "ways may be mixed")
	SliceStyles.book.mix = false
	t._check(st.bar("d_release") != "", "one word in the file forbids it")
	SliceStyles.book.mix = true
	lv.devotion.d.points = 12
	st.tick(0.0)
	t._check(st.unused("flower") == 1 and st.learn("b_lights"), "good deeds open Bhakta")
	var had := st.unused("lesson")
	st.learn("d_release")
	t._check(lv.bag.made("bow") and "bow" in SliceMoves.ORDER, "Perfect Release brings the bow")
	var spent: int = st.d.known.size()
	t._check(st.forget() and st.d.known.is_empty() and st.unused("lesson") > had and spent > 5, "all can be forgotten, and the lessons come back")
	var old := SliceSave.fit({}, SliceStyles.SHAPE)
	t._check(old.known.is_empty() and not old.fed, "a save from before opens with nothing learned")
	for m in SliceStyles.read().moves:
		t._check(SliceStyles.way(m.way).size() > 0 and m.get("after", []).all(func(a): return not SliceStyles.move(a).is_empty()) and FileAccess.file_exists("res://slice/ui/icons/%s.svg.import" % m.icon), "%s hangs together" % m.id)


## The page, with a controller, the keys and the mouse.
func _page() -> void:
	var menu: SliceMenu = t.get_parent().menu
	st.d = SliceStyles.SHAPE.duplicate(true)
	st.d.points = 40
	menu.ways(menu.pause)
	await _wait(0.5)
	var on := func() -> String: return str(t.get_viewport().gui_get_focus_owner().get("id"))
	t._check(on.call() == "v_whirl", "the page opens on a move he can learn (%s)" % on.call())
	for q in [[JOY_BUTTON_A, "v_whirl"], [JOY_BUTTON_DPAD_DOWN, ""], [JOY_BUTTON_A, ""]]:
		for down in [true, false]:
			var ev := InputEventJoypadButton.new()
			ev.button_index = q[0]
			ev.pressed = down
			Input.parse_input_event(ev)
			await _wait(0.1)
	t._check(st.d.known.size() == 2 and "v_whirl" in st.d.known, "a controller learns two moves (%s)" % str(st.d.known))
	var seen := {}
	for way_ in [JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP]:
		for i in 9:
			for down in [true, false]:
				var ev := InputEventJoypadButton.new()
				ev.button_index = way_
				ev.pressed = down
				Input.parse_input_event(ev)
				await _wait(0.04)
			seen[on.call()] = true
	t._check(seen.size() >= 8, "and gets about on the page (%d places)" % seen.size())
	var spot: Control = null
	for c in t.get_viewport().gui_get_focus_owner().get_parent().get_children():
		if c.get("id") == "d_release":
			spot = c
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.position = t.get_viewport().get_screen_transform() * spot.get_global_transform_with_canvas() * Vector2(50, 40)
		ev.global_position = ev.position
		Input.parse_input_event(ev)
		await _wait(0.1)
	t._check("d_release" in st.d.known, "the mouse learns one as well")
	menu.close()
	t.get_parent().hud.set_play_visible(true)
	h.input_enabled = true
	await _wait(0.3)


func _veera() -> void:
	# whirlwind
	for known in [false, true]:
		_know(["v_whirl"] if known else [])
		await _stand()
		var d := _foe(Vector3(0, 0, 4.8), 2000.0)
		var hits := d.hits_taken
		await _tap("s_attack")
		await _wait(0.12)
		_hold("s_heavy", true)
		var from := h.position
		_hold("s_down", true)
		await _wait(3.2)
		_hold("s_heavy", false)
		_hold("s_down", false)
		if known:
			t._check(h.position.distance_to(from) > 3.0, "Whirlwind: he spins on and walks (%.1f m, %d hits)" % [h.position.distance_to(from), d.hits_taken - hits])
		await _wait(1.0)
	await _stand()
	var near := _foe(Vector3(0, 0, 4.8), 2000.0)
	await _tap("s_attack")
	await _wait(0.12)
	_hold("s_heavy", true)
	var most := 0
	for i in 200:
		await t.get_tree().process_frame
		most = maxi(most, st.veera.turns)
	_hold("s_heavy", false)
	t._check(most == SliceVeera.TURNS and near.hits_taken >= 4, "Whirlwind: five turns, then it ends (%d turns, %d hits)" % [most, near.hits_taken])
	await _wait(1.0)
	# shockwave
	var hurt := []
	for known in [false, true]:
		_know(["v_shock"] if known else [])
		await _stand()
		var d := _foe(Vector3(0, 0, 11.0), 500.0)
		d.state = "pinned" # he stays where he is
		d.st_t = -9.0
		h.facing = 0.0
		await _tap("s_heavy", 1.6)
		await _wait(1.6)
		hurt.append(500.0 - d.hp)
	t._check(hurt[0] == 0.0 and hurt[1] > 15.0, "Shockwave reaches 8 m, only when learned (%s)" % str(hurt))
	# answering blow
	_know(["v_answer"])
	SliceDifficulty.level = 1
	await _stand()
	h.parry = SliceParry.new(h)
	var foe := _foe(Vector3(0, 0, 4.7))
	var other := _more(Vector3(2.4, 0, 3.0))
	foe.cd = 0.0
	var asked := false
	for i in 300:
		await t.get_tree().process_frame
		if not asked and foe.state == "windup" and foe._windup() - foe.st_t <= 0.1:
			asked = true
			_hold("s_parry", true)
		elif asked:
			_hold("s_parry", false)
		if st.veera.ready > 0.0:
			break
	t._check(st.veera.ready > 0.0 and other.hp < 500.0, "Answering Blow: a clean parry throws back the others too")
	await _wait(0.2)
	await _tap("s_heavy")
	var full := 0.0
	for i in 60:
		await t.get_tree().process_frame
		full = maxf(full, h.charge)
	t._check(full >= 1.0, "and the next heavy blow is charged at once")
	# charge
	_know(["v_rush"])
	await _stand()
	h.dodge_cd = 0.0
	_foe(Vector3(0, 0, 9.5))
	_more(Vector3(0.4, 0, 11.0))
	_more(Vector3(-0.3, 0, 12.5))
	h.facing = 0.0
	await _tap("s_dodge")
	await _tap("s_heavy")
	await _wait(1.6)
	var struck := lv.demons.filter(func(e): return e.hp < 500.0).size()
	t._check(struck == 3, "Elephant's Charge goes through all three (%d)" % struck)
	# finisher
	_know(["v_fire", "v_escape"])
	await _stand()
	var a := _foe(Vector3(0, 0, 4.6), 60.0)
	var b := _more(Vector3(2.0, 0, 5.0), 100.0)
	b.hp = 50.0
	var c := _more(Vector3(-2.0, 0, 5.0), 100.0)
	a.hp = 10.0
	a.laid_open()
	await _tap("s_interact")
	for i in 240:
		await t.get_tree().process_frame
		if st.veera.fire > 0.0:
			break
	t._check(st.veera.haste() > 1.3 and b.state == "stunned" and c.state != "stunned", "a finisher speeds him up and dazes the wounded one, not the fresh one")


func _dhanvin() -> void:
	for w in ["sling", "bow"]:
		var harm := {}
		for q in [["early", 0.45], ["perfect", 0.0], ["late", 0.8]]:
			_know(["d_release"])
			lv.bag.arm()
			await _stand(Vector3(0, 0, 3), w)
			h.arrows = 12
			var d := _foe(Vector3(0, 0, 12.0), 5000.0)
			d.set_process(false)
			h.facing = 0.0
			_hold("s_heavy", true)
			if q[0] == "early":
				await _wait(q[1])
			else:
				for i in 200:
					await t.get_tree().process_frame
					if h.charge >= 1.0:
						break
				await _wait(q[1] + 0.1)
				t._check(h.holding, "%s: he holds his aim (%s)" % [w, q[0]])
			_hold("s_heavy", false)
			await _wait(1.6)
			harm[q[0]] = 5000.0 - d.hp
		t._check(harm.perfect > harm.early * 1.5 and harm.perfect > harm.late * 1.2 and harm.late > 0.0, "%s: Perfect Release hits hardest (%s)" % [w, str(harm)])
	_know(["d_three"])
	await _stand(Vector3(0, 0, 3), "sling")
	h.dodge_cd = 0.0
	_foe(Vector3(0, 0, 14.0))
	_more(Vector3(3.0, 0, 14.0))
	_more(Vector3(-3.0, 0, 14.0))
	h.facing = 0.0
	_hold("s_dodge", true)
	await _wait(0.05)
	_hold("s_dodge", false)
	await _wait(0.5)
	await _tap("s_attack")
	await _wait(1.4)
	t._check(lv.demons.filter(func(e): return e.hp < 500.0).size() == 3, "Three at Once: three shots, three enemies")
	_know(["d_room"])
	await _stand(Vector3(0, 0, 3), "sling")
	var d := _foe(Vector3(0, 0, 4.4))
	await _tap("s_attack")
	await _wait(1.0)
	t._check(d.hp < 500.0 and d.position.distance_to(h.position) > 2.6, "Make Room: kicked away (%.1f m)" % d.position.distance_to(h.position))
	_know(["d_vine"])
	await _stand(Vector3(0, 0, 3), "spear")
	h.facing = 0.0
	d = _foe(Vector3(0, 0, 13.0))
	await _tap("s_heavy")
	await _wait(2.0)
	t._check(d.hp < 500.0 and d.position.distance_to(h.position) < 4.0 and h.spears == SliceMoves.SPEARS, "Vine Spear: he lies at his feet, the spear is back (%.1f m, %d)" % [d.position.distance_to(h.position), h.spears])
	_know(["d_prey"])
	lv.bag.d.traps.clear()
	st.dhanvin._tie = 24.5
	await _wait(1.0)
	t._check(lv.bag.has("vine_snare") == 1, "Easy Prey: a snare is ready")
	d.state = "stunned"
	t._check(st.share_of(d, {"shape": "shot"}) == 2.0 and st.share_of(d, {"shape": "arc"}) == 1.0, "and shots at a dazed one count twice")
	for w in ["sling", "bow"]:
		_know(["d_rain", "d_release"])
		st.dhanvin.rain = 0.0
		await _stand(Vector3(0, 0, 3), w)
		h.arrows = 12
		h.facing = 0.0
		_foe(Vector3(0, 0, 13.0))
		_more(Vector3(1.6, 0, 13.5))
		_more(Vector3(-1.4, 0, 14.2))
		_hold("s_heavy", true)
		for i in 200:
			await t.get_tree().process_frame
			if h.charge >= 1.0:
				break
		await _wait(0.1)
		await _tap("s_attack")
		_hold("s_heavy", false)
		await _wait(3.0)
		var wet := lv.demons.filter(func(e): return e.hp < 500.0).size()
		t._check(wet >= 2 and st.dhanvin.rain > 0.0, "%s: the rain falls on them (%d of 3)" % [w, wet])


func _bhakta() -> void:
	_know(["b_lights"])
	await _stand()
	h.facing = 0.0
	h.bhakti = 60.0
	var d := _foe(Vector3(3.0, 0, 12.0))
	_hold("s_power", true)
	await _wait(1.5)
	_hold("s_power", false)
	await _wait(0.8)
	t._check(d.hp < 460.0 and h.bhakti < 50.0 and h.bhakti > 20.0, "Lights of Devotion find him (%d harm, lotus %d)" % [500 - d.hp, h.bhakti])
	var was := h.bhakti
	await _wait(2.0)
	t._check(h.bhakti > was + 4.0, "the lotus fills by itself")
	h.bhakti = 60.0
	d = _foe(Vector3(0, 0, 6.0))
	h.power_cd = 0.0
	await _tap("s_power")
	await _wait(0.4)
	t._check(d.hp < 470.0 and h.bhakti < 35.0, "a short press is still the Wave")
	_know(["b_gather"])
	await _stand()
	h.bhakti = 60.0
	h.power_cd = 0.0
	d = _foe(Vector3(0, 0, 12.5))
	await _tap("s_power")
	await _wait(0.8)
	t._check(d.hp < 470.0, "Gathering Wave: from 9.5 m he is drawn in and struck (%d)" % d.hp)
	_know(["b_answer", "b_circle", "b_tree"])
	if not lv.devotion.has("shield"):
		lv.devotion.d.powers.append("shield")
	await _stand()
	d = _foe(Vector3(0, 0, 13.0))
	h.bhakti = 90.0
	h.hp = 50.0
	await _tap("s_shield")
	lv.spawn_bolt(d.position + Vector3(0, 1.2, 0), h.position + Vector3(0, 1, 0), 8.0)
	await _wait(2.0)
	t._check(d.hp < 500.0, "The Shield Answers the one who shot (%d)" % d.hp)
	t._check(st.bhakta.in_circle() and h.hp > 55.0, "Circle of Light heals him (%d)" % h.hp)
	was = d.hp
	h.facing = 0.0
	await _tap("s_heavy", 1.6)
	await _wait(1.6)
	t._check(d.hp < was - 30.0, "Tree of Light rolls to him (%d harm)" % (was - d.hp))
	await _wait(9.0)
	t._check(st.bhakta.circle.is_empty(), "the circle goes out")
	_know(["b_great"])
	await _stand()
	d = _foe(Vector3(0, 0, 13.0), 100.0)
	var strong := _more(Vector3(3, 0, 8.0), 500.0)
	h.bhakti = h.max_bhakti
	h.power_cd = 0.0
	await _tap("s_power")
	await _wait(0.3)
	t._check(h.bhakti < 10.0 and strong.hp < 460.0 and not strong.dead, "The Great Wave takes the whole lotus and hits the strong one (%d)" % strong.hp)
	t._check(lv.devotion.spared.any(func(s): return s.e == d), "the badly hurt one kneels, as mercy has it")
	lv.devotion.clear()


## A camp of five as the levels have them, fought with the moves of one way and nothing but buttons.
func _camp(way: String, many := 3) -> void:
	SliceDifficulty.level = 1
	st.d.known = {"veera": ["v_whirl", "v_shock", "v_answer"], "dhanvin": ["d_release", "d_three", "d_room"], "bhakta": ["b_lights", "b_gather", "b_answer"]}[way].slice(0, many)
	st.clear()
	await _stand(Vector3(0, 0, 3), {"veera": "gada", "dhanvin": "bow", "bhakta": "gada"}[way])
	h.max_hp = 100.0
	h.hp = 100.0
	h.bhakti = 60.0
	h.arrows = 12
	_free_all()
	for q in [["grunt", 0, 13], ["grunt", 3, 14], ["grunt", -3, 14], ["scout", 5, 12], ["bruiser", 0, 17]]:
		var d := lv._spawn(q[0], Vector3(q[1], lv.height_at(q[1], q[2]), q[2]), "test", false)
		d.visible = true
		d._set_state("chase")
	var secs := 0.0
	var step := 0
	while secs < 100.0 and not h.dead and lv.demons.any(func(e): return is_instance_valid(e) and not e.dead):
		await t.get_tree().process_frame
		secs += 1.0 / 60.0
		step += 1
		_play(way, step)
	for a in ["s_attack", "s_heavy", "s_dodge", "s_power", "s_shield", "s_parry", "s_up", "s_down", "s_left", "s_right", "s_interact"]:
		_hold(a, false)
	var left := lv.demons.filter(func(e): return is_instance_valid(e) and not e.dead).size()
	t._check(left == 0 and not h.dead, "%s wins a camp of five with %d moves: %.0f s, health %d, %d left" % [way, many, secs, h.hp, left])
	for e in lv.demons:
		if is_instance_valid(e) and not e.dead:
			print("   left: %s %s %d of %d, %.1f m" % [e.kind, e.state, e.hp, e.max_hp, e.position.distance_to(h.position)])
	await _wait(0.5)
	if h.dead:
		h.revive(Vector3(0, lv.height_at(0, 3), 3))
	h.input_enabled = true
	await _wait(1.0)


var _busy := {} ## button -> frames it is still held


func _for(a: String, frames: int) -> void:
	if not _busy.has(a):
		_hold(a, true)
		_busy[a] = frames


func _walk(to: Vector3) -> void:
	var r: float = to.normalized().dot(lv.views.right())
	var u: float = to.normalized().dot(lv.views.ahead())
	_hold("s_right", r > 0.38)
	_hold("s_left", r < -0.38)
	_hold("s_up", u > 0.38)
	_hold("s_down", u < -0.38)


## A plain player: sees the flash late, keeps to one way of fighting, decides four times a second.
func _play(way: String, step: int) -> void:
	for a in _busy.keys():
		_busy[a] -= 1
		if _busy[a] <= 0:
			_hold(a, false)
			_busy.erase(a)
	if way == "dhanvin" and h.charge >= 1.0 and _busy.get("s_heavy", 0) > 8: # he sees it shine and lets go
		_busy.s_heavy = 8
	var foe: SliceDemon = null
	var threat: SliceDemon = null
	for e in lv.demons:
		if not is_instance_valid(e) or e.dead:
			continue
		if foe == null or e.position.distance_to(h.position) < foe.position.distance_to(h.position):
			foe = e
		if e.state == "windup" and e.position.distance_to(h.position) < 4.0 and e._windup() - e.st_t < 0.2:
			threat = e
	if foe == null:
		return
	var to := (foe.position - h.position) * Vector3(1, 0, 1)
	if threat and step % 2 == 0:
		_for("s_parry" if way == "veera" else "s_dodge", 4)
	if h._stunned():
		_for("s_interact", 3)
	if step % 15 != 0:
		return
	var away := (-to.normalized() + (Vector3(0, 0, 8) - h.position) * Vector3(1, 0, 1) * 0.12).normalized() # back, but not out of the fight
	match way:
		"veera":
			_walk(to if to.length() > 2.0 else Vector3.ZERO)
			if to.length() < 3.4:
				if h.attacking() and h.move_id in ["g1", "g2"]:
					_for("s_heavy", 70)
				else:
					_for("s_attack", 4)
		"dhanvin":
			_walk(away if to.length() < 5.5 else to if to.length() > 15.0 else Vector3.ZERO)
			if to.length() < 5.0 and h.dodge_cd <= 0.0 and to.length() > 2.4:
				_for("s_dodge", 3)
			elif to.length() < 7.0:
				_for("s_attack", 4)
			elif to.length() < 20.0:
				_walk(Vector3.ZERO)
				_for("s_heavy", 100)
		"bhakta":
			var many := lv.demons.filter(func(e): return is_instance_valid(e) and not e.dead and e.position.distance_to(h.position) < 6.0).size()
			_walk(away if to.length() < 4.0 else to if to.length() > 14.0 else Vector3.ZERO)
			if h.bhakti >= 45.0 and many >= 2:
				_for("s_power", 4)
			elif h.bhakti >= 12.0:
				_for("s_power", 30)
			elif to.length() < 3.0:
				_for("s_attack", 4)
