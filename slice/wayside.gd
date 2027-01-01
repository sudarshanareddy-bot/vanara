class_name SliceWayside
extends RefCounted
## The way of a level and what lies beside it: how far any place is from where the steps lead him, and where the land closes.
## Made from the level's own file: paths, roads, climbs, steps, camps, lamps, finds, scenes. Nobody draws it by hand, so a
## new fight or find beside the way is inside by itself. Settings for all levels: slice/wayside.json; rules: docs/MAKING-LEVELS.md.

const FILE := "res://slice/wayside.json"
const NEVER := 9999.0
const WANDERS := 5.0 ## how far the border runs in and out
const FIRST := {"kind": "", "wide": 0.0, "look": "thorn", "open": [], "also": [], "not": [], "says": "", "leads": true, "river": false}
## Words of a level's file that hold places of the land, and how much room a place takes when it does not say.
const SPOTS := {"at": 5.0, "area": 5.0, "entry": 4.0, "clear": 5.0, "marks": 4.0, "items": 4.0, "fires": 4.0, "drum": 4.0, "hides": 3.0, "back": 4.0, "wake": 4.0,
	"jars": 4.0, "free": 4.0, "roots": 4.0, "ledges": 3.0, "vein": 3.0, "places": 4.0, "raft": 4.0, "safe": 5.0, "puller": 4.0, "pools": 5.0, "waits": 4.0,
	"refuges": 5.0, "posts": 4.0, "stones": 4.0, "pits": 4.0, "towers": 5.0, "spots": 4.0, "anchors": 4.0, "covers": 4.0, "past": 4.0, "middle": 5.0, "out": 4.0, "in": 4.0, "keeps": 4.0}
const WAYS := ["way", "path", "beat", "ends"] ## lines: [[x, z], [x, z], ...]
const PARTS := ["tasks", "camps", "extras", "lamps", "stones", "boss", "pieces", "loose", "lookouts", "passage", "sides", "allies", "duel", "folk", "looms"]
const SKIP := ["take", "scene", "shots", "cam", "says", "talk", "look", "people", "cast"] ## inside them places are counted from a stage of their own

static var _all := {}

var _edge := FastNoiseLite.new()
var d := {}
var plan: SlicePlan
var wide := 0.0 ## metres of free land beside the way; 0: this level closes nowhere by itself
var x0 := 0
var z0 := 0
var w := 0
var h := 0
var bars := PackedByteArray() ## 1 where something of the border stands that one can see (border.gd): only there is he held
var far := PackedFloat32Array() ## metres to the nearest place of the way, one for each square metre


func _init(of: SlicePlan, measure := false) -> void:
	plan = of
	_edge.seed = 41
	_edge.frequency = 0.035
	if _all.is_empty() and ResourceLoader.exists(FILE):
		_all = (load(FILE) as JSON).data
	d = SlicePlan.filled(_all.get(plan.id, {}), FIRST)
	wide = 0.0 if "--no-border" in OS.get_cmdline_user_args() else float(d.wide) # for comparing
	if wide > 0.0 or measure:
		_measure()


## Does somebody go ahead in this level (leader.gd)? In every level of the game that lies under the open sky.
static func leads_in(of: SlicePlan) -> bool:
	if _all.is_empty() and ResourceLoader.exists(FILE):
		_all = (load(FILE) as JSON).data
	return _all.has(of.id) and _all[of.id].get("leads", true) and of.realm.walls <= 0.0


## Metres from the way; 0 on it.
func off(x: float, z: float) -> float:
	if far.is_empty():
		return 0.0
	var fx := clampf(x - x0, 0.0, w - 1.001)
	var fz := clampf(z - z0, 0.0, h - 1.001)
	var i := int(fx)
	var j := int(fz)
	var k := j * w + i
	return lerpf(lerpf(far[k], far[k + 1], fx - i), lerpf(far[k + w], far[k + w + 1], fx - i), fz - j)


## Metres past the border; negative on free land. It runs in and out a little, as land does.
func past(x: float, z: float) -> float:
	return off(x, z) - wide - _edge.get_noise_2d(x, z) * WANDERS if wide > 0.0 else -NEVER


