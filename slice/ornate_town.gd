class_name SliceOrnateTown
extends RefCounted
## Town and palace in carved stone: houses with hanging balconies, a palace front, river steps, a domed pavilion, stairs, rails.
## Cut with SliceCarver, listed in SliceOrnate.KINDS (docs/MAKING-LEVELS.md, "Ornate buildings"). Places for small
## lamps (c.lamps) lie on every parapet, balcony and step.


## One wall of a house, in its own frame: from -x to x, h high, towards -z.
static func _side(c: SliceCarver, turn: float, mid: Vector3, work: Callable) -> void:
	var hold := c.at
	c.at = c.at * Transform3D(Basis(Vector3.UP, turn), mid)
	work.call()
	c.at = hold


## A balcony that hangs from the wall on brackets: three arched openings, a lattice below, a curved roof with a point.
static func balcony(c: SliceCarver, foot: Vector3, w: float, h: float, g := 0.0) -> void:
	var x := w * 0.5
	const OUT := 0.95
	var mid := foot + Vector3(0, 0, -OUT * 0.5)
	for s in [-1.0, 0.0, 1.0]: # brackets, each ending in a bud
		var at := foot + Vector3(s * (x - 0.18), 0, 0)
		c.strip([[0.10, -0.85], [0.26, -0.72, "petals", g], [0.42, -0.48], [OUT - 0.05, -0.22, "vine"], [OUT - 0.05, 0.0]], at.x - 0.12, at.x + 0.12, Vector3(0, foot.y, foot.z))
		for q in [-1.0, 1.0]:
			var a := at + Vector3(q * 0.12, 0, 0)
			var pts := [a + Vector3(0, -0.85, 0), a + Vector3(0, -0.85, -0.10), a + Vector3(0, -0.48, -0.42), a + Vector3(0, -0.22, -OUT + 0.05), a + Vector3(0, 0, -OUT + 0.05), a]
			for i in range(1, 5):
				if q > 0:
					c.face(pts[0], pts[i], pts[i + 1], pts[0], "", false, 0.8, 0.8)
				else:
					c.face(pts[i], pts[0], pts[0], pts[i + 1], "", false, 0.8, 0.8)
	c.ring([[0.02, -0.02], [0.08, 0.02, "beads", g], [0.08, 0.10], [0.0, 0.12], [0.0, 0.80, "jali"], [0.06, 0.82], [0.06, 0.92, "diamonds", g], [0.0, 0.94]], x, OUT * 0.5, mid, false, [0, 1, 3])
	c.slab(mid + Vector3(0, -0.02, 0), x, OUT * 0.5, false, true)
	c.slab(mid + Vector3(0, 0.94, 0), x + 0.04, OUT * 0.5 + 0.04)
	var top := h - 0.65
	c.face(foot + Vector3(x, 0.94, -0.02), foot + Vector3(-x, 0.94, -0.02), foot + Vector3(-x, top, -0.02), foot + Vector3(x, top, -0.02), "", false, 0.20, 0.16) # the dark room behind
	for i in 4:
		c.turned([[0.075, 0.94], [0.075, 1.02], [0.05, 1.05], [0.05, top - 0.3], [0.09, top - 0.22, "petals", g], [0.09, top - 0.12]], 8, foot + Vector3((i / 3.0 * 2.0 - 1.0) * (x - 0.08), 0, -OUT + 0.08), 0.0, false)
	for i in 3: # the arches between them
		var w3 := (w - 0.16) / 3.0
		var m := foot + Vector3((i - 1) * w3, 0, -OUT + 0.03)
		for k in 6:
			var a := PI * k / 6.0
			var b := PI * (k + 1) / 6.0
			var pa := m + Vector3(cos(a) * w3 * 0.42, top - 0.42 + sin(a) * 0.36, 0)
			var pb := m + Vector3(cos(b) * w3 * 0.42, top - 0.42 + sin(b) * 0.36, 0)
			c.face(pa, pb, Vector3(pb.x, top, pb.z), Vector3(pa.x, top, pa.z), "", false, 0.75, 1.0)
	c.ring([[0.0, top - 0.02], [0.0, top + 0.08, "beads", g], [0.34, top + 0.02], [0.34, top + 0.07], [0.20, top + 0.24, "petals"], [0.0, top + 0.42, "vine"], [-0.22, top + 0.56], [-0.36, top + 0.62]], x, OUT * 0.5, mid, false, [0, 1, 3])
	c.slab(mid + Vector3(0, top - 0.02, 0), x + 0.3, OUT * 0.5 + 0.3, false, true)
	c.slab(mid + Vector3(0, top + 0.62, 0), x - 0.34, 0.14)
	for s in [-0.5, 0.5]:
		SliceOrnate.kalasha(c, mid + Vector3(s * w * 0.6, top + 0.58, 0), 0.42, maxf(g, 0.6))
	for s in [-0.33, 0.0, 0.33]:
		c.lamps.append(foot + Vector3(s * w, 0.95, -OUT + 0.02))


