class_name SliceCauseway
extends MultiMeshInstance3D
## The stones the vanaras threw into the sea: rough hewn blocks along both sides of the
## bridge, the outer ones half under water. The ground below them has the same height
## (SliceCountry.cut), so that whoever steps on one stands on it. One draw call.

const STEP := 1.75


func _init(level: SliceLevel) -> void:
	var w := level.world
	name = "Causeway"
	material_override = stone(level)
	var rng := RandomNumberGenerator.new()
	rng.seed = 22
	var all: Array[Transform3D] = []
	var road: Array = level.plan.d.land.road
	var z: float = maxf(road[0][1], level.plan.middle.y - level.plan.half.y - 60.0)
	var to: float = level.plan.middle.y + level.plan.half.y + 20.0
	while z < to:
		var x := level.plan.middle.x - level.plan.half.x - 4.0
		while x < level.plan.middle.x + level.plan.half.x + 4.0:
			x += STEP
			var p := Vector2(x + rng.randf_range(-0.4, 0.4), z + rng.randf_range(-0.4, 0.4))
			var s := w.country.wet(p.x, p.y)
			if s < 0.1 or s > 4.4 or p.y > level.plan.d.get("landfall", 9999.0) or s > 2.8 and (rng.randf() < 0.55 or w.country.gap and p.y > w.country.gap[0] and p.y < w.country.gap[1]):
				continue
			var size := Vector3(rng.randf_range(1.7, 2.9), rng.randf_range(1.8, 2.8), rng.randf_range(1.5, 2.3))
			var top := w.height(p.x, p.y) + rng.randf_range(-0.1, 0.22) if s < 2.8 else SliceWorld.WATER + rng.randf_range(-0.3, 0.6)
			var lean := 0.05 + 0.07 * s
			var turn := Basis.from_euler(Vector3(rng.randf_range(-lean, lean), rng.randf() * TAU, rng.randf_range(-lean, lean)))
			all.append(Transform3D(turn * Basis.from_scale(size), Vector3(p.x, top - size.y * 0.5, p.y)))
		z += STEP
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = _block()
	multimesh.instance_count = all.size()
	for i in all.size():
		multimesh.set_instance_transform(i, all[i])


## What such a block is made of.
static func stone(level: SliceLevel) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://slice/causeway.gdshader")
	SliceBoulders.dress(m)
	m.set_shader_parameter("mask", level.ground_mask)
	m.set_shader_parameter("slab", SliceRealm.col(level.plan.d.get("slab", level.plan.realm.slab)))
	m.set_shader_parameter("tide", float(level.plan.realm.level))
	return m


