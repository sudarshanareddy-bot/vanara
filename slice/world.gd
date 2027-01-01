class_name SliceWorld
extends RefCounted
## The solid shape of the level: ground, trees and ruins, and the questions
## everyone asks about it ("what is under me?", "what am I touching?").
## Nothing here is an invisible wall. What lies round the land, the river, the
## hills and the thorns behind them, is the country's business (country.gd).

static var WATER: float:
	get: return SliceCountry.WATER
static var BED: float:
	get: return SliceCountry.BED
const PAST := 58 ## metres kept past the land on every side: the hills he can climb
const STEEP := 1.2 ## rise per metre above which ground is climbed, not walked
const LIMB_FLAT := 0.42 ## limbs leaning flatter than this are walked along
const CELL := 4.0
const ROWS := 6
const SIDES := 16


## One straight piece of trunk or branch.
class Limb:
	var a: Vector3
	var b: Vector3
	var ra: float
	var rb: float
	var dir: Vector3
	var length: float
	var prev: Limb
	var nexts: Array[Limb] = []
	var bark := PackedFloat32Array() ## measured off the drawn tree: ROWS x SIDES distances
	var bu: Vector3 ## bark side 0 points this way, side SIDES / 4 along bv
	var bv: Vector3
	var tree: Dictionary = {} ## {mesh: TriangleMesh, inv: Transform3D}
	var perch: Perch ## where he sits when he leaps into this tree
	var squares: Array[Vector2i] = [] ## under which squares of the land it is listed

	func steep() -> bool:
		return dir.y > LIMB_FLAT

	func at(t: float) -> Vector3:
		return a + dir * t

	func r(t: float) -> float:
		return lerpf(ra, rb, clampf(t / length, 0, 1))

	## How far the bark really stands out at t, on the side n points to.
	func skin(t: float, n: Vector3) -> float:
		if bark.is_empty():
			return r(t)
		var row := clampf(t / length, 0, 1) * (ROWS - 1)
		var i := mini(int(row), ROWS - 2)
		var side := fposmod(atan2(n.dot(bv), n.dot(bu)) / TAU * SIDES, SIDES)
		var j := int(side) % SIDES
		var j2 := (j + 1) % SIDES
		var f := side - int(side)
		return lerpf(lerpf(bark[i * SIDES + j], bark[i * SIDES + j2], f), lerpf(bark[(i + 1) * SIDES + j], bark[(i + 1) * SIDES + j2], f), row - i)


## A place he leaps to in one jump and sits on: the top of a tree; anything else high and narrow may be one too.
class Perch:
	var top: Vector3 ## where his soles are
	var foot: Vector3 ## where it stands on the ground
	var wide := 1.0 ## how far its leaves reach
	var kind := ""
	var limb: Limb ## the wood under it, or null
	var limbs: Array[Limb] = []
	var arms: Array = [] ## the ends of the fork he sits on (roost.gd); his feet hold on to it
	var closed := false ## broken, felled or burning: nobody can sit there now

	func gives() -> bool:
		return not closed


class Box:
	var c: Vector2
	var h: Vector2 ## half size
	var yaw: float
	var y0: float
	var y1: float
	var seat: Perch ## the stem of a tree: it is never climbed, one jump brings him up here
	var pushed := false ## a thing he pushes: walking against it he does not climb it, only a jump takes him over
	var clear := false ## only a limit, nothing to be seen (over a rail): the camera looks through

	func local(p: Vector3) -> Vector2:
		return (Vector2(p.x, p.z) - c).rotated(yaw)

	func world_dir(v: Vector2) -> Vector3:
		var w := v.rotated(-yaw)
		return Vector3(w.x, 0, w.y)

	func world(v: Vector2, y: float) -> Vector3:
		var w := c + v.rotated(-yaw)
		return Vector3(w.x, y, w.y)

	## Does the straight line from a to b go through it?
	func crosses(a: Vector3, b: Vector3) -> bool:
		var p := local(a)
		var q := local(b)
		var from := 0.0
		var to := 1.0
		for k in 3: # the part of the line between each pair of its sides, then between foot and top
			var u: float = p[k] if k < 2 else a.y - (y0 + y1) * 0.5
			var w: float = (q[k] if k < 2 else b.y - (y0 + y1) * 0.5) - u
			var side: float = h[k] if k < 2 else (y1 - y0) * 0.5
			if absf(w) < 0.0001:
				if absf(u) > side:
					return false
				continue
			from = maxf(from, minf((-side - u) / w, (side - u) / w))
			to = minf(to, maxf((-side - u) / w, (side - u) / w))
		return from <= to


var plan: SlicePlan
var country: SliceCountry
var land := PackedFloat32Array() ## the bare ground as it is drawn, under the boulders
var before: Array = [] ## heights and stones as they were without the border's own (border.gd): the jungle is scattered by them, so that it grows as ever
var stony := PackedByteArray() ## 1 where a boulder lies: nothing grows there
var stones: Array[Dictionary] = [] ## the boulders: {kind, xf, r}
var sea: SliceSea ## salt water; he can walk where it has opened
var x0 := 0 ## corner of the square metres the land is kept in
var z0 := 0
var wide := 0 ## and how many there are
var deep := 0
var feet: Array = [] ## where buildings stand: SliceBuildings.footings
var heights := PackedFloat32Array()
var limbs := {} ## cell -> Array[Limb]
var boxes: Array[Box] = []
var raised: Array[Box] = [] ## those of them that Vishvakarma's power has raised: nobody sees through them
var perches: Array[Perch] = []
var _perches := {} ## square of PERCH_CELL metres -> its perches
var ring_c := Vector2.ZERO ## Vikata's ring of smoke, only during his fight
var ring_r := 0.0
var ring_half := Vector2.ZERO ## a boss's ground that is not round: half its width along x and z ("yard" in the level's boss)
var ring_lane := {} ## the ground of a fight that is no ring but a stretch of road: {c, t (its way), long, wide}, both from the middle
var _noise := FastNoiseLite.new()
var _roll := FastNoiseLite.new()
var _edge := FastNoiseLite.new()


