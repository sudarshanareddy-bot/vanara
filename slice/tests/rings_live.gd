extends "res://slice/tests/walk_tests.gd"
## Indrajit's rings played in real time with the rakshasas on: the robot walks, fights with the real buttons, strikes the posts with
## the mace and raises the stones. Prints for every ring how long it took and how much life it cost.   part=rings_live level=rw_rite_2

const PLAN := { # what a player who has understood does: walls on these threads, the wagon held or not, the order of the blows
	"chain": {"walls": [], "hold": false, "blows": [0, 1, 2]}, "circle": {"walls": [3], "hold": false, "blows": [0, 1, 2, 3]},
	"wheel": {"walls": [], "hold": true, "blows": [0]}, "altar": {"walls": [2, 5], "hold": true, "blows": [0, 1, 2, 3, 4]}}
var _lost := 0.0
var _hp := 0.0


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	h.max_hp = 99999.0
	h.hp = h.max_hp
	_hp = h.hp
	lv.using_pad = true
	if lv.mode != "play":
		lv.start_play()
	await t._frames(20)
	var help = load("res://slice/tests/posts_tests.gd").new()
	help.t = t
	help.lv = lv
	help.g = lv.gifts
	var r := {}
	for x in lv.extras:
		if x.get_script().resource_path.ends_with("fed_posts.gd"):
			r[x.id] = x
	for id: String in PLAN:
		var a = r[id]
		var m := lv._mission("r_" + id)
		var began := lv.elapsed
		_lost = 0.0
		await _go(lv.ground(m.d.entry))
		await _go(lv.ground(m.d.area), 7.0)
		await _fight(80.0)
		var fought := lv.elapsed - began
		var cost := _lost
		for tries in 4: # whoever is disturbed begins again
			if PLAN[id].hold and not a.wagon.held:
				await help._hold_wagon(a)
			for f: int in PLAN[id].walls:
				if a.feeds[f].open:
					var p: Vector3 = (a.posts[a.feeds[f].a].at + a.posts[a.feeds[f].b].at) * 0.5
					var side := (h.position - p) * Vector3(1, 0, 1)
					await _go(p + side.normalized() * 5.0)
					await help._raise(p, 0.6)
					await t._frames(50)
			for i: int in PLAN[id].blows:
				await _strike(a, i)
			await t._frames(80)
			if a.on:
				break
		await t._frames(30)
		t._check(a.on and m.done, "%s: %.0f s in all, %.0f of them on the way and fighting; life lost %.0f, of it %.0f after the fight; left of the foes: %d" % [id, lv.elapsed - began, fought, _lost, _lost - cost, _near(30.0).size()])
		if not a.on:
			print("   burning ", a.burning(), " walls open ", a.feeds.map(func(f): return f.open), " wagon ", a.wagon.get("held"), " he ", h.position.round())
			a._done()
	print("  set down %d times" % _carried)


func _slay() -> void: # on his way he counts what it costs him
	if h.hp < _hp:
		_lost += _hp - h.hp
	h.hp = h.max_hp
	_hp = h.hp


func _near(far: float) -> Array:
	return lv.demons.filter(func(f): return is_instance_valid(f) and not f.dead and f != lv.boss and f.position.distance_to(h.position) < far)


func _fight(limit: float) -> void:
	var till := lv.elapsed + limit
	while lv.elapsed < till:
		var some := _near(26.0)
		if some.is_empty():
			break
		some.sort_custom(func(a, b): return a.position.distance_to(h.position) < b.position.distance_to(h.position))
		var foe = some[0]
		_steer(foe.position)
		if foe.position.distance_to(h.position) < 2.4:
			await _press("s_heavy" if foe.kind == "shield" and InputMap.has_action("s_heavy") else "s_attack")
		_slay()
		await _talk_on()
		await t._frames(2)
	_stop()


func _strike(a, i: int) -> void:
	var p: Vector3 = a.posts[i].at
	for tries in 6:
		if not a.posts[i].lit:
			return
		await _go(p, 1.9)
		_steer(p)
		await t._frames(3)
		_stop()
		await _press("s_attack")
		await t._frames(24)
		_slay()