static func door(c: SliceCarver, foot: Vector3, w: float, h: float, g := 0.0) -> void:
	var x := w * 0.5
	c.face(foot + Vector3(x, 0, -0.02), foot + Vector3(-x, 0, -0.02), foot + Vector3(-x, h, -0.02), foot + Vector3(x, h, -0.02), "", false, 0.22, 0.14)
	var hold := c.paint
	for s in [-1.0, 1.0]: # its two leaves stand half open
		c.box(foot + Vector3(s * (x - 0.12), 0, -0.26), Vector3(0.08, h - 0.05, 0.5), "", false, false)
	c.paint = hold
	c.strip([[0.10, h], [0.14, h + 0.05], [0.14, h + 0.20, "vine", g], [0.36, h + 0.26], [0.36, h + 0.32, "beads", g], [0.22, h + 0.55, "kudu"], [0.0, h + 0.62]], foot.x - x - 0.4, foot.x + x + 0.4, Vector3(0, foot.y, foot.z))
	for s in [-1.0, 1.0]:
		SliceOrnate.pilaster(c, foot + Vector3(s * (x + 0.17), 0, 0), h, 0.34, g)


## A parapet round the roof, low walls between posts; every post is flat on top, for a lamp.
static func parapet(c: SliceCarver, hx: float, hz: float, y: float, g := 0.0, sides := [0, 1, 2, 3]) -> void:
	for s in sides:
		var l: float = hx if s % 2 == 0 else hz
		var o: float = hz if s % 2 == 0 else hx
		_side(c, -PI / 2 * s, Vector3.ZERO, func() -> void:
			var n := maxi(2, roundi(l * 2.0 / 1.6))
			for i in n + 1:
				var x := (float(i) / n * 2.0 - 1.0) * l
				if i < n or true:
					c.ring([[0.03, 0.0], [0.03, 0.12], [0.0, 0.14], [0.0, 0.70, "diamonds"], [0.05, 0.74, "", g], [0.05, 0.84]], 0.13, 0.13, Vector3(x, y, -o))
					c.slab(Vector3(x, y + 0.84, -o), 0.18, 0.18)
				if i < n:
					c.box(Vector3(x + l / n, y, -o), Vector3(l * 2.0 / n - 0.2, 0.62, 0.14), "jali"))
		var n_ := maxi(2, roundi(l * 2.0 / 1.6))
		var b := Basis(Vector3.UP, -PI / 2 * s)
		for i in n_:
			c.lamps.append(b * Vector3((float(i) / n_ * 2.0 - 1.0) * l, y + 0.85, -o))


