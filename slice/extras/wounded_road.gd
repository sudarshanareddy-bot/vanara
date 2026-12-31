extends SliceExtra
## The Road of the Wounded: a broken paved road along a hillside, and what moves on it: stones that click into its gaps,
## a loose bridge block on a pivot, boulders that roll across it, a stretch under arrows. The people: wounded_row.gd.
## Places on it are counted in metres along it (s). "way": [[x, z], ...]. "parts": [[from s, to s, metres up], ...]: what
## lies between two parts is a gap; two that touch at different heights are a ledge. Gaps are n x 1.9 m long.
## "slabs": [{"s", "long", "turn": metres from its near end}], "chutes": [{"s", "wall": s of the wall it must break}],
## "fire": [{"from", "to", "at": [[x, y, z], ...] where the archers stand}], "roofs": [[from, to], ...] always safe,
## "grows": [[s, step], ...] the stone power grows when the first has come so far; "rest": [[s, who, words], ...] thanks,
## "yards": [[from s, to s, metres of level ground to the valley, to the hill], ...] room to fight beside the road,
## "raids": {step id: how many of its rakshasas go for the wounded}, "parapets": [[from, to, l], ...] a low broken wall,
## "ramparts": [from, to, l] the city wall above the road, "barricade": s where the horseman's road is shut behind him,
## "gift_when": facts, from then on he has the stone power; "grows" may name a fact instead of a place: ["done:five", 2],
## "halts": [{"s", "until": [facts], "say"}], "torrents": [[from, to], ...] where no stone can stand.

const SIDE := 1.9
const STEP := 0.55 ## the highest step of a wounded man
const THICK := 0.5 ## of the loose bridge block
const TILT := 1.0 ## how deep its near end hangs

var row: Node3D ## the people
var legs: Array = [] ## {a, t, n, s, long}: the straight pieces of the way
var slabs: Array = []
var chutes: Array = []
var held: Array = [] ## the solid pieces of the loose blocks: they lie on their piers
var base := 0.0
var _arrow := 1.0


func first() -> Dictionary:
	return {"way": [[0, 0], [0, 60]], "parts": [[0, 60, 0]], "wide": 2.7, "base": 8.0, "hill": 1, "deep": 9.0, "slabs": [], "chutes": [], "fire": [], "roofs": [],
		"halts": [], "torrents": [], "start": 8.0, "goal": 50.0, "people": [], "yards": [], "raids": {}, "parapets": [], "ramparts": [], "stone": "sandstone", "rest": [], "grows": [], "gift_when": []}


func _lay() -> void:
	base = d.base
	var s := 0.0
	for i in d.way.size() - 1:
		var a := Vector2(d.way[i][0], d.way[i][1])
		var b := Vector2(d.way[i + 1][0], d.way[i + 1][1])
		var t := (b - a).normalized()
		legs.append({"a": a, "t": t, "n": Vector2(t.y, -t.x) * float(d.hill), "s": s, "long": a.distance_to(b)}) # n points to the hill
		s += a.distance_to(b)


# ------------------------------------------------------------------ measures
func leg(s: float) -> Dictionary:
	for i in range(legs.size() - 1, 0, -1):
		if s >= legs[i].s:
			return legs[i]
	return legs[0]


## A place s metres along the road, l metres towards the hill.
func at(s: float, l := 0.0, y := 0.0) -> Vector3:
	var g := leg(s)
	var p: Vector2 = g.a + g.t * (s - g.s) + g.n * l
	return Vector3(p.x, y, p.y)


func along(s: float) -> Vector3:
	var g := leg(s)
	return Vector3(g.t.x, 0, g.t.y)


func yaw(s: float) -> float:
	var t := along(s)
	return atan2(t.x, t.z)


## Where somebody is on the road: x = s, y = l.
func where(p: Vector3) -> Vector2:
	var best := INF
	var out := Vector2.ZERO
	for i in legs.size():
		var g: Dictionary = legs[i]
		var v: Vector2 = Vector2(p.x, p.z) - g.a
		var k: float = v.dot(g.t)
		var c := clampf(k, 0.0 if i > 0 else -INF, g.long if i < legs.size() - 1 else INF)
		var off: float = (v - g.t * c).length()
		if off < best:
			best = off
			out = Vector2(g.s + c, v.dot(g.n) if is_equal_approx(c, k) else off * signf(v.dot(g.n)))
	return out


## The masonry there, or -INF over a gap.
func paved(s: float) -> float:
	var y := -INF
	for q in d.parts:
		if s >= q[0] and s < q[1]:
			y = base + q[2]
	return y


func gap_at(s: float) -> Array:
	for i in d.parts.size() - 1:
		var a: Array = d.parts[i]
		var b: Array = d.parts[i + 1]
		if s >= a[1] and s < b[0]:
			return [a[1], b[0], base + a[2], base + b[2]]
	return []


func _slab_at(s: float) -> Dictionary:
	for q in slabs:
		if s >= q.s and s < q.s + q.long:
			return q
	return {}


