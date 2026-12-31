extends RefCounted
## Indrajit under the great banyan (slice/boss/leaf_stalker.gd, extras/great_banyan.gd): leaves move under him, a wall catches his arrow and he
## stands still, a blow where the leaves move finds him, beaten he hides for good, and only the trunk ends it.   tools/check.sh leaves:rw_rite_2

var t: Node
var lv: SliceLevel
var h: SliceHero
var tree: SliceExtra


func _secs(s: float) -> void:
	await t._frames(int(s * 60.0))


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	h = lv.hero
	if lv.mode != "play":
		lv.start_play()
	for x in lv.demons.duplicate():
		x.queue_free()
	lv.demons.clear()
	for m in lv.missions:
		m.done = true
		m.entered = true
	for x in lv.extras:
		if x.id == "tree":
			tree = x
		elif x.has_method("finish"):
			x.on = true
	var c := lv.plan.boss_at
	h.mover.place(lv.ground([c.x, c.z - 6.0]) + Vector3(0, 0.1, 0))
	h.position = h.mover.pos
	await t._frames(10)
	if lv.stage != "boss":
		lv._start_boss()
	lv.arena.told.intro = true
	lv.arena.skip_intro()
	await _secs(1.0)
	var v: SliceBoss = lv.boss
	t._check(v is SliceLeafStalker and v.tree == tree, "the unseen one knows the tree")
	h.max_hp = 99999.0
	h.hp = h.max_hp
	v.begin("leaves")
	var from := v.position
	await _secs(1.6)
	t._check(v.unseen() and not v.model.visible and v.position.distance_to(from) > 2.0, "nobody sees him, and he walks (%.1f m)" % v.position.distance_to(from))
	t._check(tree._trod.size() >= 3, "the leaves move under his feet (%d steps)" % tree._trod.size())
	var last: Vector4 = tree._trod[0]
	t._check(Vector2(last.x - v.position.x, last.z - v.position.z).length() < 1.6, "right where he is")
	v.take_hit(30.0, h.position)
	t._check(v.state == "exposed" and not v.hidden, "struck there he stands open")
	await _secs(1.0)
	# a wall before Angada
	var g: SlicePowers = lv.gifts
	v.begin("leaves")
	v.move = v.move.duplicate()
	v.move.wind = 3.0 # time to raise it by the real buttons
	while v._phase == "walk":
		await t._frames(2)
	var mid := h.position.lerp(v.position, 0.45)
	if not g.aim.on:
		g.choose_aim()
	g.aim.fixed = g.aim.on_top(mid)
	await t._frames(4)
	Input.action_press("s_attack")
	await _secs(0.6)
	Input.action_release("s_attack")
	var stopped := false
	for i in 200:
		await t._frames(1)
		if v._phase == "fooled":
			stopped = true
			break
	t._check(g.stones().size() > 0, "a wall stands between the two")
	t._check(stopped, "it stops his arrow, and he stands still (%s)" % v._phase)
	var where := v.position
	await _secs(1.2)
	t._check(v.position.distance_to(where) < 0.05 and not tree._trod.is_empty(), "his place gives him away")
	v.take_hit(30.0, h.position)
	t._check(v.state == "exposed", "found")
	g.clear()
	g.put_away() if g.has_method("put_away") else null
	# the end
	v._to_his_knees()
	await _secs(0.5)
	t._check(v.has_gone() and not v.dead and v.hidden, "beaten he goes into hiding")
	v.take_hit(500.0, h.position)
	t._check(not v.dead and lv.stage == "boss", "and no blow in the air ends it")
	h.mover.place(tree.position + Vector3(0, 0.1, -3.6))
	h.position = h.mover.pos
	h.facing = 0.0
	await t._frames(3)
	tree.struck(h, {})
	t._check(v.dead and lv.stage == "won", "the trunk shows him (%s)" % lv.stage)
	await _secs(2.0)
	t._check(lv.in_scene(), "and Lakshmana's scene begins")
