class_name SliceMarks
extends SliceTask
## The task "marks": touch every mark, on the ground, on a bough or a roof.
##   secs > 0: a timed run. He starts it at the entry; the marks come one
##             after the other, and the way must be done before the time is up.
##   secs = 0: a gathering, in any order and with no hurry.
## hold: seconds of E at each one ("verb": what the hint says); else a touch is enough.
## by: "blow" when each must be struck (`blows` times), or the name of a gift
##     (gifts/gifts.json) that must reach it.
## rival: {"name", "look", "tint"}: a friend runs the same way in just `secs`.
## what: "garland", "mango", "scared" (vanaras running about),
## "sleepers" (vanaras lying asleep), "dolphin" (caught in a net, moved to the nearest shallow water; use hold), or a name from props.gd.
## people: the look of those who run about or sleep (vanara.gd LOOKS); they do not
## vanish when he has reached them: they stand before him for `stays` seconds and
## then run off, away from him.
## inside: [kind of animal (wildlife.gd), how many]: they sit in each cage and
## run or fly off when it breaks. what: "cage" for birds, "pen" for deer.
## perched: true when every mark hangs in a tree's crown: each is put on the perch of the tree nearest to its place.
## marks: [x, z, metres above the ground (left out: 0)]. what: "garland" (a ring
## of marigolds to go through) or "mango" (a basket of fruit to pick up).

const REACH := 1.9

var left := -1.0 ## seconds still to run; under 0 he does not run
var best := 0.0
var got: Array = [] ## numbers of the marks he has touched
var _nodes: Array[Node3D] = []
var _post: Node3D
var _hits := {}
var _bars := {} ## what stops him at each cage while it is whole
var _held_in := {} ## the animals in each cage
var _fast: Array = [] ## boats that burn
var _friend: SliceVanara
var _off := {} ## people he has reached: when, and the way they will run
const AFTER := {"honeycomb": "honeycomb", "pool": "pool_burnt", "dry_spring": "spring", "pit": "pit_full", "wedge": "", "post": "", "cage": "cage_open", "pen": "pen_open"} ## what stays there when it is done: another thing, or itself
var _wall: SliceWorld.Box ## round one who lies on a bier


func first() -> Dictionary:
	return {"goal": "Touch every garland", "marks": [], "secs": 0.0, "what": "garland", "begin": "Start the run", "late": "Too slow. Try again from the bell",
		"hold": 0.0, "verb": "Take it", "by": "", "blows": 1, "rival": {}, "each": [], "people": "runner", "stays": 0.0, "leaves": "", "guards_first": false, "until": [], "inside": [], "stays_as": [], "perched": false}


func build() -> void:
	super()
	if d.what == "dolphin":
		var there := []
		for m in d.marks:
			there.append(_shallows(m, 0.72, there))
		d.marks = there
	if d.what == "boat" and lv.sea: # they ride at anchor, a few steps out
		d.marks = d.marks.map(func(m): return _shallows(m, 1.5, []))
	for m in d.marks:
		var n := _mango() if d.what == "mango" else _garland() if d.what == "garland" else _scared() if _peopled() else SliceDolphin.new(lv) if d.what == "dolphin" else SliceProps.make(d.what, d.by == "")
		add_child(n)
		n.position = _at(m) + Vector3(0, m[2] if m.size() > 2 else 0.0, 0)
		if m.size() > 3:
			n.rotation.y = deg_to_rad(m[3])
		if d.what == "shroud": # nobody walks over her
			_wall = lv.world.add_box(Vector2(n.position.x, n.position.z), Vector2(1.15, 0.6), n.rotation.y, n.position.y - 0.3, n.position.y + 1.6)
		if d.what == "dolphin":
			n.position.y = SliceWorld.WATER
			n.rotation.y = m[0] * 2.0 + m[1]
		if d.what == "boat" and lv.sea:
			var out: Vector3 = lv.sea.out(n.position.x, n.position.z)
			n.rotation.y = atan2(-out.x, -out.z) + 0.5 * sin(m[1]) # the stem to the land
			lv.world.add_box(Vector2(n.position.x, n.position.z), Vector2(0.6, 1.9), n.rotation.y, SliceWorld.WATER - 0.8, SliceWorld.WATER + 0.45)
		if d.what == "sleepers":
			for v in n.get_children():
				_lies(v)
		_nodes.append(n)
		if d.what in ["cage", "pen"]:
			_lean(n)
			var half := 0.45 if d.what == "cage" else 0.8
			_bars[_nodes.size() - 1] = lv.world.add_box(Vector2(n.position.x, n.position.z), Vector2(half, half), 0.0, n.position.y - 0.5, n.position.y - 0.5)
		if not d.inside.is_empty():
			_held_in[_nodes.size() - 1] = range(int(d.inside[1])).map(func(k): return _captive(n, k))
	if d.secs > 0.0:
		_post = _bell(_at(d.entry))
	_show()


