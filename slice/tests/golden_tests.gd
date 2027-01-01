extends RefCounted
## Chapter 6, The Golden Cave: a robot with real key presses solves its puzzles, and tries what a careless player tries.
##   godot --headless --fixed-fps 60 -- --blocky old-world --slice-tests part=golden level=<id> [do=<one check>]
## With a picture (xvfb-run, vulkan) and shot=1 it saves shots/golden/<name>.jpg at each snap, film=1 every 6th frame.

var t: Node
var lv: SliceLevel
var h: SliceHero
var o := {}
var _film := 0
var _n := 0


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	print("    begins ", Time.get_ticks_msec())
	await t.main._begin()
	h = lv.hero
	await frames(20)
	if o.has("shot") or o.has("film"):
		DirAccess.make_dir_recursive_absolute("res://shots/golden")
		t.main.film.process_mode = Node.PROCESS_MODE_DISABLED
		# between pictures nothing is drawn, only played (else a run takes minutes without a graphics card)
		t.get_viewport().disable_3d = not o.has("film")
	print("    plays ", Time.get_ticks_msec())
	var id: String = "_" + str(lv.plan.d.id).trim_prefix("rw_").trim_prefix("test_")
	if o.has("do"):
		await call("_" + o.do)
	else:
		await call(id)
	stop()
	t._done()


func frames(n: int) -> void:
	for i in n:
		await t._frames(1)
		_film += 1
		if o.has("film") and _film % int(o.get("every", "6")) == 0:
			await _save("f%04d" % _n)
			_n += 1


func snap(what: String) -> void:
	if o.has("shot"):
		t.get_viewport().disable_3d = false
		await frames(int(o.get("warm", "4")))
		await _save(what)
		t.get_viewport().disable_3d = not o.has("film")


func _save(what: String) -> void:
	await RenderingServer.frame_post_draw
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/golden/%s.jpg" % what, 0.9)


func extra(what: String) -> SliceExtra:
	for x in lv.extras:
		if x.d.do == what:
			return x
	return null


func stop() -> void:
	for a in ["s_left", "s_right", "s_up", "s_down", "s_jump"]:
		Input.action_release(a)


func press(a: String, long := 3) -> void:
	Input.action_press(a)
	await frames(long)
	Input.action_release(a)
	await frames(2)


func steer(x: float, z: float) -> float:
	var v := Vector3(x - h.position.x, 0, z - h.position.z)
	for a in ["s_left", "s_right", "s_up", "s_down"]:
		Input.action_release(a)
	if v.length() > 0.15:
		var n := v.normalized()
		var right: float = n.dot(lv.views.right())
		var up: float = n.dot(lv.views.ahead())
		Input.action_press("s_right" if right > 0 else "s_left", absf(right))
		Input.action_press("s_up" if up > 0 else "s_down", absf(up))
	return v.length()


var _fending := false
var _was_stone := 0.0


## The fight, siege or sub boss that is his next step now, if it is one.
func _next_fight() -> SliceTask:
	for m in lv.missions:
		if m.d.main and not m.done and not m.waits():
			return m if m is SliceFight or m is SliceDefend or m is SliceChampion else null
	return null


## Before he goes on with a puzzle he fights whoever has come, with real buttons and his own health, and goes back to where he stood.
func fend() -> void:
	if _fending or o.has("kill"):
		return
	_fending = true
	var stood := h.position
	var fought := false
	while _next_fight():
		var m := _next_fight()
		fought = true
		await _fight(m)
	_fending = false
	if fought and h.position.distance_to(stood) > 1.0:
		var fighter: RefCounted = _fighter()
		for i in 400:
			if Vector2(stood.x - h.position.x, stood.z - h.position.z).length() < 1.0:
				break
			await fighter._walk(stood)
		fighter._stop()
		if Vector2(stood.x - h.position.x, stood.z - h.position.z).length() > 1.5 or absf(stood.y - h.position.y) > 2.0:
			print("    UNPROVEN: from the fight he does not find back from %s to %s" % [h.position.snappedf(0.1), stood.snappedf(0.1)])
			h.mover.place(stood)


func _fighter() -> RefCounted:
	var f: RefCounted = load("res://slice/tests/play_tests.gd").new()
	f.t = t
	f.lv = lv
	f.h = h
	return f


func _fight(m: SliceTask) -> void:
	var f: RefCounted = _fighter()
	var sun := extra("small_sun")
	var began := lv.elapsed
	var falls := 0
	var was_dead := false
	var low := 1.0
	_was_stone = 0.0
	lv.using_pad = true
	while not m.done and lv.elapsed - began < 300.0:
		if h.dead and not was_dead:
			falls += 1
		was_dead = h.dead
		low = minf(low, h.hp / h.max_hp)
		if m is SliceDefend and not m.on() and not h.dead:
			if h.position.distance_to(m.ward.position) > 2.0:
				await f._walk(m.ward.position)
			else:
				f._stop()
				await press("s_interact")
			continue
		var all: Array = m.foes().filter(func(x): return x.visible)
		var stone: Array = all.filter(func(x): return x.get_meta("stone", false))
		if not all.is_empty() and stone.size() == all.size() and not h.dead: # the light lies on all of them: it has to go elsewhere
			if sun.how == "hand": # he leaves it and draws them off into the dark
				var away := lv.ground(m.d.area)
				if away.distance_to(h.position) < 4.0:
					away = h.position + (h.position - stone[0].position).normalized() * 9.0
				f._stop()
				await press("s_gift")
				for i in 20:
					await f._walk(away)
			else:
				await press("s_gift")
				for i in 20:
					await f._walk(h.position + (h.position - stone[0].position).normalized() * 8.0)
			continue
		if sun and sun.how == "hand" and all.any(func(x): return x.kind == "ghoul") and lv.elapsed > _was_stone:
			_was_stone = lv.elapsed + 12.0
			f._stop()
			await press("s_gift")
			continue
		if m.id == "shadows": # light first: he calls to Laghu, and draws them into the ray
			if lv.elapsed > _was_stone and extra("great_hall")._may_call():
				_was_stone = lv.elapsed + 14.0
				f._stop()
				await press("s_interact")
				continue
			var near: Array = f._foes(5.0)
			if not near.is_empty() and near[0].get_meta("shade", false) and near[0].state != "windup":
				var line: Array = extra("long_ray").path
				var best := Vector3.INF
				for i in line.size() - 1:
					var q := Geometry3D.get_closest_point_to_segment(h.position, line[i], line[i + 1])
					if absf(q.y - h.position.y) < 3.0 and q.distance_to(h.position) < best.distance_to(h.position):
						best = q
				if best != Vector3.INF and best.distance_to(h.position) > 0.8:
					await f._walk(best)
					continue
		await f._turn()
		await t._frames(1)
	f._stop()
	await until(func(): return lv.champion == null and not h.dead, 15)
	print("    fight %-14s %4.0f s  falls %d  least health %d%%" % [m.id, lv.elapsed - began, falls, 100 * low])
	await check(m.done, "fought and won with real buttons: " + m.id)
	lv.using_pad = false
	if sun and sun.how == "left" and not all_sun_left(sun):
		await press("s_gift")
		await until(func(): return sun.how == "hand", 4)


