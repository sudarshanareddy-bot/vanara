class_name SliceWonder
extends RefCounted
## The wonders of the gods as one sees them: every step of every power, ready to be called by
## a level (docs/EFFECTS.md lists them). It only shows; what a power does stands in powers.gd,
## pieces.gd and the levels' extras. What stays returns a SliceWonderStay: end() lets it go.

const SUN := Color(1.5, 0.86, 0.26)
const FIRE := Color(1.55, 0.50, 0.07)
const BOLT := Color(0.50, 0.78, 1.7)
const WIND := Color(0.66, 0.95, 0.82)
const RAIN := Color(0.40, 0.72, 0.98)
const SEA := Color(0.20, 0.72, 0.82)
const STONE := Color(1.25, 0.80, 0.34)
const TWIN := Color(1.5, 1.02, 0.42)
const WING := Color(1.5, 0.80, 0.22)
const OF := {"surya": SUN, "indra": BOLT, "vayu": WIND, "agni": FIRE, "ashvins": TWIN, "varuna": RAIN, "vishvakarma": STONE, "ocean": SEA, "garuda": WING, "kubera": SUN}
const LEAVES := [Color(0.42, 0.6, 0.18), Color(0.62, 0.66, 0.24), Color(0.8, 0.62, 0.2)]
const FOAM := [Color(0.92, 0.98, 0.98), Color(0.66, 0.88, 0.92)]


# ------------------------------------------------------------------ small helpers
static func _on_land(lv: SliceLevel, p: Vector3, up := 0.0) -> Vector3:
	return Vector3(p.x, maxf(lv.height_at(p.x, p.z), minf(p.y, SliceCountry.WATER) if p.y <= SliceCountry.WATER + 0.3 else -1000.0) + up, p.z)


static func light(lv: Node3D, at: Vector3, c: Color, energy: float, far: float, secs: float, rises := 0.05) -> OmniLight3D:
	var l := SliceGlory.shine(lv, at, c, 0.0, far)
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", energy, rises)
	tw.tween_property(l, "light_energy", 0.0, maxf(secs - rises, 0.05))
	tw.tween_callback(l.queue_free)
	return l


static func later(lv: SliceLevel, secs: float, what: Callable) -> void:
	lv.get_tree().create_timer(secs, false).timeout.connect(func() -> void:
		if is_instance_valid(lv):
			what.call())


## The god's strength goes through him as he calls it: a few strokes climb round him, sparks of
## the god's colour leave his hand. No sign hangs in the air.
static func call_on(h: Node3D, id: String) -> void:
	var c: Color = OF.get(id, SUN)
	var s := SliceFlow.new()
	for i in 3:
		s.coil(0.75, 0.1, 0.42, 1.9 + 0.25 * i, 0.8, TAU * i / 3.0, 0.055, 0.12 * i)
	s.lay(h, h.global_position, c, 0.55, {"tail": 0.6, "dark": 0.35})
	SliceBits.of(h).throw("glow", 12, h.global_position + Vector3(0, 1.0, 0), {"spread": 50.0, "speed": [1.0, 3.2], "round": 0.4, "fall": -0.6, "drag": 2.0, "life": [0.35, 0.8], "size": [0.03, 0.07], "colours": [c * 1.6]})


# ------------------------------------------------------------------ Vayu: wind
## Step 1. A gust that rolls away from him over the ground: curling strokes, dust before it, leaves in it.
static func gust(lv: SliceLevel, at: Vector3, dir: Vector3, far: float, arc := 90.0, strength := 1.0) -> void:
	var s := SliceFlow.new()
	var half := deg_to_rad(arc * 0.5)
	var side := Vector3.UP.cross(dir)
	for i in 11:
		var a := lerpf(-half, half, (i + randf_range(-0.3, 0.3)) / 10.0) * 0.86
		var way := PackedVector3Array()
		var d := dir.rotated(Vector3.UP, a)
		var high := randf_range(0.25, 1.7)
		var curls := i % 3 == 1
		var reach := far * randf_range(0.75, 1.02)
		var swing := randf_range(-0.5, 0.5)
		for j in 29:
			var u := j / 28.0
			var p := d * reach * (0.08 + 0.92 * u) + side * sin(u * 5.0 + i) * 0.28
			p = p.rotated(Vector3.UP, swing * u * u * 0.6)
			p.y = lv.height_at(at.x + p.x, at.z + p.z) - at.y + high * (0.6 + 0.4 * u) + sin(u * 6.0 + i * 1.7) * 0.12
			if curls: # it turns over once, the way wind is drawn in our paintings
				var q := smoothstep(0.5, 0.86, u) * TAU
				p += Vector3.UP * 0.42 * (1.0 - cos(q)) - d * 0.5 * sin(q)
			way.append(p)
		s.line(way, randf_range(0.12, 0.24) * strength, randf_range(0.0, 0.55))
	s.lay(lv, at, WIND, 0.85, {"tail": 0.5, "dark": 0.40, "heart": 0.6, "much": 0.9})
	var b := SliceBits.of(lv)
	var earth := SliceFx.earth_at(lv, at)
	for i in 7:
		var d := dir.rotated(Vector3.UP, half * (i - 3) * 0.29)
		b.throw("puff", 7, _on_land(lv, at + d * 1.2, 0.2), {"dir": d + Vector3.UP * 0.05, "spread": 9.0, "speed": [far * 1.3, far * 3.1], "round": 0.5, "fall": -0.3, "drag": 2.7, "life": [0.55, 1.15], "size": [0.22, 0.52], "delay": 0.14, "colours": earth, "thick": 0.8})
		b.throw("leaf", 7, _on_land(lv, at + d * 1.0, 0.4), {"dir": d + Vector3.UP * 0.2, "spread": 14.0, "speed": [far * 1.1, far * 2.6], "round": 0.6, "high": 1.0, "fall": 1.6, "drag": 1.6, "life": [0.8, 1.7], "size": [0.10, 0.22], "spin": 2.0, "delay": 0.2, "floor": at.y + 0.03, "colours": LEAVES})


