extends RefCounted
## Is the sign of the goal where the goal is? part=marks level=<id>: goes through the main steps of a level in order, puts him where the step
## before it ended, and looks at what the screen and the maps point to. Every line "WRONG" names the step. In a minute or two for a level, no
## pictures. The robots of part=walk and part=honest carry the watcher below with them: it says how far from the sign a step really ended.
## With a real picture and part=honest "pics=<step>,<step>" [to=<step after>]: play and the large map in these steps, and how the last
## one is ticked off, in shots/marks.

const FAR := 9.0 ## farther from the sign than this, and the step was not done where it pointed

var t: Node
var lv: SliceLevel
var bad := {} ## step -> [what is wrong]
var _step := ""
var _busy := false
var _beside := false ## it watches a robot that plays
var _off := 0.0 ## seconds the map has been turned away from the screen
var _way := {} ## what the watcher knows of the step he is at


func _wrong(step: String, what: String) -> void:
	if not bad.has(step):
		bad[step] = []
	if not what in bad[step]:
		bad[step].append(what)
		print("WRONG %s %s: %s" % [lv.plan.id, step, what])


func _next() -> SliceTask:
	for m in lv.missions:
		if m.d.main and not m.done and not m.waits():
			return m
	return null


## The places the main goal has on the screen just now.
static func places(level: SliceLevel) -> Array:
	for o in level.objectives.list:
		if o.on and not o.get("small", false):
			return o.get("marks", []).map(func(q): return q.at) if o.has("marks") else o.at
	return []


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	await t.main._begin("start")
	lv.hero.max_hp = 99999.0
	lv.hero.hp = 99999.0
	lv.hero.input_enabled = false
	for d in lv.demons:
		d.set_process(false)
	if not lv.plan.boss.is_empty(): # his fight is not asked here; what comes after it is
		lv.camps_broken.append("boss")
	await t._frames(20)
	var n := 0
	while n < 60 and lv.stage == "roam":
		n += 1
		var m := _next()
		if m == null:
			break
		for d in lv.demons:
			if is_instance_valid(d):
				d.set_process(false)
		await t._frames(6)
		if m.done:
			continue
		_look(m)
		var to: Array = m.d.entry if m.d.entry != null else m.d.area
		var end: Array = m.d.get("ends", to)
		m.entered = true
		m._finish()
		lv.stand_at(lv.ground(end))
		for i in 40: # a scene or a talk that begins by itself is not what is asked here
			await t._frames(3)
			if not lv.in_scene():
				break
	t._check(bad.is_empty(), "%s: the sign stands where the goal is, in %d steps%s" % [lv.plan.id, n - 1, "" if bad.is_empty() else "; WRONG in: " + ", ".join(bad.keys())])


