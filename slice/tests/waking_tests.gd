extends RefCounted
## The Waking Giant: closes the three lines and brings Kumbhakarna down with ropes and stones, with the real buttons.
##   tools/check.sh waking:rw_waking_1     the right order closes each line; from the middle first does not, nor from the rocks at the hill
##   tools/check.sh waking:rw_waking_2     wagon, then the whole fight; blows alone never win, hands alone never hold

var t: Node
var lv: SliceLevel
var shots := false ## with a screen and the word "shots": pictures in shots/waking


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	SliceKeys.pad = false
	shots = "shots" in OS.get_cmdline_user_args()
	if shots: # only the last frames before a picture are drawn: needs --fixed-fps
		t.get_viewport().disable_3d = false
		t.get_window().size = Vector2i(960, 540)
		RenderingServer.render_loop_enabled = false
		DirAccess.make_dir_recursive_absolute("res://shots/waking")
	_done(["home", "brother", "truth", "breath"]) # before it begins: else the first scene plays
	if lv.mode != "play":
		lv.start_play()
	await t._frames(20)
	if lv.plan.id == "rw_waking_1":
		await _lines()
	else:
		await _ropes()


func _done(ids: Array) -> void:
	for m in lv.missions:
		if m.id in ids:
			m.done = true


func _x(id: String) -> SliceExtra:
	return lv.extras.filter(func(x): return x.id == id)[0]


func _stand(p: Vector3) -> void:
	lv.stand_at(Vector3(p.x, lv.height_at(p.x, p.z), p.z))
	lv.hero.vel = Vector3.ZERO


func _press() -> void:
	Input.action_press("s_interact")
	await t._frames(2)
	Input.action_release("s_interact")
	await t._frames(2)


## Waits where the line is until somebody comes by near u, and takes him. what: "", "bear", "man". False: nobody came.
func _take(x: SliceExtra, u: float, wide := 1.7, what := "", secs := 14.0) -> bool:
	_stand(x.place(u, -2.0))
	for i in int(secs * 60):
		if x.on:
			return true
		for r in x.runs:
			if absf(r.v + 2.0) < 1.6 and absf(r.u - u) < wide + 0.9 and (what == "" or (what == "bear") == r.bear):
				_stand(x.place(r.u + 0.9, r.v))
				await t._frames(1)
				if not x._pick.is_empty():
					var n: int = x.men.size()
					await _press()
					if x.men.size() > n:
						return true
				break
		await t._frames(1)
	return false


func _lines() -> void:
	lv.hero.invuln = 9999.0
	# the notch: one man
	var a := _x("notch")
	_stand(a.place(0, -2))
	await t._frames(120)
	t._check(a.runs.size() > 3 and not a.on, "the host runs through the notch (%d)" % a.runs.size())
	await _shot("a1_notch")
	await _take(a, 0.0, 3.0)
	await t._frames(240)
	await _shot("a2_notch_shut")
	t._check(a.on, "one man closes the notch")
	if not a.on:
		print("      men ", a.men.map(func(m): return [m.u, m.firm, m.state]), a.gaps(true))
	await t._frames(30)
	# 24 metres: begun in the middle he is swept away
	var b := _x("gap")
	_stand(b.place(0, -2))
	await t._frames(150)
	t._check(await _take(b, 0.0, 3.0), "somebody can be taken in the middle")
	await t._frames(150)
	await _shot("b1_alone")
	await t._frames(60 * 11 - 150)
	t._check(not b.on and b.men.all(func(m): return m.state == "swept"), "alone in the middle he is swept away (%d left)" % b.men.size())
	var tries := 0
	var began: float = lv.elapsed
	while not b.on and tries < 14:
		tries += 1
		var g: Array = b.gaps(true)
		if g.is_empty():
			await t._frames(70)
			continue
		await _take(b, minf(g[0][0] + 3.0, g[0][1] - 0.5), 1.5)
		await t._frames(40)
		if tries == 2:
			await _shot("b2_two")
	await t._frames(150)
	await _shot("b3_shut")
	t._check(b.on, "from the rock outwards the line closes: %d taken, %d s" % [tries, lv.elapsed - began])
	# the hill
	_done(["hunted"])
	var c := _x("hill")
	_stand(c.place(5, -2))
	await t._frames(200)
	var most := 0.0
	for i in 360:
		for r in c.runs:
			if absf(r.v) < 7.0:
				most = maxf(most, absf(r.u))
		await t._frames(1)
	t._check(most < 12.5, "nobody comes by the rocks at first (as far as %.1f of 20)" % most)
	await _take(c, 5.6, 2.0)
	await _until(func(): return c.men.all(func(m): return m.state == "swept"), 16.0)
	t._check(c.men.all(func(m): return m.state == "swept"), "before Laghu's hill stands, nobody holds there %s" % [c.men.map(func(m): return [m.state, snappedf(m.u, 0.1), m.firm, snappedf(m.t, 0.1)])])
	await _shot("c1_hill")
	_done(["stays"])
	tries = 0
	began = lv.elapsed
	while not c.on and tries < 24:
		tries += 1
		var g: Array = c.gaps(true)
		if g.is_empty():
			await t._frames(70)
			continue
		var q: Array = g[-1] if tries % 2 else g[0]
		await _take(c, q[0] + 3.0 if q[0] > 0.0 else q[1] - 3.0, 2.0)
		await t._frames(40)
	await t._frames(150)
	await _shot("c2_shut")
	t._check(c.on, "from the hill to both sides it closes: %d taken, %d s" % [tries, lv.elapsed - began])
	if not c.on:
		print("      men ", c.men.map(func(m): return [snappedf(m.u, 0.1), m.bear, m.firm, m.state]), c.gaps(true))