func _init(of: SlicePlan) -> void:
	plan = of
	country = SliceCountry.new(plan)
	x0 = floori(plan.middle.x - plan.half.x) - PAST
	wide = ceili(plan.middle.x + plan.half.x) + PAST - x0
	z0 = floori(plan.middle.y - plan.half.y) - PAST
	deep = ceili(plan.middle.y + plan.half.y) + PAST - z0
	feet = SliceBuildings.footings(plan.d.buildings)
	_taken = SliceBoulders.taken(plan)
	for i in _taken.size(): # guards need room to run round a camp, not only inside it
		if _taken[i].z > 12.0:
			_taken[i].z += 11.0
	for p in plan.ponds:
		_taken.append(Vector3(p.x, p.y, p.z * 1.4))
	_noise.seed = 11
	_noise.frequency = 0.08
	_roll.seed = 4
	_roll.frequency = 0.025
	_roll.fractal_octaves = 4
	split.seed = 21
	split.noise_type = FastNoiseLite.TYPE_CELLULAR
	split.cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE
	split.cellular_jitter = 0.8
	split.frequency = 0.62
	split.fractal_type = FastNoiseLite.FRACTAL_NONE
	_edge.seed = 9
	_edge.frequency = 0.09
	heights.resize((wide + 1) * (deep + 1))
	for j in deep + 1:
		for i in wide + 1:
			heights[j * (wide + 1) + i] = _shape(x0 + i, z0 + j)
	for c in plan.d.channels:
		_channel(c)
	for t in plan.d.tasks:
		if t is Dictionary and t.get("digs", false): # a step "surge" from the level builder brings its own water
			for a in t.arms:
				var on: Vector2 = Vector2(t.at[0], t.at[1]) + Vector2(sin(deg_to_rad(t.yaw)), cos(deg_to_rad(t.yaw))) * a[0]
				_channel([on.x, on.y, t.yaw, a[1]])
	SliceMountain.lay(self)
	SliceShape.lay(self)
	SliceLines.lay(self)
	SliceShape.soften(self)
	for x in plan.extras:
		x.shape(self)
	for f in feet:
		_level_off(f)
	for p in plan.ponds:
		_dig(p)
	for t in plan.d.traps:
		if t.get("kind", "") == "pit":
			_sink(t.at)
	_blunt()
	land = heights.duplicate()
	SliceBoulders.lay(self)


## A single point that stands far above everything round it is a thorn, not a hill.
func _blunt() -> void:
	var row := wide + 1
	for pass_ in 2:
		for j in range(1, deep):
			for i in range(1, wide):
				var k := j * row + i
				var top := maxf(maxf(heights[k - 1], heights[k + 1]), maxf(heights[k - row], heights[k + row]))
				if heights[k] > top + 0.35:
					heights[k] = top + 0.35


var _steep := PackedByteArray()


## Bare rock: where the land drops more than 85 cm across a square metre. A hole in such a
## face is closed, and a few steep squares by themselves are a bank of earth, no cliff.
func steep_square(i: int, j: int) -> bool:
	if i < 0 or j < 0 or i >= wide or j >= deep:
		return false
	if _steep.is_empty():
		_find_steep()
	return _steep[j * wide + i] > 0


func forget_steep() -> void:
	_steep = PackedByteArray()


func _find_steep() -> void:
	_steep.resize(wide * deep)
	for j in deep:
		for i in wide:
			var k := j * (wide + 1) + i
			var a := land[k]
			var b := land[k + 1]
			var c := land[k + wide + 1]
			var d := land[k + wide + 2]
			if maxf(maxf(a, b), maxf(c, d)) - minf(minf(a, b), minf(c, d)) > 0.85 and not in_pit(x0 + i + 0.5, z0 + j + 0.5):
				_steep[j * wide + i] = 1
	for pass_ in 3: # what is shut in on three sides belongs to the rock
		var was := _steep.duplicate()
		for j in range(1, deep - 1):
			for i in range(1, wide - 1):
				var k := j * wide + i
				if was[k] == 0 and was[k - 1] + was[k + 1] + was[k - wide] + was[k + wide] >= 3 and not in_pit(x0 + i + 0.5, z0 + j + 0.5):
					_steep[k] = 1
	var seen := PackedByteArray()
	seen.resize(wide * deep)
	for start in wide * deep:
		if _steep[start] == 0 or seen[start]:
			continue
		var patch := PackedInt32Array([start])
		seen[start] = 1
		var n := 0
		while n < patch.size():
			var k := patch[n]
			n += 1
			for q: int in [k - 1 if k % wide > 0 else -1, k + 1 if k % wide < wide - 1 else -1, k - wide, k + wide]:
				if q >= 0 and q < _steep.size() and _steep[q] and not seen[q]:
					seen[q] = 1
					patch.append(q)
		if patch.size() < 9:
			for k in patch:
				_steep[k] = 0


func in_pit(x: float, z: float) -> bool:
	for c in dug:
		if absf(c.x - x) < 2.6 and absf(c.y - z) < 2.6:
			return true
	return false


## 1 where all four squares round a corner are steep, else 0: only there may the rock be moved.
func crag_free(i: int, j: int) -> float:
	return 1.0 if steep_square(i, j) and steep_square(i - 1, j) and steep_square(i, j - 1) and steep_square(i - 1, j - 1) else 0.0


## Distance past the edge of the land: negative inside.
func rim(x: float, z: float) -> float:
	return country.rim(x, z)


func _shape(x: float, z: float) -> float:
	var e := country.rim(x, z)
	var s := country.wet(x, z)
	if s > 4.0:
		return BED
	var roll := _roll.get_noise_2d(x, z) * 0.5 + 0.5
	var y := _noise.get_noise_2d(x, z) * 0.12
	if e > 12.0: # no path comes here
		y += roll * 3.0
	else:
		var d: float = plan.path_dist(Vector2(x, z))
		y += roll * 3.0 * smoothstep(1.0, 14.0, d)
		if d > 6.5 and s < -8.0:
			y += _shelf(x, z, d)
		var rough := _edge.get_noise_2d(x, z) * 2.2
		for m in plan.d.hills:
			# a hump of granite: steep sides, worn round at the shoulder
			var q: float = Vector2(x - m[0], z - m[1]).length() - m[2] + rough
			if q < 0.7:
				y += m[3] * (1.0 - smoothstep(-minf(m[2] * 0.4, 2.6), 0.7, q))
	for m in plan.d.rises: # broad and gentle: a path leads over it
		var far := Vector2(x - m[0], z - m[1]).length()
		if far < m[2]:
			y += m[3] * smoothstep(m[2], m[4] if m.size() > 4 else 0.0, far)
	return country.cut(y + country.rise(x, z, e, s), s)


## Ledges of granite across the land away from the paths, one or two steps
## high: he leaps them, rakshasas walk round. None where something stands.
func _shelf(x: float, z: float, d: float) -> float:
	var n := _roll.get_noise_2d(x * 1.5 + 400.0, z * 1.5) + _edge.get_noise_2d(x * 0.8, z * 0.8) * 0.06
	var up := 1.7 * smoothstep(0.10, 0.15, n) + 1.5 * smoothstep(0.27, 0.32, n)
	if up <= 0.0:
		return 0.0
	var room := smoothstep(6.5, 10.0, d)
	for q in _taken:
		if absf(q.x - x) < q.z + 5.0 and absf(q.y - z) < q.z + 5.0:
			room = minf(room, smoothstep(q.z, q.z + 4.0, Vector2(q.x - x, q.y - z).length()))
	return up * room


var split := FastNoiseLite.new() ## how the granite of the cliffs has broken into blocks
var _taken: Array[Vector3] = [] ## places the file has given to something
var pond_level := PackedFloat32Array()


## Metres inside the uneven edge of a pond; negative outside.
func pond_at(x: float, z: float) -> float:
	var best := -INF
	for p in plan.ponds:
		var v := Vector2(x - p.x, z - p.y)
		var a := v.angle()
		best = maxf(best, p.z * (1.0 + 0.13 * sin(a * 2.0 + 0.7) + 0.08 * sin(a * 3.0 + p.x)) - v.length())
	return best


