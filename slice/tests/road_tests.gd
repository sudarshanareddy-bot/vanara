extends RefCounted
## The Road of the Wounded from its start to its end by a robot with the real buttons: it is never set down, no step is marked done,
## nobody is slain for it. It points with the mouse's place (aim.fixed); everything else are keys. Level rw_road_2.
##   tools/check.sh road:rw_road_2     EXTRA="--blocky old-world from=raid_3" begins at that step (to look for a fault; that proves nothing)
##   "to=viaduct" stops after it, "log" tells more

const SECS := {"ledges": 120.0, "gap": 150.0, "block": 90.0, "viaduct": 200.0, "barrier": 90.0, "chute": 90.0, "arrows": 160.0, "top": 90.0}
const STARTS := {"one_step": 8.6, "boss": 236, "ledges": 12, "raid_1": 38, "five": 43, "gap": 45, "raid_2": 70, "block": 86, "raid_torrent": 106, "viaduct": 124, "raid_3": 157, "wall": 163, "barrier": 170, "raid_4": 171, "chute": 174, "arrows": 190, "horseman": 225, "letter": 226, "top": 228}

var t: Node
var lv: SliceLevel
var h: SliceHero
var g: SlicePowers
var road: SliceExtra
var row: Node3D
var falls := 0
var parried := 0
var log_ := false
var _dead := false
var _busy := 0
var _plans := {}


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	h = lv.hero
	g = lv.gifts
	seed(7)
	SliceKeys.pad = false
	lv.using_pad = false
	log_ = "log" in OS.get_cmdline_user_args()
	if lv.mode != "play":
		lv.start_play()
	for x in lv.extras:
		if x.id == "road":
			road = x
	if road == null:
		await _flight()
		return
	row = road.row
	h.parry.met.connect(func(_f, _c): parried += 1)
	await t._frames(90)
	var last := ""
	for w in OS.get_cmdline_user_args():
		if w.begins_with("pics="):
			_pic = float(w.substr(5))
			_pics_run()
		if w.begins_with("from="):
			_pic_of = w.substr(5) + "_"
		if w.begins_with("from="):
			await _from(w.substr(5))
		if w.begins_with("to="):
			last = w.substr(3)
	var began := lv.elapsed
	for m in lv.missions:
		if m.done and not (m.id == "horseman" and "from=boss" in OS.get_cmdline_user_args()):
			continue
		if m.waits() and m.id != "top" and m.id != "letter":
			t._check(false, "%s cannot begin" % m.id)
			break
		var at := lv.elapsed
		var hp := h.hp
		falls = 0
		parried = 0
		var line := ""
		match m.d.type:
			"fight":
				await _raid(m)
				line = ", %d parries, %d of the row knocked down, health %d to %d" % [parried, row.struck, hp, h.hp]
			"scene": if not m.done: await _scene(m)
			"solve": await _solve(m)
			"champion":
				await _champion(m)
				line = ", %d parries, health %d to %d" % [parried, hp, h.hp]
		t._check(m.done, "%s: %.0f s%s, %d falls%s" % [m.id, lv.elapsed - at, line, falls, "" if m.done else "; row %.1f to %.1f (%s), he at %s %s" % [row.back(), row.front(), row.why, road.where(h.position), h.mover.state]])
		if not m.done or m.id == last:
			break
		if m.id == "horseman":
			parried = 0
			at = lv.elapsed
			falls = 0
			await _boss()
			var won: bool = "boss" in lv.camps_broken
			t._check(won, "Narantaka: %.0f s, %d falls, %d parries, health %d" % [lv.elapsed - at, falls, parried, h.hp])
			if not won or last == "boss":
				return
	if last == "":
		for i in 60 * 100:
			if lv.stage == "won" and not lv.in_scene():
				break
			if lv.in_scene() and not "scenes" in OS.get_cmdline_user_args():
				await _press("s_interact")
			await t._frames(5)
			i += 5
		t._check(lv.stage == "won", "the level is over: %s after %.1f minutes" % [lv.stage, (lv.elapsed - began) / 60.0])


func _pics_run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots/road"))
	while is_instance_valid(lv):
		var a := Time.get_ticks_msec()
		await t._frames(int(_pic * 60.0))
		print("PLAY %d ms" % (Time.get_ticks_msec() - a))
		await _picture()


