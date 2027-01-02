extends RefCounted
## A robot that plays any level from its first step to its last, whatever the
## steps are (part=walk level=<id>). It walks where a way on foot leads, presses
## the real buttons, and cannot be hurt. What it proves: that every step can be
## finished and leads to the next, and that the level ends. It does not judge
## how hard or how pretty the level is.

const OWN := {"rw_sleeping_asura": "asura_tests", "rw_stealer_of_faces": "faces_tests"} ## levels that a robot of their own plays from end to end

var t: Node
var lv: SliceLevel
var h: SliceHero
var _carried := 0
var walker: Variant ## the honest robot, when it plays with the hands of a level's own robot (slice/tests/robots): it walks, fights and is never set down
var patience := 200.0 ## seconds for one step
var _doing: SliceTask ## honest: the step he is at
var honest := false ## tests/honest_tests.gd: nothing is made easier
var _afresh := false ## a fight or a fall lies between: the way is measured anew
var _far := {}
var _shots := false
var _film := PackedStringArray()
var _every := 30
var _rolling := false
var _shot_n := 0
var _shot_for := ""
var _shot_at := 0.0
var _many := 3
var _way := "" ## fights in one of the three ways
var _player: RefCounted


var _signs: RefCounted ## does every step end where its sign stands?


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	h.max_hp = 99999.0
	h.hp = 99999.0
	lv.using_pad = true # he strikes where he looks, not where the mouse lies
	_shots = "shots" in OS.get_cmdline_user_args()
	if _shots: # drawing only what is kept saves most of the time
		DirAccess.make_dir_recursive_absolute("res://shots/walk")
		_small(true)
	for a in OS.get_cmdline_user_args(): # film=foot,seize every=30: these steps are played and photographed all the way, the others passed over
		if a.begins_with("film="):
			_film = a.substr(5).split(",")
		elif a.begins_with("every="):
			_every = int(a.substr(6))
		elif a.begins_with("way="):
			_way = a.substr(4)
		elif a.begins_with("many="):
			_many = int(a.substr(5))
	if _way != "":
		var line: Array = {"veera": ["v_whirl", "v_shock", "v_answer"], "dhanvin": ["d_release", "d_three", "d_room"], "bhakta": ["b_lights", "b_gather", "b_answer"]}[_way]
		lv.styles.d.known = line.slice(0, _many)
	if not _film.is_empty():
		DirAccess.make_dir_recursive_absolute("res://shots/walk")
		_reel()
	for x in lv.extras: # what trees are for, tests/hill_tests.gd tries
		if "asleep" in x:
			x.asleep = true
	if OWN.has(lv.plan.id): # its puzzles and its boss need hands that know them
		var own: Variant = load("res://slice/tests/%s.gd" % OWN[lv.plan.id]).new()
		own.t = t
		own.lv = lv
		own.h = h
		await own.whole()
		return
	var earns := "earn" in OS.get_cmdline_user_args() # what this level really gives: devotion, lessons, powers
	if earns:
		lv.progress.keeps = true
		lv.progress.going = true
		lv.devotion.d = SliceDevotion.SHAPE.duplicate(true)
		lv.styles.d = SliceStyles.SHAPE.duplicate(true)
	_watch_curtain()
	_signs = load("res://slice/tests/mark_tests.gd").new()
	_signs.watch(t, lv)
	await _from()
	var turns := 0
	while turns < 60 and lv.stage in ["roam", "boss"]:
		turns += 1
		if lv.stage == "boss": # he came by himself, while the robot still stood in his court
			await _boss()
			if not "boss" in lv.camps_broken:
				break
			continue
		var m := _next()
		if m == null and lv.plan.boss.has("when") and not "boss" in lv.camps_broken: # a boss in the middle of the level
			await _boss()
			if not "boss" in lv.camps_broken:
				break
			continue
		if m == null:
			break
		var began := lv.elapsed
		await _do(m)
		_stop()
		for a in ["s_interact", "s_attack", "s_gift", "s_jump"]:
			if InputMap.has_action(a):
				Input.action_release(a)
		t._check(m.done, "%s: step \"%s\" (%s) can be done (%.0f s)" % [lv.plan.id, m.id, m.d.type, lv.elapsed - began])
		if not m.done:
			print("  he stands at %s, entered: %s, left: %s" % [h.position.snappedf(0.1), m.entered, m.foes().filter(func(q): return is_instance_valid(q) and not q.dead).map(func(q): return [q.kind, q.position.snappedf(0.1)]) if m.has_method("foes") else ""])
			print("    he is at %s, step at %s, talk %s, hero input %s, mover %s" % [h.position, m.d.area, lv.story.talk.get("id", "-"), h.input_enabled, h.mover.state])
			_skip("%s: could not be done, passed over" % m.id)
			m.entered = true
			m._finish()
		await t._frames(20)
	if not lv.plan.boss.is_empty() and not lv.plan.boss.has("when") and not "boss" in lv.camps_broken and lv.stage != "won": # not twice
		await _boss()
	for i in 900:
		if lv.stage == "won":
			break
		if not lv.story.talk.is_empty():
			await _press("s_interact")
		await t._frames(2)
	if _shots and "map" in OS.get_cmdline_user_args():
		t.main.menu.chart(t.main.menu.pause)
		await t._frames(10)
		await _shoot("map")
		t.main.menu.close()
	await _shoot("end")
	t._check(lv.stage == "won", "%s ends" % lv.plan.id)
	t._check(_dark_most < 1.5, "the picture is never left black (longest %.1f s%s)" % [_dark_most, ", " + _dark_at if _dark_most > 0.5 else ""])
	if earns:
		await t._frames(40)
		print("EARN %s: %d points of devotion, powers %s, deeds %d; %d for lessons from %s" % [lv.plan.id, lv.devotion.d.points, lv.devotion.d.powers, lv.devotion.d.deeds.size(), lv.styles.d.points, lv.styles.d.feats])
	print("  %s: %.0f s of play for the robot, set down %d times where he could not walk" % [lv.plan.id, lv.elapsed, _carried])


var _dark_most := 0.0
var _dark_at := ""


## A closed picture that nobody opens again: the longest while it was black, and during which step.
func _watch_curtain() -> void:
	var dark := 0.0
	while is_instance_valid(lv) and lv.stage in ["roam", "boss"]:
		await t.get_tree().process_frame
		if not is_instance_valid(lv) or not lv.stage in ["roam", "boss"]:
			return
		dark = dark + lv.get_process_delta_time() / maxf(Engine.time_scale, 0.01) if lv.hud.fade.color.a > 0.95 else 0.0
		if dark > _dark_most:
			_dark_most = dark
			_dark_at = "step %s, scene %s" % [_next().id if _next() else "-", lv.in_scene()]
func _from() -> void:
	for a in OS.get_cmdline_user_args(): # from=reef: everything before that step counts as done (EXTRA="--blocky old-world from=reef" tools/check.sh walk:<level>)
		if a.begins_with("from="):
			while _next() and _next().id != a.substr(5):
				var q := _next()
				q.entered = true
				q._finish()
				await t._frames(10)
			var to: SliceTask = _next()
			if to:
				await _put(to._at(to.d.entry if to.d.entry != null else to.d.area))


## A scene waits for the player: he does what it says ("waits": hold a button, or walk; a word to choose; a button to press).
func _his_part() -> void:
	var s: SliceScene = lv.played
	if not is_instance_valid(s) or s._i < 0 or s._i >= s.d.shots.size():
		return
	var w: Variant = s.d.shots[s._i].get("waits")
	if w is Dictionary:
		var b := "s_interact" if w.has("hold") else "s_up"
		var now := s._i
		_key(b, true)
		for i in 60: # kept down as long as this picture lasts: let go in between, a held button never fills
			await t._frames(20)
			if not is_instance_valid(s) or s._i != now:
				break
		_key(b, false)
	else:
		if "pics" in OS.get_cmdline_user_args(): # who photographs a scene lets every picture last
			return
		await _press("s_interact")


## What this robot did not do with its hands, so that nobody takes it for proven: grep "SKIP" in the log.
func _skip(what: String) -> void:
	if walker:
		walker._skip(what)
		return
	print("    SKIP ", what)


func _next() -> SliceTask:
	for m in lv.missions:
		if m.d.main and not m.done and not m.waits():
			return m
	return null