func _dig(p: Vector4) -> void:
	var y := height(p.x, p.y)
	pond_level.append(y - 0.10)
	var reach := ceili(p.z * 1.25) + 4
	for j in range(int(p.y) - reach - z0, int(p.y) + reach - z0 + 1):
		for i in range(int(p.x) - reach - x0, int(p.x) + reach - x0 + 1):
			var d := pond_at(x0 + i, z0 + j)
			if d < -4.0:
				continue
			var k := j * (wide + 1) + i
			heights[k] = lerpf(heights[k], y, smoothstep(-4.0, -0.6, d)) - (0.1 + p.w) * smoothstep(-0.7, 1.7, d)


## An arm of the sea across the land: [x, z, which way he crosses it (degrees), half as wide as its bed],
## and for a bay that ends in the land: from and to, metres to the side.
func _channel(c: Array) -> void:
	var ahead := Vector2(sin(deg_to_rad(c[2])), cos(deg_to_rad(c[2])))
	for j in deep + 1:
		for i in wide + 1:
			var p := Vector2(x0 + i, z0 + j)
			var off := absf((p - Vector2(c[0], c[1])).dot(ahead) + _edge.get_noise_2d(p.x * 0.45, p.y * 0.45) * 5.5 * smoothstep(1.0, 10.0, absf((p - Vector2(c[0], c[1])).dot(ahead.orthogonal()))))
			if c.size() > 4: # its head is round
				var side := (p - Vector2(c[0], c[1])).dot(ahead.orthogonal())
				var past := maxf(c[4] - side, side - c[5])
				if past > 0.0:
					off = Vector2(maxf(off, 0.0), past).length()
			if off < c[3] + SliceSurge.BANK:
				var k := j * (wide + 1) + i
				heights[k] = minf(heights[k], lerpf(WATER - 1.75, heights[k], smoothstep(c[3], c[3] + SliceSurge.BANK, off)))


## Levels the ground where a building stands, easing back over three metres.
func _level_off(f: Array) -> void:
	var c := Vector2(f[0], f[1])
	var y := height(c.x, c.y)
	var reach := ceili(Vector2(f[2], f[3]).length()) + 3
	for j in range(int(c.y) - reach - z0, int(c.y) + reach - z0 + 1):
		for i in range(int(c.x) - reach - x0, int(c.x) + reach - x0 + 1):
			var q := (Vector2(x0 + i, z0 + j) - c).rotated(f[4]).abs() - Vector2(f[2], f[3])
			var d := q.max(Vector2.ZERO).length()
			var k := j * (wide + 1) + i
			heights[k] = lerpf(y, heights[k], smoothstep(0.0, 3.0, d))


# ---- pits (slice/traps/pit.gd): a hole four squares wide, two at the bottom
const HOLE := 2.4
var holes: Array[Vector3] = [] ## x, z and rim height of those that lie open
var dug: Array[Vector2] = [] ## the middle of every pit, covered or open: its walls are earth
var lids: Array[Vector3] = [] ## x, z, radius of covers thrown over a pit
var flung := false ## he who is asked about flies: no slope stops him
var shy := false ## he who is asked about knows where the pits are


## The land is kept in whole metres, so a pit stands between them.
static func hole_at(p: Array) -> Vector2:
	return Vector2(floorf(p[0]) + 0.5, floorf(p[1]) + 0.5)


func _sink(p: Array) -> void:
	var c := hole_at(p)
	var y := height(c.x, c.y)
	dug.append(c)
	for j in range(-1, 3):
		for i in range(-1, 3):
			var k := (int(floorf(c.y)) + j - z0) * (wide + 1) + int(floorf(c.x)) + i - x0
			heights[k] = y - (HOLE if i in [0, 1] and j in [0, 1] else 0.0)


## Open or covered: on their beats rakshasas walk round it. Running, they do
## not see a cover (open_way).
func open_hole(at: Vector3, open: bool) -> void:
	holes = holes.filter(func(q): return Vector2(q.x - at.x, q.y - at.z).length() > 0.1)
	if open:
		holes.append(Vector3(at.x, at.z, at.y))
	if _ways == null:
		return
	for j in range(-2, 3):
		for i in range(-2, 3):
			var q := Vector2i(floori(at.x) + i - x0, floori(at.z) + j - z0)
			_ways.set_point_solid(q)


## Over the edge of an open pit?
func in_hole(x: float, z: float) -> bool:
	for q in holes:
		if absf(q.x - x) < 1.5 and absf(q.y - z) < 1.5 and height(x, z) < q.z - 0.2:
			return true
	return false


func _on_lid(p: Vector3) -> bool:
	return lids.any(func(q): return Vector2(q.x - p.x, q.y - p.z).length() < q.z)


# ------------------------------------------------------------------ ground
func height(x: float, z: float) -> float:
	## Exactly the drawn ground: the same two triangles per square metre.
	var gx := clampf(x - x0, 0.0, wide - 0.001)
	var gz := clampf(z - z0, 0.0, deep - 0.001)
	var i := int(gx)
	var j := int(gz)
	var fx := gx - i
	var fz := gz - j
	var k := j * (wide + 1) + i
	var h0 := heights[k]
	var h2 := heights[k + wide + 2]
	if fx >= fz:
		var h1 := heights[k + 1]
		return h0 + (h1 - h0) * fx + (h2 - h1) * fz
	var h3 := heights[k + wide + 1]
	return h0 + (h3 - h0) * fz + (h2 - h3) * fx


func grad(x: float, z: float) -> Vector2:
	const D := 0.45
	return Vector2(height(x + D, z) - height(x - D, z), height(x, z + D) - height(x, z - D)) / (2.0 * D)


## As grad() and stony_at(), before the border's stones were laid.
func was_steep(x: float, z: float) -> float:
	if before.is_empty():
		return grad(x, z).length()
	var now := heights
	heights = before[0]
	var g := grad(x, z).length()
	heights = now
	return g


func was_stony(x: float, z: float) -> bool:
	if before.is_empty():
		return stony_at(x, z)
	return before[1][clampi(roundi(z) - z0, 0, deep) * (wide + 1) + clampi(roundi(x) - x0, 0, wide)] == 1


## Does a boulder lie here?
func stony_at(x: float, z: float) -> bool:
	var k := clampi(roundi(z) - z0, 0, deep) * (wide + 1) + clampi(roundi(x) - x0, 0, wide)
	return stony[k] == 1


func over_river(x: float, z: float) -> bool:
	return height(x, z) < WATER - 0.9 and not (sea and sea.dry(x, z))


## Is this place too deep under water to stand there?
func sunk(p: Vector3) -> bool:
	return p.y < WATER - 1.0 and not (sea and sea.dry(p.x, p.z))


## How much water stands over this place.
func water_over(p: Vector3) -> float:
	return 0.0 if sea and sea.dry(p.x, p.z) else maxf(0.0, WATER - p.y)


