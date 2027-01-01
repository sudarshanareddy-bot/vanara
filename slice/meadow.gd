class_name SliceMeadow
extends Node3D
## The living grass: tens of thousands of small clumps, drawn in 12 m squares
## so only what the camera sees costs anything. It keeps off the trail, the
## burnt camps, cliffs, ruins and water. Drifts of flowers stand in it (never
## red: red flowers mark a hiding place). The burnt camps have grass and
## flowers too, but those rise only when the rakshasas are gone.

const CELL := 12.0
const PER_M := 3.5 ## clumps along one metre at full density
const FAR := 40.0
const BEYOND := 36.0 ## metres of grass past the land, up into the hills
const THICK := [0.4, 0.7, 1.0] ## share of the clumps drawn: low, medium, high

## Kans white, gold, champa cream, violet of the vinca, pale rose.
const HUES := [Color(0.62, 0.60, 0.52), Color(0.78, 0.42, 0.02), Color(0.30, 0.13, 0.52), Color(0.66, 0.50, 0.16), Color(0.60, 0.20, 0.38)]

var beds := PackedVector3Array() ## where flowers stand thick: butterflies go there
var _tiles: Array[MultiMeshInstance3D] = []


func build(lv: SliceLevel, mask: Texture2D) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://slice/grass.gdshader")
	mat.set_shader_parameter("mask", mask)
	var realm := lv.plan.realm
	mat.set_shader_parameter("low_a", SliceRealm.col(realm.low_a))
	mat.set_shader_parameter("low_b", SliceRealm.col(realm.low_b))
	mat.set_shader_parameter("soil_much", float(realm.soil_much))
	var hue_list: Array = HUES if realm.hues.is_empty() else realm.hues.map(func(h): return SliceRealm.col(h))
	var clump := _clump_mesh(mat)
	var later := mat.duplicate() as ShaderMaterial
	later.set_shader_parameter("regrow", 1.0)
	var clump_later := clump.duplicate() as ArrayMesh
	clump_later.surface_set_material(0, later)
	var gay := mat.duplicate() as ShaderMaterial
	gay.set_shader_parameter("bloom", 1.0)
	var flower := _flower_mesh(gay)
	var drift := FastNoiseLite.new()
	drift.seed = 40
	drift.frequency = 0.085
	var sort := FastNoiseLite.new()
	sort.seed = 63
	sort.frequency = 0.03
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var tuft := FastNoiseLite.new()
	tuft.seed = 21
	tuft.frequency = 0.07
	var w := lv.world
	var x0 := lv.plan.middle.x - lv.plan.half.x - BEYOND
	var z0 := lv.plan.middle.y - lv.plan.half.y - BEYOND
	var nx := ceili((lv.plan.half.x * 2.0 + BEYOND * 2.0) / CELL)
	var nz := ceili((lv.plan.half.y * 2.0 + BEYOND * 2.0) / CELL)
	var step := 1.0 / PER_M
	for cz in nz:
		for cx in nx:
			var o := Vector3(x0 + (cx + 0.5) * CELL, 0, z0 + (cz + 0.5) * CELL)
			var spots: Array[Transform3D] = []
			var burnt: Array[Transform3D] = []
			var heads: Array[Transform3D] = []
			var hues := PackedColorArray()
			for m in int(CELL * CELL):
				# decided once a square metre, then filled: cheap to build
				var mx := x0 + cx * CELL + m % int(CELL)
				var mz := z0 + cz * CELL + m / int(CELL)
				var here := Vector2(mx + 0.5, mz + 0.5)
				var sown := lv.plants.mix_at(here.x, here.y)
				if sown == "clear" or lv.draft and sown == "":
					continue
				if not lv.plan.paving.is_empty() and lv.plan.stone_dist(here) < -0.2:
					continue # nothing creeps in between the slabs
				if lv.extras.any(func(q): return q.no_grass(here.x, here.y)):
					continue
				if lv.plan.d.town and lv.in_court(here.x, here.y):
					continue # a paved street is swept
				var d := lv.shape_dist(here)
				var burn := lv.corruption_at(here.x, here.y)
				var verge := d < -0.9 and burn < 0.2 # tufts that creep in over the trail
				if (verge and (d < -2.6 or drift.get_noise_2d(here.y, here.x) < -0.55 - (d + 0.9) * 0.3)) or w.country.wet(here.x, here.y) > -0.6 or w.stony_at(here.x, here.y) or w.grad(here.x, here.y).length() > 0.95:
					continue
				if lv._in_ruin(here.x, here.y):
					continue
				if realm.grass < 1.0 and SliceRealm.luck(here.x, here.y) > realm.grass or realm.sand > -50.0 and w.height(here.x, here.y) < realm.sand + 0.2 or realm.walls > 0.0 and w.rim(here.x, here.y) > -1.0:
					continue
				var scorched := burn > 0.55 or (d < -0.9 and not verge)
				var lush := clampf(tuft.get_noise_2d(here.x, here.y) * 1.3 + 0.55, 0.12, 1.0)
				var edge := smoothstep(-0.9, 1.6, d) * (1.0 - smoothstep(0.1, 0.55, burn))
				if verge:
					edge = lerpf(0.72, 0.15, clampf((-0.9 - d) / 1.7, 0, 1))
				if scorched: # the green that comes back
					edge = 0.8
				var wet := w.pond_at(here.x, here.y)
				if wet > 0.35:
					continue
				lush = maxf(lush, smoothstep(-1.6, 0.0, wet) * 1.35) # rushes along the water
				var tall := lerpf(0.13, 0.27, edge) + lush * lush * 0.24 * edge
				var f := drift.get_noise_2d(here.x, here.y) * 1.7 + (0.35 if scorched else 0.0)
				var many := int(smoothstep(0.12, 0.65, f) * 3.4 * smoothstep(-0.4, 0.8, 1.0 if scorched else d) + rng.randf() * 0.9)
				if sown == "open":
					tall *= 1.45
				if lv.plan.realm.dry > 0.0: # nothing flowers in a dead land
					many = 0
				many = int(many * float(realm.blooms) + SliceRealm.luck(here.y, here.x) * 0.99) if realm.blooms != 1.0 else many
				tall *= float(realm.tall)
				var hue: Color = hue_list[int((sort.get_noise_2d(here.x, here.y) * 0.9 + 0.5 + rng.randf() * 0.3) * hue_list.size()) % hue_list.size()]
				if many >= 3 and rng.randf() < 0.09 and w.pond_at(here.x, here.y) <= 0.0:
					beds.append(Vector3(here.x, w.height(here.x, here.y), here.y))
				for i in many:
					var x := mx + rng.randf()
					var z := mz + rng.randf()
					var s := maxf(tall * 1.15, 0.24) * rng.randf_range(0.75, 1.6)
					heads.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(0.9 + s, s, 0.9 + s)), Vector3(x - o.x, w.height(x, z) - 0.015, z - o.z)))
					hues.append(hue)
				for i in int(PER_M * PER_M):
					if rng.randf() > 0.25 + 0.75 * edge:
						continue
					var x := mx + rng.randf()
					var z := mz + rng.randf()
					var s := tall * rng.randf_range(0.75, 1.3)
					var b := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(0.8 + s, s, 0.8 + s))
					(burnt if scorched else spots).append(Transform3D(b, Vector3(x - o.x, w.height(x, z) - 0.015, z - o.z)))
			if not heads.is_empty():
				_tile(flower, heads, o, hues, 34.0)
			for q in [[clump, spots], [clump_later, burnt]]:
				if not q[1].is_empty():
					_shuffle(q[1], rng)
					_tile(q[0], q[1], o)
	set_quality(SliceLevel.quality)


