class_name SliceOrnateFronts
extends RefCounted
## The great fronts he climbs: gate tower, stepwell, rock-cut temple; and the stone figures that stand on them.
## Cut with SliceCarver, listed in SliceOrnate.KINDS (docs/MAKING-LEVELS.md, "Ornate buildings").

const FIGURES := ["guardian", "maiden", "vanara", "maiden2", "guardian2", "king"]


## A person in stone, h high, feet on `foot`, looking to -z (tools/look/statues.py).
static func figure(c: SliceCarver, who: String, foot: Vector3, h: float, turn := 0.0, g := 0.0) -> void:
	var hold := c.gold
	c.gold = g
	c.put(load("res://slice/assets/env/carved/statue_%s.obj" % who), Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * h), foot))
	c.gold = hold


## A figure on a small lotus foot under its stone parasol. The parasol's top is flat, 0.8 m wide: he can stand there.
static func canopied(c: SliceCarver, foot: Vector3, who: String, high := 2.15, g := 0.0) -> void:
	c.turned([[0.40, 0.0], [0.40, 0.06], [0.44, 0.16, "petals", g], [0.30, 0.18]], 12, foot)
	figure(c, who, foot + Vector3(0, 0.18, 0), high - 0.62)
	for s in [-1.0, 1.0]: # two thin posts carry it
		c.turned([[0.05, 0.0], [0.05, 0.2], [0.035, 0.24], [0.035, high - 0.5], [0.06, high - 0.42, "beads", g], [0.05, high - 0.3]], 6, foot + Vector3(s * 0.40, 0, 0.12), 0.0, false)
	parasol(c, foot + Vector3(0, high, 0), g)


static func parasol(c: SliceCarver, top: Vector3, g := 0.0) -> void:
	c.ring([[-0.12, -0.34], [0.06, -0.26, "petals", g], [0.10, -0.24], [0.10, -0.15, "beads", g], [0.02, -0.02, "kudu"], [0.0, 0.0]], 0.40, 0.40, top)
	c.slab(top + Vector3(0, -0.34, 0), 0.28, 0.28, false, true)
	c.slab(top, 0.40, 0.40)


## A lion that rears on its hind legs beside a pillar: chest, mane, raised paws, in plain planes.
static func lion(c: SliceCarver, foot: Vector3, h: float, g := 0.0) -> void:
	var hold := c.at
	c.at = c.at * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * h / 2.4), foot)
	c.box(Vector3(0, 0, 0), Vector3(0.62, 0.30, 0.95), "elephants")
	for s in [-1.0, 1.0]:
		_limb(c, Vector3(s * 0.17, 0.30, 0.18), Vector3(s * 0.20, 0.78, 0.02), 0.13, 0.17) # hind leg
		_limb(c, Vector3(s * 0.17, 0.33, -0.12), Vector3(s * 0.17, 0.30, 0.22), 0.09, 0.09)
		_limb(c, Vector3(s * 0.19, 1.42, 0.0), Vector3(s * 0.20, 1.30, -0.40), 0.12, 0.09) # raised paws
		_limb(c, Vector3(s * 0.20, 1.30, -0.40), Vector3(s * 0.18, 1.58, -0.52), 0.09, 0.10)
		_limb(c, Vector3(s * 0.15, 2.02, 0.0), Vector3(s * 0.22, 2.22, 0.05), 0.08, 0.02) # ears
	_limb(c, Vector3(0, 0.70, 0.06), Vector3(0, 1.45, 0.02), 0.27, 0.33)
	c.turned([[0.30, 1.36], [0.44, 1.50, "petals", g], [0.46, 1.66, "petals", g], [0.40, 1.92, "petals", g], [0.20, 2.10]], 10, Vector3(0, 0, 0.02))
	c.box(Vector3(0, 1.62, -0.34), Vector3(0.34, 0.40, 0.30)) # the face, a brow and a muzzle
	c.box(Vector3(0, 1.62, -0.54), Vector3(0.24, 0.10, 0.20))
	c.box(Vector3(0, 1.76, -0.54), Vector3(0.25, 0.12, 0.22))
	_limb(c, Vector3(0, 0.55, 0.32), Vector3(0, 1.5, 0.44), 0.05, 0.07)
	c.at = hold