## A little domed roof on four pillars.
static func chhatri(c: SliceCarver, foot: Vector3, w: float, h: float, g := 0.0) -> void:
	var r := w * 0.5
	var top := h * 0.56
	for i in 4:
		var p := foot + Vector3((1 if i % 2 else -1) * (r - 0.12), 0, (1 if i > 1 else -1) * (r - 0.12))
		SliceOrnate.pillar(c, p, top, clampf(w * 0.05, 0.07, 0.2), g)
	c.ring([[-0.05, top - 0.02], [0.0, top + 0.02], [0.0, top + 0.12 * r, "vine"], [0.38 * r, top + 0.08 * r], [0.38 * r, top + 0.13 * r, "beads", g], [0.08 * r, top + 0.30 * r, "petals"], [-0.1 * r, top + 0.32 * r]], r, r, foot)
	c.slab(foot + Vector3(0, top - 0.02, 0), r + 0.2 * r, r + 0.2 * r, false, true)
	c.slab(foot + Vector3(0, top + 0.32 * r, 0), r * 0.92, r * 0.92)
	var d := top + 0.32 * r
	var k := (h - d) / 1.35
	c.turned([[r * 0.80, d], [r * 0.80, d + k * 0.10, "diamonds", g], [r * 0.88, d + k * 0.26], [r * 0.90, d + k * 0.42], [r * 0.80, d + k * 0.64], [r * 0.56, d + k * 0.84], [r * 0.40, d + k * 0.90], [r * 0.34, d + k * 1.0, "petals", g], [r * 0.10, d + k * 1.06, "petals", g]], 16, foot)
	SliceOrnate.kalasha(c, foot + Vector3(0, d + k * 1.02, 0), k * 0.42, maxf(g, 0.8))


static func town_house(c: SliceCarver, o: Dictionary, g: float) -> void:
	var hx: float = o.wide * 0.5
	var hz: float = o.deep * 0.5
	var h: float = o.high
	var n: int = o.floors
	var r := RandomNumberGenerator.new()
	r.seed = o.seed * 977
	var foot := 0.5
	c.ring(SliceOrnate._foot(foot, 0.25, g), hx, hz)
	c.slab(Vector3(0, foot, 0), hx + 0.15, hz + 0.15)
	c.solid(0, 0, hx + 0.12, hz + 0.12, -0.5, foot)
	c.solid(0, 0, hx, hz, foot, foot + n * h)
	var way := (r.randi() % 3 - 1) * hx * 0.45
	for i in 2: # two steps up to the door
		c.box(Vector3(way, 0, -hz - 0.45 - 0.3 * (1 - i)), Vector3(2.2, foot * (0.5 if i == 0 else 0.98), 0.5), "", true)
	c.solid(way, -hz - 0.6, 1.1, 0.42, -0.5, foot * 0.5)
	for f in n:
		var y := foot + f * h
		var wh := h - 0.55
		for s in 4:
			var l := hx if s % 2 == 0 else hz
			var out := hz if s % 2 == 0 else hx
			_side(c, -PI / 2 * s, Vector3(0, y, 0), func() -> void:
				c.face(Vector3(l, 0, -out), Vector3(-l, 0, -out), Vector3(-l, wh, -out), Vector3(l, wh, -out), "", true)
				var m := maxi(2, roundi(l * 2.0 / 2.6))
				for i in m + 1:
					SliceOrnate.pilaster(c, Vector3(clampf((float(i) / m * 2.0 - 1.0) * l, -l + 0.18, l - 0.18), 0, -out), wh, 0.34, g)
				for i in m:
					var x := ((i + 0.5) / m * 2.0 - 1.0) * l
					if s == 0 and f == 0:
						if absf(x - way) > 1.7:
							SliceOrnateFronts._window(c, Vector3(x, 0.9, -out), 0.95, 1.25, g)
					elif s == 0 and f > 0 and (m % 2 == 1 and i == m / 2 or m % 2 == 0 and (i + f + int(o.seed)) % 2 == 0):
						balcony(c, Vector3(x, 0.32, -out), minf(l * 2.0 / m - 0.45, 2.3), wh - 0.3, g)
					elif (i + s + f) % 2 == 0:
						SliceOrnateFronts._window(c, Vector3(x, 0.85, -out), 0.95, 1.25, g)
					else:
						SliceOrnate.niche(c, Vector3(x, 0.75, -out), 0.95, 1.3, g))
		if f == 0:
			door(c, Vector3(way, y, -hz), 1.35, 2.15, g)
		c.ring(SliceOrnate._brow(0.55, 0.5, g), hx, hz, Vector3(0, y + wh, 0))
	var top := foot + n * h
	c.slab(Vector3(0, top, 0), hx + 0.31, hz + 0.31, true)
	parapet(c, hx + 0.05, hz + 0.05, top, g)
	match int(o.seed) % 3:
		0: chhatri(c, Vector3(hx * 0.45, top, hz * 0.3), 2.4, 3.2, g)
		1:
			c.box(Vector3(-hx * 0.4, top, hz * 0.4), Vector3(hx * 0.9, 2.2, hz * 0.9), "", true) # a room on the roof
			c.ring(SliceOrnate._brow(0.4, 0.3, g), hx * 0.45, hz * 0.45, Vector3(-hx * 0.4, top + 2.2, hz * 0.4))
			c.slab(Vector3(-hx * 0.4, top + 2.6, hz * 0.4), hx * 0.45 + 0.19, hz * 0.45 + 0.19)
			c.solid(-hx * 0.4, hz * 0.4, hx * 0.45, hz * 0.45, top, top + 2.6)
		_: for s in [-1.0, 1.0]:
			chhatri(c, Vector3(s * hx * 0.62, top, -hz * 0.55), 1.8, 2.6, g)


