extends "res://slice/tests/march_tests.gd"
## The River of Sails played from the first word to the last, with real keys: part=own file=river_tests level=rw_river_sails
## only=play (all of it) or one stretch: begin chain isle weir fog lower narrows; rail; alone: what must not work [film every=30]

var b: SliceRiverBoat


func _parts() -> Array:
	return ["play", "begin", "chain", "isle", "weir", "fog", "lower", "narrows", "alone", "rail", "keep", "brawl"]


func run(from: Node, level: SliceLevel) -> void:
	b = SliceRiverBoat.of(level)
	if "only=shots" in OS.get_cmdline_user_args():
		t = from
		lv = level
		h = lv.hero
		w = SliceWind.of(lv)
		t.main.hud.visible = "hud" in OS.get_cmdline_user_args()
		await _shots()
		t._check(true, "pictures")
		return
	await super(from, level)


## For pictures the game steps at 20 frames a second (--fixed-fps 20): a frame costs half a second without a graphics card.
func wait(secs: float) -> void:
	if "only=shots" in OS.get_cmdline_user_args():
		await t._frames(maxi(1, int(secs * 20.0)))
	else:
		await super(secs)


## Puts him on deck, z towards the bow, x to the left.
func deck(z: float, x := 0.0) -> void:
	var p := b.to_global(Vector3(x, SliceRiverHull.DECK, z))
	h.position = p
	h.mover.place(p)
	h._shown = p


## Walks on deck to z with the keys.
func walk_to(z: float, x := 0.55, secs := 5.0) -> void:
	for i in int(secs * 60.0):
		var q := b.to_local(h.position)
		var off := Vector2(x - q.x, z - q.z)
		if off.length() < 0.35:
			break
		var way: Vector3 = b.global_transform.basis * Vector3(off.x, 0, off.y).normalized()
		_stick(way)
		await wait(1.0 / 60.0)
	_stick(Vector3.ZERO)
	await wait(0.05)


func _stick(way: Vector3) -> void:
	var sx := way.dot(lv.views.right())
	var sy := way.dot(lv.views.ahead())
	for q in [["s_right", sx], ["s_left", -sx], ["s_up", sy], ["s_down", -sy]]:
		if q[1] > 0.38:
			Input.action_press(q[0])
		else:
			Input.action_release(q[0])


## Holds the wind: aim is asked anew every frame. Ends when done() is true.
func hold(aim: Callable, done_: Callable, secs: float) -> bool:
	point(aim.call())
	press("s_gift")
	await wait(0.05)
	press("s_gift", false)
	await wait(0.1)
	press("s_attack")
	var ok := false
	for i in int(secs * 30.0):
		point(aim.call())
		await wait(1.0 / 30.0)
		if done_.call():
			ok = true
			break
	if "trace" in OS.get_cmdline_user_args():
		print("  TRACE hold: ok %s steady %.2f _hold %.2f wait %s now %s click %s mode %s attacking %s grounded %s s %.1f l %.1f v %.1f u %.1f in boat %s danger %s" % [ok, w.steady, w._hold, lv.gifts.wait, lv.gifts.now(), lv.gifts._click, lv.mode, h.attacking(), h.mover.grounded(), b.s, b.l, b.v, b.u, b.to_local(h.position), b.danger()])
	press("s_attack", false)
	await wait(0.12)
	return ok


## A point far off along the river, turned by so many degrees (right is +).
func along(turn := 0.0) -> Vector3:
	return h.position + b._way.ahead(b.s).rotated(Vector3.UP, -deg_to_rad(turn)) * 12.0


## Sails to s, steering to the lane l(s).
func sail_to(to: float, secs: float, lane := Callable()) -> bool:
	return await hold(func():
		var want: float = lane.call(b.s + 9.0) if lane.is_valid() else 0.0
		return along(clampf((want - b.l) * 14.0 - b.u * 8.0, -48.0, 48.0)), func(): return b.s >= to, secs)


func mill(id: String) -> Callable:
	return func(): return extra(id).global_position


