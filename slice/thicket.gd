class_name SliceThicket
extends RefCounted
## Hiding places with a purpose. Where rakshasas keep watch, tall fern grows as a
## way in: it begins beside the path Angada comes by, out of everybody's sight,
## and goes from tree to rock to wall, one short dash at a time, up behind each
## guard and to the middle of each long walk. Nothing hides him anywhere else but
## the deep jungle. What a level's own file plants ("hides") is used first.

const DASH := 4.4 ## from the middle of one clump to the next
const NEAR := 3.2 ## a clump this close to a guard's post is close enough
const OUT := 10.0 ## the way in begins this far from every guard
const MOST := 20 ## clumps round one camp
const STEP := 0.8 ## squares in which the way is looked for
const WIDE := 26 ## and how many of them to each side of the camp's middle

static var report: Array[String] = [] ## for the plan drawing: what grew where, and which guards nobody can creep up to

var lv: SliceLevel
var from := Vector2.ZERO ## where he comes from
var posts: Array[Vector2] = [] ## where guards stand or turn
var ends: Array[Vector2] = [] ## what he wants to come close to: posts, and the middle of long walks
var walks: Array = [] ## [from, to] of every beat
var shy: Array[Vector2] = [] ## what must stay in plain sight
var fires: Array[Vector2] = []
var grown: Array[Vector3] = [] ## x, z, radius
var planted := 0
var _trees := PackedVector2Array() ## the trees round this camp
var _stones: Array[Vector3] = [] ## and the rocks: x, z, size
var _mid := Vector2.ZERO
var _grid := AStarGrid2D.new()
var _rng := RandomNumberGenerator.new()


## All camps and all steps with guards of the level.
static func round_all(level: SliceLevel) -> int:
	var realm := level.plan.realm
	if realm.grass < 0.2 or realm.walls > 0.0 or realm.paved > 0.5:
		return 0 # a cave or a paved street
	report.clear()
	var n := 0
	var at := Vector2(level.plan.start.x, level.plan.start.z)
	for c: Dictionary in level.plan.camps.values():
		n += _round(level, c.guards, [], at)
		at = Vector2(c.at[0], c.at[1])
	at = Vector2(level.plan.start.x, level.plan.start.z)
	for m in level.missions:
		if m.d.get("guards") is Array and not m.d.guards.is_empty() and level.off_the_line(m.d.entry[0], m.d.entry[1]) > 0.0:
			n += _round(level, m.d.guards, m.d.get("fires", []), at)
		if m.d.get("main", false):
			at = Vector2(m.d.entry[0], m.d.entry[1])
	return n


static func _round(level: SliceLevel, guards: Array, fires_: Array, comes_from: Vector2) -> int:
	var t := SliceThicket.new()
	t.lv = level
	t.from = comes_from
	for g: Variant in guards:
		if not g is Dictionary or not (g.has("at") or g.get("beat", [])):
			continue
		var beat: Array = g.get("beat", [])
		var ps: Array = beat if beat else [g.at]
		for i in ps.size():
			var p := Vector2(ps[i][0], ps[i][1])
			t.posts.append(p)
			t.ends.append(p)
			if i > 0:
				var last := Vector2(ps[i - 1][0], ps[i - 1][1])
				t.walks.append([last, p])
				if last.distance_to(p) > 7.0:
					t.ends.append((last + p) * 0.5)
	if t.posts.is_empty():
		return 0
	for f in fires_:
		t.fires.append(Vector2(f[0], f[1]))
	for s in level._seen_spots:
		if not t.posts.any(func(p: Vector2) -> bool: return p.distance_to(s) < 0.5):
			t.shy.append(s)
	for c in level.world.covers:
		t.grown.append(c)
	t._rng.seed = int(t.posts[0].x * 31.0 + t.posts[0].y * 77.0)
	var ms := Time.get_ticks_msec()
	t._grow()
	var far := t.posts.filter(func(p: Vector2) -> bool: return t._gap(p) > NEAR + 0.4)
	report.append("%d clumps, %d of %d posts within reach%s, %d ms" % [t.planted, t.posts.size() - far.size(), t.posts.size(), "" if far.is_empty() else " (not " + ", ".join(far.map(func(p: Vector2) -> String: return "%.0f,%.0f" % [p.x, p.y])) + ")", Time.get_ticks_msec() - ms])
	return t.planted


