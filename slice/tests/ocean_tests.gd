extends "res://slice/tests/doors_tests.gd"
## Saagara's three steps (slice/extras/ocean.gd) in the small test level: tools/check.sh ocean:test_ocean
## With a screen and "film": pictures of each step in shots/ocean.

const LEVEL := "test_ocean"
var oc: SliceOcean
var film := false
var _n := 0


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	g = lv.gifts as SlicePowers
	film = "film" in OS.get_cmdline_user_args()
	if film:
		DirAccess.make_dir_recursive_absolute("res://shots/ocean")
		t.get_window().size = Vector2i(640, 360)
		t.get_viewport().disable_3d = true
	await t.main._begin()
	await t._frames(20)
	oc = SliceOcean.of(lv)
	t._check(oc != null and g != null and g.now() == "ocean" and oc.step() == 3, "the ocean answers, step three")
	var edge := -20.0
	while lv.height_at(edge, 20) > SliceCountry.WATER - 0.3 and edge > -80.0:
		edge -= 0.5
	print("  shore at x %.1f, depth 10 m out %.1f, 20 m %.1f, 35 m %.1f" % [edge, lv.height_at(edge - 10, 20), lv.height_at(edge - 20, 20), lv.height_at(edge - 35, 20)])
	if "leg=bodies" in OS.get_cmdline_user_args(): # the raft, the wreck and the shell, one after the other
		await _bodies(edge)
		return t._done()
	if not "leg=lift" in OS.get_cmdline_user_args():
		await _wave(edge)
		await _road(edge)
	elif film:
		await _at(edge + 1.0, 45)
		await cast(Vector3(edge - 12, 0, 45), "road")
		await _secs(2.2)
		await _go(edge - 12, 45)
		await snap("road")
		oc.close(-oc.road.dir)
		await _secs(6.0)
	await _lift(edge)
	t._done()


## Pictures are slow without a graphics card: film with --fixed-fps 20 (a second has 20 frames); between pictures nothing in 3D is drawn.
func _secs(s: float) -> void:
	for i in maxi(int(s * (20.0 if film else 60.0)), 1):
		h.hp = h.max_hp
		await t._frames(1)


func snap(what: String, secs := 0.0) -> void:
	await _secs(secs)
	if film:
		t.get_viewport().disable_3d = false
		await t._frames(2)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/ocean/%02d_%s.jpg" % [_n, what], 0.9)
		t.get_viewport().disable_3d = true
	_n += 1


func cast(p: Vector3, want: String) -> void:
	g.wait.clear()
	g.aim.fixed = p
	var ok := g.use(h)
	t._check(ok and oc.mode == want, "he points at %.0f, %.0f: %s (%s)" % [p.x, p.z, oc.mode, "" if ok else g.why])


func _bodies(edge: float) -> void:
	var x := 0
	for q in ["raft", "wreck", "shell"]:
		var f := oc.add_float({"id": q, "kind": q, "at": [edge - 7.0, 58.0 + x * 9.0], "yaw": 60.0 + 25.0 * x, "look": 1})
		x += 1
		await _at(edge + 0.5, f.at.z - 1.0)
		await snap(q, 1.0)
		h.mover.place(Vector3(f.at.x, f.box.y1, f.at.z))
		await _secs(0.8)
		await snap(q + "_on")
		t._check(absf(h.position.y - f.box.y1) < 0.1 and h.mover.state == "ground", "he stands on the %s" % q)
		await cast(f.at + Vector3(-9, 0, 0), "wave")
		await _secs(3.0)
		t._check(f.at.x < edge - 14.0 and absf(h.position.x - f.at.x) < 2.0, "the wave carries the %s and him: %.1f" % [q, edge - f.at.x])