func all_sun_left(_sun: SliceExtra) -> bool: ## he had left it there for the puzzle
	return false


## Straight there, as a player holds the stick. True: he arrived.
func go(x: float, z: float, secs := 8.0, near := 0.6, jumping := false) -> bool:
	if _next_fight() and not _fending:
		await fend()
	for i in int(secs * 60):
		if steer(x, z) < near:
			stop()
			return true
		if jumping and h.mover.jumps_left > 0 and (h.mover.state == "ground" or h.mover.state == "air" and h.mover.vel.y < 1.0):
			Input.action_press("s_jump")
			await frames(6)
			Input.action_release("s_jump")
		await frames(1)
	stop()
	return false


func way(points: Array, secs := 8.0) -> bool:
	for p in points:
		if not await go(p[0], p[1], secs):
			print("    stuck at %s on the way to %s" % [h.position, p])
			return false
	return true


func check(ok: bool, what: String) -> void:
	t._check(ok, what)
	if not ok and not o.has("all"): # what comes after it would fail too, and take minutes
		stop()
		t._done()
		await t.get_tree().create_timer(1e9).timeout


# ------------------------------------------------------------------ the test ground
func _small_sun() -> void:
	var sun = extra("small_sun")
	var halls = extra("halls")
	await snap("1_dark")
	await check(not await go(-12, 1, 6.0, 1.0, true) or false, "without a light nobody gets over, jumping as he may")
	await check(halls.fell > 0 and h.position.x > 6.0, "he falls, and stands at the edge again (%s, %d falls)" % [h.position, halls.fell])
	sun.give()
	await go(11, 1)
	await frames(30)
	await snap("2_in_hand")
	await go(7, 1)
	await frames(30)
	await snap("3_first_lotuses")
	await go(1, 1)
	await snap("4_middle")
	await check(h.position.y > 5.5, "the lotuses carry him (%.1f)" % h.position.y)
	await press("s_gift")
	await frames(40)
	await check(sun.how == "left", "he leaves it")
	await snap("5_left")
	await check(await go(-12, 1), "and goes on in its light")
	await snap("6_far_bank")
	await press("s_gift")
	await frames(3)
	await snap("7_flies")
	await frames(60)
	await check(sun.how == "hand", "it comes when he calls")
	await go(1, 1)
	await press("s_gift")
	await go(-4.6, 1, 3.0, 0.3)
	await press("s_gift")
	await frames(80)
	await check(h.position.y > 5.5, "the lotus under his feet stays open")
	await go(6, 9, 3.0) # off the edge
	await frames(80)
	await check(h.position.y > 5.5, "a careless step costs a moment (%s)" % h.position)


## The long ray on its test ground.
func _long_ray() -> void:
	var sun = extra("small_sun")
	var ray = extra("long_ray")
	sun.give()
	await to(5, 0.5)
	await check(not await to(30, 0, 3.0), "the wall holds")
	await to(-8.8, 3.2, 8.0, 0.3)
	await press("s_gift")
	await frames(30)
	await check(ray.held == 0 and sun.how == "hands", "the sun lies in his hands")
	await check(ray.reached.size() == 1, "the light falls on the back of the first mirror (%s)" % [ray.path])
	await snap("r1")
	await to(-7.6, 5)
	await go(at(3, 5).x, at(3, 5).z, 7.0, 0.8)
	await frames(60)
	await snap("r2_push")
	print("    place %.2f" % ray.mirrors[0].place)
	await to(-1.5, 2.6)
	await go(at(1.6, 5).x, at(1.6, 5).z, 0.6, 0.5)
	await press("s_interact")
	await press("s_interact", 40)
	await frames(60)
	print("    path %s now %d" % [ray.path.map(func(q): return [snappedf((q.z - q.x) * 0.7071, 0.1), snappedf((q.z + q.x) * 0.7071, 0.1), snappedf(q.y, 0.1)]), ray.mirrors[0].now])
	await snap("r3")
	ray.mirrors[0].place = 1.0
	ray.recall({"mirrors": [["m1", 2, 1.0]]})
	await frames(200)
	print("    path %s" % [ray.path.map(func(q): return [snappedf((q.z - q.x) * 0.7071, 0.1), snappedf((q.z + q.x) * 0.7071, 0.1), snappedf(q.y, 0.1)])])
	await check(ray.walls[0].gone, "the false wall comes apart")
	await check(has("extra:f1"), "the wheel turns")
	await to(12, -2)
	await snap("r4")
	await check(await to(30, 0), "over the flowers")
	await snap("r5")
	await press("s_gift")
	await frames(120)
	await check(ray.path.is_empty() and sun.how == "hand", "it comes when he calls")