# ------------------------------------------------------------------ building
func add_limb(a: Vector3, b: Vector3, ra: float, rb: float, prev: Limb = null) -> Limb:
	var l := Limb.new()
	l.a = a
	l.b = b
	l.ra = ra
	l.rb = rb
	l.length = maxf(a.distance_to(b), 0.01)
	l.dir = (b - a) / l.length
	l.prev = prev
	if prev:
		prev.nexts.append(l)
	var m := maxf(ra, rb) + 0.9
	for i in range(floori((minf(a.x, b.x) - m) / CELL), floori((maxf(a.x, b.x) + m) / CELL) + 1):
		for j in range(floori((minf(a.z, b.z) - m) / CELL), floori((maxf(a.z, b.z) + m) / CELL) + 1):
			var k := Vector2i(i, j)
			if not limbs.has(k):
				limbs[k] = []
			limbs[k].append(l)
			l.squares.append(k)
	return l


## Wood that is gone: a felled tree, a broken bough. (To look for a crown of 124 limbs in
## every square of the land took up to a quarter of a second.)
func drop_limb(l: Limb) -> void:
	if l == null:
		return
	for k in l.squares:
		(limbs[k] as Array).erase(l)
	l.squares.clear()


static func _fit_wood(pts: Array, tm: TriangleMesh, inv: Transform3D) -> Array:
	var out := pts.duplicate(true)
	var size := inv.basis.get_scale().x
	for i in pts.size():
		var p := Vector3(pts[i][0], pts[i][1], pts[i][2])
		var r: float = pts[i][3]
		var along := Vector3.ZERO
		if pts[i][4] >= 0:
			var q: Array = pts[pts[i][4]]
			along += (p - Vector3(q[0], q[1], q[2])).normalized()
		for j in pts.size():
			if pts[j][4] == i:
				along += (Vector3(pts[j][0], pts[j][1], pts[j][2]) - p).normalized()
				break
		along = along.normalized()
		var u := along.cross(Vector3.BACK if absf(along.z) < 0.8 else Vector3.RIGHT).normalized()
		var v := along.cross(u)
		var c := p + (along * r * 0.3 if pts[i][4] < 0 else Vector3.ZERO)
		for pass_no in 4:
			var spots: Array[Vector3] = []
			for s in SIDES:
				var n := u * cos(TAU * s / SIDES) + v * sin(TAU * s / SIDES)
				var hit := tm.intersect_ray(inv * c, (inv.basis * n).normalized())
				if hit:
					var d: float = (hit.position - inv * c).length() / size
					if d < r * 2.6:
						spots.append(n * d)
			if spots.size() < SIDES * 0.7:
				break
			# middle of the outline: opposite sides weigh the same
			var mid := Vector3.ZERO
			for a in [u, v, (u + v).normalized(), (u - v).normalized()]:
				var hi := -INF
				var lo := INF
				for d in spots:
					hi = maxf(hi, d.dot(a))
					lo = minf(lo, d.dot(a))
				mid += a * (hi + lo) * 0.25
			c += mid
			if (c - p).length() > r * 1.5:
				c = p
				break
			var mean := 0.0
			for d in spots:
				mean += (d - mid).length() / spots.size()
			out[i][3] = clampf(mean, r * 0.5, r * 1.6)
		if pts[i][4] < 0:
			c = Vector3(c.x, p.y, c.z)
		out[i][0] = c.x
		out[i][1] = c.y
		out[i][2] = c.z
	return out


## A whole tree from local points: [x, y, z, radius, index of the piece below].
## bark and mesh: from measure_bark, so that what he touches is what he sees.
## crown: from measure_crown, where he sits in it; without one, on the end of its highest bough.
func add_tree(pts: Array, xf: Transform3D, scale_v: float, wood := {}, crown := {}) -> void:
	if not wood.is_empty():
		pts = wood.pts
	var made: Array[Limb] = []
	made.resize(pts.size())
	for i in pts.size():
		var p: Array = pts[i]
		if p[4] < 0:
			continue
		var from: Array = pts[p[4]]
		made[i] = add_limb(xf * Vector3(from[0], from[1], from[2]), xf * Vector3(p[0], p[1], p[2]), from[3] * scale_v, p[3] * scale_v, made[p[4]])
		if not wood.is_empty():
			var l := made[i]
			var skin: PackedFloat32Array = wood.bark[i].duplicate()
			for k in skin.size():
				skin[k] *= scale_v
			l.bark = skin
			var turn := xf.basis.orthonormalized()
			l.bu = turn * (wood.u[i] as Vector3)
			l.bv = turn * (wood.v[i] as Vector3)
			l.tree = {"mesh": wood.mesh, "source": wood.source, "inv": (xf * (wood.xf as Transform3D)).affine_inverse(), "kind": wood.get("kind", "dead")}
	var p := Perch.new()
	for l in made:
		if l == null:
			continue
		p.limbs.append(l)
		if l.nexts.is_empty() and (p.limb == null or l.b.y > p.limb.b.y):
			p.limb = l
	if p.limb == null:
		return
	for l in p.limbs:
		l.perch = p
	p.kind = wood.get("kind", "dead")
	p.foot = p.limbs[0].a
	p.top = xf * (crown.top as Vector3) if crown else p.limb.b
	p.wide = float(crown.wide) * scale_v if crown else 0.6
	for e in crown.get("arms", []):
		p.arms.append(xf * (e as Vector3))
	add_perch(p)


func add_perch(p: Perch) -> void:
	if country.way and maxf(country.way.past(p.foot.x, p.foot.z), country.way.past(p.top.x, p.top.z)) > 0.5: # trees past the border are closed to him
		p.closed = true
	perches.append(p)
	var k := Vector2i(floori(p.top.x / PERCH_CELL), floori(p.top.z / PERCH_CELL))
	if not _perches.has(k):
		_perches[k] = []
	_perches[k].append(p)


const PERCH_CELL := 8.0


func near_perches(at: Vector3, far: float) -> Array:
	var out := []
	for i in range(floori((at.x - far) / PERCH_CELL), floori((at.x + far) / PERCH_CELL) + 1):
		for j in range(floori((at.z - far) / PERCH_CELL), floori((at.z + far) / PERCH_CELL) + 1):
			out.append_array(_perches.get(Vector2i(i, j), []))
	return out


