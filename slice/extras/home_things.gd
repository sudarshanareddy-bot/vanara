extends SliceExtra
## What stands about on the way home (chapter 11), each made here: "things": [[kind, x, z, turn, size], ...]; the front looks to -z
##   small_house   one room, plastered, a tiled roof over a veranda, a step 0.45 m high to sit on (its edge 1.9 m before the middle)
##   heap          fallen bricks and split beams, swept together
##   ladder        leans against a wall that is 0.9 m behind it (+z)
##   beans         a clay bowl of beans
##   long_table    a table 5.6 m long (along z), 0.74 high, laid for twelve, with lamps down the middle; benches at x -1.02 and 1.02
##   parapet       a low carved wall round a roof terrace: size = half its length along x; "deep" as the sixth value = half along z; open towards +z in the middle
##   chariot       the flying chariot, standing on the ground (1.1 m high, a stair at its front)
##   fruits        ripe jackfruits, hanging from the trunk of the tree that stands there (a "trees" line at the same place)

const LEAF := Color(0.46, 0.55, 0.16)


func first() -> Dictionary:
	return {"things": []}


func begin() -> void:
	position = Vector3.ZERO
	for q in d.things:
		var n := Node3D.new()
		add_child(n)
		n.position = Vector3(q[1], lv.height_at(q[1], q[2]), q[2])
		n.rotation.y = deg_to_rad(q[3])
		var k: float = q[4] if q.size() > 4 else 1.0
		n.scale = Vector3.ONE * k
		var m := SliceMason.new()
		match q[0]:
			"small_house": _house(m, n, k)
			"heap": _heap(m, int(absf(q[1] * 7 + q[2]))); _solid(n, k, Vector3.ZERO, Vector2(0.8, 0.55), 0.45)
			"ladder": _ladder(m); _solid(n, k, Vector3(0, 0, 0.45), Vector2(0.25, 0.4), 1.6)
			"beans": _beans(n)
			"long_table": _table(m, n)
			"parapet":
				n.scale = Vector3.ONE
				_parapet(m, n, k, float(q[5]))
			"chariot": _chariot(m, n)
			"fruits": _fruits(m, n)
		m.put(n)


func _solid(n: Node3D, k: float, mid: Vector3, half: Vector2, high: float) -> void:
	var p := n.transform * mid
	lv.world.add_box(Vector2(p.x, p.z), half * k, n.rotation.y, n.position.y + mid.y - 0.4, n.position.y + (mid.y + high) * k)


