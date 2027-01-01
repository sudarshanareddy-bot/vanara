class_name StrayTests
extends RefCounted
## part=stray level=<id>: where can he wander off into nothing? Every place he can come to (run, double jump, climb, treetops,
## the level's power, all gates open) is measured against the way of the level (slice/wayside.gd). Told are the far places
## where nothing is, largest first. A level passes when its empty land is small: NOTHING metres from the way is nowhere.

const NOTHING := 26.0
const WORTH := 18.0 ## so near to something that stands there he has not walked into nothing
const ROOM := 400 ## square metres of such land that a level may have

static func run(t, lv: SliceLevel, draw := "") -> void:
	var s := ShutTests.new()
	s.lv = lv
	s.w = lv.world
	for g in lv.gifts.have:
		if ShutTests.POWERS.has(g):
			s.gift = ShutTests.POWERS[g]
	for x in lv.extras:
		if ShutTests.POWERS.has(x.d.get("power", "")):
			s.gift = ShutTests.POWERS[x.d.power]
		x.all_open()
		x.solved()
	s._read([], false)
	for x in lv.extras:
		if not x.crossing().is_empty():
			s.over.append(x.crossing())
	var seen := s._flood()
	var way := SliceWayside.new(lv.plan, true)
	var worth := {} # squares of 6 m in which something stands
	for b: SliceWorld.Box in lv.world.boxes:
		worth[Vector2i(floori(b.c.x / 6.0), floori(b.c.y / 6.0))] = true
	for key in ["buildings", "props", "folk", "animals", "fallen", "ruins"]:
		for q in lv.plan.d[key]:
			var at: Variant = q.get("at") if q is Dictionary else q.slice(1) if q.size() > 0 and q[0] is String else q
			if at is Array and at.size() > 1:
				worth[Vector2i(floori(at[0] / 6.0), floori(at[1] / 6.0))] = true
	if lv.world.country.way: # holes in the border, and why: where he steps through
		var b := lv.world.country.way
		var why := {}
		for c: Vector2i in seen:
			var e := b.past(c.x, c.y)
			if e > 1.2 and e < 2.3 and not b.barred(c.x, c.y):
				var k := "water" if not b.closes(lv.world, c.x, c.y) else "stone" if lv.world.stony_at(c.x, c.y) else "court" if lv.in_court(c.x, c.y) or lv._in_ruin(c.x, c.y) else "building" if not lv.world.near_boxes(Vector3(c.x, 0, c.y)).is_empty() else "other"
				why[k] = why.get(k, []) + [c]
		for k in why:
			print("    hole, %s: %d, as at %s" % [k, why[k].size(), why[k].slice(0, 3)])
		for c: Vector2i in seen:
			if b.past(c.x, c.y) > 7.0:
				var says := ""
				var q := c
				for i in 12:
					says += "%d,%d (%.0f m, %.1f)  " % [q.x, q.y, s.tops.get(q, 0.0), b.past(q.x, q.y)]
					if not s.came.has(q) or b.past(q.x, q.y) < 0.0:
						break
					q = s.came[q]
				print("    hole, he came out by: " + says)
				break
	var land := 0
	var bands := [0, 0, 0, 0] # to 12, 20, 30, further
	var void_ := {}
	var furthest := 0.0
	var where := Vector2i.ZERO
	for c: Vector2i in seen:
		if s.tops.get(c, 0.0) < SliceWorld.WATER - 0.5: # swimming
			continue
		land += 1
		var off := way.off(c.x, c.y)
		bands[0 if off < 12.0 else 1 if off < 20.0 else 2 if off < 30.0 else 3] += 1
		if off > furthest:
			furthest = off
			where = c
		if off > NOTHING and not _near(worth, c):
			void_[c] = true
	var all: int = void_.size()
	print("  STRAY %s: land %d, off the way under 12 m %d%%, 12 to 20 %d%%, 20 to 30 %d%%, more %d%%; furthest %d m at %s; EMPTY %d" % [lv.plan.id, land, bands[0] * 100 / maxi(1, land), bands[1] * 100 / maxi(1, land), bands[2] * 100 / maxi(1, land), bands[3] * 100 / maxi(1, land), furthest, where, all])
	var heaps: Array = []
	while not void_.is_empty():
		var first: Vector2i = void_.keys()[0]
		void_.erase(first)
		var todo := [first]
		var sum := Vector2.ZERO
		var n := 0
		while not todo.is_empty():
			var c: Vector2i = todo.pop_back()
			n += 1
			sum += Vector2(c)
			for q in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if void_.erase(c + q):
					todo.append(c + q)
		heaps.append([n, sum / n])
	heaps.sort_custom(func(a, b): return a[0] > b[0])
	for q in heaps.slice(0, 5):
		if q[0] > 60:
			print("    nothing: %d square metres round %d, %d" % [q[0], q[1].x, q[1].y])
	t._check(all < ROOM, "no land where he walks into nothing (%d square metres)" % all)
	for m in lv.plan.d.tasks:
		var at: Array = m.get("area", m.get("at", [])) if m is Dictionary else []
		if at.size() == 2 or at.size() == 3 and absf(at[2]) < 40.0:
			t._check(lv.world.country.way == null or lv.world.country.way.past(at[0], at[1]) < -2.0, "the step %s lies inside the border" % m.get("id", ""))
	if draw != "":
		_draw(way, seen, s.tops, lv, draw)


static func _near(worth: Dictionary, c: Vector2i) -> bool:
	var n := ceili(WORTH / 6.0) - 1
	var m := Vector2i(floori(c.x / 6.0), floori(c.y / 6.0))
	for i in range(-n, n + 1):
		for j in range(-n, n + 1):
			if worth.has(m + Vector2i(i, j)):
				return true
	return false


## A picture of it, seen as on the screen turned: up = +z. Green: the way; grey: reached; red: far; blue: the border.
static func _draw(way: SliceWayside, seen: Dictionary, _tops: Dictionary, lv: SliceLevel, to: String) -> void:
	var im := Image.create(way.w, way.h, false, Image.FORMAT_RGB8)
	for j in way.h:
		for i in way.w:
			var c := Vector2i(way.x0 + i, way.z0 + j)
			var f := way.far[j * way.w + i]
			var col := Color(0.05, 0.05, 0.08)
			if seen.has(c):
				col = Color(0.1, 0.75, 0.2) if f <= 0.0 else Color(0.5, 0.5, 0.45) if f < 12.0 else Color(0.65, 0.6, 0.3) if f < 26.0 else Color(0.8, 0.15, 0.1)
			elif f <= 0.0:
				col = Color(0.05, 0.35, 0.1)
			if lv.world.country.way and absf(lv.world.country.way.past(c.x, c.y)) < 1.0:
				col = Color(0.2, 0.5, 1.0)
			im.set_pixel(i, way.h - 1 - j, col)
	im.save_png(to)
