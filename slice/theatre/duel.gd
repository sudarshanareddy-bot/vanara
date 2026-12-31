class_name SliceDuel
extends Node3D
## Far behind Angada's own fight Rama and Ravana drive round each other on a
## ridge above the field, and their arrows meet between them. "The sky is like the
## sky, the sea is like the sea; the battle of Rama and Ravana is like nothing
## but the battle of Rama and Ravana" (Valmiki, Yuddha Kanda 107).
## In a level's file: "duel": [x, z] of the place it is seen from; the land there must be flat for WIDE x DEEP
## and as much again for the wheels, FAR away towards +x +z (tools/levels/rework/last_2.py raises it).

const FAR := 27.0
const WIDE := 9.5
const DEEP := 3.2

var lv: SliceLevel
var _c: Array[SliceChariot] = []
var _who: Array[SliceVanara] = []
var _mid := Vector3.ZERO
var _t := 0.0
var _shot := 1.0
var _dust := 0.0


func setup(level: SliceLevel, at: Array) -> void:
	lv = level
	_mid = lv.ground(at)
	for q in [["indra", "prince", "9db2c8"], ["ravana", "ravana", "ffffff"]]:
		var c := SliceChariot.new(q[0])
		add_child(c)
		_c.append(c)
		var v := SliceVanara.new()
		c.deck.add_child(v)
		v.set_meta("hangs", true) # he stands on the deck of a car that drives by; it is drawn under him but has no body for the check to find
		v.setup(q[1], Color(q[2]))
		if not v.anim.has_animation("Bow_Draw"):
			SliceRakshasa._bow_clips(v.anim.get_animation_library(""), v.skel)
		v.skel.set_meta("player", v.anim)
		SliceRakshasa.give(v.skel, "bow", "L", 1.0)
		_who.append(v)


func middle() -> Vector3:
	return (_c[0].global_position + _c[1].global_position) * 0.5


func _way(t: float, i: int) -> Vector3:
	var up := Vector3(1, 0, 1).normalized()
	var side := Vector3(-1, 0, 1).normalized()
	var a := t * 0.36 + PI * i # a long round: always one at each end of it, or passing the other two carts apart
	var p := _mid + up * (FAR + DEEP * cos(a)) + side * WIDE * sin(a)
	p.y = lv.height_at(p.x, p.z)
	return p


func _process(dt: float) -> void:
	if lv == null or not visible:
		return
	_t += dt
	_dust -= dt
	if _dust <= 0.0 and lv.hero.position.distance_to(_mid) < 45.0:
		_dust = 0.22
		for c in _c:
			SliceBits.of(lv).throw("puff", 2, c.global_position - c.global_basis.z * 1.2 + Vector3(0, 0.3, 0), {"spread": 70.0, "speed": [0.5, 1.6], "round": 0.6, "drag": 1.6, "life": [0.9, 1.9], "size": [0.5, 1.2], "colours": [Color(0.40, 0.31, 0.22, 0.5)]})
	for i in 2:
		var at := _way(_t, i)
		var to := _way(_t + 0.1, i) - at
		_c[i].global_position = at
		_c[i].global_basis = Basis.looking_at(-to.normalized(), Vector3.UP)
		var foe := _who[1 - i].global_position - _who[i].global_position
		_who[i].global_rotation = Vector3(0, atan2(foe.x, foe.z), 0)
		_who[i].skel.set_meta("aim_at", _who[1 - i].global_position + Vector3(0, 1.5, 0))
	if lv.hero.position.distance_to(_mid) > 45.0:
		return
	_shot -= dt
	if _shot <= 0.0:
		_shot = randf_range(0.5, 1.6)
		for v in _who:
			v.play_action("Bow_Draw", 1.6, 0.1)
		var a := _who[0].global_position + Vector3(0, 1.5, 0)
		var b := _who[1].global_position + Vector3(0, 1.9, 0)
		var m := a.lerp(b, randf_range(0.35, 0.65)) + Vector3(0, randf_range(0, 1.5), 0)
		SliceGifts.streak(self, a, m, 0.13, Color(1.0, 0.85, 0.5, 0.9), 0.45)
		SliceGifts.streak(self, b, m, 0.13, Color(1.0, 0.25, 0.1, 0.9), 0.45)
		SliceFx.burst(self, m, "sparks", Vector3.UP, 2.2)
		lv.audio.play_at("hit1", m, -10.0, 0.6)