## Extras that this robot can play as a player does. true: it has done so.
func _plays(x: SliceExtra) -> bool:
	match x.d.do:
		"stones":
			var q := preload("res://slice/tests/stones_tests.gd").new()
			q.t = t
			q.lv = lv
			q.h = h
			q.g = lv.gifts
			q.oc = SliceOcean.of(lv)
			for i in 600: # what was torn out comes home first
				if x.stones.all(func(s): return s.go.is_empty()):
					break
				await t._frames(1)
			for w in q.SOLVED[x.id]:
				await q._push(x, w)
		"quarry":
			if x.d.part == "heart":
				for i in 40:
					if x.on:
						break
					await _go(x.position + Vector3(-3.6, 0, -1.8), 0.6)
					_steer(x.position)
					await t._frames(4)
					_stop()
					await _press("s_attack")
					await t._frames(30)
			for i in 12:
				if x.on or x.d.part == "heart":
					break
				for p in x._parts:
					if not p.up and not x.on:
						await _go(p.n.global_position, 2.3)
						await _press("s_interact")
						await t._frames(100)
			await t._frames(200)
		"slow_walk":
			for i in 60:
				if x.on:
					break
				if is_instance_valid(x.fig):
					await _go(x.fig.position + Vector3(-1.4, 0, 0.6), 0.5)
				await t._frames(40)
		"bird_posts": # with his feet and one button, as the screen says it
			for i in 90:
				if x.on:
					break
				if x.fly >= 0.0 or x._grab >= 0.0:
					await t._frames(20)
					continue
				var to: int = x.next_place()
				var p: Vector3 = lv.ground(x.d.places[to if to >= 0 else x.at].at)
				await _go(p + (h.position - p).slide(Vector3.UP).normalized() * 2.0, 0.6)
				if to < 0 or x.next_place() == to:
					await _press("s_interact")
				await t._frames(30)
			print("  the bird flew %d times" % x.flights)
		"shared_prayer":
			await _go(lv.ground(x.d.at), 0.5)
			_stop()
			Input.action_press("s_interact")
			for i in 1300:
				if x.on:
					break
				await t._frames(1)
			Input.action_release("s_interact")
		"clear_beach":
			var caught := 0
			for i in 900:
				if x.on:
					break
				if x.all_in():
					await _go(lv.ground(x.d.raise), 0.8)
					await _press("s_interact")
				elif x.got:
					await _go(lv.ground(x.d.at), 5.0)
				elif x.phase in ["out", "dry"] and (x.phase == "out" or x.left > 13.0) or h.position.z > 40.0:
					var g: Dictionary = x.d.groups[x.step]
					await _go(lv.ground(g.at) + Vector3(0, 0, -3.4), 0.7)
					await _press("s_interact")
				if x._swept:
					caught += 1
					while x._swept:
						await t._frames(4)
				await t._frames(10)
			print("  the sea caught him %d times, %d groups are safe" % [caught, x.step])
		"long_road":
			for z in range(int(x.d.from) + 6, int(x.d.to) - 3, 4):
				await _go(Vector3(x.d.x, h.position.y, z), 0.8)
		_:
			return false
	await t._frames(120)
	t._check(x.on, "%s: played to its end by the robot" % x.id)
	return true


## With "shots": a picture of each step a moment after it began, and of the boss now and then.
func _shoot(what: String) -> void:
	if not _shots:
		return
	_small(false)
	lv.hud.story_box.visible = false
	lv.hud.visible = not lv.story.talk.is_empty() or what == "map"
	for i in 3:
		var ms := Time.get_ticks_msec()
		await RenderingServer.frame_post_draw
		print("      drawn in %.1f s" % ((Time.get_ticks_msec() - ms) / 1000.0))
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/walk/%s_%02d_%s.jpg" % [lv.plan.id, _shot_n, what], 0.85)
	_small(true)
	lv.hud.visible = true
	_shot_n += 1


func _reel() -> void:
	while is_instance_valid(lv):
		RenderingServer.render_loop_enabled = false # only what is kept is drawn; needs --fixed-fps
		await t._frames(_every)
		if _rolling:
			_small(false)
			RenderingServer.render_loop_enabled = true
			for i in 3:
				await RenderingServer.frame_post_draw
			t.get_viewport().get_texture().get_image().save_jpg("res://shots/walk/%s_%s_%03d.jpg" % [lv.plan.id, _film[0], _shot_n], 0.85)
			_shot_n += 1
			RenderingServer.render_loop_enabled = false # with --fixed-fps
			_small(true)


## Between two pictures hardly anything is drawn.
func _small(yes: bool) -> void:
	t.get_viewport().disable_3d = yes


# ------------------------------------------------------------------ hands and feet
func _stop() -> void:
	for a in ["s_left", "s_right", "s_up", "s_down"]:
		Input.action_release(a)


func _press(a: String, long := 3) -> void:
	Input.action_press(a)
	await t._frames(long)
	Input.action_release(a)
	await t._frames(3)


## With the powers of a level of one's own the button only begins the aiming, and a blow lets it go.
func _gift() -> void:
	await _press("s_gift", 2)
	if lv.gifts is SlicePowers and lv.gifts.aim.on:
		await _press("s_attack", 2)


func _steer(p: Vector3) -> void:
	var v := (p - h.position) * Vector3(1, 0, 1)
	var dir := v.normalized() # in the meaning the keys have at this moment (camera areas turn them)
	var right := dir.dot(lv.views.right())
	var up := dir.dot(lv.views.ahead())
	_stop()
	if v.length() > 0.3:
		Input.action_press("s_right" if right > 0 else "s_left", absf(right))
		Input.action_press("s_up" if up > 0 else "s_down", absf(up))


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _go(p: Vector3, near := 1.2) -> void:
	if walker:
		await walker._go(p, near)
		return
	var best := INF
	var still := 0
	var leaps := 0
	while _flat(p, h.position) > near:
		if honest and (lv.in_scene() or _doing and _doing.done): # a scene began on his way: it plays, and what he went for is over
			_stop()
			if _doing and _doing.done:
				return
			await t._frames(6)
			await _his_part() # a picture may wait for his button
			best = INF
			still = 0
			continue
		if honest and _there(p):
			break
		var to := p
		if not lv.world.open_way(h.position, p):
			for q in lv.world.way(h.position, p):
				to = q
				if _flat(q, h.position) > 1.0:
					break
		_steer(to)
		await _slay()
		await _talk_on()
		while lv.in_scene() and "pics" in OS.get_cmdline_user_args(): # it has begun on the way: his leaps would skip its pictures
			await t._frames(6)
		await t._frames(3)
		if _afresh:
			_afresh = false
			best = INF
			still = 0
			leaps = 0
			continue
		var far := _flat(p, h.position)
		if far < best - 0.3:
			best = far
			still = 0
		else:
			still += 1
		if still in [18, 32, 46, 60] and "s_jump" in InputMap.get_actions(): # no way on foot: he leaps and climbs, as a player would
			if await _leap_over(p, [0.0, 0.5, -0.5, 0.0][[18, 32, 46, 60].find(still)]):
				leaps += 1
				if leaps < 8: # up and down the same rock for ever leads nowhere
					best = INF
					still = 0
					continue
				still = 61
		if still > 60:
			_carried += 1
			_skip("set down at %s (was at %s, %s)" % [p, h.position, h.mover.state])
			await _put(p)
			break
	_stop()


## The honest robot: the step has begun although he does not stand in its very middle.
func _there(_p: Vector3) -> bool:
	return false


## Straight at it with a double leap, up any wall that stands there: true if he stands nearer to it afterwards, or higher.
func _leap_over(p: Vector3, aside := 0.0) -> bool:
	var from := h.position
	var way := ((p - from) * Vector3(1, 0, 1)).rotated(Vector3.UP, aside)
	var to := from + way
	var leaps := 0
	for i in 300:
		_steer(to if aside != 0.0 and i < 60 else p)
		if h.mover.grounded() and i > 12 and (h.position.distance_to(from) > 1.5 or leaps > 1):
			break
		if h.mover.grounded() and leaps == 0 or leaps == 1 and h.mover.vel.y < 1.5 and not h.mover.grounded() and h.mover.state != "wall":
			leaps += 1
			await _press("s_jump", 10)
		await t._frames(2)
	_stop()
	await t._frames(10)
	return _flat(p, h.position) < _flat(p, from) - 0.6 or h.position.y > from.y + 1.0 and h.position.y < p.y + 6.0 and _flat(p, h.position) < _flat(p, from) + 1.0


func _put(p: Vector3) -> void:
	if walker:
		await walker._put(p)
		return
	_stop()
	h.position = lv.world.collide(lv.ground([p.x, p.z]), 0.5).p
	if h.position.y < SliceCountry.WATER: # a bridge stands here
		h.position.y = lv.world.floor_at(h.position + Vector3(0, 12, 0), 0.0, false).y
	h.mover.place(h.position)
	await t._frames(3)


func _talk_on() -> void:
	while not lv.story.talk.is_empty():
		_stop()
		if lv.in_scene() and "pics" in OS.get_cmdline_user_args(): # a press would skip a picture of the scene
			await t._frames(6)
			continue
		await _press("s_interact")
		await t._frames(2)


func _slay() -> void:
	if walker:
		await walker._slay()
		return
	if _way != "":
		await _in_his_way(lv.demons.filter(func(f): return is_instance_valid(f) and not f.dead and f != lv.boss and f.visible and f.position.distance_to(h.position) < 16.0 and absf(f.position.y - h.position.y) < 4.0))
	for f in lv.demons:
		if is_instance_valid(f) and not f.dead and f != lv.boss and f.position.distance_to(h.position) < 16.0:
			if "shield_left" in f: # one blow is no way through a shield, and this is not about the fight
				f.shield_left = 0
			f.take_hit(99999.0, h.position)


## With the word "fair" he fights them with the real buttons (for looks and balance).
func _fair(some: Array) -> bool:
	if _way != "":
		return await _in_his_way(some)
	if not "fair" in OS.get_cmdline_user_args():
		return false
	var foe: SliceDemon = null
	for f in some:
		if is_instance_valid(f) and not f.dead and (foe == null or f.position.distance_to(h.position) < foe.position.distance_to(h.position)):
			foe = f
	h.hp = maxf(h.hp, 30.0)
	if foe == null:
		return false
	_steer(foe.position)
	if foe.position.distance_to(h.position) < 2.4:
		await _press("s_attack")
	await t._frames(2)
	return true


