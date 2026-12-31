class_name SliceGiftStep
extends SliceTask
## The step "gift": the place of prayer where a god lends Angada his power.
## gives: a name from slice/gifts/gifts.json. The good deed that earns it is
## the step this one comes "after".
## talk: [[name, words], ...] what he and the god say to each other, one picture to a line, in place of his prayer.

var _stone: Node3D
var _light: OmniLight3D


func first() -> Dictionary:
	return {"goal": "", "gives": "surya", "says": "", "talk": []}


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
	if (lv.hero.position - _at(d.area)).length() < 30.0:
		_look_round()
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

var _scene: SliceScene
var _way := 0.0 ## which side of the stone he prays on, radians
var _tried := 0
var _worst := INF
const WAYS := 24


## One good place for the prayer, whatever side he comes from: he stands level with the
## stone, and nothing rises between him and the lens. One side is looked at in each picture.
func _look_round() -> void:
	if _tried >= WAYS:
		return
	var turn := TAU * _tried / WAYS
	_tried += 1
	var bad := _fault(turn)
	if bad < _worst - 0.01:
		_worst = bad
		_way = turn


## How much is wrong with a picture taken on this side; 0: nothing.
func _fault(turn: float) -> float:
	var at := _at(d.area)
	var his := at + Vector3(0, 0, 2.1).rotated(Vector3.UP, turn)
	var bad := absf(lv.height_at(his.x, his.z) - at.y) * 4.0
	for up in [0.6, 1.6]:
		if lv.world.solid(his + Vector3(0, up, 0)):
			bad += 20.0
	for shot: Dictionary in _shots():
		for k in ["from", "to"]:
			var eye := at + Vector3(shot[k][0], shot[k][1], shot[k][2]).rotated(Vector3.UP, turn)
			var goal := at + Vector3(shot.till[0], minf(shot.till[1], 1.2), shot.till[2]).rotated(Vector3.UP, turn)
			for i in 12:
				var q := eye.lerp(goal, i / 14.0)
				bad += maxf(0.0, lv.height_at(q.x, q.z) - at.y - 0.2) * 1.5 # a rise fills the lower half
				if q.distance_to(at + Vector3(0, q.y - at.y, 0)) > 1.1 and lv.world.solid(q):
					bad += 6.0
	return bad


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


## Where the three pictures are taken from, and what they look at.
static func _shots() -> Array:
	return [
		{"from": [4.4, 1.6, 5.4], "to": [3.8, 1.45, 4.9], "at": [0, 0.85, 1.3], "till": [0, 0.8, 1.4], "fov": 42, "speaker": "angada"},
		{"from": [-4.3, 1.2, 7.3], "to": [-3.5, 1.05, 6.5], "at": [0, 1.0, 1.5], "till": [0, 1.25, 1.5], "fov": 46},
		{"from": [3.5, 1.6, -1.5], "to": [3.0, 1.55, -1.2], "at": [0, 1.15, 2.0], "till": [0, 1.2, 2.0], "fov": 46, "speaker": "angada"},
	]


## That scene, as slice/theatre/scene.gd wants it.
func answer() -> Dictionary:
	var g: Dictionary = SliceGifts.book()[d.gives]
	var at := _at(d.area)
	var words: String = d.says if d.says != g.pray else "" # what the god says
	var views := _shots()
	var second := {"secs": maxf(3.4, 1.2 + words.length() * 0.055), "do": {"angada": {"kneel": 1, "bend": 0.0, "raise": 0.5}},
		"fx": [[0.3, "god:come", _hands(d.gives), 1.0, d.gives], [0.3, "sound:bell", -6.0, 0.8]]}
	if words != "":
		second.says = [g.god, words]
	var there := {"angada": {"look": "angada", "at": [0, 2.1], "face": [0, 0], "clip": "Idle"}}
	second.merge(views[1])
	if d.gives == "garuda": # the king of birds shows himself, high in his own light
		there.garuda = {"look": "garuda", "at": [0.6, 5.6, -9.0], "face": [0, 2.1], "clip": "flap"}
		second.do.garuda = {"clip": "flap", "go": [0.4, 4.6, -7.0], "over": second.secs}
		second.till = [0, 2.6, 0.0]
		second.fov = 54
	while _tried < WAYS:
		_look_round()
	var turn := _way
	var first_ := {"secs": 3.4, "says": ["Angada", g.pray],
		"do": {"angada": {"kneel": 1, "slowly": true, "bend": 0.4}}}
	var third := {"secs": 3.0, "do": {"angada": {"kneel": 0, "bend": 0.0, "clip": "Idle", "hands": {"L": ["angada", 0.13, 1.18, 0.42], "R": ["angada", -0.13, 1.18, 0.42]}}},
		"fx": [[0.2, "god:grow", [0, 1.3, 1.9], 1.0, d.gives], [0.4, "sound:bell", -9.0, 1.2]]}
	first_.merge(views[0])
	third.merge(views[2])
	var all := [first_, second, third] if d.talk.is_empty() else _talk(first_, second, third, views, g)
	for shot: Dictionary in all:
		_free(shot, at, turn)
	return {"at": [at.x, at.z], "turn": rad_to_deg(turn),
		"cast": there,
		"shots": all}


## The same scene as a talk: he kneels at the first line, and the sign comes with the first word that is not his.
func _talk(first_: Dictionary, second: Dictionary, third: Dictionary, views: Array, g: Dictionary) -> Array:
	var all := []
	var came := false
	for line: Array in d.talk:
		var his: bool = line[0] == "Angada"
		var shot: Dictionary = first_.duplicate(true)
		if not his and not came:
			came = true
			shot = second.duplicate(true)
		else:
			shot.erase("speaker")
			shot.merge(views[2 if his and came else (0 if his else 1)], true)
			shot.do = {} if came or not all.is_empty() else first_.do
		if all.is_empty() and not his: # the god speaks first: he kneels while he listens
			shot.do.angada = first_.do.angada
		shot.says = [line[0], line[1]]
		shot.secs = maxf(3.4, 1.4 + String(line[1]).length() * 0.062)
		all.append(shot)
	all.append(third)
	return all


## Where the sign shows itself: over his open hands, or on the ground before him.
func _hands(id: String) -> Array:
	return [0, 0.1, 1.2] if id in ["vishvakarma", "ocean"] else [0.05, 1.05, 1.5]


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
