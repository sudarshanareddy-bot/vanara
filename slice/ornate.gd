class_name SliceOrnate
extends RefCounted
## Ornate old Indian buildings, of any size: pillared halls, gate tower fronts, stepwells, rock-cut fronts, walls, stairs,
## rails, statue plinths, and the carved stone round puzzle pieces. Cut by SliceCarver, dressed by ornate.gdshader.
## In a level: "buildings": [["pillared_hall", x, z, turn, 1.0, {"bays": [4, 2]}]] (docs/MAKING-LEVELS.md, "Ornate buildings").
## The front looks towards -z when the turn is 0. Every ledge is solid and can be stood on and climbed.

## tint: colour of the stone, wall: the photograph of its laid blocks, age: moss and rain, gold: how much of the carving is gilt.
const STONES := {
	"sandstone": {"tint": Color(0.78, 0.70, 0.59), "age": 0.55},
	"granite": {"tint": Color(0.80, 0.77, 0.73), "age": 0.8},
	"pale": {"tint": Color(0.98, 0.91, 0.79), "age": 0.10},
	"red": {"tint": Color(0.92, 0.55, 0.41), "age": 0.45},
	"lanka": {"tint": Color(1.72, 1.66, 1.58), "age": 0.04, "polish": 0.6, "gold": 1.0},
	"dark": {"tint": Color(0.40, 0.33, 0.36), "age": 0.12, "polish": 0.45, "gold": 1.0},
	"marble": {"tint": Color(1.75, 1.62, 1.42), "age": 0.0, "polish": 0.7, "gold": 1.0},
	"bronze": {"tint": Color(0.9, 0.7, 0.5), "age": 0.0, "gold": 1.0, "leaf": Color(0.52, 0.30, 0.11)},
	"peak_gold": {"tint": Color(2.3, 1.55, 0.50), "age": 0.0, "polish": 0.8, "gold": 1.0, "leaf": Color(0.95, 0.62, 0.16)}, # the peak of Ravana's roof (extras/roofs.gd)
	"gold": {"tint": Color(1.0, 0.72, 0.35), "age": 0.0, "gold": 1.0, "leaf": Color(1.0, 0.66, 0.20), "alive": 0.0},
	"wood": {"tint": Color(1.5, 1.05, 0.74), "age": 0.25, "alive": 0.0, "from": "dark_wooden_planks"},
	"cave": {"tint": Color(1.10, 0.94, 0.76), "age": 0.15, "alive": 0.0},
}
## What each kind is when the level says nothing more.
const KINDS := {
	"pillared_hall": {"bays": [3, 2], "high": 5.0, "floors": 1, "roof": true, "open": false, "stone": "sandstone"},
	"tower_front": {"wide": 18.0, "door": 6.0, "floors": 6, "stone": "sandstone", "gaps": true},
	"stepwell": {"wide": 26.0, "deep": 6.0, "floors": 6, "shaft": 6.0, "missing": [[2, -1], [5, -1], [3, 1]], "spouts": [[2, 1], [1, -1], [4, -1]], "crown": true, "stone": "sandstone"},
	"rock_front": {"wide": 16.0, "high": 10.0, "door": [4.0, 5.0], "stone": "cave"},
	"carved_wall": {"long": 4.0, "high": 4.0, "stone": "sandstone", "niches": true},
	"stair": {"wide": 4.0, "high": 2.0, "stone": "sandstone"},
	"rail": {"long": 4.0, "stone": "sandstone"},
	"statue": {"high": 3.0, "who": "guardian", "stone": "sandstone"},
	"pillar_tall": {"high": 5.0, "stone": "sandstone"},
	"town_house": {"wide": 8.0, "deep": 8.0, "floors": 2, "high": 3.4, "seed": 1, "stone": "pale"},
	"palace_front": {"wide": 34.0, "deep": 9.0, "floors": 3, "stone": "pale"},
	"ghat": {"long": 8.0, "steps": 10, "rise": 0.28, "run": 0.62, "stone": "pale"},
	"river_pavilion": {"wide": 3.6, "high": 3.0, "stone": "pale"},
	"bronze_hands": {"high": 2.6, "stone": "bronze"},
	"mirror_foot": {"wide": 1.7, "high": 2.7, "stone": "sandstone"},
	"mirror_tall": {"wide": 1.7, "high": 2.7, "stone": "bronze"},
	"golden_tree": {"high": 5.0, "seed": 1, "leaves": 12, "stone": "gold"},
	"floor_slab": {"wide": 2.0, "thick": 0.35, "stone": "marble"},
	"lotus_open": {"wide": 2.0, "stone": "sandstone"},
	"lotus_bud": {"wide": 2.0, "stone": "sandstone"},
}
const DIR := "res://slice/assets/env/"
static var _mats := {}
static var _meshes := {}