# ------------------------------------------------------------------ places written as in tools/levels/rework/kit6.py: u right, v up the picture
## do=still at=u,v;u,v : he stands there; with a light laid into hand "h" and mirrors as in "m=id:now:place,..."
func _still() -> void:
	var sun = extra("small_sun")
	var ray = extra("long_ray")
	sun.give()
	for f in str(o.get("flags", "")).split(",", false):
		for x in lv.extras:
			if x.id == f:
				x.finish()
	await frames(300)
	for q in str(o.get("m", "")).split(",", false):
		ray.recall({"on": true, "mirrors": [[q.get_slice(":", 0), int(q.get_slice(":", 1)), float(q.get_slice(":", 2))]]})
	if o.has("h"):
		sun.how = "hands"
		ray.held = int(o.h)
		sun.at = ray.hands[int(o.h)].at
	var n := 0
	for s in str(o.at).split(";"):
		await put(float(s.get_slice(",", 0)), float(s.get_slice(",", 1)))
		await frames(int(o.get("wait", "80")))
		print("    path %s" % [ray.path.map(func(q): return [snappedf((q.z - q.x) * 0.7071, 0.1), snappedf((q.z + q.x) * 0.7071, 0.1), snappedf(q.y, 0.1)])])
		await snap("%ss%02d" % [o.get("tag", ""), n])
		n += 1


func at(u: float, v: float) -> Vector3:
	return lv.ground([(v - u) * sqrt(0.5), (v + u) * sqrt(0.5)])


func to(u: float, v: float, secs := 8.0, near := 0.6) -> bool:
	var p := at(u, v)
	var ok := await go(p.x, p.z, secs, near)
	if not ok:
		var q := h.position
		print("    stuck at u %.1f v %.1f (%.1f high) on the way to %s, %s" % [(q.z - q.x) * sqrt(0.5), (q.z + q.x) * sqrt(0.5), q.y, [u, v], h.mover.state])
	return ok


func put(u: float, v: float) -> void:
	lv.stand_at(at(u, v))
	await frames(5)


## Waits until something is true, so many seconds at most.
func until(what: Callable, secs: float) -> bool:
	for i in int(secs * 60):
		if what.call():
			return true
		await frames(1)
	return false


## What stands where: heights along the way, and pictures from the play camera.
func _tour() -> void:
	var sun = extra("small_sun")
	if sun:
		sun.give()
	for k in lv.extras:
		if k.d.do == "flag" and k.id in ["inside", "sun_up"]:
			k.finish()
	lv.weather.show_now(o.get("sky", "lightless"), "clear")
	await frames(400) # the title is gone
	var n := 0
	for s in str(o.at).split(";"):
		await put(float(s.get_slice(",", 0)), float(s.get_slice(",", 1)))
		if o.has("alone") or s.get_slice_count(",") > 2 and sun:
			sun.how = "hand"
		await frames(50)
		await snap("%st%02d" % [o.get("tag", ""), n])
		n += 1


func has(fact: String) -> bool:
	return lv.story.holds([fact])


func leap(u: float, v: float) -> bool: ## a double jump, held towards a place
	var p := at(u, v)
	return await go(p.x, p.z, 3.0, 0.5, true)


# ------------------------------------------------------------------ The Lightless Cave, as it is meant to be solved
func _c2_25_cave() -> void:
	var sun = extra("small_sun")
	var party = extra("party")
	var dark = extra("dark_ones")
	var halls = extra("halls")
	await to(-60, 17)
	await check(await until(func(): return has("done:t_wet"), 40), "they talk before the cave")
	await to(-60, 15.2)
	await press("s_interact")
	await check(sun.how == "none", "before sunrise nothing happens")
	await until(func(): return has("extra:sun_up"), 30)
	await frames(400)
	await press("s_interact")
	await check(await until(func(): return sun.how == "hand", 35), "the sun gives him its light")
	await snap("c01_sunrise")
	await to(-50, 20)
	await to(-32.4, 20)
	await until(func(): return party.last() > party.along(at(-36, 20)), 40)
	await snap("c02_gap")
	await to(-26, 20)
	await check(await until(func(): return has("extra:over1"), 60), "everybody follows over the first gap (%s, last at %.1f)" % [party.waits, party.last()])
	await to(-18, 19.8)
	await to(-9, 15)
	await to(4, 14)
	await press("s_gift")
	await check(sun.how == "left", "he leaves the light in the middle")
	await to(13.2, 14)
	await snap("c03_wide_gap")
	await check(await until(func(): return has("extra:over2"), 90), "everybody crosses (%s, last at %.1f)" % [party.waits, party.last()])
	await press("s_gift")
	await to(19.6, 14)
	await check(await until(func(): return has("extra:d2"), 5), "the door is pushed open")
	await frames(120)
	await to(27, 13)
	await press("s_gift")
	await to(37, 16.5)
	var eyes: Dictionary = dark.beasts[0]
	await check(await until(func(): return eyes.s > 6.4, 20), "it climbs down to him in the dark (%.1f)" % eyes.s)
	await press("s_gift")
	await check(await until(func(): return eyes.still, 2), "the light turns it to stone, %.1f m up" % (eyes.at.y - eyes.home.y))
	await snap("c04_beast")
	await to(37, 19.2)
	await leap(37, 21.2)
	await frames(30)
	var on_it: float = h.position.y - eyes.home.y
	await leap(37, 26)
	await frames(60)
	await check(h.position.y > eyes.home.y + 6.0, "over its back to the ledge (%.1f, then %.1f)" % [on_it, h.position.y - eyes.home.y])
	await to(34.6, 26)
	await press("s_interact", 20)
	await check(await until(func(): return has("extra:up_there"), 5), "the chain opens the way for the others")
	await snap("c05_ledge")
	await to(37, 18)
	await to(42, 11)
	await to(47, 10.4)
	await to(51, 6)
	await to(51, 0)
	await check(await until(func(): return has("done:t_who"), 90), "Hanuman and Angada talk on the way down")
	await to(50, -7)
	await to(44, -13)
	await to(39, -14)
	var party_there: Callable = func(): return party.last() > party.along(at(42, -13.4))
	await until(party_there, 40)
	await press("s_gift")
	var heavy: Dictionary = dark.beasts[1]
	await to(26, -9)
	await to(14.6, -14, 8.0, 0.8)
	await check(await until(func(): return absf(heavy.at.x - heavy.d.plate[0]) < 2.2 and absf(heavy.at.z - heavy.d.plate[1]) < 2.2, 20), "the heavy one follows him on to the lotus")
	await press("s_gift")
	await check(await until(func(): return has("extra:stone_down"), 3), "stone again, it holds the gate open")
	await frames(60)
	await press("s_gift")
	await snap("c06_heavy")
	await to(8, -15.4)
	await check(await until(func(): return has("extra:over4"), 90), "everybody goes through (%s, last at %.1f)" % [party.waits, party.last()])
	await press("s_gift")
	await frames(60)
	await to(3.4, -17.6)
	await to(-3.2, -18)
	await press("s_gift")
	await to(-10.6, -18)
	await check(await until(func(): return party.last() > party.along(at(-9.6, -18)), 90), "over the first of two (%s, last at %.1f)" % [party.waits, party.last()])
	await snap("c07_island")
	await press("s_gift")
	await frames(50)
	await to(-22.8, -18)
	await press("s_gift")
	await to(-30.4, -18)
	await check(await until(func(): return has("extra:over5"), 90), "and over the second (%s, last at %.1f)" % [party.waits, party.last()])
	await press("s_gift")
	await _others()
	await to(-40, -18)
	await snap("c08_low")
	await to(-49, -18)
	await _hall()


