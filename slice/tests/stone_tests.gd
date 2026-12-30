extends RefCounted
## Vishvakarma's stone in its three steps, with the real buttons: one stone, five stones, a wall; a gap that is bridged;
## a stone somebody stands on stays; what lies between two points.
##   tools/check.sh stone:test_stone      with a screen and "shots": pictures in shots/stone

var t: Node
var lv: SliceLevel
var g: SlicePowers
var shots := false


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	g = lv.gifts
	shots = "shots" in OS.get_cmdline_user_args()
	if shots:
		t.get_viewport().disable_3d = false
		RenderingServer.render_loop_enabled = false # only the last frames before a picture are drawn: needs --fixed-fps
	SliceKeys.pad = false
	if lv.mode != "play":
		lv.start_play()
	await t._frames(20)
	DirAccess.make_dir_recursive_absolute("res://shots/stone")
	# step 1
	t._check(g.stone_count() == 1 and not g.can_wall(), "first step: one stone, no wall")
	await _raise(Vector3(0, 0, 4), 0)
	t._check(g.stones().size() == 1 and absf(_rise(g.stones()[0]) - 0.5) < 0.03, "a low stone, half a metre (%.2f)" % _rise(g.stones()[0]))
	await _aim(Vector3(3, 0, 6))
	t._check(g._going.size() == 1, "while he aims the old one is marked")
	await _shot("1_marked")
	await _click(0.05)
	await t._frames(90)
	t._check(g.stones().size() == 1 and absf(g.stones()[0].box.c.x - 3.0) < 0.6, "a new one takes it away (%d, %s)" % [g.stones().size(), g.stones()[0].box.c])
	await _raise(Vector3(3, 0, 6), 0)
	t._check(g.stones().is_empty(), "a click on it takes it back")
	await _hold(Vector3(0, 0, 5), 0.6)
	t._check(g.stones().size() == 1 and not g.stones()[0].wall, "held in the first step: still a stone")
	g.clear()
	# step 2: over the gap, with five
	g.grow("vishvakarma", 2)
	var z0 := 30.0 - 4.75
	_stand(0, z0 - 2.0)
	await t._frames(20)
	for k in 5:
		await _raise(Vector3(0.6 * sin(k * 2.0), 0, z0 + 1.9 * k + 0.5 + 0.2 * k), 0)
		if k == 2:
			_stand(0, z0 + 3.0, 1.0)
			await t._frames(20)
	var tops := g.stones().map(func(m): return m.box.y1)
	t._check(g.stones().size() == 5, "five stones stand (%d)" % g.stones().size())
	t._check(tops.max() - tops.min() < 0.02 and absf(tops[0] - lv.height_at(0, z0 - 1.6)) < 0.05, "level with the bank and each other")
	await _shot("2_bridge")
	_stand(0, z0 - 1.5)
	await t._frames(10)
	Input.action_press("s_up")
	Input.action_press("s_right")
	var low := INF
	var far := lv.hero.position
	for i in 200:
		await t._frames(1)
		low = minf(low, lv.hero.position.y)
		far = lv.hero.position
	Input.action_release("s_up")
	Input.action_release("s_right")
	t._check(far.z > z0 + 11.0 and low > lv.height_at(0, z0 - 1.6) - 0.7, "he runs across it (%s, lowest %.2f)" % [far, low])
	_stand(0, z0 + 9.5 + 2.0)
	await t._frames(20)
	var first: Dictionary = g.stones()[0]
	await _raise(Vector3(3.5, 0, z0 + 16), 1)
	await t._frames(80)
	t._check(g.stones().size() == 5 and not first in g.stones(), "the sixth takes the first")
	g.clear()
	# somebody stands on it
	_stand(0, 5)
	await t._frames(20)
	var x := Keeper.new()
	x.lv = lv
	lv.extras.append(x)
	for k in 5:
		await _raise(Vector3(-5 + 2.4 * k, 0, 10), 0)
	x.m = g.stones()[0]
	await _aim(Vector3(0, 0, 8))
	t._check(not g.aim.ok and "standing" in g.why, "a stone under somebody does not go: " + g.why)
	await _click(0.05)
	t._check(g.stones().size() == 5, "and nothing is raised")
	g.stop_aim()
	lv.extras.erase(x)
	x.free()
	g.clear()
	# step 3
	g.grow("vishvakarma", 3)
	await _hold(Vector3(0, 0, 11), 0.5, "3_wall_ghost")
	t._check(g.stones().size() == 1 and g.stones()[0].wall and g.stones_used() == 2, "held: a wall that costs two")
	await _shot("4_wall")
	var w: Dictionary = g.stones()[0]
	var c := Vector3(w.box.c.x, w.low + 1.0, w.box.c.y)
	t._check(not g.stone_between(c + Vector3(0, 0, -4), c + Vector3(0, 0, 4)).is_empty(), "it lies between him and what comes")
	t._check(g.stone_between(c + Vector3(0, 6, -4), c + Vector3(0, 6, 4)).is_empty() and g.stone_between(c + Vector3(5, 0, -4), c + Vector3(5, 0, 4)).is_empty(), "not above it and not beside it")
	t._check(not lv.world.sees(c + Vector3(0, 0.3, -4), c + Vector3(0, 0.3, 4)), "nobody sees through it")
	var life: float = lv.hero.hp
	_stand(0, 8.5)
	await t._frames(5)
	for k in 3:
		lv.loose_arrow(Vector3(k - 1, lv.hero.position.y + 1.2, 20), lv.hero.position + Vector3(0, 1.0, 0), 20.0)
	await t._frames(25)
	await _shot("5_arrows")
	await t._frames(60)
	t._check(lv.hero.hp >= life, "arrows stop at it (%.0f of %.0f)" % [lv.hero.hp, life])
	_stand(0, 5)
	await t._frames(5)
	for k in 3:
		await _raise(Vector3(-6 + 2.4 * k, 0, 7), 0)
	t._check(g.stones_used() == 5 and g.stones().size() == 4, "a wall and three stones are five")
	await _raise(Vector3(4, 0, 7), 0)
	await t._frames(80)
	t._check(not w in g.stones() and g.stones().size() == 4, "the next one takes the wall, the oldest")
	await _hold(Vector3(0, 0, 11), 0.5)
	await t._frames(80)
	t._check(g.stones_used() <= 5 and g.stones().back().wall, "a wall takes as many as it needs (%d)" % g.stones_used())
	# with a pad: the power's button held, the blow's button held on top of it
	g.clear()
	await t._frames(80)
	SliceKeys.pad = true
	Input.action_press("s_gift")
	await t._frames(50)
	t._check(g.pad.on, "pad: he aims")
	Input.action_press("s_attack")
	await t._frames(30)
	t._check(g.walling, "pad: held on, it becomes a wall")
	Input.action_release("s_attack")
	await t._frames(40)
	Input.action_release("s_gift")
	await t._frames(20)
	t._check(g.stones().size() == 1 and g.stones()[0].wall and not g.pad.on, "pad: let go, one wall stands (%d)" % g.stones().size())
	lv.hero.facing += PI # away from it: pointed at again, it would be taken back
	lv.hero.mover.face = -lv.hero.mover.face
	Input.action_press("s_gift")
	await t._frames(50)
	Input.action_release("s_gift")
	await t._frames(60)
	t._check(g.stones().size() == 2 and not g.stones()[1].wall, "pad: without it, a stone (%d)" % g.stones().size())
	SliceKeys.pad = false