## Where one can sit on top of the leaves, once per kind of tree: the highest place near its
## trunk that is thick with them. leaves: [mesh, into the space of the wood's points].
static func measure_crown(leaves: Array, pts: Array) -> Dictionary:
	var all := PackedVector3Array()
	for part in leaves:
		var xf: Transform3D = part[1]
		for s in part[0].get_surface_count():
			var vs: PackedVector3Array = part[0].surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			for i in range(0, vs.size(), maxi(1, vs.size() / 9000)):
				all.append(xf * vs[i])
	if all.is_empty():
		return {}
	var tall := 0.01
	for v in all:
		tall = maxf(tall, v.y)
	var heart := Vector3.ZERO # the middle of the wood in its upper half
	var n := 0
	for p in pts:
		if p[1] > tall * 0.5:
			heart += Vector3(p[0], 0, p[2])
			n += 1
	heart = heart / n if n else Vector3(pts[0][0], 0, pts[0][2])
	var cell := tall * 0.055
	var tops := {}
	var wide: Array[float] = []
	for v in all:
		var k := Vector2i(roundi(v.x / cell), roundi(v.z / cell))
		tops[k] = maxf(tops.get(k, 0.0), v.y)
		wide.append(Vector2(v.x - heart.x, v.z - heart.z).length())
	wide.sort()
	var best := -INF
	var out := {}
	for k: Vector2i in tops:
		var sum := 0.0
		for i in [-1, 0, 1]:
			for j in [-1, 0, 1]:
				sum += tops.get(k + Vector2i(i, j), 0.0) / 9.0
		var score := sum - Vector2(k.x * cell - heart.x, k.y * cell - heart.z).length() * 0.35
		if score > best:
			best = score
			out = {"top": Vector3(k.x * cell, minf(sum, tops[k]), k.y * cell), "wide": wide[int(wide.size() * 0.92)]}
	out.tops = tops
	out.cell = cell
	return out


## Measures the drawn wood round every climbable piece, once per kind of tree.
## xf takes the mesh into the space of the points.
## "fit": the points were placed by eye, so first move each one to the heart
## of the wood it sits in.
static func measure_bark(pts: Array, mesh: Mesh, xf: Transform3D, fit := false) -> Dictionary:
	var tm := mesh.generate_triangle_mesh()
	var inv := xf.affine_inverse()
	var size := inv.basis.get_scale().x
	if fit:
		pts = _fit_wood(pts, tm, inv)
	var out := {"mesh": tm, "source": mesh, "pts": pts, "xf": xf, "bark": [], "u": [], "v": []}
	for i in pts.size():
		var p: Array = pts[i]
		var skin := PackedFloat32Array()
		var u := Vector3.RIGHT
		var v := Vector3.BACK
		if p[4] >= 0:
			var q: Array = pts[p[4]]
			var a := Vector3(q[0], q[1], q[2])
			var b := Vector3(p[0], p[1], p[2])
			var d := (b - a).normalized()
			u = d.cross(Vector3.BACK if absf(d.z) < 0.8 else Vector3.RIGHT).normalized()
			v = d.cross(u)
			for row in ROWS:
				var k := row / (ROWS - 1.0)
				var c := a.lerp(b, k)
				var r := lerpf(q[3], p[3], k)
				for s in SIDES:
					var n := u * cos(TAU * s / SIDES) + v * sin(TAU * s / SIDES)
					var best := 0.0
					# from the heart outwards, and from outside inwards
					var hit := tm.intersect_ray(inv * c, (inv.basis * n).normalized())
					if hit and (hit.position - inv * c).length() / size < r * 2.2:
						best = (hit.position - inv * c).length() / size
					hit = tm.intersect_ray(inv * (c + n * r * 1.6), -(inv.basis * n).normalized())
					if hit:
						best = maxf(best, r * 1.6 - (hit.position - inv * (c + n * r * 1.6)).length() / size)
					skin.append(best if best > r * 0.3 else r)
		out.bark.append(skin)
		out.u.append(u)
		out.v.append(v)
	return out


## A rock, stump or root: its own little height map, measured off the model.
class Lump:
	var inv: Transform3D ## world to model
	var up: float ## model metres to world metres
	var y: float
	var shape: Dictionary

	## How high the stone stands at this spot, in the world. -INF beside it.
	func top(x: float, z: float) -> float:
		var q := inv * Vector3(x, y, z)
		var g: Vector2 = (Vector2(q.x, q.z) - shape.from) / shape.step
		var i := roundi(g.x)
		var j := roundi(g.y)
		if i < 0 or j < 0 or i >= LUMP or j >= LUMP:
			return -INF
		var h: float = shape.tops[j * LUMP + i]
		return -INF if h == -INF else y + h * up


const LUMP := 16 ## height samples along each side of a lump
var _lumps := {}


## The height map of a model, once per model. xf stands it on the ground.
static func measure_lump(mesh: Mesh, xf: Transform3D) -> Dictionary:
	var tm := mesh.generate_triangle_mesh()
	var inv := xf.affine_inverse()
	var box := xf * mesh.get_aabb()
	var step := Vector2(box.size.x, box.size.z) / LUMP
	var from := Vector2(box.position.x, box.position.z) + step * 0.5
	var tops := PackedFloat32Array()
	for j in LUMP:
		for i in LUMP:
			var p := Vector3(from.x + step.x * i, box.end.y + 1.0, from.y + step.y * j)
			var hit := tm.intersect_ray(inv * p, (inv.basis * Vector3.DOWN).normalized())
			tops.append((xf * (hit.position as Vector3)).y if hit else -INF)
	return {"from": from, "step": step, "tops": tops, "reach": Vector2(box.size.x, box.size.z).length() * 0.5}


func add_lump(shape: Dictionary, xf: Transform3D) -> void:
	var l := Lump.new()
	l.inv = xf.affine_inverse()
	l.up = xf.basis.get_scale().y
	l.y = xf.origin.y
	l.shape = shape
	var reach: float = shape.reach * l.up + 0.6
	for j in range(floori((xf.origin.z - reach) / CELL), floori((xf.origin.z + reach) / CELL) + 1):
		for i in range(floori((xf.origin.x - reach) / CELL), floori((xf.origin.x + reach) / CELL) + 1):
			var k := Vector2i(i, j)
			if not _lumps.has(k):
				_lumps[k] = []
			_lumps[k].append(l)


func near_lumps(p: Vector3) -> Array:
	return _lumps.get(Vector2i(floori(p.x / CELL), floori(p.z / CELL)), [])


## Pushes feet out of stones too tall to step on: downhill, off the stone.
func _off_lumps(p: Vector3, radius: float) -> Vector3:
	for l: Lump in near_lumps(p):
		for turn in 5:
			var push := Vector3.ZERO
			for s in 8:
				var n := Vector3(cos(TAU * s / 8.0), 0, sin(TAU * s / 8.0))
				if l.top(p.x + n.x * radius, p.z + n.z * radius) > p.y + STEP_UP:
					push -= n
			if push.length() < 0.1:
				if l.top(p.x, p.z) <= p.y + STEP_UP:
					break
				push = p - Vector3(l.inv.affine_inverse().origin.x, p.y, l.inv.affine_inverse().origin.z)
			p += push.normalized() * 0.08 if push.length() > 0.001 else Vector3(-0.08, 0, 0)
	return p


const STEP_UP := 0.45 ## he and the rakshasas step onto anything lower


func add_box(c: Vector2, half: Vector2, yaw: float, y0: float, y1: float) -> Box:
	var b := Box.new()
	b.c = c
	b.h = half
	b.yaw = yaw
	b.y0 = y0
	b.y1 = y1
	boxes.append(b)
	return b


