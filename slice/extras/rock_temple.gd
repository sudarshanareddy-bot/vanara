extends SliceExtra
## A temple cut from one rock, standing in a court that is open to the sky (The Palace of Maya; the Kailasa temple at
## Ellora is the model). Its front looks to -x, the way he comes: nothing tall stands on the camera's side.
## While he is inside "area" [x, z, half x, half z] the sky becomes "sky" (daylight); outside, the level's own sky returns.
##   at: [x, z] the middle of the plinth (22 m long, 13 m wide; the top of the tower 21 m), tint, gold

var day := false ## he stands in the daylight of the court (the tests ask)


func first() -> Dictionary:
	return {"at": [0, 0], "tint": [0.62, 0.55, 0.47], "gold": 0.12, "area": [], "sky": ["day", "clear"]}


func begin() -> void:
	var m := Carved.stone(float(d.gold), "courses", SliceRealm.col(d.tint))
	var n := Node3D.new()
	add_child(n)
	n.top_level = true
	n.global_position = lv.ground(d.at)
	var put := func(size: Vector3, at: Vector3, kind: String) -> void: Carved.panel(n, size, at, Carved.as_(m, kind))
	# the plinth and the steps up to it
	put.call(Vector3(23.0, 0.5, 14.0), Vector3(3, 0.25, 0), "vine")
	put.call(Vector3(22.0, 2.2, 13.0), Vector3(3, 1.1, 0), "frieze")
	put.call(Vector3(22.6, 0.4, 13.6), Vector3(3, 2.2, 0), "beads")
	for i in 7:
		put.call(Vector3(0.5, 0.31 * (i + 1), 5.0), Vector3(-11.4 + 0.5 * i, 0.155 * (i + 1), 0), "vine")
	for e in [-1.0, 1.0]:
		put.call(Vector3(3.6, 1.5, 0.9), Vector3(-9.8, 0.75, e * 2.95), "lotus")
		Carved.finial(n, Vector3(-11.2, 1.5, e * 2.95), 0.8, m)
		Carved.pillar(n, Vector3(-15.0, 0, e * 8.5), 10.0, 0.9, m, 0.0, lv) # the two pillars that stand free before it
	# the hall of pillars before the tower
	for x in [-6.6, -3.2, 0.2]:
		for z in ([-4.3, -1.5, 1.5, 4.3] if x < -6.0 else [-4.3, 4.3]):
			Carved.pillar(n, Vector3(x, 2.4, z), 4.5, 0.5, m)
	put.call(Vector3(10.6, 0.7, 11.2), Vector3(-2.9, 6.9, 0), "frieze")
	put.call(Vector3(9.0, 0.9, 9.8), Vector3(-2.9, 7.7, 0), "lotus")
	put.call(Vector3(6.4, 0.6, 7.2), Vector3(-2.9, 8.45, 0), "beads")
	# the tower over the holy room: its body, the door, four storeys that grow smaller, the cap
	put.call(Vector3(9.0, 6.6, 10.0), Vector3(8.5, 5.7, 0), "lotus")
	put.call(Vector3(0.5, 3.8, 3.2), Vector3(3.85, 4.3, 0), "sun")
	for e in [-1.0, 1.0]:
		put.call(Vector3(5.0, 4.2, 0.5), Vector3(8.5, 5.2, e * 5.1), "sun")
	put.call(Vector3(9.8, 0.5, 10.8), Vector3(8.5, 9.15, 0), "frieze")
	for i in 4:
		var w := 8.4 - 1.5 * i
		var y := 9.4 + 2.0 * i
		put.call(Vector3(w, 1.5, w + 1.0), Vector3(8.5, y + 0.75, 0), "lotus" if i % 2 == 0 else "flute")
		put.call(Vector3(w + 0.7, 0.5, w + 1.7), Vector3(8.5, y + 1.75, 0), "frieze")
		for c in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1)]:
			Carved.finial(n, Vector3(8.5 + c.x * w * 0.5, y + 2.0, c.y * (w + 1.0) * 0.5), 0.75, m)
	Carved._put(n, Carved.turned([[2.1, 0.0], [2.6, 0.5], [2.5, 1.3], [1.7, 2.1], [0.5, 2.5]], 8), Carved.as_(m, "flute"), Vector3(8.5, 17.4, 0))
	Carved.finial(n, Vector3(8.5, 19.8, 0), 1.3, Carved.stone(0.95, "courses", SliceRealm.col(d.tint)))
	var g := n.global_position
	lv.world.add_box(Vector2(g.x + 3.0, g.z), Vector2(11.0, 6.5), 0.0, g.y - 1.0, g.y + 9.0)
	lv.world.add_box(Vector2(g.x - 9.8, g.z), Vector2(1.9, 3.4), 0.0, g.y - 1.0, g.y + 1.5)


func tick(_dt: float) -> void:
	if d.area.size() < 4:
		return
	var p := lv.hero.position
	var inside: bool = absf(p.x - float(d.area[0])) < float(d.area[2]) and absf(p.z - float(d.area[1])) < float(d.area[3])
	if inside == day:
		return
	day = inside
	_sky(inside)


## The weather keeps a level's own sky by itself; only a held one stays (as a scene's does).
func _sky(on: bool) -> void:
	var w := lv.weather
	if on:
		w.hold = [d.sky[0], d.sky[1], 2.5]
	elif w.hold.size() == 3 and w.hold[0] == d.sky[0]:
		w.hold = []


func again() -> void:
	_sky(false)
	day = false
