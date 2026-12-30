extends "res://slice/tests/ocean_tests.gd"
## The floating stones of The Smallest Builder (slice/extras/stones.gd): plays the solutions that the search found, and what
## goes wrong on purpose. tools/check.sh stones:rw_smallest_builder   ("only=torn" one stretch; film: pictures)

const WAY := {">": Vector2i(1, 0), "<": Vector2i(-1, 0), "v": Vector2i(0, 1), "^": Vector2i(0, -1)}
const SOLVED := { # where it lies, and which way it is pushed
	"first_days_x": [[2, 1, ">"], [0, 1, ">"], [6, 1, "v"], [6, 2, "<"], [7, 1, "<"], [6, 1, "v"], [6, 2, "<"]],
	"torn_x": [[2, 1, ">"], [2, 2, "v"], [2, 3, ">"], [6, 2, "^"], [6, 1, "<"], [7, 2, "<"], [1, 3, ">"], [1, 1, "v"], [1, 3, ">"]],
	"last_gap_x": [[6, 1, "<"], [7, 1, "<"], [7, 2, "^"], [7, 1, "<"], [1, 2, ">"], [0, 3, ">"], [2, 3, "^"], [2, 2, ">"], [6, 3, "<"], [7, 3, "<"], [0, 2, ">"]]}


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
	for t_ in lv.missions: # nobody disturbs him
		t_.set_process(false)
	for id in SOLVED:
		if Array(OS.get_cmdline_user_args()).any(func(a): return a.begins_with("only=")) and not "only=" + id in OS.get_cmdline_user_args():
			continue
		await _stretch(id)
	t._done()


func _of(id: String) -> SliceStones:
	return oc.guides.filter(func(s): return s.id == id)[0]


func _push(s: SliceStones, q: Array, wants := true) -> void:
	var c := Vector2i(q[0], q[1])
	var way: Vector2i = WAY[q[2]]
	var f := s.afloat(c)
	if f.is_empty():
		t._check(false, "%s: no stone at %d, %d" % [s.id, c.x, c.y])
		return
	h.mover.place(Vector3(f.f.at.x - way.x * 0.8, f.f.box.y1 + 0.02, f.f.at.z - way.y * 0.8))
	await _secs(0.25)
	g.wait.clear()
	g.aim.fixed = h.position + Vector3(way.x, 0, way.y) * 9.0
	var ok := g.use(h)
	if wants:
		t._check(ok and oc.guide == s, "%s: %d,%d %s %s" % [s.id, c.x, c.y, q[2], "" if ok else g.why])
	for i in 600:
		await _secs(0.02)
		if i > 5 and f.go.is_empty() and oc.wave.is_empty():
			break
	if film:
		h.mover.place(s.place(Vector2i(4, 0)) + Vector3(0, 0.8, 0))
		await snap("%s_%d" % [s.id, s.pushes], 0.5)


func _stretch(id: String) -> void:
	var s := _of(id)
	s.d.when = []
	if s.d.built:
		t._check(s.stones.all(func(o): return o.laid or o.n == 0), "%s: finished at first" % id)
		s.d.breaks = []
		s._tear()
		await _secs(6.0)
	h.mover.place(s.place(Vector2i(4, 0)) + Vector3(0, 0.8, 0))
	await _secs(0.5)
	if film:
		await snap(id, 1.0)
	t._check(s.stones.all(func(o): return not o.laid and o.cell == o.home), "%s: every stone at home" % id)
	var todo: Array = SOLVED[id]
	if id == "last_gap_x": # the last stone too early: it goes home again
		await _push(s, todo[-1], false)
		t._check(s.stones.all(func(o): return not o.laid and o.cell == o.home), "%s: too early, it comes back" % id)
	for i in todo.size():
		await _push(s, todo[i])
		if i == 0 and id == "first_days_x": # a heavy blow, and it is loose; the save keeps what lies
			var m: Dictionary = JSON.parse_string(JSON.stringify(s.memory()))
			s.struck(h, {"dmg": 30.0})
			await _secs(3.5)
			t._check(not s.stones.any(func(o): return o.laid) and s.stones.all(func(o): return o.cell == o.home), "%s: a heavy blow sends it home" % id)
			s.recall(m)
			t._check(s.stones.filter(func(o): return o.laid).size() == 1, "%s: the save lays it again" % id)
	t._check(s.on, "%s: closed in %d pushes" % [id, s.pushes])
	if id == "last_gap_x":
		t._check(not s.loose.is_empty(), "the last one rocks")
		s.d.still = []
		s.steady()
		t._check(s.loose.is_empty(), "and lies still with the sand")
	for z in range(int(s.d.at[1]), int(s.d.at[1]) + (s.rows.size() - 1) * 4, 1): # one can walk over it
		var x: float = {"first_days_x": 0.0, "torn_x": 3.4, "last_gap_x": 0.0}[id]
		var y: float = lv.world.floor_at(Vector3(x, 1.0, minf(z, s.d.at[1] + (s.rows.size() - 1) * 3.4)), 0.0, false).y - SliceCountry.WATER
		if y < 0.3:
			t._check(false, "%s: a hole at z %d (%.1f)" % [id, z, y])