static func _limb(c: SliceCarver, a: Vector3, b: Vector3, ra: float, rb: float) -> void:
	var hold := c.at
	var up := (b - a).normalized()
	var side := up.cross(Vector3.BACK if absf(up.z) < 0.9 else Vector3.UP).normalized()
	c.at = c.at * Transform3D(Basis(side, up, side.cross(up)), a)
	var l := a.distance_to(b)
	c.turned([[ra * 0.8, 0.0], [ra, l * 0.2], [rb, l * 0.85], [rb * 0.7, l]], 7, Vector3.ZERO)
	c.at = hold


# ------------------------------------------------------------------ the gate tower
## Seen from the front it is a ladder of storeys: all ledges lie under one line (z = 0), every one with a gap, left and right
## in turn. Storeys are 3 m high above the door storey; each is 1 m narrower on either side. Statues under parasols between.
static func tower_front(c: SliceCarver, o: Dictionary, g: float) -> void:
	const DEEP := 1.0 # the ledges reach from -1 to the wall
	var wall := 1.0
	var hw: float = o.wide * 0.5
	var door: float = o.door
	var n: int = o.floors
	var back := 7.0
	# the foot, with the way through in the middle
	for s in [-1.0, 1.0]:
		var x0: float = 2.1 if s > 0 else -hw
		var x1: float = hw if s > 0 else -2.1
		var mid := Vector3((x0 + x1) * 0.5, 0, (wall + back) * 0.5)
		var half := (x1 - x0) * 0.5
		c.ring(SliceOrnate._foot(0.55, 0.35, g), half, (back - wall) * 0.5, mid)
		c.slab(mid + Vector3(0, 0.55, 0), half + 0.2, (back - wall) * 0.5 + 0.2)
		c.ring([[0, 0.55], [0, door - 0.2]], half, (back - wall) * 0.5, mid, true, [1, 2, 3])
		SliceOrnate.bays(c, x0, x1, 0.55, 2.0, wall, true, g)
		c.solid(mid.x, mid.z, half, (back - wall) * 0.5, -0.5, door)
		# a porch roof at half height, wide enough to stand on
		_ledge(c, x0 + (0.9 if s > 0 else 0.0), x1 - (0.9 if s < 0 else 0.0), 3.0, -DEEP, wall, g)
		SliceOrnate.bays(c, x0, x1, 3.0, door - 3.0 - 0.45, wall, true, g)
		c.strip([[0.0, door - 0.45], [0.0, door - 0.3, "dentils", g], [0.1, door - 0.28], [0.1, door - 0.1, "petals"], [0.0, door]], x0, x1, Vector3(0, 0, wall))
		for x in [s * 3.3, s * (hw - 0.35)]: # it rests on pillars at the back, where they are not in his way
			SliceOrnate.pillar(c, Vector3(x, 0, wall - 0.35), 2.55, 0.24, g)
		var guard := Vector3(s * 2.75, 0, 0.55)
		c.box(guard, Vector3(0.95, 0.55, 0.8), "elephants")
		figure(c, "guardian" if s > 0 else "guardian2", guard + Vector3(0, 0.55, 0), 2.5)
	# the lintel, arch and dark of the way through
	c.box(Vector3(0, door - 1.35, (wall + back) * 0.5), Vector3(4.3, 1.35, back - wall), "", true, false, true)
	c.strip([[0.02, door - 1.55], [0.16, door - 1.45], [0.16, door - 1.25, "beads", g], [0.10, door - 1.2], [0.10, door - 0.55, "figures"], [0.2, door - 0.5]], -2.1, 2.1, Vector3(0, 0, wall))
	for s in [-1.0, 1.0]:
		SliceOrnate.pilaster(c, Vector3(s * 1.95, 0, wall), door - 1.5, 0.42, g)
		_limb(c, Vector3(s * 1.75, door - 2.1, wall - 0.1), Vector3(s * 0.9, door - 1.5, wall - 0.25), 0.12, 0.18)
	c.solid(0, (wall + back) * 0.5, 2.2, (back - wall) * 0.5, door - 1.35, door)
	# the storeys
	for f in n + 1:
		var y := door + 3.0 * f
		var w := hw - f
		var side := 1.0 if f % 2 == 0 else -1.0
		var top := f == n
		if o.gaps and not top:
			var far := side * (w - 0.8)
			var near := side * (w - 3.4)
			_ledge(c, -w, minf(far, near), y, -DEEP, wall, g)
			_ledge(c, maxf(far, near), w, y, -DEEP, wall, g)
		else:
			_ledge(c, -w, w, y, -DEEP, wall, g)
		var b := back - 0.35 * f
		c.solid(0, (wall + b) * 0.5, w - 0.4, (b - wall) * 0.5, y - 0.5, y + (0.0 if top else 3.0))
		c.slab(Vector3(0, y, (wall + b) * 0.5), w + 0.2, (b - wall) * 0.5 + 0.2, true)
		if top:
			SliceOrnate.shala(c, Vector3(0, y, wall + (b - wall) * 0.5), w * 1.7, (b - wall) * 0.85, 3.8, g)
			c.solid(0, (wall + b) * 0.5, w * 0.85, (b - wall) * 0.425, y, y + 3.2) # nobody walks into the vault
			for s in [-1.0, 1.0]:
				lion(c, Vector3(s * (w - 0.35), y, wall + 0.4), 1.7, g)
			continue
		var wh := 2.52
		SliceOrnate.bays(c, -w + 0.4, w - 0.4, y, wh, wall, false, g)
		c.strip([[0.0, wh], [0.0, wh + 0.16, "dentils", g], [0.12, wh + 0.18], [0.12, wh + 0.40, "petals"], [0.0, 3.0]], -w + 0.4, w - 0.4, Vector3(0, y, wall))
		c.ring([[0, 0], [0, wh]], w - 0.4, (b - wall) * 0.5, Vector3(0, y, (wall + b) * 0.5), true, [1, 2, 3])
		# a window with a lattice in the middle, small shrines beside it
		_window(c, Vector3(0, y + 0.45, wall), 1.3, 1.5, g)
		var m := maxi(1, int((w - 1.6) / 1.9))
		for s in [-1.0, 1.0]:
			for i in m:
				var x: float = s * (1.75 + i * 1.9)
				if absf(x) < w - 0.9:
					SliceOrnate.niche(c, Vector3(x, y + 0.5, wall), 1.0, 1.25, g)
		# statues under parasols, on the way from this ledge to the next: one in line with every gap
		var next := -side * (w - 1.0 - 2.1)
		var spots: Array[float] = [next, side * (w - 5.0) if w > 5.5 else -next * 0.35]
		if w > 6.5:
			spots.append(0.9 * side)
		for i in spots.size():
			var x: float = spots[i]
			if absf(x) < 0.5:
				x = 0.95 * side
			c.perches.append([Vector3(x, y + 2.2, 0.35), FIGURES[(f * 2 + i) % FIGURES.size()], i == 1])


