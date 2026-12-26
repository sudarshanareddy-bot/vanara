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
			if s < 0.1 or s > 4.4 or p.y > level.plan.d.get("landfall", 9999.0) or s > 2.8 and rng.randf() < 0.55:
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
