class_name SliceHeed
extends RefCounted
## People in a scene pay heed to each other, also where the scene does not write it down: whoever listens
## looks at the one who speaks, a moment later than he begins and each in his own time; whoever speaks looks
## at the one he speaks to, now and then aside, and his hands speak with him. What a scene says itself
## ("eyes", a clip, "hands") always wins; "eyes": null means that he looks at nobody.

const BUSY := ["Bow_Head", "Grief", "Sleep", "Namaste", "Medit", "Knees_Sunk", "Carried", "Borne", "Leap", "Fall", "Swim", "Climb", "Fly", "Dance",
	"Drum", "Flute", "Veena", "Weep", "Cover", "Look_Up", "Bless", "Nock", "Bow_Draw", "Drink", "Eat", "Hug", "Loll", "Doze", "Lying", "Dead", "Charge",
	"Point", "Lay", "Bear", "Bench_Down", "Kneel_Down", "Wounded"] ## who does this has his eyes on it, or shut, or on the ground
const STILL := ["rama", "sita", "lakshmana", "hanuman", "ravana", "indra", "ocean", "vali"] ## a steady look: they never glance aside
const GLANCE := 0.75 ## seconds

var s: SliceScene
var speaker := "" ## who speaks now, or spoke last
var _before := "" ## and who spoke before him
var _since := 0.0 ## when the line began
var _long := 0.0 ## how many seconds it takes to say it
var _words := ""
var _clock := 0.0
var _own := {} ## id: the scene itself has said where he looks
var _names := {} ## the name over the words -> id
var _talks := {} ## id -> the clip his hands speak with
var _line := 0


func _init(scene: SliceScene) -> void:
	s = scene
	for shot in s.d.shots:
		if shot.has("says") and shot.has("speaker"):
			_names[shot.says[0]] = shot.speaker


func tick(dt: float) -> void:
	_clock += dt


func told(id: String, w: Dictionary) -> void:
	if w.has("eyes"):
		_own[id] = true


## Whose voice it is: written down, or known from another line, or the one of that name. "": nobody who stands here.
func voice(name_: String, written := "") -> String:
	if written != "":
		return written
	var id: String = _names.get(name_, name_.to_lower().replace(" ", "_"))
	return id if s.figs.has(id) else ""


func says(id: String, words: String) -> void:
	_talks.clear()
	_line += 1
	_words = words
	_since = _clock
	_long = clampf(words.length() * 0.062, 0.8, 9.0)
	if id != speaker:
		_before = speaker
		speaker = id


func speaks(id: String) -> bool:
	return id == speaker and _clock < _since + _long


func _person(id: String) -> bool:
	var f: Variant = s.figs.get(id)
	return f is SliceActor and is_instance_valid(f) and f.visible and f.skel != null and f.skel.find_bone("DEF-head") >= 0


## Whom he speaks to: the one he faces, else the one who spoke before him, else whoever stands nearest before him.
func _hears(id: String) -> String:
	var face: Variant = s._now[id].get("face", s.d.cast[id].get("face"))
	if face is String and face != id and _person(face):
		return face
	if _before != id and _person(_before):
		return _before
	var me: Node3D = s.figs[id]
	var best := ""
	var least := 7.0
	for o: String in s.figs:
		if o == id or not _person(o):
			continue
		var to: Vector3 = (s.figs[o] as Node3D).global_position - me.global_position
		if to.length() < least and to.normalized().dot(me.global_basis.z.normalized()) > 0.2:
			least = to.length()
			best = o
	return best


func _busy(n: Dictionary) -> bool:
	if n.get("shut", false) or float(n.get("bend", 0.0)) > 0.12 or n.get("draw", -1.0) is float and float(n.get("draw", -1.0)) >= 0.0 or float(n.get("fallen", 0.0)) > 0.5:
		return true
	if n.get("kneel", 0) > 0 and not n.get("hands", {}).is_empty(): # he prays, or has somebody's feet or hand in his own
		return true
	var c := String(n.get("clip", "Idle")).trim_prefix("Arms_")
	return not n.get("pose", []).is_empty() or BUSY.any(func(w: String) -> bool: return c.contains(w))


## Where he looks if the scene does not say it. INF: nowhere, as his movement has it.
func eyes(id: String, n: Dictionary) -> Vector3:
	if _own.has(id) or speaker == "" or _busy(n) or _clock > _since + _long + 6.0:
		return Vector3.INF
	var steady := id in STILL or id.begins_with("rama")
	if id == speaker:
		var to := _hears(id)
		if to == "":
			return Vector3.INF
		var at := s._bone(to, "DEF-head") + Vector3.UP * 0.02
		var beat := fposmod(_clock * 0.27 + absf(sin(float(hash(id) % 100) + _line)), 1.0) / 0.27
		if not steady and _long > 2.5 and beat < GLANCE: # nobody stares while he looks for words
			var by: Vector3 = (at - s._bone(id, "DEF-head")).cross(Vector3.UP).normalized()
			at += by * (0.32 if _line % 2 else -0.32) + Vector3.DOWN * 0.16
		return at
	if not _person(speaker):
		return Vector3.INF
	var late := 0.18 + 0.45 * float(absi(hash(id + str(_line))) % 100) / 100.0
	var whom := speaker
	if _clock < _since + late: # he has not turned to the new voice yet
		whom = _before
	if whom == id or not _person(whom):
		return Vector3.INF
	return s._bone(whom, "DEF-head") + Vector3.UP * 0.02


## His hands speak with him if he only stands there and has them free.
func clip(id: String, f: SliceActor, n: Dictionary, was: String) -> String:
	if was != "Idle" or id != speaker or _words.length() < 36 or n.has("go") or not n.get("hands", {}).is_empty() or n.get("kneel", 0) > 0 or n.has("in_arms") \
			or n.get("bears", "") != "" or float(n.get("fallen", 0.0)) > 0.0 or float(n.get("bend", 0.0)) > 0.0:
		return was
	var full: bool = f is SliceVanara and f.armed
	for o in s._now.values(): # he holds something
		for k in ["in_hands", "fist"]:
			if o.get(k) != null and o[k][0] == id:
				return was
	var c: String = _talks.get(id, "")
	if c == "":
		if _clock < _since + 0.3 or _clock > _since + _long * 0.6:
			return was
		var of: Array = ["Talk_Ask"] if _words.ends_with("?") else ["Talk_1", "Talk_2", "Talk_3"]
		of = of.filter(func(x: String) -> bool: return f.anim.has_animation(("Arms_" if full else "") + x))
		if of.is_empty():
			return was
		c = of[(_line + absi(hash(id))) % of.size()]
		_talks[id] = c
		n.blend = 0.45
	elif c == "Idle":
		return was
	elif _clock > _since + _long and String(f._clip).trim_prefix("Arms_") == c: # the word is said: he ends the movement and lets his hands sink
		var long: float = f.anim.current_animation_length
		var at: float = f.anim.current_animation_position
		if at > long - 0.35 or at < 0.2 or _clock > _since + _long + 1.6:
			_talks[id] = "Idle"
			n.blend = 0.5
			return was
	return c
