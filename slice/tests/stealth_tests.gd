extends RefCounted
## Checks sneaking, hiding, the guards' senses and the Eight Watchers.
##   godot --headless --fixed-fps 60 -- --slice-tests part=stealth

var t: Node
var lv: SliceLevel
var h: SliceHero
var m: SliceMission


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	h = lv.hero
	m = (lv.missions[0] as SliceMission)
	lv.using_pad = true
	_layout()
	await _reachable()
	_alone()
	await _crouch()
	await _sight()
	await _hearing()
	await _hiding()
	await _call_and_grab()
	await _from_behind()
	await _chase()
	await _found_in_the_leaves()
	await _the_mission()


func _wait(sec: float) -> void:
	for i in int(sec * 60):
		await t.get_tree().process_frame


func _press(a: String, sec := 0.05) -> void:
	Input.action_press(a)
	await _wait(sec)
	Input.action_release(a)
	await _wait(0.03)


## Only guards made here take part.
func _alone() -> void:
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()
	lv.trail.clear()


func _guard(at: Vector3, facing: float, kind := "grunt") -> SliceDemon:
	var d := lv._spawn(kind, at, "t", false)
	d.looks = [facing]
	d.stand_guard()
	return d


func _put(at: Vector3, low := false) -> void:
	Engine.time_scale = 1.0
	lv._hitstop_until = 0.0
	lv._slow_until = 0.0
	h.dead = false
	h.max_hp = 1000.0
	h.hp = 1000.0
	h.takedown = {}
	h.position = at
	h.crouching = low
	h.hide_t = 0.0
	await _wait(0.05)


## The nearest open floor for a straight line of sight, by the start of the level.
const OPEN := Vector3(0, 0, 4)


func _layout() -> void:
	for g in m.d.guards:
		var path: Array = g.get("beat", [])
		for p in path if not path.is_empty() else [g.at]:
			var at := Vector3(p[0], lv.height_at(p[0], p[1]), p[1])
			t._check(lv.world.grad(p[0], p[1]).length() < 0.8 and lv.world.collide(at, 0.4).p.distance_to(at) < 0.25, "%s has firm, free ground at %s" % [g.name, p])
	for c in m.captives:
		t._check(lv.world.grad(c.at.x, c.at.z).length() < 0.8 and not lv.world.in_stone(c.at + Vector3(0, 1, 0)), "a scout stands free at %s" % c.at)
	for c in m.d.hides:
		t._check(lv.world.grad(c[0], c[1]).length() < 0.9 and not lv.world.in_stone(Vector3(c[0], lv.height_at(c[0], c[1]) + 0.5, c[1])), "hiding place on open ground at %s, %s" % [c[0], c[1]])


## Every guard who walks gets round his beat without sticking.
func _reachable() -> void:
	var walkers := lv.demons.filter(func(d): return d.group == m.id and not d.beat.is_empty())
	t._check(lv.demons.filter(func(d): return d.group == m.id).size() == 8, "eight watchers stand guard")
	var been := {}
	h.position = Vector3(0, 0, -20)
	for i in 60 * 40:
		if i % 10 == 0:
			for d in walkers:
				for k in d.beat.size():
					if Vector2(d.position.x - d.beat[k].x, d.position.z - d.beat[k].z).length() < 0.8:
						been[[d, k]] = true
		await t.get_tree().process_frame
	for d in walkers:
		var n := 0
		for k in d.beat.size():
			n += 1 if been.has([d, k]) else 0
		t._check(n == d.beat.size(), "a guard walks his whole beat (%d of %d places)" % [n, d.beat.size()])


func _crouch() -> void:
	await _put(OPEN)
	await _press("s_crouch")
	t._check(h.crouching, "the crouch button crouches")
	var at := h.position
	Input.action_press("s_up")
	await _wait(1.0)
	Input.action_release("s_up")
	var far := h.position.distance_to(at)
	t._check(far > 1.8 and far < 3.4, "crouched he goes slowly (%.1f m a second)" % far)
	await _press("s_jump")
	t._check(not h.crouching, "a jump stands him up")
	await _wait(1.0)


func _sight() -> void:
	await _put(OPEN + Vector3(0, 0, 9))
	var d := _guard(OPEN, 0.0)
	await _wait(0.4)
	t._check(d.noticing and d.state == "guard", "a guard starts to notice him in the open (%.2f)" % d.aware)
	await _wait(2.8)
	t._check(d.state in ["chase", "windup"], "and then comes for him (%s)" % d.state)
	_alone()
	await _put(OPEN + Vector3(0, 0, 9), true)
	d = _guard(OPEN, 0.0)
	await _wait(2.0)
	t._check(d.state == "guard" and d.aware == 0.0, "crouched at that distance he is not seen")
	_alone()
	await _put(OPEN + Vector3(0, 0, -5))
	d = _guard(OPEN, 0.0)
	await _wait(1.5)
	t._check(d.state == "guard" and d.aware == 0.0, "nor standing behind his back")
	_alone()
	# a wall between them
	var b := lv.world.boxes.filter(func(x): return x.y1 - lv.height_at(x.c.x, x.c.y) > 2.5 and x.h.y > 1.5 and x.h.x < 1.0)[0] as SliceWorld.Box
	var side := b.world_dir(Vector2(1, 0))
	var a := b.world(Vector2.ZERO, 0) + side * 2.5
	var c := b.world(Vector2.ZERO, 0) - side * 3.0
	a.y = lv.height_at(a.x, a.z)
	c.y = lv.height_at(c.x, c.z)
	t._check(not lv.world.sees(a + Vector3(0, 1.6, 0), c + Vector3(0, 1.3, 0)), "nobody sees through a wall")


