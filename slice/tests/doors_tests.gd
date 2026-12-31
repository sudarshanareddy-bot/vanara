extends RefCounted
## Plays The Hall of Two Doors as a person would think it through: sends the twin, pulls, climbs over, changes places.
##   -- --slice-tests part=doors levels=<a folder with a copy of the level>   (look: pictures of each room, with a screen)

const ID := "my_the_hall_of_two_doors"
static var _leg := 0
var t: Node
var lv: SliceLevel
var h: SliceHero
var g: SlicePowers


var walker: Variant ## tests/honest_tests.gd plays with these hands: then nobody is set down, he walks there


## Beside the thing: set there, or on his own feet when the honest robot plays.
func stand(p: Vector3) -> void:
	if walker:
		await walker._go(p, 0.6)
	else:
		lv.stand_at(p)


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	if "level=c2_27_house_of_the_sun" in OS.get_cmdline_user_args(): # from the map too the light must reach the pieces
		h = lv.hero
		g = lv.gifts as SlicePowers
		await t.main._begin()
		await t._frames(20)
		t._check(g != null and g.now() == "surya" and not lv.pieces.is_on("pool1"), "the pool is black, and the light can be aimed")
		await _at(0.5, 6.5)
		await _send(3.5, 9.5)
		await _secs(2.5)
		t._check(lv.pieces.is_on("pool1"), "in the chapter level too the light clears the pool")
		t._done()
		return
	if _leg == 0:
		_leg = 1
		SliceDesk.settle()
		SliceDesk.open(ID)
		SliceDesk.trying = true
		t.main.get_tree().reload_current_scene.call_deferred()
		return
	h = lv.hero
	g = lv.gifts as SlicePowers
	await t._frames(60)
	lv.mode = "play"
	await t._frames(20)

	t._check(lv.pieces != null and g.now() == "ashvins", "the level stands, and the twin is his only power")
	if "look" in OS.get_cmdline_user_args():
		await _look()
		return t._done()
	var bad := SlicePlanCheck.of(lv).filter(func(q): return q.bad)
	t._check(bad.is_empty(), "the builder finds nothing wrong: %s" % str(bad.map(func(q): return [q.says, q.at])))
	# 1
	await _at(0, 38)
	t._check(not _open("d1"), "the first door is shut")
	await _send(-6, 39)
	await _secs(2.8)
	t._check(_open("d1"), "the twin on the plate opens it")
	await _walk(0, 51.5)
	t._check(h.position.z > 50.5, "and Angada walks through")
	# 2
	await _fade()
	t._check(not _open("d1"), "it closes when the twin fades")
	await _send(2.4, 54)
	var spent := 5.5 + 1.0 # seconds a person needs to climb the wall and run to the lever
	await _secs(spent)
	await _at(0, 72.3)
	lv.pieces.pull(lv.pieces.of("l2"))
	await _secs(1.2)
	t._check(is_instance_valid(g.twin) and _open("d2"), "the lever opens the door while the twin still waits there")
	g.use(h)
	await t._frames(3)
	t._check(h.position.z < 56.0, "they change places through the wall")
	await _walk(7, 54)
	t._check(h.position.x > 5.4, "and he is out before it closes")
	# 3
	await _fade()
	await _at(-5, 82)
	await _send(1, 82)
	await _secs(1.6)
	await _walk(-5, 88)
	await _walk(-7, 91.5)
	t._check(h.position.z > 90.0, "into the left half, while the twin holds its door")
	g.wait.clear()
	g.use(h)
	await _secs(1.6)
	t._check(h.position.z < 84.0 and _open("dr1"), "changed: now the twin holds the right door")
	await _walk(5, 83)
	await _walk(5, 88)
	await _walk(7, 91.5)
	t._check(h.position.x > 5.0 and h.position.z > 90.0, "into the right half")
	g.wait.clear()
	g.use(h)
	await _secs(1.6)
	t._check(h.position.x < -5.0 and _open("dl2"), "changed again: the last door is open")
	await _walk(-5, 94)
	await _walk(-5, 99)
	t._check(h.position.z > 98.0, "and he is through the hall (%.0f s of the twin left)" % g._twin_t)
	await _fade()
	await _at(-1.6, 89.5)
	lv.pieces.pull(lv.pieces.of("ll"))
	await _secs(1.6)
	t._check(_open("dl1"), "whom the twin leaves in there can let himself out")
	# 5
	await _at(-2, 136.5)
	await _send(-10.5, 136.5)
	await _walk(10.5, 136.5)
	await _secs(0.5)
	t._check(lv.pieces.is_on("f1") and not lv.pieces.is_on("f2"), "two plates light the first fire")
	await _fade()
	t._check(lv.pieces.is_on("f1"), "and it goes on burning")
	await _at(2, 147)
	await _send(-9, 147)
	await _secs(4.0) # the wall round the plate
	await _at(10.3, 147)
	await _secs(1.5)
	t._check(lv.pieces.is_on("f2"), "the second fire burns")
	await _secs(1.5)
	t._check(_open("d5"), "and the great door opens")
	# nobody gets round: is each wall shut from the ground to the roof?
	for q in [[0, 38, 0, 56, 3.9], [0, 54, 8, 54, 3.9], [-5, 82, -5, 90, 3.9], [5, 82, 5, 90, 3.9], [-5, 90, -5, 100, 3.9], [0, 150, 0, 158, 3.9]]:
		var a := lv.ground([q[0], q[1]]) + Vector3(0, q[4], 0)
		var b := lv.ground([q[2], q[3]]) + Vector3(0, q[4], 0)
		var shut := range(300).any(func(i): return lv.world.boxes.any(func(x): return x.y0 < q[4] + 0.5 and x.y1 > q[4] + 1.0 and Vector2(a.lerp(b, i / 300.0).x, a.lerp(b, i / 300.0).z).distance_to(x.c) < maxf(x.h.x, x.h.y) + 0.1 and absf((Vector2(a.lerp(b, i / 300.0).x, a.lerp(b, i / 300.0).z) - x.c).rotated(x.yaw).x) < x.h.x and absf((Vector2(a.lerp(b, i / 300.0).x, a.lerp(b, i / 300.0).z) - x.c).rotated(x.yaw).y) < x.h.y))
		t._check(shut, "no gap over the door at %s" % str(q.slice(0, 4)))
	t._done()