static func stone(kind := "sandstone", lv: SliceLevel = null) -> ShaderMaterial:
	var realm_moss: float = lv.plan.realm.moss if lv else 1.0
	var key := "%s%.2f" % [kind, realm_moss]
	if _mats.has(key):
		return _mats[key]
	var s: Dictionary = STONES[kind]
	var m := ShaderMaterial.new()
	m.shader = load("res://slice/ornate.gdshader")
	for q in [["carved_n", "carved/carved_n.png"], ["carved_h", "carved/carved_h.png"], ["soft", "water/water_f.png"],
			["wall_a", "large_sandstone_blocks_01/large_sandstone_blocks_01_diff_1k.jpg"], ["wall_n", "large_sandstone_blocks_01/large_sandstone_blocks_01_nor_gl_1k.jpg"],
			["stone_a", "sandstone_cracks/sandstone_cracks_diff_1k.jpg"], ["stone_n", "sandstone_cracks/sandstone_cracks_nor_gl_1k.jpg"]]:
		m.set_shader_parameter(q[0], load(DIR + q[1]))
	if s.has("from"):
		for q in [["wall_a", "diff"], ["stone_a", "diff"], ["wall_n", "nor_gl"], ["stone_n", "nor_gl"]]:
			m.set_shader_parameter(q[0], load(DIR + "%s/%s_%s_1k.jpg" % [s.from, s.from, q[1]]))
	if s.has("leaf"):
		m.set_shader_parameter("leaf", Vector3(s.leaf.r, s.leaf.g, s.leaf.b))
	var c: Color = s.tint
	m.set_shader_parameter("tint", Vector3(c.r, c.g, c.b))
	m.set_shader_parameter("age", s.age * realm_moss)
	m.set_shader_parameter("polish", s.get("polish", 0.0))
	m.set_shader_parameter("mossy", s.get("alive", 1.0))
	_mats[key] = m
	return m


# ------------------------------------------------------------------ mouldings
## The foot of a building, h metres high: every step of it carved.
static func _foot(h: float, out := 0.5, g := 0.0) -> Array:
	var o := out
	return [[o, 0.0], [o, h * 0.14], [o * 0.92, h * 0.16], [o * 0.62, h * 0.34, "petals"], [o * 0.62, h * 0.37], [o * 0.34, h * 0.40], [o * 0.34, h * 0.47, "beads", g],
		[o * 0.52, h * 0.50], [o * 0.52, h * 0.78, "elephants"], [o * 0.62, h * 0.80], [o * 0.62, h * 0.85], [o * 0.95, h * 0.87], [o * 0.80, h * 0.97, "kudu"], [o * 0.55, h]]


## The eaves over a storey, hanging out by `out`, h high: rafters below, a curved brow with horseshoe arches, beads.
static func _brow(h: float, out: float, g := 0.0) -> Array:
	return [[0.0, 0.0], [0.0, h * 0.16, "vine"], [out * 0.55, h * 0.20], [out * 0.55, h * 0.30, "dentils", g], [out, h * 0.33], [out, h * 0.40, "beads", g], [out * 0.93, h * 0.58], [out * 0.70, h * 0.80, "kudu"], [out * 0.62, h * 0.86], [out * 0.62, h, "diamonds", g]]