## What a wounded one can stand on at s, or -INF.
func floor_of(s: float) -> float:
	var y := paved(s)
	if y > -INF:
		var p := at(s)
		for m in lv.gifts.stones():
			if _bears(m, p):
				y = maxf(y, m.box.y1)
		return y
	var q := _slab_at(s)
	if not q.is_empty():
		return q.y if absf(q.tilt) < 0.02 else -INF
	var here := at(s)
	for m in lv.gifts.stones():
		if _bears(m, here):
			y = maxf(y, m.box.y1)
	return y


func _bears(m: Dictionary, p: Vector3) -> bool:
	if m.wall or m.has("doom") or m.age < 0.45 or not m.has("box"):
		return false
	var q: Vector2 = m.box.local(p).abs()
	return q.x <= m.box.h.x + 0.03 and q.y <= m.box.h.y + 0.03


func roofed(s: float) -> bool:
	return d.roofs.any(func(r): return s >= r[0] and s <= r[1])


## What would hurt somebody who stands at s: "" nothing, "arrows", "boulder".
func danger(s: float) -> String:
	if roofed(s):
		return ""
	for f in d.fire:
		if s > f.from + 0.3 and s < f.to - 0.3:
			var p := at(s)
			p.y = maxf(floor_of(s), base - 20.0) + 1.0
			for a in f.at:
				if lv.gifts.stone_between(Vector3(a[0], a[1], a[2]), p).is_empty():
					return "arrows"
	for c in chutes:
		if absf(s - c.s) < 1.7 and shield(c).is_empty():
			return "boulder"
	return ""


## The stone or wall that keeps the boulders of this chute off the road.
func shield(c: Dictionary) -> Dictionary:
	var y := paved(c.s) + 0.9
	for l in [-0.7, 0.7]:
		var m: Dictionary = lv.gifts.stone_between(at(c.s + l, 9.0, y), at(c.s + l, 0.6, y))
		if m.is_empty():
			return {}
		if l > 0.0:
			return m
	return {}


# ------------------------------------------------------------------ the land
func shape(w: SliceWorld) -> void:
	_lay()
	var far := 26.0
	var end: float = legs[-1].s + legs[-1].long
	for i in w.heights.size():
		var x := float(i % (w.wide + 1) + w.x0)
		var z := float(i / (w.wide + 1) + w.z0)
		var q := where(Vector3(x, 0, z))
		if absf(q.y) > far + 14.0 or q.x < -14.0 or q.x > end + 14.0:
			continue
		w.heights[i] = lerpf(_land(q.x, q.y, x, z), w.heights[i], smoothstep(far, far + 14.0, maxf(absf(q.y), maxf(-q.x, q.x - end) + far)))


func _land(s: float, l: float, x: float, z: float) -> float:
	var y := paved(s)
	var g := gap_at(s)
	var out := absf(l) - float(d.wide)
	var rough := sin(x * 0.7) * cos(z * 0.6) * 0.5 + sin(x * 0.23 + z * 0.31) * 0.9
	if y == -INF and g.is_empty():
		y = base + (d.parts[0][2] if s < d.parts[0][0] else d.parts[-1][2])
	if not g.is_empty(): # a ravine, deepest in its middle, open to the valley
		var k := minf(s - g[0], g[1] - s)
		y = lerpf(g[2], g[3], (s - g[0]) / (g[1] - g[0]))
		var bed: float = y - float(d.deep) + rough * 0.6
		return bed + maxf(l - 7.0, 0.0) * 1.7 * smoothstep(0.0, 5.0, l - 7.0) - (0.6 if k > 2.5 else 0.0) if l > -7.0 else bed - minf(-l - 7.0, 12.0) * 0.4
	var soft := 0.0
	for q in d.yards: # level ground beside the road, its edges never quite straight
		var room := minf(s - q[0], q[1] - s) + 3.0
		if room > 0.0:
			var wide: float = (float(q[3]) if l > 0.0 else float(q[2])) * smoothstep(0.0, 5.0, room) + rough * 0.7
			if out <= wide:
				return y - 0.06
			out = out - maxf(wide, 0.0)
			soft = maxf(soft, smoothstep(0.0, 3.0, room))
	if out <= 0.6:
		return y - 0.4
	if l > 0.0: # the hill climbs beside it; a chute is a trough in it
		var up := 0.25 + pow(out, 1.25) * 0.42 + rough * smoothstep(1.0, 5.0, out)
		for c in d.chutes:
			var k := absf(s - c.s)
			if k < 4.0:
				up = lerpf(out * 0.55, up, smoothstep(1.6, 4.0, k))
		return y - 0.4 + up
	var ease := minf(out, 6.0) * soft # below a yard the slope begins gently: whoever is driven over its edge in a fight walks up again
	return y - 0.4 - minf((out - ease) * 1.5, float(d.deep)) - ease * 0.2 - minf(out, 22.0) * 0.25 + rough * smoothstep(1.0, 5.0, out)


func keeps_clear(x: float, z: float) -> bool:
	var q := where(Vector3(x, 0, z))
	return absf(q.y) < float(d.wide) + 2.2 or d.yards.any(func(k): return q.x > k[0] - 2.0 and q.x < k[1] + 2.0 and q.y < float(d.wide) + float(k[3]) and q.y > -float(d.wide) - float(k[2])) or not gap_at(q.x).is_empty() and absf(q.y) < 9.0