## Step 2. The wind lifts whoever stands here, `high` metres up.
static func lift(lv: SliceLevel, at: Vector3, high: float) -> void:
	var s := SliceFlow.new()
	for i in 7:
		s.coil(randf_range(1.0, 1.7), 0.1, randf_range(0.5, 1.1), high * randf_range(0.7, 1.05), randf_range(0.7, 1.3), TAU * i / 7.0, randf_range(0.07, 0.13), 0.09 * i)
	s.lay(lv, at, WIND, 0.95, {"tail": 0.5, "dark": 0.42})
	var b := SliceBits.of(lv)
	b.throw("puff", 22, at + Vector3(0, 0.2, 0), {"spread": 20.0, "speed": [0.2, 1.0], "ring": 0.7, "out": [3.0, 6.0], "fall": -0.4, "drag": 3.0, "life": [0.5, 1.0], "size": [0.25, 0.55], "colours": SliceFx.earth_at(lv, at)})
	b.throw("leaf", 26, at, {"dir": Vector3.UP, "spread": 16.0, "speed": [high * 1.0, high * 2.3], "round": 1.1, "fall": 2.4, "drag": 1.3, "life": [0.8, 1.7], "size": [0.11, 0.21], "spin": 1.8, "colours": LEAVES})


## Step 3. A whirlwind that stays where it is set (and may be moved: it is a node). r: radius at its foot.
static func whirlwind(lv: SliceLevel, at: Vector3, r := 2.0, high := 6.5) -> SliceWonderStay:
	var n := SliceWonderStay.new()
	n.begin(lv, at)
	for ring in 3: # three skins that turn at their own speed
		var s := SliceFlow.new()
		for i in [7, 6, 5][ring]:
			var y0 := randf_range(0.05, high * 0.55)
			var y1 := minf(high, y0 + high * randf_range(0.28, 0.5))
			var at_y := func(y: float) -> float: return r * (0.42 + 0.95 * pow(y / high, 1.35)) * [0.75, 1.0, 1.25][ring]
			s.coil(at_y.call(y0), y0, at_y.call(y1), y1, -randf_range(0.7, 1.2), randf() * TAU, randf_range(0.10, 0.22))
		var m := s.lay(n, at, WIND if ring != 1 else Color(0.70, 0.78, 0.66), 0.0, {"loops": [1.15, 0.9, 0.7][ring], "tail": 0.75, "dark": 0.38, "much": 0.8})
		n.flows.append(m)
		n.turns[m] = [-5.0, -3.4, -2.4][ring]
	var earth := SliceFx.earth_at(lv, at)
	n.every(0.07, func() -> void:
		var b := SliceBits.of(lv)
		var a := randf() * TAU
		var p := n.global_position + Vector3(cos(a), 0, sin(a)) * r * 0.8
		var along := Vector3(sin(a), 0, -cos(a))
		b.throw("puff", 2, _on_land(lv, p, 0.25), {"dir": along + Vector3.UP * 0.5, "spread": 20.0, "speed": [2.5, 5.0], "round": 0.3, "fall": -2.2, "drag": 1.6, "life": [0.6, 1.2], "size": [0.28, 0.6], "colours": earth, "thick": 0.75})
		b.throw("leaf", 1, p + Vector3(0, randf() * high * 0.6, 0), {"dir": along + Vector3.UP * 0.7, "spread": 25.0, "speed": [4.0, 8.0], "fall": -1.0, "drag": 1.0, "life": [0.6, 1.2], "size": [0.1, 0.2], "spin": 2.4, "colours": LEAVES}))
	return n


# ------------------------------------------------------------------ Indra: lightning
## Step 1. It strikes here. The sky answers once; the ground glows where it went in.
static func bolt(lv: SliceLevel, at: Vector3, strength := 1.0) -> void:
	var from := at + Vector3(randf_range(-5, 5), 24, randf_range(-5, 5))
	for i in 2: # it comes, and comes again
		later(lv, [0.001, 0.13][i], func() -> void:
			SliceBolt.strike(lv, from, at, [0.75, 0.5][i] * strength, [0.34, 0.46][i], 6 - i)
			crackle(lv, at, 2.6 * strength, 5 - i))
	light(lv, at + Vector3(0, 3.0, 0), Color(0.62, 0.78, 1.0), 9.0 * strength, 20.0, 0.55, 0.03)
	var b := SliceBits.of(lv)
	b.wave(at + Vector3(0, 0.12, 0), 3.4 * strength, BOLT, 0.32, true, 0.7)
	b.throw("glow", int(50 * strength), at + Vector3(0, 0.2, 0), {"spread": 80.0, "speed": [4.0, 13.0], "fall": 17.0, "drag": 1.5, "life": [0.3, 0.9], "size": [0.03, 0.07], "long": 1.8, "floor": at.y, "colours": [BOLT * 1.5, Color(2.0, 2.2, 2.6)]})
	b.throw("puff", 9, at + Vector3(0, 0.3, 0), {"spread": 60.0, "speed": [0.4, 1.6], "out": [0.5, 1.6], "round": 0.4, "fall": -0.9, "drag": 1.8, "life": [0.8, 1.6], "size": [0.25, 0.55], "delay": 0.1, "colours": [Color(0.42, 0.42, 0.45), Color(0.55, 0.54, 0.52)], "thick": 0.8})
	b.throw("shard", 12, at + Vector3(0, 0.1, 0), {"spread": 60.0, "speed": [2.5, 7.0], "fall": 16.0, "life": [0.5, 1.0], "size": [0.05, 0.14], "spin": 3.0, "floor": at.y + 0.03, "colours": SliceFx.earth_at(lv, at)})