## Where he walks: a slab from x0 to x1 with its carved edge, its top at y. Open on the line he climbs.
static func _ledge(c: SliceCarver, x0: float, x1: float, y: float, z0: float, z1: float, g := 0.0) -> void:
	var half := (x1 - x0) * 0.5
	if half < 0.05:
		return
	var mid := Vector3((x0 + x1) * 0.5, y, (z0 + z1) * 0.5)
	var d := (z1 - z0) * 0.5
	c.ring([[-0.45, -0.62], [-0.40, -0.50, "vine"], [-0.22, -0.46], [-0.22, -0.38, "dentils", g], [0.0, -0.34], [0.0, -0.27, "beads", g], [-0.03, -0.05, "kudu"], [-0.03, 0.0]], half, d, mid, false, [0, 1, 3])
	c.slab(mid, half - 0.03, d - 0.03, true)
	c.slab(mid + Vector3(0, -0.46, 0), half - 0.22, d - 0.22, false, true)
	c.solid(mid.x, mid.z, half, d, y - 0.45, y)


static func _window(c: SliceCarver, foot: Vector3, w: float, h: float, g := 0.0) -> void:
	var x := w * 0.5
	c.face(foot + Vector3(x, 0, -0.03), foot + Vector3(-x, 0, -0.03), foot + Vector3(-x, h, -0.03), foot + Vector3(x, h, -0.03), "", false, 0.18, 0.18)
	var rows := maxi(1, roundi(h / 0.42))
	for i in rows:
		c.face(foot + Vector3(x, h * i / rows, -0.10), foot + Vector3(-x, h * i / rows, -0.10), foot + Vector3(-x, h * (i + 1) / rows, -0.10), foot + Vector3(x, h * (i + 1) / rows, -0.10), "jali")
	for s in [-1.0, 1.0]:
		SliceOrnate.pilaster(c, foot + Vector3(s * (x + 0.1), -0.05, 0), h + 0.1, 0.2, g)
	c.strip([[0.05, -0.24], [0.30, -0.10], [0.30, 0.0, "beads", g], [0.0, 0.0]], foot.x - x - 0.25, foot.x + x + 0.25, Vector3(0, foot.y, foot.z))
	c.strip([[0.10, h], [0.42, h + 0.05], [0.40, h + 0.12, "beads", g], [0.24, h + 0.30, "petals"], [0.0, h + 0.42, "kudu"]], foot.x - x - 0.25, foot.x + x + 0.25, Vector3(0, foot.y, foot.z))