# ------------------------------------------------------------------ the masonry
func begin() -> void:
	for q in d.parts:
		_course(q[0], q[1], base + q[2])
	for q in d.slabs:
		var n := Node3D.new()
		add_child(n)
		var one := {"s": float(q.s), "long": float(q.long), "turn": float(q.turn), "y": paved(q.s - 0.1), "tilt": TILT, "node": n, "boxes": [], "on": false}
		n.position = at(one.s + one.turn, 0.0, one.y)
		n.rotation.y = yaw(one.s)
		var c := SliceCarver.new()
		c.ring([[-0.12, -THICK], [0.0, -THICK + 0.1], [0.0, -0.12, "vine"], [-0.05, 0.0]], 1.7, one.long * 0.5 - 0.04, Vector3(0, 0, one.long * 0.5 - one.turn))
		c.slab(Vector3(0, 0, one.long * 0.5 - one.turn), 1.65, one.long * 0.5 - 0.09, true)
		c.slab(Vector3(0, -THICK, one.long * 0.5 - one.turn), 1.58, one.long * 0.5 - 0.16, true, true)
		_put(c, n)
		# what it turns on: a pier with a rounded head
		var foot: float = lv.height_at(n.position.x, n.position.z) - 1.0
		var p := SliceCarver.new()
		p.ring([[0.35, 0.0], [0.3, 0.8], [0.0, 1.0], [0.0, one.y - THICK - foot - 0.75, ""], [0.12, one.y - THICK - foot - 0.6, "petals"], [0.12, one.y - THICK - foot - 0.4], [-0.35, one.y - THICK - foot - 0.02]], 1.5, 0.7)
		p.slab(Vector3(0, one.y - THICK - foot - 0.02, 0), 1.15, 0.35)
		var pier := Node3D.new()
		add_child(pier)
		pier.position = Vector3(n.position.x, foot, n.position.z)
		pier.rotation.y = n.rotation.y
		_put(p, pier)
		lv.world.add_box(Vector2(n.position.x, n.position.z), Vector2(1.5, 0.7), n.rotation.y, foot, one.y - THICK - 0.4)
		for k in 8:
			var m: float = one.s + one.long * (k + 0.5) / 8.0
			var b := at(m)
			one.boxes.append(lv.world.add_box(Vector2(b.x, b.z), Vector2(1.7, one.long / 16.0), n.rotation.y, 0, 1))
		held.append_array(one.boxes)
		slabs.append(one)
		_tip(one)
	for q in d.chutes:
		chutes.append({"s": float(q.s), "wall": float(q.get("wall", -1)), "every": float(q.get("every", 6.0)), "t": 2.0, "balls": [], "until": q.get("until", []), "broken": false, "node": null, "box": null})
		if chutes[-1].wall > 0:
			_barrier(chutes[-1])
	for q in d.parapets:
		_parapet(q[0], q[1], q[2])
	if not d.ramparts.is_empty():
		_ramparts(d.ramparts[0], d.ramparts[1], d.ramparts[2])
	_man_the_wall()
	row = load("res://slice/extras/wounded_row.gd").new()
	row.road = self
	row.lv = lv
	add_child(row)
	row.gather()


func _put(c: SliceCarver, on_: Node3D, stone := "") -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = c.mesh()
	n.material_override = SliceOrnate.stone(d.stone if stone == "" else stone, lv)
	n.set_meta("dressed", true)
	on_.add_child(n)
	return n


## One part of the road: walls down into the ground, a carved band under the paving, a low kerb where nobody has to pass.
func _course(s0: float, s1: float, y: float) -> void:
	var down := float(d.deep) + 3.0
	for i in legs.size():
		var g: Dictionary = legs[i]
		var a := maxf(s0, g.s if i > 0 else -INF)
		var b := minf(s1, g.s + g.long if i < legs.size() - 1 else INF)
		if b - a < 0.05:
			continue
		var n := Node3D.new()
		add_child(n)
		var mid := at((a + b) * 0.5, 0.0, y)
		if i < legs.size() - 1 and (a + b) * 0.5 > g.s + g.long: # never: the leg of the middle is this one
			continue
		var p: Vector2 = g.a + g.t * ((a + b) * 0.5 - g.s)
		mid = Vector3(p.x, y, p.y)
		n.position = mid
		n.rotation.y = atan2(g.t.x, g.t.y)
		var half := (b - a) * 0.5
		var c := SliceCarver.new()
		c.ring([[0.0, -down], [0.0, -1.1], [0.1, -1.0], [0.1, -0.88], [0.0, -0.8], [0.0, -0.32, "elephants"], [0.1, -0.24], [0.1, -0.04], [0.06, 0.0]], float(d.wide) - 0.1, half - 0.1, Vector3.ZERO, true)
		_pave(c, half, s0 + s1, [a if i > 0 and is_equal_approx(a, g.s) else -INF, b if i < legs.size() - 1 and is_equal_approx(b, g.s + g.long) else INF], (a + b) * 0.5)
		_put(c, n)
		lv.world.add_box(p, Vector2(float(d.wide), half), n.rotation.y, y - down, y)
	for i in range(1, legs.size()): # a round bastion where the road turns
		var s: float = legs[i].s
		if s > s0 and s < s1:
			var n := Node3D.new()
			add_child(n)
			n.position = at(s, 0.0, y)
			var r := float(d.wide) + 0.35
			var c := SliceCarver.new()
			c.turned([[r, -down], [r, -1.1], [r + 0.1, -1.0], [r + 0.1, -0.88], [r, -0.8], [r, -0.32, "elephants"], [r + 0.1, -0.24], [r + 0.1, 0.0]], 24)
			for ring in [[0.0, 0.95], [1.0, 1.95], [2.0, r + 0.1]]: # a wheel of flagstones
				var many := 1 if ring[0] == 0.0 else 8 if ring[0] < 1.5 else 14
				for k in many if ring[0] > 0.0 else 6:
					var n_ := many if ring[0] > 0.0 else 6
					var a0 := TAU * k / n_ + 0.03 / maxf(ring[0], 0.4)
					var a1 := TAU * (k + 1) / n_ - 0.03 / maxf(ring[0], 0.4)
					var q := [Vector3(sin(a0) * ring[0], 0.02, cos(a0) * ring[0]), Vector3(sin(a0) * ring[1], 0.02, cos(a0) * ring[1]), Vector3(sin(a1) * ring[1], 0.02, cos(a1) * ring[1]), Vector3(sin(a1) * ring[0], 0.02, cos(a1) * ring[0])]
					c.face(q[0], q[1], q[2], q[3], "", true, 0.86 + 0.14 * fposmod(k * 0.37, 1.0), 1.0)
			c.turned([[r + 0.1, -0.03], [0.02, -0.028]], 24)
			_put(c, n)
			for k in 3:
				lv.world.add_box(Vector2(n.position.x, n.position.z), Vector2(r * 0.95, r * 0.42), PI * k / 3.0, y - down, y + 0.01)