## Small sparks that run out over the ground, or over water.
static func crackle(lv: SliceLevel, at: Vector3, r: float, many: int) -> void:
	for i in many:
		var a := TAU * (i + randf()) / many
		var p := at + Vector3(0, 0.12, 0)
		var q := p + Vector3(sin(a), 0, cos(a)) * r * randf_range(0.6, 1.0)
		q.y = maxf(lv.height_at(q.x, q.z), minf(SliceCountry.WATER, at.y)) + 0.10
		SliceBolt.strike(lv, p, q, 0.12, randf_range(0.16, 0.34), 1)


## Step 2. It runs along bronze or a channel: a list of points. It takes metres / 26 seconds; `there` is called at the end.
static func run(lv: SliceLevel, path: Array, there := Callable()) -> float:
	var late := 0.0
	for i in path.size() - 1:
		var a: Vector3 = path[i]
		var b: Vector3 = path[i + 1]
		var parts := maxi(1, ceili(a.distance_to(b) / 2.5))
		for j in parts:
			var p := a.lerp(b, float(j) / parts)
			var q := a.lerp(b, float(j + 1) / parts)
			later(lv, late + 0.001, func() -> void:
				SliceBolt.strike(lv, p, q, 0.13, 0.34, 1)
				SliceBolt.strike(lv, p, q, 0.06, 0.5, 1)
				light(lv, q + Vector3(0, 0.6, 0), Color(0.55, 0.75, 1.0), 3.0, 6.0, 0.4)
				SliceBits.of(lv).throw("glow", 7, q, {"spread": 80.0, "speed": [1.5, 5.0], "fall": 13.0, "drag": 1.0, "life": [0.25, 0.6], "size": [0.025, 0.05], "long": 1.6, "colours": [BOLT * 1.5]}))
			late += p.distance_to(q) / 26.0
	if there.is_valid():
		later(lv, late + 0.001, there)
	return late


## Water that carries it, r metres round `at`, for a while.
static func live_water(lv: SliceLevel, at: Vector3, r: float, secs: float) -> SliceWonderStay:
	var n := SliceWonderStay.new()
	n.begin(lv, at)
	n.lamp(Color(0.5, 0.72, 1.0), 3.0, r * 2.2)
	n.every(0.07, func() -> void:
		var a := n.global_position + Vector3(randf_range(-1, 1), 0.06, randf_range(-1, 1)) * Vector3(r * 0.75, 1, r * 0.75)
		var q := a + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * r * 0.6
		if lv.height_at(a.x, a.z) < a.y + 0.05 and lv.height_at(q.x, q.z) < a.y + 0.05:
			SliceBolt.strike(lv, a, q, 0.05, 0.2, 1)
		if randf() < 0.3:
			SliceBits.of(lv).throw("drop", 3, a, {"spread": 25.0, "speed": [1.5, 3.5], "fall": 11.0, "life": [0.3, 0.6], "size": [0.03, 0.07], "colours": FOAM}))
	n.ends_in(secs)
	return n


## Step 3. Lightning held in something: follow `on` (his mace) until end(). `at`: where on it, or a Callable that says where.
static func held_bolt(lv: SliceLevel, on: Node3D, at: Variant = Vector3.ZERO) -> SliceWonderStay:
	var n := SliceWonderStay.new()
	n.begin(lv, on.global_position)
	n.follow(on, at)
	n.lamp(Color(0.55, 0.75, 1.0), 2.6, 6.0)
	n.every(0.055, func() -> void:
		var p := n.global_position
		var a := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized() * 0.34
		SliceBolt.strike(lv, p + a, p + a.rotated(Vector3.UP, randf_range(1.2, 2.6)) * 1.1, 0.13, 0.16, 1)
		if randf() < 0.12: # it seeks the ground
			SliceBolt.strike(lv, p, _on_land(lv, p + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)), 0.05), 0.12, 0.18, 1)
		SliceBits.of(lv).throw("glow", 1, p, {"spread": 180.0, "speed": [0.6, 2.4], "fall": 6.0, "life": [0.2, 0.5], "size": [0.02, 0.045], "long": 1.5, "colours": [BOLT * 1.5]}))
	return n


# ------------------------------------------------------------------ Surya: sunlight
## Step 1. A small sun, carried or left behind: see SliceGlory.sun. Where the light lands:
static func daybreak(lv: SliceLevel, at: Vector3, r: float) -> void:
	var s := SliceFlow.new()
	for i in 14: # rays that open like a flower, lying low over the ground
		var a := TAU * (i + randf_range(-0.25, 0.25)) / 22.0
		var d := Vector3(cos(a), 0, sin(a))
		var way := PackedVector3Array()
		var far := r * (1.0 if i % 2 == 0 else 0.68)
		for j in 10:
			var u := j / 9.0
			var p := d * lerpf(0.4, far, u)
			p.y = lv.height_at(at.x + p.x, at.z + p.z) - at.y + 0.12 + 0.75 * sin(u * PI) * (0.5 + 0.5 * (i % 2))
			way.append(p)
		s.line(way, 0.13 if i % 2 == 0 else 0.08, 0.08 * (i % 3))
	s.lay(lv, at, SUN, 0.7, {"tail": 0.8, "dark": 0.55, "heart": 1.0, "torn": 0.6, "much": 0.8})
	SliceBits.of(lv).throw("glow", 46, at + Vector3(0, 1.0, 0), {"spread": 180.0, "speed": [1.0, 6.0], "round": 0.6, "fall": -0.5, "drag": 2.6, "life": [0.7, 1.8], "size": [0.025, 0.06], "colours": [SUN * 1.5, Color(1.9, 1.6, 1.0)]})
	SliceGodFx.daylight(lv, at, r * 1.4, Color(1.0, 0.74, 0.36), 1.5)
	light(lv, at + Vector3(0, 1.6, 0), Color(1.0, 0.78, 0.44), 4.5, r * 2.6, 1.3, 0.1)