# ------------------------------------------------------------------ it grows
## "grows" in the land of a level: {"from": [x, z], "to": z, "half": m, "while": id}. While that
## step is being played the host goes on building: stone after stone flies over and settles at
## the end of the road, row by row, and whoever walks there is carried.
class End:
	extends MultiMeshInstance3D

	const FLIGHT := 0.95
	const ACROSS := 5
	var lv: SliceLevel
	var at: Array[Transform3D] = []
	var lies := 0
	var _fall: Array = [] ## [number, seconds, where it was thrown from]
	var _next := 1.0
	var _thrown := 0
	var _g: Dictionary

	func _init(level: SliceLevel, g: Dictionary) -> void:
		lv = level
		_g = g
		name = "BridgeEnd"
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		var top: float = level.world.height(g.from[0], g.from[1] - 3.0)
		var z: float = g.from[1]
		while z < g.to:
			var row: Array[Transform3D] = []
			for i in ACROSS:
				var x: float = g.from[0] + (float(i) / (ACROSS - 1) * 2.0 - 1.0) * g.half + rng.randf_range(-0.25, 0.25)
				var size := Vector3(2.0 * g.half / (ACROSS - 1) + rng.randf_range(0.1, 0.4), 2.6, STEP + rng.randf_range(0.2, 0.5))
				var turn := Basis.from_euler(Vector3(rng.randf_range(-0.04, 0.04), rng.randf_range(-0.12, 0.12), rng.randf_range(-0.04, 0.04)))
				row.insert(rng.randi() % (row.size() + 1), Transform3D(turn * Basis.from_scale(size), Vector3(x, top - size.y * 0.5 + rng.randf_range(-0.05, 0.05), z + rng.randf_range(-0.15, 0.15))))
			at.append_array(row)
			z += STEP
		material_override = SliceCauseway.stone(level)
		multimesh = MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = SliceCauseway._block()
		multimesh.instance_count = at.size()
		multimesh.visible_instance_count = 0
		cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF # a shadow on the bridge would mean danger
		custom_aabb = AABB(Vector3(g.from[0] - 14.0, -6, g.from[1] - 16.0), Vector3(28, 30, g.to - g.from[1] + 20.0))

	func _process(dt: float) -> void:
		if lv.mode == "title":
			return
		if _thrown < at.size():
			var pace := 0.0
			for m in lv.missions:
				if m.d.id == _g["while"]:
					pace = 4.0 if m.done else 1.0 if not m.waits() and m.get("_wave") >= 0 else 0.0
			_next -= dt * pace
			if _next <= 0.0:
				_next = randf_range(1.1, 2.2)
				var to := at[_thrown].origin
				_fall.append([_thrown, 0.0, to + Vector3((-1.0 if randf() < 0.5 else 1.0) * randf_range(9, 13), 12.0, -2.0)])
				_thrown += 1
				multimesh.visible_instance_count = _thrown
		for f in _fall.duplicate():
			f[1] = f[1] + dt / FLIGHT
			var k: float = minf(f[1], 1.0)
			var home := at[f[0]]
			var p: Vector3 = (f[2] as Vector3).lerp(home.origin, k)
			p.y = lerpf((f[2] as Vector3).y, home.origin.y, k * k)
			multimesh.set_instance_transform(f[0], Transform3D(home.basis.rotated(Vector3.BACK, (1.0 - k) * 2.2), p))
			if k >= 1.0:
				_fall.erase(f)
				_settle(home.origin)

	func _settle(p: Vector3) -> void:
		lies += 1
		SliceFx.splash(lv, Vector3(p.x, SliceWorld.WATER, p.z + 0.8), 2.2)
		SliceFx.burst(lv, p + Vector3(0, 1.4, 0), "dust", Vector3.UP, 0.7)
		lv.audio.play_at("slam", p, -9.0, randf_range(0.8, 1.1))
		if lies % ACROSS == 0: # a whole row: it carries
			var z: float = _g.from[1] + (lies / ACROSS - 1) * STEP
			lv.world.add_box(Vector2(_g.from[0], z), Vector2(_g.half + 0.8, STEP * 0.5 + 0.05), 0.0, SliceWorld.WATER - 3.0, lv.world.height(_g.from[0], _g.from[1] - 3.0))