## Flagstones in courses with worn joints, and a kerb of longer stones; here and there one is missing or has sunk.
func _pave(c: SliceCarver, half: float, seed_: float, turns: Array, mid: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(seed_ * 10.0) + 3
	var w := float(d.wide)
	c.slab(Vector3(0, -0.07, 0), w - 0.04, half - 0.04, true)
	var rows := maxi(1, roundi(half * 2.0 / 1.05))
	var long := half * 2.0 / rows
	for r in rows:
		var z := -half + long * r
		var x := -w + 0.52
		while x < w - 0.53:
			var wide := minf(rng.randf_range(0.7, 1.3), w - 0.52 - x)
			if w - 0.52 - x - wide < 0.35:
				wide = w - 0.52 - x
			var y := rng.randf_range(-0.022, 0.0)
			var tone := rng.randf_range(0.78, 1.0)
			c.face(Vector3(x + 0.02, y, z + long - 0.02), Vector3(x + wide - 0.02, y, z + long - 0.02), Vector3(x + wide - 0.02, y, z + 0.02), Vector3(x + 0.02, y, z + 0.02), "", true, tone, tone)
			x += wide
		for s in [-1.0, 1.0]: # the kerb, a hand higher
			var here := mid + z + long * 0.5
			if here - turns[0] > w and turns[1] - here > w and rng.randf() < 0.9: # none across the wheel of a bastion
				c.box(Vector3(s * (w - 0.27), -0.06, z + long * 0.5), Vector3(0.44, 0.06 + rng.randf_range(0.10, 0.15), long - 0.05), "")


## What the rakshasas have built across the road.
func _barrier(c: Dictionary) -> void:
	var y := paved(c.wall)
	var n := Node3D.new()
	add_child(n)
	n.position = at(c.wall, 0.0, y)
	n.rotation.y = yaw(c.wall)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var m := SliceCarver.new()
	for r in 5: # courses of stolen blocks, each a little askew
		var x := -float(d.wide) - 0.1 + (0.0 if r % 2 == 0 else -0.35)
		while x < float(d.wide) + 0.1:
			var w := rng.randf_range(0.8, 1.35)
			m.at = Transform3D(Basis(Vector3.UP, rng.randf_range(-0.07, 0.07)), Vector3(x + w * 0.5, r * 0.68, rng.randf_range(-0.07, 0.07)))
			m.box(Vector3.ZERO, Vector3(w - 0.03, 0.68, 1.1), ["", "", "figures", ""][rng.randi() % 4])
			x += w
	m.at = Transform3D.IDENTITY
	_put(m, n, "granite" if SliceOrnate.STONES.has("granite") else "")
	c.node = n
	var p := at(c.wall)
	c.box = lv.world.add_box(Vector2(p.x, p.z), Vector2(float(d.wide) + 0.3, 0.6), n.rotation.y, y - 0.2, y + 3.4)


## A low wall of old blocks along the edge, a stone missing here and there: seen over, not leapt by horses.
func _parapet(s0: float, s1: float, l: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(s0 * 3.0 + l)
	var s := s0
	while s < s1 - 1.0:
		var long := minf(rng.randf_range(2.2, 3.4), s1 - s)
		if rng.randf() < 0.9:
			var mid := at(s + long * 0.5, l)
			var y := lv.height_at(mid.x, mid.z) if absf(l) > float(d.wide) else base + 0.0
			var high := rng.randf_range(0.7, 1.05)
			var n := Node3D.new()
			add_child(n)
			n.position = Vector3(mid.x, y, mid.z)
			n.rotation.y = yaw(s)
			var c := SliceCarver.new()
			c.box(Vector3(0, -1.7, 0), Vector3(0.62, 1.7 + high, long - 0.06), "") # deep: the ground falls away under it
			c.box(Vector3(0, high, 0), Vector3(0.78, 0.16, long - 0.02), "")
			_put(c, n)
			lv.world.add_box(Vector2(mid.x, mid.z), Vector2(0.36, long * 0.5), n.rotation.y, y - 1.7, y + high + 0.16)
		s += long


## Lanka's outer wall on the shoulder of the hill, with a tower at each place where an archer stands.
func _ramparts(s0: float, s1: float, l: float) -> void:
	var stone := "granite" if SliceOrnate.STONES.has("granite") else ""
	var s := s0
	while s < s1 - 0.5:
		var g := leg(s)
		var long: float = minf(minf(9.0, s1 - s), maxf(g.s + g.long - s, 1.0) if g != legs[-1] else 9.0)
		var mid := at(s + long * 0.5, l)
		var y := lv.height_at(mid.x, mid.z)
		var n := Node3D.new()
		add_child(n)
		n.position = Vector3(mid.x, y, mid.z)
		n.rotation.y = yaw(s + 0.1)
		var c := SliceCarver.new()
		c.ring([[0.3, -3.0], [0.0, 0.6], [0.0, 3.4], [0.0, 3.9, "elephants"], [0.16, 4.0], [0.16, 4.3], [0.0, 4.4]], 0.9, long * 0.5, Vector3.ZERO, true)
		c.slab(Vector3(0, 4.4, 0), 0.85, long * 0.5 - 0.05, true)
		for k in int(long / 1.5):
			c.box(Vector3(-0.7, 4.38, -long * 0.5 + 0.75 + 1.5 * k), Vector3(0.4, 0.9, 0.85), "")
		_put(c, n, stone)
		lv.world.add_box(Vector2(mid.x, mid.z), Vector2(1.0, long * 0.5), n.rotation.y, y - 3.0, y + 4.4)
		s += long
	for f in d.fire:
		for a in f.at:
			var p := Vector3(a[0], 0, a[2])
			var foot := lv.height_at(p.x, p.z)
			var high: float = float(a[1]) - 1.5 - foot
			var n := Node3D.new()
			add_child(n)
			n.position = Vector3(p.x, foot, p.z)
			n.rotation.y = yaw(where(p).x)
			var c := SliceCarver.new()
			c.ring([[0.35, -3.0], [0.0, 0.8], [0.0, high - 1.0], [0.0, high - 0.5, "elephants"], [0.3, high - 0.35], [0.3, high]], 1.7, 1.7, Vector3.ZERO, true)
			c.slab(Vector3(0, high, 0), 1.95, 1.95, true)
			for k in 4: # merlons at the corners, he shoots between them
				c.box(Vector3(1.7 * (1 if k % 2 else -1), high - 0.02, 1.7 * (1 if k < 2 else -1)), Vector3(0.6, 1.0, 0.6), "")
			_put(c, n, stone)
			lv.world.add_box(Vector2(p.x, p.z), Vector2(2.0, 2.0), n.rotation.y, foot - 3.0, foot + high)


# ------------------------------------------------------------------ raids
var _hunting := {} ## step -> true while its rakshasas are here


## Of those who come in such a step some go for the wounded: each for another one, until Angada stands in their way.
func _raids(dt: float) -> void:
	for id_ in d.raids:
		var foes: Array = lv.demons.filter(func(q): return is_instance_valid(q) and not q.dead and q.group == id_ and q.state != "dormant")
		if foes.is_empty():
			if _hunting.get(id_, false):
				_hunting[id_] = false
				if lv.is_done(id_):
					_after_raid()
			continue
		if not _hunting.get(id_, false):
			_hunting[id_] = true
			row.struck = 0
		for q in foes: # nobody stays hanging behind the end of the yard or on the slope below it, where the ground falls away
			var w := where(q.position)
			for y in d.yards:
				if w.x > y[0] - 6.0 and w.x < y[1] + 6.0:
					var in_ := Vector2(clampf(w.x, y[0] + 1.0, y[1] - 1.0), clampf(w.y, 0.8 - float(d.wide) - float(y[2]), float(d.wide) + float(y[3]) - 0.8))
					if in_ != w:
						q.position += (at(in_.x, in_.y) - at(w.x, w.y)).limit_length(3.5 * dt)
		var after := foes.filter(func(q): return q.prey is SliceWard and is_instance_valid(q.prey) and not q.prey.down)
		var taken := after.map(func(q): return q.prey)
		for q in foes:
			if after.size() >= int(d.raids[id_]):
				break
			if not q in after and q.melee() and q.kind != "brute":
				q.prey = row.to_guard(taken)
				if q.prey:
					taken.append(q.prey)
					after.append(q)


## Nobody was struck: one of them has kept something for him.
func _after_raid() -> void:
	if row.struck == 0:
		lv.hero.hp = minf(lv.hero.max_hp, lv.hero.hp + lv.hero.max_hp * 0.35)
		lv.hud.toast("Not one of the wounded was touched. They share their healing leaves with you")
		SliceFx.burst(lv, lv.hero.position + Vector3(0, 1.0, 0), "gold", Vector3.UP, 1.0)


# ------------------------------------------------------------------ rules for his stones
func stone_level(p: Vector3) -> float:
	if legs.is_empty():
		return -INF
	var q := where(p)
	var g := gap_at(q.x)
	return g[2] - lv.gifts.stone_heights()[0] if not g.is_empty() and absf(q.y) < float(d.wide) + 0.6 else -INF


func stone_spot(p: Vector3, wall: bool) -> Dictionary:
	var q := where(p)
	var h0: float = lv.gifts.stone_heights()[0]
	if absf(q.y) > float(d.wide) + 1.2:
		return {}
	var turn := yaw(q.x)
	for c in chutes: # a wall here turns the boulder or stops it, as he sets it
		if wall and absf(q.x - c.s) < 3.6 and gap_at(q.x).is_empty():
			var y := paved(c.s)
			if q.y > 0.7:
				return {"at": at(c.s, 1.75, y), "yaw": turn + PI * 0.5}
			var a: Vector3 = lv.gifts.aim.dir
			var off := wrapf(atan2(a.x, a.z) - turn, -PI * 0.5, PI * 0.5) # which way its flat side looks, along the road = 0
			var turns := [PI * 0.25, -PI * 0.25, PI * 0.5, -PI * 0.5]
			turns.sort_custom(func(m, n): return absf(angle_difference(off, m)) < absf(angle_difference(off, n)))
			return {"at": at(c.s, -0.6, y), "yaw": turn + turns[0]}
	var g := gap_at(q.x)
	if g.is_empty():
		var f := _fire_at(q.x)
		if wall and not f.is_empty(): # beside the road, end to end
			var n := floorf((q.x - f.from) / 5.7)
			n = clampf(n, 0, floorf((f.to - f.from) / 5.7 + 0.05) - 1)
			return {"at": at(f.from + 5.7 * (n + 0.5), 1.6 * _arrows_from(f), paved(q.x)), "yaw": turn + PI * 0.5}
		for i in d.parts.size() - 1: # before a ledge it stands against it
			var a: Array = d.parts[i]
			var b: Array = d.parts[i + 1]
			if not wall and is_equal_approx(a[1], b[0]) and b[2] - a[2] > STEP and q.x > a[1] - 2.7 and q.x < a[1]:
				return {"at": at(a[1] - SIDE * 0.5, 0.0, base + a[2]), "yaw": turn}
		return {}
	var low: float = g[2] - h0
	var s := _slab_at(q.x)
	if not s.is_empty():
		if q.x > s.s + SIDE * 1.5 or wall:
			return {"at": at(q.x, q.y, low), "yaw": turn, "no": "The water tears it away"}
		return {"at": at(s.s + SIDE * 0.5, 0.0, s.y - THICK - lv.gifts.stone_heights()[1]), "yaw": turn}
	if wall:
		var f := _fire_at(q.x)
		if f.is_empty():
			return {"at": at(q.x, q.y, low), "yaw": turn, "no": "Nobody can walk on a wall"}
		var mid := clampf(q.x, f.from + 2.85, f.to - 2.85)
		return {"at": at(mid, 1.6 * _arrows_from(f), g[2]), "yaw": turn + PI * 0.5}
	if d.torrents.any(func(t): return q.x > t[0] and q.x < t[1]):
		return {"at": at(q.x, q.y, low), "yaw": turn, "no": "The water tears it away"}
	var k := clampf(floorf((q.x - g[0]) / SIDE), 0, roundf((g[1] - g[0]) / SIDE) - 1)
	return {"at": at(g[0] + SIDE * (k + 0.5), 0.0, low), "yaw": turn}


func _fire_at(s: float) -> Dictionary:
	for f in d.fire:
		if s >= f.from - 0.5 and s <= f.to + 0.5:
			return f
	return {}


func _arrows_from(f: Dictionary) -> float:
	if f.at.is_empty():
		return 1.0
	return signf(where(Vector3(f.at[0][0], 0, f.at[0][2])).y)


## A stone stays while it carries somebody, holds a block with people on it, or keeps arrows and boulders off them.
func stands_on(m: Dictionary) -> bool:
	return row != null and m.has("box") and row.needs(m)


# ------------------------------------------------------------------ what moves
func tick(dt: float) -> void:
	for q in slabs:
		_weigh(q, dt)
	for c in chutes:
		_chute(c, dt)
	_archers(dt)
	_raids(dt)
	row.tick(dt)
	if not d.gift_when.is_empty() and not "vishvakarma" in lv.gifts.have and lv.story.holds(d.gift_when):
		lv.gifts.lend("vishvakarma")
	for q in d.grows:
		if (lv.story.holds([q[0]]) if q[0] is String else row.front() > q[0]) and lv.gifts.grown("vishvakarma") < int(q[1]):
			lv.gifts.grow("vishvakarma", int(q[1]))
	if row.arrived() and not on:
		finish()


## The block lies level only while a stone of the right height holds its near end.
func _weigh(q: Dictionary, dt: float) -> void:
	var under := prop(q)
	var want := TILT
	if not under.is_empty():
		want = q.y - THICK - float(under.box.y1)
	var before: float = q.tilt
	q.tilt = move_toward(q.tilt, want, dt * (3.0 if under.is_empty() else 4.0))
	if absf(want) < 0.02 and before != q.tilt and q.tilt == want:
		lv.audio.play_at("slam", at(q.s, 0.0, q.y), -2.0, 1.2)
		lv.kick(0.2)
	if before != q.tilt:
		_tip(q)


## The stone under its near end.
func prop(q: Dictionary) -> Dictionary:
	var p := at(q.s + SIDE * 0.5)
	for m in lv.gifts.stones():
		var v: Vector2 = m.box.local(p).abs()
		if not m.has("doom") and not m.wall and v.x < 0.5 and v.y < 0.5:
			return m
	return {}


func _tip(q: Dictionary) -> void:
	var a: float = asin(clampf(q.tilt / maxf(q.turn - SIDE * 0.5, 1.0), -0.9, 0.9))
	q.node.rotation = Vector3(-a, yaw(q.s), 0)
	for k in q.boxes.size():
		var off: float = q.long * (k + 0.5) / 8.0 - q.turn
		var y: float = q.y + off * sin(a)
		q.boxes[k].y1 = y
		q.boxes[k].y0 = y - THICK


# ------------------------------------------------------------------ boulders
func _chute(c: Dictionary, dt: float) -> void:
	c.t -= dt
	var near := absf(where(lv.hero.position).x - c.s) < 45.0 or absf(row.front() - c.s) < 20.0
	if c.t <= 0.0 and near and not (c.until.size() > 0 and lv.story.holds(c.until)):
		c.t = c.every
		var n := Node3D.new()
		add_child(n)
		var m := MeshInstance3D.new()
		m.mesh = load("res://slice/assets/env/granite/boulder_0.res")
		m.material_override = SliceOrnate.stone("granite", lv)
		var big := m.mesh.get_aabb()
		var k := 1.7 / maxf(big.size.x, maxf(big.size.y, big.size.z))
		m.scale = Vector3.ONE * k
		m.position = -big.get_center() * k
		n.add_child(m)
		c.balls.append({"node": n, "p": Vector2(c.s, 15.0), "v": Vector2(0, -9.5), "y": 0.0, "fall": 0.0, "hit": false})
	for b in c.balls.duplicate():
		if _roll(c, b, dt):
			c.balls.erase(b)
			b.node.queue_free()


## One boulder for one moment, in the road's own measures. True when it is no more.
func _roll(c: Dictionary, b: Dictionary, dt: float) -> bool:
	var was := at(b.p.x, b.p.y)
	b.p += b.v * dt
	var now := at(b.p.x, b.p.y)
	var y := lv.height_at(now.x, now.z)
	if absf(b.p.y) < float(d.wide):
		y = maxf(y, paved(b.p.x))
	if b.y == 0.0:
		b.y = y
	b.fall = b.fall + 16.0 * dt if b.y > y + 0.05 else 0.0
	b.y = maxf(b.y - b.fall * dt, y)
	var h := Vector3(now.x, b.y + 0.8, now.z)
	b.node.position = h
	var turn := (now - was)
	if turn.length() > 0.001:
		b.node.basis = Basis(Vector3.UP.cross(turn.normalized()).normalized(), turn.length() / 0.8) * b.node.basis
	var nose := turn.normalized() * 0.8
	var m: Dictionary = lv.gifts.stone_between(Vector3(was.x, h.y, was.z), h + nose)
	if not m.is_empty() and not b.hit:
		b.hit = true
		lv.audio.play_at("slam", h, 2.0, 0.8)
		lv.kick(0.35)
		if not m.wall:
			return _burst(h)
		var face: float = wrapf(m.box.yaw - yaw(c.s), -PI, PI) # its flat side looks along (sin, cos) in road measures
		var normal := Vector2(cos(face), sin(face) * _handed()).normalized()
		b.v = b.v.bounce(normal)
		if absf(b.v.x) < 5.0:
			return _burst(h)
		b.v = Vector2(signf(b.v.x) * 10.0, 0.0)
		b.p.y = 0.0 if absf(b.p.y) < 0.4 else b.p.y
	if c.box and not c.broken and absf(b.p.x - c.wall) < 1.3 and absf(b.p.y) < float(d.wide):
		_break(c)
		return _burst(h)
	if absf(b.v.x) > 1.0 and (roofed(b.p.x) or paved(b.p.x) == -INF or absf(b.p.x - c.s) > 16.0 or absf(b.p.x - row.front()) < 2.0):
		return _burst(h)
	for q in lv.demons:
		if is_instance_valid(q) and not q.dead and not q.get_instance_id() in b.get_or_add("met", []) and q.position.distance_to(h - Vector3(0, 0.8, 0)) < 1.6:
			b.met.append(q.get_instance_id())
			q.take_hit(45.0, h, 2.0, "down", 20.0)
	if lv.hero.position.distance_to(h - Vector3(0, 0.8, 0)) < 1.35 and not b.get("struck", false):
		b.struck = true
		lv.hero.take_hit(18.0, h)
	return b.p.y < -13.0


## +1 or -1: does turning the way a yaw grows lead from the road to the hill?
func _handed() -> float:
	var g: Dictionary = legs[0]
	return signf(Vector2(g.t.y, -g.t.x).dot(g.n))


func _burst(p: Vector3) -> bool:
	SliceWonder.stone_falls(lv, p - Vector3(0, 0.8, 0), 1.7, 1.2)
	lv.audio.play_at("slam", p, -3.0, 0.9)
	return true


func _break(c: Dictionary) -> void:
	c.broken = true
	lv.kick(0.8)
	lv.audio.play_at("slam", c.node.position, 4.0, 0.6)
	for k in 3:
		SliceWonder.stone_falls(lv, at(c.wall, -1.8 + 1.8 * k, c.node.position.y), 1.9, 2.6)
	_open(c)


func _open(c: Dictionary) -> void:
	c.broken = true
	if is_instance_valid(c.node):
		c.node.queue_free()
	lv.world.boxes.erase(c.box)
	c.box = null


func walled(s: float) -> bool:
	return chutes.any(func(c): return c.box != null and s > c.wall - 1.1 and s < c.wall + 1.1)


# ------------------------------------------------------------------ arrows
var bowmen: Array = [] ## {d: his figure, f: his stretch, at, down}


func _man_the_wall() -> void:
	for f in d.fire:
		for a in f.at:
			var m := SliceDemon.new() # only his figure: he is not one of the level's foes, he cannot come down
			add_child(m)
			m.position = Vector3(a[0], float(a[1]) - 1.5, a[2])
			m.setup(lv, "archer")
			m.visible = true
			m.set_process(false)
			m.set_physics_process(false)
			m.play_clip("idle", 0.0)
			bowmen.append({"d": m, "f": f, "at": a, "down": false})


## An arrow that Angada strikes back finds the bowman it came from: one who shoots less.
func _struck_back() -> void:
	for b in lv.bolts:
		if b.has("back"):
			for m in bowmen:
				if not m.down and b.node.global_position.distance_to(m.d.position + Vector3(0, 1.2, 0)) < 1.9:
					_falls(m)
					b.life = 0.0


func _falls(m: Dictionary, at_once := false) -> void:
	m.down = true
	m.f.at.erase(m.at)
	if at_once:
		m.d.visible = false
		return
	m.d.play_action("Death01", 1.0, 0.1)
	lv.spark(m.d.position + Vector3(0, 1.2, 0), 1.0)
	lv.audio.play_at("roar", m.d.position, -2.0, 1.3)
	lv.hud.toast("Struck by his own arrow! Nobody shoots from there any more" if m.f.at.is_empty() else "Struck by his own arrow! One bowman is left")
	get_tree().create_timer(2.2, false).timeout.connect(func() -> void:
		if is_instance_valid(m.d):
			m.d.visible = false)


func _archers(dt: float) -> void:
	_struck_back()
	_arrow -= dt
	if _arrow > 0.0:
		return
	_arrow = randf_range(0.45, 0.9)
	var h := lv.hero.position
	var q := where(h)
	for f in d.fire:
		if f.at.is_empty():
			continue
		var a: Array = f.at[randi() % f.at.size()]
		var from := Vector3(a[0], a[1], a[2])
		if q.x > f.from - 1.0 and q.x < f.to + 1.0 and absf(q.y) < 6.0 and not roofed(q.x):
			_looses(a, h)
			lv.loose_arrow(from, h + Vector3(0, 1.0, 0), 8.0)
		elif row.front() > f.from - 3.0 and row.back() < f.to and absf(q.x - f.from) < 60.0: # at the people, whom the wall keeps
			var s: float = clampf(row.front() + randf_range(-5.0, 2.5), f.from + 0.4, f.to - 0.4)
			_looses(a, at(s))
			lv.loose_arrow(from, at(s, 0.0, maxf(floor_of(s), base) + 1.0), 7.0)


func _looses(a: Array, to: Vector3) -> void:
	for m in bowmen:
		if m.at == a and not m.down:
			var v: Vector3 = to - m.d.position
			m.d.rotation.y = atan2(v.x, v.z)
			m.d.play_action("Bow_Loose" if m.d.anim.has_animation("Bow_Loose") else "Boss_Throw", 1.0, 0.05)


# ------------------------------------------------------------------ the save
func memory() -> Dictionary:
	return {"on": on, "s": row.back() if row else 0.0, "front": row.front() if row else 0.0, "broken": chutes.map(func(c): return c.broken), "bowmen": bowmen.map(func(m): return m.down)}


func recall(m: Dictionary) -> void:
	on = m.get("on", false)
	for i in mini(chutes.size(), m.get("broken", []).size()):
		if m.broken[i] and chutes[i].box:
			_open(chutes[i])
	for i in mini(bowmen.size(), m.get("bowmen", []).size()):
		if m.bowmen[i] and not bowmen[i].down:
			_falls(bowmen[i], true)
	if row and m.has("front"):
		row.wake_at(m.front)


func again() -> void:
	row.wake_at(row.front())


func sign_at() -> Vector3:
	var s: float = row.front() if row else float(d.start)
	return at(s, 0.0, maxf(floor_of(s), base) + 2.2)