func _start(s: float) -> void:
	lv.story.said.append("grandmother")
	lv.gifts.grant("vayu", false)
	lv.gifts.grow("vayu", 2)
	for m in lv.missions: # what lies behind him is done
		if m.id in ["t_boat", "get_in", "wind_given"] or m.id == "first_chain" and s > 170.0 or m.id in ["fight_c", "two_mills"] and s > 320.0 or m.id == "fog_" and s > 410.0 or m.id in ["fight_e", "one_line"] and s > 470.0:
			m.done = true
	for x in lv.extras:
		if x.id in ["vayu", "aboard", "open_water"]:
			x.on = true
	for g in b.gates:
		if float(g.d.s) < s:
			g.on = true
	b.free = true
	b.s = s
	b.l = 0.0
	b.v = 0.0
	b._stand()
	b._stand()
	b.rotation.y = b._way.yaw(s)
	b._stand()
	deck(-1.4, 0.5)
	await wait(0.4)


func _play() -> void:
	for part in ["begin", "chain", "isle", "weir", "fog", "lower", "narrows"]:
		await call("_" + part, false)
		if part == "begin" and not b.free:
			return


func _begin(fresh := true) -> void:
	t._check(not b.free, "the boat lies at the landing")
	var fighter = load("res://slice/tests/play_tests.gd").new() # the robbers at the quay, by his own blows
	fighter.t = t
	fighter.lv = lv
	fighter.h = h
	for i in 6000:
		if done("quay_men") or not lv.missions.any(func(m): return m.id == "quay_men"):
			break
		if fighter._foes(30.0).is_empty() and not h.dead:
			await fighter._walk(Vector3(-28, 0, -6))
			continue
		await fighter._turn()
		await t._frames(1)
	fighter._stop()
	t._check(done("quay_men"), "won: quay_men")
	await hear("grandmother", b._way.at(b.s, 12.0))
	await stand(b._way.at(b.s, 11.0))
	await wait(0.4)
	press("s_jump")
	for i in 60:
		_stick(-b._way.right(b.s))
		await wait(1.0 / 60.0)
	press("s_jump", false)
	_stick(Vector3.ZERO)
	await wait(0.6)
	t._check(b.aboard and b.free, "he leaps aboard and they cast off (%s)" % b.to_local(h.position))
	t._check(await until(func(): return extra("open_water").on, 40.0), "the current takes them out (s %.0f)" % b.s)
	if not b.free:
		return
	await walk_to(-1.4, 0.5)
	await wait(1.0)
	press("s_interact")
	await wait(1.7)
	press("s_interact", false)
	t._check(await until(func(): return done("wind_given"), 12.0), "the steady wind is his")
	t._check(b.aboard, "he is still aboard")


func _chain(fresh := true) -> void:
	if fresh:
		await _start(90.0)
	t._check(await sail_to(149.0, 40.0), "he sails to the first chain (s %.0f, v %.1f)" % [b.s, b.v])
	await until(func(): return b.v < 0.3, 10.0)
	t._check(not b.gates[0].open() and b.s < 153.0, "the chain holds the boat (s %.1f)" % b.s)
	await hold(mill("wheel_a"), func(): return b.gates[0].open(), 6.0)
	t._check(b.gates[0].open(), "the wheel sinks the chain")
	t._check(await sail_to(172.0, 8.0), "and they are over it (s %.1f)" % b.s)


func _isle(fresh := true) -> void:
	if fresh:
		await _start(176.0)
	await sail_to(222.0, 20.0, func(_s): return -5.0)
	await until(func(): return b.berth >= 0, 14.0)
	t._check(b.berth >= 0, "a wind from the side brings them to the island (s %.1f l %.1f)" % [b.s, b.l])
	await stand(extra("oar").position + Vector3(1.3, 0, 0))
	await wait(0.4)
	press("s_interact")
	await wait(1.3)
	press("s_interact", false)
	t._check(extra("oar").on, "the oar stands")
	deck(-1.4, 0.5)
	await wait(6.0)


func _weir(fresh := true) -> void:
	if fresh:
		await _start(290.0)
	t._check(await sail_to(306.0, 40.0), "on to the old weir (s %.1f, l %.1f)" % [b.s, b.l])
	await beat("fight_c")
	await wait(1.4)
	await until(func(): return b.v < 0.3, 8.0)
	await hold(mill("wheel_c1"), func(): return b.gates[1].k[0] > 0.95, 5.0)
	await hold(mill("wheel_c2"), func(): return b.gates[1].open(), 5.0)
	t._check(b.gates[1].open(), "two wheels, two halves")
	t._check(await sail_to(327.0, 8.0), "over the second chain (s %.1f)" % b.s)


