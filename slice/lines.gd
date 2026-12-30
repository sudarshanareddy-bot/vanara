class_name SliceLines
extends RefCounted
## Roads and rivers laid along a few points in the level builder ("lines" in a level's file): {"do": path | stone | river,
## "wide" (metres from side to side), "deep" (rivers), "way": [[x, z, percent of the width here], ...]}. A smooth curve
## goes through the points. A river cuts its bed down to the water; a road lies on the ground, evens out what is too
## steep, and where it meets a river it crosses by a ford. Roads count as paths for plants, rakshasas and the map.

const KINDS := {
	"path": {"says": "Earth road", "wide": 5.0},
	"stone": {"says": "Stone road", "wide": 5.0},
	"river": {"says": "River", "wide": 8.0, "deep": 1.8},
}
const STEP := 1.5 ## metres from one place on the curve to the next
const REACH := 10.0 ## how far beside a road its nearness is known
const FORD := 0.3 ## metres of water over a road that crosses a river
const STEEP := 0.42 ## a road climbs no more than this on each metre

static var _kept := {} ## what a line was -> what was made of it, so that only the changed one is worked out again


## Places on the curve, each [x, z, half its width].
static func curve(s: Dictionary) -> PackedVector3Array:
	var out := PackedVector3Array()
	var way: Array = s.way
	var half := maxf(float(s.wide), 1.0) * 0.5
	var p := []
	for q in way:
		var v := Vector3(q[0], q[1], half * (float(q[2]) if q.size() > 2 else 100.0) / 100.0)
		if p.is_empty() or Vector2(p[-1].x - v.x, p[-1].y - v.y).length() > 0.2:
			p.append(v)
	if p.size() < 2:
		return out
	var lean := [] # which way the curve goes at each point, and how fast it widens, for each metre
	for i in p.size():
		var a: Vector3 = p[maxi(i - 1, 0)]
		var b: Vector3 = p[mini(i + 1, p.size() - 1)]
		var before := maxf(Vector2(p[i].x - a.x, p[i].y - a.y).length(), 0.001)
		var after := maxf(Vector2(b.x - p[i].x, b.y - p[i].y).length(), 0.001)
		if i == 0:
			lean.append((b - p[i]) / after)
		elif i == p.size() - 1:
			lean.append((p[i] - a) / before)
		else:
			lean.append(((p[i] - a) / before * after + (b - p[i]) / after * before) / (before + after))
	for i in p.size() - 1:
		var far := Vector2(p[i + 1].x - p[i].x, p[i + 1].y - p[i].y).length()
		var n := maxi(ceili(far / STEP), 1)
		for k in n:
			var t := float(k) / n
			var tt := t * t
			var ttt := tt * t
			var v: Vector3 = p[i] * (2 * ttt - 3 * tt + 1) + lean[i] * far * (ttt - 2 * tt + t) + p[i + 1] * (3 * tt - 2 * ttt) + lean[i + 1] * far * (ttt - tt)
			v.z = maxf(v.z, 0.4)
			out.append(v)
	out.append(p[-1])
	return out


## For each metre round the line: how far it is to its edge (negative on it), and which place on the curve is nearest.
static func field(s: Dictionary) -> Dictionary:
	var key := hash([s.way, s.wide])
	if _kept.has(key):
		return _kept[key]
	var pts := curve(s)
	if pts.is_empty():
		return {}
	var a := Vector2(INF, INF)
	var b := -a
	for q in pts:
		a = a.min(Vector2(q.x - q.z, q.y - q.z))
		b = b.max(Vector2(q.x + q.z, q.y + q.z))
	var x0 := floori(a.x - REACH)
	var z0 := floori(a.y - REACH)
	var w := ceili(b.x + REACH) - x0 + 1
	var h := ceili(b.y + REACH) - z0 + 1
	var gap := PackedFloat32Array()
	var along := PackedFloat32Array()
	gap.resize(w * h)
	gap.fill(INF)
	along.resize(w * h)
	for i in pts.size() - 1:
		var p := Vector2(pts[i].x, pts[i].y)
		var q := Vector2(pts[i + 1].x, pts[i + 1].y)
		var ab := q - p
		var long := maxf(ab.length_squared(), 0.0001)
		var more := maxf(pts[i].z, pts[i + 1].z) + REACH
		for z in range(floori(minf(p.y, q.y) - more), ceili(maxf(p.y, q.y) + more) + 1):
			for x in range(floori(minf(p.x, q.x) - more), ceili(maxf(p.x, q.x) + more) + 1):
				var v := Vector2(x, z) - p
				var t := clampf(v.dot(ab) / long, 0.0, 1.0)
				var d := (v - ab * t).length() - lerpf(pts[i].z, pts[i + 1].z, t)
				var k := (z - z0) * w + x - x0
				if d < gap[k]:
					gap[k] = d
					along[k] = i + t
	var f := {"x": x0, "z": z0, "w": w, "h": h, "gap": gap, "along": along, "pts": pts}
	if _kept.size() > 200:
		_kept.clear()
	_kept[key] = f
	return f