## It stands as the ground slopes, else the high side of its floor is buried.
func _lean(n: Node3D) -> void:
	var g := lv.world.grad(n.position.x, n.position.z)
	n.quaternion = Quaternion(Vector3.UP, Vector3(-g.x, 1.0, -g.y).normalized())


func _captive(cage: Node3D, k: int) -> SliceWildlife:
	var a: SliceWildlife = lv._animal({"kind": d.inside[0], "at": [cage.position.x, cage.position.z]})
	var side := Vector3(0.24, 0.1, 0).rotated(Vector3.UP, 2.4 * k + cage.position.x) if int(d.inside[1]) > 1 else Vector3(0, 0.1, 0)
	a.shut_in(cage, side)
	return a


func start() -> void:
	super()
	if d.perched: # he lands in the ring
		for n in _nodes:
			var best: SliceWorld.Perch
			for p in lv.world.perches:
				if not p.closed and (best == null or Vector2(p.foot.x - n.position.x, p.foot.z - n.position.z).length() < Vector2(best.foot.x - n.position.x, best.foot.z - n.position.z).length()):
					best = p
			if best and Vector2(best.foot.x - n.position.x, best.foot.z - n.position.z).length() < 4.0:
				n.position = best.top
	if _wall:
		_wall.y1 = _wall.y0 + (0.0 if done else 1.9)
	_show()


func _show() -> void:
	_place_all()
	for i in _bars:
		_bars[i].y1 = _bars[i].y0 + (1.95 if _nodes[i].visible and not i in got and not done else 0.0)


func _place_all() -> void:
	for i in _nodes.size():
		if not is_instance_valid(_nodes[i]) or _nodes[i] is SliceDolphin and _nodes[i].free:
			continue
		if i in _off:
			continue
		if i in got and _after(i) != "-":
			_leave(i)
			continue
		if d.what == "boat": # it stays where it lies, burning or not
			_nodes[i].visible = true
			if i in got:
				_burn(i)
			continue
		var on := not done and not i in got and not (lv.mode == "play" and waits() and _wall == null) # she lies there from the beginning
		if d.what == "honeycomb": # a bough grows where it grows
			on = true
		if done and not d.until.is_empty(): # what lay there does not vanish before the film that follows
			on = not lv.story.holds(d.until)
		_nodes[i].visible = on and (d.secs <= 0.0 or (left > 0.0 and i <= got.size() + 1))
		if d.secs > 0.0 and _nodes[i].visible: # the next one shines, the one after it only shows the way
			_nodes[i].scale = Vector3.ONE * (1.0 if i == got.size() else 0.55)


func _next() -> int:
	return got.size()


func goals() -> Array:
	if done or waits():
		return []
	if d.secs > 0.0:
		return [_nodes[_next()].position] if left > 0.0 else [_at(d.entry)]
	var open_ := range(_nodes.size()).filter(func(i): return not i in got).map(func(i): return _nodes[i].position)
	open_.sort_custom(func(a, b): return a.distance_squared_to(lv.hero.position) < b.distance_squared_to(lv.hero.position))
	if not entered and area_dist(lv.hero.position) > 14.0 and lv.hero.position.distance_to(open_[0]) > 14.0:
		return [_at(d.entry)]
	return open_.slice(0, 2) # the nearest; all at once would only be a crowd of arrows