## The same against a wall, closed on top.
static func _eaves(h: float, out: float, g := 0.0) -> Array:
	return _brow(h, out, g) + [[0.0, h + 0.002]]


## A free pillar in the manner of the southern halls: square foot with dancers, eight sides, sixteen, a lotus, brackets.
static func pillar(c: SliceCarver, foot: Vector3, h: float, r := 0.42, g := 0.0) -> void:
	var u := h / 5.0
	c.ring([[r * 0.45, 0.0], [r * 0.45, 0.16 * u], [r * 0.25, 0.20 * u], [r * 0.10, 0.34 * u, "petals"], [r * 0.10, 0.38 * u], [0.0, 0.40 * u], [0.0, 1.42 * u, "figures"], [r * 0.14, 1.45 * u], [r * 0.14, 1.53 * u, "beads", g], [-r * 0.06, 1.56 * u]], r, r, foot)
	c.slab(foot + Vector3(0, 1.56 * u, 0), r * 0.94, r * 0.94)
	c.turned([[r * 0.92, 1.56 * u], [r * 0.92, 2.05 * u, "diamonds"], [r * 1.02, 2.08 * u], [r * 1.02, 2.16 * u, "beads", g], [r * 0.84, 2.20 * u], [r * 0.80, 2.85 * u], [r * 0.98, 2.90 * u], [r * 0.98, 3.12 * u, "vine", g], [r * 0.76, 3.16 * u]], 8, foot)
	c.turned([[r * 0.76, 3.16 * u], [r * 0.72, 3.60 * u], [r * 0.86, 3.64 * u], [r * 0.86, 3.72 * u, "beads", g], [r * 0.66, 3.76 * u], [r * 0.80, 3.84 * u], [r * 1.28, 4.10 * u, "petals", g], [r * 1.28, 4.16 * u], [r * 0.9, 4.18 * u]], 16, foot)
	c.ring([[0.0, 4.16 * u], [r * 0.28, 4.30 * u], [r * 0.28, 4.42 * u, "diamonds"], [0.0, 4.46 * u]], r, r, foot)
	for s in 4: # four arms that carry the beam, each ending in a hanging bud
		var a := PI / 2 * s
		var hold := c.at
		c.at = c.at * Transform3D(Basis(Vector3.UP, a), foot)
		c.strip([[r * 0.9, 4.42 * u], [r * 1.25, 4.44 * u], [r * 1.9, 4.62 * u, "petals"], [r * 2.3, 4.82 * u], [r * 2.3, 5.0 * u, "diamonds"]], -r * 0.62, r * 0.62)
		for x in [-1.0, 1.0]: # its two cheeks
			var p := [Vector3(x * r * 0.62, 4.42 * u, 0), Vector3(x * r * 0.62, 4.42 * u, -r * 0.9), Vector3(x * r * 0.62, 4.62 * u, -r * 1.9), Vector3(x * r * 0.62, 4.82 * u, -r * 2.3), Vector3(x * r * 0.62, 5.0 * u, -r * 2.3), Vector3(x * r * 0.62, 5.0 * u, 0)]
			for i in range(1, 5):
				if x > 0:
					c.face(p[0], p[i], p[i + 1], p[0], "", false, 0.8, 0.8)
				else:
					c.face(p[i], p[0], p[0], p[i + 1], "", false, 0.8, 0.8)
		c.turned([[0.01, 4.34 * u], [r * 0.24, 4.44 * u, "", g], [r * 0.30, 4.56 * u, "petals", g], [r * 0.12, 4.70 * u]], 8, Vector3(0, 0, -r * 1.75), 0.0, false)
		c.at = hold