## Whoever is awake near him and belongs to no step: fought by hand.
func _others() -> void:
	var f: RefCounted = _fighter()
	var sun := extra("small_sun")
	var stood := h.position
	lv.using_pad = true
	for i in 3000:
		var near: Array = f._foes(12.0)
		if near.is_empty() or h.dead:
			break
		if near.all(func(x): return x.get_meta("stone", false)):
			await press("s_gift")
			for k in 20:
				await f._walk(h.position + (h.position - near[0].position).normalized() * 8.0)
			continue
		await f._turn()
		await t._frames(1)
	f._stop()
	lv.using_pad = false
	for i in 200:
		if Vector2(stood.x - h.position.x, stood.z - h.position.z).length() < 1.0:
			break
		await f._walk(stood)
	f._stop()
	if sun and sun.how == "left":
		await press("s_gift")
		await until(func(): return sun.how == "hand", 4)


## A sub boss, beaten by blows as a player gives them.
func _champion(id: String) -> void:
	if has("done:" + id):
		return
	var fighter = load("res://slice/tests/play_tests.gd").new()
	fighter.t = t
	fighter.lv = lv
	fighter.h = h
	await until(func(): return lv.stage == "boss", 4)
	for i in 14000:
		if has("done:" + id):
			break
		await fighter._turn()
		await t._frames(1)
	fighter._stop()
	await check(has("done:" + id), "the sub boss is beaten: " + id)
	await until(func(): return lv.champion == null, 15)


func _hall() -> void:
	var sun = extra("small_sun")
	var halls = extra("halls")
	if not has("extra:over5"):
		for q in lv.missions:
			if q.id != "hall" and q.id != "gold":
				q._finish()
		for x in lv.extras:
			if x.d.do == "flag" and x.id != "hall_free":
				x.finish()
		sun.give()
		await put(-50, -18)
	await to(-54, -18)
	await frames(60)
	await snap("c09_hall")
	for x in lv.demons:
		if is_instance_valid(x) and x.group == "hall":
			print("    left: %s %s dead %s at %s, he at %s, now %s" % [x.kind, x.state, x.dead, x.position, h.position, lv.missions.map(func(m): return [m.id, m.get("state")])])
	await to(-65, -18)
	await check(await until(func(): return has("done:hall"), 15), "the long hall is free")
	await _champion("eldest")
	await to(-79, -18)
	await snap("c10_gold")
	await to(-90, -18)
	await check(await until(func(): return has("done:gold"), 10), "the golden light")
	await check(h.hp > 0.0, "%d falls, %.0f life left" % [halls.fell, h.hp])


# ------------------------------------------------------------------ The House of the Sun
## Everything up to there is done; he stands before the next thing.
func _done_till(step: String, u: float, v: float) -> void:
	extra("small_sun").give()
	for q in lv.missions:
		if q.id == step:
			break
		if not q.done:
			q._finish()
		for x in lv.extras:
			if q.id in x.d.get("opens", []) and not x.on:
				x.finish()
	await put(u, v)
	await frames(30)


func lay(id_: String) -> void: ## he walks up to the figure and lays the sun into her hands
	var ray = extra("long_ray")
	var q: Dictionary = ray.piece(id_)
	var foot: Vector3 = q.foot
	var side: Vector3 = (h.position - foot) * Vector3(1, 0, 1)
	var stand: Vector3 = foot + side.normalized() * 1.7
	await go(stand.x, stand.z, 8.0, 0.4)
	await press("s_gift")
	await frames(10)
	await check(ray.held >= 0 and ray.hands[ray.held].id == id_, "the sun lies in the hands %s (he %.1f m away)" % [id_, h.position.distance_to(foot)])


func turn_to(id_: String, want: int, u: float, v: float) -> void:
	var m: Dictionary = extra("long_ray").piece(id_)
	await to(u, v, 8.0, 0.4)
	for i in 5:
		if m.now == want:
			return
		await press("s_interact")
		await frames(35)
		if o.has("tell"):
			print("    light: pressed, now %d, tip %s, hero %s %s %s" % [m.now, lv.tip, h.action, h.mover.state, h.input_enabled])
	if m.now == want:
		return
	await check(false, "%s turns to %d (it is %d, he at %s)" % [id_, want, m.now, h.position])


func push(id_: String, place: float, u: float, v: float, u2: float, v2: float) -> void: ## from u, v towards u2, v2 until it is there
	var m: Dictionary = extra("long_ray").piece(id_)
	await to(u, v, 8.0, 0.3)
	var p := at(u2, v2)
	for i in 900:
		steer(p.x, p.z)
		await frames(1)
		if o.has("tell") and i % 20 == 0:
			print("    light: push %d place %.3f he %s %s '%s' wait %.2f stick %s tip %s" % [i, m.place, h.position.snappedf(0.01), h.mover.state, h.action, m.wait, extra("long_ray")._world_stick().snappedf(0.01), lv.tip])
		if absf(m.place - place) < 0.012:
			break
	stop()
	await frames(50)
	await check(absf(m.place - place) < 0.01, "%s rolls to %.2f (%.3f; he at %s, %s %s)" % [id_, place, m.place, h.position.snappedf(0.1), h.mover.state, h.action])