# ------------------------------------------------------------------ the stepwell
## A well as deep as a tower, cut open towards the one who looks: floor 0 is the basin (y = 0), 3.2 m between the floors,
## the last is the court. Ledges left and right, a shaft in the middle, a wall of niches behind, nothing in the front plane.
## missing: ledges that have fallen, as [floor, -1 left or 1 right].
static func stepwell(c: SliceCarver, o: Dictionary, g: float) -> void:
	const H := 3.2
	var hw: float = o.wide * 0.5
	var sh: float = o.shaft * 0.5
	var d: float = o.deep * 0.5
	var n: int = o.floors
	var gone: Array = o.missing
	# the wall behind, storey by storey, set back a little in the shaft
	for f in n:
		var y := H * f
		for s in [-1.0, 1.0]:
			var x0: float = sh if s > 0 else -hw
			var x1: float = hw if s > 0 else -sh
			SliceOrnate.bays(c, x0, x1, y, H - 0.5, d, true, g)
			c.strip(SliceOrnate._eaves(0.5, 0.35, g), x0, x1, Vector3(0, y + H - 0.5, d))
			for i in 3: # pillars with rearing lions before the wall
				var x: float = s * (sh + 0.5 + i * (hw - sh - 1.0) / 2.0)
				if f == 0 or not _fallen(gone, f, s):
					SliceOrnate.pillar(c, Vector3(x, y, d - 0.75), H - 0.5, 0.26, g)
					lion(c, Vector3(x, y, d - 1.25), 1.9, g)
			# small lamps in their hollows between the pillars
			for i in 2:
				c.lamps.append(Vector3(s * (sh + 0.5 + (i + 0.5) * (hw - sh - 1.0) / 2.0), y + 1.0, d - 0.25))
		SliceOrnate.bays(c, -sh, sh, y, H - 0.5, d + 0.8, false, g)
		SliceOrnate.niche(c, Vector3(0, y + 0.45, d + 0.8), 1.5, 1.85, g)
		for s in [-1.0, 1.0]:
			SliceOrnate.niche(c, Vector3(s * 1.95, y + 0.7, d + 0.8), 1.0, 1.3, g)
			c.box(Vector3(s * (sh + 0.0), y, d + 0.4), Vector3(0.5, H, 0.9), "", true, false)
		c.strip(SliceOrnate._eaves(0.5, 0.6, g), -sh, sh, Vector3(0, y + H - 0.5, d + 0.8))
	# the two side walls
	for s in [-1.0, 1.0]:
		var hold := c.at
		c.at = c.at * Transform3D(Basis(Vector3.UP, s * PI / 2), Vector3(s * hw, 0, 0))
		for f in n:
			SliceOrnate.bays(c, -d, d, H * f, H, 0.0, f > 0, g)
		c.at = hold
	# the ledges
	for f in range(1, n):
		for s in [-1.0, 1.0]:
			if _fallen(gone, f, s):
				_rubble(c, Vector3(s * (sh + hw) * 0.5, H * _under(gone, f, s), 0), hw - sh, d, f)
				for q in [-1.0, 1.0]: # what is left of it sticks out of the walls
					c.box(Vector3(s * hw - s * 0.35, H * f - 0.5, q * d * 0.45), Vector3(0.7 + 0.3 * q, 0.5, d * 0.7), "", true, true, true)
			else:
				_ledge_deep(c, sh if s > 0 else -hw, hw if s > 0 else -sh, H * f, -d, d, s, g)
	# the bottom, and the rim of the court
	c.slab(Vector3(0, 0.0, 0.4), hw, d + 0.4, true)
	for s in [-1.0, 1.0]:
		c.box(Vector3(s * (hw + 1.0), H * n - 0.5, 0), Vector3(2.0, 0.5, d * 2.0), "geese", true)
	c.box(Vector3(0, H * n - 0.5, d + 1.8), Vector3(hw * 2.0 + 4.0, 0.5, 2.4), "geese", true)
	if o.crown: # over the shaft, up in the court, a gate of two pillars; a domed pavilion on either side
		for s in [-1.0, 1.0]:
			SliceOrnate.pillar(c, Vector3(s * (sh + 0.5), H * n, d + 1.6), 5.0, 0.42, g)
			SliceOrnate.kuta(c, Vector3(s * (hw - 1.6), H * n, d + 1.8), 2.2, 3.6, g)
		c.box(Vector3(0, H * n + 5.0, d + 1.6), Vector3(sh * 2.0 + 2.6, 0.55, 0.9), "figures", false, true, true)
		SliceOrnate.shala(c, Vector3(0, H * n + 5.55, d + 1.6), sh * 2.0 + 1.4, 1.0, 1.7, g)
	for m: Array in o.spouts: # a lion's head that spits water: [floor, side]
		var at := Vector3(m[1] * (sh + (hw - sh) * 0.5), H * m[0] + 1.1, d)
		_spout(c, at, g)
		c.mouths.append(at + Vector3(0, 0, -0.95))


