extends SliceExtra
## Two boys, both with the same face, ten steps apart (The Stealer of Faces). Angada has asked both how the leg is; now the player
## walks to one of them. The false one strikes first ("extra:wrong_laghu" is then true, and the boss begins bolder).
##   true, false: [x, z]; when: facts before he can choose

var _near := ""
var _wrong := false
var _t := -1.0


func first() -> Dictionary:
	return {"true": [0, 0], "false": [0, 0], "when": []}


func has_done(part: String) -> bool:
	return part == id and on or part == "wrong_laghu" and _wrong


func memory() -> Dictionary:
	return {"on": on, "wrong": _wrong}


func recall(m: Dictionary) -> void:
	super(m)
	_wrong = m.get("wrong", false)


func offers() -> String:
	return "two Laghus" if not on and lv.story.holds(d.when) else ""


func sign_at() -> Vector3: # between the two: the sign must not give it away
	return (lv.ground(d["true"]) + lv.ground(d["false"])) * 0.5


func tick(dt: float) -> void:
	if on or not lv.story.holds(d.when):
		return
	if _t >= 0.0:
		_t += dt
		if _t > 2.6:
			finish()
		return
	var h := lv.hero
	for who in ["true", "false"]:
		if h.position.distance_to(lv.ground(d[who])) > 2.6:
			continue
		lv.guide.press("s_interact", "Kneel down in front of this Laghu")
		if Input.is_action_just_pressed("s_interact") and h.input_enabled:
			if who == "true":
				finish()
				return
			_wrong = true
			_t = 0.0
			var at := lv.ground(d[who])
			SliceDread.veil(lv, at, 1.4, Color(0.7, 0.9, 1.3), 0.7)
			lv.audio.play_at("roar", at, -6.0, 1.7)
			if h.hp > 45.0:
				h.take_hit(30.0, at)
			lv.hud.say("Laghu", "Not that one, you idiot!", 3.0)


## The checks play it with the same button.
func robot(w: Object, m: SliceTask) -> bool:
	if not id in m.d.get("opens", []) and not m.id in d.opens:
		return false
	await w._go(lv.ground(d["true"]), 1.8)
	for i in 40:
		if on:
			break
		await w._press("s_interact")
		await w.t._frames(4)
	return true
