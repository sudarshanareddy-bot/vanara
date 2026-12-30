class_name SliceOrnatePieces
extends RefCounted
## The carved looks of the puzzle pieces (pieces.gd says how they play): plates, levers, mirrors, gates, blocks, basins.
## Every shape is cut once and kept.

static var _cut := {}


## One of the shapes below on a node, in a stone of SliceOrnate. own: it gets a material of its own, that can glow.
static func put(on: Node3D, what: String, stone: String, lv: SliceLevel, at := Vector3.ZERO, own := false) -> MeshInstance3D:
	if not _cut.has(what):
		var c := SliceCarver.new()
		c.gold = 1.0 if stone == "bronze" else 0.0
		SliceOrnatePieces.new().call("_" + what, c)
		_cut[what] = c.mesh()
	return _hang(on, _cut[what], stone, lv, at, own)


static func _hang(on: Node3D, mesh: Mesh, stone: String, lv: SliceLevel, at := Vector3.ZERO, own := false) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	var m := SliceOrnate.stone(stone, lv)
	n.material_override = m.duplicate() if own else m
	n.position = at
	n.set_meta("dressed", true)
	on.add_child(n)
	return n


func _plate_rim(c: SliceCarver) -> void:
	c.turned([[1.42, -0.2], [1.42, 0.05], [1.36, 0.08], [1.02, 0.09, "petals"]], 16)


func _plate(c: SliceCarver) -> void: # a lotus of bronze, its middle a wheel
	c.turned([[0.98, -0.14], [0.98, 0.04], [0.92, 0.07], [0.60, 0.10, "petals"], [0.56, 0.08], [0.30, 0.09, "diamonds"], [0.26, 0.12], [0.001, 0.13]], 16)


func _lever_foot(c: SliceCarver) -> void:
	c.ring([[0.16, -0.2], [0.16, 0.08], [0.02, 0.18, "petals"], [0.0, 0.20], [0.0, 0.42, "elephants"], [0.08, 0.44], [0.08, 0.50, "beads"], [0.0, 0.52]], 0.40, 0.40)
	c.slab(Vector3(0, 0.52, 0), 0.40, 0.40)


func _lever_arm(c: SliceCarver) -> void:
	c.turned([[0.13, -0.05], [0.13, 0.05], [0.07, 0.10], [0.055, 0.55], [0.09, 0.58], [0.09, 0.64], [0.055, 0.67], [0.05, 1.05], [0.11, 1.10, "petals"], [0.17, 1.20, "petals"], [0.17, 1.28], [0.10, 1.36], [0.03, 1.44], [0.001, 1.52]], 10)


func _mirror_foot(c: SliceCarver) -> void:
	c.turned([[0.80, -0.2], [0.80, 0.08], [0.72, 0.11], [0.52, 0.22, "petals"], [0.52, 0.26], [0.50, 0.44, "elephants"], [0.56, 0.47], [0.56, 0.52, "beads"], [0.42, 0.55]], 12)


func _mirror_stem(c: SliceCarver) -> void:
	c.turned([[0.36, 0.55], [0.30, 0.62, "petals"], [0.10, 0.70], [0.08, 0.80], [0.13, 0.84], [0.08, 0.88]], 10)


func _mirror_frame(c: SliceCarver) -> void: # a sun: a carved ring with flames round it. It looks along +z
	c.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO)
	c.turned([[0.80, 0.02], [0.82, 0.10], [0.86, 0.12, "beads"], [1.00, 0.10, "petals"], [1.03, 0.04], [1.03, -0.05], [0.95, -0.10], [0.001, -0.12, "diamonds"]], 32, Vector3.ZERO, 0.0, false)
	c.at = Transform3D.IDENTITY
	for i in 20:
		var a := TAU * i / 20.0
		var long := 0.34 if i % 2 == 0 else 0.22
		c.at = Transform3D(Basis(Vector3.BACK, -a), Vector3(sin(a), cos(a), 0) * 1.02)
		var tip := Vector3(0.03 * (1 if i % 4 < 2 else -1), long, 0.0)
		for s in [-1.0, 1.0]:
			var l := Vector3(-0.09, 0, 0)
			var r := Vector3(0.09, 0, 0)
			var m := Vector3(0, long * 0.35, 0.05 * s)
			if s > 0:
				c.face(l, m, tip, l)
				c.face(m, r, tip, m)
			else:
				c.face(m, l, tip, m)
				c.face(r, m, tip, r)


func _sun_foot(c: SliceCarver) -> void:
	c.turned([[0.78, -0.2], [0.78, 0.08], [0.70, 0.10], [0.50, 0.22, "petals"], [0.44, 0.26], [0.40, 0.62, "figures"], [0.48, 0.66, "beads"], [0.40, 0.70], [0.62, 0.90, "petals"], [0.58, 0.94], [0.2, 0.94]], 8)