func _grow() -> void:
	for p in posts:
		_mid += p / posts.size()
	for q in lv._tree_spots:
		if Vector2(q.x, q.y).distance_to(_mid) < WIDE * STEP * 1.5:
			_trees.append(Vector2(q.x, q.y))
	for q in lv.world.stones:
		var o: Vector3 = q.xf.origin
		if Vector2(o.x, o.z).distance_to(_mid) < WIDE * STEP * 1.5:
			_stones.append(Vector3(o.x, o.z, q.r))
	_survey()
	var door := _door()
	if door == Vector2.INF:
		return
	if _gap(door) > DASH * 0.7:
		_plant(door, 1.45, (_mid - door).normalized())
	else:
		door = _nearest(door)
	var net: Array[Vector2] = [door] # what already hangs together
	ends.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(door) < b.distance_to(door))
	for e in ends:
		if net.any(func(q: Vector2) -> bool: return q.distance_to(e) < NEAR):
			continue
		var last := _behind(e, net)
		if last == Vector2.INF:
			continue
		var start := net[0]
		for q in net:
			if q.distance_to(last) < start.distance_to(last):
				start = q
		_lane(start, last, net)


## The land round the camp: where a clump may stand, and how well it suits the ground there.
func _survey() -> void:
	_grid.region = Rect2i(-WIDE, -WIDE, WIDE * 2 + 1, WIDE * 2 + 1)
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	for z in range(-WIDE, WIDE + 1):
		for x in range(-WIDE, WIDE + 1):
			var q := _mid + Vector2(x, z) * STEP
			var i := Vector2i(x, z)
			if not _fits(q, 1.1):
				_grid.set_point_solid(i)
			else:
				_grid.set_point_weight_scale(i, _open(q))


func _sq(at: Vector2) -> Vector2i:
	return Vector2i(((at - _mid) / STEP).round()).clamp(Vector2i(-WIDE, -WIDE), Vector2i(WIDE, WIDE))


## 1 at the foot of a tree, a rock or a wall, where fern grows of itself; more out in the open.
func _open(at: Vector2) -> float:
	var near := 9.0
	for t in _trees:
		near = minf(near, t.distance_to(at) - 0.8)
	for s in _stones:
		near = minf(near, Vector2(s.x, s.y).distance_to(at) - s.z)
	if near > 1.5 and (SliceBuildings.crowds(lv.world.feet, at.x, at.y, 2.6) or lv.world.grad(at.x, at.y).length() > 0.45):
		near = 1.0
	var w := 1.0 + clampf((near - 1.0) * 0.45, 0.0, 1.6)
	if lv.plan.trail_dist(at) < 1.2: # the path itself stays free
		w += 3.0
	return w + clampf((4.0 - _guards(at)) * 0.5, 0.0, 1.2)


## Where the way in begins: beside the path on his side of the camp, out of their sight.
func _door() -> Vector2:
	var toward := (from - _mid).normalized() if from.distance_to(_mid) > 1.0 else Vector2(-1, 0)
	var best := Vector2.INF
	var least := INF
	for i in 36:
		for far in 4:
			var q := posts[i % posts.size()] + Vector2.from_angle(TAU * i / 36.0) * (OUT + far)
			q = _mid + Vector2(_sq(q)) * STEP
			var g := _guards(q)
			if g < OUT - 1.5 or not _fits(q, 1.45):
				continue
			var beside := lv.plan.trail_dist(q)
			var cost := absf((q - _mid).angle_to(toward)) * 5.0 + absf(g - OUT) * 0.6 + clampf(absf(beside - 1.8), 0.0, 6.0) * 0.8 + _open(q)
			if cost < least:
				least = cost
				best = q
	return best


