extends SliceExtra
## The last piece of a way that he can only walk, his mace raised and the lightning hissing on it in the rain.
## "from", "to": facts between which it holds; "area": [x, z, r]. No blow, no jump, no hurry.


func first() -> Dictionary:
	return {"from": [], "to": [], "area": [0, 0, 20]}


func holds_now() -> bool:
	var h := lv.hero
	return lv.story.holds(d.from) and not lv.story.holds(d.to) and Vector2(h.position.x - d.area[0], h.position.z - d.area[1]).length() < d.area[2]


func tick(_dt: float) -> void:
	if not holds_now():
		return
	var h := lv.hero
	h.reined = 0.33
	if lv.gifts is SlicePowers:
		lv.gifts.bolt_held.glows = 1.0
	h.look.reach_to(h.position + h.forward() * 0.35 + Vector3(0, 2.05, 0), 1.0, 0.12)