## way=veera|dhanvin|bhakta [many=3]: every fight of the level in one of the three ways, with his real health.
func _in_his_way(some: Array) -> bool:
	var left := func(): return some.filter(func(f): return is_instance_valid(f) and not f.dead)
	if left.call().is_empty():
		return false
	if _player == null:
		_player = load("res://slice/tests/styles_player.gd").new()
		_player.lv = lv
		_player.h = h
		if not lv.bag.made("bow"):
			lv.bag.d.made.append("bow")
			lv.bag.arm()
	h.equip({"veera": "gada", "dhanvin": "bow", "bhakta": "gada"}[_way])
	h.max_hp = 100.0
	h.hp = 100.0
	_player.back = h.position
	var from: int = left.call().size()
	var began := lv.elapsed
	var falls := 0
	var step := 0
	while not left.call().is_empty() and lv.elapsed - began < 120.0:
		await t.get_tree().process_frame
		step += 1
		_player.play(_way, step)
		if h.hp < 8.0: # he would have fallen: counted, and on he goes
			falls += 1
			h.hp = 100.0
	_player.rest()
	print("WAY %s: %d enemies, %.0f s, fell %d times, health %d, %d left %s" % [_way, from, lv.elapsed - began, falls, h.hp, left.call().size(), left.call().map(func(f): return [f.kind, f.state, snappedf(f.position.distance_to(h.position), 0.1)])])
	h.max_hp = 99999.0
	h.hp = 99999.0
	return false # whoever is left the robot takes away


func _slay_all(some: Array) -> void:
	if walker:
		await walker._slay_all(some)
		return
	if _way != "" and some.any(func(f): return is_instance_valid(f) and not f.dead):
		print("WAY %s: %d taken away by the robot: %s" % [_way, some.filter(func(f): return is_instance_valid(f) and not f.dead).size(), some.filter(func(f): return is_instance_valid(f) and not f.dead).map(func(f): return [f.kind, f.state, snappedf(f.position.distance_to(h.position), 0.1)])])
	for f in some:
		if is_instance_valid(f) and not f.dead:
			if absf(f.position.y - h.position.y) > 4.0 and not _far.has(f):
				_far[f] = true
				_skip("a %s killed from %.0f m away, %.1f m higher or lower: can he get there?" % [f.kind, _flat(f.position, h.position), f.position.y - h.position.y])
			if "shield_left" in f: # as in _slay()
				f.shield_left = 0
			f.take_hit(99999.0, h.position)
			if not f.dead: # a shield turns it: then from behind
				f.take_hit(99999.0, f.position * 2.0 - h.position)


# ------------------------------------------------------------------ the steps
func _do(m: SliceTask) -> void:
	var limit := lv.elapsed + patience
	_rolling = m.id in _film
	if not _film.is_empty() and not _rolling:
		m.entered = true
		if m.d.type == "talk" and m.d.say != "":
			lv.story.said.append(m.d.say)
		if m is SliceSceneStep:
			m.reset()
		for x in lv.extras:
			if m.id in x.d.get("opens", []):
				x.on = true
		m.done = true
		for x in lv.extras:
			if m.id in x.d.opens and not x.on:
				x.solved()
				x.on = true
		return
	if _rolling:
		await _put(m._at(m.d.entry))
		for x in lv.extras:
			x.again()
		await t._frames(40)
		lv.snap_camera()
	elif _shots:
		if "skip" in OS.get_cmdline_user_args():
			await _put(m._at(m.d.entry))
			lv.snap_camera()
		else:
			await _go(m._at(m.d.entry), 5.0)
		await t._frames(24)
		if m.d.type == "talk" and m.d.say != "" and not m.goals().is_empty():
			await _go(m.goals()[0], 1.8)
			for i in 20:
				if not lv.story.talk.is_empty() or m.done:
					break
				await _press("s_interact")
			await t._frames(40)
		await _shoot(m.id)
		if "skip" in OS.get_cmdline_user_args(): # only to look at the places
			m.entered = true
			if m.d.type == "gift":
				m.pray()
			elif m.d.type == "talk" and m.d.say != "":
				while not lv.story.talk.is_empty():
					lv.story._finish()
					await t._frames(2)
				if not m.d.say in lv.story.said:
					lv.story.said.append(m.d.say)
				await t._frames(4)
			else:
				await _slay_all(m.foes())
				m._finish()
			return
	for x in lv.extras: # a mechanic of one level may know how its own riddle is solved
		if x.has_method("robot") and await x.robot(self, m):
			return
	match m.d.type:
		"reach":
			await _go(m._at(m.d.area))
			if m.d.up > 0.0 or m.d.high > 0.0: # climbing is tested in part=moves; here: is there something that high?
				var best := -INF
				for i in 200:
					var p := m._at(m.d.area) + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * float(m.d.area[2])
					if m.area_dist(p) > 0.0:
						continue
					var y: float = lv.world.floor_at(p + Vector3(0, 60, 0), 0.0, false).y
					if y > best:
						best = y
						h.position = Vector3(p.x, y, p.z)
				var top := h.position
				h.position = h.mover.pos
				for i in 12: # with his own hands and feet first
					if m.done or h.position.y > top.y - 1.0:
						break
					await _leap_over(top, [0.0, 0.4, -0.4, 0.9, -0.9][i % 5])
				if not m.done and h.position.y < top.y - 1.0:
					_skip("%s: set on top, at height %.1f" % [m.id, top.y])
					h.position = top
				h.mover.place(h.position)
				h.mover.pos = h.position
			await t._frames(20)
		"solve": # puzzles have robots of their own (well, hill, twin, ...); here only: does the way go on once it is solved?
			var own := "res://slice/tests/robots/%s.gd" % lv.plan.id # this level's own robot knows the way
			if ResourceLoader.exists(own) and get("hands") == null and not (load(own) as GDScript).get_script_constant_map().has("STEPS"): # those with STEPS are the honest robot's
				var knows: Variant = await load(own).new().solve(self, m) # false: not this one
				if m.done:
					return
				if not knows is bool or knows:
					t._check(false, "%s: played by its own robot" % m.id)
			await _go(m._at(m.d.entry if m.d.entry != null else m.d.area), 2.0)
			for x in lv.extras:
				if m.id in x.d.opens and not x.on and await _plays(x):
					continue
				if m.id in x.d.opens and not x.on:
					_skip("%s: %s (%s) counts as solved, nobody pressed anything" % [m.id, x.id, x.d.do])
					x.recall({"on": true, "s": x.d.ends, "free": true} if x.d.do == "river_boat" and m.id == "landing" else {"on": true}) # the boat lies where the step ends, else she would fetch him back to the start
					x.on = true
			await t._frames(30)
		"talk":
			if m.d.say != "":
				var g := m.goals()
				await _go(g[0] if not g.is_empty() else m._at(m.d.area), 1.8)
				while not m.done and lv.elapsed < limit:
					g = m.goals()
					if not g.is_empty() and _flat(g[0], h.position) > 2.4 and lv.story.talk.is_empty():
						await _go(g[0], 1.8)
					await _press("s_interact")
			else:
				await _go(m._at(m.d.area))
				while not m.done and lv.elapsed < limit:
					await t._frames(5)
		"gift":
			await _go(m._at(m.d.area), 1.9)
			Input.action_press("s_interact")
			var foe: SliceDemon = null
			var hp := -1.0
			var hurt := 0.0
			var drops := false
			while not m.done and lv.elapsed < limit:
				await t._frames(3)
				if foe == null and (m._hold > 1.5 or lv.in_scene()): # one who has crept up strikes at him while he prays
					var by := h.position + Vector3(1.6, 0, 0)
					foe = lv._spawn("grunt", lv.ground([by.x, by.z]), "extra", false)
					foe.set_meta("by_test", true)
					foe.visible = true
					foe.rouse(false)
					foe.cd = 0.0
					lv._drop_orb(h.position + Vector3(4.0, 0, 0))
				if lv.in_scene():
					if hp >= 0.0:
						hurt = maxf(hurt, hp - h.hp)
						drops = drops or lv.orbs.any(func(o): return is_instance_valid(o) and o.visible)
					hp = h.hp
			t._check(foe != null and hurt <= 0.0 and foe.telegraph == null and not foe.state in ["windup", "strike"], "%s: nobody strikes him while he prays at \"%s\" (picture's faults %.1f)" % [lv.plan.d.id, m.id, m._worst])
			if is_instance_valid(foe):
				await t._frames(3)
				t._check(not drops and lv.orbs.any(func(o): return is_instance_valid(o) and o.visible), "drops of life are out of the picture, and back afterwards")
				t._check(foe.visible and foe.process_mode != Node.PROCESS_MODE_DISABLED, "and whoever stood by is awake again")
				foe.queue_free()
				lv.demons.erase(foe)
		"fight", "sneak":
			await _go(m._at(m.d.entry))
			while not m.done and lv.elapsed < limit:
				if await _fair(m.foes()):
					continue
				await _slay_all(m.foes())
				await t._frames(5)
				if m is SliceMission and not m.goals().is_empty():
					await _go(m.goals()[0], 1.2)
					Input.action_press("s_interact")
					await t._frames(75)
					Input.action_release("s_interact")
		"marks":
			await _marks(m, limit)
		"chase":
			await _go(m._at(m.d.at), 4.0)
			var stood := lv.elapsed
			var stood_at := h.position
			while not m.done and lv.elapsed < limit:
				if h.position.distance_to(stood_at) > 1.0:
					stood_at = h.position
					stood = lv.elapsed
				elif honest and lv.elapsed - stood > 2.0 and is_instance_valid(m.runner): # he hangs under an eave: off it, and over
					stood = lv.elapsed
					await _leap_over(m.runner.position, randf_range(-1.2, 1.2))
				if is_instance_valid(m.runner) and not m.runner.dead:
					_steer(m.runner.position)
					if m.d.bird and lv.elapsed < limit - 60.0: # he flies: the robot leaps at him, as a player does
						if m._on and (m.runner.position - h.position).slide(Vector3.UP).length() < 2.4:
							if m.runner.position.y - h.position.y > 1.6 and h.mover.state == "ground":
								await _press("s_jump")
								await t._frames(7)
							await _press("s_attack")
					elif m.runner.position.distance_to(h.position) < 2.6 and m._on:
						if honest:
							await _press("s_attack")
						else:
							m.runner.take_hit(20.0, h.position)
						await t._frames(20)
				await _slay_all(m._helpers)
				await t._frames(2)
		"escort":
			await _go(m._at(m.d.at), 1.8)
			while not m._going and lv.elapsed < limit:
				if m.who and _flat(m.who.position, h.position) > 2.0:
					await _go(m.who.position, 1.5)
				await _press("s_interact")
			var leg_at := lv.elapsed
			var leg := -1
			while not m.done and lv.elapsed < limit:
				if await _fair(m._all):
					leg_at = lv.elapsed
					continue
				await _slay_all(m._all)
				if m._leg != leg:
					leg = m._leg
					leg_at = lv.elapsed
				if lv.elapsed - leg_at > 25.0:
					print("    stuck on the way: point %d of %d, at %s, wants %s" % [m._leg, m.d.path.size(), m.who.position, m.d.path[mini(m._leg, m.d.path.size() - 1)]])
					return
				if m.d.rides and m._leg < m.d.path.size():
					await _go(m._at(m.d.path[m._leg]), 3.0)
				elif m.who and is_instance_valid(m.who) and _flat(m.who.position, h.position) > 4.0:
					await _go(m.who.position, 3.0)
				_stop()
				await t._frames(3)
		"defend":
			await _go(m.ward.position, 2.0)
			while not m.done and lv.elapsed < limit:
				if not m.on():
					await _press("s_interact")
				if await _fair(m._all):
					continue
				await _slay_all(m._all)
				await t._frames(8)
		"carry":
			await _carry(m, limit)
		"alike":
			await _go(m._at(m.d.area))
			if DisplayServer.get_name() != "headless": # in a film he looks at them first, until the hint comes
				await t._frames(260)
			while not m.done and lv.elapsed < limit:
				for f in m._figs:
					if f.real:
						await _go(f.at, 1.4)
						break
				Input.action_press("s_interact")
				await t._frames(60)
				Input.action_release("s_interact")
				await t._frames(20)
		"line":
			await _go(m._at(m.d.entry))
			while not m.done and lv.elapsed < limit:
				await _go(m._place(m.front), 5.0)
				await _slay_all(m._foes)
				await t._frames(10)
		"stand":
			await _go(m._at(m.d.area))
			while not m.done and lv.elapsed < limit:
				if not m._on:
					await _press("s_interact")
				if m._man and m._t < 0.4:
					Input.action_press("s_interact")
				else:
					Input.action_release("s_interact")
				await t._frames(2)
		"foot":
			await _go(m._at(m.d.area))
			while not m.done and lv.elapsed < limit:
				if not m._on:
					await _press("s_interact")
				_key("s_interact", m.heaving or m.d.still)
				await t._frames(2)
			Input.action_release("s_interact")
		"scene":
			var eye: Variant = load("res://slice/tests/robots/home_robot.gd").new() # held, or it is gone before its first picture
			if "pics" in OS.get_cmdline_user_args():
				eye.watch(self, m) # beside the way there: the scene begins at the edge of its place
			await _go(m._at(m.d.area), 2.0)
			while not m.done and lv.elapsed < limit:
				await t._frames(20)
				if m._scene:
					await _his_part()
		"seized":
			while not m.done and lv.elapsed < limit:
				await t._frames(20)
				await _press("s_jump")
		"bout":
			await (load("res://slice/tests/bout_robot.gd").new()).play(self, m, limit)
		"remedy":
			await _go(m._at(m.d.area), 2.0)
			while not m.done and lv.elapsed < limit:
				var g := m.goals()
				if g.is_empty():
					break
				var plants: bool = not m._ground_up and not m.missing().is_empty()
				await _go(g[0], 1.9 if not plants else 1.6)
				if plants:
					h.facing = atan2(g[0].x - h.position.x, g[0].z - h.position.z)
					await _press("s_interact")
					await t._frames(70)
				else:
					Input.action_press("s_interact")
					var from: float = lv.elapsed
					while lv.elapsed - from < 2.6: # seconds, whatever the picture rate: grinding takes 2.2
						await t._frames(1)
					Input.action_release("s_interact")
					await t._frames(4)
		"span":
			await _span(m)
		"surge":
			await _go(m._at(m.d.entry), 1.5)
			while not m.done and lv.elapsed < limit:
				var open: float = lv.sea.gap(4.0)
				if h.mover.grounded() and open < 1.0 and (lv.sea.lane.is_empty() or lv.sea.lane.age > 1.0) and not m.arm(m._metre(h.position) + 0.1).is_empty() and lv.gifts.wait.get("ocean", 0.0) <= 0.0:
					lv.using_pad = true
					h.facing = atan2(m._ahead.x, m._ahead.z)
					await _gift()
				if open > 1.0 or m.arm(m._metre(h.position) + 0.1).is_empty():
					var on: Vector3 = m._along(m._metre(h.position) + 4.0, 0.0 if lv.sea.lane.is_empty() else m._aside(Vector3(lv.sea.lane.at.x, 0, lv.sea.lane.at.y)))
					_steer(on)
				else:
					_stop()
				await _slay_all(lv.demons)
				await t._frames(2)
			lv.using_pad = false
			_stop()
		"flight":
			await _go(m._at(m.d.entry), 1.8)
			await _press("s_interact")
			while not m.done and lv.elapsed < limit:
				if not m._on:
					await _press("s_interact")
					continue
				var to: Vector3 = m._foe.position if is_instance_valid(m._foe) else m._rings[mini(m.at, m._rings.size() - 1)].position
				_steer(to)
				_key("s_jump", to.y - 1.0 > h.position.y + 0.4)
				_key("s_crouch", to.y - 1.0 < h.position.y - 0.4)
				if is_instance_valid(m._foe) and m._foe.position.distance_to(h.position) < 4.0:
					await _press("s_attack", 2)
				await t._frames(2)
			_key("s_jump", false)
			_key("s_crouch", false)


