extends SliceTrap
## Angada's thorn patch: split bamboo set in the ground, points up. Whoever
## runs through it is hurt and slowed. It wears out after so many steps.

var left := 0
var _spines: Node3D


func first() -> Dictionary:
	return {"hurts": 9.0, "wide": 1.45, "steps": 10}


func title() -> String:
	return "bamboo spikes"


func build() -> void:
	left = d.steps
	_spines = Node3D.new()
	add_child(_spines)
	var g := SliceGoods
	var m := g.mat("spine", Color(0.55, 0.58, 0.28), 0.6)
	var tip := g.mat("spinetip", Color(0.88, 0.82, 0.6), 0.5)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(at.x * 97 + at.z * 13)
	for i in 30:
		var a := i * 2.39996
		var r: float = d.wide * sqrt((i + 0.5) / 30.0)
		var s := g._turn(_spines, [[0.032, -0.1], [0.026, 0.26]], m, 6)
		g._turn(s, [[0.026, 0.26], [0.0, 0.46]], tip, 6)
		s.global_position = ground(at.x + cos(a) * r, at.z + sin(a) * r)
		s.rotation = Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.5, 0.5))
	leaves(self, 1.3, 26, 7, true)


func tick(_dt: float) -> void:
	if state != "set":
		if t > 3.0:
			queue_free()
		return
	for o in foes(at, d.wide + 0.1, 0.8):
		if o.group == "boss" and o.kind == "brute" or o.state in ["launched", "down"]:
			continue
		o.slowed = 0.35
		if lv.elapsed < float(o.get_meta("pricked", 0.0)):
			continue
		o.set_meta("pricked", lv.elapsed + 0.7)
		lv._hurt(o, {"dmg": d.hurts, "power": 0.6, "poise": 2.0, "bleed": 3}, 1.0, at, o.position + Vector3(0, 0.3, 0))
		left -= 1
		if left <= 0:
			go("sprung")
			_spines.visible = false
			SliceFx.burst(lv, at, "chips", Vector3.UP, 1.4)
			return


func say() -> String:
	return "Take your spikes up again" if state == "set" and left == int(d.steps) else ""


func reach() -> float:
	return 2.1


func disarmed() -> void:
	take_back()
