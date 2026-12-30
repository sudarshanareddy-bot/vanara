extends SliceExtra
## Level floors for built places: "floors": [[x0, z0, x1, z1, height, (bank)], ...], later ones win; each meets the land
## round it in a slope of `bank` metres. Put it before the extras that dig into the floor.
##   "slabs": [[x0, z0, x1, z1], ...]   there old slabs lie, worn, some gone, grass between them
##   "stairs": [[x0, z0, x1, z1, y0, y1, "x" or "z"]]   steps from the low end to the high end along that axis
##   "fronts": [[x, z, x, z, y0, y1]]   the laid stone that holds a floor up
##   "rails": [[x, z, x, z, y]]   a parapet of dressed stone with posts, here and there fallen away
##   "bastions": [[x, z, half wide, half deep, y0, y1]]   a tower that stands out into the river at the end of a wall
##   "crowns": [[x0, z0, x1, z1, y, half deep]]   the top of a wall: a ledge on corbels and a row of rounded teeth, some of them broken
##   "rapids": [[x0, z0, x1, z1], ...]  water that nobody swims: it carries him back to where he last stood

var _stood := Vector3.INF
var _told := 0.0


func first() -> Dictionary:
	return {"floors": [], "bank": 1.0, "bare": true, "slabs": [], "stairs": [], "rapids": [], "fronts": [], "rails": [], "bastions": [], "crowns": [], "says": "The current is too strong. I'll never get through like this."}


func shape(w: SliceWorld) -> void:
	for f: Array in d.floors:
		var bank: float = f[5] if f.size() > 5 else d.bank
		_level(w, f, bank, func(_x: float, _z: float) -> float: return f[4])
	for s: Array in d.stairs:
		_level(w, s, 0.0, func(x: float, z: float) -> float: return lerpf(s[4], s[5], clampf((x - s[0]) / (s[2] - s[0]) if s[6] == "x" else (z - s[1]) / (s[3] - s[1]), 0.0, 1.0)))


func _level(w: SliceWorld, f: Array, bank: float, high: Callable) -> void:
	for j in range(maxi(floori(f[1] - bank) - w.z0, 0), mini(ceili(f[3] + bank) - w.z0, w.deep) + 1):
		for i in range(maxi(floori(f[0] - bank) - w.x0, 0), mini(ceili(f[2] + bank) - w.x0, w.wide) + 1):
			var x := float(w.x0 + i)
			var z := float(w.z0 + j)
			var off := Vector2(maxf(maxf(f[0] - x, x - f[2]), 0.0), maxf(maxf(f[1] - z, z - f[3]), 0.0)).length()
			if off < bank or off == 0.0:
				var k := j * (w.wide + 1) + i
				w.heights[k] = lerpf(high.call(x, z), w.heights[k], smoothstep(0.0, bank, off) if bank > 0.0 else 0.0)


func keeps_clear(x: float, z: float) -> bool:
	return d.bare and (d.floors + d.stairs).any(func(f): return x > f[0] - 1.0 and x < f[2] + 1.0 and z > f[1] - 1.0 and z < f[3] + 1.0)


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for s: Array in d.slabs:
		var z: float = s[1]
		var row := 0
		while z < s[3] - 0.3:
			var deep := minf(rng.randf_range(1.2, 1.7), s[3] - z)
			var x: float = s[0] - (0.7 if row % 2 else 0.0)
			while x < s[2] - 0.3:
				var long := rng.randf_range(1.5, 2.6)
				var a := maxf(x, s[0])
				var b := minf(x + long, s[2])
				x += long
				var c := Vector2((a + b) * 0.5, z + deep * 0.5)
				var h := Vector2((b - a) * 0.5 - 0.035, deep * 0.5 - 0.035)
				if h.x < 0.2 or rng.randf() < 0.07:
					continue
				_slab(st, c, h, rng)
			z += deep
			row += 1
	for s: Array in d.stairs:
		var along_x: bool = s[6] == "x"
		var n := maxi(2, roundi(absf(float(s[5]) - float(s[4])) / 0.24))
		for i in n:
			var k := (i + 0.5) / n
			var c := Vector2(lerpf(s[0], s[2], k), (s[1] + s[3]) * 0.5) if along_x else Vector2((s[0] + s[2]) * 0.5, lerpf(s[1], s[3], k))
			var h := Vector2((s[2] - s[0]) * 0.5 / n + 0.02, (s[3] - s[1]) * 0.5) if along_x else Vector2((s[2] - s[0]) * 0.5, (s[3] - s[1]) * 0.5 / n + 0.02)
			var y := lerpf(s[4], s[5], k)
			SliceBronze.block(st, Vector3(c.x, y - 0.42, c.y), Vector3(h.x, 0.5, h.y), 0.0, rng.randf_range(0.78, 1.0), 0.03)
	for s: Array in d.fronts:
		SliceBronze.wall(lv, self, Vector2(s[0], s[1]), Vector2(s[2], s[3]), s[4], s[5], 1.1, false)
	for s: Array in d.crowns:
		_crown(st, s, rng)
	for s: Array in d.bastions:
		_bastion(st, s, rng)
	for s: Array in d.rails:
		_rail(st, Vector2(s[0], s[1]), Vector2(s[2], s[3]), s[4], rng)
	if not (d.slabs.is_empty() and d.stairs.is_empty() and d.rails.is_empty() and d.bastions.is_empty() and d.crowns.is_empty()):
		var n := MeshInstance3D.new()
		n.mesh = st.commit()
		n.material_override = SliceBronze.stone(lv)
		n.set_meta("dressed", true)
		add_child(n)