## Which way is out of the land here.
func out(x: float, z: float) -> Vector2:
	return Vector2(off(x + 2.0, z) - off(x - 2.0, z), off(x, z + 2.0) - off(x, z - 2.0)).normalized()


## Does the border stand on this ground at all? Water closes the land by itself.
func closes(w_: SliceWorld, x: float, z: float) -> bool:
	return w_.country.wet(x, z) < -1.0 and w_.height(x, z) > SliceWorld.WATER - 0.2


## Something that he sees bars the land here, r metres round.
func bar(x: float, z: float, r: float) -> void:
	if bars.is_empty():
		bars.resize(w * h)
	for j in range(maxi(0, ceili(z - r) - z0), mini(h - 1, floori(z + r) - z0) + 1):
		for i in range(maxi(0, ceili(x - r) - x0), mini(w - 1, floori(x + r) - x0) + 1):
			if Vector2(x0 + i - x, z0 + j - z).length() <= r:
				bars[j * w + i] = 1


func barred(x: float, z: float) -> bool:
	var i := roundi(x) - x0
	var j := roundi(z) - z0
	return not bars.is_empty() and i >= 0 and j >= 0 and i < w and j < h and bars[j * w + i] == 1


## The deeper he pushes in, the less way he makes, until he stands still. Coming out is always easy. Where nothing that one
## can see stands in the way he goes through (Reddy must never be stopped by nothing).
func held(from: Vector3, to: Vector3) -> Vector3:
	var e := past(to.x, to.z)
	if e < 0.0 or not barred(to.x, to.z):
		return to
	var o := out(to.x, to.z)
	var step := Vector2(to.x - from.x, to.z - from.z)
	var on := step.dot(o)
	if on <= 0.0:
		return to
	step -= o * on * clampf(e / 1.6, 0.0, 1.0)
	return Vector3(from.x + step.x, to.y, from.z + step.y)


# ------------------------------------------------------------------ where the way goes
func _measure() -> void:
	x0 = floori(plan.middle.x - plan.half.x) - SliceWorld.PAST
	z0 = floori(plan.middle.y - plan.half.y) - SliceWorld.PAST
	w = ceili(plan.middle.x + plan.half.x) + SliceWorld.PAST - x0 + 1
	h = ceili(plan.middle.y + plan.half.y) + SliceWorld.PAST - z0 + 1
	far.resize(w * h)
	far.fill(NEVER)
	for s in plan.trail:
		_line(s[0], s[1], s[2])
	for l in plan.d.lines:
		if l.get("do", l.get("kind", "")) in (["path", "stone", "river"] if d.river else ["path", "stone"]):
			_way(l.way, _num(l.get("wide", 4.0)) * 0.5)
	for c in plan.d.climbs:
		_way(c.way, 4.0)
	_spot(plan.start.x, plan.start.z, 5.0)
	var joined := far.duplicate()
	var loners: Array = []
	for part in PARTS:
		_read(plan.d.get(part, []), part, 0.0, loners)
	for q in d.also:
		_spot(q[0], q[1], q[2] if q.size() > 2 else 5.0)
	for q in d.open:
		_spot(q[0], q[1], q[2])
	if not plan.trail.is_empty() and plan.d.trail.size() > 0: # a place that no path leads to is joined to the nearest one
		for p: Vector2 in loners:
			_join(p, joined)
	_spread()
	var again := false # a tree that the file names beside the way is a perch of it
	for t in plan.d.trees:
		var o := off(t[1], t[2])
		if o > 1.0 and o < 20.0:
			_spot(t[1], t[2], 2.5)
			again = true
	if again:
		_spread()


