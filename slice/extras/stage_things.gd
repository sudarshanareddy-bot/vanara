extends SliceExtra
## Things from the story's scenes (slice/theatre/things.gd) that also lie there in play; a scene brings its own, so these hide.
## "things": [[kind, x, z, turn, size, half its width, half its depth, height that is solid], ...]


var _solid: Array = [] ## [box, how high it is]


func first() -> Dictionary:
	return {"things": []}


func keeps_clear(x: float, z: float) -> bool:
	return d.things.any(func(q): return Vector2(q[1] - x, q[2] - z).length() < 4.0)


func begin() -> void:
	for q in d.things:
		var n := SliceStageThings.make(q[0])
		add_child(n)
		n.position = lv.ground([q[1], q[2]])
		n.rotation.y = deg_to_rad(q[3])
		n.scale = Vector3.ONE * float(q[4])
		if q.size() > 7:
			var b := lv.world.add_box(Vector2(q[1], q[2]), Vector2(q[5], q[6]), n.rotation.y, n.position.y - 0.3, n.position.y + q[7])
			_solid.append([b, b.y1])


func _process(_dt: float) -> void:
	visible = not (is_instance_valid(lv.played) and lv.played.on)


## While a scene plays, nobody and nothing may stand on what is hidden: the scene's own rock hung in the air, on top of this one.
func aside(yes: bool) -> void:
	for b in _solid:
		b[0].y1 = b[0].y0 if yes else b[1]