func _from(id: String) -> void:
	for m in lv.missions:
		if m.id == id or id == "boss" and m.id in ["letter", "top"]:
			break
		m.done = true
		if m.id == "one_step":
			g.lend("vishvakarma")
		elif m.id == "five":
			g.grow("vishvakarma", 2)
		elif m.id == "wall":
			g.grow("vishvakarma", 3)
		elif m.id == "barrier":
			road._open(road.chutes[0])
		elif m.id == "horseman" and id != "boss":
			lv.camps_broken.append("boss")
	row.wake_at(float(STARTS[id]))
	var p: Vector3 = road.at(float(STARTS[id]) - 1.0, -1.7)
	p.y = lv.world.floor_at(Vector3(p.x, 60, p.z), 60.0, false).y
	h.mover.place(p)
	h.position = p
	lv.checkpoint = p
	await t._frames(30)


# ------------------------------------------------------------------ hands and feet
func _press(a: String, long := 3) -> void:
	Input.action_press(a)
	await t._frames(long)
	Input.action_release(a)
	await t._frames(2)


func _steer(v: Vector3) -> void:
	for a in ["s_left", "s_right", "s_up", "s_down"]:
		Input.action_release(a)
	v.y = 0.0
	if v.length() < 0.05:
		return
	var dir := v.normalized()
	var right := dir.dot(lv.views.right())
	var up := dir.dot(lv.views.ahead())
	Input.action_press("s_right" if right > 0 else "s_left", absf(right))
	Input.action_press("s_up" if up > 0 else "s_down", absf(up))


func _watch_falls() -> void:
	if h.dead and not _dead:
		falls += 1
		if log_:
			print("    he falls at %s" % road.where(h.position))
	_dead = h.dead


## Along the road to a place on it, leaping over what is missing. False if he does not get there.
func _to(s: float, l := -1.7, near := 0.7, secs := 30.0) -> bool:
	var n := 0
	var air := 0
	while n < secs * 60.0:
		_watch_falls()
		if h.dead or lv.in_scene():
			_steer(Vector3.ZERO)
			await t._frames(4)
			n += 4
			if lv.in_scene():
				return true
			continue
		var w: Vector2 = road.where(h.position)
		var goal: Vector3 = road.at(s, l)
		if Vector2(goal.x - h.position.x, goal.z - h.position.z).length() < near:
			_steer(Vector3.ZERO)
			return true
		var way := signf(s - w.x)
		var next: float = s if absf(s - w.x) < 2.5 else w.x + 2.5 * way
		var side: float = l
		var gap: Array = road.gap_at(w.x + 3.5 * way)
		if not gap.is_empty() or not road.gap_at(w.x).is_empty(): # over stones he keeps to the middle
			side = clampf(l, -0.5, 0.5)
		_steer(road.at(next, side) - h.position)
		air -= 1
		if h.mover.grounded():
			var here: float = h.position.y
			var ahead: float = road.floor_of(w.x + 0.9 * way)
			if (ahead < here - 1.5 and absf(w.y) < 3.0 or ahead > here + 0.6) and absf(s - w.x) > 0.9:
				Input.action_press("s_jump")
				air = 24
			elif air < 0:
				Input.action_release("s_jump")
		elif air == 20:
			Input.action_release("s_jump")
		elif air == 2 and road.floor_of(road.where(h.position).x + 0.5 * way) == -INF:
			Input.action_press("s_jump")
		elif air == 0:
			Input.action_release("s_jump")
		await t._frames(1)
		n += 1
	_steer(Vector3.ZERO)
	if log_:
		print("    does not come to %.1f, %.1f; he is at %s %s y %.1f" % [s, l, road.where(h.position), h.mover.state, h.position.y])
	return false


func _until(what: Callable, most: float) -> bool:
	var n := 0
	while not what.call():
		_watch_falls()
		await t._frames(2)
		n += 2
		if n > most * 60.0:
			return false
	return true


## The power, as a player uses it: the button, the wheel for the height, the click; held for a wall.
func _raise(s: float, high := 0, l := 0.0, wall := false) -> bool:
	if h.dead or lv.in_scene():
		await t._frames(10)
		return false
	_steer(Vector3.ZERO)
	var before := g.stones()
	if not g.aim.on:
		await _press("s_gift", 2)
	if not g.aim.on:
		return false
	g.aim.fixed = g.aim.on_top(road.at(s, l))
	while g.height != high:
		await _press("s_prev" if g.height < high else "s_next", 2)
	await t._frames(3)
	var ok: bool = g.aim.ok
	if ok:
		await _press("s_attack", 30 if wall else 3)
	elif log_ and g.why != _why_was:
		_why_was = g.why
		print("    not at %.1f: %s" % [s, g.why])
	if g.aim.on:
		await _press("s_gift", 2)
	g.aim.fixed = Vector3.INF
	return ok and g.stones().any(func(m): return not m in before)