static func _fallen(gone: Array, f: int, s: float) -> bool:
	for q: Array in gone:
		if int(q[0]) == f and signf(q[1]) == s:
			return true
	return false


static func _under(gone: Array, f: int, s: float) -> int:
	var k := f - 1
	while k > 0 and _fallen(gone, k, s):
		k -= 1
	return k


static func _ledge_deep(c: SliceCarver, x0: float, x1: float, y: float, z0: float, z1: float, s: float, g: float) -> void:
	var half := (x1 - x0) * 0.5
	var mid := Vector3((x0 + x1) * 0.5, y, (z0 + z1) * 0.5)
	var d := (z1 - z0) * 0.5
	c.ring([[-0.06, -0.50], [-0.06, -0.40, "dentils", g], [0.0, -0.38], [0.0, -0.30, "beads", g], [0.0, -0.06, "geese"], [0.0, 0.0]], half, d, mid, false, [0, 3 if s > 0 else 1])
	c.slab(mid, half, d, true)
	c.slab(mid + Vector3(0, -0.5, 0), half - 0.06, d - 0.06, true, true)
	c.solid(mid.x, mid.z, half, d, y - 0.5, y)
	for i in 4: # beams under it
		var x := x0 + (x1 - x0) * (i + 0.5) / 4.0
		c.box(Vector3(x, y - 0.72, mid.z + 0.6), Vector3(0.3, 0.24, d * 2.0 - 1.4), "", false, false, true)