const YARD := 6.0 ## the side of the squares in which walls are looked up
const REACH := 3.0 ## a wall is listed in every square it comes this near to
var _yards := {} ## square -> Array[Box]
var _listed := {} ## Box -> [where it stood when it was listed, how far it reached]
var _counted := -1


## The walls that a body here, no wider than REACH, could touch.
func near_boxes(p: Vector3) -> Array:
	if _counted != boxes.size():
		_counted = boxes.size()
		_yards.clear()
		_listed.clear()
		for b in boxes:
			_list(b)
	return _yards.get(Vector2i(floori(p.x / YARD), floori(p.z / YARD)), [])


func _yards_of(b: Box) -> Array[Vector2i]:
	var c: Vector2 = _listed[b][0]
	var r: float = _listed[b][1] + REACH
	var out: Array[Vector2i] = []
	for i in range(floori((c.x - r) / YARD), floori((c.x + r) / YARD) + 1):
		for j in range(floori((c.y - r) / YARD), floori((c.y + r) / YARD) + 1):
			out.append(Vector2i(i, j))
	return out


func _list(b: Box) -> void:
	_listed[b] = [b.c, b.h.length()]
	for k in _yards_of(b):
		if not _yards.has(k):
			_yards[k] = []
		_yards[k].append(b)


## Something solid walks about (an elephant): it is listed anew where it stands now.
func moved(b: Box) -> void:
	if _listed.has(b) and ((_listed[b][0] as Vector2).distance_squared_to(b.c) > 0.25 or absf(_listed[b][1] - b.h.length()) > 0.1):
		for k in _yards_of(b):
			_yards[k].erase(b)
		_list(b)


func near_limbs(p: Vector3) -> Array:
	return limbs.get(Vector2i(floori(p.x / CELL), floori(p.z / CELL)), [])


# ------------------------------------------------------------------ questions
## Highest surface at p that is no more than `up` above it.
func floor_at(p: Vector3, up: float, trees := true) -> Dictionary:
	var top := p.y + up
	var out := {"y": height(p.x, p.z), "kind": "land", "limb": null}
	for b: Box in near_boxes(p):
		if b.y1 > top or b.y1 <= out.y:
			continue
		var q := b.local(p).abs()
		if q.x <= b.h.x + 0.12 and q.y <= b.h.y + 0.12:
			out = {"y": b.y1, "kind": "box", "limb": null}
	for l: Lump in near_lumps(p):
		var y := l.top(p.x, p.z)
		if y <= top and y > out.y:
			out = {"y": y, "kind": "box", "limb": null}
	if not trees:
		return out
	for l: Limb in near_limbs(p):
		if l.steep():
			# the broken-off top of a branch is a perch
			if l.nexts.is_empty() and l.b.y <= top and l.b.y > out.y and Vector2(p.x - l.b.x, p.z - l.b.z).length() < maxf(l.rb, 0.42):
				out = {"y": l.b.y, "kind": "perch", "limb": l}
			continue
		var ab := Vector2(l.b.x - l.a.x, l.b.z - l.a.z)
		var t := clampf(Vector2(p.x - l.a.x, p.z - l.a.z).dot(ab) / maxf(ab.length_squared(), 0.0001), 0, 1)
		var c := l.a.lerp(l.b, t)
		var r := lerpf(l.ra, l.rb, t)
		if r < 0.09:
			continue
		var y := c.y + r * 0.95
		if y <= top and y > out.y and Vector2(p.x - c.x, p.z - c.z).length() < maxf(r, 0.42):
			out = {"y": y, "kind": "limb", "limb": l}
	for q: Perch in near_perches(p, 1.0):
		if q.top.y <= top and q.top.y > out.y - 0.4 and Vector2(p.x - q.top.x, p.z - q.top.z).length() < 1.0:
			out = {"y": q.top.y, "kind": "perch", "limb": q.limb, "perch": q}
	return out


var touched: Limb ## the wood clear_wood last pushed against


## Moves a ball out of all wood, twigs excepted. Returns where it may be.
func clear_wood(p: Vector3, radius: float) -> Vector3:
	touched = null
	for turn in 3:
		var deepest := 0.0
		var push := Vector3.ZERO
		for l: Limb in near_limbs(p):
			if maxf(l.ra, l.rb) < 0.05:
				continue
			var t := (p - l.a).dot(l.dir)
			if t < -radius or t > l.length + radius:
				continue
			t = clampf(t, 0.0, l.length)
			var off := p - l.at(t)
			var far := off.length()
			if far > maxf(l.ra, l.rb) * 2.5 + radius:
				continue
			var n := off / far if far > 0.001 else Vector3(-0.7071, 0, -0.7071)
			var deep := l.skin(t, n) + radius - far
			if deep > deepest:
				deepest = deep
				push = n * deep
				touched = l
		if deepest < 0.002:
			break
		p += push
	return p


## Pushes a standing body out of trunks and walls.
## Returns {p, n, limb, box}: n is zero when nothing was touched.
## "whole": his shins and head must clear leaning trunks too, not only his chest.
func collide(p: Vector3, radius: float, whole := false) -> Dictionary:
	var out := {"p": p, "n": Vector3.ZERO, "limb": null, "box": null}
	var deepest := 0.0
	for l: Limb in near_limbs(p):
		if not l.steep() or maxf(l.ra, l.rb) < 0.08:
			continue
		for lift in ([0.8, 0.25, 1.4] if whole else [0.8]):
			var y: float = p.y + lift
			if y < l.a.y - (1.2 if l.prev == null else 0.05) or y > l.b.y + 0.05:
				continue
			var t := clampf((y - l.a.y) / maxf(l.b.y - l.a.y, 0.01), 0, 1)
			var c := l.a.lerp(l.b, t)
			var v := Vector3(out.p.x - c.x, 0, out.p.z - c.z)
			var dist := v.length()
			if dist > maxf(l.ra, l.rb) * 2.5 + radius + 0.3:
				continue
			var n := v / dist if dist > 0.001 else Vector3(-0.7071, 0, -0.7071)
			# a leaning trunk is wider when cut level
			var level := sqrt(maxf(1.0 - pow(n.dot(l.dir), 2.0), 0.2))
			# running, he leans and reaches ahead of himself
			var need := l.skin(t * l.length, n) / level + radius + ((0.28 if lift > 1.0 else 0.12) if whole else 0.0)
			if dist < need:
				out.p += n * (need - dist)
				if need - dist > deepest:
					deepest = need - dist
					out.n = n
					out.limb = l
	for b: Box in (near_boxes(p) if radius < REACH - 0.6 else boxes):
		if out.p.y > b.y1 - 0.55 or out.p.y + 1.5 < b.y0:
			continue
		var q := b.local(out.p)
		var over := b.h + Vector2(radius, radius) - q.abs()
		if over.x > 0.0 and over.y > 0.0:
			if b.y0 > out.p.y + 0.55 and minf(over.x, over.y) > radius + 0.25:
				continue # he is under it, not before it
			var push := Vector2(signf(q.x) if q.x != 0.0 else 1.0, 0) if over.x < over.y else Vector2(0, signf(q.y) if q.y != 0.0 else 1.0)
			var n := b.world_dir(push)
			out.p += n * minf(over.x, over.y)
			out.n = n
			out.box = b
			out.limb = null
	var clear := _off_lumps(out.p, radius * 0.7)
	if clear != out.p:
		if deepest < 0.001:
			out.n = Vector3(clear.x - out.p.x, 0, clear.z - out.p.z).normalized()
		out.p = clear
	return out


