extends Node
## Draws the level from above as a plan, for laying out camps and hiding places:
##   godot --headless -- --slice-map [from=x,z] [to=x,z] [scale=8]
## Grey = land (lighter is higher), white lines = cliffs, sand = trail, red = scorched
## ground, brown = trunks and boughs, blue-grey = stone, bright green = hiding places.

func _ready() -> void:
	var lv: SliceLevel = get_parent().level
	if "words" in OS.get_cmdline_user_args(): # only what the rule for hiding places did
		print("%s: %d thickets grown by the rule" % [lv.plan.id, lv.thickets])
		for r in SliceThicket.report:
			print("    ", r)
		get_tree().quit()
		return
	var a: Vector2 = (lv.plan.middle - lv.plan.half).floor() if lv.plan.id != "prologue" else Vector2(-48, -28)
	var b: Vector2 = (lv.plan.middle + lv.plan.half).ceil() if lv.plan.id != "prologue" else Vector2(48, 144)
	var s := 8
	for q in OS.get_cmdline_user_args():
		if q.begins_with("from="):
			a = Vector2(float(q.substr(5).split(",")[0]), float(q.substr(5).split(",")[1]))
		elif q.begins_with("to="):
			b = Vector2(float(q.substr(3).split(",")[0]), float(q.substr(3).split(",")[1]))
		elif q.begins_with("scale="):
			s = int(q.substr(6))
	var w := lv.world
	var img := Image.create(int((b.x - a.x) * s), int((b.y - a.y) * s), false, Image.FORMAT_RGB8)
	var near := w.boxes.filter(func(bx): return bx.c.x > a.x - 8 and bx.c.x < b.x + 8 and bx.c.y > a.y - 8 and bx.c.y < b.y + 8)
	for j in img.get_height():
		for i in img.get_width():
			var x := a.x + (i + 0.5) / s
			var z := a.y + (j + 0.5) / s
			var y := w.height(x, z)
			var c := Color.from_hsv(0.25, 0.25, clampf(0.25 + y * 0.045, 0.05, 1.0))
			if y < SliceWorld.WATER:
				c = Color(0.1, 0.2, 0.45)
			elif w.grad(x, z).length() > SliceWorld.STEEP:
				c = Color(0.9, 0.9, 0.85)
			elif lv.shape_dist(Vector2(x, z)) < 0.0:
				c = c.lerp(Color(0.8, 0.65, 0.4), 0.5)
			c = c.lerp(Color(0.6, 0.1, 0.05), lv.corruption_at(x, z) * 0.35)
			if w.cover_at(x, z):
				c = c.lerp(Color(0.2, 1.0, 0.2), 0.55)
			for bx: SliceWorld.Box in near:
				var l := bx.local(Vector3(x, 0, z)).abs()
				if l.x < bx.h.x and l.y < bx.h.y:
					c = Color(0.45, 0.5, 0.62)
			img.set_pixel(i, j, c)
	var seen := {}
	for k in w.limbs:
		for l: SliceWorld.Limb in w.limbs[k]:
			if seen.has(l):
				continue
			seen[l] = true
			var n := int(l.length * s) + 1
			for i in n:
				var p := l.at(l.length * i / n)
				var r := maxi(1, int(l.r(l.length * i / n) * s)) if l.prev == null else 1
				_dot(img, a, s, p.x, p.z, r, Color(0.5, 0.28, 0.1) if l.prev == null else Color(0.42, 0.3, 0.2))
	var guards: Array = lv.plan.camps.values().reduce(func(all, c): return all + c.guards, [])
	for m in lv.missions:
		guards += m.d.guards
		for c in m.d.get("captives", []):
			_dot(img, a, s, c.at[0], c.at[1], 5, Color(0.3, 0.7, 1))
		if not m.d.get("drum", []).is_empty():
			_dot(img, a, s, m.d.drum[0], m.d.drum[1], 6, Color(1, 1, 0.2))
	for g in guards:
		var path: Array = g.get("beat", [])
		for i in path.size():
			var p := Vector2(path[i][0], path[i][1])
			var q := Vector2(path[(i + 1) % path.size()][0], path[(i + 1) % path.size()][1])
			for k in 40:
				_dot(img, a, s, lerpf(p.x, q.x, k / 40.0), lerpf(p.y, q.y, k / 40.0), 1, Color(1, 0.5, 0.2))
		var at: Array = g.at if path.is_empty() else path[0]
		_dot(img, a, s, at[0], at[1], 5, Color(1, 0.1, 0.1) if g.kind == "grunt" else Color(0.8, 0.2, 1))
		for l in g.get("looks", []):
			for k in 20:
				_dot(img, a, s, at[0] + sin(deg_to_rad(l)) * k * 0.15, at[1] + cos(deg_to_rad(l)) * k * 0.15, 1, Color(1, 0.8, 0.3))
	for m in range(int(a.x / 10) * 10, int(b.x), 10):
		for j in img.get_height():
			if j % 8 == 0 and m > a.x:
				img.set_pixel(int((m - a.x) * s), j, Color.WHITE if m != 0 else Color.YELLOW)
	for m in range(int(a.y / 10) * 10, int(b.y), 10):
		for i in img.get_width():
			if i % 8 == 0 and m > a.y:
				img.set_pixel(i, int((m - a.y) * s), Color.WHITE if m % 50 != 0 else Color.YELLOW)
	DirAccess.make_dir_recursive_absolute("shots")
	print("%s: %d thickets grown by the rule" % [lv.plan.id, lv.thickets])
	for r in SliceThicket.report:
		print("    ", r)
	for m in lv.missions: # the guards' posts, black
		for g in m.d.get("guards", []) if m.d.get("guards") is Array else []:
			_post(img, g.beat[0] if g.get("beat", []) else g.at, a, s)
	for c: Dictionary in lv.plan.camps.values():
		for g in c.guards:
			_post(img, g.at, a, s)
	img.save_png("shots/map_%s.png" % lv.plan.id)
	print("saved shots/map_%s.png" % lv.plan.id, ", corner ", a, ", ", s, " dots a metre, lines every 10 m")
	get_tree().quit()


func _dot(img: Image, a: Vector2, s: int, x: float, z: float, r: int, c: Color) -> void:
	for j in range(-r, r + 1):
		for i in range(-r, r + 1):
			var q := Vector2i(int((x - a.x) * s) + i, int((z - a.y) * s) + j)
			if i * i + j * j <= r * r and q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height():
				img.set_pixelv(q, c)


func _post(img: Image, p: Array, a: Vector2, s: int) -> void:
	img.fill_rect(Rect2i(int((p[0] - a.x - 0.4) * s), int((p[1] - a.y - 0.4) * s), s, s), Color.BLACK)