static func _rubble(c: SliceCarver, mid: Vector3, wide: float, d: float, seed_: int) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 77 + seed_
	for i in 11:
		var hold := c.at
		var k := r.randf_range(0.5, 1.25)
		var p := mid + Vector3(r.randf_range(-0.42, 0.42) * wide, -0.12, r.randf_range(0.15, 0.75) * d)
		c.at = c.at * Transform3D(Basis.from_euler(Vector3(r.randf_range(-0.35, 0.35), r.randf() * TAU, r.randf_range(-0.35, 0.35))), p)
		c.box(Vector3.ZERO, Vector3(k * 1.3, k * 0.45, k * 0.8), ["", "", "geese", "diamonds"][i % 4], true, true)
		c.at = hold


static func _spout(c: SliceCarver, at: Vector3, g: float) -> void:
	c.turned([[0.62, -0.02], [0.66, 0.0]], 10, at) # nothing below: the boss it grows out of is the wall's
	c.box(at + Vector3(0, -0.45, -0.25), Vector3(1.1, 1.0, 0.5), "petals")
	c.box(at + Vector3(0, -0.26, -0.62), Vector3(0.66, 0.66, 0.5))
	c.box(at + Vector3(0, 0.02, -0.92), Vector3(0.42, 0.16, 0.30)) # muzzle
	c.box(at + Vector3(0, -0.20, -0.86), Vector3(0.36, 0.09, 0.22)) # jaw
	for s in [-1.0, 1.0]:
		_limb(c, at + Vector3(s * 0.24, 0.32, -0.6), at + Vector3(s * 0.36, 0.60, -0.55), 0.11, 0.03)
		c.turned([[0.01, 0.0], [0.07, 0.02, "", g], [0.06, 0.08, "", g], [0.01, 0.10, "", g]], 6, at + Vector3(s * 0.16, 0.16, -0.86))


# ------------------------------------------------------------------ the temple in the cliff
## Cut into the living rock: a door between pillars, a great horseshoe window over it, rows of figures. The cliff stands behind
## (+z); the way in is `door` wide and high and 3 m deep, what comes after is the level's.
static func rock_front(c: SliceCarver, o: Dictionary, g: float) -> void:
	var hw: float = o.wide * 0.5
	var h: float = o.high
	var dw: float = o.door[0] * 0.5
	var dh: float = o.door[1]
	const IN := 3.0
	for s in [-1.0, 1.0]:
		var x0: float = dw if s > 0 else -hw
		var x1: float = hw if s > 0 else -dw
		SliceOrnate.bays(c, x0, x1, 0.0, dh, 0.0, true, g)
		c.strip(SliceOrnate._foot(0.5, 0.3, g), x0 + (0.5 if s > 0 else 0.0), x1 - (0.5 if s < 0 else 0.0))
		c.solid((x0 + x1) * 0.5, IN * 0.5, (x1 - x0) * 0.5, IN * 0.5, -0.5, h)
		for i in 2: # the porch
			SliceOrnate.pillar(c, Vector3(s * (dw + 0.7 + i * (hw - dw - 1.4)), 0, -1.7), dh - 0.3, 0.42, g)
			c.solid(s * (dw + 0.7 + i * (hw - dw - 1.4)), -1.7, 0.45, 0.45, -0.5, dh)
		var jamb := [Vector3(s * dw, 0, 0), Vector3(s * dw, 0, IN), Vector3(s * dw, dh, IN), Vector3(s * dw, dh, 0)]
		if s < 0:
			c.face(jamb[0], jamb[1], jamb[2], jamb[3], "", true, 0.8, 0.8)
		else:
			c.face(jamb[1], jamb[0], jamb[3], jamb[2], "", true, 0.8, 0.8)
		SliceOrnate.pilaster(c, Vector3(s * (dw + 0.2), 0, 0), dh, 0.4, g)
		figure(c, "guardian" if s > 0 else "guardian2", Vector3(s * (dw + 2.3), 0.5, -0.55), 2.6)
	c.slab(Vector3(0, dh, IN * 0.5), dw, IN * 0.5, true, true)
	c.solid(0, IN * 0.5, dw, IN * 0.5, dh, h)
	# the porch roof: he can stand on it
	var brow := SliceOrnate._brow(0.7, 0.7, g)
	c.ring([[0, -0.32], [0, 0.0, "vine"]], hw, 1.15, Vector3(0, dh, -1.05), false, [0, 1, 3])
	c.slab(Vector3(0, dh - 0.32, -1.05), hw, 1.15, false, true)
	c.ring(brow, hw, 1.15, Vector3(0, dh, -1.05), false, [0, 1, 3])
	c.slab(Vector3(0, dh + 0.7, -1.05), hw + 0.4, 1.55, true)
	c.solid(0, -1.05, hw + 0.4, 1.55, dh + 0.1, dh + 0.7)
	# the upper front with its window
	var y := dh + 0.7
	var r := minf((h - y) * 0.40, 2.2)
	for s in [-1.0, 1.0]:
		SliceOrnate.bays(c, r * 1.35 if s > 0 else -hw, hw if s > 0 else -r * 1.35, y, h - y - 0.6, 0.0, true, g)
	c.face(Vector3(r * 1.35, y, 0.0), Vector3(-r * 1.35, y, 0.0), Vector3(-r * 1.35, h - 0.6, 0.0), Vector3(r * 1.35, h - 0.6, 0.0), "", true)
	horseshoe(c, Vector3(0, y + 0.25, 0), r, g)
	c.strip(SliceOrnate._eaves(0.6, 0.6, g), -hw, hw, Vector3(0, h - 0.6, 0))
	c.slab(Vector3(0, h, 1.2), hw, 1.8, true)