func _arg(name_: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(name_ + "="):
			return a.substr(name_.length() + 1)
	return ""


## A picture of play and one of the large map, in the middle of a robot's game; "ticked": the moment after this step is done.
func _pics(name_: String, map := true) -> void:
	_busy = true
	DirAccess.make_dir_recursive_absolute("res://shots/marks")
	var shot := func(what: String) -> void:
		RenderingServer.render_loop_enabled = true
		t.get_viewport().disable_3d = false
		for i in (50 if what == "play" else 3): # the sign glides to its place only while pictures are drawn
			await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/marks/%s-%s-%s.jpg" % [lv.plan.id, name_, what], 0.9)
	await shot.call("play")
	if map:
		RenderingServer.render_loop_enabled = false
		t.main.menu.chart(t.main.menu.pause)
		await t.get_tree().create_timer(1.0).timeout # the page comes in softly
		await shot.call("map")
		t.main.menu.close()
	t.get_viewport().disable_3d = true
	RenderingServer.render_loop_enabled = false # needs --fixed-fps
	_busy = false


func _look(m: SliceTask) -> void:
	var h := lv.hero.position
	var at := places(lv)
	var far := m.area_dist(h)
	if at.is_empty():
		if far > 6.0:
			_wrong(m.id, "no sign, and he is %d m from the place" % roundi(far))
		return
	if at.size() > 2:
		_wrong(m.id, "%d signs at once" % at.size())
	var p: Vector3 = at[0]
	for q: Vector3 in at:
		_place(m.id, q)
	var off := Vector2(p.x - m.d.area[0], p.z - m.d.area[1]).length() - float(m.d.area[2]) if m.d.area.size() > 2 else 0.0
	if off > 14.0 and far > 0.0:
		_wrong(m.id, "the sign %s stands %d m outside the place %s where the step is" % [p.snappedf(0.1), roundi(off), m.d.area])
	_maps(m.id, p)
	if "log" in OS.get_cmdline_user_args():
		print("  %-14s %-7s he %s  sign %s  area %s  on foot %d m, straight %d m" % [m.id, m.d.type, h.snappedf(0.1), at.map(func(q): return q.snappedf(0.1)), m.d.area, roundi(_foot(h, p)), roundi(h.distance_to(p))])


func _foot(a: Vector3, b: Vector3) -> float:
	var out := 0.0
	var was := a
	for q in lv.world.way(a, b):
		out += Vector2(q.x - was.x, q.z - was.z).length()
		was = q
	return out


func _place(step: String, p: Vector3) -> void:
	var y := lv.height_at(p.x, p.z)
	if p.y < y - 0.5:
		_wrong(step, "the sign %s is %.1f m under the ground" % [p.snappedf(0.1), y - p.y])
	if Vector2(p.x, p.z).length() < 0.05 and lv._mission(step) and lv._mission(step).area_dist(p) > 3.0:
		_wrong(step, "the sign stands at 0, 0: a mechanic that does not say where it is (sign_at)")
	if lv.world.rim(p.x, p.z) > 6.0 and not (lv._mission(step) and lv._mission(step).area_dist(p) < 1.0): # rocks out in the sea
		_wrong(step, "the sign %s stands outside the land" % p.snappedf(0.1))
	if y < SliceWorld.WATER - 1.5 and p.y < SliceWorld.WATER - 0.5:
		_wrong(step, "the sign %s lies deep under water" % p.snappedf(0.1))
	var floor_: float = lv.world.floor_at(p + Vector3(0, 0.3, 0), 0.6).y
	if p.y - floor_ > 8.0:
		_wrong(step, "the sign %s hangs %.1f m above what he can stand on" % [p.snappedf(0.1), p.y - floor_])


## Is up on the maps up on the screen, just now?
func _maps(step: String, p: Vector3) -> void:
	var h := lv.hero.position
	var v := (p - h) * Vector3(1, 0, 1)
	if v.length() < 3.0 or lv.in_scene():
		return
	v = v.normalized()
	var b := lv.cam.global_basis.x
	var right := Vector2(b.x, b.z).normalized()
	var seen := Vector2(v.x * right.x + v.z * right.y, -(v.x * right.y - v.z * right.x))
	var c: SliceChart = t.main.hud.chart
	var on: Vector2 = c.to_screen(v.x, v.z) if c.has_method("to_screen") else SliceChart.turn(v.x, v.z)
	var off := rad_to_deg(absf(seen.angle_to(on)))
	_off = _off + maxf(lv.get_process_delta_time(), 0.001) if off > 12.0 else 0.0
	if off > 12.0 and (not _beside or _off > 0.4): # a cut of the picture takes the map a moment
		_wrong(step, "the map is turned %d degrees away from the screen" % roundi(off))


# ------------------------------------------------------------------ beside a robot that really plays
## Goes on by itself until the level is gone.
func watch(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	_beside = true
	var pics: Array = Array(_arg("pics").split(",", false))
	var long := 0.0
	var tick := ""
	if not pics.is_empty(): # drawn only for a picture: needs --fixed-fps
		t.get_viewport().disable_3d = true
		RenderingServer.render_loop_enabled = false
	while is_instance_valid(lv) and is_instance_valid(lv.hero) and lv.stage != "won":
		_see()
		if not pics.is_empty() and not _busy and lv.mode == "play" and not lv.in_scene():
			var m := _next()
			if tick != "" and lv.objectives.closing > 0.0 and lv.objectives.closing < 1.3:
				await _pics(tick + "-done", false)
				tick = ""
			elif m and m.id in pics:
				long += lv.get_process_delta_time()
				if long > float(_arg("after") if _arg("after") != "" else "2.5"):
					long = 0.0
					pics.erase(m.id)
					tick = m.id
					await _pics(m.id)
		await t.get_tree().process_frame


func _see() -> void:
	if lv.mode != "play" or lv.in_scene() or lv.stage != "roam":
		return
	var h := lv.hero.position
	var m := _next()
	var id := m.id if m else ""
	if id != _step:
		_told()
		_step = id
		_way = {"none": 0.0, "near": INF, "last": [], "jumps": 0, "most": 0, "t": lv.elapsed, "turned": 0.0, "ring": 0.0, "at": h, "type": m.d.type if m else ""}
	if m == null:
		return
	var dt := lv.get_process_delta_time()
	var at := places(lv)
	_way.at = h
	_way.most = maxi(_way.most, at.size())
	if at.is_empty() and m.d.type != "fight" and not m.d.get("search", false):
		_way.none += dt if lv.story.talk.is_empty() and m.area_dist(h) > 2.0 else 0.0
	if at.is_empty():
		return
	var near: float = at.map(func(p): return Vector2(p.x - h.x, p.z - h.z).length()).min()
	if near < _way.near:
		_way.near = near
	_way.end = near
	if not _way.last.is_empty() and at[0].distance_to(_way.last[0]) > 4.0:
		_way.jumps += 1
	_way.last = at
	_maps(id, at[0])
	if lv.guide.marks() and not lv.guide.aside:
		var off: float = at.map(func(p): return Vector2(p.x - lv.guide.place.x, p.z - lv.guide.place.z).length()).min()
		if off > 2.5:
			_way.ring = maxf(_way.ring, off)


func _told() -> void:
	if _step == "" or _way.is_empty():
		return
	var w := _way
	print("SIGN %s %s %s: ended %.1f m from the sign (nearest ever %.1f), moved over %d times in %.0f s, most at once %d, without a sign %.0f s, ring on the ground elsewhere %.0f m; he was at %s, sign %s" % [lv.plan.id, _step, w.type,
		w.get("end", -1.0), w.near if w.near < INF else -1.0, w.jumps, lv.elapsed - w.t, w.most, w.none, w.ring, w.at.snappedf(0.1), w.last.map(func(q): return q.snappedf(0.1))])
	var m := lv._mission(_step)
	if w.near < INF and w.near > FAR and not (m and (m.d.get("search", false) or m.d.type == "fight" or m.d.type in ["scene", "reach", "talk"] and m.area_dist(w.last[0]) < 1.0)): # those begin at the edge of their place
		_wrong(_step, "it ended, and he was never nearer to the sign than %d m" % roundi(w.near))
	if w.ring > 2.5:
		_wrong(_step, "the ring on the ground is %d m from the sign" % roundi(w.ring))
	if w.none > 8.0:
		_wrong(_step, "%d seconds without any sign" % roundi(w.none))
