extends SliceTrap
## A ripe mango on a leaf. A guard who smells it leaves his post, and stands
## there eating with his back to whoever laid it. Best laid beside a snare.

var fruit: Node3D
var eater: SliceDemon
var _look := 0.0


func first() -> Dictionary:
	return {"smell": 15.0, "eats": 7.0}


func title() -> String:
	return "mango"


func build() -> void:
	fruit = Node3D.new()
	add_child(fruit)
	for i in 3:
		var m := SliceGoods.make("mango")
		m.position = Vector3(cos(i * 2.1) * 0.13, 0.12, sin(i * 2.1) * 0.13)
		m.scale = Vector3.ONE * 1.35
		fruit.add_child(m)
	SliceGoods._leaf(fruit, Vector3(0, 0.03, -0.4), Vector3(0, 0.05, 1), 0.9, "baitleaf", Color(0.3, 0.5, 0.15))


func tick(dt: float) -> void:
	if state != "set":
		if t > 0.5:
			queue_free()
		return
	if eater:
		if not is_instance_valid(eater) or eater.dead or not eater.state in ["suspect", "eat"]:
			eater = null
		elif eater.state == "suspect":
			eater.called = true
			eater.aware = minf(eater.aware, 0.5)
			if Vector2(eater.position.x - at.x, eater.position.z - at.z).length() < 1.15:
				eater.eat(at, d.eats, (at - lv.hero.position) * Vector3(1, 0, 1))
		elif eater.st_t > d.eats * 0.75:
			fruit.visible = false
			go("sprung")
		return
	_look -= dt
	if _look > 0.0:
		return
	_look = 0.7
	var least: float = d.smell
	for o in lv.demons:
		if is_instance_valid(o) and not o.dead and o.state in ["guard", "return"] and o.kind in ["grunt", "scout", "bruiser", "archer"] and not o.noticing and o.position.distance_to(at) < least and absf(o.position.y - at.y) < 3.0:
			least = o.position.distance_to(at)
			eater = o
	if eater:
		eater.called = true
		eater.suspect(at)


func say() -> String:
	return "Take the mangoes back" if state == "set" and eater == null else ""


func reach() -> float:
	return 1.3


func disarmed() -> void:
	take_back()