## The front of the king's house at the end of the street: a high gate under a horseshoe arch, wings with arcades and
## balconies, corner towers with domes.
static func palace_front(c: SliceCarver, o: Dictionary, g: float) -> void:
	var hx: float = o.wide * 0.5
	var hz: float = o.deep * 0.5
	var n: int = o.floors
	const H := 4.0
	var gate := 6.0 # half the width of the middle part
	var foot := 1.2
	c.ring(SliceOrnate._foot(foot, 0.5, g), hx, hz)
	c.slab(Vector3(0, foot, 0), hx + 0.3, hz + 0.3, true)
	c.solid(0, 0, hx + 0.25, hz + 0.25, -0.5, foot)
	for i in 5: # broad steps up to the gate
		var deep := 0.45 * (5 - i)
		c.box(Vector3(0, 0, -hz - 1.4 - deep * 0.5), Vector3(gate * 1.6, foot * (i + 1) / 5.0, deep), "", true)
		c.solid(0, -hz - 1.4 - deep * 0.5, gate * 0.8, deep * 0.5, -0.5, foot * (i + 1) / 5.0)
	c.box(Vector3(0, 0, -hz - 0.8), Vector3(gate * 1.6, foot, 1.5), "", true)
	c.solid(0, -hz - 0.8, gate * 0.8, 0.75, -0.5, foot)
	for s in [-1.0, 1.0]: # lions keep them
		c.box(Vector3(s * (gate * 0.8 + 0.7), 0, -hz - 2.3), Vector3(1.3, 1.1, 1.8), "elephants")
		SliceOrnateFronts.lion(c, Vector3(s * (gate * 0.8 + 0.7), 1.1, -hz - 2.3), 2.3, g)
		c.solid(s * (gate * 0.8 + 0.7), -hz - 2.3, 0.65, 0.9, -0.5, 1.1)
		var x0: float = s * gate
		var x1: float = s * (hx - 3.0)
		for f in n:
			var y := foot + H * f
			var a := minf(x0, x1)
			var b := maxf(x0, x1)
			c.solid((a + b) * 0.5, 0.6, (b - a) * 0.5, hz - 0.6, y, y + H)
			if f == 0: # an arcade of pillars, the wall in its shade
				SliceOrnate.bays(c, a, b, y, H - 0.6, -hz + 1.6, true, g)
				for i in 4:
					var x := lerpf(a + 0.5, b - 0.5, i / 3.0)
					SliceOrnate.pillar(c, Vector3(x, y, -hz + 0.4), H - 0.6, 0.30, g)
					c.solid(x, -hz + 0.4, 0.32, 0.32, y, y + H)
				c.slab(Vector3((a + b) * 0.5, y + H - 0.6, -hz + 0.8), (b - a) * 0.5, 0.8, false, true)
				c.solid((a + b) * 0.5, -hz + 0.8, (b - a) * 0.5, 0.8, y + H - 0.6, y + H)
			else:
				SliceOrnate.bays(c, a, b, y, H - 0.6, -hz, false, g)
				for i in 3:
					balcony(c, Vector3(lerpf(a, b, (i + 0.5) / 3.0), y + 0.45, -hz), minf((b - a) / 3.0 - 0.4, 2.3), H - 1.0, g)
			c.strip(SliceOrnate._eaves(0.6, 0.55, g), a, b, Vector3(0, y + H - 0.6, -hz))
		# the corner tower
		var tx: float = s * (hx - 1.5)
		for f in n + 1:
			var y := foot + H * f
			for q in 4:
				_side(c, -PI / 2 * q, Vector3(tx, 0, -hz + 1.6), func() -> void:
					SliceOrnate.bays(c, -1.9, 1.9, y, H - 0.6, -1.9, false, g)
					if f > 0:
						balcony(c, Vector3(0, y + 0.45, -1.9), 1.9, H - 1.0, g)
					else:
						SliceOrnate.niche(c, Vector3(0, y + 0.8, -1.9), 1.5, 2.0, g))
			c.ring(SliceOrnate._brow(0.6, 0.5, g), 1.9, 1.9, Vector3(tx, y + H - 0.6, -hz + 1.6))
		c.solid(tx, -hz + 1.6, 1.9, 1.9, -0.5, foot + H * (n + 1))
		c.slab(Vector3(tx, foot + H * (n + 1), -hz + 1.6), 2.2, 2.2)
		chhatri(c, Vector3(tx, foot + H * (n + 1), -hz + 1.6), 3.6, 5.2, g)
	# the middle: gate, window over it, great roof
	var gw := 2.4
	var gh := 6.6
	var front := -hz - 0.8
	for s in [-1.0, 1.0]:
		var a := minf(s * gw, s * gate)
		var b := maxf(s * gw, s * gate)
		for f in 2:
			SliceOrnate.bays(c, a, b, foot + gh * 0.5 * f, gh * 0.5, front, true, g)
		_side(c, -s * PI / 2, Vector3(s * gate, 0, front + 0.6), func() -> void:
			SliceOrnate.bays(c, -0.6, 0.6, foot, H * n, 0.0, false, g))
		c.solid((a + b) * 0.5, front + 1.6, (b - a) * 0.5, 1.6, foot, foot + H * n)
		var j := [Vector3(s * gw, foot, front), Vector3(s * gw, foot, front + 3.0), Vector3(s * gw, foot + gh, front + 3.0), Vector3(s * gw, foot + gh, front)]
		if s < 0:
			c.face(j[0], j[1], j[2], j[3], "", true, 0.8, 0.8)
		else:
			c.face(j[1], j[0], j[3], j[2], "", true, 0.8, 0.8)
		SliceOrnate.pillar(c, Vector3(s * (gw + 0.55), foot, front - 0.5), gh, 0.42, g)
		SliceOrnateFronts.figure(c, "guardian" if s > 0 else "guardian2", Vector3(s * (gw + 2.0), foot, front - 0.5), 2.6)
	c.face(Vector3(gw, foot, front + 3.0), Vector3(-gw, foot, front + 3.0), Vector3(-gw, foot + gh, front + 3.0), Vector3(gw, foot + gh, front + 3.0), "", true, 0.35, 0.2)
	for s in [-1.0, 1.0]: # the leaves of the gate, studded
		for i in 4:
			c.box(Vector3(s * gw * 0.5, foot + gh * i / 4.0, front + 2.9), Vector3(gw * 0.96, gh / 4.0 - 0.06, 0.16), "diamonds")
	c.slab(Vector3(0, foot + gh, front + 1.5), gw, 1.5, true, true)
	c.strip(SliceOrnate._eaves(0.7, 0.7, g), -gate, gate, Vector3(0, foot + gh, front))
	var y2 := foot + gh + 0.7
	var up := foot + H * n + 1.4 - y2
	SliceOrnate.bays(c, -gate, gate, y2, up, front, false, g)
	SliceOrnateFronts.horseshoe(c, Vector3(0, y2 + 0.15, front), minf(up * 0.40, 1.9), g)
	for s in [-1.0, 1.0]:
		balcony(c, Vector3(s * gate * 0.68, y2 + 0.8, front), 2.3, up - 1.0, g)
	c.ring(SliceOrnate._brow(0.8, 0.8, g), gate, 2.0, Vector3(0, y2 + up, front + 2.0))
	c.slab(Vector3(0, y2 + up + 0.8, front + 2.0), gate + 0.5, 2.5)
	c.solid(0, front + 1.6, gate, 1.6, foot + gh, y2 + up + 0.8)
	SliceOrnate.shala(c, Vector3(0, y2 + up + 0.8, front + 2.0), gate * 1.5, 3.0, 3.6, g)
	for s in [-1.0, 1.0]:
		chhatri(c, Vector3(s * (gate - 0.7), y2 + up + 0.8, front + 1.0), 1.6, 2.6, g)
	# the roof of the wings
	var top := foot + H * n
	c.slab(Vector3(0, top, 0), hx, hz, true)
	for s in [-1.0, 1.0]:
		var hold := c.at
		c.at = c.at * Transform3D(Basis.IDENTITY, Vector3(s * (gate + hx - 3.0) * 0.5, 0, 0))
		var from := c.lamps.size()
		parapet(c, (hx - 3.0 - gate) * 0.5, hz, top, g, [0])
		for i in range(from, c.lamps.size()):
			c.lamps[i] += Vector3(s * (gate + hx - 3.0) * 0.5, 0, 0)
		c.at = hold
		chhatri(c, Vector3(s * (gate + hx - 3.0) * 0.5, top, -hz + 1.6), 2.4, 3.6, g)
	c.ring([[0, foot], [0, top]], hx - 0.1, hz - 0.1, Vector3.ZERO, true, [1, 2, 3])


