extends SliceExtra
## Tall jars of lamp oil standing about a place of battle. A blow of his breaks one, and the oil burns where it
## stood for "secs" seconds, "wide" metres round: fire asks nobody whose side he is on (loose.gd burn).
## "jars": [[x, z], ...], "tells": one quiet line the first time he stands beside one. Whole again when he wakes at a lamp.

var _jars: Array = [] ## {node, at, whole}
var _told := false


func first() -> Dictionary:
	return {"jars": [], "secs": 6.0, "wide": 2.6, "tells": ""}


func keeps_clear(x: float, z: float) -> bool:
	return d.jars.any(func(j): return Vector2(x - j[0], z - j[1]).length() < 1.6)


func begin() -> void:
	for j in d.jars:
		var at: Vector3 = lv.ground(j)
		var n := Node3D.new()
		add_child(n)
		n.global_position = at + Vector3(0, 0.56, 0)
		n.scale = Vector3.ONE * 2.05
		n.rotation.y = at.x * 1.7
		SliceLooseModels._pot(n, false)
		_jars.append({"node": n, "at": at, "whole": true})


func offers() -> String:
	return ""


func struck(h: SliceHero, _c: Dictionary) -> void:
	for j: Dictionary in _jars:
		if j.whole and h.position.distance_to(j.at) < 2.3:
			_break(j)
			return


func _break(j: Dictionary) -> void:
	j.whole = false
	j.node.visible = false
	SliceFx.burst(lv, j.at + Vector3(0, 0.5, 0), "shards", Vector3.UP, 1.5)
	lv.audio.play_at("hit2", j.at, 0.0, 1.6)
	lv.loose.burn(j.at, float(d.wide), float(d.secs))


func tick(_dt: float) -> void:
	if _told or d.tells == "":
		return
	for j: Dictionary in _jars:
		if j.whole and lv.hero.position.distance_to(j.at) < 3.0:
			_told = true
			lv.hud.toast(d.tells)
			return


func again() -> void:
	for j: Dictionary in _jars:
		j.whole = true
		j.node.visible = true


func memory() -> Dictionary:
	return {"on": on}