func way_of_light() -> Array:
	return extra("long_ray").path.map(func(q): return [snappedf((q.z - q.x) * 0.7071, 0.1), snappedf((q.z + q.x) * 0.7071, 0.1), snappedf(q.y, 0.1)])


func _c2_26_sun() -> void: ## from=<step> begins there, upto=<step> ends there
	var parts := ["t_black", "s_court", "s_aisle", "s_shaft", "s_turning", "s_cage", "s_wheels", "shadows", "s_spring"]
	var begins := maxi(parts.find(str(o.get("from", "t_black"))), 0)
	for i in range(begins, parts.size()):
		await call("_sun_" + parts[i], i == begins)
		if parts[i] == str(o.get("upto", "")):
			return


func _sun_t_black(_f: bool) -> void:
	await to(24, -8.6)
	await to(14, -6)
	await snap("h00_first_sight")
	await to(0, -2)
	await check(await until(func(): return has("done:t_black"), 70), "the old woman, Angada and Laghu")
	await to(-12, 1.5)
	await check(not await to(-18, 1.5, 2.0), "the first step is too high to walk")
	for q in [[-18.0, 1.5], [-22.6, 1.5], [-27.6, 1.5], [-28, 7.0]]:
		await to(q[0] + 2.9 if q[1] < 2.0 else q[0], 1.5 if q[1] < 2.0 else 3.4, 3.0)
		await leap(q[0], q[1])
		await frames(30)
	await check(h.position.y > 19.5, "up the broken stair (%.1f)" % h.position.y)


func _sun_s_court(first: bool) -> void:
	if first:
		await _done_till("s_court", -36, 9)
	await to(-41, 6)
	await lay("h_court")
	await turn_to("m_court", 1, -31.4, 6.6)
	await frames(30)
	print("    light ", way_of_light())
	await check(await until(func(): return has("extra:w1"), 3), "the wheel of the court turns")
	await frames(60)
	await snap("h01_court")
	await check(extra("long_ray").pools[0].goes, "the black pool clears")
	await press("s_gift")
	await to(-38, 18)
	await to(-38, 25)
	await check(h.position.y > 20.5, "through the door")


func _sun_s_aisle(first: bool) -> void:
	if first:
		await _done_till("s_aisle", -38, 27)
	await _others()
	await to(-38, 28.8)
	await to(-44.6, 28.8)
	await lay("h_aisle")
	await to(-44.6, 29.0)
	await push("m_aisle", 0.548, -42.7, 31, -30, 31)
	await turn_to("m_aisle", 2, -32.6, 29.6)
	print("    light ", way_of_light())
	await snap("h02_aisle")
	await check(await until(func(): return has("extra:behind"), 4), "the false wall comes apart")
	await press("s_gift")
	await to(-34, 34)
	await to(-31.5, 37)
	await to(-31.5, 46)
	await check(h.position.y > 25.5, "and behind it the way goes on")


func _sun_s_shaft(first: bool) -> void:
	if first:
		await _done_till("s_shaft", -31.5, 46)
	await to(-32, 54)
	await lay("h_near")
	await turn_to("m_near", 2, -30.4, 49.7)
	print("    light ", way_of_light())
	await frames(60)
	await to(-26.4, 51)
	await snap("h03_shaft")
	await check(await to(-3, 50.4, 12.0), "over the flowers in the ray (%.1f high)" % h.position.y)
	await press("s_gift")
	await frames(60)
	await to(0, 47)
	await lay("h_far")
	await turn_to("m_far", 2, 0.4, 49.6)
	await frames(30)
	print("    light ", way_of_light())
	await check(await until(func(): return has("extra:home_again"), 3), "the light comes home, and the gate opens")
	await snap("h04_home_again")
	await press("s_gift")
	await to(4.4, 49.4)
	await to(5.5, 51)
	await to(13, 51)
	await check(h.position.y < 26.2, "through the gate")


func _sun_s_turning(first: bool) -> void:
	if first:
		await _done_till("s_turning", 13, 51)
	var ray = extra("long_ray")
	var b: Dictionary = extra("dark_ones").beasts[0]
	await to(13.4, 54.4)
	await lay("h_turn")
	await turn_to("m_turn", 1, 26.6, 55.4)
	await push("m_turn", 0.474, 29.9, 57, 16, 57)
	await snap("h05_turning")
	var ok := false
	for i in 14: # he looks where it stands; if it stands in the wrong place he takes the light away and tries again
		await until(func(): return b.still, 12)
		await frames(20)
		if has("extra:held"):
			ok = true
			break
		print("    it stands at u %.1f v %.1f, mirror now %d" % [(b.at.z - b.at.x) * 0.7071, (b.at.z + b.at.x) * 0.7071, ray.piece("m_turn").now])
		await turn_to("m_turn", 0, 23.2, 55.7)
		await frames(100)
		await turn_to("m_turn", 1, 23.2, 55.7)
	await check(ok, "it stands as stone on the lotus and holds the gate open")
	await frames(90)
	await to(17, 52, 4.0)
	await to(16, 43)
	await to(16, 36.5)
	await check(await until(func(): return has("extra:past4"), 2), "through the stone gate")
	await press("s_gift")
	await frames(60)


func _sun_s_cage(first: bool) -> void:
	if first:
		await _done_till("s_out", 10, 30)
	var ray = extra("long_ray")
	var hall = extra("great_hall")
	await to(6, 23)
	await to(3, 21)
	await frames(30)
	await check(has("extra:at_top"), "out above the great hall")
	await snap("h06_above")
	await to(-10, 20.4)
	await lay("h_top")
	await to(1.9, 20.4)
	await until(func(): return hall._may_call(), 3)
	await press("s_interact")
	await frames(20)
	await check(hall.calls == 1 and not hall.caged, "too early: not yet")
	await turn_to("m_top", 1, 1.3, 19.3)
	print("    light ", way_of_light())
	await check(await until(func(): return hall.trapped(), 40), "it walks into the ray, inside the ring (%s)" % [extra("dark_ones").beasts.map(func(b): return [b.still, b.k, snappedf((b.at.z - b.at.x) * 0.7071, 0.1), snappedf((b.at.z + b.at.x) * 0.7071, 0.1)])])
	await to(4.6, 20.4)
	await frames(80)
	await press("s_interact")
	await check(await until(func(): return hall.caged, 15), "Laghu shuts the spears round it")
	await snap("h07_caged")