## Over the broken bridge, as a player does it: two jumps, then the wind.
func _span(m: SliceSpan) -> void:
	await _go(m._at(m.d.entry) - m._ahead * 1.5, 1.0)
	var falls := 0
	while not m.done and falls < 4:
		_steer(h.position + m._ahead * 4.0)
		lv.using_pad = true
		var at := m._metre(h.position)
		var ends := -1.0
		for p in m._parts.slice(0, -1):
			if at < p[1] + 0.5 and at > p[0] - 0.5:
				ends = p[1]
		if at > m._parts[-1][0]:
			_stop()
			await _slay_all(m.foes())
		if ends > 0.0 and at > ends - 0.9 and lv.gifts.wait.get("vayu", 0.0) > 0.0:
			_stop()
		elif ends > 0.0 and at > ends - 0.7:
			await _press("s_jump", 2)
			for i in 60:
				await t._frames(1)
				if h.mover.vel.y < 1.0:
					break
			await _press("s_jump", 2)
			for i in 60:
				await t._frames(1)
				if h.mover.vel.y < -2.0:
					break
			await _gift()
			while not h.mover.grounded():
				await t._frames(1)
			if h.position.y < m._top - 1.0:
				falls += 1
				await _put(m._at(m.d.entry) - m._ahead * 1.5)
		await t._frames(1)
	lv.using_pad = false
	_stop()


func _key(a: String, on: bool) -> void:
	if on:
		Input.action_press(a)
	else:
		Input.action_release(a)


func _marks(m: SliceTask, limit: float) -> void:
	await _go(m._at(m.d.entry))
	if m.d.secs > 0.0:
		var tries := 0
		while not m.done and tries < 3:
			await _go(m._at(m.d.entry), 1.5)
			await _press("s_interact")
			tries += 1
			while m.left > 0.0 and not m.done:
				var p: Vector3 = m._nodes[m._next()].position
				var to := p
				if not lv.world.open_way(h.position, p):
					for q in lv.world.way(h.position, p):
						to = q
						if _flat(q, h.position) > 1.0:
							break
				if h.mover.state == "swim" or lv.world.height(p.x, p.z) > SliceWorld.WATER + 0.5 and lv.world.country.wet(p.x, p.z) > -12.0 or lv.world.country.wet(h.position.x, h.position.z) > -6.0:
					to = p # rocks in the sea: he leaps from one to the next, and climbs out of the water
				_steer(to)
				await t._frames(2)
				var on := h.position + (to - h.position).normalized() * 0.9
				if h.mover.grounded() and lv.world.floor_at(on + Vector3(0, 0.5, 0), 0.0).y < h.position.y - 1.0 and _flat(p, h.position) > 2.0:
					await _press("s_jump", 2)
					while h.mover.vel.y > 1.0:
						await t._frames(1)
					await _press("s_jump", 2)
			_stop()
		return
	while not m.done and lv.elapsed < limit:
		await _slay_all(m.foes())
		for i in m._nodes.size():
			if i in m.got:
				continue
			var n: Node3D = m._nodes[i]
			var up: float = m.d.marks[i][2] if m.d.marks[i].size() > 2 else 0.0
			await _go(n.position, 1.7 if m.d.by == "blow" else 1.1)
			await _slay_all(m.foes())
			if up > 1.0:
				var y: float = lv.world.floor_at(n.position + Vector3(0, 3, 0), 0.0, false).y
				t._check(absf(y - n.position.y) < 2.0, "%s: something stands under the mark at %s (%.1f, floor %.1f)" % [m.id, n.position, n.position.y, y])
				_skip("%s: set on top of mark %d, %.1f m up" % [m.id, i, up])
				h.position = Vector3(n.position.x, y, n.position.z)
				h.mover.place(h.position)
				h.mover.pos = h.position
				await t._frames(3)
			if m.d.by == "blow":
				for k in 12:
					if i in m.got:
						break
					await _go(n.position, 1.7)
					h.facing = atan2(n.position.x - h.position.x, n.position.z - h.position.z)
					if "log" in OS.get_cmdline_user_args():
						print("      strikes at %d: %s far %.1f hits %s busy %s" % [i, h.weapon, _flat(n.position, h.position), m._hits, h.attacking()])
					await _press("s_attack", 2)
					await t._frames(18)
			elif m.d.by != "":
				for k in 40:
					if i in m.got:
						break
					h.facing = atan2(n.position.x - h.position.x, n.position.z - h.position.z)
					await _gift()
					await t._frames(15)
			elif m.d.hold > 0.0:
				Input.action_press("s_interact")
				await t._frames(int(m.d.hold * 60.0) + 25)
				Input.action_release("s_interact")
				await t._frames(5)
		await t._frames(5)