func _house(m: SliceMason, n: Node3D, k: float) -> void:
	m.box("deep", Vector3(0, -0.4, 0.2), Vector3(5.6, 0.85, 4.2)) # the platform; its front edge is the step she sits on
	m.box("pale", Vector3(0, 0.41, -1.72), Vector3(5.7, 0.05, 0.42))
	m.box("pale", Vector3(0, 0.45, 0.85), Vector3(5.0, 2.45, 2.7), 0.015)
	m.box("clay", Vector3(0, 0.45, 0.84), Vector3(5.06, 0.42, 2.76), 0.005) # a band of red earth round the foot, as such houses have
	for x in [-1.55, 1.55]: # windows with bars
		m.box("shade", Vector3(x, 1.25, -0.505), Vector3(0.72, 0.8, 0.04))
		m.box("wood", Vector3(x, 1.17, -0.53), Vector3(0.95, 0.08, 0.14))
		m.box("wood", Vector3(x, 2.05, -0.53), Vector3(0.95, 0.08, 0.12))
		for i in 4:
			m.bar("wood", Vector3(x - 0.27 + 0.18 * i, 1.22, -0.54), Vector3(x - 0.27 + 0.18 * i, 2.08, -0.54), 0.022, 5)
	m.box("wood", Vector3(0, 0.45, -0.51), Vector3(1.25, 2.05, 0.10)) # the door in its frame, and the threshold
	m.box("shade", Vector3(0, 0.5, -0.555), Vector3(1.0, 1.88, 0.02))
	for s in [-1.0, 1.0]:
		m.box("wood", Vector3(s * 0.25, 0.5, -0.575), Vector3(0.47, 1.86, 0.03))
		m.box("bronze", Vector3(s * 0.25, 1.1, -0.595), Vector3(0.42, 0.05, 0.02))
	m.box("pale", Vector3(0, 0.45, -0.66), Vector3(1.4, 0.07, 0.3))
	for s in [-1.0, 1.0]: # veranda posts, turned
		m.turned("wood", Vector3(s * 2.35, 0.45, -1.55), [[0.13, 0.0], [0.13, 0.16], [0.09, 0.22], [0.075, 0.9], [0.10, 1.0], [0.075, 1.1], [0.085, 1.85], [0.15, 1.95], [0.15, 2.02]], 8)
	m.bar("wood", Vector3(-2.75, 2.5, -1.55), Vector3(2.75, 2.5, -1.55), 0.075, 5)
	# the roof: two slopes of tiles, row over row, the front one reaching over the veranda
	for s in [-1.0, 1.0]:
		var run := 2.75 if s < 0 else 2.0
		var foot := Vector3(0, 2.42 if s < 0 else 2.62, 0.75 + s * run)
		var top := Vector3(0, 3.95, 0.75)
		var rows := 8
		for i in rows:
			var a := foot.lerp(top, float(i) / rows)
			var b := foot.lerp(top, (i + 1.35) / rows)
			var mid := (a + b) * 0.5
			var along := Basis(Vector3.RIGHT, atan2(-(b.z - a.z), b.y - a.y) * -1.0)
			m.at = Transform3D(along, mid - along * Vector3(0, a.distance_to(b) * 0.5, 0))
			m.box("brick" if i % 2 else "clay", Vector3.ZERO, Vector3(6.1, a.distance_to(b), 0.07))
		m.at = Transform3D()
	for x in [-2.5, 2.5]: # gables
		m.at = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 2.85, 0.80))
		m.box("pale", Vector3.ZERO, Vector3(2.6, 0.95, 0.10), 0.0)
		m.at = Transform3D()
	m.bar("brick", Vector3(-3.05, 3.97, 0.75), Vector3(3.05, 3.97, 0.75), 0.11, 6)
	_solid(n, k, Vector3(0, 0, 0.2), Vector2(2.8, 2.1), 0.45)
	_solid(n, k, Vector3(0, 0.45, 0.85), Vector2(2.5, 1.4), 3.0)
	for s in [-1.0, 1.0]:
		_solid(n, k, Vector3(s * 2.35, 0.45, -1.55), Vector2(0.13, 0.13), 2.0)


func _heap(m: SliceMason, seed_: int) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = seed_
	for i in 26:
		var up := i / 26.0
		var a := r.randf() * TAU
		var far := (1.0 - up) * r.randf_range(0.2, 0.85)
		m.at = Transform3D(Basis.from_euler(Vector3(r.randf_range(-0.35, 0.35), r.randf() * TAU, r.randf_range(-0.3, 0.3))), Vector3(cos(a) * far, up * 0.38 - 0.03, sin(a) * far * 0.7))
		m.box(["brick", "brick", "deep", "pale"][i % 4], Vector3.ZERO, Vector3(0.38, 0.15, 0.2) * r.randf_range(0.8, 1.3))
	m.at = Transform3D()
	m.bar("wood", Vector3(-1.1, 0.10, 0.2), Vector3(0.6, 0.55, -0.1), 0.08, 5)
	m.bar("wood", Vector3(0.9, 0.06, 0.45), Vector3(-0.2, 0.46, -0.2), 0.065, 5)


func _ladder(m: SliceMason) -> void:
	for s in [-1.0, 1.0]:
		m.bar("wood", Vector3(s * 0.24, 0, 0), Vector3(s * 0.20, 3.3, 0.88), 0.035, 6)
	for i in 9:
		var k := (i + 0.6) / 9.6
		m.bar("wood", Vector3(-0.27, 3.3 * k, 0.88 * k), Vector3(0.27, 3.3 * k, 0.88 * k), 0.022, 5)