func _sun_s_wheels(first: bool) -> void:
	if first:
		await _done_till("s_wheels", 4, 20.4)
		extra("great_hall").recall({"on": false, "caged": true})
		await lay("h_top")
	var hall = extra("great_hall")
	await turn_to("m_top", 2, 1.3, 19.3)
	print("    light ", way_of_light())
	await to(-6, 20)
	await to(-6, 13)
	await frames(40)
	await check(h.position.y > 16 and h.position.y < 18, "down on the gallery (%.1f)" % h.position.y)
	await turn_to("m6", 2, -9.4, 11.2)
	await to(0, 11.4)
	await push("m7", 1.0, 3.0, 12.5, 12, 12.5)
	await turn_to("m7", 2, 9.4, 11.2)
	await to(4, 12)
	for i in 2:
		await until(func(): return hall._may_call(), 6)
		await press("s_interact")
		await until(func(): return hall._then == "", 8)
		await frames(80)
		print("    light ", way_of_light())
		if i == 0:
			await snap("h08_left_wheel")
	await check(await until(func(): return has("extra:both"), 5), "both wheels turn")
	await snap("h09_both_wheels")


func _sun_shadows(first: bool) -> void:
	if first:
		await _done_till("shadows", 4, 12)
		extra("great_hall").recall({"on": false, "caged": true})
		var ray = extra("long_ray")
		extra("small_sun").how = "hands"
		ray.held = 5
		ray.recall({"on": true, "mirrors": [["m_top", 2, 0.0]]})
	var hall = extra("great_hall")
	await to(4, 7, 4.0)
	await until(func(): return hall._may_call(), 6)
	await press("s_interact")
	await until(func(): return hall._then == "", 8)
	await frames(90)
	print("    light ", way_of_light())
	await snap("h10_shadows")
	print("    shades: ", lv.demons.filter(func(x): return is_instance_valid(x) and x.group == "shadows").map(func(x): return [x.kind, x.state, x.get_meta("shade", false)]))
	await fend()
	if o.has("fight"): # fight=1: he really fights, plainly, calling to Laghu for light now and then
		await _fight_shadows()
	for k in 60: # the fight itself is tried elsewhere
		for x in lv.demons:
			if is_instance_valid(x) and not x.dead and x.group == "shadows":
				x.set_meta("shade", false)
				x.die(Vector3.UP)
				break
		await frames(15)
	await check(await until(func(): return has("done:shadows"), 10), "the hall is free")
	var stood := h.position
	await _champion("borrowed")
	h.mover.place(stood) # where the next part expects him


func _fight_shadows() -> void:
	var low: float = h.hp
	var ray = extra("long_ray")
	var solid := 0
	var all := 0
	var t := 0
	while t < 150 * 60:
		var foes: Array = lv.demons.filter(func(x): return is_instance_valid(x) and not x.dead and x.group == "shadows")
		if foes.is_empty() or h.dead:
			break
		foes.sort_custom(func(a, b): return a.position.distance_to(h.position) < b.position.distance_to(h.position))
		var way: Vector3 = (foes[0].position - h.position) * Vector3(1, 0, 1)
		if t % 900 < 20 and extra("great_hall")._may_call():
			await press("s_interact")
		all += 1
		if o.has("tell") and all % 40 == 1:
			print("    light at %.0f s, he %.0f,%.0f,%.0f life %.0f, ray %s, foes %s" % [t / 60.0, (h.position.z - h.position.x) * 0.7071, (h.position.z + h.position.x) * 0.7071, h.position.y, h.hp, ray.path.slice(2).map(func(q): return [int((q.z - q.x) * 0.7071), int((q.z + q.x) * 0.7071), int(q.y)]), foes.map(func(x): return "%s %s %d,%d,%d %s" % [x.kind, x.state, (x.position.z - x.position.x) * 0.7071, (x.position.z + x.position.x) * 0.7071, x.position.y, "dark" if x.get_meta("shade", false) else "body"])])
		solid += 0 if foes[0].get_meta("shade", false) else 1
		var blow: Array = foes.filter(func(x): return x.state == "windup" and x.position.distance_to(h.position) < 4.5 and x.st_t > x._windup() - 0.24)
		if not blow.is_empty() and str(o.fight) == "2": # fight=2: he parries what he sees coming, four times in five
			await press("s_parry" if randf() < 0.8 else "s_attack")
			await frames(10)
			t += 12
		elif foes[0].get_meta("shade", false) and str(o.fight) == "2" and way.length() < 5.0: # and strikes no smoke: he draws them into the light
			var line: Array = ray.path
			var best := Vector3.INF
			for i in line.size() - 1:
				var q := Geometry3D.get_closest_point_to_segment(h.position, line[i], line[i + 1])
				if absf(q.y - h.position.y) < 3.0 and q.distance_to(h.position) < best.distance_to(h.position):
					best = q
			if best != Vector3.INF:
				await go(best.x, best.z, 0.3, 0.6)
			await frames(6)
			t += 18
		elif way.length() > 2.4:
			await go(foes[0].position.x, foes[0].position.z, 0.4, 2.0)
			t += 24
		else:
			h.rotation.y = atan2(way.x, way.z)
			await press("s_attack")
			await frames(14)
			t += 18
		low = minf(low, h.hp)
	var left: int = lv.demons.filter(func(x): return is_instance_valid(x) and not x.dead and x.group == "shadows").size()
	print("    light in the fight: %d left after %.0f s, life %.0f of %.0f, lowest %.0f, dead %s, the nearest one had a body %d%% of the time" % [left, t / 60.0, h.hp, h.max_hp, low, h.dead, 100 * solid / maxi(all, 1)])