func _hearing() -> void:
	await _put(OPEN + Vector3(0, 0, -4))
	var d := _guard(OPEN, 0.0)
	lv.noise(h.position, SliceSenses.LANDING)
	await _wait(0.2)
	t._check(d.aware > 0.0 and d.state in ["guard", "suspect"], "a guard hears a heavy landing behind him")
	lv.noise(OPEN + Vector3(0, 0, 7), SliceSenses.STONE)
	lv.noise(OPEN + Vector3(0, 0, 7), SliceSenses.STONE)
	h.position = Vector3(0, 0, -20)
	await _wait(4.5)
	t._check(d.position.z > OPEN.z + 3.0, "a stone draws him to where it fell (%.1f m)" % (d.position.z - OPEN.z))
	await _wait(12.0)
	t._check(d.state == "guard" and d.position.distance_to(d.home) < 1.0, "and he goes back when nothing is there (%s)" % d.state)
	_alone()


func _hide() -> Vector3:
	var at := Vector3(0, 0, 9)
	if not lv.world.cover_at(at.x, at.z):
		lv.world.add_cover(at.x, at.z, 1.6)
	return Vector3(at.x, lv.height_at(at.x, at.z), at.z)


func _hiding() -> void:
	var leaves := _hide()
	await _put(leaves, true)
	await _wait(0.4)
	t._check(h.hidden(), "crouched in the leaves he is hidden")
	var d := _guard(leaves + Vector3(0, 0, -4.5), 0.0)
	await _wait(2.5)
	t._check(d.state == "guard" and d.aware == 0.0, "and a guard four steps away sees nothing")
	h.crouch(false)
	await _wait(1.6)
	t._check(d.aware > 0.3 or not d.unaware(), "until he stands up (%.2f)" % d.aware)
	_alone()


func _call_and_grab() -> void:
	var leaves := _hide()
	await _put(leaves, true)
	await _wait(0.4)
	var d := _guard(leaves + Vector3(1.0, 0, -7.0), PI)
	var o := _guard(leaves + Vector3(1.0, 0, -11.5), PI)
	await _wait(0.1)
	await _press("s_call")
	await _wait(0.3)
	t._check(d.state == "suspect" and o.state == "guard", "the call brings one guard, not two")
	var came := false
	for i in 60 * 10:
		await t.get_tree().process_frame
		if not h._silent_prey().is_empty():
			came = true
			break
	t._check(came, "he comes within reach (%.1f m)" % d.position.distance_to(h.position))
	await _press("s_interact")
	await _wait(2.2)
	t._check(not is_instance_valid(d) or d.dead, "and is taken without a sound")
	t._check(o.state == "guard" and h.takedown.is_empty() and h.mover.grounded(), "the other one never knew")
	t._check(h.hidden() or h.crouching, "he is still low in the leaves")
	_alone()


func _from_behind() -> void:
	await _put(OPEN + Vector3(0, 0, -1.6), true)
	var d := _guard(OPEN, 0.0)
	await _wait(0.3)
	t._check(not h._silent_prey().is_empty(), "a guard can be taken from behind")
	d.looks = [PI]
	d._goal_yaw = PI
	d.facing = PI
	t._check(h._prey_beside().is_empty(), "but not from in front")
	_alone()


func _chase() -> void:
	await _put(OPEN + Vector3(0, 0, 9))
	var d := _guard(OPEN, 0.0)
	d.known = h.position
	d.rouse()
	await _wait(0.3)
	# gone behind his back in one stride: he must lose him, search, and give up
	h.position = Vector3(-17, 0, -13)
	await _wait(2.5)
	t._check(d.lost > 1.0, "out of sight he loses him (%s, %.1f s)" % [d.state, d.lost])
	await _wait(5.0)
	t._check(d.state == "search", "and searches where he was last (%s)" % d.state)
	await _wait(SliceSenses.SEARCH + 14.0)
	t._check(d.state == "guard", "then goes back on guard (%s)" % d.state)
	t._check(d.wary > 0.0 or d.st_t > 5.0, "but stays watchful")
	_alone()


func _found_in_the_leaves() -> void:
	var leaves := _hide()
	await _put(leaves, true)
	await _wait(0.4)
	var d := _guard(leaves + Vector3(0, 0, -8), 0.0)
	d.known = leaves
	d._begin_search()
	var found := false
	for i in 60 * 12:
		await t.get_tree().process_frame
		if d.state in ["chase", "windup"]:
			found = true
			break
	t._check(found, "whoever stays where they saw him last is found")
	_alone()


