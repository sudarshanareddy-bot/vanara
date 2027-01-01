class_name SliceCountry
extends RefCounted
## The country a level lies in: Kishkindha, inland. One river runs past one
## side of the land and bends away beyond it; everywhere else granite hills
## rise, heaps of boulders like those round Hampi, and behind them forest, out
## to the places the old story names. It answers one question for any point,
## near or far: how high is the ground here, before anything is built on it?
##
## Nothing here is an invisible wall. The river's current turns swimmers back,
## and behind the hills stands a thorn forest too thick to push through.
## A file says what lies out there under "country" (docs/MAKING-LEVELS.md).

static var drag := Vector3.ZERO ## what else pulls at a swimmer (tasks/surge.gd)
static var WATER := -8.0 ## how high the water stands; a flood moves it (tasks/flood.gd)
static var BED := -12.5
const HALF_RIVER := 18.5 ## from its middle to where the bank begins to fall
const HILLS := 42.0 ## how far past the edge of the land he can wander
const REACH := 720.0 ## the country is drawn this far out from the middle

var plan: SlicePlan
var water := "river" ## river, sea (all that side), isle (all round), none: from the realm
var walls := 0.0 ## a cave: rock this high all round instead of hills
var river := PackedVector2Array() ## its middle line, far past both ends of the land
var places: Array = [] ## {name, kind, at, r, h, ...}
var steep_hills := 1.0 ## 0 flat country, 1 as at Hampi
var road: Array = [] ## a road of stones across the sea, instead of a land
var opens := {} ## a wide view from one place, see rise()
var gap: Array = [] ## [[z, z], ...]: here the road is still broken off ("gap" of the land; carry.gd closes it)
var way: SliceWayside ## the way of the level and where the land closes beside it; null: nowhere
var _bend := 0.0 ## up to here the river runs straight
var _x := 0.0
var _edge := FastNoiseLite.new()
var _ridge := FastNoiseLite.new()
var _swell := FastNoiseLite.new()
var _crag := FastNoiseLite.new()


func _init(of: SlicePlan) -> void:
	plan = of
	var beside := SliceWayside.new(plan)
	if beside.wide > 0.0:
		way = beside
	water = plan.realm.water
	walls = plan.realm.walls
	WATER = plan.realm.level
	drag = Vector3.ZERO
	road = plan.d.get("land", {}).get("road", [])
	gap = gaps(plan)
	BED = plan.realm.bed
	_edge.seed = 9
	_edge.frequency = 0.09
	_ridge.seed = 31
	_ridge.frequency = 0.021
	_ridge.fractal_octaves = 3
	_swell.seed = 17
	_swell.frequency = 0.006
	_swell.fractal_octaves = 3
	_crag.seed = 53
	_crag.frequency = 0.016
	_crag.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	_crag.fractal_octaves = 3
	steep_hills = float(plan.d.country.get("hills", 1.0))
	places = plan.d.country.get("places", [])
	opens = plan.d.country.get("opens", {})
	_x = plan.middle.x - plan.half.x - HALF_RIVER
	_bend = plan.middle.y + plan.half.y + 66.0
	river = [Vector2(_x, plan.middle.y - 900.0), Vector2(_x, _bend)]
	for q in [Vector2(14, 18), Vector2(48, 30), Vector2(110, 32), Vector2(190, 30), Vector2(270, 38), Vector2(360, 66), Vector2(470, 60), Vector2(900, 20)]:
		river.append(Vector2(_x, _bend) + q)


## How far a point lies past the side of the road that crosses the sea ("road" of the
## land: [x, z, half as wide as it is there]).
func _off_road(p: Vector2) -> float:
	var out := INF
	for i in road.size() - 1:
		var a := Vector2(road[i][0], road[i][1])
		var ab := Vector2(road[i + 1][0], road[i + 1][1]) - a
		var k := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.01), 0.0, 1.0)
		out = minf(out, p.distance_to(a + ab * k) - lerpf(road[i][2], road[i + 1][2], smoothstep(0.0, 1.0, k)))
	for g in gap:
		out = maxf(out, 2.4 * ((g[1] - g[0]) * 0.5 - absf(p.y - (g[0] + g[1]) * 0.5)))
	return out


## One gap [z, z] or several [[z, z], ...], as the level says.
static func gaps(of: SlicePlan) -> Array:
	var g: Array = of.d.get("land", {}).get("gap", [])
	return [g] if not g.is_empty() and not g[0] is Array else g.duplicate()


## Does this z lie where the road is broken off?
func broken(z: float) -> bool:
	return gap.any(func(g): return z > g[0] and z < g[1])