func _until(what: Callable, secs: float) -> bool:
	for i in int(secs * 60):
		if what.call():
			return true
		await t._frames(1)
	return what.call()


func _heave(x: SliceExtra, i: int) -> void:
	var q: Dictionary = x.stones[i]
	var w: Vector3 = x._way3(q)
	_stand(q.at + w * x.d.size * 0.6 + w.cross(Vector3.UP) * 1.4)
	await t._frames(3)
	await _press()
	await _until(func(): return q.state == "stands", 3.0)


func _ropes() -> void:
	lv.hero.invuln = 9999.0
	var w := _x("wagon")
	_stand(w.stones[0].at + Vector3(-2, 0, -2))
	await t._frames(60)
	await _shot("d1_wagon")
	await _heave(w, 0)
	await _shot("d2_stone")
	t._check(w.stones[0].state == "stands", "the small stone stands")
	_stand(w.end_of(0) + Vector3(0.8, 0, 0))
	await t._frames(3)
	await _press()
	t._check(w.hold == 0, "the rope is in his hand")
	_stand(w.stones[0].at + Vector3(1.6, 0, 1.0))
	await t._frames(3)
	await _press()
	t._check(await _until(func(): return w.on, 4.0), "round the stone it holds the wagon")
	await _shot("d3_holds")
	await t._frames(120)
	_done(["s_wagon", "t_ropes", "mountain"])
	_stand(lv.plan.boss_at - Vector3(0, 0, 25))
	t._check(await _until(func(): return is_instance_valid(lv.boss), 5.0), "Kumbhakarna comes")
	lv.arena.skip_intro()
	await _until(func(): return lv.hero.input_enabled, 12.0)
	var x := _x("ropes")
	var g: SliceGiant = lv.boss
	await t._frames(30)
	await _shot("e1_giant")
	# blows alone
	var full: float = g.hp
	for i in 30:
		g.take_hit(80.0, g.position + Vector3(0, 0, 3))
	t._check(g.hp >= full, "no blow from the ground hurts him")
	t._check(not g._may_climb(lv.hero), "he cannot be climbed while he stands")
	# hands alone
	await _bind(x, g, 0, -1, -1)
	await t._frames(60)
	await _shot("e2_hands")
	t._check(await _until(func(): return x.teams[0].state == "lies", 5.0) and g.bound.is_empty(), "hands alone are dragged along")
	for stage in 3:
		if "last" in OS.get_cmdline_user_args() and stage < 2: # only the third
			g._turn_stage()
			await _until(func(): return g.state == "chase", 8.0)
			continue
		var from: float = lv.elapsed
		t._check(g.stage == stage, "stage %d begins" % (stage + 1))
		if stage < 2:
			for k in stage + 1:
				var i := _near_stone(x, g)
				await _heave(x, i)
				await _bind(x, g, k, i, -1)
				t._check(g.bound.size() == k + 1, "leg %d is bound" % (k + 1))
				await t._frames(30)
				await _shot("f%d_bound_%d" % [stage, k])
		else:
			var i := _near_stone(x, g)
			await _heave(x, i)
			await _bind(x, g, 0, i, -1)
			t._check(await _until(func(): return g.bound.is_empty(), 5.0) and x.stones[i].state != "stands", "one stone no longer holds him")
			await t._frames(80)
			await _until(func(): return x.towers.any(func(o): return o.at.distance_to(g.position) < 19.0), 5.0)
			var o := 0 if x.towers[0].at.distance_to(g.position) < x.towers[1].at.distance_to(g.position) else 1
			await _bind(x, g, 1, -1, o)
			await t._frames(100)
			await _shot("f2_tower")
			t._check(await _until(func(): return x.towers[o].down >= 1.0, 5.0), "the tower comes down")
		t._check(await _until(func(): return g._kneels > 0.0 and g.state == "rest", 6.0), "he is on his knees")
		await t._frames(40)
		await _shot("g%d_knees" % stage)
		await _climb(g)
		t._check(await _until(func(): return g.stage > stage or g.state == "held" or g.dead, 4.0), "the wound is struck, %d s for this stage" % (lv.elapsed - from))
		await _until(func(): return g.state in ["chase", "recover", "held", "dead"], 8.0)
		await t._frames(30)
	t._check(g.state == "held" or g.dead, "he is beaten")


