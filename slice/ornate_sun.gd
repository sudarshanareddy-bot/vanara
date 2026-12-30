class_name SliceOrnateSun
extends RefCounted
## The pieces of the House of the Sun and the golden garden: a bronze figure that holds its open hands out for the small
## sun, a tall bronze mirror on a turning foot, golden trees with leaves of gems, carved floor slabs.
## Cut with SliceCarver, listed in SliceOrnate.KINDS. The front looks to -z.

## Where the hands of the figure hold what is laid in them, for a figure one metre tall (statue_offering.obj).
const HANDS := Vector3(-0.03, 0.765, -0.205)


## `high` metres of bronze on a lotus foot. The hands' place comes back as the only lamp of the carver.
static func bronze_hands(c: SliceCarver, o: Dictionary, g: float) -> void:
	var h: float = o.high
	var foot := h * 0.20
	c.turned([[0.95, -0.2], [0.95, foot * 0.16], [0.88, foot * 0.22], [0.74, foot * 0.50, "petals", g], [0.70, foot * 0.55], [0.66, foot * 0.60, "beads", g], [0.66, foot * 0.72], [0.80, foot * 0.98, "petals", g], [0.72, foot]], 16)
	SliceOrnateFronts.figure(c, "offering", Vector3(0, foot, 0), h - foot, 0.0, 1.0)
	# rays behind the shoulders: whose house it is
	for i in 13:
		var a := lerpf(-1.9, 1.9, i / 12.0)
		var long := (h - foot) * (0.20 if i % 2 == 0 else 0.13)
		var hold := c.at
		c.at = c.at * Transform3D(Basis(Vector3.BACK, -a), Vector3(sin(a) * h * 0.16, h * 0.80 + cos(a) * h * 0.16, h * 0.075))
		_flame(c, long, 0.045 * h / 2.4, 0.0, g)
		c.at = hold
	var hold2 := c.at
	c.at = c.at * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, h * 0.80, h * 0.075))
	for s in [-1.0, 1.0]: # the ring they stand on, seen from both sides
		c.turned([[h * 0.135, s * 0.012], [h * 0.150, s * 0.030, "beads", g], [h * 0.172, s * 0.012]] if s > 0 else [[h * 0.172, -0.012], [h * 0.150, -0.030, "beads", g], [h * 0.135, -0.012]], 32, Vector3.ZERO, 0.0, false)
	c.at = hold2
	c.lamps.append(Vector3(0, foot, 0) + HANDS * (h - foot))
	c.solid(0, 0, 0.72, 0.72, -0.5, foot)
	c.solid(0, 0, 0.34, 0.34, foot, h)


## A flame or ray upward from 0, `long` high, a ridge on both sides.
static func _flame(c: SliceCarver, long: float, half: float, bend: float, g: float) -> void:
	var tip := Vector3(bend, long, 0)
	for s in [-1.0, 1.0]:
		var l := Vector3(-half, 0, 0)
		var r := Vector3(half, 0, 0)
		var m := Vector3(0, long * 0.3, half * 0.55 * s)
		if s > 0:
			c.face(l, m, tip, l, "", false, 1, 1, Vector2.INF, g)
			c.face(m, r, tip, m, "", false, 1, 1, Vector2.INF, g)
		else:
			c.face(m, l, tip, m, "", false, 1, 1, Vector2.INF, g)
			c.face(r, m, tip, r, "", false, 1, 1, Vector2.INF, g)


## What stands still under the tall mirror: a round foot with a toothed bronze wheel in it.
static func mirror_foot(c: SliceCarver, o: Dictionary, g: float) -> void:
	var r: float = o.wide * 0.62
	c.turned([[r, -0.2], [r, 0.10], [r * 0.95, 0.13], [r * 0.80, 0.26, "petals"], [r * 0.80, 0.30], [r * 0.78, 0.46, "elephants"], [r * 0.84, 0.49], [r * 0.84, 0.54, "beads", g], [r * 0.70, 0.56]], 24)
	for i in 4: # where it comes to rest: a mark at every quarter
		var hold := c.at
		c.at = c.at * Transform3D(Basis(Vector3.UP, PI / 2 * i), Vector3.ZERO)
		c.box(Vector3(0, 0.54, -r * 0.76), Vector3(0.16, 0.06, 0.20), "", false)
		c.at = hold
	c.solid(0, 0, r * 0.8, r * 0.8, -0.5, 0.56)