## Step 3. Light that shows what is real runs outward from `at` over the ground. Call what it uncovers when it arrives: seconds = distance / 9.
static func truth(lv: SliceLevel, at: Vector3, r: float) -> void:
	SliceGround.spread(lv, at, r, Color(1.5, 1.05, 0.45), r / 9.0, 0.9, 0.10, true)
	light(lv, at + Vector3(0, 2.0, 0), Color(1.0, 0.8, 0.5), 5.0, r * 1.6, r / 9.0 + 1.2, 0.25)
	later(lv, 0.15, func() -> void:
		SliceBits.of(lv).throw("glow", 80, at + Vector3(0, 0.2, 0), {"spread": 25.0, "speed": [0.3, 1.2], "round": r * 0.9, "high": 0.6, "fall": -0.5, "drag": 0.8, "life": [0.9, 2.2], "size": [0.025, 0.055], "delay": r / 9.0, "colours": [SUN * 1.5, Color(1.9, 1.6, 1.0)]}))


## Something false comes apart in the light: motes of gold, and grey threads that blow away.
static func untrue(lv: SliceLevel, at: Vector3, wide: float, high: float) -> void:
	var b := SliceBits.of(lv)
	b.throw("puff", 26, at, {"spread": 60.0, "speed": [0.3, 1.2], "round": wide * 0.5, "high": high, "fall": -0.8, "drag": 1.0, "life": [0.7, 1.5], "size": [0.25, 0.6], "colours": [Color(0.42, 0.36, 0.48), Color(0.62, 0.55, 0.50)], "thick": 0.8})
	b.throw("glow", 60, at, {"spread": 40.0, "speed": [0.5, 2.6], "round": wide * 0.5, "high": high, "fall": -0.9, "drag": 1.0, "life": [0.7, 1.8], "size": [0.025, 0.065], "colours": [SUN * 1.5]})


# ------------------------------------------------------------------ Agni: fire
## Fire bursts here: tongues that leap out low, fire that turns to smoke, embers, a burnt place.
static func fireburst(lv: SliceLevel, at: Vector3, r: float) -> void:
	var b := SliceBits.of(lv)
	b.throw("billow", 13, at + Vector3(0, 0.5, 0), {"spread": 75.0, "speed": [1.2, 3.6], "out": [r * 0.5, r * 1.6], "round": r * 0.18, "fall": -2.2, "drag": 2.6, "life": [0.6, 1.15], "size": [r * 0.17, r * 0.30], "colours": [FIRE, Color(1.5, 0.42, 0.05)]})
	b.throw("flame", 26, at + Vector3(0, 0.1, 0), {"spread": 40.0, "speed": [1.5, 4.5], "out": [r * 1.0, r * 3.0], "round": r * 0.25, "fall": -1.0, "drag": 3.0, "life": [0.3, 0.7], "size": [0.28, 0.62], "colours": [FIRE, Color(1.6, 0.62, 0.10)]})
	b.throw("glow", 46, at + Vector3(0, 0.4, 0), {"spread": 75.0, "speed": [3.0, 11.0], "round": r * 0.3, "fall": 9.0, "drag": 1.5, "life": [0.5, 1.6], "size": [0.03, 0.075], "long": 1.4, "floor": at.y + 0.04, "colours": [FIRE * 1.5, Color(2.2, 1.5, 0.7)]})
	b.throw("puff", 12, at + Vector3(0, 0.9, 0), {"spread": 40.0, "speed": [0.8, 2.2], "round": r * 0.5, "fall": -1.3, "drag": 1.4, "life": [1.0, 2.0], "size": [0.35, 0.7], "delay": 0.4, "colours": [Color(0.20, 0.17, 0.16), Color(0.30, 0.24, 0.20)], "thick": 0.6})
	light(lv, at + Vector3(0, 1.2, 0), Color(1.0, 0.52, 0.18), 7.0, r * 4.0, 0.9)
	SliceFx.stain(lv, at, r * 1.6, true)