## A pot with a point: the end of every roof.
static func kalasha(c: SliceCarver, foot: Vector3, k := 1.0, g := 1.0) -> void:
	c.turned([[0.16 * k, 0.0], [0.22 * k, 0.05 * k, "", g], [0.12 * k, 0.10 * k, "", g], [0.25 * k, 0.24 * k, "petals", g], [0.27 * k, 0.34 * k, "", g], [0.20 * k, 0.46 * k, "", g], [0.08 * k, 0.52 * k, "", g], [0.14 * k, 0.58 * k, "", g], [0.06 * k, 0.66 * k, "", g], [0.045 * k, 0.80 * k, "", g], [0.004, 1.02 * k, "", g]], 12, foot, 0.0, false)


## A small square shrine with a domed roof, w wide: they stand in rows on every storey.
static func kuta(c: SliceCarver, foot: Vector3, w: float, h: float, g := 0.0) -> void:
	var r := w * 0.5
	c.ring([[0.0, 0.0], [0.0, h * 0.08], [-r * 0.14, h * 0.10], [-r * 0.14, h * 0.44, "figures"], [r * 0.02, h * 0.46], [r * 0.12, h * 0.50, "beads", g], [r * 0.02, h * 0.58, "kudu"], [-r * 0.22, h * 0.60]], r, r, foot)
	c.turned([[r * 0.78, h * 0.60], [r * 0.70, h * 0.64], [r * 0.98, h * 0.68, "petals"], [r * 0.92, h * 0.78], [r * 0.62, h * 0.87, "vine"], [r * 0.22, h * 0.92], [r * 0.2, h * 0.93]], 8, foot, PI / 8)
	kalasha(c, foot + Vector3(0, h * 0.92, 0), h * 0.22, maxf(g, 0.0))


## The same drawn out: a wagon-vaulted roof along x, l long.
static func shala(c: SliceCarver, foot: Vector3, l: float, w: float, h: float, g := 0.0) -> void:
	var r := w * 0.5
	var x := l * 0.5
	c.ring([[0.0, 0.0], [0.0, h * 0.07], [-r * 0.12, h * 0.09], [-r * 0.12, h * 0.42, "figures"], [r * 0.04, h * 0.44], [r * 0.14, h * 0.48, "beads", g], [r * 0.04, h * 0.55, "kudu"], [-r * 0.16, h * 0.57]], x, r, foot)
	var arc := [[r * 0.84, 0.57], [r * 1.04, 0.64], [r * 1.02, 0.74], [r * 0.80, 0.84], [r * 0.42, 0.91], [0.0, 0.935]]
	for s in [0, 2]:
		for i in range(1, arc.size()):
			var p: Array = arc[i - 1]
			var q: Array = arc[i]
			var sg := -1.0 if s == 0 else 1.0
			var e := x * 0.98
			var l_ := e if s == 0 else -e # the left end, for whoever looks at this side
			c.face(foot + Vector3(l_, p[1] * h, sg * p[0]), foot + Vector3(-l_, p[1] * h, sg * p[0]), foot + Vector3(-l_, q[1] * h, sg * q[0]), foot + Vector3(l_, q[1] * h, sg * q[0]),
				["petals", "", "vine", "diamonds", ""][i - 1], false, 0.9, 1.0)
	for s in [-1.0, 1.0]: # the horseshoe at either end
		var mid := foot + Vector3(s * x * 0.98, h * 0.60, 0)
		for i in range(1, arc.size()):
			for z in [-1.0, 1.0]:
				var a := foot + Vector3(s * x * 0.98, arc[i - 1][1] * h, z * arc[i - 1][0])
				var b := foot + Vector3(s * x * 0.98, arc[i][1] * h, z * arc[i][0])
				if s * z > 0:
					c.face(a, mid, mid, b, "", false, 0.6, 0.9)
				else:
					c.face(mid, a, b, mid, "", false, 0.6, 0.9)
		var hold := c.at
		c.at = c.at * Transform3D(Basis(Vector3.UP, -s * PI / 2), foot + Vector3(s * x, h * 0.57, 0))
		c.face(Vector3(r * 1.05, 0, -0.04), Vector3(-r * 1.05, 0, -0.04), Vector3(-r * 1.05, h * 0.42, -0.04), Vector3(r * 1.05, h * 0.42, -0.04), "kudu", false, 1, 1, Vector2(0, 0.6667 / 4.0))
		c.at = hold
	var n := maxi(1, int(l / (h * 0.42)))
	for i in n:
		kalasha(c, foot + Vector3((i + 0.5) / n * l - x, h * 0.92, 0), h * 0.2, g)