## The sea carries the boats up and down.
func _process(_dt: float) -> void:
	_unbar()
	if done and not d.until.is_empty() and _nodes[0].visible and lv.story.holds(d.until):
		_show()
	if not _off.is_empty():
		_go_off()
	if d.get("what", "") != "boat" or lv.sea == null:
		return
	for i in _nodes.size():
		var n := _nodes[i]
		if not _nodes[i].visible or lv.hero and n.position.distance_squared_to(lv.hero.position) > 3600.0:
			continue
		var f := Vector3(sin(n.rotation.y), 0, cos(n.rotation.y)) * 1.8
		var fore: float = lv.sea.lift(n.position.x + f.x, n.position.z + f.z)
		var aft: float = lv.sea.lift(n.position.x - f.x, n.position.z - f.z)
		n.position.y = SliceWorld.WATER + 0.12 + (fore + aft) * 0.5
		n.rotation.x = -atan2(fore - aft, 3.6) * 0.8
		n.rotation.z = 0.05 * sin(lv.sea.t * 1.3 + i * 2.0)


func _burn(i: int) -> void:
	if i in _fast:
		return
	_fast.append(i)
	for z in [-1.1, 0.2, 1.4]:
		var f := SliceFx.fire(0.9 if z == 0.2 else 0.6, z == 0.2)
		_nodes[i].add_child(f)
		f.position = Vector3(0, 0.45, z)
	lv.audio.play_at("ward", _nodes[i].position, 2.0, 0.6)


func tick(dt: float) -> bool:
	if done:
		return false
	var h := lv.hero
	var near := area_dist(h.position)
	if not entered:
		if near > (3.0 if d.secs <= 0.0 else -INF) and h.position.distance_to(_at(d.entry)) > 6.0 \
				and (d.secs > 0.0 or not _nodes.any(func(n): return n.position.distance_to(h.position) < 6.0)): # some lie far from the middle
			if d.main:
				lv.hud.objective(d.goal)
			return d.main
		_enter()
		_show()
	for n in _nodes:
		if d.what in ["garland", "mango"]:
			n.rotation.y += dt * 0.9
	if d.what == "scared":
		_panic(dt)
	if d.secs > 0.0:
		return _run(dt)
	for i in _nodes.size():
		if i in got or d.by != "" or not _touches(i, 0.9 if d.hold > 0.0 else 0.0):
			continue
		if d.guards_first and foes().any(func(g): return g.position.distance_to(_nodes[i].position) < 14.0):
			lv.tip = "Drive the rakshasas off first"
		elif d.hold <= 0.0 or _held(d.verb, _nodes[i].position, dt, d.hold):
			_take(i)
			break
	if got.size() == _nodes.size():
		_finish()
		_unbar() # at once: the scene that may follow stands on the bare ground
		return false
	if d.by != "":
		_tell(h)
	lv.hud.objective("%s    %d / %d" % [d.goal, got.size(), _nodes.size()])
	return near < 14.0 or d.main


## Does a blow do it? What Agni's fire must burn a burning weapon burns as well,
## so that he need not wait for the gift before each heap.
func _by_blow() -> bool:
	return d.by == "blow" or d.by == "agni" and lv.gifts.burns > 0.0


## The thing beside him that waits for a blow: with no enemy near his blow turns
## to it, wherever the mouse points. INF: there is none.
func to_strike(h: SliceHero) -> Vector3:
	var best := Vector3.INF
	if _by_blow() and entered and not done and not waits():
		for i in _nodes.size():
			var at := _nodes[i].position
			if not i in got and absf(at.y - h.position.y) < 2.5 and h.position.distance_to(at) < minf(3.2, h.position.distance_to(best)):
				best = at
	return best


## Beside one that wants a blow or a god's gift: which button that is. Not while
## somebody is at his throat.
func _tell(h: SliceHero) -> void:
	for i in _nodes.size():
		var at := _nodes[i].position
		if i in got or absf(at.y - h.position.y) > 2.5 or Vector2(at.x - h.position.x, at.z - h.position.z).length() > (8.0 if d.what == "boat" else 2.6 if _by_blow() else 5.0):
			continue
		if lv.demons.any(func(g): return is_instance_valid(g) and not g.dead and not g.unaware() and g.position.distance_to(h.position) < 7.0):
			return
		if _by_blow():
			lv.tip = "[s_attack]  Strike" if d.by == "blow" else "[s_attack]  Strike with the burning weapon"
		elif lv.gifts.now() == d.by:
			lv.tip = "[s_gift]  Use " + SliceGifts.title(d.by) if lv.gifts.ready_share() >= 1.0 else ""
		elif d.by in lv.gifts.have:
			lv.tip = ("Hold [s_gift] and press [s_pick_right]:  change to " if SliceKeys.pad else "Hold [s_gift]  Change to ") + SliceGifts.title(d.by)
		return


