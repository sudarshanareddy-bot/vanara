class_name SliceGiftStep
extends SliceTask
## The step "gift": the place of prayer where a god lends Angada his power.
## gives: a name from slice/gifts/gifts.json. The good deed that earns it is
## the step this one comes "after".

var _stone: Node3D
var _light: OmniLight3D


func first() -> Dictionary:
	return {"goal": "", "gives": "surya", "says": ""}


func build() -> void:
	super()
	var at := _at(d.area)
	_stone = SliceProps.make("altar")
	add_child(_stone)
	_stone.position = at
	_stone.rotation.y = PI / 4
	var c := SliceRealm.col(SliceGifts.book()[d.gives].col)
	var f := SliceFx.fire(0.38, false)
	f.position.y = 1.22
	_stone.add_child(f)
	_light = OmniLight3D.new()
	_light.light_color = c
	_light.light_energy = 1.5
	_light.omni_range = 6.0
	_light.position.y = 2.0
	_stone.add_child(_light)
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.75, 0.75), PI / 4, at.y - 0.3, at.y + 1.1)
	if d.goal == "":
		d.goal = "Pray to " + SliceGifts.book()[d.gives].god


var _sat := false ## he sits here now, his weapon put away


func goals() -> Array:
	return [] if done or waits() else [_at(d.area)]


func tick(dt: float) -> bool:
	if done:
		return false
	if is_instance_valid(_scene):
		return true
	var h := lv.hero
	var at := _at(d.area)
	var far := (h.position - at).length()
	if _sat and not PolyStance.seated(h.skel) and _hold <= 0.0:
		_sat = false
		h._hands_free(false)
	_light.light_energy = 1.5 + 0.5 * sin(lv.elapsed * 2.0)
	if not entered and far < 9.0:
		_enter()
	if far < 2.6 and h.mover.grounded():
		if _held("Pray", at, dt, 2.4):
			PolyStance.sit(h.skel, 2.2)
			pray()
		elif _hold > 0.0: # seated before the stone, legs crossed
			PolyStance.sit(h.skel, 0.3)
			if not _sat:
				_sat = true
				h._hands_free(true)
	lv.hud.objective(d.goal)
	return not done


## The god answers: a short scene, the same for every gift, in the god's own colour
## and with the god's own sign. Any key goes on, as in every scene.
const SIGNS := { # what the air is full of, and what is heard
	"vayu": ["leaves", "swing0"], "indra": ["sparks", "slam"], "varuna": ["water", "ward"], "ocean": ["water", "ward"],
	"agni": ["embers", "ignite"], "vishvakarma": ["stones", "slam"], "garuda": ["leaves", "swing0"],
}

var _scene: SliceScene


func pray() -> void:
	if is_instance_valid(_scene) or done:
		return
	PolyStance.rise(lv.hero.skel)
	_scene = SliceScene.new()
	lv.add_child(_scene)
	_scene.over.connect(func() -> void:
		_scene = null
		_given())
	_scene.play(lv, answer())


## Rock and walls stand near many of these stones: the picture is taken from the other
## side, from higher or from nearer, until nothing stands between the lens and him, his
## knees included: a rise of the ground must not fill the lower half of the picture.
func _free(shot: Dictionary, at: Vector3, turn: float) -> void:
	var look := Vector3(shot.till[0], shot.till[1], shot.till[2])
	for way in [[1.0, 0.0], [1.0, 0.8], [0.75, 0.0], [0.75, 0.8], [1.0, 1.7], [0.55, 0.0], [0.55, 0.8]]:
		var near: float = way[0]
		for side in [1.0, -1.0]:
			var ok := true
			var ends := []
			for k in ["from", "to"]:
				var p := Vector3(shot[k][0] * side, shot[k][1], shot[k][2])
				p = look + (p - look) * near + Vector3(0, way[1], 0)
				ends.append([p.x, p.y, p.z])
				var eye := at + p.rotated(Vector3.UP, turn)
				var goal := at + look.rotated(Vector3.UP, turn)
				for i in 13:
					var q := eye.lerp(goal, i / 13.0)
					for o in [Vector3.ZERO, Vector3(0.45, 0, 0), Vector3(-0.45, 0, 0), Vector3(0, 0, 0.45), Vector3(0, 0, -0.45)] if i == 0 else [Vector3.ZERO]:
						if q.distance_to(at + Vector3(0, q.y - at.y, 0)) > 1.1 and (lv.world.in_stone(q + o) or lv.height_at(q.x + o.x, q.z + o.z) > q.y - 0.1):
							ok = false
					q = eye.lerp(at + Vector3(0, 0.25, 1.9).rotated(Vector3.UP, turn), i / 13.0)
					if i > 0 and lv.height_at(q.x, q.z) > q.y:
						ok = false
			if ok:
				shot["from"] = ends[0]
				shot["to"] = ends[1]
				return