## What turns: two pillars with makara arms, between them an upright oval of polished bronze that looks to -z, handles for his hands.
static func mirror_tall(c: SliceCarver, o: Dictionary, g: float) -> void:
	var w: float = o.wide
	var h: float = o.high
	var y0 := 0.56
	var mid := y0 + 0.30 + h * 0.5
	c.turned([[w * 0.46, y0], [w * 0.46, y0 + 0.07, "beads", g], [w * 0.40, y0 + 0.09], [w * 0.30, y0 + 0.20, "petals", g], [w * 0.10, y0 + 0.26]], 24)
	for s in [-1.0, 1.0]:
		var x: float = s * w * 0.62
		c.box(Vector3(s * w * 0.34, y0 + 0.02, 0), Vector3(w * 0.60, 0.16, 0.30), "vine", false, true, true)
		c.turned([[0.13, y0 + 0.10], [0.13, y0 + 0.24, "petals", g], [0.075, y0 + 0.30], [0.065, mid - 0.25], [0.11, mid - 0.20, "beads", g], [0.11, mid + 0.20, "diamonds", g], [0.065, mid + 0.25], [0.055, y0 + h * 0.92], [0.12, y0 + h * 0.96, "petals", g], [0.10, y0 + h * 0.99]], 10, Vector3(x, 0, 0))
		SliceOrnate.kalasha(c, Vector3(x, y0 + h * 0.98, 0), 0.42, g)
		# the axle it hangs in, and a bar to push
		c.box(Vector3(s * w * 0.55, mid - 0.05, 0), Vector3(w * 0.14, 0.10, 0.10), "", false, true, true)
		c.box(Vector3(x, 1.18, 0.34), Vector3(0.07, 0.07, 0.62), "", false, true, true)
	var hold := c.at
	c.at = c.at * Transform3D(Basis(Vector3.RIGHT, -PI / 2).scaled_local(Vector3(w * 0.5, 1.0, h * 0.5)), Vector3(0, mid, 0))
	c.turned([[1.0, -0.06], [1.05, 0.0], [1.0, 0.06], [0.93, 0.09, "petals", g], [0.88, 0.07, "beads", g], [0.86, 0.03]], 36, Vector3.ZERO, 0.0, false)
	c.at = hold * Transform3D(Basis(Vector3.RIGHT, PI / 2).scaled_local(Vector3(w * 0.5, 1.0, h * 0.5)), Vector3(0, mid, 0))
	c.turned([[1.0, 0.055], [0.80, 0.10, "vine", g], [0.40, 0.12], [0.36, 0.14, "beads", g], [0.02, 0.15, "petals", g]], 36, Vector3.ZERO, 0.0, false) # its back is chased
	c.at = hold
	for i in 24:
		var a := TAU * i / 24.0
		c.at = hold * Transform3D(Basis(Vector3.BACK, -atan2(sin(a) * h, cos(a) * w)), Vector3(sin(a) * w * 0.52, mid + cos(a) * h * 0.52, 0))
		if absf(cos(a)) > 0.3:
			_flame(c, 0.26 if i % 2 == 0 else 0.17, 0.07, 0.03 * (1 if i % 4 < 2 else -1), g)
	c.at = hold
	c.solid(0, 0, w * 0.66, 0.22, y0, y0 + h)
	c.lamps.append(Vector3(0, mid, -0.05)) # where the ray strikes


## The polished face of the mirror, a mesh of its own (material: glass()).
static func mirror_face(o: Dictionary) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mid := Vector3(0, 0.86 + float(o.high) * 0.5, -0.032)
	var rim := func(i: int) -> Vector3: return mid + Vector3(sin(TAU * i / 48.0) * o.wide * 0.435, cos(TAU * i / 48.0) * o.high * 0.435, 0)
	for i in 48:
		for p: Vector3 in [mid, rim.call(i + 1), rim.call(i)]:
			var out := p - mid
			st.set_normal(Vector3(out.x * 0.10, out.y * 0.06, -1).normalized())
			st.set_uv(Vector2(out.x / o.wide, out.y / o.high) + Vector2(0.5, 0.5))
			st.add_vertex(p)
	return st.commit()


static func glass() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.93, 0.72, 0.42)
	m.metallic = 1.0
	m.roughness = 0.10
	return m


## A tree of gold: a trunk that winds, limbs, leaves of thin gold and of green and red stone, fruit. `seed`: another tree.
static func golden_tree(c: SliceCarver, o: Dictionary, g: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(o.seed) * 77 + 5
	var h: float = o.high
	c.turned([[h * 0.13, -0.2], [h * 0.13, 0.06], [h * 0.115, 0.10, "petals", g], [h * 0.09, 0.12]], 14)
	var tips: Array = []
	_limbs(c, rng, Vector3(0, 0.05, 0), Vector3(rng.randf_range(-0.2, 0.2), 1, rng.randf_range(-0.2, 0.2)).normalized(), h * 0.30, h * 0.042, 0, tips, h)
	for i in 6: # roots like serpents' backs
		var a := TAU * i / 6.0 + rng.randf() * 0.5
		SliceOrnateFronts._limb(c, Vector3(0, h * 0.10, 0), Vector3(sin(a) * h * 0.10, 0.08, cos(a) * h * 0.10), h * 0.022, h * 0.012)
	var hold := c.at
	for t: Array in tips:
		for i in int(o.leaves):
			var way := (t[1] as Vector3).lerp(Vector3(rng.randfn(), rng.randfn() * 0.7 + 0.15, rng.randfn()), 0.75).normalized()
			var at: Vector3 = t[0] + way * rng.randf_range(0.02, 0.085) * h - (t[1] as Vector3) * rng.randf() * h * 0.10
			var side := way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).normalized().rotated(way, rng.randf_range(-0.7, 0.7))
			c.at = hold * Transform3D(Basis(side, way, side.cross(way)), at)
			c.paint = 0.0
			_leaf(c, h * rng.randf_range(0.024, 0.040), g if rng.randf() < 0.8 else 0.0)
		if rng.randf() < 0.45: # a fruit that hangs
			c.at = hold
			c.turned([[0.004, -h * 0.050], [h * 0.013, -h * 0.040, "", 0.0], [h * 0.016, -h * 0.026, "", 0.0], [h * 0.009, -h * 0.012, "", g], [0.004, 0.0, "", g]], 8, t[0], 0.0, false)
	c.at = hold
	c.solid(0, 0, h * 0.045, h * 0.045, -0.5, h * 0.4)