## The last clump, close to this guard: on the side away from the camp's middle, near what is there.
func _behind(post: Vector2, net: Array[Vector2]) -> Vector2:
	var out := (post - _mid).normalized() if post.distance_to(_mid) > 1.5 else Vector2.ZERO
	var best := Vector2.INF
	var least := INF
	for i in 24:
		var a := Vector2.from_angle(TAU * i / 24.0)
		for far: float in [2.2, 2.7, 3.2]:
			var q := post + a * far
			if not _fits(q, 1.15):
				continue
			var hop := INF
			for n in net:
				hop = minf(hop, n.distance_to(q))
			var cost := (1.0 - a.dot(out)) * 1.4 + minf(hop, 14.0) * 0.22 + far * 0.5 + _open(q)
			if cost < least:
				least = cost
				best = q
	return best


## Clumps from what hangs together already to the last one, a dash apart.
func _lane(start: Vector2, last: Vector2, net: Array[Vector2]) -> void:
	var a := _sq(start)
	var b := _sq(last)
	_grid.set_point_solid(a, false)
	_grid.set_point_solid(b, false)
	var path: Array[Vector2] = []
	for i in _grid.get_id_path(a, b):
		path.append(_mid + Vector2(i) * STEP)
	if path.is_empty():
		return
	var at := start
	for k in path.size():
		var q := path[k]
		if q.distance_to(at) < DASH or q.distance_to(last) < DASH * 0.6:
			continue
		var there := _nearest(q)
		if there.distance_to(q) < DASH * 0.6: # one grows here already
			at = there
			if not net.has(there):
				net.append(there)
			continue
		var way := (path[mini(k + 3, path.size() - 1)] - path[maxi(k - 3, 0)]).normalized()
		q += way.orthogonal() * _rng.randf_range(-0.35, 0.35)
		if _plant(q, _rng.randf_range(1.05, 1.4), way):
			at = q
			net.append(q)
	if _gap(last) < 1.6:
		net.append(_nearest(last))
	elif _plant(last, 1.15, (last - at).normalized()):
		net.append(last)


func _nearest(at: Vector2) -> Vector2:
	var best := Vector2.INF
	for g in grown:
		if Vector2(g.x, g.y).distance_squared_to(at) < best.distance_squared_to(at):
			best = Vector2(g.x, g.y)
	return best


## How far the nearest clump is.
func _gap(at: Vector2) -> float:
	return INF if grown.is_empty() else _nearest(at).distance_to(at)


func _guards(at: Vector2) -> float:
	var least := INF
	for p in posts:
		least = minf(least, p.distance_to(at))
	for w in walks:
		least = minf(least, Geometry2D.get_closest_point_to_segment(at, w[0], w[1]).distance_to(at))
	return least


func _fits(at: Vector2, r: float) -> bool:
	if lv.missions.any(func(m) -> bool: return m.d.type == "scene" and m.keeps_clear(at.x, at.y)):
		return false # the people of a scene stand free
	if lv.prays_at(at.x, at.y) or lv.plants.mix_at(at.x, at.y) == "clear":
		return false
	if _guards(at) < r + 0.6 or lv.world.country.wet(at.x, at.y) > -1.5 or lv.world.stony_at(at.x, at.y):
		return false
	if lv.world.pond_at(at.x, at.y) > -1.0 or lv.world.rim(at.x, at.y) > 2.0:
		return false
	if lv.world.grad(at.x, at.y).length() > 0.75 or lv._in_ruin(at.x, at.y) or SliceBuildings.crowds(lv.world.feet, at.x, at.y, r * 0.7):
		return false
	if fires.any(func(f: Vector2) -> bool: return f.distance_to(at) < r + 1.0) or shy.any(func(s: Vector2) -> bool: return s.distance_to(at) < r + 1.6):
		return false
	for t in _trees:
		if t.distance_squared_to(at) < 1.0:
			return false
	return true


func _plant(at: Vector2, r: float, way: Vector2) -> bool:
	if planted >= MOST:
		return false
	grown.append(Vector3(at.x, at.y, r))
	lv.grow_hide(at.x, at.y, r, way)
	planted += 1
	return true