func _touches(i: int, more := 0.0) -> bool:
	var chest := lv.hero.position + Vector3(0, 1.0, 0)
	var at := _nodes[i].position + Vector3(0, 1.1, 0)
	return Vector2(chest.x - at.x, chest.z - at.z).length() < REACH + more and absf(chest.y - at.y) < 2.2


## The light has passed over her: stone and cloth are left to the scene that follows.
func _unbar() -> void:
	if _wall and done and _wall.y1 > _wall.y0:
		_wall.y1 = _wall.y0
		_show()


func _take(i: int) -> void:
	got.append(i)
	if _nodes[i] is SliceDolphin:
		_nodes[i].go()
	for a in _held_in.get(i, []):
		a.let_out()
	if _peopled():
		_off[i] = {"at": lv.elapsed + float(d.stays), "dir": _way_off(_nodes[i].position)}
	SliceFx.burst(lv, _nodes[i].position + Vector3(0, 1.1, 0), "gold", Vector3.UP, 0.7)
	lv.audio.tone("bell", -9.0, 1.0 + got.size() * 0.06)
	_show()
	if got.size() - 1 < d.each.size():
		var l: Array = d.each[got.size() - 1]
		lv.hud.say(l[0], l[1], 1.8 + l[1].length() * 0.05)
	if d.secs <= 0.0:
		lv.progress.want()


func struck(h: SliceHero, c: Dictionary) -> void:
	if not _by_blow() or not entered:
		return
	for i in _nodes.size():
		if i in got:
			continue
		var to := (_nodes[i].position - h.position) * Vector3(1, 0, 1)
		if to.length() > float(c.get("range", 2.0)) + 0.8 or absf(_nodes[i].position.y - h.position.y) > 2.5 or to.length() > 1.2 and rad_to_deg(h.forward().angle_to(to)) > 70.0:
			continue
		_hits[i] = _hits.get(i, 0) + (2 if c.dmg >= 22.0 else 1)
		if d.what in ["wedge", "post"]: # every blow drives it deeper
			_nodes[i].position.y -= 0.55 / maxf(d.blows, 1.0) * (2.0 if c.dmg >= 22.0 and _hits[i] <= int(d.blows) else 1.0)
		lv.spark(_nodes[i].position + Vector3(0, 0.9, 0), 1.2)
		SliceFx.burst(lv, _nodes[i].position + Vector3(0, 0.8, 0), "dust", Vector3.UP, 0.8)
		lv.audio.play_at("hit0", _nodes[i].position, -2.0, 0.6)
		lv.hitstop(0.06)
		if _hits[i] >= int(d.blows) or d.by != "blow":
			lv.ground_impact(_nodes[i].position, 0.7)
			_take(i)


func gift_spots(what: String) -> Array:
	return range(_nodes.size()).filter(func(i): return not i in got).map(func(i): return _nodes[i].position) if d.by == what and entered else []


func gifted(what: String, from: Vector3, dir: Vector3, reach: float) -> void:
	if d.by != what or not entered:
		return
	if d.what == "boat": # fire leaps to a boat from the shore
		reach = maxf(reach, 8.0)
	for i in _nodes.size():
		var to := (_nodes[i].position - from) * Vector3(1, 0, 1)
		if not i in got and to.length() < reach + 1.0 and (to.length() < 2.5 or dir.length() < 0.1 or to.normalized().dot(dir) > 0.6):
			_take(i)


