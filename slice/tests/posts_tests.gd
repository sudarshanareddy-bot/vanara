extends RefCounted
## Indrajit's rings (extra fed_posts): wrong ways light up again, the thought-out way ends each ring. The blow is the real button,
## the stones are raised with the real buttons.   tools/check.sh posts:rw_rite_2

var t: Node
var lv: SliceLevel
var g: SlicePowers


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	g = lv.gifts
	SliceKeys.pad = false
	if lv.mode != "play":
		lv.start_play()
	await t._frames(20)
	for x in lv.demons.duplicate():
		x.process_mode = Node.PROCESS_MODE_DISABLED
		x.position.y -= 60.0
	var r := {}
	for x in lv.extras:
		if x.get_script().resource_path.ends_with("fed_posts.gd"):
			r[x.id] = x
	# a chain: from its end it lights again, from its beginning not
	var a = r.chain
	await _hit(a, 2)
	t._check(not a.posts[2].lit, "a blow puts a post out")
	await t._frames(100)
	t._check(a.posts[2].lit, "and what feeds it lights it again")
	for i in 3:
		await _hit(a, i)
	await t._frames(5)
	t._check(a.on, "chain: from its beginning it stays dark")
	# a circle: no order helps, a single stone does not cut, a wall does
	a = r.circle
	for turn in [[0, 1, 2, 3], [3, 2, 1, 0]]:
		for i in turn:
			await _hit(a, i)
		await t._frames(80)
		t._check(not a.on and a.burning().size() == 4, "circle: order %s alone does nothing (%s burn)" % [turn, a.burning()])
	var mid: Vector3 = (a.posts[3].at + a.posts[0].at) * 0.5
	_stand(mid + Vector3(-3, 0, -4))
	await _raise(mid, 0.05)
	await t._frames(10)
	t._check(a.feeds[3].open, "the smoke flows round a single stone")
	g.clear()
	await _raise(mid + Vector3(0.8, 0, 0.5), 0.6)
	await t._frames(50)
	t._check(not a.feeds[3].open, "a wall clicks across the thread and cuts it")
	for i in 4:
		await _hit(a, i)
	await t._frames(5)
	t._check(a.on, "circle: with the wall it goes out")
	g.clear()
	# the wagon alone
	a = r.wheel
	while a.wagon.feeds < 0:
		await t._frames(5)
	await _hit(a, 0)
	await t._frames(75)
	t._check(a.posts[0].lit, "wagon: near by it lights the post again")
	while a.wagon.feeds >= 0:
		await t._frames(5)
	await _hit(a, 0)
	await t._frames(5)
	t._check(not a.on and not a.posts[0].lit, "wagon: while it rolls nothing is won")
	await _hold_wagon(a)
	t._check(a.wagon.held, "a stone in its way holds it")
	await _hit(a, 0)
	await t._frames(5)
	t._check(a.on, "wagon: held far away, the post stays dark")
	g.clear()
	# all of it: two walls and one stone, five in all
	a = r.altar
	await _hold_wagon(a)
	for i in [0, 1, 2, 3, 4]:
		await _hit(a, i)
	await t._frames(80)
	t._check(not a.on and a.burning().size() == 5, "last ring: the wagon held, but both circles feed (%s)" % [a.burning()])
	for f in [2, 5]:
		var p: Vector3 = (a.posts[a.feeds[f].a].at + a.posts[a.feeds[f].b].at) * 0.5
		_stand(p + Vector3(0, 0, -5))
		await _raise(p, 0.6)
		await t._frames(40)
	t._check(g.stones_used() == 5 and a.wagon.held and not a.feeds[2].open and not a.feeds[5].open, "one stone and two walls: all five (%d)" % g.stones_used())
	for i in [0, 1, 2, 3, 4]:
		await _hit(a, i)
	await t._frames(5)
	t._check(a.on, "last ring: dark for good")


func _hold_wagon(a) -> void:
	for tries in 4000: # far from every post, both now and where the stone will stand
		var p: Vector3 = a._way(a.wagon.k + 4.5 / a._round_long())
		var far := INF
		for q in a.posts:
			far = minf(far, Vector2(q.at.x - p.x, q.at.z - p.z).length())
		if far > 9.0 and a.wagon.feeds < 0:
			var mid := Vector3(a.d.wagon.mid[0], 0, a.d.wagon.mid[1])
			_stand(p + (p - mid).normalized() * 3.5)
			await _raise(p, 0.05)
			break
		await t._frames(2)
	await t._frames(150)


func _hit(a, i: int) -> void:
	var p: Vector3 = a.posts[i].at
	_stand(p + Vector3(0, 0, -1.7))
	lv.hero.facing = 0.0
	lv.using_pad = true # he strikes where he looks
	Input.action_press("s_attack")
	await t._frames(3)
	Input.action_release("s_attack")
	await t._frames(34)


func _stand(p: Vector3) -> void:
	lv.hero.mover.place(Vector3(p.x, lv.height_at(p.x, p.z) + 0.1, p.z))
	lv.hero.position = lv.hero.mover.pos


func _raise(at: Vector3, secs: float) -> void:
	await t._frames(3)
	if not g.aim.on:
		g.choose_aim()
	g.aim.fixed = g.aim.on_top(at)
	await t._frames(4)
	Input.action_press("s_attack")
	await t._frames(maxi(int(secs * 60.0), 2))
	Input.action_release("s_attack")
	await t._frames(6)