func _crown(st: SurfaceTool, s: Array, rng: RandomNumberGenerator) -> void:
	var a := Vector2(s[0], s[1])
	var b := Vector2(s[2], s[3])
	var way := (b - a).normalized()
	var yaw := atan2(-way.y, way.x)
	var side := way.orthogonal()
	var deep: float = s[5]
	var y: float = s[4]
	var n := maxi(1, roundi(a.distance_to(b) / 1.3))
	var step := a.distance_to(b) / n
	for i in n:
		var p := a + way * step * (i + 0.5)
		SliceBronze.block(st, Vector3(p.x, y + 0.10, p.y), Vector3(step * 0.5 - 0.01, 0.13, deep + 0.26), yaw, rng.randf_range(0.7, 0.95), 0.04)
		for q in [-1.0, 1.0]:
			var c: Vector2 = p + side * q * (deep + 0.10)
			SliceBronze.block(st, Vector3(c.x, y - 0.13, c.y), Vector3(0.16, 0.12, 0.15), yaw, 0.85, 0.03)
			if rng.randf() < 0.14:
				continue
			var t: Vector2 = p + side * q * (deep + 0.06)
			var high := 0.40 if rng.randf() > 0.12 else 0.18
			SliceBronze.block(st, Vector3(t.x, y + 0.22 + high, t.y), Vector3(step * 0.36, high, 0.15), yaw, rng.randf_range(0.75, 1.0), 0.12)


## Courses of laid stone that grow a little narrower, a ledge, and a crown of rounded teeth.
func _bastion(st: SurfaceTool, s: Array, rng: RandomNumberGenerator) -> void:
	var y: float = s[4]
	while y < s[5] - 0.9:
		var up := minf(rng.randf_range(0.55, 0.75), float(s[5]) - 0.9 - y)
		var k: float = 1.0 + 0.10 * (1.0 - (y - s[4]) / (s[5] - s[4]))
		for side in 4:
			var along: float = (s[2] if side % 2 == 0 else s[3]) * k
			var out: float = (s[3] if side % 2 == 0 else s[2]) * k
			var n := maxi(1, roundi(along * 2.0 / 1.5))
			for i in n:
				var c := Vector2(-along + (i + 0.5) * along * 2.0 / n, out - 0.28).rotated(side * PI * 0.5)
				SliceBronze.block(st, Vector3(s[0] + c.x, y + up * 0.5, s[1] + c.y), Vector3(along / n - 0.012, up * 0.5 - 0.010, 0.30), -side * PI * 0.5, rng.randf_range(0.72, 1.0), 0.035)
		y += up
	SliceBronze.block(st, Vector3(s[0], s[5] - 0.75, s[1]), Vector3(s[2] + 0.28, 0.16, s[3] + 0.28), 0.0, 1.0, 0.06)
	SliceBronze.block(st, Vector3(s[0], s[5] - 0.42, s[1]), Vector3(s[2] + 0.10, 0.22, s[3] + 0.10), 0.0, 0.85, 0.05)
	for i in 5:
		for q in [-1.0, 1.0]:
			SliceBronze.block(st, Vector3(s[0] + (i - 2) * s[2] * 0.46, s[5] + 0.12, s[1] + q * (s[3] - 0.12)), Vector3(s[2] * 0.16, 0.36, 0.20), 0.0, rng.randf_range(0.85, 1.05), 0.10)
	for q in [-1.0, 1.0]:
		SliceBronze.block(st, Vector3(s[0] + q * (s[2] - 0.12), s[5] + 0.12, s[1]), Vector3(0.20, 0.36, s[3] * 0.4), 0.0, rng.randf_range(0.85, 1.05), 0.10)
	lv.world.add_box(Vector2(s[0], s[1]), Vector2(s[2], s[3]), 0.0, s[4], s[5])