func _run(dt: float) -> bool:
	var h := lv.hero
	if left <= 0.0:
		var at := _at(d.entry)
		if h.position.distance_to(at) < 2.4:
			lv.tip = "[s_interact]  " + d.begin
			if Input.is_action_just_pressed("s_interact") and h.input_enabled:
				begin_run()
		if h.position.distance_to(at) > 7.0 and not d.main: # a race he may leave alone has the word only at its bell
			return false
		lv.hud.objective(d.goal + ("    Best %.1f s" % best if best > 0.0 else ""))
		return true
	left -= dt / maxf(Engine.time_scale, 0.01)
	_race()
	if _touches(_next()):
		_take(_next())
		if got.size() == _nodes.size():
			var took: float = d.secs - left
			best = took if best <= 0.0 else minf(best, took)
			left = -1.0
			if is_instance_valid(_friend):
				_friend.play_clip("Idle", 0.3)
				get_tree().create_timer(6.0).timeout.connect(_friend.queue_free)
			lv.hud.toast("%.1f seconds, with %.1f to spare" % [took, d.secs - took])
			_finish()
			return false
	if left <= 0.0:
		stop_run()
		lv.hud.toast(d.late)
		return true
	lv.hud.objective("%s  %d / %d    %.1f s" % [d.goal, got.size(), _nodes.size(), left])
	return true


## Three who run in circles for fear, until he calls them back.
func _scared() -> Node3D:
	var n := Node3D.new()
	for i in 3:
		var v := SliceVanara.new()
		v.set_meta("who", PolyGame.of_crowd(d.people, "", i))
		n.add_child(v)
		v.setup(d.people, [Color("ffffff"), Color("e0c8a8"), Color("c8c0b8")][i])
		v.position = Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * (2.2 if d.what == "scared" else 1.5)
		v.rotation.y = i * 2.1 + 0.6
	return n


func _panic(_dt: float) -> void:
	for i in _nodes.size():
		var n := _nodes[i]
		if i in _off:
			continue
		for j in n.get_child_count():
			var v := n.get_child(j) as SliceVanara
			if v == null:
				continue
			var a := lv.elapsed * 1.4 + j * 2.1 + i
			var p := Vector3(cos(a), 0, sin(a * 1.3)) * 2.4
			var g := n.position + p
			v.position = Vector3(p.x, lv.height_at(g.x, g.z) - n.position.y, p.z)
			v.rotation.y = atan2(-sin(a), cos(a * 1.3))
			v.play_clip("Jog_Fwd", 0.2, 1.5)


## Only once he is in the world: before that nothing moves his limbs.
func _lies(v: SliceVanara) -> void:
	v.play_action("Death_A", 1.0, 0.0)
	v.anim.seek(v.anim.current_animation_length - 0.02, true)
	v.anim.pause()
	v.action_left = 1e9
	if v.eyes:
		v.eyes.active = false


func _peopled() -> bool:
	return d.what in ["scared", "sleepers"]


## The way they run: away from him, over the most even ground.
func _way_off(at: Vector3) -> Vector3:
	var away := (at - lv.hero.position) * Vector3(1, 0, 1)
	away = away.normalized() if away.length() > 0.1 else Vector3.BACK
	var best := away
	var least := INF
	for k in 8:
		var dir := away.rotated(Vector3.UP, TAU * k / 8.0)
		var bad := 1.0 - dir.dot(away)
		var before := lv.height_at(at.x, at.z)
		for step in range(2, 21, 2):
			var y := lv.height_at(at.x + dir.x * step, at.z + dir.z * step)
			bad += maxf(0.0, absf(y - before) - 0.7) * 3.0 + (5.0 if y < SliceCountry.WATER else 0.0)
			before = y
		if bad < least:
			least = bad
			best = dir
	return best


## They stop and look at him, then they run, and are gone when they are far enough.
func _go_off() -> void:
	for i in _off:
		var n := _nodes[i]
		if not n.visible:
			continue
		var gone: float = lv.elapsed - _off[i].at
		var dir: Vector3 = _off[i].dir
		if gone > 4.0:
			n.visible = false
			continue
		for v in n.get_children():
			if not v is SliceVanara:
				continue
			if v.action_left > 1e8: # he has been asleep
				v.action_left = 0.0
				if v.eyes:
					v.eyes.active = true
			if gone < 0.0:
				var to: Vector3 = lv.hero.position - n.position - v.position
				v.rotation.y = lerp_angle(v.rotation.y, atan2(to.x, to.z), 0.15)
				v.play_clip("Idle", 0.25)
				continue
			v.position += dir * 5.5 * get_process_delta_time()
			v.position.y = lv.height_at(n.position.x + v.position.x, n.position.z + v.position.z) - n.position.y
			v.rotation.y = lerp_angle(v.rotation.y, atan2(dir.x, dir.z), 0.2)
			v.play_clip("Jog_Fwd", 0.2, 1.5)