class Keeper extends SliceExtra:
	var m := {}
	func stands_on(q: Dictionary) -> bool:
		return q == m


func _rise(m: Dictionary) -> float:
	return m.box.y1 - m.low


func _stand(x: float, z: float, up := 0.1) -> void:
	var y: float = lv.world.floor_at(Vector3(x, 40, z), 40.0, false).y
	lv.hero.mover.place(Vector3(x, y + up, z))
	lv.hero.position = lv.hero.mover.pos


func _aim(at: Vector3) -> void:
	if not g.aim.on:
		g.choose_aim()
	g.aim.fixed = g.aim.on_top(at)
	await t._frames(4)


func _click(secs: float, tag := "") -> void:
	Input.action_press("s_attack")
	await t._frames(maxi(int(secs * 60.0), 2))
	if tag != "":
		await _shot(tag)
	Input.action_release("s_attack")
	await t._frames(3)


func _raise(at: Vector3, high: int) -> void:
	g.height = high
	await _aim(at)
	if not g.aim.ok:
		print("   not there: ", at, " ", g.why)
	await _click(0.05)
	g.stop_aim()
	g.aim.fixed = Vector3.INF
	await t._frames(60)


func _hold(at: Vector3, secs: float, tag := "") -> void:
	await _aim(at)
	await _click(secs, tag)
	g.stop_aim()
	g.aim.fixed = Vector3.INF
	await t._frames(60)


func _shot(tag: String) -> void:
	if not shots:
		return
	await t._frames(8)
	RenderingServer.render_loop_enabled = true
	await t._frames(4)
	await RenderingServer.frame_post_draw
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/stone/%s.jpg" % tag)
	RenderingServer.render_loop_enabled = false
	await t._frames(1)