func _beans(n: Node3D) -> void:
	n.add_child(SliceStageThings.make("bean_bowl"))


## They grow straight from the bark, on short thick stems.
func _fruits(m: SliceMason, n: Node3D) -> void:
	for q in [[0.9, 1.75, 1.1], [2.5, 2.15, 0.9], [-0.7, 2.5, 1.0], [4.0, 1.5, 0.8], [0.2, 2.95, 0.85]]:
		var out: Vector3 = Vector3(sin(q[0]), 0, cos(q[0]))
		var p: Vector3 = n.global_position + Vector3.UP * float(q[1])
		var r := 0.34
		var best := INF
		for l in _near(p):
			var k := clampf((p - l.a).dot(l.dir) / maxf(l.length, 0.01), 0.0, 1.0)
			var mid: Vector3 = l.a + l.dir * l.length * k
			if mid.distance_to(p) < best:
				best = mid.distance_to(p)
				r = lerpf(l.ra, l.rb, k)
				p = Vector3(mid.x, p.y, mid.z)
		var at: Vector3 = n.to_local(p) + n.global_basis.inverse() * out * (r + 0.17)
		var f := SliceStageThings.make("jackfruit")
		n.add_child(f)
		f.position = at - Vector3(0, 0.24 * q[2], 0)
		f.rotation.y = q[0] * 3.0
		f.scale = Vector3.ONE * q[2]
		m.bar("wood", n.to_local(p) + n.global_basis.inverse() * out * (r * 0.7) + Vector3(0, 0.36, 0), at + Vector3(0, 0.20 * q[2], 0), 0.03, 6)


func _near(p: Vector3) -> Array:
	var out := []
	for cell in lv.world.limbs:
		for l in lv.world.limbs[cell]:
			if absf(l.a.x - p.x) < 2.5 and absf(l.a.z - p.z) < 2.5:
				out.append(l)
	return out


func _table(m: SliceMason, n: Node3D) -> void:
	m.box("wood", Vector3(0, 0.66, 0), Vector3(1.25, 0.08, 5.7))
	m.box("red", Vector3(0, 0.735, 0), Vector3(0.62, 0.012, 5.74), 0.0)
	for z in [-2.4, 0.0, 2.4]:
		for x in [-0.42, 0.42]:
			m.turned("wood", Vector3(x, 0.0, z), [[0.09, 0.0], [0.06, 0.08], [0.05, 0.3], [0.08, 0.42], [0.05, 0.55], [0.08, 0.67]], 8)
	for s in [-1.0, 1.0]:
		m.box("wood", Vector3(s * 1.02, 0.37, 0), Vector3(0.46, 0.08, 5.4))
		for z in [-2.3, 0.0, 2.3]:
			m.box("wood", Vector3(s * 1.02, 0.0, z), Vector3(0.36, 0.38, 0.12))
		_solid(n, 1.0, Vector3(s * 1.02, 0, 0), Vector2(0.25, 2.7), 0.44)
	for i in 6: # plates down both sides
		for s in [-1.0, 1.0]:
			m.turned("bronze", Vector3(s * 0.46, 0.745, -2.0 + i * 0.8), [[0.0, 0.0], [0.14, 0.0], [0.17, 0.025], [0.15, 0.025], [0.12, 0.012], [0.0, 0.012]], 14)
	for z in [-1.7, -0.75, 0.75, 1.7]:
		m.turned("bronze", Vector3(0, 0.745, z), [[0.07, 0.0], [0.02, 0.03], [0.02, 0.12], [0.07, 0.16], [0.075, 0.18], [0.0, 0.165]], 10)
		var f := SliceStageThings.make("flame")
		for x in f.get_children(): # one light for the whole table is enough
			if x is OmniLight3D and z != 0.75:
				f.remove_child(x)
				x.queue_free()
		n.add_child(f)
		f.position = Vector3(0, 0.92, z)
	_solid(n, 1.0, Vector3.ZERO, Vector2(0.62, 2.85), 0.74)