var _why_was := ""
var _said_at := 0
var _pic := 0.0
var _pics := 0


## "pics=4": a picture of the play every 4 seconds, in shots/road (needs a window: tools/road_pics.sh). Drawing is off in between.
func _picture() -> void:
	lv.get_viewport().disable_3d = false # "shots" loads without it
	(lv.get_viewport() as Window).content_scale_size = Vector2i(1280, 720)
	(lv.get_viewport() as Window).size = Vector2i(640, 360)
	RenderingServer.render_loop_enabled = true
	for i in 4:
		var a := Time.get_ticks_msec()
		await t._frames(1)
		print("DRAW %d ms, view %s" % [Time.get_ticks_msec() - a, lv.get_viewport().size])
	var im: Image = lv.get_viewport().get_texture().get_image()
	RenderingServer.render_loop_enabled = false
	lv.get_viewport().disable_3d = true
	_pics += 1
	print("%s " % Time.get_time_string_from_system(), "PIC %d at %.0f s, %s" % [_pics, lv.elapsed, road.where(h.position).snapped(Vector2(0.1, 0.1)) if road else h.position])
	im.save_jpg("res://shots/%s/%s%04d.jpg" % ["road_gl" if "gl" in OS.get_cmdline_user_args() else "road", _pic_of, _pics], 0.85)


var _pic_of := ""


# ------------------------------------------------------------------ steps
func _scene(m: SliceTask) -> void:
	var p: Vector2 = road.where(Vector3(m.d.area[0], 0, m.d.area[1]))
	var n := 0
	while not m.done and n < 60 * 130:
		if lv.in_scene():
			_steer(Vector3.ZERO)
			if not "scenes" in OS.get_cmdline_user_args():
				await _press("s_interact")
			await t._frames(10)
			n += 15
		else:
			await _to(p.x, p.y, 1.0, 12.0)
			await t._frames(10)
			n += 60


func _solve(m: SliceTask) -> void:
	var till: float = lv.elapsed + float(SECS[m.id])
	match m.id:
		"ledges":
			await _to(10.8)
			await _raise(13.0)
			await _until(func(): return row.back() > 14.2, 40.0)
			await _to(20.0)
			while not await _raise(23.0) and lv.elapsed < till:
				await t._frames(20)
		"gap":
			await _bridge(46.0, [0, 0, 0, 0, 0, 0], till)
		"block":
			await _to(87.0)
			await _until(func(): return row.why == "gap", 40.0)
			await _raise(90.8, 1)
		"viaduct":
			await _bridge(126.0, [0, 0, 0, 1], till)
			await _bridge(136.4, [1, 0, 0, 0, 1, 2], till)
		"barrier":
			while not m.done and lv.elapsed < till:
				await _to(170.0, -1.4)
				await _raise(175.5, 0, -1.0, true)
				await _until(func(): return m.done, 9.0)
		"chute":
			while not m.done and lv.elapsed < till:
				await _to(171.0, -1.4)
				await _raise(176.0, 0, 2.0, true)
				await _until(func(): return m.done, 20.0)
		"arrows":
			var k := 0
			while k < 4 and lv.elapsed < till:
				if k >= 2:
					await _until(func(): return row.back() > road.d.fire[0].from + 5.7 * (k - 1), 25.0)
				var s: float = road.d.fire[0].from + 5.7 * (k + 0.5)
				await _to(s - 4.5, -1.4, 0.9, 10.0)
				if log_:
					print("    %.1f wall %d: he %s, row %.1f to %.1f %s, stones %s, bowmen %d" % [lv.elapsed, k, road.where(h.position), row.back(), row.front(), row.why, g.stones().map(func(m): return snappedf(road.where(Vector3(m.box.x, 0, m.box.z) if "x" in m.box else Vector3.ZERO).x, 0.1)), road.d.fire[0].at.size()])
				if await _raise(s, 0, 0.0, true):
					k += 1
				else:
					await t._frames(20)
		"top":
			await _to(285.0, -1.7, 1.0, 60.0)
	while not m.done and lv.elapsed < till:
		await t._frames(6)
		_watch_falls()


func _bridge(s: float, high: Array, till: float) -> void:
	await _until(func(): return row.why == "gap" and row.front() > s - 1.0, 60.0)
	var k := 0
	while k < high.size() and lv.elapsed < till:
		var stand: float = s - 0.9
		if road.paved(stand) == -INF:
			stand = s - 1.4
		if absf(road.where(h.position).x - stand) > 1.0:
			await _to(stand, -1.7, 0.6, 10.0)
		if await _raise(s + 1.9 * k + 0.9, high[k]):
			k += 1
		else:
			await t._frames(15)


