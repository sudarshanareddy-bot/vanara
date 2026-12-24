extends RefCounted
## The kinds of tasks, played through on The Mango Groves (part=tasks) in the
## order of its file. A simple robot runs from place to place; whoever
## bars the way is struck down.

var t: Node
var lv: SliceLevel
var h: SliceHero


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	t._check(lv.plan.id == "mango_groves", "the level is chosen by its name")
	t._check(lv.missions.size() == 5 and lv.plan.boss.is_empty(), "five tasks, no boss")
	h.max_hp = 9999.0
	h.hp = 9999.0
	var by := {}
	for m in lv.missions:
		by[m.id] = m
	var only := OS.get_cmdline_user_args()
	t._check(by.thief.waits() and by.keeper.waits() and not by.baskets.waits(), "each waits for the one before")
	if not "half=2" in only:
		await _race(by.bell_run)
		await _gather(by.baskets)
		await _chase(by.thief)
	else:
		by.baskets.done = true
		by.thief.recall({"done": true, "entered": true})
	if not "half=1" in only:
		await _escort(by.keeper)
		await _defend(by.harvest_lamp)
		for i in 400:
			if lv.stage == "won":
				break
			await t._frames(1)
		t._check(lv.stage == "won", "with the last of them the level is won")
	_stop()


# ------------------------------------------------------------------ the robot
func _stop() -> void:
	for a in ["s_left", "s_right", "s_up", "s_down"]:
		Input.action_release(a)


## Runs towards a place, one step of play.
func _towards(p: Vector3) -> void:
	var to := p
	if not lv.world.open_way(h.position, p):
		var way := lv.world.way(h.position, p)
		for q in way:
			to = q
			if Vector2(q.x - h.position.x, q.z - h.position.z).length() > 1.0:
				break
	var v := (to - h.position) * Vector3(1, 0, 1)
	var right := v.normalized().dot(Vector3(-1, 0, 1).normalized()) # the camera looks across the map
	var up := v.normalized().dot(Vector3(1, 0, 1).normalized())
	_stop()
	if v.length() > 0.4:
		Input.action_press("s_right" if right > 0 else "s_left", absf(right))
		Input.action_press("s_up" if up > 0 else "s_down", absf(up))
	await t._frames(2)


func _go(p: Vector3, near := 1.2, secs := 20.0) -> bool:
	for i in int(secs * 30):
		if Vector2(p.x - h.position.x, p.z - h.position.z).length() < near:
			_stop()
			return true
		await _towards(p)
	_stop()
	return false


func _put(p: Vector3) -> void:
	h.position = lv.world.collide(lv.ground([p.x, p.z]), 0.5).p
	h.mover.place(h.position)
	await t._frames(3)


func _press_e() -> void:
	Input.action_press("s_interact")
	await t._frames(3)
	Input.action_release("s_interact")
	await t._frames(3)


func _slay(foes: Array) -> void:
	for f in foes:
		if is_instance_valid(f) and not f.dead:
			f.take_hit(99999.0, h.position)


# ------------------------------------------------------------------ the tasks
func _race(m: SliceMarks) -> void:
	await _put(m._at(m.d.entry) + Vector3(0.5, 0, 0))
	await _press_e()
	t._check(m.left > 0.0, "the bell starts the run")
	await _put(m._at(m.d.entry) + Vector3(-1, 0, -1))
	await t._frames(20)
	t._check(m.got.is_empty() and not m.done, "standing still wins nothing")
	m.left = 0.01
	await t._frames(3)
	t._check(m.left < 0.0 and not m.done, "too late: the run is over, and can begin again")
	await _put(m._at(m.d.entry))
	await _press_e()
	var from := lv.elapsed
	while m.left > 0.0 and not m.done:
		await _towards(m._nodes[m._next()].position)
	_stop()
	t._check(m.done, "it can be run in time by a runner who never sprints or leaps (%.1f s of %d)" % [lv.elapsed - from, m.d.secs])
	if not m.done:
		print("    got ", m.got)


func _gather(m: SliceMarks) -> void:
	await _put(m._at(m.d.entry))
	t._check(m.entered, "gathering begins when he comes near")
	for i in m._nodes.size():
		if i == 2:
			var had := m.got.size()
			var kept: Dictionary = JSON.parse_string(JSON.stringify(m.memory()))
			m.got = []
			m.recall(kept)
			t._check(had >= 2 and m.got.size() == had, "a save keeps the baskets")
		t._check(await _go(m._nodes[i].position), "basket %d can be reached" % (i + 1))
		await t._frames(3)
	t._check(m.done, "all baskets are in")