func _read(v: Variant, key: String, r: float, loners: Array) -> void:
	if v is Dictionary:
		if v.get("type", "") == "sneak" and v.get("area") is Array: # room to go round it unseen
			_spot(v.area[0], v.area[1], float(v.area[2]) + 5.0)
		for k: String in v:
			if k in SKIP:
				continue
			_read(v[k], k, maxf(_num(v.get("burnt", 0.0)) + (5.0 if v.has("guards") else 0.0), maxf(_num(v.get("ring", 0.0)) + 3.0 if v.has("ring") else 0.0, _num(v.get("wide", 0.0)) * 0.5)) if k == "at" else 0.0, loners)
	elif v is Array and not v.is_empty():
		if v.size() > 1 and _is(v[0]) and _is(v[1]):
			if not SPOTS.has(key) or v.size() == 3 and key in ["to", "from"]:
				return
			if absf(v[0] - plan.middle.x) > plan.half.x + 40.0 or absf(v[1] - plan.middle.y) > plan.half.y + 40.0:
				return
			var more: float = v[2] if key in ["area", "at", "clear", "safe"] and v.size() == 3 and _is(v[2]) and absf(v[2]) < 40.0 else 0.0
			_spot(v[0], v[1], maxf(SPOTS[key], maxf(r, more)))
			loners.append(Vector2(v[0], v[1]))
		elif key in WAYS and v[0] is Array and v[0].size() > 1 and _is(v[0][0]):
			_way(v, 3.0)
			loners.append(Vector2(v[0][0], v[0][1]))
		else:
			for q in v:
				_read(q, key, r, loners)


static func _num(v: Variant) -> float:
	return float(v) if _is(v) else 0.0


static func _is(v: Variant) -> bool:
	return v is float or v is int


func _way(pts: Array, r: float) -> void:
	for i in pts.size() - 1:
		if pts[i] is Array and pts[i + 1] is Array and pts[i].size() > 1 and pts[i + 1].size() > 1 and _is(pts[i][0]) and _is(pts[i + 1][0]):
			_line(Vector2(pts[i][0], pts[i][1]), Vector2(pts[i + 1][0], pts[i + 1][1]), r)


func _spot(x: float, z: float, r: float) -> void:
	_line(Vector2(x, z), Vector2(x, z), r)


func _line(a: Vector2, b: Vector2, r: float) -> void:
	for j in range(maxi(0, floori(minf(a.y, b.y) - r) - z0), mini(h - 1, ceili(maxf(a.y, b.y) + r) - z0) + 1):
		for i in range(maxi(0, floori(minf(a.x, b.x) - r) - x0), mini(w - 1, ceili(maxf(a.x, b.x) + r) - x0) + 1):
			var p := Vector2(x0 + i, z0 + j)
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) <= r:
				far[j * w + i] = 0.0


func _join(p: Vector2, to: PackedFloat32Array) -> void:
	var ci := roundi(p.x) - x0
	var cj := roundi(p.y) - z0
	for r in range(0, 90):
		var best := Vector2.INF
		for k in maxi(1, r * 8):
			var a := TAU * k / maxf(1.0, r * 8)
			var i := ci + roundi(cos(a) * r)
			var j := cj + roundi(sin(a) * r)
			if i >= 0 and j >= 0 and i < w and j < h and to[j * w + i] == 0.0:
				best = Vector2(x0 + i, z0 + j)
				break
		if best != Vector2.INF:
			if r > 3:
				_line(p, best, 2.5)
			return


## Every square learns how far the way is (two sweeps).
func _spread() -> void:
	const A := 1.0
	const B := 1.4142
	for j in h:
		for i in w:
			var k := j * w + i
			var v := far[k]
			if v == 0.0:
				continue
			if i > 0: v = minf(v, far[k - 1] + A)
			if j > 0:
				v = minf(v, far[k - w] + A)
				if i > 0: v = minf(v, far[k - w - 1] + B)
				if i < w - 1: v = minf(v, far[k - w + 1] + B)
			far[k] = v
	for j in range(h - 1, -1, -1):
		for i in range(w - 1, -1, -1):
			var k := j * w + i
			var v := far[k]
			if v == 0.0:
				continue
			if i < w - 1: v = minf(v, far[k + 1] + A)
			if j < h - 1:
				v = minf(v, far[k + w] + A)
				if i < w - 1: v = minf(v, far[k + w + 1] + B)
				if i > 0: v = minf(v, far[k + w - 1] + B)
			far[k] = v
