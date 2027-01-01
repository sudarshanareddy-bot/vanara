class_name SliceBorder
extends RefCounted
## What grows and lies where the land beside the way closes (slice/wayside.gd): heaps of granite, thorns with bamboo behind
## them, on a shore driftwood and palms, on a battlefield dead wood. It comes in stretches, never as a hedge along a road.
## Towards the camera's side (south to east) everything stays low; tall things stand only behind him.
## The stones are laid with the land (stones()), the plants last of all (plants()), so that nothing else in a level moves.

## stone: how much of the border is rock, from 0 to 1; low, tall: what grows there, [name, from, to (metres), chance, how deep inside it begins]
const LOOKS := {
	"thorn": {"bushes": true, "stone": 0.45, "low": [["k_bush", 0.8, 1.4, 0.7, 0.0], ["k_fern3", 0.5, 0.9, 0.25, -0.6]],
		"tall": [["k_bamboo", 5.0, 8.0, 0.1, 2.2], ["k_bush", 1.2, 2.3, 0.75, 0.3], ["k_fern3", 0.6, 1.0, 0.2, -0.6]]},
	"garden": {"bushes": true, "stone": 0.25, "low": [["k_bush", 0.7, 1.2, 0.6, 0.0], ["k_ixora", 0.6, 0.9, 0.1, 0.0]],
		"tall": [["k_bamboo", 4.5, 7.0, 0.07, 2.4], ["k_bush", 1.2, 2.0, 0.6, 0.3], ["k_arecanut1", 7.0, 10.0, 0.02, 2.5]]},
	"rock": {"stone": 0.85, "low": [["k_bush", 0.6, 1.0, 0.2, 0.0]], "tall": [["k_bush", 0.8, 1.5, 0.25, 0.4]]},
	"shore": {"stone": 0.6, "low": [["dead_tree_trunk", 0.7, 1.2, 0.035, 0.6], ["k_bush", 0.5, 0.9, 0.12, 0.5]],
		"tall": [["k_palm", 7.0, 11.0, 0.05, 2.0], ["dead_tree_trunk", 0.8, 1.4, 0.03, 0.8], ["k_bush", 0.8, 1.5, 0.25, 0.8]]},
	"dead": {"stone": 0.5, "low": [["root_cluster_01", 0.9, 1.6, 0.08, 0.4], ["dead_tree_trunk", 0.8, 1.3, 0.05, 0.4], ["k_bush", 0.6, 1.1, 0.3, 0.0]],
		"tall": [["root_cluster_01", 1.0, 1.9, 0.1, 0.4], ["dead_tree_trunk", 0.9, 1.7, 0.07, 0.4], ["k_bush", 0.9, 1.7, 0.4, 0.3]]},
}
const OF_REALM := {"garden": "garden", "shore": "shore", "cliffs": "rock", "isle": "shore", "cursed": "dead", "field": "dead", "lanka": "rock", "quarry": "rock"}
const LINE := [0.9, 3.7] ## in this strip stands one thing beside the other, without a gap: a bush, or a stone where no bush grows
const DEEP := 5.5 ## metres from the first stone to the last


static func look(w: SliceWorld) -> Dictionary:
	var name: String = w.country.way.d.look
	return LOOKS[name if LOOKS.has(name) else OF_REALM.get(w.plan.realm.id, "thorn")]


## Which stretch this is: under `stone` heaps of rock, above it what grows.
static func _stretch(x: float, z: float) -> float:
	return clampf(_drift().get_noise_2d(x, z) * 1.1 + 0.5, 0.0, 1.0)


static var _noise: FastNoiseLite
static func _drift() -> FastNoiseLite:
	if _noise == null:
		_noise = FastNoiseLite.new()
		_noise.seed = 23
		_noise.frequency = 0.045
	return _noise