## Step 1. Fire that runs along rope, oil or dry wood through these points, `speed` metres a second.
## It burns behind itself for `burns` seconds. Returns how long it runs; `there` is called at the end.
static func fuse(lv: SliceLevel, path: Array, speed := 5.0, burns := 1.6, there := Callable()) -> float:
	var n := SliceWonderStay.new()
	n.begin(lv, path[0])
	n.lamp(Color(1.0, 0.55, 0.2), 3.2, 7.0)
	var long := 0.0
	for i in path.size() - 1:
		long += (path[i] as Vector3).distance_to(path[i + 1])
	var on := func(m: float) -> Vector3:
		for i in path.size() - 1:
			var d: float = (path[i] as Vector3).distance_to(path[i + 1])
			if m <= d:
				return (path[i] as Vector3).move_toward(path[i + 1], m)
			m -= d
		return path[-1]
	n.moves(func(t: float) -> Vector3: return on.call(minf(t * speed, long)))
	n.every(0.05, func() -> void:
		var b := SliceBits.of(lv)
		var gone := minf(n.t * speed, long)
		if n.t * speed < long:
			b.throw("flame", 3, on.call(gone), {"spread": 40.0, "speed": [0.5, 1.8], "round": 0.10, "fall": -1.5, "drag": 1.6, "life": [0.35, 0.6], "size": [0.24, 0.42], "colours": [Color(1.6, 0.66, 0.12)]})
			b.throw("glow", 2, on.call(gone), {"spread": 70.0, "speed": [1.0, 3.5], "fall": 5.0, "drag": 1.0, "life": [0.4, 1.0], "size": [0.025, 0.05], "colours": [FIRE * 1.5]})
		var back := maxf(0.0, (n.t - burns) * speed)
		if back < gone: # the way it has come burns lower
			for i in clampi(int((gone - back) * 0.6), 1, 6):
				b.throw("flame", 1, on.call(randf_range(back, gone)), {"spread": 20.0, "speed": [0.2, 0.8], "round": 0.08, "fall": -1.2, "drag": 1.5, "life": [0.3, 0.55], "size": [0.13, 0.26], "colours": [FIRE]}))
	n.ends_in(long / speed + burns)
	if there.is_valid():
		later(lv, long / speed, there)
	return long / speed


## Step 2. He calls a fire back: it leaves `from`, flies in a bow, and lands in the hand. to: a Callable that says where his hand is.
static func call_fire(lv: SliceLevel, from: Vector3, to: Callable, there := Callable()) -> void:
	var secs := clampf(from.distance_to(to.call()) / 15.0, 0.35, 0.9)
	var n := SliceWonderStay.new()
	n.begin(lv, from)
	n.lamp(Color(1.0, 0.55, 0.2), 3.5, 7.0)
	n.moves(func(t: float) -> Vector3:
		var k := smoothstep(0.0, 1.0, clampf(t / secs, 0.0, 1.0))
		return from.lerp(to.call(), k) + Vector3(0, sin(k * PI) * 1.3, 0))
	n.every(0.02, func() -> void:
		SliceBits.of(lv).throw("flame", 2, n.global_position, {"spread": 60.0, "speed": [0.3, 1.2], "round": 0.10, "fall": -1.0, "drag": 2.0, "life": [0.22, 0.42], "size": [0.22, 0.36], "colours": [FIRE, Color(1.6, 0.66, 0.12)]}))
	n.ends_in(secs)
	var b := SliceBits.of(lv)
	b.throw("puff", 8, from, {"spread": 30.0, "speed": [0.4, 1.2], "round": 0.2, "fall": -1.0, "drag": 1.2, "life": [0.8, 1.6], "size": [0.2, 0.4], "colours": [Color(0.40, 0.37, 0.35)], "thick": 0.7}) # what was burning only smokes now
	if there.is_valid():
		later(lv, secs, there)


## Fire that lies in his hand (or on anything): follow it until end().
static func held_fire(lv: SliceLevel, on: Node3D, at: Variant = Vector3.ZERO, size := 1.0) -> SliceWonderStay:
	var n := SliceWonderStay.new()
	n.begin(lv, on.global_position)
	n.follow(on, at)
	n.lamp(Color(1.0, 0.55, 0.2), 2.6, 7.0 * size)
	n.every(0.045, func() -> void:
		var b := SliceBits.of(lv)
		b.throw("flame", 1, n.global_position, {"spread": 25.0, "speed": [0.3, 1.0], "round": 0.06 * size, "fall": -1.6, "drag": 1.5, "life": [0.28, 0.5], "size": [0.20 * size, 0.34 * size], "colours": [FIRE, Color(1.6, 0.66, 0.12)]})
		if randf() < 0.25:
			b.throw("glow", 1, n.global_position, {"spread": 40.0, "speed": [0.6, 1.8], "fall": -1.0, "drag": 1.0, "life": [0.5, 1.1], "size": [0.02, 0.04], "colours": [FIRE * 1.5]}))
	return n


## Step 3. A ring of fire round `at`: it runs round once, stands r metres off, and throws every shadow outward.
static func fire_ring(lv: SliceLevel, at: Vector3, r := 4.0, secs := 6.0) -> SliceWonderStay:
	var n := SliceWonderStay.new()
	n.begin(lv, at)
	var l := n.lamp(Color(1.0, 0.56, 0.22), 6.0, r * 4.5)
	l.shadow_enabled = true
	l.position.y = 1.3
	var from := randf() * TAU
	n.every(0.04, func() -> void:
		var b := SliceBits.of(lv)
		var closed := minf(n.t / 0.45, 1.0)
		for i in int(4 + r * 1.6):
			var a := from + randf() * TAU * closed
			var p := _on_land(lv, n.global_position + Vector3(cos(a), 0, sin(a)) * r * randf_range(0.95, 1.05), 0.0)
			b.throw("flame", 1, p, {"dir": Vector3.UP, "spread": 14.0, "speed": [0.5, 1.6], "fall": -1.8, "drag": 1.2, "life": [0.35, 0.65], "size": [0.28, 0.55], "colours": [FIRE, Color(1.6, 0.62, 0.10)]})
		if randf() < 0.6:
			var a := from + randf() * TAU * closed
			b.throw("glow", 1, _on_land(lv, n.global_position + Vector3(cos(a), 0, sin(a)) * r, 0.4), {"spread": 25.0, "speed": [1.0, 2.6], "fall": -0.8, "drag": 0.6, "life": [0.7, 1.5], "size": [0.025, 0.05], "colours": [FIRE * 1.5]}))
	if secs > 0.0:
		n.ends_in(secs)
	return n


