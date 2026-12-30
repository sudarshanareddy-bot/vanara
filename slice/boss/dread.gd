class_name SliceDread
extends RefCounted
## What the special moves of bosses and the magic of sorcerers look like, each in his own
## colour (SliceStreak.BOSSES). Only looks: who is hit is decided in lord.gd, arts.gd, demon.gd.
## The rule: the warning on the ground stays charcoal and ember for everybody; colour comes with the blow.

const SMOKE := [Color(0.17, 0.145, 0.14), Color(0.27, 0.235, 0.22)]
const HEX := Color(0.85, 0.32, 1.45) ## sorcerers


## A ring that runs out along the ground: the earth cracks and jumps. shake() keeps it at r metres.
static func quake(lv: SliceLevel, at: Vector3, far: float, tint: Color) -> MeshInstance3D:
	var n := SliceGround.lay(lv, at, far, tint.lerp(Color(1.8, 0.45, 0.06), 0.65), 0.05, true, 2.8)
	n.set_meta("far", far)
	n.set_meta("at", at)
	return n


static func shake(n: MeshInstance3D, lv: SliceLevel, r: float, was: float) -> void:
	var far: float = n.get_meta("far")
	var at: Vector3 = n.get_meta("at")
	var m: ShaderMaterial = n.material_override
	m.set_shader_parameter("front", clampf(r / far, 0.0, 1.0))
	m.set_shader_parameter("gone", smoothstep(0.8, 1.0, r / far))
	if floori(r / 0.7) == floori(was / 0.7):
		return
	var earth: Array = SliceFx.earth_at(lv, at)
	var b := SliceBits.of(lv)
	var many := clampi(int(r * 3.0), 10, 44)
	for i in many:
		var a := TAU * (i + randf()) / many
		var p := at + Vector3(cos(a), 0, sin(a)) * r
		p.y = lv.height_at(p.x, p.z)
		var way := Vector3(cos(a), 1.4, sin(a))
		if p.y < SliceCountry.WATER: # over the sea it is a wave
			p.y = SliceCountry.WATER + 0.1
			b.throw("puff", 2, p, {"dir": way, "spread": 16.0, "speed": [1.2, 2.4], "fall": 4.0, "drag": 1.8, "life": [0.35, 0.65], "size": [0.35, 0.65], "colours": [Color(0.40, 0.46, 0.47)], "thick": 0.8})
			b.throw("drop", 2, p, {"dir": way, "spread": 20.0, "speed": [2.4, 4.6], "fall": 11.0, "life": [0.4, 0.8], "size": [0.04, 0.09], "long": 0.8, "colours": SliceWonder.FOAM})
			continue
		b.throw("puff", 1, p + Vector3(0, 0.12, 0), {"dir": way, "spread": 14.0, "speed": [1.4, 2.6], "fall": 3.0, "drag": 2.2, "life": [0.25, 0.5], "size": [0.16, 0.36], "colours": [earth[0].darkened(0.25), earth[1].darkened(0.1)], "thick": 0.8})
		if i % 2 == 0:
			b.throw("shard", 1, p, {"dir": way, "spread": 20.0, "speed": [2.2, 4.4], "fall": 13.0, "life": [0.4, 0.7], "size": [0.07, 0.17], "spin": 2.5, "colours": [earth[0].darkened(0.35), earth[1].darkened(0.45)]})


## Fire that tears along a line on the ground.
static func fire_lane(lv: SliceLevel, from: Vector3, dir: Vector3, far: float, wide: float, tint: Color, cold := false) -> void:
	var b := SliceBits.of(lv)
	var hot := tint if cold else Color(1.6, 0.62, 0.12).lerp(tint, 0.35)
	var n := int(far / 1.0)
	for i in n:
		var p := from + dir * (1.4 + i * 1.0)
		p.y = lv.height_at(p.x, p.z)
		var late := 0.008 * i + 0.001
		SliceWonder.later(lv, late, func() -> void:
			b.throw("flame", 3, p + Vector3(0, 0.1, 0), {"dir": Vector3.UP + dir * 0.35, "spread": 14.0, "speed": [2.0, 4.2], "round": wide * 0.24, "fall": -1.0, "drag": 3.0, "life": [0.28, 0.55], "size": [0.36, 0.66], "colours": [hot, hot * 0.75 if cold else Color(1.5, 0.42, 0.08)]})
			b.throw("glow", 2, p, {"spread": 40.0, "speed": [2.0, 6.0], "round": wide * 0.3, "fall": 5.0, "drag": 1.0, "life": [0.4, 1.0], "size": [0.03, 0.06], "colours": [hot * 1.5]})
			b.throw("puff", 1, p + Vector3(0, 0.8, 0), {"spread": 20.0, "speed": [0.8, 1.8], "round": wide * 0.3, "fall": -1.0, "drag": 1.4, "life": [0.7, 1.3], "size": [0.35, 0.7], "delay": 0.2, "colours": SMOKE, "thick": 0.6}))
		SliceWonder.later(lv, late + 0.35, func() -> void: # it burns on a moment, low
			b.throw("flame", 1, p, {"spread": 14.0, "speed": [0.3, 0.9], "round": wide * 0.4, "fall": -1.0, "drag": 1.5, "life": [0.4, 0.8], "size": [0.22, 0.42], "colours": [hot]}))
	for k in 3:
		SliceWonder.light(lv, from + dir * far * (0.15 + 0.3 * k) + Vector3(0, 1.2, 0), tint.clamp() if cold else Color(1.0, 0.5, 0.18), 4.0, 8.0, 0.7, 0.05 + 0.08 * k)


