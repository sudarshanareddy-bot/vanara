class_name SliceThicket
extends RefCounted
## One rule for every camp: whoever keeps watch there can be reached from the
## leaves. A loose ring of tall fern grows round the camp, and from it a chain
## of patches, one short dash apart, leads up behind each guard. What a level's
## own file plants ("hides") counts, and nothing is planted twice.

const DASH := 3.4 ## from the middle of one patch to the next
const NEAR := 3.3 ## a patch this close to a guard's post is close enough
const OUT := 8.5 ## this far from every guard a chain may begin
const MOST := 30 ## patches round one camp

var lv: SliceLevel
var posts: Array[Vector2] = [] ## where guards stand or turn
var walks: Array = [] ## [from, to] of every beat
var shy: Array[Vector2] = [] ## what must stay in plain sight
var fires: Array[Vector2] = []
var grown: Array[Vector3] = [] ## x, z, radius
var planted := 0
var _rng := RandomNumberGenerator.new()


## All camps and all steps with guards of the level.
static func round_all(level: SliceLevel) -> int:
	var realm := level.plan.realm
	if realm.grass < 0.2 or realm.walls > 0.0 or realm.paved > 0.5:
		return 0 # a cave or a paved street
	var n := 0
	for c: Dictionary in level.plan.camps.values():
		n += _round(level, c.guards, [], c.get("clear", []))
	for m in level.missions:
		if m.d.get("guards") is Array and not m.d.guards.is_empty():
			n += _round(level, m.d.guards, m.d.get("fires", []), [])
	return n


static func _round(level: SliceLevel, guards: Array, fires_: Array, _clear: Array) -> int:
	var t := SliceThicket.new()
	t.lv = level
	for g: Variant in guards:
		if not g is Dictionary or not (g.has("at") or g.get("beat", [])):
			continue
		var beat: Array = g.get("beat", [])
		var ps: Array = beat if beat else [g.at]
		for i in ps.size():
			t.posts.append(Vector2(ps[i][0], ps[i][1]))
			if i > 0:
				t.walks.append([Vector2(ps[i - 1][0], ps[i - 1][1]), Vector2(ps[i][0], ps[i][1])])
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
	t._grow()
	return t.planted


func _grow() -> void:
	var mid := Vector2.ZERO
	for p in posts:
		mid += p / posts.size()
	for p in posts:
		_reach(p, mid)
	var wide := 0.0
	for p in posts:
		wide = maxf(wide, p.distance_to(mid))
	var ring := clampf(wide + 5.0, 8.0, 17.0)
	var n := clampi(int(TAU * ring / 6.0), 6, 16)
	for i in n:
		var a := TAU * i / n + _rng.randf_range(-0.12, 0.12)
		var at := mid + Vector2.from_angle(a) * (ring + _rng.randf_range(-1.2, 1.4))
		if _gap(at) > DASH:
			_plant(at, _rng.randf_range(1.4, 1.9))


## How far the nearest patch is.
func _gap(at: Vector2) -> float:
	var least := INF
	for g in grown:
		least = minf(least, Vector2(g.x, g.y).distance_to(at))
	return least


func _guards(at: Vector2) -> float:
	var least := INF
	for p in posts:
		least = minf(least, p.distance_to(at))
	for w in walks:
		least = minf(least, Geometry2D.get_closest_point_to_segment(at, w[0], w[1]).distance_to(at))
	return least


func _fits(at: Vector2, r: float) -> bool:
	if _guards(at) < r + 0.7 or lv.world.country.wet(at.x, at.y) > -1.5 or lv.world.stony_at(at.x, at.y):
		return false
	if lv.world.grad(at.x, at.y).length() > 0.75 or lv._in_ruin(at.x, at.y) or SliceBuildings.crowds(lv.world.feet, at.x, at.y, r):
		return false
	if fires.any(func(f: Vector2) -> bool: return f.distance_to(at) < r + 1.0) or shy.any(func(s: Vector2) -> bool: return s.distance_to(at) < r + 1.6):
		return false
	return not lv._tree_spots.any(func(t: Vector3) -> bool: return Vector2(t.x, t.y).distance_to(at) < 1.0)


func _plant(at: Vector2, r: float) -> bool:
	if planted >= MOST or not _fits(at, r):
		return false
	grown.append(Vector3(at.x, at.y, r))
	lv.grow_hide(at.x, at.y, r)
	planted += 1
	return true


## A way through the leaves to this post: first the last patch, close behind
## him, then outward until the next patch is one that is there already, or far
## enough from everybody.
func _reach(post: Vector2, mid: Vector2) -> void:
	var out := (post - mid).normalized() if post.distance_to(mid) > 0.5 else Vector2.from_angle(_rng.randf() * TAU)
	if _gap(post) < NEAR:
		return
	var at := Vector2.INF
	var least := INF
	for i in 20:
		var a := Vector2.from_angle(TAU * i / 20.0)
		for far: float in [2.1, 2.7]:
			var q := post + a * far
			if not _fits(q, 1.3):
				continue
			var cost := a.angle_to(out) * a.angle_to(out) * 0.6 + minf(_gap(q), 9.0) * 0.35 + far * 0.4
			if cost < least:
				least = cost
				at = q
	if at == Vector2.INF:
		return
	var linked := _gap(at) <= DASH + 0.3
	_plant(at, 1.3)
	for step in 5:
		if linked or _guards(at) > OUT:
			return
		var next := Vector2.INF
		for turn: float in [0.0, 0.45, -0.45, 0.9, -0.9]:
			var q := at + out.rotated(turn + _rng.randf_range(-0.12, 0.12)) * DASH
			if _fits(q, 1.35):
				next = q
				break
		if next == Vector2.INF:
			return
		linked = _others(next, at) <= DASH + 0.3
		_plant(next, _rng.randf_range(1.35, 1.65))
		at = next


## How far the nearest patch is, but for the one he comes from.
func _others(at: Vector2, but: Vector2) -> float:
	var least := INF
	for g in grown:
		var p := Vector2(g.x, g.y)
		if p.distance_to(but) > 0.1:
			least = minf(least, p.distance_to(at))
	return least