## A wall face towards -z from x0 to x1, h high at z: laid blocks between flat pillars, a niche with a figure in every bay.
static func bays(c: SliceCarver, x0: float, x1: float, foot: float, h: float, z: float, niches := true, g := 0.0) -> void:
	var l := x1 - x0
	c.face(Vector3(x1, foot, z), Vector3(x0, foot, z), Vector3(x0, foot + h, z), Vector3(x1, foot + h, z), "", true)
	var n := maxi(1, roundi(l / clampf(h * 0.62, 1.2, 2.4)))
	var w := l / n
	for i in n + 1:
		var x := clampf(x0 + w * i, x0 + 0.17, x1 - 0.17)
		pilaster(c, Vector3(x, foot, z), h, 0.30, g)
	if niches:
		for i in n:
			var x := x0 + w * (i + 0.5)
			var nh := minf(h * 0.66, (w - 0.45) * 1.25)
			niche(c, Vector3(x, foot + (h - nh) * 0.42, z), nh * 0.8, nh, g)


static func pilaster(c: SliceCarver, foot: Vector3, h: float, w := 0.3, g := 0.0) -> void:
	var r := w * 0.5
	c.ring([[r * 0.5, 0.0], [r * 0.5, h * 0.05], [0.0, h * 0.09, "petals"], [0.0, h * 0.16], [0.0, h * 0.30, "diamonds"], [0.0, h * 0.66], [0.0, h * 0.72, "vine"], [r * 0.4, h * 0.75, "beads", g], [-r * 0.1, h * 0.78], [r * 0.8, h * 0.86, "petals", g], [r * 0.8, h * 0.89], [r * 0.2, h * 0.90], [r * 1.5, h * 0.985], [r * 1.5, h]], r, r * 0.8, foot, false, [0, 1, 3])


## One figure in its arch, standing out a little from the wall.
static func niche(c: SliceCarver, foot: Vector3, w: float, h: float, g := 0.0, which := -1) -> void:
	var k := (absi(hash(Vector2(foot.x, foot.y).snappedf(0.1))) if which < 0 else which) % 5
	var x := w * 0.5
	c.face(foot + Vector3(x, 0, -0.10), foot + Vector3(-x, 0, -0.10), foot + Vector3(-x, h, -0.10), foot + Vector3(x, h, -0.10), "figures", false, 1, 1, Vector2(k * 0.2, k * 0.2 + 0.2))
	c.strip([[0.05, -0.20], [0.22, -0.08], [0.22, 0.0, "beads", g], [0.10, 0.005]], foot.x - x - 0.05, foot.x + x + 0.05, Vector3(0, foot.y, foot.z))
	c.strip([[0.10, h], [0.26, h + 0.02], [0.22, h + 0.13, "petals", g], [0.0, h + 0.20]], foot.x - x - 0.08, foot.x + x + 0.08, Vector3(0, foot.y, foot.z))
	for s in [-1.0, 1.0]:
		var p := foot + Vector3(s * x, 0, 0)
		if s > 0:
			c.face(p, p + Vector3(0, 0, -0.10), p + Vector3(0, h, -0.10), p + Vector3(0, h, 0), "", false, 0.6, 0.6)
		else:
			c.face(p + Vector3(0, 0, -0.10), p, p + Vector3(0, h, 0), p + Vector3(0, h, -0.10), "", false, 0.6, 0.6)


# ------------------------------------------------------------------ whole buildings
static func _gilt(o: Dictionary) -> float:
	return STONES[o.stone].get("gold", 0.0)