func _sun_claws(c: SliceCarver) -> void:
	c.turned([[0.44, 0.93], [0.50, 1.00, "petals"], [0.30, 1.04]], 16, Vector3.ZERO, 0.0, false)
	for i in 6:
		c.at = Transform3D(Basis(Vector3.UP, TAU * i / 6.0), Vector3.ZERO)
		var line := [Vector2(0.40, 0.98), Vector2(0.52, 1.25), Vector2(0.50, 1.55), Vector2(0.36, 1.85), Vector2(0.30, 1.98)]
		for k in range(1, line.size()):
			var a: Vector2 = line[k - 1]
			var b: Vector2 = line[k]
			var wa := 0.085 * (1.0 - 0.22 * (k - 1))
			var wb := 0.085 * (1.0 - 0.22 * k)
			c.face(Vector3(wa, a.y, -a.x), Vector3(-wa, a.y, -a.x), Vector3(-wb, b.y, -b.x), Vector3(wb, b.y, -b.x))
			c.face(Vector3(-wa, a.y, -a.x + 0.05), Vector3(wa, a.y, -a.x + 0.05), Vector3(wb, b.y, -b.x + 0.05), Vector3(-wb, b.y, -b.x + 0.05))
			c.face(Vector3(-wa, a.y, -a.x), Vector3(-wa, a.y, -a.x + 0.05), Vector3(-wb, b.y, -b.x + 0.05), Vector3(-wb, b.y, -b.x))
			c.face(Vector3(wa, a.y, -a.x + 0.05), Vector3(wa, a.y, -a.x), Vector3(wb, b.y, -b.x), Vector3(wb, b.y, -b.x + 0.05))
	c.at = Transform3D.IDENTITY


func _bolt_foot(c: SliceCarver) -> void:
	c.ring([[0.42, -0.4], [0.42, 0.10], [0.36, 0.13], [0.16, 0.26, "petals"], [0.10, 0.30], [0.10, 0.52, "elephants"], [0.2, 0.55], [0.2, 0.62, "beads"], [0.0, 0.65]], 0.42, 0.42)
	c.slab(Vector3(0, 0.65, 0), 0.42, 0.42)


func _bolt_pillar(c: SliceCarver) -> void: # an old temple flagstaff: rings of bronze, a vajra on top
	c.turned([[0.36, 0.64], [0.40, 0.76, "petals"], [0.27, 0.82], [0.25, 1.40, "diamonds"], [0.33, 1.44], [0.33, 1.54, "beads"], [0.24, 1.58], [0.23, 2.15, "vine"], [0.31, 2.19], [0.31, 2.29, "beads"], [0.22, 2.33], [0.20, 2.85, "diamonds"], [0.36, 3.02, "petals"], [0.36, 3.08], [0.12, 3.14]], 14)
	for i in 4:
		c.at = Transform3D(Basis(Vector3.UP, TAU * i / 4.0), Vector3.ZERO)
		var line := [Vector2(0.08, 3.12), Vector2(0.27, 3.32), Vector2(0.28, 3.55), Vector2(0.05, 3.88)]
		for k in range(1, line.size()):
			var a: Vector2 = line[k - 1]
			var b: Vector2 = line[k]
			for s in [-1.0, 1.0]:
				var x: float = 0.045 * s
				if s < 0:
					c.face(Vector3(0, a.y, -a.x - 0.04), Vector3(x, a.y, -a.x + 0.05), Vector3(x, b.y, -b.x + 0.05), Vector3(0, b.y, -b.x - 0.04))
				else:
					c.face(Vector3(x, a.y, -a.x + 0.05), Vector3(0, a.y, -a.x - 0.04), Vector3(0, b.y, -b.x - 0.04), Vector3(x, b.y, -b.x + 0.05))
			c.face(Vector3(-0.045, a.y, -a.x + 0.05), Vector3(0.045, a.y, -a.x + 0.05), Vector3(0.045, b.y, -b.x + 0.05), Vector3(-0.045, b.y, -b.x + 0.05))
	c.at = Transform3D.IDENTITY
	c.turned([[0.05, 3.12], [0.05, 3.80], [0.001, 4.05]], 6, Vector3.ZERO, 0.0, false)