## The horseshoe window of the cave temples: r half its width; ribs inside, a lattice, a carved band round it, a leaf on top.
static func horseshoe(c: SliceCarver, foot: Vector3, r: float, g := 0.0) -> void:
	var mid := foot + Vector3(0, r * 0.85, 0)
	var n := 18
	var from := -deg_to_rad(42.0)
	var ring_ := [[1.0, -0.02], [1.0, 0.34], [1.10, 0.36], [1.12, 0.40], [1.34, 0.34], [1.36, 0.0]] # radius, how far out
	var bands := ["", "", "beads", "petals", ""]
	for i in n:
		var a := from + (PI - 2.0 * from) * i / n
		var b := from + (PI - 2.0 * from) * (i + 1) / n
		var da := Vector3(cos(a), sin(a), 0)
		var db := Vector3(cos(b), sin(b), 0)
		for k in range(1, ring_.size()):
			var p: Array = ring_[k - 1]
			var q: Array = ring_[k]
			c.face(mid + da * r * p[0] - Vector3(0, 0, p[1]), mid + db * r * p[0] - Vector3(0, 0, p[1]), mid + db * r * q[0] - Vector3(0, 0, q[1]), mid + da * r * q[0] - Vector3(0, 0, q[1]),
				bands[k - 1], false, 0.6 if k == 1 else 1.0, 1.0, Vector2.INF, g if k == 3 else 0.0)
		c.face(mid + db * r + Vector3(0, 0, -0.03), mid + da * r + Vector3(0, 0, -0.03), mid + Vector3(0, 0, -0.03), mid + Vector3(0, 0, -0.03), "", false, 0.15, 0.25)
	for i in 7: # wooden ribs, in stone
		var x := (i - 3) / 3.0 * 0.78
		var up := sqrt(1.0 - x * x)
		c.box(mid + Vector3(x * r, -minf(up, 0.67) * r, -0.14), Vector3(0.09, (up + minf(up, 0.67)) * r, 0.14), "", false, false)
	for v in [-0.25, 0.25]:
		c.box(mid + Vector3(0, v * r, -0.16), Vector3(sqrt(1.0 - v * v) * 2.0 * r, 0.12, 0.1), "beads", false, true, true)
	c.box(foot + Vector3(0, -0.02, -0.2), Vector3(r * 2.3, 0.24, 0.5), "geese")
	SliceOrnate.kalasha(c, mid + Vector3(0, r * 1.30, -0.17), r * 0.42, g)
	for s in [-1.0, 1.0]:
		c.turned([[0.01, 0.0], [r * 0.20, r * 0.05], [r * 0.24, r * 0.18, "petals"], [r * 0.10, r * 0.32], [0.01, r * 0.36]], 10, mid + Vector3(s * r * 1.02, -r * 0.93, -0.17))