## What stays at a mark that is done: another thing, "" the thing itself, "-" nothing.
## A level may say so for each of its marks: "stays_as": ["-", "spring"].
func _after(i: int) -> String:
	return d.stays_as[i] if i < d.stays_as.size() else AFTER.get(d.what, "-")


## What he has done stays to be seen: the spring that runs again, the wedge driven home.
func _leave(i: int) -> void:
	if _nodes[i].has_meta("left"):
		return
	var at := _at(d.marks[i])
	if _after(i) != "":
		var n := SliceProps.make(_after(i))
		add_child(n)
		_nodes[i].queue_free()
		_nodes[i] = n
	else:
		at.y -= 0.55
	_nodes[i].set_meta("left", true)
	_nodes[i].position = at
	if d.what in ["cage", "pen"]:
		_lean(_nodes[i])
	_nodes[i].visible = true


func begin_run() -> void:
	left = d.secs
	got.clear()
	lv.audio.play_at("bell", _at(d.entry), 0.0, 0.8)
	_show()


## The friend he races is exactly as fast as the clock.
func _race() -> void:
	if d.rival.is_empty():
		return
	if not is_instance_valid(_friend):
		_friend = SliceVanara.new()
		if PolyGame.on:
			_friend.set_meta("who", PolyGame.by_name(d.rival.get("name", "")))
		add_child(_friend)
		_friend.setup(d.rival.get("look", "runner"), Color(d.rival.get("tint", "ffffff")))
	var pts: Array = [_at(d.entry)] + _nodes.map(func(n): return n.position)
	var all := 0.0
	for i in pts.size() - 1:
		all += pts[i].distance_to(pts[i + 1])
	var gone := all * clampf(1.0 - left / float(d.secs), 0.0, 1.0)
	for i in pts.size() - 1:
		var leg: float = pts[i].distance_to(pts[i + 1])
		if gone <= leg or i == pts.size() - 2:
			var p: Vector3 = pts[i].lerp(pts[i + 1], clampf(gone / maxf(leg, 0.01), 0, 1))
			var low := lv.height_at(p.x, p.z)
			var v: Vector3 = p - _friend.position
			var up := p.y - low > 0.6 or low < SliceCountry.WATER
			_friend.position = Vector3(p.x, maxf(low, p.y), p.z)
			if Vector2(v.x, v.z).length() > 0.01:
				_friend.rotation.y = lerp_angle(_friend.rotation.y, atan2(v.x, v.z), 0.2)
			_friend.play_clip("Leap_Fly" if up else "Jog_Fwd", 0.15, 1.6)
			return
		gone -= leg


func stop_run() -> void:
	if is_instance_valid(_friend):
		_friend.queue_free()
	left = -1.0
	got.clear()
	_show()


func _finish() -> void:
	super()
	_show()


func reset() -> void:
	super()
	if d.secs > 0.0 and not done:
		stop_run()


func memory() -> Dictionary:
	var m := super()
	m.got = got.duplicate() if d.secs <= 0.0 else []
	m.best = best
	return m


func recall(s: Dictionary) -> void:
	super(s)
	got = []
	if s.get("got") is Array:
		for i in s.got:
			if int(i) < _nodes.size():
				got.append(int(i))
	best = float(s.get("best", 0.0))
	_show()


# ------------------------------------------------------------------ what they look like
static var _bloom: Array = []