func in_ring(p: Vector3, r: float) -> Vector3:
	if ring_r <= 0.0:
		return p
	if not ring_lane.is_empty():
		var t: Vector2 = ring_lane.t
		var n := Vector2(t.y, -t.x)
		var q: Vector2 = Vector2(p.x, p.z) - ring_lane.c
		var to: Vector2 = ring_lane.c + t * clampf(q.dot(t), r - ring_lane.long, ring_lane.long - r) + n * clampf(q.dot(n), r - ring_lane.wide, ring_lane.wide - r)
		return Vector3(to.x, p.y, to.y)
	var v := Vector2(p.x, p.z) - ring_c
	if ring_half != Vector2.ZERO:
		v = v.clamp(Vector2(r, r) - ring_half, ring_half - Vector2(r, r))
	elif v.length() > ring_r - r:
		v = v.normalized() * (ring_r - r)
	return Vector3(ring_c.x + v.x, p.y, ring_c.y + v.y)


## Moves a walking rakshasa: round trunks and walls, along the foot of cliffs.
## "inside": he belongs to the smoke ring's fight. Returns {p, blocked}.
func walk(from: Vector3, to: Vector3, radius: float, inside := false) -> Dictionary:
	var step := Vector3(to.x - from.x, 0, to.z - from.z)
	var blocked := false
	if step.length_squared() > 0.0000001:
		# look far enough ahead that nobody stops with a foot in the cliff
		var ahead := from + step.normalized() * maxf(step.length(), radius)
		var g := grad(ahead.x, ahead.z)
		if flung or not shy and not lids.is_empty() and _on_lid(ahead):
			g = Vector2.ZERO
		if g.length() > STEEP and g.dot(Vector2(step.x, step.z)) < 0.0 and grad(from.x, from.z).length() > STEEP * 0.75:
			pass # he already stands on the steep bank: down is always open, or he would be held there
		elif g.length() > STEEP and absf(g.dot(Vector2(step.x, step.z).normalized())) > 0.3:
			var side := Vector2(-g.y, g.x).normalized()
			var along := side * side.dot(Vector2(step.x, step.z))
			to = from + Vector3(along.x, 0, along.y)
			blocked = true
			var g2 := grad(to.x, to.z)
			if g2.length() > STEEP and height(to.x, to.z) - from.y > 0.5:
				to = from
	var c := collide(Vector3(to.x, from.y, to.z), radius)
	if c.n != Vector3.ZERO and step.dot(c.n) < 0.0:
		blocked = blocked or step.normalized().dot(c.n) < -0.8
	var p: Vector3 = in_ring(c.p, radius) if inside else out_of_ring(from, c.p, radius)
	return {"p": p, "blocked": blocked}


## Whoever stands outside the smoke cannot come in; whoever is caught inside
## without being part of the fight may still walk out.
func out_of_ring(from: Vector3, to: Vector3, r: float) -> Vector3:
	if ring_r <= 0.0 or not ring_lane.is_empty() or Vector2(from.x, from.z).distance_to(ring_c) < ring_r:
		return to
	var v := Vector2(to.x, to.z) - ring_c
	if ring_half != Vector2.ZERO:
		var was := Vector2(from.x, from.z) - ring_c
		var out := ring_half + Vector2(r, r)
		if absf(was.x) < ring_half.x and absf(was.y) < ring_half.y or absf(v.x) >= out.x or absf(v.y) >= out.y:
			return to
		if absf(was.x) >= ring_half.x:
			v.x = signf(was.x) * out.x
		else:
			v.y = signf(was.y) * out.y
		return Vector3(ring_c.x + v.x, to.y, ring_c.y + v.y)
	if v.length() < ring_r + r:
		v = v.normalized() * (ring_r + r)
	return Vector3(ring_c.x + v.x, to.y, ring_c.y + v.y)


## The slab or wall a body standing here would have its chest or head in, or null.
func over_head(p: Vector3, tall := 1.7, but: Box = null) -> Box:
	for b: Box in near_boxes(p):
		if b == but or p.y + tall < b.y0 or p.y + 0.6 > b.y1:
			continue
		var q := b.local(p).abs()
		if q.x < b.h.x and q.y < b.h.y:
			return b
	return null


func in_stone(p: Vector3) -> bool:
	for b: Box in near_boxes(p):
		if p.y < b.y1 and p.y > b.y0 and not b.clear:
			var q := b.local(p).abs()
			if q.x < b.h.x and q.y < b.h.y:
				return true
	return false


## Does anything solid stand at this point? Used by thrown and cast things.
func solid(p: Vector3) -> bool:
	if p.y < height(p.x, p.z):
		return true
	for b: Box in near_boxes(p):
		if p.y < b.y1 and p.y > b.y0:
			var q := b.local(p).abs()
			if q.x < b.h.x and q.y < b.h.y:
				return true
	for l: Limb in near_limbs(p):
		if l.ra < 0.2:
			continue
		var t := clampf((p - l.a).dot(l.dir), 0, l.length)
		if p.distance_to(l.at(t)) < l.r(t):
			return true
	return false


# ------------------------------------------------------------------ sight and hiding
## Half-metre squares: how high something stands there that nobody sees through
## (land, walls, thick trunks, rocks), and whether leaves there hide a crouching man.
const SQ := 2 ## squares along one metre
var _tops := PackedFloat32Array()
var _leaves := PackedByteArray()
var covers: Array[Vector3] = [] ## x, z, radius of every hiding place


func _sq(x: float, z: float) -> int:
	var i := int((x - x0) * SQ)
	var j := int((z - z0) * SQ)
	if i < 0 or j < 0 or i >= wide * SQ or j >= deep * SQ:
		return -1
	return j * wide * SQ + i


## Leaves thick and tall enough to crouch in.
func add_cover(x: float, z: float, r: float) -> void:
	if _leaves.is_empty():
		_leaves.resize(wide * SQ * deep * SQ)
	covers.append(Vector3(x, z, r))
	_squares(x, z, r, func(k): _leaves[k] = 1)


func cover_at(x: float, z: float) -> bool:
	var k := _sq(x, z)
	return k >= 0 and not _leaves.is_empty() and _leaves[k] > 0


func _squares(x: float, z: float, r: float, what: Callable) -> void:
	var n := ceili(r * SQ)
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			var q := Vector2(floorf(x * SQ + i) + 0.5, floorf(z * SQ + j) + 0.5) / SQ
			if q.distance_to(Vector2(x, z)) <= maxf(r, 0.36):
				var k := _sq(q.x, q.y)
				if k >= 0:
					what.call(k)