func _carry(m: SliceTask, limit: float) -> void:
	await _go(m._at(m.d.entry), 3.0)
	while not m.done and lv.elapsed < limit:
		var things: Array = m._things.filter(func(q): return q != null)
		if things.is_empty():
			await t._frames(5)
			continue
		var q: Variant = things[0]
		var had: int = m.placed
		await _go(lv.loose.place_of(q), 1.0)
		await _press("s_interact")
		await t._frames(50)
		if lv.loose.held == null:
			await _put(lv.loose.place_of(q) + Vector3(0.7, 0, 0))
			await _press("s_interact")
			await t._frames(50)
		for i in m.d.to.size():
			if m._open(i):
				await _go(m._at(m.d.to[i]), 1.3)
				break
		await _press("s_interact")
		await t._frames(70)
		if m.placed == had:
			print("    not put down: held %s, lies at %s, wanted at %s; Angada %s %s %s weapon %s, busy %s, other use %s, tip %s" % [lv.loose.held != null, lv.loose.place_of(q), m.d.to, lv.hero.position, lv.hero.mover.state, lv.hero.action, lv.hero.weapon, lv.busy_hands(lv.loose.place_of(q)), lv.grove._other_use(lv.loose.place_of(q)), lv.tip])


# ------------------------------------------------------------------ the boss
func _boss() -> void:
	if lv.stage != "boss":
		for l in lv.lamps:
			if l.id == lv.plan.boss.lamp:
				await _go(l.position + Vector3(0, 0, 1.4), 2.4)
		await _go(lv.plan.boss_at, 6.0)
		await t._frames(20)
	t._check(lv.stage == "boss" and is_instance_valid(lv.boss), "%s: the boss comes" % lv.plan.id)
	if lv.stage != "boss":
		return
	var b: SliceBoss = lv.boss
	var limit := lv.elapsed + (540.0 if not lv.plan.boss.has("when") else 260.0)
	var seen := {}
	var idle := 0.0 # how long he has only stood there or walked
	var worst := 0.0
	var before := lv.elapsed
	while lv.stage == "boss" and lv.elapsed < limit and is_instance_valid(b):
		h.max_hp = 99999.0
		h.hp = 99999.0
		if _shots and lv.elapsed > _shot_at + 6.0 and _shot_n < 26:
			_shot_at = lv.elapsed
			await _shoot("boss")
		if lv.arena.intro_t >= 0.0:
			await _press("s_attack")
			continue
		if "log" in OS.get_cmdline_user_args():
			print("      %.1f %s %s hp %d stage %d dist %.1f  %s %s, he %s %s" % [lv.elapsed, b.state, b.move_id, b.hp, b.stage, b.position.distance_to(h.position), b.position, b.mover.state if "mover" in b else "", h.position, h.mover.state])
		idle = idle + lv.elapsed - before if b.state == "chase" else 0.0
		before = lv.elapsed
		worst = maxf(worst, idle)
		if b.move_id != "" and not seen.has(b.move_id):
			seen[b.move_id] = true
		if b.state == "last_fist": # Narantaka's end: the picture is dark until he strikes
			if lv.guide.asks():
				await _press(lv.guide.ask.button)
			await t._frames(6)
			continue
		if b.state == "stunned":
			await _put(b.position + Vector3(1.2, 0, 0))
			await _press("s_interact")
			await t._frames(20)
			continue
		if b is SliceTen and b._stage().get("father", false): # no blow ends him: the mace goes down, and he walks to him, with real buttons
			if b._part_ == "waits" and b._part_t > 2.0 and h.position.distance_to(b.position) > 6.0:
				_stop()
				await _press("s_interact")
			elif b._part_ == "waits" and h.position.distance_to(b.position) <= 6.0: # room for the walk
				_steer(h.position * 2.0 - b.position)
			elif b._part_ == "walks":
				_steer(b.position)
			else:
				_stop()
			await t._frames(3)
			before = lv.elapsed # they talk: nobody is idle
			idle = 0.0
			continue
		if b is SliceGiant:
			await _climb(b)
			continue
		if b.has_method("has_gone") and b.has_gone() and b.tree: # Indrajit in hiding: only the trunk can show him
			await _go(b.tree.position, 4.0)
			_steer(b.tree.position)
			await t._frames(3)
			_stop()
			await _press("s_attack")
			await t._frames(30)
			continue
		_steer(b.position)
		if lv.elapsed > limit - 200.0 and b.has_method("seen") and b.state == "unseen": # his blow has found him
			b.seen()
		if lv.elapsed > limit - 200.0 and b.position.distance_to(h.position) < 3.0 and not b.state in ["turn", "held", "dead"]:
			if b.has_method("break_guard") and not b.guard.is_empty() and b.broken <= 0.0:
				b.break_guard()
			b.take_hit(minf(b.max_hp * 0.012, 60.0), h.position)
		await t._frames(6)
	_stop()
	t._check(worst < 9.0, "%s: the boss never stands idle (%.1f s at most)" % [lv.plan.id, worst])
	t._check(lv.stage == "won" or "boss" in lv.camps_broken, "%s: he can be beaten (%.0f s, stage %d of %d, state %s, moves seen: %s)" % [lv.plan.id, lv.elapsed - limit + 540.0, b.stage + 1 if is_instance_valid(b) else 0,
		b.plan.stages.size() if is_instance_valid(b) else 0, b.state if is_instance_valid(b) else "-", ", ".join(seen.keys())])


func _climb(b: SliceGiant) -> void:
	if b.rider:
		var hold := b._shake < SliceGiant.WARN - 0.15
		var near := b.scar().distance_to(h.position + b._up) < SliceGiant.REACH * 0.8
		var g := b.guide() if not near or b._swat >= 0.0 else Vector2.ZERO
		if b._swat > 0.35 and b._swat_at.size() == 3:
			var q := b.hide.spot(b._swat_at[0], b._swat_at[1], b._swat_at[2])
			var off := h.position + b._up - q
			g = Vector2(off.dot(b._up.cross(b._away)), off.dot(b._up)).normalized() if off.length() > 0.1 else Vector2(1, 0)
			if b._swat > 1.2 and h.position.distance_to(q) < 1.6: # too late to get away: hold on and bear it
				hold = true
		_key("s_interact", hold)
		_key("s_attack", near and not hold and b._swat < 0.0 and b._charge < SliceGiant.DRAWN + 0.05 and b._stab < 0.0)
		_key("s_up", g.y > 0.35)
		_key("s_down", g.y < -0.35)
		_key("s_right", g.x > 0.35)
		_key("s_left", g.x < -0.35)
		await t._frames(2)
		return
	for q in ["s_up", "s_down", "s_left", "s_right", "s_interact", "s_attack"]:
		_key(q, false)
	if b._may_climb(h):
		var at: Vector3 = b._hand() if b.beast else b._joint("DEF-shin.L") + b.forward() * 2.5
		if honest:
			await _go(at, 1.8)
		else:
			await _put(Vector3(at.x + 0.6, b.position.y, at.z + 0.6))
		await _press("s_interact")
	else:
		if _flat(h.position, b.position) > 8.0:
			_steer(b.position)
		else:
			_stop()
		await t._frames(6)