func _open(id: String) -> bool:
	return lv.pieces.of(id).up > 0.6


func _secs(s: float) -> void:
	for i in int(s * 60.0):
		if not walker:
			h.hp = h.max_hp
		await t._frames(1)


func _at(x: float, z: float) -> void:
	h.mover.place(lv.ground([x, z]))
	await t._frames(6)


func _send(x: float, z: float) -> void:
	g.wait.clear()
	g.aim.fixed = lv.ground([x, z])
	t._check(g.use(h), "the power reaches %.0f, %.0f" % [x, z])


func _fade() -> void:
	g._drop_twin()
	g.wait.clear()
	await _secs(2.6)


## In a straight line at his running pace; what is in the way stops him.
func _walk(x: float, z: float) -> void:
	for i in 600:
		var way := (Vector3(x, 0, z) - h.position) * Vector3(1, 0, 1)
		if way.length() < 0.25:
			return
		var p: Vector3 = lv.world.walk(h.position, h.position + way.normalized() * minf(way.length(), 0.09), 0.4).p
		h.mover.place(Vector3(p.x, lv.height_at(p.x, p.z), p.z))
		await t._frames(1)


func _look() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots/look")
	t.get_window().size = Vector2i(960, 540)
	for q in [["1", 0, 38], ["2", 0, 55], ["3", -5, 82], ["4", 0, 110], ["5", 0, 142], ["6", 0, 160]]:
		await _at(q[1], q[2])
		await t.get_tree().create_timer(2.5).timeout # until the picture has changed
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/look/doors_%s.jpg" % q[0], 0.9)
	t._check(true, "pictures taken")
