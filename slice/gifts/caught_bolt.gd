class_name SliceCaughtBolt
extends Node3D
## Indra's third step: the lightning he has caught stays in the mace for a while. The first bronze he comes near gets it
## (extras ask take()), or the first foe he strikes. One step into water, and it is gone into everybody who stands there.

const SECS := 20.0
const HIT := 85.0

var lv: SliceLevel
var left := 0.0 ## seconds it still stays
var glows := 0.0 ## seconds it only shines: Indra's gift on the way to the cave
var _light: OmniLight3D
var _next := 0.0
var _hum := 0.0


func setup(level: SliceLevel) -> void:
	lv = level
	_light = SliceGlory.shine(self, Vector3.ZERO, Color(0.55, 0.75, 1.0), 0.0, 11.0, true)


func on() -> bool:
	return left > 0.0


## The sky strikes the raised mace.
func catch_it(c: Color) -> void:
	var h := lv.hero
	left = SECS
	h.play_action("Spell_Simple_Shoot", 0.9, 0.08)
	var top := h.arsenal.hot_end() + Vector3(0, 0.4, 0)
	SliceGlory.bolt(lv, top, c)
	lv.audio.play_at("slam", top, 3.0, 1.2)
	lv.audio.play_at("bolt", top, 3.0, 0.5)
	lv.kick(0.4)
	lv.hud.toast("The lightning is in your mace. Keep it out of the water")


## Somebody or something takes it. True: it was there.
func take(at: Vector3) -> bool:
	if left <= 0.0:
		return false
	var c := lv.gifts.col("indra")
	var from := lv.hero.arsenal.hot_end()
	for i in 3:
		SliceGodFx.stroke(lv, from, at, [0.4, 0.2, 0.26][i], c, [0.3, 0.45, 0.6][i], 4)
	SliceBits.of(lv).star(at, 3.0, Color(2.2, 2.8, 3.6), 0.2)
	SliceGlory.crackle(lv, at, 2.0, 6, c)
	lv.audio.play_at("bolt", at, 3.0, 0.8)
	lv.audio.play_at("slam", at, 0.0, 1.5)
	lv.kick(0.3)
	left = 0.0
	return true


## His blow has landed on somebody: he gets all of it.
func strikes(d: SliceDemon) -> void:
	if left <= 0.0 or not is_instance_valid(d) or d.dead:
		return
	var at := d.position + Vector3(0, minf(d.tall() * 0.6, 1.6), 0)
	take(at)
	if d.has_method("on_gift"):
		d.on_gift("bolt", lv.hero.position, lv.hero.forward(), 3.0)
	if not d.dead:
		lv.gifts._blow(d, HIT, lv.hero.position, 3.0, "daze", 60.0)


func clear() -> void:
	left = 0.0
	glows = 0.0


func tick(dt: float) -> void:
	var h := lv.hero
	left = maxf(0.0, left - dt)
	glows = maxf(0.0, glows - dt)
	visible = left > 0.0 or glows > 0.0
	if not visible:
		_light.light_energy = 0.0
		return
	var end := h.arsenal.hot_end()
	global_position = end
	var low := clampf(maxf(left, glows * 8.0) / 4.0, 0.0, 1.0) # in its last seconds it flickers
	var flick := 0.75 + 0.25 * sin(lv.elapsed * 43.0) * sin(lv.elapsed * 17.0)
	_light.light_energy = (4.5 if low >= 1.0 else 4.5 * (0.35 + 0.65 * absf(sin(left * 6.0)))) * flick
	_next -= dt
	if _next <= 0.0:
		_next = randf_range(0.03, 0.09)
		var c := lv.gifts.col("indra")
		var grip := h.position + Vector3(0, 1.1, 0)
		SliceGodFx.stroke(lv, end + _any() * 0.22, end.lerp(grip, randf_range(0.2, 0.8)) + _any() * 0.12, 0.07, c, 0.14, 1)
		SliceGodFx.stroke(lv, end, end + _any() * randf_range(0.35, 0.8), 0.06, c, 0.12, 1)
		if randf() < 0.3:
			SliceBits.of(lv).throw("glow", 2, end, {"spread": 180.0, "speed": [0.8, 2.5], "fall": 6.0, "drag": 1.0, "life": [0.2, 0.5], "size": [0.03, 0.06], "colours": [Color(1.6, 2.2, 3.4), Color(3.0, 3.0, 3.4)]})
	_hum -= dt
	if _hum <= 0.0:
		_hum = 1.1
		lv.audio.play_at("ward", end, -10.0, 1.7)
	var g := lv.gifts as SlicePowers
	if left > 0.0 and g and (g.in_water(h.position) and h.mover.state in ["ground", "swim"] or h.mover.state == "air" and g.in_water(lv.ground([h.position.x, h.position.z]))): # who leaps over it loses it too: it jumps down
		_quench(g)


func _any() -> Vector3:
	return Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1))


## Into the water it goes, and into all who stand in it. He himself is thrown, but it costs him little.
func _quench(g: SlicePowers) -> void:
	var h := lv.hero
	left = 0.0
	g.flash_water(h.position)
	for d in g._round(h.position, 10.0):
		if g.in_water(d.position):
			SliceGlory.crackle(lv, d.position + Vector3(0, 0.6, 0), 1.2, 3, g.col("indra"))
			g._blow(d, 45.0, h.position, 1.6, "daze", 30.0)
	h.take_hit(8.0, h.position - h.forward())
	lv.hud.toast("The water has taken the lightning", true)
	lv.gifts.used.emit("indra", h.position, Vector3.ZERO, 1.0)