static func _limbs(c: SliceCarver, rng: RandomNumberGenerator, from: Vector3, way: Vector3, long: float, thick: float, deep: int, tips: Array, h: float) -> void:
	var p := from
	var w := way
	var parts := 3
	for i in parts: # it winds
		w = (w + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.1, 0.35), rng.randf_range(-1, 1)) * 0.28).normalized()
		var q := p + w * long / parts
		var t0 := thick * lerpf(1.0, 0.72, float(i) / parts)
		SliceOrnateFronts._limb(c, p - w * t0 * 0.6, q + w * t0 * 0.3, t0, thick * lerpf(1.0, 0.72, float(i + 1) / parts))
		if deep >= 2 or (deep == 1 and i == 2):
			tips.append([q, w])
		p = q
	if deep >= 3:
		return
	var n := 4 if deep == 0 else (3 if deep == 1 else 2)
	var turn := rng.randf() * TAU
	for i in n:
		var a := turn + TAU * i / n + rng.randf_range(-0.3, 0.3)
		var out := Vector3(sin(a), rng.randf_range(0.22, 0.60), cos(a)).normalized()
		_limbs(c, rng, p, (w * 0.35 + out).normalized(), long * rng.randf_range(0.60, 0.76), thick * 0.58, deep + 1, tips, h)


## A pipal leaf: heart-shaped with a long drip tip, folded along its middle. Seen from both sides.
static func _leaf(c: SliceCarver, l: float, g: float) -> void:
	var rim := [Vector2(0, 0.0), Vector2(0.36, 0.10), Vector2(0.44, 0.34), Vector2(0.20, 0.66), Vector2(0.0, 1.15)]
	for s in [-1.0, 1.0]:
		for i in 3:
			var a := Vector3(rim[i].x * s, rim[i].y, absf(rim[i].x) * 0.35) * l
			var b := Vector3(rim[i + 1].x * s, rim[i + 1].y, absf(rim[i + 1].x) * 0.35) * l
			var m0 := Vector3(0, rim[i].y, 0) * l
			var m1 := Vector3(0, rim[i + 1].y if i < 2 else 1.15, 0) * l
			if s > 0:
				c.face(m0, a, b, m1, "", false, 1, 1, Vector2.INF, g)
				c.face(a, m0, m1, b, "", false, 0.8, 0.8, Vector2.INF, g)
			else:
				c.face(a, m0, m1, b, "", false, 1, 1, Vector2.INF, g)
				c.face(m0, a, b, m1, "", false, 0.8, 0.8, Vector2.INF, g)


## A floor slab, its top at 0, with a lotus cut into it and a carved edge. thick: how far down it goes.
static func floor_slab(c: SliceCarver, o: Dictionary, g: float) -> void:
	var r: float = o.wide * 0.5
	var t: float = o.thick
	c.ring([[-0.10, -t], [-0.02, -t * 0.72], [-0.02, -t * 0.22, "vine", g], [0.0, -t * 0.18], [0.0, -0.02], [-0.02, 0.0]], r, r)
	c.slab(Vector3(0, -t, 0), r - 0.10, r - 0.10, false, true)
	var i0 := r * 0.80
	for s in 4: # the frame round the middle: flat, then a carved band lying down
		var hold := c.at
		c.at = c.at * Transform3D(Basis(Vector3.UP, PI / 2 * s), Vector3.ZERO)
		c.face(Vector3(r - 0.02, 0, -r + 0.02), Vector3(-r + 0.02, 0, -r + 0.02), Vector3(-i0, 0, -i0), Vector3(i0, 0, -i0))
		c.face(Vector3(i0, 0, -i0), Vector3(-i0, 0, -i0), Vector3(-i0 * 0.86, -0.015, -i0 * 0.86), Vector3(i0 * 0.86, -0.015, -i0 * 0.86), "diamonds", false, 0.9, 0.9, Vector2.INF, g)
		c.at = hold
	c.slab(Vector3(0, -0.015, 0), i0 * 0.86, i0 * 0.86)
	c.turned([[i0 * 0.80, -0.013], [i0 * 0.79, -0.002], [i0 * 0.44, 0.0, "petals", g], [i0 * 0.42, -0.006], [i0 * 0.40, 0.0, "beads", g], [i0 * 0.10, 0.002, "petals", g], [0.02, 0.003]], 24, Vector3.ZERO, 0.0, false)
	c.solid(0, 0, r, r, -t, 0.0)
