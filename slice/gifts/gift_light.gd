class_name SliceGiftLight
extends RefCounted
## What one sees when a god lends Angada his power, when it grows, and when it goes home.
## Quiet, each in the god's own way: the world itself answers, no signs, no fanfare. The words
## and the staging are in the script (the nine gifts); a scene calls these with
##   [seconds, "god:come", place, 1, "vayu"]   also "god:grow" and "god:home"
## In play: lv.gifts.grow(id, step) shows it by itself; lv.gifts.go_home(id) lets a gift go.

const ORDER := ["ashvins", "indra", "vayu", "varuna", "surya", "agni", "ocean", "garuda", "vishvakarma"]


## at: where his hands are, or the thing he touches. secs: how long the scene leaves for it.
static func come(lv: SliceLevel, id: String, at: Vector3, secs := 4.0) -> void:
	var b := SliceBits.of(lv)
	var c: Color = SliceWonder.OF.get(id, SliceWonder.SUN)
	var foot := Vector3(at.x, lv.height_at(at.x, at.z), at.z)
	if foot.y < at.y - 4.0: # a roof, a tower
		foot.y = at.y - 1.2
	match id:
		"ashvins": # the dust in the air stands still, and shines; then somebody steps out of it
			b.throw("glow", 110, foot, {"spread": 180.0, "speed": [0.0, 0.03], "round": 2.6, "high": 2.6, "fall": 0.0, "drag": 1.0, "life": [secs * 0.7, secs], "size": [0.028, 0.05], "long": 0.0, "delay": 0.8, "colours": [Color(1.4, 0.95, 0.40), Color(1.2, 0.75, 0.25)]})
			SliceWonder.light(lv, at + Vector3(0, 0.6, 0), Color(1.0, 0.82, 0.58), 1.8, 6.0, secs, secs * 0.6)
		"indra": # the drops hang in the air, and the light comes down without a sound
			b.throw("drop", 110, foot + Vector3(0, 0.3, 0), {"spread": 180.0, "speed": [0.0, 0.02], "round": 3.2, "high": 3.2, "fall": 0.0, "drag": 1.0, "life": [secs * 0.45, secs * 0.5], "size": [0.05, 0.085], "long": 0.35, "colours": [Color(0.80, 0.92, 1.0)]})
			SliceWonder.later(lv, secs * 0.5, func() -> void:
				SliceBolt.strike(lv, at + Vector3(2.0, 22, -2.0), at, 0.5, 0.7, 5)
				SliceWonder.light(lv, at + Vector3(0, 0.8, 0), Color(0.62, 0.78, 1.0), 6.0, 14.0, 1.4, 0.05)
				_stays(SliceWonder.held_bolt(lv, _still(lv, at), Vector3.ZERO), secs * 0.45))
		"vayu": # the leaves on the ground stand up and turn round his open hand
			for i in 3:
				SliceWonder.later(lv, 0.001 + secs * 0.2 * i, func() -> void:
					var s := SliceFlow.new()
					for k in 4:
						s.coil(1.5 - 0.3 * i, foot.y - at.y + 0.15, 0.35, 0.15 + 0.15 * k, 1.2, TAU * k / 4.0 + i, 0.05, 0.1 * k)
					s.lay(lv, at, SliceWonder.WIND, secs * 0.4, {"tail": 0.45, "dark": 0.45, "much": 0.75}))
			var turn := _still(lv, foot)
			for i in 16:
				var a := TAU * i / 16.0
				b.throw("leaf", 1, foot + Vector3(cos(a), 0.03, sin(a)) * 1.1, {"dir": Vector3(-sin(a), 0.55, cos(a)), "spread": 6.0, "speed": [0.9, 1.4], "fall": -0.25, "drag": 0.7, "life": [secs * 0.6, secs * 0.95], "size": [0.10, 0.17], "spin": 0.6, "delay": 0.6, "colours": SliceWonder.LEAVES})
			turn.queue_free()
		"varuna": # one drop, and one more; then a cloud no bigger than a cart
			for i in 3:
				SliceWonder.later(lv, 0.001 + secs * 0.18 * i, func() -> void:
					b.throw("drop", 1, at + Vector3(0, 1.6, 0), {"dir": Vector3.DOWN, "spread": 0.0, "speed": [0.0, 0.0], "fall": 9.0, "life": [0.55, 0.55], "size": [0.09, 0.09], "long": 1.0, "floor": foot.y, "colours": [Color(0.7, 0.9, 1.0)]})
					SliceWonder.later(lv, 0.5, func() -> void:
						b.ripple(foot + Vector3(0, 0.05, 0), 0.7, 1.2)
						b.throw("drop", 9, foot, {"spread": 40.0, "speed": [0.8, 1.8], "fall": 9.0, "life": [0.2, 0.4], "size": [0.02, 0.04], "colours": SliceWonder.FOAM})))
			SliceWonder.later(lv, secs * 0.55, func() -> void:
				SliceWonder.cloud(lv, foot, 1.3, 3.2, 0.7).secs = secs * 0.45)
		"surya": # the light gathers from every side, and lies in his hands as a small sun
			var s := SliceFlow.new()
			for i in 9:
				var a := TAU * i / 9.0
				var way := PackedVector3Array()
				for j in 12:
					var u := j / 11.0
					way.append(Vector3(cos(a + u * 0.8), 0.9 * (1.0 - u), sin(a + u * 0.8)) * lerpf(2.6, 0.1, u))
				s.line(way, 0.045, 0.05 * i)
			s.lay(lv, at, SliceWonder.SUN, secs * 0.45, {"tail": 0.5, "dark": 0.6, "much": 0.7})
			SliceWonder.later(lv, secs * 0.3, func() -> void:
				var sun := SliceGlory.sun(lv, at, 0.05, 0.0, 9.0, false)
				var tw: Tween = sun.node.create_tween()
				tw.tween_property(sun.disc, "scale", Vector3.ONE * 26.0, secs * 0.3).set_trans(Tween.TRANS_SINE)
				tw.parallel().tween_property(sun.light, "light_energy", 2.4, secs * 0.3)
				tw.tween_interval(secs * 0.3)
				tw.tween_property(sun.light, "light_energy", 0.0, 0.5)
				tw.parallel().tween_property(sun.disc, "scale", Vector3.ONE * 0.5, 0.5)
				tw.tween_callback(sun.node.queue_free))
		"agni": # a flame goes over from the lamp to what he holds, and burns there no less brightly
			_stays(SliceWonder.held_fire(lv, _still(lv, at), Vector3.ZERO, 0.8), secs)
			b.throw("glow", 16, at, {"spread": 25.0, "speed": [0.3, 0.9], "round": 0.1, "fall": -0.5, "drag": 0.5, "life": [0.9, 2.0], "size": [0.02, 0.035], "delay": secs * 0.6, "colours": [SliceWonder.FIRE * 1.5]})
		"ocean": # the waves lie down; light runs out over the water from under his hand
			SliceGround.spread(lv, foot, 7.0, SliceWonder.SEA * 1.5, secs * 0.6, secs * 0.4, 0.12)
			SliceWonder.later(lv, secs * 0.35, func() -> void: SliceGround.spread(lv, foot, 7.0, SliceWonder.SEA * 1.5, secs * 0.5, secs * 0.25, 0.08, true))
			SliceWonder.light(lv, at + Vector3(0, 0.4, 0), Color(0.4, 0.9, 1.0), 2.2, 7.0, secs, secs * 0.5)
		"garuda": # the feather becomes light, and the light runs over his shoulders and lies down on his back
			b.throw("glow", 40, at, {"spread": 60.0, "speed": [0.2, 0.9], "round": 0.25, "high": 0.8, "fall": -0.3, "drag": 1.0, "life": [secs * 0.3, secs * 0.6], "size": [0.02, 0.05], "delay": secs * 0.4, "colours": [c * 1.5]})
			var s := SliceFlow.new()
			for side in [-1.0, 1.0]:
				for k in 5:
					var way := PackedVector3Array()
					for j in 14:
						var u := j / 13.0
						way.append(Vector3(side * (0.15 + (1.5 - 0.18 * k) * u), 0.35 + (0.95 - 0.28 * k) * sin(u * 2.0), -0.35 - 0.25 * u))
					s.line(way, 0.06, 0.05 * k)
			s.lay(lv, at, c, secs * 0.6, {"tail": 0.9, "dark": 0.5, "turn": Basis(Vector3.UP, lv.hero.facing)})
			SliceWonder.feathers(lv, at + Vector3(0, 0.6, 0), 4)
		"vishvakarma": # thin gold lines measure the ground, and dust trembles in them, stroke after stroke of a hammer
			for i in 3:
				SliceWonder.later(lv, 0.001 + secs * 0.25 * i, func() -> void:
					var s := SliceFlow.new()
					for k in 4:
						var a := Vector3(-0.5, 0, -0.5).rotated(Vector3.UP, TAU * k / 4.0) * (1.0 + 0.55 * i)
						var z := Vector3(0.5, 0, -0.5).rotated(Vector3.UP, TAU * k / 4.0) * (1.0 + 0.55 * i)
						var way := PackedVector3Array()
						for j in 6:
							var p := a.lerp(z, j / 5.0)
							p.y = lv.height_at(foot.x + p.x, foot.z + p.z) - foot.y + 0.06
							way.append(p)
						s.line(way, 0.075, 0.12 * k)
					s.lay(lv, foot, SliceWonder.STONE, secs * 0.5, {"tail": 1.2, "torn": 0.3, "dark": 0.5})
					b.throw("puff", 8, foot, {"spread": 60.0, "speed": [0.2, 0.7], "ring": 0.6 + 0.4 * i, "fall": -0.1, "drag": 1.5, "life": [0.5, 1.0], "size": [0.10, 0.2], "colours": SliceFx.earth_at(lv, foot), "thick": 0.7}))