# ------------------------------------------------------------------ Varuna: rain
## Steps 1 to 3. A cloud that rains, r metres wide, `high` over the ground. Move the node and it goes along.
## heavy: 0.5 a shower, 1 rain, 1.6 a cloudburst on the mountain.
static func cloud(lv: SliceLevel, at: Vector3, r := 3.5, high := 4.9, heavy := 1.0) -> SliceRainCloud:
	var n := SliceRainCloud.new()
	n.lv = lv
	n.r = r
	n.high = high
	n.heavy = heavy
	lv.add_child(n)
	n.global_position = at
	return n


# ------------------------------------------------------------------ Saagara: the sea
## Water thrown up where something falls in, or a wave breaks: a torn crown, drops, foam. size: metres.
static func splash(lv: SliceLevel, at: Vector3, size := 1.0) -> void:
	var s := SliceFlow.new()
	for i in 13:
		var a := TAU * (i + randf_range(-0.3, 0.3)) / 13.0
		var d := Vector3(cos(a), 0, sin(a))
		var up := randf_range(0.8, 1.6)
		var out := randf_range(0.5, 1.0)
		var way := PackedVector3Array()
		for j in 10:
			var u := j / 9.0
			way.append((d * (0.28 + out * u) + Vector3(0, up * 4.0 * u * (1.0 - u) * 0.75, 0)) * size)
		s.line(way, randf_range(0.10, 0.2) * size, randf_range(0.0, 0.2))
	s.lay(lv, at, Color(0.55, 0.86, 0.94), 0.55 + 0.12 * size, {"tail": 0.7, "dark": 0.5, "heart": 1.0, "torn": 0.9})
	var b := SliceBits.of(lv)
	b.throw("drop", int(clampf(26 * size, 12, 90)), at, {"spread": 38.0, "speed": [2.5 * sqrt(size), 6.0 * sqrt(size)], "round": 0.35 * size, "fall": 12.0, "life": [0.5, 1.1], "size": [0.03, 0.09], "long": 0.8, "floor": at.y - 0.1, "colours": FOAM})
	b.throw("puff", int(6 + 4 * size), at + Vector3(0, 0.2, 0), {"spread": 55.0, "speed": [0.5, 2.0 * size], "round": 0.5 * size, "fall": 2.0, "drag": 1.6, "life": [0.4, 0.9], "size": [0.22 * size, 0.42 * size], "colours": [Color(0.90, 0.97, 0.98)], "thick": 0.7})
	if at.y < SliceCountry.WATER + 0.4 or lv.world.pond_at(at.x, at.z) > 0.0:
		b.ripple(at + Vector3(0, 0.03, 0), 2.6 * size)


## Step 3. A pillar of water that carries what lies on it. rise(y) sends its top to y metres over its foot; end() lets it fall.
static func pillar(lv: SliceLevel, at: Vector3, r := 1.6, high := 5.0) -> SliceWaterPillar:
	var n := SliceWaterPillar.new()
	n.lv = lv
	n.r = r
	lv.add_child(n)
	n.global_position = at
	n.rise(high)
	return n


## What the sea has lifted: water runs off a stone that floats. Call it about ten times a second.
static func drips(lv: SliceLevel, at: Vector3, wide: float, low: float) -> void:
	SliceBits.of(lv).throw("drop", 3, at, {"dir": Vector3.DOWN, "spread": 5.0, "speed": [0.1, 0.6], "round": wide * 0.5, "fall": 9.0, "life": [0.5, 1.0], "size": [0.03, 0.07], "long": 1.4, "floor": low, "colours": FOAM})


# ------------------------------------------------------------------ Garuda: wings
## Step 1. Warm air that rises here, r wide and high metres tall: it carries wings. Stays until end().
static func warm_air(lv: SliceLevel, at: Vector3, r := 2.5, high := 14.0) -> SliceWonderStay:
	var n := SliceWonderStay.new()
	n.begin(lv, at)
	var s := SliceFlow.new()
	for i in 22: # it climbs in long threads side by side, swaying a little, never across one another
		var a := TAU * (i + randf_range(-0.25, 0.25)) / 22.0
		var low := randf_range(0.0, 0.35) * high
		var long := randf_range(0.4, 0.6) * high
		var out := r * randf_range(0.55, 1.0)
		var way := PackedVector3Array()
		for k in 18:
			var u := k / 17.0
			var y := low + long * u
			way.append(Vector3(cos(a + 0.05 * y), 0, sin(a + 0.05 * y)) * (out + 0.03 * y) + Vector3(0.12 * sin(y * 1.1 + a), y, 0.12 * cos(y * 0.9 + a)))
		s.line(way, randf_range(0.018, 0.034), randf())
	n.flows.append(s.lay(n, at, Color(1.1, 0.92, 0.62), 0.0, {"loops": 0.6, "tail": 0.7, "dark": 0.6, "much": 0.6, "torn": 0.5}))
	n.every(0.16, func() -> void:
		SliceBits.of(lv).throw("leaf", 1, n.global_position, {"dir": Vector3.UP, "spread": 8.0, "speed": [3.5, 6.0], "round": r, "fall": -1.2, "drag": 0.5, "life": [1.4, 2.6], "size": [0.09, 0.17], "spin": 1.0, "colours": LEAVES}))
	return n