## Metres to the edge of the line, negative on it; INF where it is far away.
static func gap_at(f: Dictionary, p: Vector2) -> float:
	var u: float = p.x - f.x
	var v: float = p.y - f.z
	var i := floori(u)
	var j := floori(v)
	if i < 0 or j < 0 or i >= f.w - 1 or j >= f.h - 1:
		return INF
	var k: int = j * f.w + i
	var g: PackedFloat32Array = f.gap
	var most := maxf(maxf(g[k], g[k + 1]), maxf(g[k + f.w], g[k + f.w + 1]))
	if most == INF:
		return INF
	return lerpf(lerpf(g[k], g[k + 1], u - i), lerpf(g[k + f.w], g[k + f.w + 1], u - i), v - j)


## The fields of all lines of these kinds.
static func fields(lines: Array, kinds: Array) -> Array:
	var out := []
	for s: Dictionary in lines:
		if s.get("do", "") in kinds:
			var f := field(s)
			if not f.is_empty():
				out.append(f)
	return out


static func bounds(f: Dictionary) -> Rect2:
	return Rect2(f.x, f.z, f.w, f.h)


static func lay(w: SliceWorld) -> void:
	var lines: Array = w.plan.d.lines
	for s: Dictionary in lines:
		if s.get("do", "") == "river":
			var f := field(s)
			if not f.is_empty():
				_river(w, f, SliceWorld.WATER - float(s.get("deep", 1.8)))
	for f in fields(lines, ["path", "stone"]):
		_road(w, f)


static func _river(w: SliceWorld, f: Dictionary, bed: float) -> void:
	for j in range(maxi(f.z, w.z0), mini(f.z + f.h - 1, w.z0 + w.deep) + 1):
		for i in range(maxi(f.x, w.x0), mini(f.x + f.w - 1, w.x0 + w.wide) + 1):
			var d: float = f.gap[(j - f.z) * f.w + i - f.x]
			if d > SliceShape.BANK + 1.0:
				continue
			var k := (j - w.z0) * (w.wide + 1) + i - w.x0
			var rough := w._edge.get_noise_2d(i, j) * 0.7
			w.heights[k] = minf(w.heights[k], lerpf(bed, w.heights[k], smoothstep(-0.4, SliceShape.BANK, d + rough)))


static func _road(w: SliceWorld, f: Dictionary) -> void:
	var pts: PackedVector3Array = f.pts
	var n := pts.size()
	var raw := PackedFloat32Array()
	var wet := SliceWorld.WATER - FORD
	for q in pts:
		raw.append(w.height(q.x, q.y))
	var y := PackedFloat32Array()
	for i in n: # even, as if many feet had gone over it
		var sum := 0.0
		var many := 0
		for k in range(maxi(i - 3, 0), mini(i + 3, n - 1) + 1):
			sum += maxf(raw[k], wet)
			many += 1
		y.append(wet if raw[i] < wet else sum / many)
	for i in range(1, n):
		y[i] = minf(y[i], y[i - 1] + STEEP * Vector2(pts[i].x - pts[i - 1].x, pts[i].y - pts[i - 1].y).length())
	for i in range(n - 2, -1, -1):
		y[i] = minf(y[i], y[i + 1] + STEEP * Vector2(pts[i].x - pts[i + 1].x, pts[i].y - pts[i + 1].y).length())
	for j in range(maxi(f.z, w.z0), mini(f.z + f.h - 1, w.z0 + w.deep) + 1):
		for i in range(maxi(f.x, w.x0), mini(f.x + f.w - 1, w.x0 + w.wide) + 1):
			var at: int = (j - f.z) * f.w + i - f.x
			if f.gap[at] > 2.6 or w.country.wet(i, j) > 0.0: # the great river and the sea are too deep for a ford
				continue
			var s: float = f.along[at]
			var a := mini(floori(s), n - 2)
			var k := (j - w.z0) * (w.wide + 1) + i - w.x0
			w.heights[k] = lerpf(lerpf(y[a], y[a + 1], s - a), w.heights[k], smoothstep(-0.2, 2.6, f.gap[at]))