func _rail(st: SurfaceTool, a: Vector2, b: Vector2, y: float, rng: RandomNumberGenerator) -> void:
	var way := (b - a).normalized()
	var yaw := atan2(-way.y, way.x)
	var n := maxi(1, roundi(a.distance_to(b) / 2.4))
	var step := a.distance_to(b) / n
	for i in n + 1:
		var p := a + way * step * i
		SliceBronze.block(st, Vector3(p.x, y + 0.5, p.y), Vector3(0.24, 0.55, 0.24), yaw, rng.randf_range(0.85, 1.0), 0.05)
		SliceBronze.block(st, Vector3(p.x, y + 1.14, p.y), Vector3(0.31, 0.09, 0.31), yaw, 1.05, 0.04)
		SliceBronze.block(st, Vector3(p.x, y + 1.33, p.y), Vector3(0.16, 0.12, 0.16), yaw + 0.785, 1.0, 0.07)
		if i == n or rng.randf() < 0.08:
			continue
		var m := a + way * step * (i + 0.5)
		var half := step * 0.5 - 0.25
		SliceBronze.block(st, Vector3(m.x, y + 0.86, m.y), Vector3(half, 0.10, 0.17), yaw, rng.randf_range(0.85, 1.05), 0.03)
		SliceBronze.block(st, Vector3(m.x, y + 0.10, m.y), Vector3(half, 0.14, 0.19), yaw, rng.randf_range(0.8, 1.0), 0.03)
		for j in 4:
			var q := m + way * (half * 2.0) * ((j + 0.5) / 4.0 - 0.5)
			SliceBronze.block(st, Vector3(q.x, y + 0.5, q.y), Vector3(0.09, 0.27, 0.08), yaw, rng.randf_range(0.8, 0.95), 0.03)
	lv.world.add_box((a + b) * 0.5, Vector2(a.distance_to(b) * 0.5, 0.2), yaw, y - 0.5, y + 1.0)


## One slab that lies on the ground as it is there; over a channel or a basin none lies.
func _slab(st: SurfaceTool, c: Vector2, h: Vector2, rng: RandomNumberGenerator) -> void:
	var y := lv.height_at(c.x, c.y)
	for q in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		if absf(lv.height_at(c.x + q.x * (h.x + 0.5), c.y + q.y * (h.y + 0.5)) - y) > 0.12:
			return
	SliceBronze.block(st, Vector3(c.x, y - 0.10 + rng.randf_range(-0.012, 0.012), c.y), Vector3(h.x, 0.14, h.y), rng.randf_range(-0.006, 0.006), rng.randf_range(0.66, 1.0), 0.03)


func sweeps(p: Vector3) -> bool:
	return lv.height_at(p.x, p.z) < SliceCountry.WATER - 0.2 and d.rapids.any(func(r): return p.x > r[0] and p.x < r[2] and p.z > r[1] and p.z < r[3])


func tick(dt: float) -> void:
	if d.rapids.is_empty():
		return
	var h := lv.hero
	_told -= dt
	SliceCountry.drag = Vector3.ZERO
	if h.mover.state == "swim" and sweeps(h.position) and _stood != Vector3.INF:
		var to := (_stood - h.position) * Vector3(1, 0, 1)
		if to.length() < 2.6 or h.mover.pos.distance_to(_stood) < 2.6: # he pulls himself out where he fell in
			h.mover.place(_stood)
			h.position = _stood
			return
		SliceCountry.drag = to.normalized() * 7.0
		if _told <= 0.0:
			_told = 14.0
			lv.hud.say("Angada", d.says, 3.0)
	elif h.mover.grounded() and h.position.y > SliceCountry.WATER + 0.6 and lv.world.grad(h.position.x, h.position.z).length() < 0.5:
		_stood = h.position