## A gate post for a gate `tall` metres high: dancers at its foot, vines, and above that as many fields as it needs.
static func post(on: Node3D, tall: float, lv: SliceLevel, at: Vector3) -> void:
	var key := "post%.2f" % tall
	if not _cut.has(key):
		var c := SliceCarver.new()
		var up := tall - 2.8
		var line := [[0.16, -0.6], [0.16, 0.20], [0.12, 0.24], [0.02, 0.38, "petals"], [0.0, 0.42], [0.0, 1.42, "figures"], [0.06, 1.46], [0.06, 1.54, "beads"], [0.0, 1.58], [0.0, 2.05, "vine"]]
		var y := 2.05
		while y + 1.6 < 2.05 + up:
			line += [[0.06, y + 0.04], [0.06, y + 0.12, "beads"], [0.0, y + 0.16], [0.0, y + 1.16, "figures" if int(y) % 2 == 0 else "vine"], [-0.05, y + 1.20], [-0.05, y + 1.58]]
			y += 1.6
		line += [[-0.05, 2.10 + up], [-0.05, 2.62 + up], [0.05, 2.70 + up, "diamonds"], [0.0, 2.74 + up], [0.20, 3.00 + up, "petals"], [0.20, 3.10 + up], [0.28, 3.16 + up], [0.24, 3.40 + up, "kudu"], [0.10, 3.44 + up]]
		c.ring(line, 0.35, 0.40)
		c.slab(Vector3(0, 3.44 + up, 0), 0.45, 0.50)
		SliceOrnate.kalasha(c, Vector3(0, 3.44 + up, 0), 0.7, 0.0)
		_cut[key] = c.mesh()
	_hang(on, _cut[key], "sandstone", lv, at)


## A pillar that comes out of the earth.
static func lift(on: Node3D, d: Dictionary, lv: SliceLevel) -> void:
	var key := "lift%.2f %.2f %.2f" % [d.wide, d.deep, d.high]
	if not _cut.has(key):
		var c := SliceCarver.new()
		var line := [[0.0, -d.high - 1.0]]
		var y: float = -d.high - 1.0
		while y < -1.4:
			var h := minf(1.0, -0.35 - y - 0.5)
			line += [[0.0, y + h, ["figures", "vine", "elephants"][int(absf(y)) % 3] if h > 0.6 else ""], [0.05, y + h + 0.02], [0.05, y + h + 0.12, "beads"], [0.0, y + h + 0.14]]
			y += h + 0.14
		line += [[0.0, -0.32], [0.16, -0.10, "petals"], [0.16, 0.24, "vine"], [0.10, 0.30]]
		c.ring(line, d.wide * 0.5, d.deep * 0.5)
		c.slab(Vector3(0, 0.30, 0), d.wide * 0.5 + 0.1, d.deep * 0.5 + 0.1, true)
		_cut[key] = c.mesh()
	_hang(on, _cut[key], "sandstone", lv)


func _basin(c: SliceCarver) -> void: # a lotus of stone, as wide as his arms reach: 1.96 m to its edge
	c.turned([[1.62, -0.3], [1.62, 0.10], [1.50, 0.14], [1.34, 0.18], [1.34, 0.24, "beads"], [1.46, 0.27], [1.92, 0.62, "petals"], [1.96, 0.66], [1.96, 0.88, "vine"], [1.90, 0.93], [1.58, 0.93]], 24, Vector3.ZERO, 0.0, false)
	var inside := [[1.58, 0.93], [1.50, 0.80], [1.40, 0.45], [1.0, 0.30], [0.35, 0.27]]
	for i in range(1, inside.size()):
		for s in 24:
			var a := TAU * s / 24.0
			var b := TAU * (s + 1) / 24.0
			var p: Array = inside[i - 1]
			var q: Array = inside[i]
			c.face(Vector3(cos(a) * q[0], q[1], sin(a) * q[0]), Vector3(cos(b) * q[0], q[1], sin(b) * q[0]), Vector3(cos(b) * p[0], p[1], sin(b) * p[0]), Vector3(cos(a) * p[0], p[1], sin(a) * p[0]), "", false, 0.62, 0.75)
	c.turned([[0.36, 0.26], [0.42, 0.34, "petals"], [0.16, 0.42]], 12) # a lotus on its floor


## A gate of heavy timber, studded and bound with bronze.
static func leaf(on: Node3D, wide: float, tall: float, lv: SliceLevel) -> void:
	var key := "leaf%.2f %.2f" % [wide, tall]
	if not _cut.has(key):
		var w := SliceCarver.new()
		var b := SliceCarver.new()
		b.gold = 1.0
		var n := maxi(2, roundi(wide / 0.42))
		for i in n + 1: # uprights, and between them the lattice
			w.box(Vector3(lerpf(-wide * 0.5 + 0.09, wide * 0.5 - 0.09, float(i) / n), 0, 0), Vector3(0.17, tall, 0.2))
		var bars := maxi(3, roundi(tall / 0.9))
		for q in bars + 1:
			var y := lerpf(0.02, tall - 0.22, float(q) / bars)
			w.box(Vector3(0, y, 0), Vector3(wide, 0.22, 0.26), "diamonds", false, true, true)
			for i in n + 1:
				var x := lerpf(-wide * 0.5 + 0.09, wide * 0.5 - 0.09, float(i) / n)
				for s in [-1.0, 1.0]:
					b.at = Transform3D(Basis(Vector3.RIGHT, PI / 2 * s), Vector3(x, y + 0.11, 0.13 * s))
					b.turned([[0.085, 0.0], [0.085, 0.03, "petals"], [0.045, 0.07], [0.001, 0.12]], 8, Vector3.ZERO, 0.0, false)
		_cut[key] = w.mesh()
		_cut[key + "b"] = b.mesh()
	_hang(on, _cut[key], "wood", lv)
	_hang(on, _cut[key + "b"], "bronze", lv)


