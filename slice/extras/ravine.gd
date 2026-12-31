extends SliceExtra
## A ravine with a flat bed between two cliffs of loose shale, closed at both ends: nobody gets out over the sides.
##   "line": [[x, z, half as wide as the bed there], ...]   "high": metres of the cliffs
##   "sheer": from this z on the cliffs are one wall, without the ledge halfway up that the rest has
##   "prints": [[x, z, yaw, length, "man" (a rim of pressed earth that somebody can lie in)], ...] footprints of a giant
##   "torn": [[x, z, yaw, size, kind], ...] trees that somebody has pulled out and thrown away: they lie, a trunk one can step over
##   "pits": [[x, z, r], ...] where his heel sank in: rain fills them, and whoever feeds in one sticks in it

const DEEP := 0.95

var pits: Array = [] ## {c, r, y, pool, level, wet}


func first() -> Dictionary:
	return {"high": 15.0, "sheer": 9999.0, "prints": [], "pits": [], "torn": []}


## Metres past the edge of the bed: negative inside.
func off(p: Vector2) -> float:
	var best := INF
	for i in d.line.size() - 1:
		var a: Array = d.line[i]
		var b: Array = d.line[i + 1]
		var ab := Vector2(b[0] - a[0], b[1] - a[1])
		var t := clampf((p - Vector2(a[0], a[1])).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
		best = minf(best, p.distance_to(Vector2(a[0], a[1]) + ab * t) - lerpf(a[2], b[2], t))
	return best


func shape(w: SliceWorld) -> void:
	var row := w.wide + 1
	for j in w.deep + 1:
		for i in row:
			var p := Vector2(w.x0 + i, w.z0 + j)
			var n := w._edge.get_noise_2d(p.x * 0.7, p.y * 0.7) * 2.0 + w._edge.get_noise_2d(p.x * 2.1 + 50.0, p.y * 2.1) * 0.7
			var o := off(p) - n * 0.8
			var y := w._noise.get_noise_2d(p.x * 1.6, p.y * 1.6) * 0.10
			if o > 0.0:
				var first_ := 0.62 if p.y < float(d.sheer) else 1.0
				y += float(d.high) * (first_ * smoothstep(0.0, 1.8, o) + (1.0 - first_) * smoothstep(4.0 + n, 6.5 + n, o))
				y += w._roll.get_noise_2d(p.x, p.y) * 5.0 * smoothstep(6.0, 16.0, o)
			for q in d.pits:
				y -= DEEP * (1.0 - smoothstep(0.35, 1.0, p.distance_to(Vector2(q[0], q[1])) / float(q[2])))
			w.heights[j * row + i] = y


func keeps_clear(x: float, z: float) -> bool:
	return off(Vector2(x, z)) < 2.0


func no_grass(x: float, z: float) -> bool:
	return d.prints.any(func(q): return Vector2(x - q[0], z - q[1]).length() < 1.9) or d.pits.any(func(q): return Vector2(x - q[0], z - q[1]).length() < float(q[2]))


## The shale breaks off in his hand.
func rock_holds(p: Vector3) -> int:
	return -1 if off(Vector2(p.x, p.z)) > -2.6 else 0


func begin() -> void:
	for q in d.prints:
		_print(q)
	for q in d.torn:
		var m := MeshInstance3D.new()
		m.mesh = lv._make_tree_mesh(int(q[4]))
		m.set_meta("dressed", true)
		lv.add_child(m)
		var way := Vector3(sin(deg_to_rad(q[2])), 0, cos(deg_to_rad(q[2])))
		var r: float = 0.40 * float(q[3])
		var far := 3.4 * float(q[3]) # a straight trunk so far, then its boughs
		var a := lv.ground([q[0], q[1]]) + Vector3(0, r * 0.8, 0)
		var b := lv.ground([q[0] + way.x * far, q[1] + way.z * far]) + Vector3(0, r * 0.7, 0)
		var y := (b - a).normalized()
		var x := y.cross(Vector3.UP).normalized()
		m.global_transform = Transform3D(Basis(x, y, x.cross(y)) * float(q[3]), a)
		lv.world.add_limb(a, b, r, r * 0.75)
		var roots := SliceVines.new() # its roots are still full of earth
		lv.add_child(roots)
		roots.tangle(Vector3.ZERO, Vector3.FORWARD, Vector3.RIGHT, int(absf(q[0]) * 10.0) + 3)
		roots.show_life(0.0, 0.0, 0.0)
		roots.global_transform = Transform3D(Basis(x, -y, -x.cross(y)) * 0.62 * float(q[3]), a - y * 0.1)
	for q in d.pits:
		var at := lv.ground([q[0], q[1]])
		pits.append({"c": Vector2(q[0], q[1]), "r": float(q[2]), "at": at, "level": 0.0, "wet": 0.0, "pool": SliceWaterWork.pool(lv, at, float(q[2]) * 1.2, at.y - 0.05, at.y + DEEP - 0.22)})
		pits[-1].pool.visible = false


## A foot has pressed the earth out to all sides: a sole, five toes, and a rim that casts a shadow.
func _print(q: Array) -> void:
	const G := 0.09
	var long: float = q[3]
	var n := int(long * 0.75 / G)
	var pos := PackedVector3Array()
	var col := PackedColorArray()
	var uv := PackedVector2Array()
	var turn := Basis(Vector3.UP, deg_to_rad(float(q[2])))
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			var p := Vector2(i, j) * G
			var s := _sole(p / long) * long # metres outside its edge
			var y := 0.02 + 0.24 * smoothstep(-0.10, 0.07, s) * (1.0 - smoothstep(0.10, 0.52, s)) - 0.10 * smoothstep(0.45, 0.62, s)
			y += lv.world.split.get_noise_2d(p.x * 9.0 + q[0], p.y * 9.0) * 0.035
			var o := turn * Vector3(p.x, 0, p.y) + Vector3(q[0], 0, q[1])
			pos.append(Vector3(o.x, lv.height_at(o.x, o.z) + y, o.z))
			col.append(Color(0.0, 0.0, 0.0, 1.0).lerp(Color(1.0, 0.0, 1.0, 1.0), 0.0))
			uv.append(Vector2(1.0 - smoothstep(-0.02, 0.10, s), 0.0))
	SliceExtra.sheet(lv, pos, col, uv, n * 2 + 1, lv._ground_material())


static func _sole(p: Vector2) -> float:
	var ball := (p - Vector2(0.02, 0.13)) / Vector2(1.0, 1.15)
	var best := minf(ball.length() - 0.19, (p - Vector2(0.0, -0.30)).length() - 0.135)
	var t := clampf((p.y + 0.30) / 0.43, 0.0, 1.0)
	best = minf(best, absf(p.x - 0.035 * sin(t * PI)) - lerpf(0.125, 0.18, t) + (0.0 if t > 0.0 and t < 1.0 else 1.0))
	for i in 5: # the toes, the great one first
		best = minf(best, (p - Vector2(-0.135 + i * 0.075, 0.405 - 0.018 * i * i)).length() - (0.062 if i == 0 else 0.044))
	return best


func gifted(what: String, at: Vector3, _dir: Vector3, reach: float) -> void:
	if what != "varuna":
		return
	for p in pits:
		if Vector2(at.x, at.z).distance_to(p.c) < reach * 0.6 + p.r * 0.5:
			p.wet = 16.0
			for x in lv.demons:
				if is_instance_valid(x) and not x.dead and Vector2(x.position.x, x.position.z).distance_to(p.c) < p.r + 0.4:
					lv.gifts.ail(x, "mud", 9.0)


func gift_spots(what: String) -> Array:
	return pits.filter(func(p): return p.wet <= 0.0).map(func(p): return p.at) if what == "varuna" else []


func tick(dt: float) -> void:
	for p in pits:
		p.wet -= dt
		p.level = move_toward(p.level, 1.0 if p.wet > 0.0 else 0.0, dt * (0.8 if p.wet > 0.0 else 0.25))
		p.pool.visible = p.level > 0.02
		p.pool.position.y = lerpf(p.pool.low, p.pool.high, p.level)