# ------------------------------------------------------------------ smaller things
## A stone figure on a plinth; the parasol over it can be stood on (o.high is where his soles are).
static func statue(c: SliceCarver, o: Dictionary, g: float) -> void:
	var h: float = o.high
	var foot := h * 0.30
	c.ring(SliceOrnate._foot(foot, 0.22, g), 0.62, 0.62)
	c.slab(Vector3(0, foot, 0), 0.75, 0.75)
	c.solid(0, 0, 0.75, 0.75, -0.5, foot)
	canopied(c, Vector3(0, foot, 0), o.who, h - foot, g)
	for s in [-1.0, 1.0]: # the posts
		c.solid(s * 0.40, 0.12, 0.05, 0.05, foot, h - 0.3)
	c.solid(0, 0, 0.45, 0.45, h - 0.3, h)
	c.perches.append([Vector3(0, h, 0), "", false])


## Closed or open, as wide as you like: the lotus the sun and the moon play with.
static func lotus(c: SliceCarver, wide: float, open: float, g := 0.0) -> void:
	var r := wide * 0.5
	c.turned([[r * 0.30, 0.0], [r * 0.42, r * 0.06], [r * 0.40, r * 0.12, "beads", g], [r * 0.24, r * 0.2]], 16)
	c.turned([[r * 0.24, r * 0.2], [r * 0.34, r * 0.34], [r * 0.32, r * 0.42, "beads", g], [0.02, r * 0.45, "", g]], 16) # the seed head
	for row in 3:
		var lean := lerpf(0.10 + row * 0.05, 1.18 - row * 0.36, open) # how far a petal leans out
		var long := r * lerpf(1.25 - row * 0.05, 0.98 - row * 0.12, open)
		for i in 10:
			_petal(c, TAU * (i + 0.5 * (row % 2)) / 10.0, r * (0.26 - row * 0.03), r * (0.14 + row * 0.05), long, lean, r * lerpf(0.42, 0.34, open), g, 1.0 - open)


static func _petal(c: SliceCarver, a: float, out: float, up: float, long: float, lean: float, wide: float, g: float, closed := 0.0) -> void:
	var hold := c.at
	c.at = c.at * Transform3D(Basis(Vector3.UP, a), Vector3.ZERO)
	var last := [Vector3(0, up, -out), 0.12]
	var dir := lean + 0.55
	var p := Vector3(0, up, -out)
	for i in 5:
		var k := (i + 1) / 5.0
		dir = lean + 0.55 - 0.95 * k * (0.6 + 0.4 * (1.0 - lean)) - closed * k * 0.75 # it cups inward towards its tip
		p += Vector3(0, cos(dir), -sin(dir)) * long / 5.0
		var w: float = [0.72, 1.0, 0.92, 0.58, 0.02][i]
		var l0: Vector3 = last[0]
		var w0: float = last[1]
		var hollow := Vector3(0, 0.10, 0.14) * wide
		for s in [-1.0, 1.0]:
			var e0 := l0 + Vector3(s * w0 * wide * 0.5, 0, 0) + hollow * w0
			var e1 := p + Vector3(s * w * wide * 0.5, 0, 0) + hollow * w
			var gilt := g if i == 4 else 0.0
			if s > 0: # outside, then inside
				c.face(e0, l0, p, e1, "", false, 0.75, 1.0, Vector2.INF, gilt)
				c.face(l0, e0, e1, p, "", false, 0.7, 1.0, Vector2.INF, gilt)
			else:
				c.face(l0, e0, e1, p, "", false, 0.75, 1.0, Vector2.INF, gilt)
				c.face(e0, l0, p, e1, "", false, 0.7, 1.0, Vector2.INF, gilt)
		last = [p, w]
	c.at = hold