static func cut(kind: String, more := {}) -> SliceCarver:
	var o: Dictionary = KINDS[kind].duplicate()
	o.merge(more, true)
	var key := kind + str(o)
	if not _meshes.has(key):
		var c := SliceCarver.new()
		if kind in ["tower_front", "stepwell", "rock_front", "statue"]:
			Callable(SliceOrnateFronts, kind).call(c, o, _gilt(o))
		elif kind in ["bronze_hands", "mirror_foot", "mirror_tall", "golden_tree", "floor_slab"]:
			c.gold = _gilt(o) if kind != "floor_slab" else 0.0
			Callable(SliceOrnateSun, kind).call(c, o, _gilt(o))
		elif kind in ["town_house", "palace_front", "ghat", "river_pavilion", "stair", "rail"]:
			Callable(SliceOrnateTown, kind).call(c, o, _gilt(o))
		else:
			SliceOrnate.new().call("_" + kind, c, o, _gilt(o))
		_meshes[key] = c
	return _meshes[key]


func _pillared_hall(c: SliceCarver, o: Dictionary, g: float) -> void:
	const BAY := 4.0
	var hx: float = o.bays[0] * BAY * 0.5
	var hz: float = o.bays[1] * BAY * 0.5
	var foot := 0.9
	var line := _foot(foot, 0.5, g)
	c.ring(line, hx + 0.45, hz + 0.45)
	c.slab(Vector3(0, foot, 0), hx + 0.75, hz + 0.75, true)
	c.solid(0, 0, hx + 0.9, hz + 0.9, -0.5, foot)
	for f in int(o.floors):
		var y0: float = foot + f * (o.high + 0.9)
		for i in int(o.bays[0]) + 1:
			for j in int(o.bays[1]) + 1:
				if o.open and j == 0 and i > 0 and i < o.bays[0]: # nothing between him and the picture
					continue
				var p := Vector3(i * BAY - hx, y0, j * BAY - hz)
				pillar(c, p, o.high, 0.42, g)
				c.solid(p.x, p.z, 0.45, 0.45, y0, y0 + o.high + 0.38) # with the beam over it, up to the roof
		var top: float = y0 + o.high
		for j in int(o.bays[1]) + 1: # beams
			if not (o.open and j == 0):
				c.box(Vector3(0, top - 0.02, j * BAY - hz), Vector3(hx * 2 + 0.8, 0.42, 0.7), "vine", false, false, true)
		for i in int(o.bays[0]) + 1:
			c.box(Vector3(i * BAY - hx, top - 0.02, 0), Vector3(0.7, 0.40, hz * 2 + 0.8), "vine", false, false, true)
		var near := 0.0 if not o.open else 1.4
		if o.roof or f < int(o.floors) - 1:
			var mid := Vector3(0, top + 0.38, near * 0.5)
			c.slab(mid, hx + 0.45, hz + 0.45 - near * 0.5, false, true)
			c.ring(_brow(0.62, 0.85, g), hx + 0.45, hz + 0.45 - near * 0.5, mid)
			c.slab(mid + Vector3(0, 0.62, 0), hx + 0.98, hz + 0.98 - near * 0.5, true)
			c.solid(0, near * 0.5, hx + 1.2, hz + 1.2 - near * 0.5, top + 0.36, top + 0.99)
			if f == int(o.floors) - 1: # a row of little shrines along the edge of the roof
				var y := top + 1.0
				for s in ([1.0] if o.open else [-1.0, 1.0]):
					for i in int(o.bays[0]) + 1:
						kuta(c, Vector3(i * BAY - hx, y, s * hz), 0.95, 1.7, g)
						if i < o.bays[0]:
							shala(c, Vector3((i + 0.5) * BAY - hx, y, s * hz), 1.9, 0.8, 1.45, g)


func _lotus_open(c: SliceCarver, o: Dictionary, g: float) -> void:
	SliceOrnateFronts.lotus(c, o.wide, 1.0, g)