func _chase(m: SliceChase) -> void:
	await _put(m._at(m.d.entry))
	t._check(not m.waits() and is_instance_valid(m.runner), "the thief is there")
	for i in 600:
		if "oil" in lv.story.said:
			break
		await t._frames(1)
	t._check("oil" in lv.story.said and not m.done, "Dadhimukha cries thief while there is a thief to catch")
	await _go(m.runner.position, 6.0)
	t._check(m._on, "he runs when he sees Angada")
	# somebody who stands still loses him
	var who := m.runner
	for i in 3000:
		if m._back > 0.0 or not is_instance_valid(who):
			break
		await t._frames(2)
	t._check(m._back > 0.0, "left alone, he gets away (leg %d)" % m._leg)
	await t._frames(60 * 5)
	t._check(is_instance_valid(m.runner) and not m.done, "and can be found again")
	# now in earnest
	var began := lv.elapsed
	var blow := 0.0
	var near := 99.0
	while not m.done and lv.elapsed - began < 60.0:
		if is_instance_valid(m.runner) and not m.runner.dead:
			var far := m.runner.position.distance_to(h.position)
			near = minf(near, far)
			blow -= 1.0
			if m._on and far < 2.6 and blow <= 0.0:
				blow = 25.0
				m.runner.take_hit(20.0, h.position)
			await _towards(m.runner.position)
		else:
			await t._frames(2)
		_slay(m._helpers)
	_stop()
	t._check(m.done, "a runner on foot catches him (%.1f s, leg %d, nearest %.1f m)" % [lv.elapsed - began, m._leg, near])


func _escort(m: SliceEscort) -> void:
	await _put(m._at(m.d.entry) + Vector3(0, 0, 1))
	t._check(m.who != null and m.entered, "Dadhimukha waits under his tree")
	await _put(m.who.position + Vector3(1.2, 0, 0))
	await _press_e()
	t._check(m._going, "he sets out")
	var hurt := false
	var lost := false
	var began := lv.elapsed
	while not m.done and lv.elapsed - began < 150.0:
		if not hurt and m._sent.size() == 1:
			var foe: SliceDemon = m._all[0]
			for i in 900:
				if m.ward.hp < m.ward.max_hp - 5.0:
					break
				await t._frames(1)
			hurt = true
			t._check(m.ward.hp < m.ward.max_hp, "rakshasas go for him")
			t._check(is_instance_valid(foe) and foe.prey == m.ward, "and not for Angada first")
			m.ward.hit(9999.0)
			await t._frames(4)
			lost = m._all.is_empty() and m.ward.hp == m.ward.max_hp and not m.done
			t._check(lost, "struck down, he stands again a little way back")
		_slay(m._all)
		if hurt and is_instance_valid(m.who): # and whoever happens by, as any player would
			_slay(lv.demons.filter(func(g): return is_instance_valid(g) and not g.dead and g.position.distance_to(m.who.position) < 9.0))
		if m.who and is_instance_valid(m.who):
			if m.who.position.distance_to(h.position) > 4.0:
				await _towards(m.who.position)
				continue
		_stop()
		await t._frames(2)
	_stop()
	t._check(m.done, "he reaches the great lamp (%.0f s, point %d of %d; he %s, Angada %s, afraid %s, near him %s)" % [lv.elapsed - began, m._leg, m.d.path.size(), m.who.position if is_instance_valid(m.who) else null, h.position, m._foe_near(), lv.demons.filter(func(g): return is_instance_valid(g) and not g.dead and g.position.distance_to(m.who.position) < 14.0).map(func(g): return [g.name, g.kind if "kind" in g else "", g.state, g.position, g in m._all])])


func _defend(m: SliceDefend) -> void:
	await _put(m.ward.position + Vector3(0, 0, -1.8))
	await _press_e()
	t._check(m.on(), "he lights the lamp")
	for i in 60 * 40: # nobody defends it
		if m.ward.hp < m.ward.max_hp:
			break
		await t._frames(1)
	t._check(m.ward.hp < m.ward.max_hp, "they strike at it")
	m.ward.hit(9999.0)
	await t._frames(3)
	t._check(not m.on() and not m.done and m.foes().is_empty(), "broken: he may light it again")
	await _put(m.ward.position + Vector3(0, 0, -1.8))
	await _press_e()
	var began := lv.elapsed
	while not m.done and lv.elapsed - began < 90.0:
		await t._frames(20)
		_slay(m._all)
	t._check(m.done, "three waves beaten, the lamp still burns (%.0f s)" % (lv.elapsed - began))
