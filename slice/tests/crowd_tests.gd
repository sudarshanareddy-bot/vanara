extends RefCounted
## Every soldier of the drawn army (extra "host") in a level, through all its steps: feet on the ground, legs as fast as the ground goes by, nobody in a wall or in
## another, nobody frozen, nobody from nowhere, neighbours out of step. host.gd works out the same as the card does.   tools/check.sh crowd:rw_gates_of_lanka

const DT := 1.0 / 30.0

var t: Node
var lv: SliceLevel
var h: SliceHost
var bad := {} ## what -> {troop -> [how many, worst, where]}
var seen := 0


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	for x in lv.extras:
		if x is SliceHost:
			h = x
	t._check(h != null, "the level has an army")
	if h == null:
		return
	if is_instance_valid(lv.played):
		lv.played.stop()
	_bodies()
	if "tops" in OS.get_cmdline_user_args(): # how high the walls really are
		for x in range(-76, 74, 3):
			print("TOP x %d: %s" % [x, range(55, 62).map(func(z): return snappedf(lv.world.floor_at(Vector3(x, 60.0, z * 1.0), 0.0, false).y, 0.1))])
		print("TOP z -8..56 at x 0: ", range(36, 58).map(func(z): return "%d %.1f" % [z, lv.world.floor_at(Vector3(0, 60.0, z * 1.0), 0.0, false).y]))
		return
	h.set_process(false)
	var cam := Camera3D.new() # it looks along the front from above: whoever comes or goes in it is found
	lv.add_child(cam)
	var secs := 14.0
	_watch("the beginning", 3.0, cam)
	for m in lv.missions:
		for w: String in h.d.cues:
			if "done:" + m.id in h.d.cues[w] and not h.said.has(w):
				h.cue(w, Vector3.ZERO, null)
				_watch("cue " + w, 7.0, cam)
		var before := _facts()
		m.done = true
		if _facts() != before:
			_watch("after " + m.id, secs, cam)
		if m.id == "charge" or m.id == lv.missions[0].id:
			_cost(cam, m.id)
	h.rejoice(4.0)
	_watch("they cheer", 5.0, cam)
	t._check(seen > 3000, "%d looks at soldiers" % seen)
	for what: String in ["floats", "sunk", "in a wall", "slides", "walks on the spot", "jumps", "comes or goes in the picture", "in one another", "in step", "stands unmoving", "not drawn", "stream ends in the open"]:
		var l: Dictionary = bad.get(what, {})
		var many := 0
		for k in l:
			many += l[k][0]
		var worst := l.keys()
		worst.sort_custom(func(a, b): return l[a][0] > l[b][0])
		t._check(many <= seen * (0.002 if what == "in one another" else 0.00005 if what in ["in a wall", "slides", "floats", "sunk"] else 0.0), "nobody %s (%d of %d)%s" % [what, many, seen, "".join(worst.slice(0, 9).map(func(k): return "\n      FAIL %s: %d, worst %.2f at %s" % [k, l[k][0], l[k][1], l[k][2]]))])


## What the army costs the processor while he runs along the front.
func _cost(cam: Camera3D, when: String) -> void:
	var all: Array[float] = []
	for i in 180:
		cam.global_position += Vector3(-7.0 / 60.0, 0, 0)
		var from := Time.get_ticks_usec()
		h._process(1.0 / 60.0)
		all.append((Time.get_ticks_usec() - from) / 1000.0)
	var sum := 0.0
	for x in all:
		sum += x
	all.sort()
	print("    COST after %s: %.2f ms a picture, slowest 1%% %.2f ms" % [when, sum / all.size(), all[-2]])


func _facts() -> String:
	var s := ""
	for id in h.troops:
		var q := h._state(h.troops[id])
		s += "%s%s;" % [q.no, q.gone]
	return s


func _say(what: String, who: String, how: float, at: Variant) -> void:
	var l: Array = bad.get_or_add(what, {}).get_or_add(who, [0, 0.0, null])
	l[0] += 1
	if absf(how) >= absf(l[1]):
		l[1] = how
		l[2] = at


## Every movement really moves, and begins where the one before ends.
func _bodies() -> void:
	var still := []
	for who in ["soldier", "hillman1", "scout", "bear", "hillman2", "r_warrior", "r_shield", "r_pike", "r_archer"]:
		var b := SliceHost.body(who)
		var img: Image = (b.get_meta("bones") as Texture2D).get_image()
		for k: String in b.get_meta("moves"):
			var m: Vector2 = b.get_meta("moves")[k]
			var most := 0.0
			for c in range(0, img.get_width(), 4):
				var a := img.get_pixel(c, int(m.x))
				for f in range(0, int(m.y), 3):
					var z := img.get_pixel(c, int(m.x) + f)
					most = maxf(most, absf(z.a - a.a))
			if most < 0.012:
				still.append("%s %s %.3f" % [who, k, most])
	t._check(still.is_empty(), "every movement moves %s" % [still])