## Broad steps down to the river (-z), from the bank at y = 0. Pieces laid side by side show no seam.
static func ghat(c: SliceCarver, o: Dictionary, g: float) -> void:
	var x: float = o.long * 0.5
	for i in int(o.steps):
		var y: float = -o.rise * i
		var z: float = -o.run * i
		var broad: bool = i % 5 == 4
		var line := [[0.0, y - o.rise - 0.02], [0.0, y - 0.09, "geese" if broad else ""], [0.04, y - 0.07], [0.04, y]]
		c.strip(line, -x, x, Vector3(0, 0, z - o.run))
		c.face(Vector3(-x, y, z), Vector3(x, y, z), Vector3(x, y, z - o.run - 0.04), Vector3(-x, y, z - o.run - 0.04), "", true)
		c.solid(0, z - o.run * 0.5, x, o.run * 0.5, y - o.rise - 0.6, y)
		for k in 2:
			c.lamps.append(Vector3((k - 0.5) * x + 0.4 * (i % 3 - 1), y, z - o.run * 0.6))


static func river_pavilion(c: SliceCarver, o: Dictionary, g: float) -> void:
	var r: float = o.wide * 0.5
	c.ring(SliceOrnate._foot(0.6, 0.2, g), r + 0.2, r + 0.2)
	c.slab(Vector3(0, 0.6, 0), r + 0.35, r + 0.35, true)
	c.solid(0, 0, r + 0.35, r + 0.35, -0.5, 0.6)
	chhatri(c, Vector3(0, 0.6, 0), o.wide, o.high * 1.75, g)
	for i in 4:
		c.solid((1 if i % 2 else -1) * (r - 0.12), (1 if i > 1 else -1) * (r - 0.12), 0.2, 0.2, 0.6, 0.6 + o.high)
	for s in [1, 3]: # a low lattice on two sides
		_side(c, -PI / 2 * s, Vector3(0, 0.6, 0), func() -> void:
			c.box(Vector3(0, 0, -r + 0.12), Vector3(r * 2.0 - 0.6, 0.62, 0.12), "jali"))
	for i in 8:
		c.lamps.append(Vector3(cos(i * PI / 4) * (r + 0.1), 0.61, sin(i * PI / 4) * (r + 0.1)))


