extends SliceExtra
## A place on the Road of the Wounded: done when the last (or "who": "front", the first; "barrier": when the boulder has broken the barricade) of them has passed it, so that
## scenes and steps can wait for it. "s": metres along the road, "of": the id of the road.


func first() -> Dictionary:
	return {"s": 0.0, "of": "road", "who": "back"}


func tick(_dt: float) -> void:
	if on:
		return
	var r := _road()
	if d.who == "barrier":
		if r and not r.chutes.is_empty() and r.chutes[0].broken:
			finish()
		return
	if r and r.row and (r.row.back() if d.who == "back" else r.row.front()) >= float(d.s) - 0.1:
		finish()


func _road() -> SliceExtra:
	for x in lv.extras:
		if x.id == d.of:
			return x
	return null


func sign_at() -> Vector3:
	var r := _road()
	return r.sign_at() if r else global_position