func set_quality(q: int) -> void:
	for t in _tiles:
		t.multimesh.visible_instance_count = int(t.multimesh.instance_count * THICK[q])
		t.visibility_range_end = float(t.get_meta("far")) * SliceLevel.reach(0.65, q)


func _shuffle(a: Array, rng: RandomNumberGenerator) -> void:
	# so that drawing only the first part thins the grass evenly
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var t: Transform3D = a[i]
		a[i] = a[j]
		a[j] = t


func _tile(clump: Mesh, spots: Array[Transform3D], o: Vector3, hues := PackedColorArray(), far := FAR) -> void:
	var buf := PackedFloat32Array()
	buf.resize(spots.size() * (12 if hues.is_empty() else 16))
	var k := 0
	for i in spots.size():
		var t := spots[i]
		for r in 3:
			buf[k] = t.basis.x[r]
			buf[k + 1] = t.basis.y[r]
			buf[k + 2] = t.basis.z[r]
			buf[k + 3] = t.origin[r]
			k += 4
		if not hues.is_empty():
			for c in 4:
				buf[k + c] = hues[i][c]
			k += 4
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = not hues.is_empty()
	mm.mesh = clump
	mm.instance_count = spots.size()
	mm.buffer = buf
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.position = o
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = far
	mi.set_meta("far", far)
	add_child(mi)
	_tiles.append(mi)