func _lotus_bud(c: SliceCarver, o: Dictionary, g: float) -> void:
	SliceOrnateFronts.lotus(c, o.wide, 0.0, g)


func _pillar_tall(c: SliceCarver, o: Dictionary, g: float) -> void:
	pillar(c, Vector3.ZERO, o.high, o.high * 0.085, g)
	c.solid(0, 0, o.high * 0.09, o.high * 0.09, -0.5, o.high)


func _carved_wall(c: SliceCarver, o: Dictionary, g: float) -> void:
	var x: float = o.long * 0.5
	var h: float = o.high
	var foot := minf(0.9, h * 0.25)
	var brow := minf(0.6, h * 0.17)
	c.ring(_foot(foot, 0.32, g), x, 0.45)
	for s in 2:
		var hold := c.at
		c.at = c.at * Transform3D(Basis(Vector3.UP, PI * s), Vector3.ZERO)
		bays(c, -x, x, foot, h - foot - brow, -0.45, o.niches, g)
		c.at = hold
	c.ring([[0, foot], [0, h - brow]], x, 0.45, Vector3.ZERO, true, [1, 3])
	c.ring(_brow(brow, 0.38, g), x, 0.45, Vector3(0, h - brow, 0))
	c.slab(Vector3(0, h, 0), x + 0.24, 0.69)
	c.solid(0, 0, x, 0.62, -0.5, h)


# ------------------------------------------------------------------ into the level
## The figures under parasols that a building asks for stand on their own, so that a level can let the cracked ones fall:
## children of the building in the group "stone_figure", with the metas "top" (where his soles are) and "cracked".
static func figures(on: Node3D, c: SliceCarver, m: Material) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for p: Array in c.perches:
		if p[1] == "":
			continue
		var key: String = "figure_" + p[1]
		if not _meshes.has(key):
			var k := SliceCarver.new()
			SliceOrnateFronts.canopied(k, Vector3.ZERO, p[1], 2.2)
			_meshes[key] = k.great_mesh()
		var n := MeshInstance3D.new()
		n.mesh = _meshes[key]
		n.material_override = m
		n.position = p[0] - Vector3(0, 2.2, 0)
		SliceGreat.stand(n, 1.0, 90.0)
		if p[2]: # it leans, and has lost some of itself
			n.rotation = Vector3(0.05, 0.2, 0.09)
		n.set_meta("top", p[0])
		n.set_meta("cracked", p[2])
		n.add_to_group("stone_figure")
		on.add_child(n)
		out.append(n)
	return out


static func raise(on: Node3D, lv: SliceLevel, p: Array) -> void:
	var more: Dictionary = p[5] if p.size() > 5 and p[5] is Dictionary else {}
	var c := cut(p[0], more)
	var y: float = more.get("y", lv.height_at(p[1], p[2])) + more.get("up", 0.0)
	var n := MeshInstance3D.new()
	n.mesh = c.great_mesh()
	n.material_override = stone(more.get("stone", KINDS[p[0]].stone), lv)
	n.position = Vector3(p[1], y, p[2])
	n.rotation.y = p[3]
	n.scale = Vector3.ONE * float(p[4])
	SliceGreat.stand(n, p[4], 140.0)
	on.add_child(n)
	figures(n, c, n.material_override)
	for q: Array in c.perches:
		var w := SliceWorld.Perch.new()
		w.top = n.transform * (q[0] as Vector3)
		w.foot = Vector3(w.top.x, y, w.top.z)
		w.wide = 0.4
		w.kind = "stone"
		if more.get("solid", true):
			lv.world.add_perch(w)
	if not more.get("solid", true):
		return
	for b in c.solids:
		var at: Vector2 = Vector2(p[1], p[2]) + Vector2(b[0], b[1]).rotated(-p[3]) * float(p[4])
		lv.world.add_box(at, Vector2(b[2], b[3]) * p[4], p[3], y + b[4] * p[4], y + b[5] * p[4])