## Metres past the edge of the land; negative on it.
func rim(x: float, z: float) -> float:
	if not road.is_empty():
		return _off_road(Vector2(x, z)) + _edge.get_noise_2d(x * 2.4, z * 2.4) * 1.2
	var corner := minf(30.0, minf(plan.half.x, plan.half.y))
	var q := (Vector2(x, z) - plan.middle).abs() - plan.half + Vector2(corner, corner)
	return q.max(Vector2.ZERO).length() + minf(maxf(q.x, q.y), 0.0) - corner + _edge.get_noise_2d(x * 0.6, z * 0.6) * 5.0


## Metres past the river's bank: from about 3 on there is water, the middle of
## the stream is at 18; negative on dry land.
func wet(x: float, z: float) -> float:
	match water:
		"none": return -60.0
		"isle": return rim(x, z)
		"sea": # on the side the level names: -x (left on the map from above), x, z or -z
			var past := _x + HALF_RIVER - x
			match plan.realm.get("side", "-x"):
				"x": past = x - plan.middle.x - plan.half.x
				"z": past = z - plan.middle.y - plan.half.y
				"-z": past = plan.middle.y - plan.half.y - z
			return past + float(plan.realm.get("back", 0.0)) + _edge.get_noise_2d(x * 0.6, z * 0.6) * 5.0 # "back": the shore lies so many metres inside the land (what lies beyond are islands)
	var off := absf(x - _x)
	if z > _bend - 30.0:
		var p := Vector2(x, z)
		var bends := not opens.is_empty() # else only the last stretch counts past the bend, so that no river is seen there: an old slip, kept because every other level's land was made with it
		if bends and z >= _bend:
			off = INF
		for i in range(1, river.size() - 1):
			off = minf(off if z < _bend or bends else INF, p.distance_to(Geometry2D.get_closest_point_to_segment(p, river[i], river[i + 1])))
	var out := HALF_RIVER - off + _edge.get_noise_2d(x * 0.6, z * 0.6) * 5.0
	for p in places:
		if p.kind == "lake":
			out = maxf(out, float(p.r) - Vector2(x - p.at[0], z - p.at[1]).length() + _swell.get_noise_2d(x * 3.0, z * 3.0) * 26.0)
	return out


## What the hills add at a point this far past the edge of the land. "opens" of the country: {"at": [x, z], "yaw", "wide": degrees
## to either side, "far": metres}: seen from there the hills lie low so far out, and one looks over a valley to the next ones.
func rise(x: float, z: float, e: float, s: float) -> float:
	var low := open_at(x, z) if e > 0.0 else 0.0
	if low <= 0.0:
		return _rise(x, z, e, s)
	return _rise(x, z, e, s) * lerpf(1.0, 0.13, low) - low * (0.4 - WATER) * smoothstep(-75.0, -3.0, s) * smoothstep(0.0, 30.0, e) # and the ground sinks to the river, so that its water is seen


## 1 in the middle of the valley that "opens" there, 0 outside it. Few trees stand in it (far.gd): the river must be seen.
func open_at(x: float, z: float) -> float:
	if opens.is_empty():
		return 0.0
	var q := Vector2(x - opens.at[0], z - opens.at[1])
	var off := absf(wrapf(rad_to_deg(atan2(q.x, q.y)) - float(opens.yaw), -180.0, 180.0))
	return (1.0 - smoothstep(float(opens.wide) * 0.72, float(opens.wide), off)) * (1.0 - smoothstep(float(opens.far), float(opens.far) * 1.7, q.length()))