## Nine curved blades, one metre tall (scaled down when planted).
func _clump_mesh(mat: Material) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b in 9:
		var a := TAU * b / 9.0 + rng.randf_range(-0.3, 0.3)
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-out.z, 0, out.x)
		var root := out * rng.randf_range(0.03, 0.17)
		var tall := rng.randf_range(0.6, 1.0)
		var bow := rng.randf_range(0.06, 0.2)
		var wide := rng.randf_range(0.03, 0.046) # broad soft blades: a full clump, not wires
		var shade := Color(rng.randf(), 0, 0)
		var pts := []
		for r in [[0.0, 0.8], [0.5, 1.0], [1.0, 0.0]]:
			var p: Vector3 = root + Vector3(0, r[0] * tall, 0) + out * bow * r[0] * r[0]
			pts.append([p - side * wide * r[1], p + side * wide * r[1], r[0]])
		for t in [[0, 0, 0, 1, 1, 1], [0, 0, 1, 1, 1, 0], [1, 0, 1, 1, 2, 0]]:
			for v in 3:
				st.set_color(shade)
				st.set_normal(out)
				st.set_uv(Vector2(float(b) / 9.0, pts[t[v * 2]][2]))
				st.add_vertex(pts[t[v * 2]][t[v * 2 + 1]])
	st.index()
	st.set_material(mat)
	return st.commit()


## Four stems with open flowers, a metre tall (scaled down when planted).
## Vertex colour: a random shade, 1 for the yellow heart, 1 for petals.
func _flower_mesh(mat: Material) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var put := func(p: Vector3, col: Color, up: float, n: Vector3) -> void:
		st.set_color(col)
		st.set_normal(n)
		st.set_uv(Vector2(0.3, up))
		st.add_vertex(p)
	for b in 4:
		var a := TAU * b / 4.0 + rng.randf_range(-0.5, 0.5)
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-out.z, 0, out.x) * 0.008
		var root := out * rng.randf_range(0.02, 0.1)
		var tip: Vector3 = root + out * rng.randf_range(0.04, 0.2) + Vector3(0, rng.randf_range(0.7, 1.0), 0)
		var shade := rng.randf()
		put.call(root - side, Color(shade, 0, 0), 0.0, out)
		put.call(root + side, Color(shade, 0, 0), 0.0, out)
		put.call(tip, Color(shade, 0, 0), 0.7, out)
		var face := (Vector3.UP * 1.6 + out * 0.5).normalized()
		var u := face.cross(Vector3(0.3, 0, 1)).normalized()
		var v := face.cross(u)
		var wide := rng.randf_range(0.03, 0.05)
		for i in 5:
			var e := TAU * i / 5.0
			var l := (u * cos(e) + v * sin(e))
			var across := (u * -sin(e) + v * cos(e)) * wide * 0.52
			var mid: Vector3 = tip + l * wide * 0.66 + Vector3(0, 0.02, 0)
			var c := Color(shade, 0, 1)
			put.call(tip, c, 1.0, face)
			put.call(mid + across, c, 1.0, face)
			put.call(tip + l * wide * 1.25, c, 1.0, face)
			put.call(tip, c, 1.0, face)
			put.call(tip + l * wide * 1.25, c, 1.0, face)
			put.call(mid - across, c, 1.0, face)
		for i in 3:
			var e := TAU * i / 3.0
			var e2 := TAU * (i + 1) / 3.0
			put.call(tip + Vector3(0, 0.045, 0), Color(shade, 1, 0), 0.8, face)
			put.call(tip + Vector3(0, 0.02, 0) + (u * cos(e) + v * sin(e)) * wide * 0.36, Color(shade, 1, 0), 0.8, face)
			put.call(tip + Vector3(0, 0.02, 0) + (u * cos(e2) + v * sin(e2)) * wide * 0.36, Color(shade, 1, 0), 0.8, face)
	st.index()
	st.set_material(mat)
	return st.commit()