static func stones(w: SliceWorld) -> void:
	var way := w.country.way
	if way == null:
		return
	w.before = [w.heights.duplicate(), w.stony.duplicate()]
	var much: float = look(w).stone
	var rng := RandomNumberGenerator.new()
	rng.seed = int(w.plan.d.seed) + 77
	var z := float(w.z0 + 5)
	while z < w.z0 + w.deep - 5:
		var x := float(w.x0 + 5)
		while x < w.x0 + w.wide - 5:
			var p := Vector2(x + rng.randf_range(-1.1, 1.1), z + rng.randf_range(-1.1, 1.1))
			var luck := rng.randf()
			x += 2.7
			var e := way.past(p.x, p.y)
			if e < 1.6 or e > DEEP + 1.0 or luck > 0.85 or _stretch(p.x, p.y) > much or not way.closes(w, p.x, p.y):
				continue
			var high := tall_at(way, p.x, p.y)
			var s := rng.randf_range(0.8, 1.25) if not high else rng.randf_range(1.2, 2.1) if e < 2.5 else rng.randf_range(1.7, 3.3)
			if e > s * 1.1 + 0.4:
				SliceBoulders._lay(w, rng, p.x, p.y, s, w._taken)
		z += 2.7
	for q in w.stones: # the land's own rocks that lie here belong to it
		if way.past(q.xf.origin.x, q.xf.origin.z) < -0.3 or way.past(q.xf.origin.x, q.xf.origin.z) > DEEP + 3.0:
			continue
		way.bar(q.xf.origin.x, q.xf.origin.z, q.r + 0.5)
	z = float(w.z0 + 5)
	while z < w.z0 + w.deep - 5: # in the shallows a reef goes on from the shore, out to where the water itself turns him back
		var x := float(w.x0 + 5)
		while x < w.x0 + w.wide - 5:
			var e := way.past(x, z)
			if e > LINE[0] and e < LINE[1] and not way.barred(x, z) and not way.closes(w, x, z) and w.country.wet(x, z) < 28.0:
				var r := rng.randf_range(0.9, 1.3)
				SliceBoulders._stack(w, rng, x, z, r, maxf(SliceWorld.WATER, w.height(x, z)) + rng.randf_range(0.7, 1.5))
				way.bar(x, z, r + 0.6)
			x += 1.0
		z += 1.0
	if look(w).get("bushes", false):
		return
	z = float(w.z0 + 5)
	while z < w.z0 + w.deep - 5:
		var x := float(w.x0 + 5)
		while x < w.x0 + w.wide - 5:
			var e := way.past(x, z)
			if e > LINE[0] and e < LINE[1] and not way.barred(x, z) and way.closes(w, x, z):
				var n := w.stones.size()
				var s := rng.randf_range(0.75, 1.15)
				SliceBoulders._lay(w, rng, x + rng.randf_range(-0.2, 0.2), z + rng.randf_range(-0.2, 0.2), s, [])
				if w.stones.size() > n:
					way.bar(x, z, s + 0.5)
			x += 1.0
		z += 1.0


## May something tall stand here? Only where he has the border behind him as the camera sees it: west to north of the way.
static func tall_at(way: SliceWayside, x: float, z: float) -> bool:
	return way.out(x, z).x > 0.42