## That scene, as slice/theatre/scene.gd wants it.
func answer() -> Dictionary:
	var g: Dictionary = SliceGifts.book()[d.gives]
	var at := _at(d.area)
	var to := lv.hero.position - at
	var c := SliceRealm.col(g.col)
	var words: String = d.says if d.says != g.pray else "" # what the god says
	var own: Array = SIGNS.get(d.gives, ["gold", "bell"])
	var air := []
	for i in 7: # it goes round him and closes in
		var a := i * 1.9
		var far := 2.0 - i * 0.22
		air.append([0.5 + i * 0.3, own[0], [cos(a) * far, 0.4 + i * 0.25, 2.1 + sin(a) * far], 0.8])
	var second := {"secs": maxf(3.4, 1.2 + words.length() * 0.055), "from": [-4.3, 1.2, 7.3], "to": [-3.5, 1.05, 6.5], "at": [0, 1.0, 1.5], "till": [0, 1.25, 1.5], "fov": 46,
		"do": {"angada": {"kneel": 1, "bend": 0.0, "raise": 0.5}},
		"fx": [[0.25, "shaft", [0, 0, 1.9], 2.0, c], [0.3, "sound:bell", -2.0, 0.8], [0.35, "sound:" + own[1], -8.0, 0.9]] + air}
	if words != "":
		second.says = [g.god, words]
	var there := {"angada": {"look": "angada", "at": [0, 2.1], "face": [0, 0], "clip": "Idle"}}
	if d.gives == "garuda": # the king of birds shows himself, high in his own light
		there.garuda = {"look": "garuda", "at": [0.6, 5.6, -9.0], "face": [0, 2.1], "clip": "flap"}
		second.do.garuda = {"clip": "flap", "go": [0.4, 4.6, -7.0], "over": second.secs}
		second.till = [0, 3.4, 0.0]
	var turn := atan2(to.x, to.z)
	var first_ := {"secs": 3.4, "from": [4.4, 1.6, 5.4], "to": [3.8, 1.45, 4.9], "at": [0, 0.85, 1.3], "till": [0, 0.8, 1.4], "fov": 42, "says": ["Angada", g.pray],
		"do": {"angada": {"kneel": 1, "slowly": true, "bend": 0.4}}}
	var third := {"secs": 3.0, "from": [2.9, 1.5, -0.9], "to": [2.4, 1.45, -0.6], "at": [0, 0.95, 2.0], "till": [0, 1.0, 2.0], "fov": 46,
		"do": {"angada": {"kneel": 0, "bend": 0.0, "clip": "Idle", "hands": {"L": ["angada", 0.13, 1.18, 0.42], "R": ["angada", -0.13, 1.18, 0.42]}}},
		"fx": [[0.1, "lamp", [0, 1.24, 1.66], 0.45, c], [0.3, own[0], [0, 1.3, 1.66], 0.4], [0.4, "sound:bell", -5.0, 1.2]]}
	for shot: Dictionary in [first_, second, third]:
		_free(shot, at, turn)
	return {"at": [at.x, at.z], "turn": rad_to_deg(turn),
		"cast": there,
		"shots": [first_, second, third]}


func _given() -> void:
	var g: Dictionary = SliceGifts.book()[d.gives]
	d.done = SlicePlan.filled(d.done, {"kicker": "GIFT OF THE GODS", "title": g.name, "lore": g.does})
	_finish()
	lv.gifts.grant(d.gives)


func reset() -> void:
	super()
	if is_instance_valid(_scene):
		_scene.stop()
	_scene = null