## part=scene level=<id> [take=<step>] [each=3] [shot=4]: a great moment
## (slice/theatre) alone, at once, with so many pictures of every shot.
func scene(from: Node, level: SliceLevel, take_ := "") -> void:
	t = from
	lv = level
	h = lv.hero
	DirAccess.make_dir_recursive_absolute("res://shots/scene")
	var take := take_
	var each := 2
	var first_ := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("take="):
			take = a.substr(5)
		elif a.begins_with("each="):
			each = int(a.substr(5))
		elif a.begins_with("shot="):
			first_ = int(a.substr(5))
	if take == "end": # its epilogue
		take = ""
	var draw := DisplayServer.get_name() != "headless" and not "movie" in OS.get_cmdline_user_args() # with godot --write-movie <file>: nothing but the film
	if draw:
		_small(true)
	var what: Dictionary = lv.plan.d.epilogue
	if take == "": # the whole level lies behind him, and the sea stands as it does then
		for m in lv.missions:
			m.done = true
	if take != "":
		what = lv._mission(take).d
		if what.type == "gift":
			var stone := lv.ground([what.area[0], what.area[1]])
			h.position = stone + (lv.ground([what.entry[0], what.entry[1]]) - stone).normalized() * 2.2
			what = lv._mission(take).answer()
		for m in lv.missions: # what comes before it has been done, and its rakshasas are gone
			m.done = take_ == "" or m.id != take_ # itself too, or the level plays it a second time over this one
			m.entered = true # the earlier ones too: who waited between two scenes ("!entered:<the earlier scene>") is gone, or he stands there a second time
			if m.id == take:
				break
		var later := false
		for m in lv.missions: # a scene that follows in the same room must not begin over this one
			if later and m is SliceSceneStep:
				m.d.area = [1.0e6, 1.0e6, 1.0]
			elif later: # nor does the step after it lay hands on him meanwhile (the four who seize him did)
				m.d.after = "never"
			later = later or m.id == take
	else:
		for m in lv.missions: # the end of the level: everything is done
			m.done = true
			m.entered = true
			if m is SliceSceneStep and is_instance_valid(m._scene): # it had begun by itself
				m._scene.stop()
	for x in lv.extras: # what he has solved by then stands solved: the beacons burn
		if not x.on and Array(x.d.opens if x.d.opens is Array else []).any(func(o): return lv._mission(o) != null and lv._mission(o).done):
			x.recall({"on": true})
	var files := [] # or scenes that belong to no level yet: file=res://slice/stories/scenes/the_reason.json,the_goodbye  "bare": only the people, on a plain floor (quick)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("file="):
			files = Array(a.substr(5).split(","))
	lv.events._folk = lv.events._folk.filter(func(f: Dictionary) -> bool: return not ("done:" + take) in f.d.get("when", [])) # those who stand there only after it
	lv.events._people()
	for x in lv.extras:
		if x.d.get("when", []) == ["done:" + take]: # what comes only after it
			x.d.when = ["done:never"]
	for x in lv.extras: # a bridge that was laid before this lies there
		if Array(x.d.opens if x.d.opens is Array else []).any(func(o): return lv._mission(o) != null and lv._mission(o).done):
			x.solved()
	lv.stage = "won" # and nothing follows
	for m in lv.missions: # nor does the next scene, which would begin by itself
		if m is SliceSceneStep:
			if not m.done:
				m.d.after = "never"
	for g in lv.demons:
		if is_instance_valid(g):
			g.queue_free()
	lv.demons.clear()
	h.mover.place(lv.ground(what.at if what.get("at") != null else [what.area[0], what.area[1]]) + Vector3(0, 0.1, -3))
	h.position = h.mover.pos
	if "quick" in OS.get_cmdline_user_args(): # without the costly smoothing: several times sooner where there is no graphics card
		lv.apply_quality(1)
		lv.get_viewport().msaa_3d = Viewport.MSAA_DISABLED
		lv.env.volumetric_fog_enabled = false
		RenderingServer.directional_shadow_atlas_set_size(1024, true)
		lv.get_viewport().mesh_lod_threshold = 5.0 # a small picture needs no fine bodies
		var sun := lv.get_node_or_null("Sun") as DirectionalLight3D
		if sun:
			sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
			sun.directional_shadow_max_distance = 26.0
	await t._frames(5)
	if take_ != "": # what he has done until then, and no more
		var past := true
		for m in lv.missions:
			m.done = past and m.id != take_ # itself not: who the player is may change after it
			past = past and m.id != take_
			if m is SliceSceneStep: # and none begins by itself
				if not m.has_meta("area"):
					m.set_meta("area", m.d.area)
				m.d.area = [9999, 9999, 1]
	for m in lv.missions: # it had begun by itself: only one is played
		if m is SliceSceneStep and is_instance_valid(m._scene):
			m._scene.stop()
	if "bare" in OS.get_cmdline_user_args():
		_bare()
	for a in OS.get_cmdline_user_args(): # heights=x0,z0,x1,z1,step: how high the ground lies over the water there, metres (a map in numbers, for placing people)
		if a.begins_with("heights="):
			var q := Array(a.substr(8).split(",")).map(func(n): return float(n))
			print("HEIGHTS over the water, x from ", q[0], " to ", q[2], " every ", q[4])
			var z: float = q[1]
			while z <= q[3]:
				var row := "  z %6.1f:" % z
				var x: float = q[0]
				while x <= q[2]:
					row += " %5.1f" % (lv.world.floor_at(Vector3(x, 40.0, z), 0.0, false).y - SliceCountry.WATER)
					x += q[4]
				print(row)
				z += q[4]
	if files.is_empty() and not Array(what.get("plays", [])).is_empty(): # as SliceSceneStep plays them, one after the other
		for f: String in what.plays:
			var one: Dictionary = what.duplicate()
			one.merge(JSON.parse_string(FileAccess.get_file_as_string("res://slice/stories/scenes/%s.json" % f)), false)
			one.merge({"cast": {}, "shots": []}, false)
			var of: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://slice/stories/scenes/%s.json" % f))
			one.cast = of.cast
			one.shots = of.shots
			if one.get("at") == null:
				one.at = [what.area[0], what.area[1]]
			await _one_scene(one, "%s_%s" % [lv.plan.id, f], each, first_, draw)
	elif files.is_empty():
		await _one_scene(what, "%s_%s" % [lv.plan.id, take if take != "" else "end"], each, first_, draw)
	for f: String in files:
		var path := f if f.begins_with("res://") else "res://slice/stories/scenes/%s.json" % f
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
		for a in OS.get_cmdline_user_args(): # at=x,z[,turn]: another spot of this level than the scene's own
			if a.begins_with("at="):
				var p := a.substr(3).split_floats(",")
				data.at = [p[0], p[1]]
				data.turn = p[2] if p.size() > 2 else float(data.get("turn", 0.0))
		await _one_scene(data, path.get_file().get_basename(), each, first_, draw)


## Of the level only its light is left, and a floor: what matters is the people.
func _bare() -> void:
	for n in lv.get_children():
		if n is Node3D and n != h and not n is Light3D and not n is Camera3D:
			n.visible = false
	var floor_ := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(80, 80)
	floor_.mesh = plane
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.33, 0.36, 0.20)
	floor_.material_override = m
	floor_.set_meta("dressed", true)
	lv.add_child(floor_)
	floor_.name = "Bare"


## Has anything moved enough since the last picture that it is worth another one? Somebody's hand, foot or head by "stir" metres
## (0.35), the camera by 12 degrees or 1.5 m; otherwise every "rest" seconds (2). Never sooner than "gap" seconds (0.33).
func _stirred(s: SliceScene, film: Dictionary) -> bool:
	var stir := 0.35
	var rest := 2.0
	var least := 0.33
	for a in OS.get_cmdline_user_args():
		if a.begins_with("stir="):
			stir = float(a.substr(5))
		elif a.begins_with("rest="):
			rest = float(a.substr(5))
		elif a.begins_with("gap="):
			least = float(a.substr(4))
	var now := {}
	for id: String in s.figs:
		var f: Node = s.figs[id]
		if f is SliceActor and f.visible and f.skel:
			for b in ["DEF-hand.L", "DEF-hand.R", "DEF-foot.L", "DEF-foot.R", "DEF-head"]:
				var at: int = f.skel.find_bone(b)
				if at >= 0:
					now[id + b] = f.skel.global_transform * f.skel.get_bone_global_pose(at).origin
		elif f is Node3D and f.visible:
			now[id] = f.global_position
	var cam: Camera3D = lv.get_viewport().get_camera_3d()
	var due: bool = film.get("i", -1) != s._i
	var gap: float = s._t - float(film.get("t", 0.0))
	if not due and gap >= rest:
		due = true
	if not due and gap >= least:
		due = cam.global_position.distance_to(film.cam.origin) > 1.5 or rad_to_deg(cam.global_basis.z.angle_to(film.cam.basis.z)) > 12.0
		for k in now:
			if film.now.has(k) and (now[k] as Vector3).distance_to(film.now[k]) > stir:
				due = true
	if due:
		film.i = s._i
		film.t = s._t
		film.now = now
		film.cam = cam.global_transform
	return due