## One row of stones across the road, laid in the sea ("span" of carry.gd): his own in the
## middle, and the host throws the rest beside it. Each goes under, comes up again and
## rocks on the waves until it lies still: the sea has promised to carry them.
class Row:
	extends MultiMeshInstance3D

	var lv: SliceLevel
	var _homes: Array[Transform3D] = []
	var _t := 0.0
	var _down := 0
	var _since: Array[float] = [] ## when each of them met the water
	var _rings: Array[int] = []
	const ROCKS := 4.2 ## seconds until it lies still

	func _init(level: SliceLevel, x: float, z: float, long: float, half: float, top: float, still: bool) -> void:
		lv = level
		_t = 99.0 if still else 0.0
		var rng := RandomNumberGenerator.new()
		rng.seed = int(z * 10.0)
		var many := maxi(3, roundi(half / 1.1))
		for i in many:
			var off := (float(i + 1) / 2 if i % 2 else -float(i) / 2) * 2.0 * half / many
			var size := Vector3(2.0 * half / many + rng.randf_range(0.05, 0.3), 2.8, long + rng.randf_range(0.05, 0.35))
			var turn := Basis.from_euler(Vector3(rng.randf_range(-0.03, 0.03), rng.randf_range(-0.09, 0.09), rng.randf_range(-0.03, 0.03)))
			_homes.append(Transform3D(turn * Basis.from_scale(size), Vector3(x + off, top - size.y * 0.5 + rng.randf_range(-0.03, 0.05), z)))
		material_override = SliceCauseway.stone(level)
		multimesh = MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = SliceCauseway._block()
		multimesh.instance_count = many
		custom_aabb = AABB(Vector3(x - 14.0, -8, z - 8.0), Vector3(28, 26, 16))
		_process(0.0)

	func _process(dt: float) -> void:
		_t += dt
		for i in _homes.size():
			var home := _homes[i]
			var k := clampf((_t - (0.0 if i == 0 else 0.25 + 0.16 * i)) / (0.3 if i == 0 else 0.8), 0.0, 1.0)
			var from := home.origin + (Vector3(0, 1.2, 0) if i == 0 else Vector3(signf(home.origin.x - _homes[0].origin.x) * 4.5, 3.6, 0.5)) # low and from the sides, never past the camera
			var p := from.lerp(home.origin, k)
			p.y = lerpf(from.y, home.origin.y, k * k)
			multimesh.set_instance_transform(i, Transform3D((home.basis if i == 0 else home.basis.rotated(Vector3.RIGHT, (k - 1.0) * 2.0)) if k > 0.0 else Basis.from_scale(Vector3.ONE * 0.001), p))
			if k >= 1.0 and i < _since.size():
				var t := _t - _since[i]
				if t < ROCKS:
					var swing := exp(-1.1 * t) * smoothstep(ROCKS, ROCKS - 0.8, t)
					p.y -= 0.85 * swing * sin(4.6 * t) # under, up, and under again
					var lean := Vector3(0.10 * sin(3.7 * t), 0.0, 0.14 * sin(4.1 * t + i)) * swing
					multimesh.set_instance_transform(i, Transform3D(Basis.from_euler(lean) * home.basis, p))
					if _rings[i] < 3 and t > 0.34 + 0.75 * _rings[i]: # each time it comes up
						_rings[i] += 1
						SliceBits.of(lv).ripple(Vector3(home.origin.x, SliceWorld.WATER + 0.05, home.origin.z), 3.4 - 0.6 * _rings[i])
			if k >= 1.0 and i >= _down:
				_down = i + 1
				_since.append(_t if _t < 50.0 else -99.0)
				_rings.append(0)
				if _t < 50.0:
					SliceFx.splash(lv, Vector3(home.origin.x, SliceWorld.WATER, home.origin.z + 0.6), 2.2)
					lv.audio.play_at("slam", home.origin, -7.0, randf_range(0.8, 1.05))
		if _down >= _homes.size() and _t - _since[-1] > ROCKS:
			set_process(false)


## A block of 1 m with its edges knocked off.
static func _block() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := Geometry3D.build_box_planes(Vector3.ONE * 0.5) # six sides, then the corners cut away
	for c in [Vector3(1, 1, 1), Vector3(-1, 1, 1), Vector3(1, -1, 1), Vector3(-1, -1, 1), Vector3(1, 1, -1), Vector3(-1, 1, -1), Vector3(1, -1, -1), Vector3(-1, -1, -1)]:
		var n: Vector3 = c.normalized()
		faces.append(Plane(n, 0.866 - 0.1 - 0.05 * sin(c.x * 3.0 + c.y * 5.0 + c.z * 7.0)))
	for a in 3: # and the long edges
		for u in [-1.0, 1.0]:
			for v in [-1.0, 1.0]:
				var n := Vector3.ZERO
				n[(a + 1) % 3] = u
				n[(a + 2) % 3] = v
				faces.append(Plane(n.normalized(), 0.7071 - 0.045))
	for f in faces.size():
		# the outline of this side: a wide square, cut by all the others
		var n: Vector3 = faces[f].normal
		var u := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
		var v := n.cross(u)
		var o := n * faces[f].d
		var poly := PackedVector3Array([o + u * 2 + v * 2, o + u * 2 - v * 2, o - u * 2 - v * 2, o - u * 2 + v * 2])
		for g in faces.size():
			if g != f and poly.size() > 2:
				poly = Geometry3D.clip_polygon(poly, faces[g])
		for i in range(1, poly.size() - 1):
			var tri := [poly[0], poly[i], poly[i + 1]]
			if (tri[1] - tri[0]).cross(tri[2] - tri[0]).dot(n) > 0.0: # front faces run clockwise seen from outside
				tri = [tri[0], tri[2], tri[1]]
			for q in tri:
				st.set_normal(n)
				st.add_vertex(q)
	return st.commit()
