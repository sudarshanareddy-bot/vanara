extends SliceExtra
## A place on the Road of the Wounded: done when the last (or "who": "front", the first) of them has passed it, so that
## scenes and steps can wait for it. "s": metres along the road, "of": the id of the road.


func first() -> Dictionary:
	return {"s": 0.0, "of": "road", "who": "back"}


func tick(_dt: float) -> void:
	if on:
		return
	var r := _road()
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
