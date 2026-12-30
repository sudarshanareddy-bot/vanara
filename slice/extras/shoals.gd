extends SliceExtra
## Sandbanks in the sea, solid ground to build and to fight on: "list" [[x, z, half wide, half long, metres above the water]].


func first() -> Dictionary:
	return {"list": [], "free": []}


func shape(w: SliceWorld) -> void:
	var edge := FastNoiseLite.new()
	edge.seed = 41
	edge.frequency = 0.07
	for q in d.list:
		var out := 1.75
		for j in range(maxi(int(q[1] - q[3] * out) - w.z0, 0), mini(int(q[1] + q[3] * out) - w.z0, w.deep) + 1):
			for i in range(maxi(int(q[0] - q[2] * out) - w.x0, 0), mini(int(q[0] + q[2] * out) - w.x0, w.wide) + 1):
				var x := float(w.x0 + i)
				var z := float(w.z0 + j)
				var r := pow(pow(absf(x - q[0]) / q[2], 2.6) + pow(absf(z - q[1]) / q[3], 2.6), 1.0 / 2.6) + edge.get_noise_2d(x, z) * 0.22
				var y: float = SliceCountry.WATER + lerpf(q[4], -5.0, smoothstep(0.70, 1.62, r)) + 0.18 * edge.get_noise_2d(x * 1.7, z * 1.7)
				var k := j * (w.wide + 1) + i
				w.heights[k] = maxf(w.heights[k], y)


## What lies and grows on them: creepers and tufts of dune grass in patches, shells, coral stones and driftwood towards the
## water. "free": [[x, z, radius], ...] stays bare sand, for fights and roads.
func begin() -> void:
	global_transform = Transform3D.IDENTITY
	var rng := RandomNumberGenerator.new()
	rng.seed = 88
	var where := FastNoiseLite.new()
	where.seed = 5
	where.frequency = 0.10
	var things := {"grass": [], "vine": [], "shell": [], "stone": []}
	for q in d.list:
		for i in int(q[2] * q[3] * 7.0):
			var x: float = q[0] + rng.randf_range(-1.15, 1.15) * q[2]
			var z: float = q[1] + rng.randf_range(-1.15, 1.15) * q[3]
			var up := lv.height_at(x, z) - SliceCountry.WATER
			if up < 0.12 or lv.extras.any(func(o): return o != self and o.keeps_clear(x, z)):
				continue
			var bare: bool = d.free.any(func(f): return Vector2(x - f[0], z - f[1]).length() < f[2])
			var n := where.get_noise_2d(x, z)
			var kind := ""
			if up > 0.55 and not bare and n > 0.0:
				kind = "grass" if rng.randf() < 0.75 else "vine" if rng.randf() < 0.5 else ""
			elif rng.randf() < 0.22:
				kind = "shell" if up < 0.8 or rng.randf() < 0.3 else ""
			elif up < 0.6 and rng.randf() < 0.05:
				kind = "stone"
			if kind != "":
				var s: float = {"grass": rng.randf_range(0.7, 1.35), "vine": rng.randf_range(0.7, 1.1), "shell": rng.randf_range(0.8, 1.6), "stone": rng.randf_range(0.25, 0.7)}[kind]
				things[kind].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3.ONE * s), Vector3(x, lv.height_at(x, z) - (0.2 * s if kind == "stone" else 0.0), z)))
	var skin := SliceStrand._skin(0.85)
	var rocks := SliceBoulders.models()
	for kind in things:
		for k in 3:
			var part: Array = []
			for i in things[kind].size():
				if i % 3 == k:
					part.append(things[kind][i])
			if part.is_empty():
				continue
			var mesh: Mesh
			match kind:
				"grass": mesh = _tuft(k)
				"vine": mesh = SliceStrand._vine(k)
				"shell": mesh = SliceStrand._shell(k)
				"stone":
					mesh = rocks[k]
					var b := mesh.get_aabb()
					for i in part.size():
						part[i] = part[i] * Transform3D(Basis.from_scale(Vector3.ONE * 1.6 / b.size.length()), -Vector3(b.get_center().x, b.position.y, b.get_center().z) * 1.6 / b.size.length())
			var mm := SliceBoulders.many(mesh, part, SliceBoulders.material(lv.ground_mask) if kind == "stone" else skin)
			mm.set_meta("dressed", true)
			add_child(mm)


## Dune grass: blades that bend outwards, straw-coloured at the tips.
static func _tuft(which: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 300 + which
	for i in 26:
		var a := rng.randf() * TAU
		var dir := Vector3(cos(a), 0, sin(a))
		var side := dir.cross(Vector3.UP) * rng.randf_range(0.012, 0.020)
		var tall := rng.randf_range(0.35, 0.75)
		var out := rng.randf_range(0.12, 0.42)
		var foot := dir * rng.randf_range(0.0, 0.12) - Vector3(0, 0.05, 0)
		var last := foot
		for k in 3:
			var u := (k + 1) / 3.0
			var p := foot + dir * out * u * u + Vector3(0, tall * (u - 0.28 * u * u), 0)
			var w0 := 1.0 - k / 3.0
			var c := Color(0.13, 0.19, 0.05).lerp(Color(0.46, 0.41, 0.18), u)
			SliceStrand._tri(st, last - side * w0, last + side * w0, p + side * (1.0 - u), c, Vector3.UP)
			if u < 1.0:
				SliceStrand._tri(st, last - side * w0, p + side * (1.0 - u), p - side * (1.0 - u), c, Vector3.UP)
			last = p
	return st.commit()