func _wave(edge: float) -> void:
	var f: Dictionary = oc.floats[0]
	f.at = Vector3(edge - 5, 0, 20)
	await _at(edge + 1.0, 20)
	await _secs(1.0)
	await snap("before")
	await cast(Vector3(edge - 9, 0, 20), "wave")
	await snap("wave_a", 0.6)
	await snap("wave_b", 0.7)
	await _secs(1.6)
	await snap("wave_c")
	t._check(absf(f.at.x - (edge - 15.0)) < 1.2, "the wave carried the stone to its end: %.1f m" % (edge - f.at.x))
	t._check(h.position.x > edge, "and left him on the shore")
	h.mover.place(Vector3(f.at.x, f.box.y1, f.at.z)) # he rides
	await _secs(0.4)
	await cast(f.at + Vector3(0, 0, 9), "wave")
	await _secs(1.2)
	await snap("rides")
	await _secs(2.0)
	t._check(f.at.z > 30.0 and absf(h.position.z - f.at.z) < 1.6 and h.position.y > SliceCountry.WATER, "he rides the stone to %.0f, he stands at %.0f, %.1f high" % [f.at.z, h.position.z, h.position.y - SliceCountry.WATER])


func _road(edge: float) -> void:
	oc.floats[0].at = Vector3(edge - 8, 0, 45)
	oc.floats[1].at = Vector3(edge - 8, 0, 50)
	await _at(edge + 1.0, 20)
	await cast(Vector3(edge - 12, 0, 20), "road")
	await _secs(2.2)
	await snap("road_open")
	for x in [4, 9, 14, 20]:
		await _go(edge - x, 20)
		await snap("road_%d" % x)
	t._check(h.position.y < SliceCountry.WATER - 2.5 and h.mover.state == "ground", "he stands on the sea floor, %.1f under the water (%s)" % [SliceCountry.WATER - h.position.y, h.mover.state])
	for i in (20 if film else 60): # against the wall
		h.mover.pos.z += 0.27 if film else 0.09
		await _secs(0.017)
	t._check(absf(h.position.z - 20.0) < SliceOcean.ROAD_HALF and h.mover.state == "ground", "the wall holds him: %.1f" % (h.position.z - 20.0))
	oc.road.left = 4.0
	await snap("road_leans", 2.6)
	await _secs(1.6)
	await snap("falls", 0.8)
	await _secs(4.5)
	t._check(h.position.x > edge and h.mover.state == "ground", "the sea has carried him home: %.1f, %s" % [h.position.x - edge, h.mover.state])
	t._check(oc.road.is_empty(), "it is shut")
	await snap("home", 0.6)


func _lift(edge: float) -> void:
	var f: Dictionary = oc.floats[0]
	f.at = Vector3(edge - 8, 0, 20)
	oc.heavies.append({"at": func() -> Vector3: return f.at, "r": 1.5})
	await _at(edge + 1.0, 20)
	await cast(f.at, "lift")
	await snap("lift_a", 0.5)
	await _secs(1.2)
	await snap("lift_b")
	t._check(f.box.y1 > SliceCountry.WATER + 4.5, "the stone is lifted: %.1f" % (f.box.y1 - SliceCountry.WATER))
	h.mover.place(Vector3(f.at.x, f.box.y1, f.at.z))
	await _secs(1.0)
	await snap("stands_on_it")
	t._check(h.position.y > SliceCountry.WATER + 4.0, "it bears him too")
	await _secs(11.0)
	t._check(f.box.y1 < SliceCountry.WATER + 1.5 and h.position.y < SliceCountry.WATER + 2.0, "and lets both down gently")
	await _at(edge - 1.0, 60)
	await cast(h.position, "lift")
	await _secs(1.6)
	await snap("lifts_him")
	t._check(h.position.y > SliceCountry.WATER + 4.0, "pointing at himself, he rises: %.1f" % (h.position.y - SliceCountry.WATER))


## With his own feet: the stick is held toward the place.
func _go(x: float, z: float) -> void:
	for i in 400:
		var way := (Vector3(x, 0, z) - h.position) * Vector3(1, 0, 1)
		if way.length() < 0.3:
			return
		h.mover.pos += way.normalized() * minf(way.length(), 0.27 if film else 0.09)
		await _secs(0.017)