## What his lanes are made of: fire, water that shoots up, lightning, or cold light.
static func lane(lv: SliceLevel, from: Vector3, dir: Vector3, far: float, wide: float, tint: Color, id: String, who: String) -> void:
	who = who.to_lower()
	if id.begins_with("spout"):
		for i in int(far / 2.4):
			var p := from + dir * (1.6 + i * 2.4)
			p.y = lv.height_at(p.x, p.z)
			SliceWonder.later(lv, 0.018 * i + 0.001, func() -> void: SliceWonder.splash(lv, p, wide * 0.62))
	elif id.begins_with("snake"):
		fire_lane(lv, from, dir, far, wide, Color(0.42, 1.25, 0.22), true)
	elif who.contains("indrajit") or who.contains("guardian") or id.begins_with("light"):
		var last := from + Vector3(0, 0.9, 0)
		for i in range(1, 6):
			var p := from + dir * far * i / 5.0
			p.y = lv.height_at(p.x, p.z) + 0.35
			var a := last
			SliceWonder.later(lv, 0.02 * i, func() -> void:
				SliceBolt.strike(lv, a, p, wide * 0.24, 0.42, 3, tint)
				SliceBolt.strike(lv, a, p, wide * 0.12, 0.30, 2, tint)
				SliceWonder.crackle(lv, p, wide * 0.8, 3)
				if i % 2:
					SliceWonder.light(lv, p + Vector3(0, 1, 0), tint.clamp(), 4.5, 8.0, 0.45, 0.03))
			last = p
	else:
		fire_lane(lv, from, dir, far, wide, tint)


## Something drags at him (or, away, blows against him). Called again and again while it lasts.
static func drag(lv: SliceLevel, him: Vector3, foe: Vector3, tint: Color, away := false) -> void:
	var a := foe if away else him
	var z := him + (him - foe).normalized() * 4.0 if away else foe
	var d := z - a
	var side := d.cross(Vector3.UP).normalized()
	var s := SliceFlow.new()
	for i in 9:
		var off := randf_range(-1.5, 1.5) * (1.0 if away else 0.6)
		var way := PackedVector3Array()
		for j in 16:
			var u := j / 15.0
			var p := d * u + side * (off * (1.0 - 0.8 * u if not away else 0.4 + u) + 0.26 * sin(u * 6.0 + i * 2.1))
			p.y = lv.height_at(a.x + p.x, a.z + p.z) - a.y + (0.15 + 0.9 * u * u if not away else 0.2 + 0.2 * i)
			way.append(p)
		s.line(way, 0.045 if away else 0.04, 0.09 * i)
	s.lay(lv, a, SliceWonder.WIND if away else tint, 0.55, {"tail": 0.5, "dark": 0.3 if not away else 0.45, "heart": 0.5 if away else 0.1, "much": 0.8})
	if away:
		SliceBits.of(lv).throw("puff", 4, a.lerp(him, randf()) + Vector3(0, 0.2, 0), {"dir": d, "spread": 14.0, "speed": [4.0, 8.0], "round": 1.2, "fall": -0.2, "drag": 1.6, "life": [0.5, 1.0], "size": [0.25, 0.5], "colours": SliceFx.earth_at(lv, him), "thick": 0.7})
	else:
		SliceBits.of(lv).throw("puff", 2, him.lerp(foe, randf() * 0.7) + Vector3(0, 0.1, 0), {"dir": d, "spread": 10.0, "speed": [2.0, 4.0], "round": 0.5, "fall": -0.1, "drag": 1.0, "life": [0.4, 0.8], "size": [0.16, 0.3], "colours": SMOKE, "thick": 0.6})