func _fog(fresh := true) -> void:
	if fresh:
		await _start(327.0)
	var lane := func(s: float) -> float:
		for q in b.d.rocks:
			if s > float(q[0]) - 9.0 and s < float(q[0]) + 9.0:
				return -signf(q[1]) * 4.0
		return 0.0
	for i in 12: # look, then sail, and again
		if b.s > 396.0:
			break
		await walk_to(5.4, 0.5)
		await hold(func(): return along(), func(): return false, 1.3)
		await walk_to(-1.4, 0.5)
		await sail_to(b.s + 12.0, 6.0, lane)
	t._check(b.s > 396.0, "through the fog in bursts (s %.1f)" % b.s)
	t._check(await sail_to(448.0, 30.0, lane), "down the rapids (s %.1f)" % b.s)


func _lower(fresh := true) -> void:
	if fresh:
		await _start(448.0)
	await beat("fight_e")
	await wait(1.4)
	await walk_to(-1.4, 0.0)
	await until(func(): return absf(b.v) < 0.25, 12.0)
	t._check(await hold(func(): return h.position + ((extra("wheel_e").global_position - h.position).normalized() * 0.75 + (b._mast_at() - h.position).normalized() * 0.25) * 12.0, func(): return b.gates[2].on, 14.0), "one wind does both (s %.1f, k %.2f)" % [b.s, b.gates[2].k[0]])


func _narrows(fresh := true) -> void:
	if fresh:
		await _start(480.0)
	t._check(await sail_to(498.0, 20.0), "on to the narrows (s %.1f)" % b.s)
	await until(func(): return absf(b.v) < 0.25, 10.0)
	await hold(mill("wheel_f"), func(): return false, 3.0)
	await wait(0.2)
	press("s_interact")
	await wait(0.9)
	press("s_interact", false)
	t._check(b.rowing, "he calls them to the oars")
	t._check(await hold(mill("wheel_f"), func(): return b.gates[3].on, 30.0), "they row and he holds the wheel (s %.1f, k %.2f)" % [b.s, b.gates[3].k[0]])
	t._check(await until(func(): return done("landing"), 60.0), "the boat lands (s %.1f)" % b.s)
	var fighter = load("res://slice/tests/play_tests.gd").new() # the camp at the landing, by his own blows
	fighter.t = t
	fighter.lv = lv
	fighter.h = h
	for i in 9000:
		if done("river_captain"):
			break
		if lv.stage == "roam" and done("landing_camp") and h.position.distance_to(Vector3(113, h.position.y, 445)) > 7.0 and not h.dead: # he fell: back to the captain
			await fighter._walk(Vector3(113, 0, 445))
			continue
		await fighter._turn()
		await t._frames(1)
	fighter._stop()
	t._check(done("landing_camp"), "won: landing_camp")
	t._check(done("river_captain"), "won: river_captain")
	await wait(1.0)
	for i in 60:
		if "landed" in lv.story.said:
			break
		await tap("s_interact")
		await wait(0.2)
	t._check(await until(func(): return done("t_end"), 10.0), "the last words")


## Turning the wind from the wheel to the sail in haste must not do at the lower weir and in the narrows.
func _alone() -> void:
	for q in [[2, "wheel_e", "fight_e", 447.0], [3, "wheel_f", "", 500.0]]:
		await _start(q[3])
		if q[2] != "":
			task(q[2]).done = true
			for e in lv.demons.duplicate():
				if is_instance_valid(e):
					e.die(Vector3.ZERO)
		var g := b.gates[q[0]]
		await wait(6.0)
		for i in 5:
			# from the bow for wheel_e: behind the mast the same wind fills the sail, and that is the answer there
			await walk_to(4.2 if q[1] == "wheel_e" else -1.4, 0.9)
			await hold(mill(q[1]), func(): return g.k[0] >= 1.0, 6.0)
			await walk_to(-1.4, 0.9)
			await hold(func(): return along(), func(): return g.on, 4.0)
			await wait(1.0)
		t._check(not g.on, "%s: haste alone does not do it (s %.1f)" % [q[1], b.s])
	# with speed out of the reach before the narrows
	await _start(474.0)
	await sail_to(488.0, 9.0)
	await hold(mill("wheel_f"), func(): return b.gates[3].on, 9.0)
	t._check(not b.gates[3].on, "and speed does not either (s %.1f)" % b.s)