func _near_stone(x: SliceExtra, g: SliceGiant) -> int:
	var best := 0
	for i in x.stones.size():
		if x.stones[i].leg == "" and (x.stones[best].leg != "" or x.stones[i].at.distance_to(g.position) < x.stones[best].at.distance_to(g.position)):
			best = i
	return best


## Takes a rope, runs round the leg that stands, lays it round the stone or the tower.
func _bind(x: SliceExtra, g: SliceGiant, team: int, stone: int, tower: int) -> void:
	_stand(x.end_of(team) + Vector3(0.7, 0, 0))
	await t._frames(3)
	await _press()
	t._check(x.hold == team, "rope %d is in his hand" % (team + 1))
	var a := 0.0
	var n := 0
	while not x.wound and n < 60 * 25: # 7 metres a second on a ring of 3.4
		var f: Vector3 = x._foot(x._stands())
		a += 7.0 / 3.4 / 60.0
		_stand(f + Vector3(sin(a), 0, cos(a)) * 3.4)
		await t._frames(1)
		n += 1
		if n == 60:
			await _shot("f%d_round_%d" % [g.stage, team])
	t._check(x.wound, "round his leg after %.1f s" % (n / 60.0))
	var to: Vector3 = x.end_of(team) if stone < 0 and tower < 0 else x.stones[stone].at if stone >= 0 else x.towers[tower].at
	_stand(to + (g.position - to).normalized() * (1.8 if stone >= 0 else 2.6))
	await t._frames(3)
	if stone >= 0 and x.stones[stone].state != "stands":
		await _heave(x, stone)
		_stand(to + (g.position - to).normalized() * 1.8)
		await t._frames(3)
	await _press()


## Up to the wound, with the stick and the blow's button.
func _climb(g: SliceGiant) -> void:
	var h := lv.hero
	var stage := g.stage
	var tries := 0
	var seen := false
	while g.stage == stage and g.state != "held" and not g.dead and tries < 60 * 60:
		tries += 1
		if tries % 90 == 0 and "say" in OS.get_cmdline_user_args():
			print("      climb ", g.state, " kneels ", snappedf(g._kneels, 0.1), " at ", g.at, " scar ", g._scar(), " hits ", g._hits, " shake ", snappedf(g._shake, 0.1), " dangle ", g._dangle)
		if not g.rider:
			for a in ["s_up", "s_down", "s_left", "s_right", "s_attack"]:
				Input.action_release(a)
			if g._kneels <= 0.0:
				print("      he stood up again")
				return
			_stand(g._hand() + Vector3(1.0, 0, 0))
			await _press()
			continue
		if g._shake < 1.0:
			Input.action_release("s_attack")
			Input.action_press("s_interact")
		else:
			Input.action_release("s_interact")
			var far := g.scar() - g.hide.spot(g.at[0], g.at[1], g.at[2])
			var right := g._up.cross(g._away).normalized()
			var near := far.length() < SliceGiant.REACH * 0.8
			for q in [["s_up", far.dot(g._up)], ["s_down", -far.dot(g._up)], ["s_right", far.dot(right)], ["s_left", -far.dot(right)]]:
				if q[1] > 0.3 and not near:
					Input.action_press(q[0])
				else:
					Input.action_release(q[0])
			if near and not seen:
				seen = true
				await _shot("h%d_wound" % stage)
			if near:
				if g._charge < 0.85:
					Input.action_press("s_attack")
				else:
					Input.action_release("s_attack")
		await t._frames(1)
	for a in ["s_up", "s_down", "s_left", "s_right", "s_attack", "s_interact"]:
		Input.action_release(a)


func _shot(name_: String) -> void:
	if not shots:
		return
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await t.get_tree().process_frame
	await RenderingServer.frame_post_draw
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/waking/%s.jpg" % name_, 0.9)
	RenderingServer.render_loop_enabled = false
	await t._frames(1)