# ------------------------------------------------------------------ fighting
func _raid(m: SliceTask) -> void:
	var p: Vector2 = road.where(Vector3(m.d.area[0], 0, m.d.area[1]))
	var n := 0
	var till := lv.elapsed + 240.0
	var slope: bool = "slope" in OS.get_cmdline_user_args() # he runs down the slope first: can everybody still get at everybody?
	while not m.done and lv.elapsed < till:
		n += 1
		if slope and m.entered:
			slope = false
			await _to(p.x, -10.5, 0.8, 8.0)
			print("    down the slope: %s, %.1f m under the road" % [road.where(h.position).snapped(Vector2(0.1, 0.1)), road.base - h.position.y])
		if not m.entered:
			await _to(p.x, 1.0, 1.0, 8.0)
			continue
		await _fight(m.foes())
	_steer(Vector3.ZERO)
	while not row.fallen().is_empty() and lv.elapsed < till:
		await _lift(row.fallen()[0])


func _lift(man: Dictionary) -> void:
	var w: Vector2 = road.where(man.v.position)
	await _to(w.x, w.y - 1.0, 0.8, 8.0)
	Input.action_press("s_interact")
	await _until(func(): return not man.down, 2.5)
	Input.action_release("s_interact")
	await t._frames(3)


## One moment of a fight: he parries half of what can be parried, steps aside from some of the rest, and strikes in between.
var _slow := 0

## A sub boss: he walks up to him, fights, and comes back after a fall. A wall of stone at his feet when his cover holds.
func _champion(m: SliceTask) -> void:
	var p: Vector2 = road.where(Vector3(m.d.area[0], 0, m.d.area[1]))
	var till := lv.elapsed + 420.0
	var cast := 0.0
	while not m.done and lv.elapsed < till:
		_watch_falls()
		var b: Variant = lv.boss
		if h.dead or lv.stage != "boss" or not is_instance_valid(b):
			_steer(Vector3.ZERO)
			await t._frames(6)
			if lv.stage != "boss" and not h.dead:
				await _to(p.x, p.y, 2.0, 8.0)
			continue
		if not b.guard.is_empty() and b.broken <= 0.0 and lv.elapsed > cast and b.position.distance_to(h.position) < 6.0 and b.state != "windup":
			cast = lv.elapsed + 5.0
			var w: Vector2 = road.where(b.position)
			await _raise(w.x, 0, w.y)
			print("    a stone at his feet: %s" % ("he is open" if b.broken > 0.0 else "nothing"))
			continue
		await _fight([b])
	_steer(Vector3.ZERO)


func _fight(foes: Array) -> void:
	_watch_falls()
	if h.dead or lv.in_scene():
		_steer(Vector3.ZERO)
		await t._frames(5)
		return
	var near: SliceDemon = null
	var act := ""
	var away := Vector3.ZERO
	for d: SliceDemon in foes:
		if not is_instance_valid(d) or d.dead or d.state in ["dormant"]:
			continue
		var by := d.position.distance_to(h.position)
		if near == null or by < near.position.distance_to(h.position):
			near = d
		if d.state in ["windup", "skim"] and by < 9.0:
			if d.state == "skim" and not d._cut:
				continue
			if not _plans.has(d):
				var dice := randf()
				_plans[d] = "parry" if dice < 0.55 and d.parries() else "dodge" if dice < 0.75 else "none"
			var left: float = d._windup() - d.st_t
			if _plans[d] == "parry" and left < 0.16 or _plans[d] == "dodge" and left < 0.15:
				act = _plans[d]
				away = (h.position - d.position).normalized().rotated(Vector3.UP, 1.2)
				_plans[d] = "done"
		else:
			_plans.erase(d)
	if log_ and int(lv.elapsed / 8.0) != _said_at:
		_said_at = int(lv.elapsed / 8.0)
		print("    %.0f he %s hp %d; %s" % [lv.elapsed, road.where(h.position).snapped(Vector2(0.1, 0.1)), h.hp, foes.filter(func(d): return is_instance_valid(d) and not d.dead).map(func(d): return "%s %s %s %d" % [d.kind, road.where(d.position).snapped(Vector2(0.1, 0.1)), d.state, d.hp])])
	_busy -= 1
	if near == null:
		_steer(Vector3.ZERO)
		await t._frames(5)
		return
	var to := near.position - h.position
	if act == "parry":
		await _press("s_parry")
		_busy = 14
	elif act == "dodge":
		_steer(away)
		await _press("s_dodge")
		_busy = 16
	elif to.length() > 2.2 + near.radius * 0.6:
		_steer(to)
		_slow = _slow + 1 if h.velocity_flat() < 0.8 else 0
		if _slow > 25: # something low stands between them, or he is down the slope: he jumps, as anybody would
			_slow = 0
			await _press("s_jump")
		await t._frames(1)
	elif _busy <= 0:
		_steer(to)
		g.aim.fixed = Vector3.INF
		await _press("s_heavy" if randf() < 0.25 else "s_attack")
		_steer(Vector3.ZERO)
		_busy = 13
	else:
		_steer(Vector3.ZERO)
		await t._frames(1)


