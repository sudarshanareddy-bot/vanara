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


## Straight there, as a player holds the stick. True: he arrived.
func go(x: float, z: float, secs := 8.0, near := 0.6, jumping := false) -> bool:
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
	await check(await until(func(): return sun.how == "hand", 6), "the sun gives him its light")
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
	for x in lv.demons: # a player has fought them by now
		if is_instance_valid(x) and not x.dead and x.group != "hall":
			x.die(Vector3.UP)
	await to(-40, -18)
	await snap("c08_low")
	await to(-49, -18)
	await _hall()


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
	for k in 40:
		for x in lv.demons:
			if is_instance_valid(x) and not x.dead and x.position.distance_to(at(-65, -18)) < 18:
				x.die(Vector3.UP)
				break
		await frames(20)
	for x in lv.demons:
		if is_instance_valid(x) and x.group == "hall":
			print("    left: %s %s dead %s at %s, he at %s, now %s" % [x.kind, x.state, x.dead, x.position, h.position, lv.missions.map(func(m): return [m.id, m.get("state")])])
	await to(-65, -18)
	await check(await until(func(): return has("done:hall"), 15), "the long hall is free")
	await to(-79, -18)
	await snap("c10_gold")
	await to(-90, -18)
	await check(await until(func(): return has("done:gold"), 10), "the golden light")
	await check(h.hp > 0.0, "%d falls, %.0f life left" % [halls.fell, h.hp])


## Somebody who does not think: runs, leaps, dodges, strikes and throws the light about, minutes long, biased towards
## where it goes on. Afterwards everything must still be in order. stages in the level's own words below.
const RUSH := {"_c2_25_cave": [[-32, 20, -10, 15, []], [-5, 14, 16, 14, ["over1"]], [30, 12, 44, 11, ["over1", "over2"]], [36, -14, 9, -15, ["over1", "over2", "up_there"]], [2, -17, -34, -18, ["over1", "over2", "up_there", "over4"]]]}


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