## A door of one stone, a wheel cut in it on both sides.
static func great_stone(on: Node3D, wide: float, tall: float, lv: SliceLevel) -> void:
	var key := "stone%.2f %.2f" % [wide, tall]
	if not _cut.has(key):
		var c := SliceCarver.new()
		c.ring([[0.0, 0.0], [0.0, 0.42, "elephants"], [-0.03, 0.44], [-0.03, tall - 0.4], [0.0, tall - 0.38], [0.0, tall + 0.02, "vine"], [-0.04, tall + 0.1]], wide * 0.5, 0.21)
		c.slab(Vector3(0, tall + 0.1, 0), wide * 0.5, 0.2)
		var r := minf(tall * 0.33, wide * 0.42)
		for s in [-1.0, 1.0]:
			c.at = Transform3D(Basis(Vector3.RIGHT, PI / 2 * s), Vector3(0, tall * 0.5, 0.18 * s))
			c.turned([[r, 0.0], [r, 0.05], [r * 0.95, 0.08, "beads"], [r * 0.62, 0.09, "petals"], [r * 0.60, 0.05], [r * 0.30, 0.06, "diamonds"], [r * 0.28, 0.10], [0.001, 0.15, "petals"]], 24, Vector3.ZERO, 0.0, false)
		_cut[key] = c.mesh()
	_hang(on, _cut[key], "sandstone", lv)


## A block to stand on, of any size, that looks built and not cut out: foot, laid stones between flat pillars, a carved edge.
static func block(on: Node3D, d: Dictionary, low: float, lv: SliceLevel) -> MeshInstance3D:
	var h: float = d.up + d.high - low
	var key := "block%.2f %.2f %.2f %.2f" % [d.wide, d.deep, h, minf(d.up, 0.01)]
	if not _cut.has(key):
		var c := SliceCarver.new()
		var hx: float = d.wide * 0.5
		var hz: float = d.deep * 0.5
		var buried: float = 0.6 if d.up <= 0.0 else 0.0
		var free := h - buried
		var edge := clampf(free * 0.24, 0.10, 0.42)
		var foot := clampf(free * 0.18, 0.0, 0.55) if free > 0.9 else 0.0
		var line := [[0.0, 0.0]]
		if foot > 0.0:
			line = [[0.06, 0.0], [0.06, buried + foot * 0.4], [0.0, buried + foot, "petals"]]
		c.ring(line, hx, hz)
		var wall := free - foot - edge
		var y0 := buried + foot
		if wall > 1.3 and minf(d.wide, d.deep) > 0.5:
			for s in 4:
				c.at = Transform3D(Basis(Vector3.UP, PI / 2 * s), Vector3.ZERO)
				var x := hx if s % 2 == 0 else hz
				var z := hz if s % 2 == 0 else hx
				if x > 0.8:
					SliceOrnate.bays(c, -x, x, y0, wall, -z + 0.12, wall > 1.9)
				else:
					c.face(Vector3(x, y0, -z + 0.06), Vector3(-x, y0, -z + 0.06), Vector3(-x, y0 + wall, -z + 0.06), Vector3(x, y0 + wall, -z + 0.06), "", true)
			c.at = Transform3D.IDENTITY
		else:
			c.ring([[0.0, y0], [0.0, y0 + wall]], hx, hz, Vector3.ZERO, true)
		var band := "diamonds" if edge < 0.2 else "vine"
		c.ring([[-0.12 if wall > 1.3 else 0.0, y0 + wall], [0.03, y0 + wall + 0.02], [0.03, h - 0.07, band], [0.07, h - 0.06], [0.07, h], [0.0, h]], hx, hz)
		c.slab(Vector3(0, h, 0), hx, hz, true)
		if buried == 0.0:
			c.slab(Vector3.ZERO, hx, hz, false, true)
		_cut[key] = c.mesh()
	return _hang(on, _cut[key], d.get("stone", "sandstone"), lv, Vector3(0, low, 0))