## A flight of steps up towards +z between two carved cheeks.
static func stair(c: SliceCarver, o: Dictionary, g: float) -> void:
	var x: float = o.wide * 0.5
	var n := maxi(1, ceili(o.high / 0.25))
	var up: float = o.high / n
	var run := 0.36
	for i in n:
		var y := up * i
		var z := run * i
		c.strip([[0.0, y], [0.0, y + up - 0.05, "geese" if i % 4 == 0 else ""], [0.03, y + up - 0.04], [0.03, y + up]], -x, x, Vector3(0, 0, z))
		c.face(Vector3(-x, y + up, z + run), Vector3(x, y + up, z + run), Vector3(x, y + up, z - 0.03), Vector3(-x, y + up, z - 0.03), "", true)
		c.solid(0, (z + n * run) * 0.5, x, (n * run - z) * 0.5, -0.5 if i == 0 else y - 0.1, y + up)
	for s in [-1.0, 1.0]:
		var e := Vector3(s * (x + 0.18), 0, 0)
		var l := n * run
		var h: float = o.high
		c.solid(e.x, l * 0.5, 0.18, l * 0.5, -0.5, h * 0.5)
		var a := [e + Vector3(0, 0, -0.1), e + Vector3(0, 0, l), e + Vector3(0, h + 0.35, l), e + Vector3(0, 0.45, -0.1)]
		var w := Vector3(0.18, 0, 0)
		c.face(a[0] + w, a[1] + w, a[2] + w, a[3] + w, "", true)
		c.face(a[1] - w, a[0] - w, a[3] - w, a[2] - w, "", true)
		c.face(a[0] + w, a[0] - w, a[3] - w, a[3] + w, "petals")
		c.face(a[3] + w, a[3] - w, a[2] - w, a[2] + w, "")
		c.face(a[1] - w, a[1] + w, a[2] + w, a[2] - w, "", true)
		c.turned([[0.24, 0.0], [0.24, 0.5, "diamonds"], [0.30, 0.54, "beads", g], [0.30, 0.62], [0.16, 0.70], [0.26, 0.86, "petals", g], [0.20, 1.02, "petals", g], [0.02, 1.12]], 12, e + Vector3(0, 0, -0.28))


## A balustrade along x: posts and lattice, 0.95 m high.
static func rail(c: SliceCarver, o: Dictionary, g: float) -> void:
	var l: float = o.long * 0.5
	var n := maxi(1, roundi(o.long / 2.0))
	c.ring([[0.05, 0.0], [0.05, 0.14, "petals"], [0.0, 0.18]], l, 0.1)
	for i in n + 1:
		var x := (float(i) / n * 2.0 - 1.0) * (l - 0.14)
		c.ring([[0.0, 0.1], [0.0, 0.88, "diamonds"], [0.05, 0.92, "beads", g], [0.05, 0.98]], 0.13, 0.13, Vector3(x, 0, 0))
		c.turned([[0.10, 0.98], [0.15, 1.08, "petals", g], [0.02, 1.2]], 10, Vector3(x, 0, 0))
	c.box(Vector3(0, 0.18, 0), Vector3(o.long, 0.52, 0.1), "jali", false, false)
	c.ring([[0.0, 0.70], [0.05, 0.72], [0.05, 0.84, "vine", g], [0.0, 0.88]], l, 0.09)
	c.slab(Vector3(0, 0.88, 0), l, 0.09)
	c.solid(0, 0, l, 0.16, -0.5, 0.95)