## A ring of marigolds, upright, wide enough to run through.
func _garland() -> Node3D:
	# a gate of welcome: two bamboo poles, marigolds strung between them and down their sides, mango leaves in the string
	var n := Node3D.new()
	var path := PackedVector3Array()
	for side in [-1.0, 1.0]:
		var pole := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.bottom_radius = 0.05
		c.top_radius = 0.04
		c.height = 2.7
		c.radial_segments = 8
		pole.mesh = c
		pole.material_override = _mat(Color(0.36, 0.27, 0.11))
		pole.position = Vector3(side * 1.15, 1.35, 0)
		pole.rotation.z = -side * 0.03
		n.add_child(pole)
		for i in 15: # wound down the pole
			var a := i * 0.75
			path.append(Vector3(side * 1.13 + cos(a) * 0.09, 2.5 - i * 0.125, sin(a) * 0.09))
	for row in 2:
		for i in 25: # and in two bows from one to the other
			var k := i / 24.0
			path.append(Vector3(lerpf(-1.12, 1.12, k), 2.6 - 4.0 * k * (1.0 - k) * (0.30 + 0.34 * row), 0.03 - 0.06 * row))
	var s := SphereMesh.new()
	s.radius = 0.078
	s.height = 0.12
	s.radial_segments = 7
	s.rings = 4
	var leaf := PrismMesh.new()
	leaf.size = Vector3(0.09, 0.28, 0.012)
	for kind in 2:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.roughness = 0.85
		if kind == 0:
			mat.emission_enabled = true
			mat.emission = Color(1.0, 0.42, 0.03)
			mat.emission_energy_multiplier = 0.10
		var mesh: PrimitiveMesh = s if kind == 0 else leaf
		mesh.material = mat
		mm.mesh = mesh
		var at := range(path.size()).filter(func(i): return kind == 0 or i >= 30 and i % 3 == 0)
		mm.instance_count = at.size()
		for m in at.size():
			var i: int = at[m]
			if kind == 0:
				mm.set_instance_transform(m, Transform3D(Basis.from_euler(Vector3(i * 1.7, i * 2.3, i)), path[i]))
				mm.set_instance_color(m, [Color(0.92, 0.46, 0.02), Color(0.86, 0.24, 0.015), Color(0.95, 0.60, 0.05)][i % 3])
			else:
				mm.set_instance_transform(m, Transform3D(Basis.from_euler(Vector3(0.1 * sin(i), 0.3 * sin(i * 2.0), PI + 0.12 * cos(i))), path[i] - Vector3(0, 0.17, 0)))
				mm.set_instance_color(m, Color(0.07, 0.19, 0.04).lightened(0.06 * (i % 2)))
		var show := MultiMeshInstance3D.new()
		show.multimesh = mm
		n.add_child(show)
	_glow(n)
	(n.get_child(-1) as OmniLight3D).light_energy = 0.35
	return n


## A woven basket with mangoes in it.
func _mango() -> Node3D:
	var n := Node3D.new()
	var basket := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.36
	c.bottom_radius = 0.24
	c.height = 0.34
	basket.mesh = c
	basket.material_override = _mat(Color(0.5, 0.33, 0.15))
	basket.position.y = 0.17
	n.add_child(basket)
	for i in 8:
		var f := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.105
		s.height = 0.27
		f.mesh = s
		f.material_override = _mat([Color(0.95, 0.6, 0.06), Color(0.85, 0.32, 0.05), Color(0.6, 0.62, 0.1)][i % 3], 0.45)
		var a := i * 2.4
		f.position = Vector3(cos(a) * 0.17, 0.38 + (0.09 if i < 3 else 0.0), sin(a) * 0.17)
		f.rotation = Vector3(1.2, a, 0.3)
		n.add_child(f)
	_glow(n)
	return n


func _glow(n: Node3D) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.72, 0.3)
	l.light_energy = 1.0
	l.omni_range = 3.2
	l.position.y = 1.2
	n.add_child(l)


## A bronze bell in a wooden frame, where a run begins.
func _bell(at: Vector3) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.position = at + Vector3(1.3, 0, 1.3)
	n.rotation.y = -PI / 4
	var wood := _mat(Color(0.26, 0.15, 0.08))
	for x in [-0.6, 0.6]:
		_rod(Vector3(x, -0.2, 0), Vector3(x, 2.3, 0), 0.07, wood, n)
	_rod(Vector3(-0.85, 2.2, 0), Vector3(0.85, 2.2, 0), 0.07, wood, n)
	var brass := _mat(Color(0.8, 0.52, 0.18), 0.35)
	brass.metallic = 0.7
	for q in [[0.17, 0.25, 0.34, 1.78], [0.25, 0.33, 0.12, 1.55]]:
		var b := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = q[0]
		c.bottom_radius = q[1]
		c.height = q[2]
		b.mesh = c
		b.material_override = brass
		b.position.y = q[3]
		n.add_child(b)
	lv.world.add_box(Vector2(n.position.x, n.position.z), Vector2(0.7, 0.12), n.rotation.y, at.y - 0.3, at.y + 2.3)
	return n