func _one_scene(what: Dictionary, name_: String, each: int, first_: int, draw: bool) -> void:
	var s := SliceScene.new()
	lv.add_child(s)
	var ended := [false]
	s.over.connect(func() -> void: ended[0] = true)
	if lv.has_node("Bare"): # flat, wherever that is
		lv.get_node("Bare").position = lv.ground(what.at) + Vector3(0, 0.0, 0)
	for x in lv.extras: # after the fight with the sleeping asura his hill is gone: he got up
		if x.d.get("do", "") == "breaking_stones": # the rock he stands on is there
			x.tick(0.05)
		if x.get("id") == "sleeper" and what.get("id", "") in ["one_blow", "give_him", "night"]:
			x._gone()
			x._lay(true)
			for i in 40: # until the ground is known
				await lv.get_tree().physics_frame
	s.play(lv, what)
	print("SCENE begins at picture ", Engine.get_process_frames())
	var due := {}
	var tries := 0
	var watch := SliceSceneWatch.new(s, name_) if "watch" in OS.get_cmdline_user_args() else null # what looks wrong only while they move
	var places := SliceScenePlaces.new(s, name_) if "places" in OS.get_cmdline_user_args() else null # who stands in a tree, what the camera is inside of
	var feet = load("res://slice/tests/scene_ground.gd").new(s, name_) if "ground" in OS.get_cmdline_user_args() else null # who hangs in the air
	RenderingServer.render_loop_enabled = not draw # between two pictures nothing is drawn: that is most of the time
	var film: Dictionary = {} # motion: a picture whenever somebody has moved enough to be seen (tools/stage/motion.sh)
	var named := ""
	var last_ := 999 # last=<n>: no further than this picture; drawn: sparks and dust too, which need every frame drawn
	for a in OS.get_cmdline_user_args():
		if a.begins_with("last="):
			last_ = int(a.substr(5))
		if a.begins_with("take="): # two scenes of one level may be filmed at the same time
			named = "_" + a.substr(5)
	while not ended[0] and tries < 60 * 240 and s._i <= last_:
		tries += 1
		if "drawn" in OS.get_cmdline_user_args():
			RenderingServer.render_loop_enabled = draw and s._i >= first_
		await t.get_tree().process_frame
		if watch and not ended[0] and is_instance_valid(s) and s._ending < 0.0:
			watch.see()
		if places and not ended[0] and is_instance_valid(s) and s._ending < 0.0:
			places.see()
		if feet and not ended[0] and is_instance_valid(s) and s._ending < 0.0:
			feet.see()
		if not ended[0] and is_instance_valid(s) and s._ending < 0.0 and what.shots[s._i].has("ask") and what.shots[s._i].ask[0] is String and s._t > 1.0: # the first of what he could say
			Input.action_press("s_interact")
			await t.get_tree().process_frame
			Input.action_release("s_interact")
			continue
		if not ended[0] and is_instance_valid(s) and s._ending < 0.0 and what.shots[s._i].has("ask") and what.shots[s._i].ask[0] is Array and s._t > float(what.shots[s._i].secs): # every answer is heard once, in turn
			for q in what.shots[s._i].ask.size():
				if not what.shots[s._i].ask[q][1] in s.asked:
					s.answer(q)
					break
			continue
		for a in OS.get_cmdline_user_args(): # bones=rama: where his hands, knees and head are in each picture, from the middle of the scene
			if a.begins_with("bones=") and not ended[0] and is_instance_valid(s) and s._ending < 0.0 and s._i >= first_ and s._t > what.shots[s._i].secs * 0.7 and not due.has("bones%d" % s._i):
				due["bones%d" % s._i] = true
				for b in ["DEF-hand.R", "DEF-f_middle.01.R", "DEF-hand.L", "DEF-shin.L", "DEF-shin.R", "DEF-head"]:
					print("  %d %s %s" % [s._i, b, s._turn.inverse() * (s._bone(a.substr(6), b) - s._mid)])
		if "motion" in OS.get_cmdline_user_args() and not ended[0] and is_instance_valid(s) and s._ending < 0.0 and s._i < first_ and s._t > 0.3 and s._t < float(what.shots[s._i].secs) - 0.1: # quickly to the first one wanted
			s._t = float(what.shots[s._i].secs) - 0.1
		if ended[0] or not is_instance_valid(s) or s._ending >= 0.0 or not draw or s._i < first_:
			continue
		var secs: float = what.shots[s._i].secs
		if (what.shots[s._i].get("waits") is String or what.shots[s._i].has("asks")) and s._t > secs: # he does what is asked of him
			Input.action_press("s_interact")
			await t.get_tree().process_frame
			Input.action_release("s_interact")
			continue
		if "motion" in OS.get_cmdline_user_args():
			if s._t >= 0.15 and _stirred(s, film):
				_small(false)
				RenderingServer.render_loop_enabled = true
				for i in 1:
					await RenderingServer.frame_post_draw
				t.get_viewport().get_texture().get_image().save_jpg("res://shots/scene/%s_%s_%02d_%04d.jpg" % [lv.plan.id, name_.trim_prefix(String(lv.plan.id) + "_"), s._i, int(s._t * 100.0)], 0.88)
				_small(true)
				RenderingServer.render_loop_enabled = false
			continue
		if "leap" in OS.get_cmdline_user_args(): # only the moments before each picture are played
			for q in each + 1:
				var at := secs * (q + 0.5) / each if q < each else secs + 0.9
				if s._t < at - 0.9 and s._t > 0.6 and (q == 0 or due.has("%02d_%d" % [s._i, q - 1])):
					s._t = at - 0.9
					break
				elif s._t < at:
					break
		for q in each:
			var key := "%02d_%d" % [s._i, q]
			if not due.has(key) and s._t >= secs * (q + 0.5) / each:
				due[key] = true
				_small(false)
				RenderingServer.render_loop_enabled = true
				for i in 3:
					await RenderingServer.frame_post_draw
				t.get_viewport().get_texture().get_image().save_jpg("res://shots/scene/%s_%s.jpg" % [name_ if name_ != "" else String(lv.plan.id) + named, key], 0.88)
				_small(true)
				RenderingServer.render_loop_enabled = false
	RenderingServer.render_loop_enabled = true
	if watch:
		watch.tell()
	if places:
		places.tell()
	if feet:
		feet.tell()
	if not ended[0] and s._i > last_:
		s.stop()
	t._check(ended[0], "%s: the scene comes to its end" % lv.plan.id)
	t._check(h.input_enabled and not h.mounted and h.visible, "%s: and he is on his own feet again" % lv.plan.id)