static func plants(lv: SliceLevel) -> void:
	var w := lv.world
	var way := w.country.way
	if way == null or lv.plan.realm.walls > 0.0:
		return
	var l := look(w)
	var grows := "k_bush" # in a dead land thorn, on a coast screw pine: what its bushes are (slice/lands.json)
	for q in lv.plan.realm.get("sow", {}).get("bush", []):
		if q[1] in ["l_thorn", "l_pandan"]:
			grows = q[1]
	var rng := RandomNumberGenerator.new()
	rng.seed = int(lv.plan.d.seed) + 78
	const STEP := 1.25
	var z := float(w.z0 + 4)
	while z < w.z0 + w.deep - 4:
		var x := float(w.x0 + 4)
		while x < w.x0 + w.wide - 4:
			var p := Vector2(x + rng.randf_range(-0.6, 0.6), z + rng.randf_range(-0.6, 0.6))
			var luck := rng.randf()
			var size := rng.randf()
			var yaw := rng.randf() * TAU
			x += STEP
			var e := way.past(p.x, p.y)
			if e < -0.8 or e > DEEP or not way.closes(w, p.x, p.y) or w.stony_at(p.x, p.y) or w.grad(p.x, p.y).length() > 1.5 or lv.in_court(p.x, p.y) or lv._in_ruin(p.x, p.y):
				continue
			if not w.near_boxes(Vector3(p.x, 0, p.y)).is_empty():
				continue
			if _stretch(p.x, p.y) < l.stone - 0.08: # between the stones a little of it too
				luck *= 2.6
			for q in l.tall if tall_at(way, p.x, p.y) else l.low:
				luck -= q[3]
				if luck < 0.0:
					if e >= q[4]:
						var kind: String = grows if q[0] == "k_bush" else q[0]
						var raw: bool = kind in SliceLevel.LUMPS
						lv._mm_add(kind, Vector3(p.x, lv.height_at(p.x, p.y) - 0.08, p.y), lerpf(q[1], q[2], size), yaw, raw)
					break
		z += STEP
	lv._mm_load(grows)
	var houses := {} # cells of the border that a house or wall fills: the line goes on behind it, or he walks over its roof
	var ends: Array[Vector2] = []
	z = float(w.z0 + 4)
	while z < w.z0 + w.deep - 4: # the line without a gap, in paved courts and by old walls too, and where no stone found room
		var x := float(w.x0 + 4)
		while x < w.x0 + w.wide - 4:
			var e := way.past(x, z)
			if e > LINE[0] and e < LINE[1] and not way.barred(x, z) and not _bush(lv, rng, grows, x, z) and _built(w, x, z):
				houses[Vector2(x, z)] = true
				ends.append(Vector2(x, z))
			x += 1.0
		z += 1.0
	while not ends.is_empty():
		var c: Vector2 = ends.pop_back()
		for q in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			var n: Vector2 = c + q
			if not houses.has(n) and way.past(n.x, n.y) > LINE[0] and way.past(n.x, n.y) < 24.0 and _built(w, n.x, n.y):
				houses[n] = true
				ends.append(n)
	for c: Vector2 in houses:
		for dx in range(-3, 4):
			for dz in range(-3, 4):
				var n := c + Vector2(dx, dz)
				if not houses.has(n) and way.past(n.x, n.y) > LINE[0] and not way.barred(n.x, n.y):
					_bush(lv, rng, grows, n.x, n.y)


static func _built(w: SliceWorld, x: float, z: float) -> bool:
	var at := Vector3(x, 0, z)
	return w.near_boxes(at).any(func(b):
		var q: Vector2 = b.local(at).abs()
		return q.x < b.h.x and q.y < b.h.y)


## One bush of the line, and he is held by it. Not by _mm_add, which leaves things out on slow machines.
static func _bush(lv: SliceLevel, rng: RandomNumberGenerator, name: String, x: float, z: float) -> bool:
	var w := lv.world
	var way := w.country.way
	if not way.closes(w, x, z) or w.pond_at(x, z) > -0.5:
		return false
	var y := lv.height_at(x, z)
	var low := y + 1.6 # on old steps and low stones it grows too
	for b: SliceWorld.Box in w.near_boxes(Vector3(x, y, z)):
		var q := b.local(Vector3(x, 0, z)).abs()
		if q.x < b.h.x and q.y < b.h.y and b.y1 > y and not b.clear:
			if b.y1 > low or b.pushed:
				return false
			y = b.y1
	var tall := rng.randf_range(1.1, 1.5) if not tall_at(way, x, z) else rng.randf_range(1.3, 2.0)
	var all: Array = lv._mm[name]
	var kind: Dictionary = all[rng.randi() % all.size()]
	kind.list.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * (tall / kind.h)), Vector3(x, y - 0.1, z)))
	way.bar(x, z, tall * 0.7 + 0.35)
	return true