func _rise(x: float, z: float, e: float, s: float) -> float:
	if e <= 0.0:
		return 0.0
	if walls > 0.0:
		var w := ((Vector2(x, z) - plan.middle) / plan.half).normalized().dot(Vector2(0.7071, 0.7071))
		return smoothstep(0.0, 4.5, e) * walls * lerpf(0.16, 1.0, smoothstep(-0.35, 0.35, w)) + _crag.get_noise_2d(x * 2.0, z * 2.0) * minf(e, 6.0) * 0.25
	# the hills towards the back of the picture stand tall, those before the
	# camera low, so that they never hide him
	var way := ((Vector2(x, z) - plan.middle) / plan.half).normalized()
	var tall := lerpf(5.0, 17.0, smoothstep(-0.5, 0.6, way.dot(Vector2(0.7071, 0.7071)))) * steep_hills
	var n := clampf(_ridge.get_noise_2d(x, z) * 0.9 + 0.5, 0.0, 1.0)
	var y := smoothstep(0.0, 21.0, e) * (1.0 - 0.7 * smoothstep(27.0, 50.0, e)) * (1.5 + tall * (0.86 * smoothstep(0.3, 0.72, n) + 0.24 * (_crag.get_noise_2d(x * 1.6, z * 1.6) * 0.5 + 0.5)))
	var far := smoothstep(45.0, 260.0, e)
	if far > 0.0:
		y += far * maxf(_swell.get_noise_2d(x, z) + 0.25, 0.0) * 62.0 * steep_hills
		for p in places:
			if float(p.get("h", 0.0)) > 0.0:
				var q := Vector2(x - p.at[0], z - p.at[1]).length() / float(p.r)
				if q < 1.3:
					var k := 1.0 - smoothstep(0.0, 1.25, q + _ridge.get_noise_2d(x * 0.7, z * 0.7) * 0.28)
					y = maxf(y, k * float(p.h) * (0.82 + 0.3 * (_crag.get_noise_2d(x, z) * 0.5 + 0.5)))
	return y * smoothstep(3.0, lerpf(17.0, 70.0, far), -s)


## The river's bed cut into ground of height y.
func cut(y: float, s: float) -> float:
	if not road.is_empty(): # laid stones: a step down to a shelf that the waves wash over
		return y if s <= -0.4 else lerpf(lerpf(y, WATER + 0.45, smoothstep(-0.4, 0.9, s)), BED, smoothstep(2.6, 6.0, s))
	if water == "sea" and plan.realm.get("cliff", false): # the land breaks off
		return y if s <= -1.5 else lerpf(y, BED, smoothstep(-1.5, 2.5, s))
	if water == "sea": # a beach
		return y if s <= -16.0 else lerpf(y, BED, smoothstep(-16.0, 4.0, s))
	return y if s <= -1.0 else lerpf(y, BED, smoothstep(-1.0, 3.0, s))


## The ground far from the level, where no path and no camp lies.
func lie(x: float, z: float) -> float:
	var s := wet(x, z)
	return cut(1.6 + rise(x, z, rim(x, z), s), s)


## How the water moves him who swims at this point. The main stream is stronger
## than any swimmer, and past both ends of the land rapids throw him back.
func current(x: float, z: float) -> Vector3:
	var s := wet(x, z)
	var out := Vector3(wet(x + 1.0, z) - s, 0, wet(x, z + 1.0) - s).normalized()
	if water == "river" and z < _bend and absf(x - _x) < HALF_RIVER + 5.0: # the river itself: always away from the near bank
		out = Vector3(-1, 0, 0)
		if beyond(x, z):
			s = HALF_RIVER * 2.0 - s
	var flow := out.cross(Vector3.UP) * 0.7 - out * clampf((s - 16.0) * 1.1, 0.0, 8.0)
	var past := z - plan.middle.y
	flow.z -= signf(past) * clampf((absf(past) - plan.half.y - 14.0) * 0.6, 0.0, 8.0)
	return flow + drag


## Is he past the middle of the river?
func beyond(x: float, z: float) -> bool:
	return water == "river" and x < _x and z < _bend


## The thorn forest behind the hills: the deeper he pushes in, the less way he
## makes, until he stands still. Coming out is always easy.
func held(from: Vector3, to: Vector3) -> Vector3:
	if not road.is_empty() and to.z < from.z and to.z < road[1][1]: # the way back over the bridge is not the way
		return Vector3(to.x, to.y, from.z + (to.z - from.z) * clampf((to.z - road[1][1]) / 3.0 + 1.0, 0.0, 1.0))
	if way:
		to = way.held(from, to)
	if (Vector2(to.x, to.z) - plan.middle).abs().max(plan.half + Vector2(20, 20)) == plan.half + Vector2(20, 20):
		return to
	var e := rim(to.x, to.z)
	if e < HILLS or wet(to.x, to.z) > 0.0:
		return to
	var out := Vector2(rim(to.x + 1.0, to.z) - e, rim(to.x, to.z + 1.0) - e).normalized()
	var step := Vector2(to.x - from.x, to.z - from.z)
	var on := step.dot(out)
	if on <= 0.0:
		return to
	step -= out * on * clampf((e - HILLS) / 3.0, 0.0, 1.0)
	return Vector3(from.x + step.x, to.y, from.z + step.y)


func in_thorns(p: Vector3) -> bool:
	return wet(p.x, p.z) < 0.0 and (rim(p.x, p.z) > HILLS + 0.5 or way != null and way.past(p.x, p.z) > 0.3 and way.barred(p.x, p.z))