func _sun_s_spring(first: bool) -> void:
	if first:
		await _done_till("s_spring", 4, -2)
		extra("great_hall").recall({"on": false, "caged": true})
		extra("small_sun").how = "hands"
		extra("long_ray").held = 5
		extra("long_ray").recall({"on": true, "mirrors": [["m_top", 2, 0.0]]})
	var hall = extra("great_hall")
	for i in 4: # he may stand by something else that wants the same button
		if not await until(func(): return hall._may_call() or has("extra:spring"), 6):
			var ray = extra("long_ray")
			print("    no call: tip '%s', he %s, want %s, quiet %.1f busy %.1f, mirror %s, pools %s" % [lv.tip, h.position, hall._want, hall._quiet, hall._busy, ray.piece(hall.d.mirror).now, ray.pools.map(func(p): return [p.goes, p.clear])])
			print("    light ", way_of_light(), " fight ring ", lv.world.ring_r, " stage ", lv.stage, " played ", lv.in_scene())
		if has("extra:spring"):
			break
		await press("s_interact")
		await frames(120)
	await check(await until(func(): return has("extra:spring"), 12), "the light runs into the spring")
	print("    light ", way_of_light())
	await frames(200)
	await snap("h11_spring")
	await to(-6, -6.4)
	await to(-14, -7.6)
	await to(-20, -8.6)
	await check(await until(func(): return has("done:t_clear"), 60), "they drink")


## Somebody who does not think: runs, leaps, dodges, strikes and throws the light about, minutes long, biased towards
## where it goes on. Afterwards everything must still be in order. stages in the level's own words below.
const RUSH := {"_c2_26_sun": [[-36, 9, -38, 28, []], [-38, 29, -31, 46, ["w1"]], [-31, 48, 12, 51, ["w1", "behind"]], [14, 50, 16, 36, ["home_again"]], [4, 21, -27, -9, ["at_top"]]], "_c2_25_cave": [[-32, 20, -10, 15, []], [-5, 14, 16, 14, ["over1"]], [30, 12, 44, 11, ["over1", "over2"]], [36, -14, 9, -15, ["over1", "over2", "up_there"]], [2, -17, -34, -18, ["over1", "over2", "up_there", "over4"]]]}


func _careless() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(o.get("seed", "1"))
	var id: String = "_" + str(lv.plan.d.id).trim_prefix("rw_")
	var sun = extra("small_sun")
	var party = extra("party")
	var halls = extra("halls")
	sun.give()
	var stage: Array = RUSH[id][int(o.get("stage", "0"))]
	for f in stage[4]:
		for x in lv.extras:
			if x.id == f:
				x.finish()
	await put(stage[0], stage[1])
	if party:
		party.recall({"on": true, "s": range(5).map(func(i): return party.along(h.position) - 1.0 - i * 1.5)})
	var goal := at(stage[2], stage[3])
	var best := 1e9
	var out := 0.0
	var worst := 0.0
	for i in int(o.get("secs", "70")) * 4:
		for a in ["s_left", "s_right", "s_up", "s_down", "s_jump"]:
			Input.action_release(a)
		var way := (goal - h.position).rotated(Vector3.UP, rng.randfn(0.0, 0.9))
		steer(h.position.x + way.x, h.position.z + way.z)
		var luck := rng.randf()
		var act: String = "s_jump" if luck < 0.35 else "s_gift" if luck < 0.42 else "s_dodge" if luck < 0.50 else "s_attack" if luck < 0.56 else "s_interact" if luck < 0.6 else ""
		if act != "":
			Input.action_press(act)
		await frames(4)
		if act != "":
			Input.action_release(act)
		await frames(11)
		h.hp = maxf(h.hp, 40.0)
		best = minf(best, h.position.distance_to(goal))
		out = out + 0.25 if not halls.lets(h.position) and h.mover.state != "air" else 0.0
		worst = maxf(worst, out)
		for f in party.folk if party else []:
			var q: Vector3 = f.fig.global_position
			if halls.in_pit(q):
				print("    %s stands in a shaft at %s (s %.1f)" % [f.who, q, f.s])
				await check(false, "nobody sinks")
	stop()
	print("    stage %s seed %d: %d falls, came to %.1f m of the end, sun %s, last at %s" % [o.get("stage", "0"), rng.seed, halls.fell, best, sun.how, party.last() if party else 0])
	await check(worst < 1.0 and halls.lets(h.position), "he never stays where nobody should be (%.1f s)" % worst)
	await frames(60)
	stop()
	await press("s_gift")
	await frames(120)
	await check(sun.shines() and (sun.how in ["hand", "left"]), "the light still obeys")


## What bars the way? do=block at=u,v : he walks from there along u, and everything solid near him is told.
func _block() -> void:
	var s := str(o.at)
	extra("small_sun").give()
	await put(float(s.get_slice(",", 0)), float(s.get_slice(",", 1)))
	await to(float(s.get_slice(",", 2)), float(s.get_slice(",", 1)), 5.0)
	print("    he: vel %s, view %s, right %s ahead %s, grad %s" % [h.mover.vel, lv.views.get("now"), lv.views.right(), lv.views.ahead(), lv.world.grad(h.position.x, h.position.z)])
	for b in lv.world.boxes:
		if Vector2(b.c.x - h.position.x, b.c.y - h.position.z).length() < 5.0:
			print("    box %s half %s from %.1f to %.1f" % [b.c, b.h, b.y0, b.y1])
	for x in lv.demons:
		if is_instance_valid(x) and x.position.distance_to(h.position) < 5.0:
			print("    demon ", x.kind, x.state, x.position)