## Step 2. One beat of the wings: the air goes down and out, two or three feathers are lost.
static func wing_beat(lv: SliceLevel, at: Vector3, strength := 1.0) -> void:
	var s := SliceFlow.new()
	for i in 8:
		var a := TAU * (i + randf_range(-0.2, 0.2)) / 8.0
		var d := Vector3(cos(a), 0, sin(a))
		var way := PackedVector3Array()
		for j in 12:
			var u := j / 11.0
			way.append(d * lerpf(0.5, 2.6 * strength, u) + Vector3(0, 0.4 - 1.9 * u * strength + 0.5 * smoothstep(0.6, 1.0, u), 0))
		s.line(way, 0.08, 0.1 * (i % 3))
	s.lay(lv, at, Color(1.15, 1.0, 0.74), 0.45, {"tail": 0.6, "dark": 0.5, "much": 0.7})
	feathers(lv, at, 3)
	var ground := lv.height_at(at.x, at.z)
	if at.y - ground < 3.5:
		SliceBits.of(lv).throw("puff", 14, Vector3(at.x, ground + 0.15, at.z), {"spread": 20.0, "speed": [0.1, 0.6], "ring": 0.6, "out": [3.0, 7.0], "fall": -0.3, "drag": 3.0, "life": [0.5, 1.0], "size": [0.2, 0.45], "colours": SliceFx.earth_at(lv, Vector3(at.x, ground, at.z)), "thick": 0.8})


static func feathers(lv: SliceLevel, at: Vector3, many: int) -> void:
	SliceBits.of(lv).throw("leaf", many, at + Vector3(0, 0.6, 0), {"spread": 100.0, "speed": [0.6, 2.4], "round": 0.8, "fall": 0.9, "drag": 1.6, "life": [1.4, 2.6], "size": [0.22, 0.34], "spin": 0.5, "colours": [Color(0.98, 0.80, 0.38), Color(0.95, 0.66, 0.22)]})


## Step 3. Where the swoop comes down: gold lines fall in from above, air bursts out along the ground.
static func swoop(lv: SliceLevel, from: Vector3, to: Vector3) -> void:
	var s := SliceFlow.new()
	var side := (to - from).normalized().cross(Vector3.UP).normalized()
	for i in 5:
		var way := PackedVector3Array()
		var o := side * (i - 2) * 0.55
		for j in 14:
			var u := j / 13.0
			way.append(from.lerp(to, u) - from + o * (0.4 + 0.6 * sin(u * PI)) + Vector3(0, -1.2 * sin(u * PI), 0))
		s.line(way, 0.16 if i == 2 else 0.09, 0.06 * absi(i - 2))
	s.lay(lv, from, WING, 0.5, {"tail": 0.6, "dark": 0.4})
	later(lv, 0.24, func() -> void: wing_beat(lv, to + Vector3(0, 1.0, 0), 1.5))


# ------------------------------------------------------------------ Vishvakarma: stone
## Steps 1 to 3. The ground opens and stone comes up, wide x deep metres: gold lines run round the place first, then earth and dust.
static func stone_rises(lv: SliceLevel, at: Vector3, wide := 1.9, deep := 1.9, yaw := 0.0) -> void:
	var s := SliceFlow.new()
	var turn := Basis(Vector3.UP, yaw)
	for k in 2: # the builder draws his plan on the ground
		var o := 0.12 + 0.3 * k
		var c := [Vector3(-wide * 0.5 - o, 0, -deep * 0.5 - o), Vector3(wide * 0.5 + o, 0, -deep * 0.5 - o), Vector3(wide * 0.5 + o, 0, deep * 0.5 + o), Vector3(-wide * 0.5 - o, 0, deep * 0.5 + o)]
		for i in 4:
			var way := PackedVector3Array()
			for j in 9:
				var p: Vector3 = turn * (c[i] as Vector3).lerp(c[(i + 1) % 4], j / 8.0)
				p.y = maxf(lv.height_at(at.x + p.x, at.z + p.z) - at.y, 0.0 if at.y <= SliceCountry.WATER + 0.1 else -2.0) + 0.09
				way.append(p)
			s.line(way, 0.075 - 0.03 * k, 0.12 * k)
	s.lay(lv, at, STONE, 0.5, {"tail": 1.1, "dark": 0.45, "torn": 0.45})
	var b := SliceBits.of(lv)
	var earth := SliceFx.earth_at(lv, at)
	b.throw("shard", 28, at + Vector3(0, 0.1, 0), {"spread": 55.0, "speed": [2.0, 5.5], "out": [0.8, 2.4], "round": wide * 0.55, "fall": 15.0, "life": [0.5, 1.1], "size": [0.07, 0.22], "spin": 2.0, "floor": at.y + 0.03, "colours": earth})
	b.throw("puff", 22, at + Vector3(0, 0.2, 0), {"spread": 40.0, "speed": [0.4, 1.6], "ring": wide * 0.55, "out": [1.2, 3.4], "fall": -0.2, "drag": 2.2, "life": [0.7, 1.5], "size": [0.28, 0.6], "colours": earth})


static var _blocks := {}