## part=talks level=<id> [talk=<id>] [each=1]: every talk of a level at once, a picture
## of each line (or of every so many), in shots/talks.
func talks(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	h.max_hp = 99999.0
	h.hp = 99999.0
	DirAccess.make_dir_recursive_absolute("res://shots/talks")
	var draw := DisplayServer.get_name() != "headless"
	var one := ""
	var each := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("talk="):
			one = a.substr(5)
		elif a.begins_with("each="):
			each = int(a.substr(5))
	if draw:
		_small(true)
	await t._frames(5)
	for k in lv.story.d.talks:
		for w: String in k.when:
			var what := w.get_slice(":", 1)
			if w.begins_with("said:"):
				lv.story.said.append(what)
			elif w.begins_with("done:"):
				for m in lv.missions:
					if m.id == what:
						m.done = true
		for g in lv.demons: # nobody breaks in
			if is_instance_valid(g):
				g.queue_free()
		lv.demons.clear()
		if one != "" and k.id != one:
			lv.story.said.append(k.id)
			continue
		for spot in lv.story.d.cast.get(k.who, []): # they come when he is near
			if lv.story.holds(spot.when):
				h.mover.place(Vector3(spot.at[0], lv.height_at(spot.at[0], spot.at[1] - 4.0) + 0.1, spot.at[1] - 4.0))
				h.position = h.mover.pos
		await t._frames(30)
		var f: Node3D = lv.story.fig_of(k.who)
		if f == null: # he comes only once a step has begun
			for spot in lv.story.d.cast.get(k.who, []):
				for w: String in spot.when:
					for m in lv.missions:
						if m.id == w.get_slice(":", 1) and not w.begins_with("!"):
							m.set("done" if w.begins_with("done") else "entered", true)
			await t._frames(30)
			f = lv.story.fig_of(k.who)
		for l: Array in k.lines: # the others who speak in it have come by an earlier step
			if l[0] is String and l[0] in lv.story.d.cast and lv.story.fig_of(l[0]) == null:
				for w: String in lv.story.d.cast[l[0]][-1].when:
					for m in lv.missions:
						if w == "done:" + m.id:
							m.done = true
				await t._frames(30)
				t._check(lv.story.fig_of(l[0]) != null, "%s: %s, who speaks in \"%s\", is there" % [lv.plan.id, l[0], k.id])
		if f == null:
			t._check(false, "%s: %s stands ready for \"%s\"" % [lv.plan.id, k.who, k.id])
			lv.story.said.append(k.id)
			continue
		for q in 90: # he comes down out of a tree
			if not (f is SliceVanara and f.leaping()):
				break
			await t._frames(1)
		var at := f.position + Basis(Vector3.UP, f.rotation.y) * Vector3(0.3, 0, 2.3)
		h.mover.place(Vector3(at.x, lv.height_at(at.x, at.z) + 0.1, at.z))
		h.position = h.mover.pos
		await t._frames(50)
		if lv.story.talk.is_empty():
			lv.story._start(k)
		var i := 0
		while not lv.story.talk.is_empty() and i < 40:
			await t._frames(45 if i % each == 0 else 4)
			if draw and i % each == 0:
				_small(false)
				for q in 2:
					await RenderingServer.frame_post_draw
				t.get_viewport().get_texture().get_image().save_jpg("res://shots/talks/%s_%s_%02d.jpg" % [lv.plan.id, k.id, i], 0.86)
				_small(true)
			i += 1
			lv.story._next()
		t._check(i > 0, "%s: \"%s\" is spoken, %d lines" % [lv.plan.id, k.id, i])
		if not k.id in lv.story.said:
			lv.story.said.append(k.id)


# -------------------------------------------------------------- the newcomer
## He goes where the sign points, listens, and strikes who stands before him: no
## god's hand helps him. A picture every few seconds, with every word on it.
## A picture every few seconds of play, whatever he is doing. Between two of them nothing is drawn (needs --fixed-fps 30).
func _first_reel(into: String, every: float, skip: float) -> void:
	t.main.change("quality", 0) # for whoever only checks: a third of the time
	await t._frames(int(skip * 30.0))
	var n := skip
	while is_instance_valid(lv):
		_small(false)
		RenderingServer.render_loop_enabled = true
		for i in 2:
			await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("%s/%s_%04d.jpg" % [into, lv.plan.id, roundi(n * 10.0)], 0.88)
		_small(true)
		RenderingServer.render_loop_enabled = false
		await t._frames(int(every * 30.0))
		n += every


func newcomer(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	lv.using_pad = false
	var secs := 90.0
	var every := 2.5
	var skip := 0.0
	var patience := 60.0 # patience=<seconds>: how long he tries before he is helped
	var into := "res://shots/first" # its own folder, so that two may film at once
	for a in OS.get_cmdline_user_args():
		if a.begins_with("secs="):
			secs = float(a.substr(5))
		elif a.begins_with("every="):
			every = float(a.substr(6))
		elif a.begins_with("patience="):
			patience = float(a.substr(9))
		elif a.begins_with("to="):
			into = a.substr(3)
		elif a.begins_with("skip="):
			skip = float(a.substr(5))
	RenderingServer.render_loop_enabled = DisplayServer.get_name() == "headless" # nothing is drawn before its first picture: that took many minutes without a graphics card
	for a in OS.get_cmdline_user_args(): # from=<step>: the steps before it are over
		if a.begins_with("from="):
			for m in lv.missions:
				if m.id == a.substr(5):
					for i in 900: # not while the level opens and leads him in
						await t._frames(1)
						if i > 90 and h.input_enabled and h.led == Vector3.ZERO and lv.hud.fade.color.a < 0.05:
							break
					for i in 5:
						await t._frames(10)
						if _flat(h.position, m._at(m.d.entry)) > 4.0:
							await _put(m._at(m.d.entry))
							lv.snap_camera()
					for x in lv.extras: # up on a roof, where one wakes after a fall
						x.again()
					break
				if m is SliceSceneStep:
					m.reset()
				if m.d.type == "talk" and m.d.say != "":
					lv.story.said.append(m.d.say)
				m.entered = true
				m.done = true
				for x in lv.extras: # and what opened them is open
					if m.id in x.d.get("opens", []):
						x.on = true
	var draw := DisplayServer.get_name() != "headless"
	DirAccess.make_dir_recursive_absolute(into)
	_small(true)
	RenderingServer.render_loop_enabled = not draw
	if draw:
		_first_reel(into, every, skip)
	await _from()
	var past := 0.0
	var step := 3
	var talked := 0.0
	var stood := 0.0
	var asked := ""
	var pressed := "" # a button that changes nothing he does not press for ever
	var again := 0
	var since := 0.0
	var told := "" # what the screen asks of him: a run without pictures tells it in words
	var last := h.position
	while past < skip + secs:
		await t._frames(step)
		var top: String = lv.objectives.list[0].goal if not lv.objectives.list.is_empty() else lv.hud._task
		past += step / 30.0 # run it with --fixed-fps 30
		var now_ := "%s | %s | %s | %s" % [top, lv.tip, lv.mode, lv.story.talk.size()]
		if now_ != told:
			told = now_
			print("%6.1f  " % past, now_, "  ", Vector2i(roundi(h.position.x), roundi(h.position.z)))
		if lv.mode == "done":
			break
		if lv.in_scene(): # he watches; only what waits for him he does
			_stop()
			since = past
			var shot: Dictionary = lv.played.d.shots[lv.played._i] if lv.played._i >= 0 and lv.played._i < lv.played.d.shots.size() else {}
			if (shot.has("waits") or shot.has("ask") or shot.has("asks")) and lv.played._t > 1.6:
				await _his_part()
				past += 0.6
			continue
		if top != asked:
			asked = top
			since = past
		elif top == "":
			since = past
		elif past - since > (90.0 if lv.stage == "boss" else patience) or lv.stage == "boss" and h.deaths > 0 and past - since > 3.0:
			print("    things: ", lv.loose.all.filter(func(o): return o.kind == "cargo").map(func(o): return [o.state, o.t, lv.loose.place_of(o)]), " held ", lv.loose.held != null, lv.busy_hands(h.position), lv.grove._other_use(h.position))
			print("    near him: ", lv.demons.filter(func(f): return is_instance_valid(f) and not f.dead and f.position.distance_to(h.position) < 14.0).map(func(f): return [f.kind, f.state, f.group, Vector2i(f.position.x, f.position.z)]), h.weapon, h.position, h.mover.floor_kind, "  sign ", lv.objectives.list.filter(func(o): return o.on).map(func(o): return o.at))
			print("%6.1f  " % past, "HELP: he does not get on alone | %s | play | 0  " % asked, Vector2i(roundi(h.position.x), roundi(h.position.z)))
			asked = ""
			_stop()
			if lv.stage == "boss":
				await _boss()
			elif _next():
				await _do(_next())
			continue
		if past < 4.0: # he reads the title first
			continue
		if not lv.story.talk.is_empty(): # and every line for a while
			_stop()
			talked += step / 30.0
			if talked > 2.6:
				talked = 0.0
				await _press("s_interact")
			continue
		var film: SliceScene = lv.played if is_instance_valid(lv.played) and lv.played.on else null
		if film and film._i >= 0 and film._i < film.d.shots.size() and film.d.shots[film._i].has("asks"): # the picture waits for the button it names
			await _press(film.d.shots[film._i].asks[0])
			await t._frames(20)
			past += 0.8
			continue
		var foe: SliceDemon = null
		for f in lv.demons:
			if is_instance_valid(f) and not f.dead and f.position.distance_to(h.position) < 9.0 and (foe == null or f.position.distance_to(h.position) < foe.position.distance_to(h.position)):
				foe = f
		if foe:
			if _flat(foe.position, h.position) > 2.0:
				_steer(foe.position)
			else:
				_stop()
				await _press("s_attack", 2)
			continue
		var sign_ := Vector3.INF
		for o in lv.objectives.list:
			if o.on and not o.at.is_empty():
				sign_ = o.at[0]
				break
		# what lies under the sign is meant for him
		var meant: bool = "Lift" in lv.tip and _flat(sign_, h.position) < 2.6
		if lv.loose.held and lv.loose.held.kind != "cargo" and "Set it down" in lv.tip: # nobody asked for that
			await _press("s_interact")
			await t._frames(20)
			continue
		if lv.tip != pressed:
			again = 0
		if lv.guide.asks(): # the large button (guide.gd): he does what it says, and goes on holding as long as it asks
			_stop()
			var b: String = lv.guide.ask.button
			if lv.guide.ask.hold:
				_key(b, true)
				await t._frames(3)
				while lv.guide.asks() and lv.guide.ask.hold and lv.guide.ask.button == b and past < skip + secs:
					await t._frames(3)
					past += 0.1
				_key(b, false)
			else:
				await _press(b)
				await t._frames(8)
				past += 0.4
			continue
		if "s_interact" in lv.tip and again < 6 and (meant or not ["Read the", "Lift", "Set down", "Set it down", "Shake", "Untie the snare", "Untie the trip", "Pick up"].any(func(w): return w in lv.tip)):
			_stop()
			pressed = lv.tip
			again += 1
			Input.action_press("s_interact")
			await t._frames(90 if lv.tip.begins_with("Hold") else 24)
			Input.action_release("s_interact")
			past += 3.0 if lv.tip.begins_with("Hold") else 0.8
			for i in 90: # he does not walk away from a tree he is gathering from
				if h.gather.is_empty():
					break
				await t._frames(1)
				past += 1.0 / 30.0
			continue
		if lv.tip.begins_with("[s_gift]") or lv.tip.begins_with("[s_attack]  Strike"):
			var use := "s_gift" if "s_gift" in lv.tip else "s_attack"
			if sign_ != Vector3.INF:
				_steer(sign_)
				await t._frames(6)
			_stop()
			await _press(use)
			await t._frames(20)
			past += 0.9
			continue
		var goal := sign_
		var riddle: Array = lv.missions.filter(func(m): return m is SliceAlike and m.entered and not m.done)
		if not riddle.is_empty(): # he has read the hint, and knows the right one
			for f in riddle[0]._figs:
				if f.real:
					goal = f.at
		if goal == Vector3.INF:
			_stop()
			continue
		var to := goal
		if goal.y < lv.height_at(goal.x, goal.z) + 1.5 and not lv.world.open_way(h.position, goal):
			for q in lv.world.way(h.position, goal):
				to = q
				if _flat(q, h.position) > 1.0:
					break
		if h.mover.perch and _flat(goal, h.position) > 2.0: # in a tree: he looks to the sign, and leaps when the screen names the button
			_steer(goal)
			await t._frames(8)
			past += 0.3
			if "Leap to the next tree" in lv.tip or lv.perch_hints <= 0 and h.mover.perch_ahead(lv.views.way(h._stick())): # or he has done it so often that nobody tells him any more
				await _press("s_jump")
				_steer(goal)
				await t._frames(30)
				past += 1.0
				stood = 0.0
				continue
		stood = stood + step / 30.0 if h.position.distance_to(last) < 0.15 else 0.0
		last = h.position
		if stood > 2.0: # caught on something: he drops what he holds, steps aside and jumps, as anybody would
			stood = 0.0
			_steer(h.position + (goal - h.position).cross(Vector3.UP).normalized() * 6.0)
			await _press("s_jump")
			await t._frames(25)
			past += 1.0
			continue
		_steer(to)
		if _flat(goal, h.position) < 5.0 and goal.y > h.position.y + 1.8: # up there: he climbs at it
			await _press("s_jump")
			_steer(to)
			await t._frames(20)
			past += 0.8
			stood = 0.0
	_stop()
	t._check(true, "seen: %.0f s of %s" % [past, lv.plan.id])