func _boss() -> void:
	await _until(func(): return lv.stage == "boss", 20.0)
	var till := lv.elapsed + 420.0
	var said := ""
	var walls := 0
	while not "boss" in lv.camps_broken and lv.elapsed < till:
		_watch_falls()
		var b: Variant = lv.boss
		if h.dead or lv.stage != "boss" or not is_instance_valid(b):
			_steer(Vector3.ZERO)
			await t._frames(10)
			if lv.stage != "boss" and not h.dead: # after a fall he walks back to him
				await _to(250.0, 0.0, 3.0, 10.0)
			continue
		if log_ and b.state != said:
			said = b.state
			print("    %.1f %s %s hp %d of %d, stage %d, felled %d, %.1f m; he %d" % [lv.elapsed, b.state, b.move_id, b.hp, b.max_hp, b.stage, b._shied, b.position.distance_to(h.position), h.hp])
		if b.state == "last_fist":
			t._check(not b.has_node("Horse"), "Narantaka fights his last on foot")
			_steer(Vector3.ZERO)
			if b._dark > (6.0 if _pics > 0.0 else 2.4): # long enough for a picture
				await _press("s_attack")
			await t._frames(4)
		elif b.state in ["ride_off", "emerge"]:
			_steer(Vector3.ZERO)
			await t._frames(2)
		elif b.state in ["lowers", "charge"]:
			if b.state == "lowers" and walls < b._shied + 1 + b._passes and b.st_t > 0.3: # the wall, once the lance is down
				var p: Vector3 = h.position + (b.position - h.position).normalized() * 3.2
				var w: Vector2 = road.where(p)
				if await _raise(w.x, 0, w.y, true):
					walls += 1
			await t._frames(1)
		else:
			walls = b._shied
			await _fight([b])
	_steer(Vector3.ZERO)


# ------------------------------------------------------------------ the first part: Hanuman's flight (level=rw_road_1)
func _flight() -> void:
	await t._frames(60)
	var f: Variant = lv.extras.filter(func(x): return x.id == "flight")[0]
	for w in OS.get_cmdline_user_args():
		if w.begins_with("pics="):
			_pic = float(w.substr(5))
			_pic_of = "flight_"
			_pics_run.call_deferred()
	var seen := ""
	var n := 0
	while lv.stage != "won" and n < 60 * 330:
		n += 2
		if lv.in_scene():
			_steer(Vector3.ZERO)
			if not "scenes" in OS.get_cmdline_user_args():
				await _press("s_interact")
			await t._frames(8)
			n += 13
			continue
		if f.part() != seen:
			seen = f.part()
			print("    %.0f s: %s, he plays %s" % [lv.elapsed, seen, h.me.who])
		var up := 0.0
		match seen:
			"wait":
				var to: Vector3 = Vector3(f.d.at[0], 0, f.d.at[1]) - h.position
				_steer(to if Vector2(to.x, to.z).length() > 1.0 else Vector3.ZERO)
			"press":
				_steer(Vector3.ZERO)
				if f.charge < 1.0:
					Input.action_press("s_jump")
				else:
					Input.action_release("s_jump")
			"far", "hills", "snow":
				up = sin(lv.elapsed * 0.7)
				if "last" in OS.get_cmdline_user_args() and f.pos.x < 2700.0: # only to look at the mountain
					f.pos.x = 2700.0
			"rounds": up = signf(f.sign_at().y - f.man.position.y) if f.found < 3 and absf(f.sign_at().y - f.man.position.y) > 2.0 else 0.0
			"grip":
				Input.action_press("s_interact")
			"home":
				Input.action_release("s_interact")
		if not seen in ["wait", "press"]:
			for q in [["s_jump", up > 0.5], ["s_crouch", up < -0.5]]:
				if q[1]:
					Input.action_press(q[0])
				else:
					Input.action_release(q[0])
		await t._frames(2)
	t._check(f.on, "the flight comes to its end; lights found %d, part %s" % [f.found, f.part()])
	t._check(lv.stage == "won", "the first part is over: %s, %.0f s" % [lv.stage, lv.elapsed])