## The stone itself: its foot lies at 0 and goes 0.8 m deeper, its top at `high`. set_glow() from 1 to 0 while it is new.
static func stone_block(lv: SliceLevel, high: float, wide := 1.9, deep := 1.9) -> MeshInstance3D:
	var key := Vector3(wide, high, deep)
	if not _blocks.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# how far the side stands back, metres under the top: cap, lotus moulding, neck, body, plinth
		var side := [[0.0, 0.0], [0.0, 0.18], [0.03, 0.20], [0.11, 0.40], [0.07, 0.42], [0.07, 0.50], [0.12, 0.54], [0.12, maxf(high - 0.26, 0.56)], [0.03, maxf(high - 0.18, 0.6)], [0.03, high + 0.8]]
		for i in 4:
			var turn := Basis(Vector3.UP, TAU * i / 4.0)
			var out := (wide if i % 2 == 1 else deep) * 0.5
			var along := (deep if i % 2 == 1 else wide) * 0.5
			for j in side.size() - 1:
				var a: Array = side[j]
				var b: Array = side[j + 1]
				for q in [[-1, a], [1, a], [1, b], [-1, a], [1, b], [-1, b]]:
					var x: float = q[0] * (along - q[1][0])
					st.set_uv(Vector2(x + i * 1.3, q[1][1]))
					st.set_uv2(Vector2(q[1][1], along))
					st.set_smooth_group(-1)
					st.add_vertex(turn * Vector3(x, high - q[1][1], out - q[1][0]))
		for q in [[-1, -1], [1, -1], [1, 1], [-1, -1], [1, 1], [-1, 1]]:
			var p := Vector3(q[0] * wide * 0.5, high, q[1] * deep * 0.5)
			st.set_uv(Vector2(p.x, p.z))
			st.set_uv2(Vector2(-1, minf(wide, deep) * 0.5))
			st.set_smooth_group(-1)
			st.add_vertex(p)
		st.generate_normals()
		_blocks[key] = st.commit()
	var m := ShaderMaterial.new()
	m.shader = preload("res://slice/gifts/raised_stone.gdshader")
	m.set_shader_parameter("wall", lv._tex("rabdentse_ruins_wall/rabdentse_ruins_wall_diff_1k.jpg"))
	m.set_shader_parameter("noise", SliceArena._smoke())
	var n := MeshInstance3D.new()
	n.mesh = _blocks[key]
	n.material_override = m
	n.set_meta("dressed", true)
	return n


static func set_glow(block: MeshInstance3D, k: float) -> void:
	(block.material_override as ShaderMaterial).set_shader_parameter("glow", k)


## A stone goes back, or breaks: high metres of it.
static func stone_falls(lv: SliceLevel, at: Vector3, wide := 1.9, high := 2.0) -> void:
	var b := SliceBits.of(lv)
	var pale := [Color(0.62, 0.55, 0.45), Color(0.50, 0.44, 0.36), Color(0.74, 0.66, 0.54)]
	b.throw("shard", 54, at + Vector3(0, 0.1, 0), {"spread": 70.0, "speed": [0.5, 3.0], "round": wide * 0.5, "high": high, "fall": 15.0, "drag": 0.3, "life": [0.8, 1.5], "size": [0.12, 0.40], "spin": 1.4, "floor": at.y + 0.05, "colours": pale})
	b.throw("puff", 30, at + Vector3(0, 0.3, 0), {"spread": 60.0, "speed": [0.5, 1.8], "out": [0.6, 2.4], "round": wide * 0.5, "high": high * 0.7, "fall": -0.1, "drag": 1.8, "life": [0.8, 1.7], "size": [0.35, 0.75], "colours": pale})


# ------------------------------------------------------------------ the Ashvins: the twin
## Step 1. Somebody made of dawn light steps out of the air here, or goes.
static func twin_comes(lv: SliceLevel, at: Vector3, goes := false) -> void:
	var s := SliceFlow.new()
	for i in 6:
		var r := randf_range(0.45, 0.75)
		s.coil(r if goes else r * 2.2, 0.1 if goes else 2.3, r * 0.4 if goes else r, 2.6 if goes else 0.15, 1.1, TAU * i / 6.0, 0.075, 0.07 * i)
	s.lay(lv, at, TWIN, 0.6, {"tail": 0.6, "dark": 0.45})
	SliceBits.of(lv).throw("glow", 34, at, {"spread": 40.0, "speed": [0.4, 2.0], "round": 0.5, "high": 1.9, "fall": -0.8, "drag": 1.4, "life": [0.5, 1.3], "size": [0.025, 0.06], "colours": [TWIN * 1.5, Color(1.9, 1.6, 1.1)]})
	light(lv, at + Vector3(0, 1.4, 0), Color(1.0, 0.82, 0.5), 3.0, 5.0, 0.7, 0.1)


## Step 2. They change places: two strokes of light pass each other in the air between them.
static func change_places(lv: SliceLevel, a: Vector3, b: Vector3) -> void:
	var s := SliceFlow.new()
	var side := (b - a).normalized().cross(Vector3.UP)
	for k in 2:
		var from := Vector3.ZERO if k == 0 else b - a
		var to := b - a if k == 0 else Vector3.ZERO
		for i in 3:
			var way := PackedVector3Array()
			for j in 22:
				var u := j / 21.0
				way.append(from.lerp(to, u) + Vector3(0, 0.9 + 0.25 * i + 0.5 * sin(u * PI), 0) + side * sin(u * PI) * (0.7 + 0.2 * i) * (1.0 if k == 0 else -1.0))
			s.line(way, 0.15 if i == 1 else 0.07, 0.06 * i)
	s.lay(lv, a, TWIN, 0.5, {"tail": 0.55, "dark": 0.42})
	for p in [a, b]:
		SliceBits.of(lv).throw("glow", 20, p, {"spread": 60.0, "speed": [0.5, 2.6], "round": 0.4, "high": 1.7, "fall": -0.6, "drag": 1.8, "life": [0.4, 1.0], "size": [0.025, 0.06], "colours": [TWIN * 1.5]})
		light(lv, p + Vector3(0, 1.3, 0), Color(1.0, 0.82, 0.5), 2.6, 5.0, 0.5)


## Step 3. Both do the same thing at the same moment: a thread of light springs from one to the other, and both places ring.
static func same_moment(lv: SliceLevel, a: Vector3, b: Vector3) -> void:
	change_places(lv, a, b)
	for p in [a, b]:
		SliceBits.of(lv).wave(p + Vector3(0, 0.12, 0), 2.4, TWIN, 0.45, true, 0.8)