## The power has become more: the lines of light run up his arm to the mace, and its own line there glows.
static func grow(lv: SliceLevel, id: String, h: SliceHero = null) -> void:
	h = h if h else lv.hero
	var c: Color = SliceWonder.OF.get(id, SliceWonder.SUN)
	var s := SliceFlow.new()
	for i in 6:
		s.coil(1.25, 0.08, 0.75, 1.55, 0.9, TAU * i / 6.0, 0.05, 0.0)
	s.lay(h, h.global_position, c, 2.4, {"tail": 0.6, "dark": 0.42})
	SliceBits.of(lv).throw("glow", 30, h.global_position, {"spread": 30.0, "speed": [0.3, 1.2], "round": 1.0, "high": 0.4, "fall": -0.8, "drag": 0.8, "life": [0.8, 1.8], "size": [0.02, 0.05], "delay": 0.5, "colours": [c * 1.4]})
	SliceWonder.light(lv, h.global_position + Vector3(0, 1.4, 0), c.clamp(), 2.6, 6.0, 1.6, 0.6)
	SliceMaceLines.show_on(h, id, true)


## It goes home: out of the mace, to where the god is. to: a place (the cloud, the lamp, the water, the hand of
## Garuda); left out, up into the sky. One line stays in the metal.
static func home(lv: SliceLevel, id: String, from: Vector3, to := Vector3.INF, secs := 3.0) -> void:
	var c: Color = SliceWonder.OF.get(id, SliceWonder.SUN)
	if to == Vector3.INF:
		to = from + Vector3(1.5, 14.0, -5.0)
	var d := to - from
	var side := d.cross(Vector3.UP if absf(d.normalized().y) < 0.8 else Vector3.RIGHT).normalized()
	var up := d.normalized().cross(side)
	var s := SliceFlow.new()
	for i in 5:
		var way := PackedVector3Array()
		var a := TAU * i / 5.0
		for j in 32:
			var u := j / 31.0
			var wide := (0.10 + 0.55 * sin(u * PI)) * minf(1.0, d.length() / 4.0)
			way.append(d * u + (side * cos(a + u * 5.0) + up * sin(a + u * 5.0)) * wide)
		s.line(way, 0.07, 0.16 * i)
	s.lay(lv, from, c, secs, {"tail": 0.4, "dark": 0.45})
	SliceBits.of(lv).throw("glow", 40, from, {"dir": d.normalized(), "spread": 12.0, "speed": [d.length() / secs * 0.5, d.length() / secs * 1.3], "round": 0.12, "fall": 0.0, "drag": 0.15, "life": [secs * 0.4, secs * 0.8], "size": [0.02, 0.05], "delay": secs * 0.4, "colours": [c * 1.4]})
	SliceWonder.light(lv, from, c.clamp(), 2.2, 5.0, secs, 0.3)
	SliceMaceLines.show_on(lv.hero, id, true)


static func _still(lv: SliceLevel, at: Vector3) -> Node3D:
	var n := Node3D.new()
	lv.add_child(n)
	n.global_position = at
	return n


## It lies there for a while, and takes the thing it was held by along.
static func _stays(w: SliceWonderStay, secs: float) -> void:
	w.ends_in(secs)
	if w._on:
		w.ended.connect(w._on.queue_free)