## Rushing in: the camp calls together, gets fiercer while he fights, cools
## down when he runs, and has its men back after a fall.
func _camp_as_one() -> void:
	var post: SliceDemon = m._posts["gate"]
	await _put(post.position + Vector3(3, 0, 0))
	post.known = h.position
	post.rouse(false)
	var life := 0.0
	while not m._cried and life < 7.0: # if he strikes first he must draw breath again
		h.hp = 1000.0
		await _wait(0.1)
		life += 0.1
	t._check(m._cried and life > 1.0, "whoever sees him calls the whole camp a breath later (%.1f s)" % life)
	t._check(is_equal_approx(m.fury(), 1.0), "nobody is fierce before a blow has fallen")
	m.heat = 0.0
	for i in 30:
		h.hp = 1000.0
		m._blow_t = 3.0
		await _wait(0.2)
	var hot := m.heat
	t._check(hot > 4.0, "a fight in their sight heats them up (%.1f)" % hot)
	m._blow_t = 0.0
	for i in 10:
		h.hp = 1000.0
		await _wait(0.2)
	t._check(m.heat < hot - 1.0, "running cools them down (%.1f)" % m.heat)
	m._posts["gate"].die(Vector3.ZERO)
	await _wait(0.1)
	lv._respawn()
	lv._respawn_t = -1.0
	await _wait(0.2)
	t._check(not m._posts["gate"].dead and m._gone.is_empty(), "after a fall another stands in the place of the slain")
	t._check(m.heat == 0.0 and not m._cried and not m.alarm, "and the camp is calm")
	m._posts["gate"].die(Vector3.ZERO)
	m._gone = m._empty_posts()
	m.reset()
	t._check("gate" in m._empty_posts(), "whom he slew before a checkpoint stays slain")


func _the_mission() -> void:
	m.seen = false
	m.start()
	var way := m._ground(m.d.entry[0], m.d.entry[1])
	await _put(way, true)
	await _wait(0.3)
	t._check(m.entered and lv.checkpoint.distance_to(way) < 1.0, "the task begins at the ruin, with a checkpoint")
	var watch := lv.demons.filter(func(d): return d.group == m.id)
	t._check(watch.all(func(d): return d.state == "guard"), "and nobody sees him there")
	# seen: somebody runs for the drum
	watch[2].known = h.position
	watch[2].rouse()
	var ran := false
	for i in 60 * 8:
		await t.get_tree().process_frame
		ran = ran or watch.any(func(d): return is_instance_valid(d) and d.state == "to_drum")
		if m.alarm:
			break
	t._check(ran, "once they know, one runs for the drum")
	await _wait(6.0)
	t._check(m.alarm and lv.demons.filter(func(d): return is_instance_valid(d) and d.group == m.id).size() == 11, "the alarm brings three more")
	h.hp = 1.0
	h.invuln = 0.0
	h.dodge_t = 0.0
	h.take_hit(50, h.position + Vector3(0, 0, 1))
	lv._respawn()
	lv._respawn_t = -1.0
	await _wait(0.2)
	for d in lv.demons:
		if is_instance_valid(d) and d.group == m.id and not (d.unaware() or d.state in ["emerge", "dormant"]):
			print("    still up: ", d.state, " ", d.position, " home ", d.home, " st ", d.st_t, " aware ", d.aware)
	t._check(lv.demons.all(func(d): return not is_instance_valid(d) or d.group != m.id or d.unaware() or d.state in ["emerge", "dormant"]), "after a fall they stand guard again")
	await _camp_as_one()
	_alone()
	await _put(m.drum.position + Vector3(0, 0, 1.6), true)
	await _press("s_interact", 1.4)
	t._check(m.drum_cut, "the drum can be cut")
	m.alarm = false
	for c in m.captives:
		await _put(c.at + Vector3(sin(c.node.rotation.y), 0, cos(c.node.rotation.y)) * 1.2, true)
		await _press("s_interact", 1.4)
		t._check(c.free, "a scout is untied (%s, he stands at %s)" % [c.at, h.position])
		if not m.done:
			t._check(lv.world.cover_at(lv.checkpoint.x, lv.checkpoint.z) and lv.checkpoint.distance_to(c.at) < 6.0, "he would start again from the leaves nearby (%.1f m)" % lv.checkpoint.distance_to(c.at))
			lv._respawn()
			lv._respawn_t = -1.0
			await _wait(1.5)
			t._check(not h.crouching and not m.seen, "he stands there upright, and nobody looks until he stirs")
			await _press("s_crouch", 0.1)
			await _wait(0.5)
			t._check(h.hidden() and not m.seen, "one press, and he is hidden")
	h.crouching = false
	await _put(Vector3(m.d.hides[0][0], 0, m.d.hides[0][1]), false)
	await _wait(0.6)
	t._check(lv.world.cover_at(h.position.x, h.position.z) and not h.crouching and not h.hidden(), "walking into leaves never makes him crouch")
	t._check(m.done and lv.scouts_freed, "all three free: the task is done")
	await _wait(3.5)
	t._check(m.captives.all(func(c): return not is_instance_valid(c.who)), "and they are away through the trees")
