extends SliceExtra
## The supper of one person (chapter 10, The Waking Giant): behind the wall of Lanka a table as long as a street, with heaps
## of rice, bread, fruit and roasted meat, jars of wine as tall as a man, and lamps. Valmiki's Ramayana, Yuddha Kanda 60.
##   {"do": "feast", "id", "at": [x, z] the middle, "long": metres, "yaw": degrees}


func first() -> Dictionary:
	return {"long": 17.0, "yaw": 0.0}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 17.0


func shape(w: SliceWorld) -> void: # a level yard
	var row := w.wide + 1
	var c := Vector2(d.at[0], d.at[1])
	var y := w.heights[clampi(roundi(c.y) - w.z0, 0, w.deep) * row + clampi(roundi(c.x) - w.x0, 0, w.wide)]
	for j in w.deep + 1:
		for i in w.wide + 1:
			var far := maxf(absf(w.x0 + i - c.x) * 0.8, absf(w.z0 + j - c.y))
			if far < 19.0:
				w.heights[j * row + i] = lerpf(y, w.heights[j * row + i], smoothstep(14.0, 19.0, far))


func begin() -> void:
	position = lv.ground(d.at)
	rotation.y = deg_to_rad(d.yaw)
	var rng := RandomNumberGenerator.new()
	rng.seed = 60
	var m := SliceMason.new()
	var l: float = d.long
	const HIGH := 2.5 # a table for somebody thirteen metres tall
	m.box("wood", Vector3(0, HIGH - 0.35, 0), Vector3(l, 0.35, 4.4))
	m.box("red", Vector3(0, HIGH, 0), Vector3(l * 0.98, 0.04, 2.2))
	m.box("gold", Vector3(0, HIGH - 0.05, 2.22), Vector3(l, 0.12, 0.06))
	m.box("gold", Vector3(0, HIGH - 0.05, -2.22), Vector3(l, 0.12, 0.06))
	var n := 5
	for i in n:
		for z in [-1.7, 1.7]:
			m.turned("wood", Vector3(lerpf(-l * 0.46, l * 0.46, float(i) / (n - 1)), 0, z), [[0.4, -0.2], [0.4, 0.15], [0.2, 0.4], [0.32, 1.1], [0.2, 1.8], [0.38, HIGH - 0.3]], 10)
	var x := -l * 0.46
	var k := 0
	while x < l * 0.46:
		var c := Vector3(x, HIGH + 0.04, rng.randf_range(-0.7, 0.7))
		match k % 5:
			0: _heap(m, c, 0.95, 1.1, "pale", rng) # rice
			1: # a whole roast on a tray
				m.turned("bronze", c, [[0.5, 0.0], [1.25, 0.1], [1.3, 0.2], [1.1, 0.14], [0.0, 0.14]], 20)
				m.turned("wood", c + Vector3(0, 0.14, 0), [[0.6, 0.0], [0.85, 0.3], [0.7, 0.68], [0.3, 0.86], [0.0, 0.9]], 9, 0.0, 0.06)
			2: # flat bread, one on the other
				for i in 9:
					m.turned("stone", c + Vector3(rng.randf_range(-0.08, 0.08), 0.12 * i, rng.randf_range(-0.08, 0.08)), [[0.68, 0.0], [0.74, 0.05], [0.68, 0.11], [0.0, 0.12]], 14)
			3: # fruit in a bronze bowl
				m.turned("bronze", c, [[0.35, 0.0], [0.4, 0.1], [0.95, 0.5], [1.0, 0.56], [0.9, 0.5], [0.0, 0.45]], 20)
				for i in 16:
					var a := i * 2.4
					var r := 0.72 * sqrt(1.0 - i / 16.0)
					_ball(m, c + Vector3(cos(a) * r, 0.5 + 0.045 * i, sin(a) * r), 0.24, ["red", "gold", "wood"][i % 3])
			4: _jar(m, c, 0.62)
		x += 1.62
		k += 1
	for i in 11: # wine: the full ones stand, the empty ones lie
		var a := i * 1.9
		var p := Vector3((1.0 if i % 2 else -1.0) * (l * 0.5 + 1.6 + 1.15 * (i / 4)), 0.0, -2.6 + 1.7 * (i % 4))
		if i % 4 == 3:
			m.at = Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, PI * 0.5), p + Vector3(0, 0.6, 0))
			_jar(m, Vector3(0, -0.8, 0), 1.0)
			m.at = Transform3D()
		else:
			_jar(m, p, 1.0)
	m.put(self, 90.0)
	lv.world.add_box(Vector2(position.x, position.z), Vector2(l * 0.5, 2.2), rotation.y, position.y, position.y + HIGH)
	for i in 4:
		var f := SliceFx.fire(0.5, true)
		add_child(f)
		f.position = Vector3(lerpf(-l * 0.5, l * 0.5, i / 3.0), 1.5, -4.4)
		var b := SliceMason.new()
		b.turned("bronze", f.position - Vector3(0, 1.5, 0), [[0.45, -0.1], [0.45, 0.06], [0.1, 0.2], [0.08, 1.2], [0.42, 1.42], [0.46, 1.52], [0.0, 1.44]], 14)
		b.put(self, 90.0)


func _heap(m: SliceMason, c: Vector3, r: float, h: float, what: String, rng: RandomNumberGenerator) -> void:
	m.turned("bronze", c, [[r * 0.7, 0.0], [r * 1.15, 0.12], [r * 1.18, 0.18], [0.0, 0.14]], 20)
	m.turned(what, c + Vector3(0, 0.12, 0), [[r, 0.0], [r * 0.82, h * 0.35], [r * 0.5, h * 0.72], [r * 0.18, h * 0.95], [0.0, h]], 13, rng.randf(), 0.05)


func _ball(m: SliceMason, c: Vector3, r: float, what: String) -> void:
	m.turned(what, c, [[0.0, -r], [r * 0.7, -r * 0.7], [r, 0.0], [r * 0.7, r * 0.7], [0.0, r]], 8)


func _jar(m: SliceMason, c: Vector3, k: float) -> void:
	m.turned("deep", c, [[0.3 * k, 0.0], [0.62 * k, 0.45 * k], [0.66 * k, 0.8 * k], [0.4 * k, 1.25 * k], [0.24 * k, 1.42 * k], [0.36 * k, 1.6 * k], [0.28 * k, 1.6 * k], [0.0, 1.45 * k]], 14)
	m.turned("gold", c + Vector3(0, 0.78 * k, 0), [[0.67 * k, 0.0], [0.69 * k, 0.05 * k], [0.66 * k, 0.1 * k]], 14)