## A plain fight on each weir, with his mace alone: do they come to him, stay on the stones, and can he win?
func _brawl() -> void:
	for q in [["fight_c", 309.4, 318.0, 8.5], ["fight_e", 457.6, 466.0, 9.0]]:
		await _start(q[1])
		await stand(b._way.at(q[2], q[3] + 2.0))
		h._shown = h.position
		await wait(0.5)
		var m := task(q[0])
		var foes := lv.demons.filter(func(e): return is_instance_valid(e) and not e.dead and e.position.distance_to(b._way.at(q[2], 0.0)) < 26.0)
		h.hp = h.max_hp
		var low := 1.0
		var wet := 0
		var secs := 0.0
		var falls0: int = lv.falls
		var gone := {}
		while secs < 75.0 and not m.done:
			for i in foes.size():
				if not gone.has(i) and (not is_instance_valid(foes[i]) or foes[i].dead):
					gone[i] = true
					if is_instance_valid(foes[i]):
						var u: Vector3 = foes[i].position - b._way.at(q[2], 0.0)
						print("    %s falls after %.0f s at s %.1f l %.1f y %.1f" % [foes[i].kind, secs, u.dot(b._way.ahead(q[2])), u.dot(b._way.right(q[2])), foes[i].position.y])
			var near: SliceDemon = null
			for e in foes:
				if is_instance_valid(e) and not e.dead and (near == null or e.position.distance_to(h.position) < near.position.distance_to(h.position)):
					near = e
			if near == null:
				await wait(0.5)
				secs += 0.5
				continue
			var to := near.position - h.position
			_stick(Vector3(to.x, 0, to.z).normalized() if Vector2(to.x, to.z).length() > 1.9 else Vector3.ZERO)
			if b.aboard and h.mover.grounded(): # back over to the stones
				for k in 2: # a double leap, as anybody would
					press("s_jump")
					await wait(0.3)
					press("s_jump", false)
					await wait(0.05)
				await wait(0.4)
				secs += 1.1
				continue
			point(near.position)
			press("s_attack")
			await wait(0.08)
			press("s_attack", false)
			await wait(0.2)
			secs += 0.28
			low = minf(low, h.hp / h.max_hp)
			wet += int(h.mover.state == "swim")
		_stick(Vector3.ZERO)
		print("  %s: %.0f s, %d of %d left, he lost %.1f of his health bar, falls %d, times in the water %d" % [q[0], secs, foes.filter(func(e): return is_instance_valid(e) and not e.dead).size(), foes.size(), (1.0 - low) * h.max_hp / (100.0 * float(h.me.health)), lv.falls - falls0, wet])
		for e in foes:
			if is_instance_valid(e) and not e.dead:
				var v: Vector3 = e.position - b._way.at(q[2], 0.0)
				print("    %s %s at s %.1f l %.1f y %.1f, %s" % [e.kind, e.state, v.dot(b._way.ahead(q[2])), v.dot(b._way.right(q[2])), e.position.y, e.hp])
		t._check(m.done, "%s can be won" % q[0])


## What is saved comes back, and who wakes at a lamp is put on deck again.
func _keep() -> void:
	await _start(258.0)
	var m: Dictionary = JSON.parse_string(JSON.stringify(b.memory()))
	b.s = 44.0
	b.free = false
	b._stand()
	h.position = lv.plan.start
	h.mover.place(h.position)
	b.recall(m)
	await wait(0.6)
	t._check(absf(b.s - 258.0) < 3.0 and b.aboard, "the boat and he are where they were (s %.1f, aboard %s)" % [b.s, b.aboard])
	h.position = lv.plan.start
	h.mover.place(h.position)
	h._shown = h.position
	b.again()
	await wait(0.6)
	t._check(b.aboard and h.mover.grounded(), "after a fall he wakes on deck")