## He turns to smoke, or steps out of it: smoke that winds up round him, with lines of his colour in it.
static func veil(lv: SliceLevel, at: Vector3, high: float, tint: Color, size := 1.0) -> void:
	var s := SliceFlow.new()
	for i in 5:
		s.coil(0.75 * size, 0.1, 0.25 * size, high * 1.15, 1.1, TAU * i / 5.0, 0.07, 0.06 * i)
	s.lay(lv, at, tint, 0.7, {"tail": 0.5, "dark": 0.3, "heart": 0.5})
	var b := SliceBits.of(lv)
	b.throw("puff", int(16 * size), at + Vector3(0, high * 0.15, 0), {"spread": 35.0, "speed": [0.6, 2.6], "round": 0.4 * size, "high": high * 0.5, "fall": -0.9, "drag": 1.8, "life": [0.5, 1.2], "size": [0.22, 0.6], "spin": 0.4, "colours": SMOKE, "thick": 0.6})
	b.throw("glow", int(12 * size), at + Vector3(0, high * 0.4, 0), {"spread": 90.0, "speed": [0.5, 2.0], "round": 0.5, "high": high * 0.4, "fall": -0.6, "drag": 1.4, "life": [0.5, 1.1], "size": [0.025, 0.05], "colours": [tint * 1.4]})


## Those he calls come up out of a dark place on the ground.
static func called(lv: SliceLevel, at: Vector3, tint: Color) -> void:
	SliceGround.spread(lv, at, 1.9, tint, 0.35, 0.7, 0.3)
	veil(lv, at, 1.7, tint, 0.8)


## One who was never there flies apart.
static func false_one(lv: SliceLevel, at: Vector3, r: float, tint: Color) -> void:
	var b := SliceBits.of(lv)
	var s := SliceFlow.new()
	for i in 14: # splinters of light, no hoop
		var a := TAU * (i + randf() * 0.6) / 14.0
		var up := randf_range(-0.15, 0.7)
		var far := r * randf_range(0.6, 1.0)
		var way := PackedVector3Array()
		for j in 6:
			way.append(Vector3(cos(a), up, sin(a)) * far * j / 5.0)
		s.line(way, 0.10, randf() * 0.2)
	s.lay(lv, at + Vector3(0, 0.9, 0), tint, 0.32, {"tail": 0.5, "dark": 0.4})
	b.throw("shard", 30, at + Vector3(0, 0.8, 0), {"spread": 90.0, "speed": [3.0, 8.0], "fall": 12.0, "life": [0.5, 1.0], "size": [0.07, 0.17], "spin": 3.0, "colours": [tint, tint * 0.6]})
	b.throw("puff", 12, at + Vector3(0, 0.6, 0), {"spread": 90.0, "speed": [1.0, 3.5], "round": 0.4, "fall": -0.4, "drag": 2.5, "life": [0.4, 0.9], "size": [0.3, 0.6], "colours": SMOKE})
	SliceWonder.light(lv, at + Vector3(0, 1.0, 0), tint.clamp(), 5.0, 8.0, 0.4, 0.03)


## Burning, it comes down: call each frame while it falls.
static func comet(lv: SliceLevel, at: Vector3, was: Vector3, size: float) -> void:
	var way := (was - at).normalized()
	SliceBits.of(lv).throw("flame", 2, at, {"dir": way, "spread": 12.0, "speed": [1.0, 3.0], "round": 0.12 * size, "fall": -0.5, "drag": 1.5, "life": [0.22, 0.45], "size": [0.3 * size, 0.55 * size], "colours": [Color(1.6, 0.62, 0.12), Color(1.4, 0.4, 0.08)]})
	if randf() < 0.4:
		SliceBits.of(lv).throw("puff", 1, was, {"dir": way, "spread": 30.0, "speed": [0.3, 1.0], "fall": -0.6, "drag": 1.0, "life": [0.6, 1.1], "size": [0.25, 0.5], "colours": SMOKE, "thick": 0.6})


## A sorcerer gathers his spell between his hands: call while he draws back, k 0 to 1.
static func gathers(lv: SliceLevel, at: Vector3, k: float, tint := HEX) -> void:
	var b := SliceBits.of(lv)
	var a := Vector3(randf_range(-1, 1), randf_range(-0.6, 1), randf_range(-1, 1)).normalized() * 0.55
	b.throw("glow", 1, at + a, {"dir": -a, "spread": 4.0, "speed": [2.2, 2.6], "fall": 0.0, "life": [0.20, 0.24], "size": [0.025, 0.045], "long": 2.0, "colours": [tint * 1.4]})
	b.throw("flame", 1, at, {"spread": 60.0, "speed": [0.1, 0.4], "round": 0.03, "fall": -0.8, "life": [0.14, 0.24], "size": [0.10 + 0.22 * k, 0.16 + 0.26 * k], "colours": [tint]})