## Once everything stands. Roofs and arches people walk under do not count.
func measure_sight() -> void:
	_tops.resize(wide * SQ * deep * SQ)
	for j in deep * SQ:
		for i in wide * SQ:
			_tops[j * wide * SQ + i] = height(x0 + (i + 0.5) / SQ, z0 + (j + 0.5) / SQ)
	for b in boxes:
		var ground := height(b.c.x, b.c.y)
		if b.y0 > ground + 1.0:
			continue
		var reach := b.h.length()
		var n := ceili(reach * SQ)
		for j in range(-n, n + 1):
			for i in range(-n, n + 1):
				var q := Vector2(floorf(b.c.x * SQ + i) + 0.5, floorf(b.c.y * SQ + j) + 0.5) / SQ
				var l := b.local(Vector3(q.x, 0, q.y)).abs()
				if l.x <= b.h.x + 0.15 and l.y <= b.h.y + 0.15:
					var k := _sq(q.x, q.y)
					if k >= 0:
						_tops[k] = maxf(_tops[k], b.y1)
	var seen := {}
	for key in limbs:
		for l: Limb in limbs[key]:
			if seen.has(l) or maxf(l.ra, l.rb) < 0.16 or l.dir.y < 0.5:
				continue
			seen[l] = true
			if l.a.y > height(l.a.x, l.a.z) + 1.6:
				continue
			var c := l.at(minf(l.length, 0.6))
			_squares(c.x, c.z, l.ra, func(k): _tops[k] = maxf(_tops[k], maxf(l.b.y, l.a.y + 2.0)))
	for key in _lumps:
		for j in int(CELL) * SQ:
			for i in int(CELL) * SQ:
				var x: float = key.x * CELL + (i + 0.5) / SQ
				var z: float = key.y * CELL + (j + 0.5) / SQ
				var k := _sq(x, z)
				if k >= 0:
					for l: Lump in _lumps[key]:
						_tops[k] = maxf(_tops[k], l.top(x, z))


# ------------------------------------------------------------------ ways round things
var _ways: AStarGrid2D ## one-metre squares a rakshasa can walk on


## After measure_sight: where one can walk, for whoever must find a way there.
func measure_ways() -> void:
	_ways = AStarGrid2D.new()
	_ways.region = Rect2i(0, 0, wide, deep)
	_ways.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_ways.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_ways.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_ways.update()
	var shut := PackedByteArray()
	shut.resize(wide * deep)
	for j in deep:
		for i in wide:
			var y := height(x0 + i + 0.5, z0 + j + 0.5)
			var bad := y < WATER + 0.3
			for q in SQ * SQ:
				var k := (j * SQ + q / SQ) * wide * SQ + i * SQ + q % SQ
				bad = bad or absf(_tops[k] - y) > STEP_UP + 0.25 * STEEP
			if bad:
				shut[j * wide + i] = 1
				_ways.set_point_solid(Vector2i(i, j))
	for j in range(1, deep - 1): # keep a little off walls where there is room
		for i in range(1, wide - 1):
			var k := j * wide + i
			if shut[k] == 0 and shut[k - 1] + shut[k + 1] + shut[k - wide] + shut[k + wide] > 0:
				_ways.set_point_weight_scale(Vector2i(i, j), 2.0)


func _way_sq(p: Vector3) -> Vector2i:
	var c := Vector2i(floori(p.x) - x0, floori(p.z) - z0).clamp(Vector2i.ZERO, Vector2i(wide - 1, deep - 1))
	if not _ways.is_point_solid(c):
		return c
	var best := Vector2i(-1, -1)
	var least := INF
	for j in range(-3, 4):
		for i in range(-3, 4):
			var q := c + Vector2i(i, j)
			if _ways.is_in_boundsv(q) and not _ways.is_point_solid(q):
				var far := Vector2(x0 + q.x + 0.5 - p.x, z0 + q.y + 0.5 - p.z).length()
				if far < least:
					least = far
					best = q
	return best


## Nothing in the way of walking straight from a to b?
func open_way(a: Vector3, b: Vector3) -> bool:
	var n := ceili(Vector2(b.x - a.x, b.z - a.z).length() * 2.0)
	for i in range(1, n):
		var p := a.lerp(b, float(i) / n)
		var c := Vector2i(floori(p.x) - x0, floori(p.z) - z0)
		if not _ways.is_in_boundsv(c) or _ways.is_point_solid(c) and (shy or lids.is_empty() or not _on_lid(p)):
			return false
	return true


## The corners to walk by from a to b. Empty when there is no way on foot.
func way(a: Vector3, b: Vector3) -> PackedVector3Array:
	var out := PackedVector3Array()
	var from := _way_sq(a)
	var to := _way_sq(b)
	if from.x < 0 or to.x < 0:
		return out
	# looked for from the far end: atop a cliff that is a small place, soon searched
	var ids := _ways.get_id_path(to, from)
	ids.reverse()
	var at := a
	for i in range(1, ids.size()): # only the squares where he must turn
		var here := Vector3(x0 + ids[i].x + 0.5, a.y, z0 + ids[i].y + 0.5)
		if i == ids.size() - 1 or not open_way(at, Vector3(x0 + ids[i + 1].x + 0.5, a.y, z0 + ids[i + 1].y + 0.5)):
			out.append(here)
			at = here
	return out


## The way on foot from a to b as points two metres apart, or as near to b as one comes on foot (then one climbs).
func trail(a: Vector3, b: Vector3) -> Array[Vector3]:
	var out: Array[Vector3] = []
	if _ways == null:
		return out
	var from := _way_sq(a)
	var to := Vector2i(floori(b.x) - x0, floori(b.z) - z0).clamp(Vector2i.ZERO, Vector2i(wide - 1, deep - 1))
	if from.x < 0:
		return out
	var ids := _ways.get_id_path(from, to, true)
	for i in range(0, ids.size(), 2):
		out.append(Vector3(x0 + ids[i].x + 0.5, height(x0 + ids[i].x + 0.5, z0 + ids[i].y + 0.5), z0 + ids[i].y + 0.5))
	return out


## Can an eye at a see the point b?
func sees(a: Vector3, b: Vector3) -> bool:
	var v := b - a
	for r in raised:
		if r.crosses(a, b):
			return false
	var far := Vector2(v.x, v.z).length()
	var n := int(far * SQ)
	for i in range(1, n):
		var p := a + v * (float(i) / n)
		var k := _sq(p.x, p.z)
		if k >= 0 and _tops[k] > p.y:
			return false
	return true


## How far someone at a can see a thing of this height above the ground, along dir.
func sight_along(a: Vector3, dir: Vector3, far: float, rise: float) -> float:
	var d := 0.75
	var steepest := -INF
	while d < far:
		var x := a.x + dir.x * d
		var z := a.z + dir.z * d
		var k := _sq(x, z)
		if k < 0:
			return d
		var top := _tops[k]
		if top > a.y - 0.25 or (height(x, z) + rise - a.y) / d < steepest:
			return d
		steepest = maxf(steepest, (top - a.y) / d)
		d += 0.5
	return far