## The roof terrace is paved: no grass between its slabs.
func no_grass(x: float, z: float) -> bool:
	return d.things.any(func(q): return q[0] == "parapet" and absf(x - q[1]) < q[4] and absf(z - q[2]) < q[5])


func _parapet(m: SliceMason, n: Node3D, hx: float, hz: float) -> void:
	var nx := int(hx * 2 / 1.5)
	var nz := int(hz * 2 / 1.5)
	for i in nx:
		for j in nz:
			var dark := (i + j) % 2 == 0
			m.box("sand" if dark else "clay", Vector3(-hx + (i + 0.5) * hx * 2 / nx, -0.3, -hz + (j + 0.5) * hz * 2 / nz), Vector3(hx * 2 / nx - 0.03, 0.315 if dark else 0.312, hz * 2 / nz - 0.03), 0.0)
	m.box("wood", Vector3(0, -0.3, 0), Vector3(hx * 2, 0.30, hz * 2), 0.0)
	var one := func(a: Vector3, b: Vector3):
		var mid := (a + b) * 0.5
		var size := Vector3(absf(a.x - b.x) + 0.34, 0.62, absf(a.z - b.z) + 0.34)
		m.box("sand", mid + Vector3(0, -0.5, 0), size + Vector3(0, 0.5, 0))
		m.box("clay", mid + Vector3(0, 0.62, 0), Vector3(size.x + 0.1, 0.09, size.z + 0.1))
		_solid(n, 1.0, mid, Vector2(size.x, size.z) * 0.5, 0.7)
	one.call(Vector3(-hx, 0, -hz), Vector3(-hx, 0, hz))
	one.call(Vector3(hx, 0, -hz), Vector3(hx, 0, hz))
	one.call(Vector3(-hx, 0, hz), Vector3(hx, 0, hz))
	one.call(Vector3(-hx, 0, -hz), Vector3(-2.0, 0, -hz))
	one.call(Vector3(2.0, 0, -hz), Vector3(hx, 0, -hz))
	for x in [-hx, hx]:
		for z in [-hz, hz]:
			m.turned("pale", Vector3(x, 0.6, z), [[0.26, 0.0], [0.26, 0.2], [0.18, 0.28], [0.24, 0.4], [0.16, 0.55], [0.0, 0.7]], 10)


func _chariot(m: SliceMason, n: Node3D) -> void:
	var c := SliceCarver.new()
	c.box(Vector3(0, -0.4, 0), Vector3(6.2, 0.95, 10.0), "petals", false, true)
	c.box(Vector3(0, 0.55, 0), Vector3(9.0, 0.55, 14.0), "geese", false, true, true)
	for s in [-1.0, 1.0]:
		c.box(Vector3(s * 4.38, 1.9, 0), Vector3(0.18, 0.12, 14.0), "beads", false, true, true)
		for i in 15:
			c.box(Vector3(s * 4.38, 1.1, -6.5 + i * 13.0 / 14), Vector3(0.11, 0.8, 0.11), "", false, true)
	c.box(Vector3(0, 1.9, -6.88), Vector3(9.0, 0.12, 0.18), "beads", false, true, true)
	for i in 10:
		c.box(Vector3(-4.0 + i * 8.0 / 9, 1.1, -6.88), Vector3(0.11, 0.8, 0.11), "", false, true)
	for i in 4:
		c.box(Vector3(0, -0.4, 7.15 + 0.34 * i), Vector3(2.6, 1.28 - 0.27 * i, 0.36), "", false, true)
	var e := MeshInstance3D.new()
	e.mesh = c.mesh()
	e.material_override = SliceOrnate.stone("lanka", null)
	n.add_child(e)
	_solid(n, 1.0, Vector3.ZERO, Vector2(4.5, 7.0), 1.1)
	m.box("red", Vector3(0, 1.1, 0), Vector3(2.6, 0.03, 13.6))