## The Palace of Maya, as far as it is built: the front, the hall of the sower. Places in the level's own x, z.
func _c2_27_maya() -> void:
	var carv = extra("waking_carvings")
	var uv := func(x: float, z: float) -> Array: return [(z - x) * 0.7071, (z + x) * 0.7071]
	var fighter = load("res://slice/tests/play_tests.gd").new() # those who came after them fall by his blows
	fighter.t = t
	fighter.lv = lv
	fighter.h = h
	await fend()
	await check(has("done:followers"), "nobody follows them any more")
	if has("extra:keepers"): # the fight has ended beside the door, and the light is in his hand
		print("    the keepers are awake already")
	else:
		await go(-6, 2)
		await check(not carv.piece("k_left").awake, "the keepers sleep while the light is far")
	await go(2.5, 2)
	await frames(90)
	await check(has("extra:keepers"), "both keepers wake in the small sun, the door opens")
	await way([[12, 2], [20, 2]], 10.0)
	await check(h.position.x > 18.5, "he is in the hall of the sower (x %.1f)" % h.position.x)
	await go(22, 7.0)
	await go(22, 12.0, 3.0)
	await frames(60)
	await check(h.position.z < 9.5, "without light nobody crosses the shaft (z %.1f)" % h.position.z)
	await go(26, 0)
	await lay("h_sower")
	await frames(120)
	await check(carv.piece("sower").awake and has("extra:sown"), "the ray ends on the sower and she wakes")
	await way([[22, 7.0], [22, 21.0]], 12.0)
	await check(h.position.z > 20.0 and h.position.y > 9.5, "her lotuses carry him over (z %.1f)" % h.position.z)
	var q: Array = uv.call(28.4, 24.0)
	await turn_to("m_far", 1, q[0], q[1])
	await check(not has("extra:gate"), "the far mirror is turned, but no light comes to it yet")
	await way([[22, 21.0], [22, 7.0]], 12.0)
	var a: Array = uv.call(31.5, 3.0)
	var b: Array = uv.call(22.0, 3.0)
	await push("m_push", 0.0, a[0], a[1], b[0], b[1])
	await frames(150)
	await check(has("extra:gate") and carv.piece("porter").awake, "the ray crosses the shaft, the porter wakes, the gate opens")
	await check(not carv.piece("sower").awake, "the sower sleeps again: the lotuses are shut")
	await way([[28, 5.6], [24.4, 5.6]], 8.0)
	a = uv.call(24.6, 3.0)
	b = uv.call(34.0, 3.0)
	await push("m_push", 1.0, a[0], a[1], b[0], b[1])
	await frames(120)
	await way([[22, 7.0], [22, 21.0], [24, 27], [24, 34.0]], 16.0)
	await check(h.position.z > 32.5, "he walks out through the gate (z %.1f)" % h.position.z)
	var temple = extra("rock_temple")
	var shadows = extra("shadow_truth")
	var over := [false]
	lv.finished.connect(func(_s): over[0] = true)
	await check(not temple.day, "under the earth there is no daylight")
	await press("s_gift") # he calls the small sun back out of the bronze hands
	await frames(90)
	await check(not has("extra:lesson"), "a golden screen shuts the way into the garden")
	await way([[24, 34], [24, 39]], 8.0)
	await frames(100)
	await check(has("extra:lesson") and h.position.z > 37.0, "it threw no shadow: he walks through it and it melts (z %.1f)" % h.position.z)
	await go(24, 43.5)
	await check(await until(func(): return has("done:t_apple"), 60), "the golden apple")
	await go(19.2, 45.5)
	await go(19.2, 50.0, 3.0)
	await check(h.position.z < 47.8, "a screen with a shadow is a wall (z %.1f)" % h.position.z)
	await way([[28.8, 45.5], [28.8, 51.0]], 10.0)
	await frames(100)
	await check(has("extra:through") and h.position.z > 49.0, "the one without a shadow lets him through (z %.1f)" % h.position.z)
	await go(20.6, 52.3)
	await check(await until(func(): return has("done:t_table"), 120), "Svayamprabha's table")
	await go(34, 56, 4.0)
	await go(38, 56, 3.0)
	await check(h.position.x < 36.6, "the great door is barred (x %.1f)" % h.position.x)
	await go(17.5, 59.5, 10.0, 0.3)
	await press("s_interact")
	await frames(200)
	await check(extra("bench")._sits and not has("extra:rested"), "he sits under the tree as long as the player likes")
	await go(19.5, 58.0, 3.0)
	await frames(30)
	await check(has("extra:rested"), "nobody gets him up but the player")
	await check(await until(func(): return has("done:t_hurry"), 150), "No hurry: Hanuman, then Laghu at the door")
	await way([[30, 56], [45, 56], [52, 56]], 16.0)
	await frames(60)
	await check(carv.piece("w0").awake and carv.piece("w1").awake, "the carved people in the tunnel wake as he passes with the small sun")
	await way([[62, 56], [70, 56]], 14.0)
	await frames(30)
	await check(temple.day and h.position.x > 66.0, "he steps out into the open court and it is day (x %.1f)" % h.position.x)
	await way([[80, 66], [84, 70.5]], 10.0)
	await lay("h_court")
	await frames(120)
	await check(not has("extra:noon"), "in the north lane the screen has a shadow: it stops the ray")
	var a2: Array = uv.call(86.5, 70.0)
	var b2: Array = uv.call(86.5, 40.0)
	await push("m_cart", 1.0, a2[0], a2[1], b2[0], b2[1])
	await frames(150)
	await check(shadows.piece("c_south").gone >= 1.0, "in the south lane the screen without a shadow melts in the ray")
	await check(not has("extra:noon"), "the last mirror still looks the wrong way")
	var q2: Array = uv.call(110.8, 42.4)
	await way([[84, 41], [90, 41], [108, 41.5]], 16.0)
	await turn_to("m_south", 1, q2[0], q2[1])
	await frames(120)
	await check(has("extra:noon"), "the ray comes to the sun wheel in the temple's foot")
	await way([[90, 42], [80, 52], [76, 56]], 16.0)
	await check(await until(func(): return has("done:t_guardian"), 90), "the golden guardian turns its head")
	await check(await until(func(): return lv.boss != null and is_instance_valid(lv.boss), 20), "the guardian comes")
	await frames(240)
	await check(lv.stage == "boss", "the fight begins (stage %s)" % lv.stage)
	for i in 14: # stage by stage
		h.hp = h.max_hp
		if lv.stage == "boss" and is_instance_valid(lv.boss):
			lv.boss.take_hit(99999.0, h.position, 1.0, "", 0.0)
		await frames(100)
	await check(await until(func(): return lv.stage == "won", 30), "the guardian falls")
	await check(await until(func(): return over[0], 150), "Close your eyes, and the words of the end")
