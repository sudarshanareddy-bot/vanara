extends SliceExtra
## Its part is done once the boat has come this far down the river. s: metres from the river's first point.


func first() -> Dictionary:
	return {"s": 0.0}


func begin() -> void:
	var p := SliceRiverWay.of(lv.plan).at(d.s)
	position = Vector3(p.x, SliceWorld.WATER + 2.5, p.z)


func tick(_dt: float) -> void:
	if not on:
		var b := SliceRiverBoat.of(lv)
		if b and b.free and b.s >= d.s:
			finish()