func _rail() -> void:
	await _start(90.0)
	for x in [1.0, -1.0]:
		for i in 90:
			_stick(b.global_transform.basis.x * x)
			await wait(1.0 / 60.0)
		_stick(Vector3.ZERO)
		t._check(b.aboard and h.mover.grounded(), "the rail holds him (%s)" % b.to_local(h.position))
	press("s_jump")
	await wait(0.25)
	t._check(h.position.y > SliceWorld.WATER + SliceRiverHull.DECK + 0.7, "he can leap while she sails (%.2f)" % h.position.y)
	press("s_jump", false)
	await wait(1.0)
	var foe: SliceDemon = lv._spawn("grunt", b.to_global(Vector3(-0.6, SliceRiverHull.DECK, 5.5)), "")
	foe.position = b.to_global(Vector3(-0.6, SliceRiverHull.DECK, 5.5))
	await wait(1.0)
	t._check(b.on_deck(foe.position), "he stands on deck too (%s)" % b.to_local(foe.position))
	deck(5.2, 1.2)
	await hold(func(): return foe.position if is_instance_valid(foe) else along(), func(): return not is_instance_valid(foe) or foe.dead, 6.0)
	t._check(not is_instance_valid(foe) or foe.dead, "the wind takes him over the rail")
	h.position = b._way.at(b.s, b.l - 6.0, SliceWorld.WATER)
	h.mover.place(h.position)
	h._shown = h.position
	t._check(await until(func(): return b.aboard and h.mover.grounded(), 7.0), "he is fished out")


## Pictures: only=shots at=90,152 [do=sail|look|mill|row|usual|side|near] film. Saved to shots/river/<s>_<do>.jpg
func _shots() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots/river")
	RenderingServer.render_loop_enabled = false # needs --fixed-fps; only the last frames before a picture are drawn
	_n = -1
	print("SHOT begins ", Time.get_ticks_msec())
	var places := []
	var how := "sail"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("spots="):
			places = Array(a.substr(6).split(","))
	for q: String in places:
		var s := float(q.get_slice(":", 0))
		how = q.get_slice(":", 1) if ":" in q else "sail"
		await _start(s)
		b.rowing = how == "row"
		match how:
			"sail", "side":
				await hold(func(): return along(-40.0 if how == "side" else 0.0), func(): return false, 2.2)
				press("s_gift")
				await wait(0.05)
				press("s_gift", false)
				await wait(0.1)
				press("s_attack")
				await wait(0.5)
			"look":
				deck(5.4, 0.5)
				await wait(1.0)
				point(along())
				press("s_gift")
				await wait(0.05)
				press("s_gift", false)
				await wait(0.1)
				press("s_attack")
				await wait(1.2)
			"berth": # lying at a landing, the oars drawn in
				b.free = false
				b.l = float(b.d.l)
				b._stand()
				deck(0.0, -0.5)
				await wait(1.5)
			"near":
				deck(-0.2, 1.0)
				b.free = false
				await wait(1.5)
			_:
				await wait(3.2)
		var cam: Camera3D = null
		if how in ["near", "row", "front", "berth"]:
			cam = Camera3D.new()
			lv.add_child(cam)
			var eye := b.to_global(Vector3(9.5, 9.0, -15.0) if how == "berth" else Vector3(7.5, 5.2, -9.5) if how != "front" else Vector3(-7.0, 4.0, 17.0))
			cam.global_transform = Transform3D(Basis(), eye).looking_at(b.to_global(Vector3(0, 2.0, -0.5)))
			cam.fov = 42.0
			cam.current = true
		print("SHOT there ", Time.get_ticks_msec())
		RenderingServer.render_loop_enabled = true
		for i in 3:
			await t._frames(1)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/river/%04d_%s.jpg" % [int(s), how], 0.88)
		print("SHOT made ", Time.get_ticks_msec())
		RenderingServer.render_loop_enabled = false
		press("s_attack", false)
		if cam:
			cam.queue_free()
			lv.cam.current = true
		await wait(0.3)


func folk_at() -> Vector3:
	return b.folk.lady.global_position
