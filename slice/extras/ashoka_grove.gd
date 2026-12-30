extends SliceExtra
## Sita's ashoka grove on the land of a level (slice/theatre/ashoka_grove.gd; its first lines tell the places).
## {"do": "ashoka_grove", "id": "grove", "at": [x, z], "turn": degrees, "lamps": 0..1, "room": 37}: it levels the ground for
## 36 m round it; "room" keeps boulders out. Realm "garden" gives it its lawn. The trees are real ones, with crowns to sit in.
var grove: SliceAshokaGrove
var held := [] ## roofs on pillars (tests/shut_tests.gd)


func first() -> Dictionary:
	return {"turn": 0.0, "lamps": 1.0, "wall": true}


func _to(x: float, z: float) -> Vector2:
	return Vector2(d.at[0], d.at[1]) + Vector2(x, z).rotated(-deg_to_rad(d.turn))


func shape(w: SliceWorld) -> void: # an even garden, running out into the land
	var mid := Vector2(d.at[0], d.at[1])
	var y := 0.0
	var n := 0
	for i in 12:
		var p := mid + Vector2.from_angle(TAU * i / 12.0) * 20.0
		y += w.height(p.x, p.y)
		n += 1
	y /= n
	for j in range(maxi(0, int(mid.y) - 46 - w.z0), mini(w.deep, int(mid.y) + 47 - w.z0)):
		for i in range(maxi(0, int(mid.x) - 46 - w.x0), mini(w.wide, int(mid.x) + 47 - w.x0)):
			var q := (Vector2(i + w.x0, j + w.z0) - mid).rotated(deg_to_rad(d.turn)).abs()
			var k := 1.0 - smoothstep(36.0, 45.0, maxf(q.x, q.y))
			var at := j * (w.wide + 1) + i
			w.heights[at] = lerpf(w.heights[at], y, k)


func plant() -> void:
	lv.barren = true
	for t: Array in [SliceAshokaGrove.GREAT] + SliceAshokaGrove.TREES.map(func(q): return ["k_mango", q[0], q[1], q[2]]):
		var p := _to(t[1], t[2])
		lv._grow(t[0], Vector3(p.x, lv.height_at(p.x, p.y), p.y), t[3], SliceAshokaGrove._turn_of(t) + deg_to_rad(d.turn))
	lv.barren = false


func keeps_clear(x: float, z: float) -> bool:
	var q := (Vector2(x, z) - Vector2(d.at[0], d.at[1])).rotated(deg_to_rad(d.turn)).abs()
	return maxf(q.x, q.y) < SliceAshokaGrove.WALL + 1.5


func begin() -> void:
	global_position = lv.ground(d.at)
	rotation.y = deg_to_rad(d.turn)
	grove = SliceAshokaGrove.new()
	add_child(grove)
	grove.build_here(lv)
	grove.lit = d.lamps
	held = grove.roofs