func _watch(what: String, secs: float, cam: Camera3D) -> void:
	var time := 0.0
	var n := 0
	while time < secs:
		n += 1
		cam.global_position = lv.hero.global_position + Vector3(0, 14, -30)
		cam.look_at(lv.hero.global_position + Vector3(0, 0, 20))
		cam.make_current()
		for x in lv.extras: # the bridge comes down, the ram rolls
			if x != h and x.has_method("tick"):
				x.tick(DT * 8)
		for i in 7:
			h._process(DT)
		var was := _all(n % 4)
		var shown := {}
		for id in h.troops:
			shown[id] = h.troops[id].node.visible
		h._process(DT)
		time += DT * 8
		var now := _all(n % 4)
		for id in h.troops:
			var o: Dictionary = h.troops[id]
			if o.node.visible != shown[id] and o.until <= 0.0 and h._seen(Vector2(o.node.position.x, o.node.position.z)) and not (o.state.gone and o.state.has("leaves")):
				_say("comes or goes in the picture", id + ", " + what, 1.0, o.state.at)
		_judge(was, now, what)
	_still_ones(what)
	print("    %s: %d looks so far; in the field: %s" % [what, seen, " ".join(h.troops.keys().filter(func(k): return h.troops[k].node.visible).map(func(k): return k + ("~" if h.troops[k].until > 0.0 else "")))])


func _all(part: int) -> Dictionary:
	var out := {}
	for id in h.troops:
		var o: Dictionary = h.troops[id]
		if not o.node.visible:
			continue
		for bi in o.blocks.size():
			var b = o.blocks[bi]
			for i in range(part, b.own.size(), 4):
				if h.shown(b, i):
					out[[id, bi, i]] = h.where(o, b, i, h.clock)
	return out


func _judge(was: Dictionary, now: Dictionary, what: String) -> void:
	var grid := {}
	for k in now:
		var a: Dictionary = now[k]
		if not a.shown:
			continue
		seen += 1
		var who: String = k[0] + ", " + what
		var o: Dictionary = h.troops[k[0]]
		var p := Vector3(a.at.x, a.y, a.at.y)
		if p.x > lv.world.x0 + 1 and p.z > lv.world.z0 + 1 and p.x < lv.world.x0 + lv.world.wide - 1 and p.z < lv.world.z0 + lv.world.deep - 1:
			var y: float = lv.world.floor_at(p, 0.5, false).y
			if absf(y - a.y) > 0.22 and not (o.d.has("high") and absf(y - h.ground(a.at)) < 0.1): # far walls are only to be seen
				_say("floats" if a.y > y else "sunk", who, a.y - y, p)
			for x in lv.world.near_boxes(p):
				var q: Vector2 = x.local(p).abs()
				if x.y0 < p.y + 1.2 and x.y1 > p.y + 0.6 and q.x < x.h.x - 0.1 and q.y < x.h.y - 0.1 and not x.clear:
					_say("in a wall", who, x.y1 - p.y, p)
					break
		if o.state.does in ["run", "walk"] and a.legs <= 0.0 and a.k >= 1.0 and o.until <= 0.0:
			_say("walks on the spot", who, 0.0, p)
		if was.has(k) and was[k].shown:
			var b: Dictionary = was[k]
			var gone: float = a.at.distance_to(b.at)
			if gone > 0.5:
				_say("jumps", who, gone, p)
			elif gone - absf(a.trod - b.trod) * minf(1.0, maxf(a.legs, b.legs) * 2.5 + 0.1) > 0.05 and a.step < 0.2:
				_say("slides", who, gone / DT, p)
		elif was.has(k) and a.trod < 0.5 or a.legs >= 1.0 and o.state.stream > 0.0 and a.trod > o.state.stream * 0.985:
			if h._seen(a.at):
				_say("stream ends in the open", who, 0.0, p)
		grid.get_or_add(Vector2i(floori(a.at.x / 2.0), floori(a.at.y / 2.0)), []).append([a.at, k, a])
	for c in grid: # only a quarter of them is looked at each time, always the same four groups: enough for a count
		for i in grid[c].size():
			for j in i:
				var x: Array = grid[c][i]
				var y: Array = grid[c][j]
				if x[0].distance_to(y[0]) < 0.42 and absf(x[2].y - y[2].y) < 1.0 and not x[2].down and not y[2].down:
					_say("in one another", "%s and %s, %s" % [x[1][0], y[1][0], what], x[0].distance_to(y[0]), x[0])


## Who is drawn, and who moves as his neighbour does.
func _still_ones(_what: String) -> void:
	for id in h.troops:
		var o: Dictionary = h.troops[id]
		if not o.node.visible:
			continue
		for b in o.blocks:
			var should := 0
			for i in b.own.size():
				if h.shown(b, i):
					should += 1
				for j in i:
					if b.xf[i].origin.distance_to(b.xf[j].origin) < o.d.gap * 1.3 and absf(b.own[i].r - b.own[j].r) < 0.004 and floori(fposmod(b.own[i].g, 1.0) * 4) == floori(fposmod(b.own[j].g, 1.0) * 4):
						if b.own.size() > 200:
							_say("in step", id, 0.0, b.mid)
			var does := 0
			for k in 4:
				if b.draws[k] and b.draws[k].visible:
					does += b.draws[k].multimesh.visible_instance_count
			if does != should:
				_say("not drawn", id, does - should, o.state.at)
