extends SceneTree
## Makes the granite boulders of the Hampi hills: slice/assets/env/granite/boulder_<n>.res.
##   godot --headless --script tools/make_boulders.gd
## Each is a block cut by a few flat faces, its edges worn round by rain and
## sun, two metres across, standing in the middle of its own widest part.
## Colour and cracks come from granite.gdshaderinc, so none has a texture.

const KINDS := 7
const OUT := "res://slice/assets/env/granite/"


func _init() -> void:
	for n in KINDS:
		var rng := RandomNumberGenerator.new()
		rng.seed = 100 + n
		var flat := [1.0, 0.62, 0.8, 1.25, 0.5, 0.9, 0.7][n] as float # how tall for its width
		var long := [1.0, 1.25, 1.0, 0.9, 1.5, 1.35, 1.1][n] as float
		var worn := [7.0, 6.0, 9.0, 7.0, 5.0, 10.0, 6.0][n] as float # high: sharper edges
		var faces := []
		for i in 6: # a rough block
			var v: Vector3 = [Vector3.UP, Vector3.DOWN, Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD][i]
			faces.append([(v + _any(rng) * 0.28).normalized(), rng.randf_range(0.78, 0.95)])
		for i in 5: # corners broken off
			faces.append([_any(rng), rng.randf_range(0.92, 1.12)])
		var lumps := FastNoiseLite.new()
		lumps.seed = n
		lumps.frequency = 0.55
		lumps.fractal_octaves = 3
		var ball := _ball(20)
		var pts: PackedVector3Array = ball[0]
		for i in pts.size():
			var d := pts[i]
			var sum := 0.0
			for f in faces:
				var c: float = d.dot(f[0])
				if c > 0.0:
					sum += pow(c / f[1], worn)
			var r := pow(sum, -1.0 / worn)
			r *= 1.0 + lumps.get_noise_3dv(d * 2.0) * 0.13
			pts[i] = d * r * Vector3(long, flat, 1.0 / sqrt(long))
		var nor := PackedVector3Array()
		nor.resize(pts.size())
		var idx: PackedInt32Array = ball[1]
		for i in range(0, idx.size(), 3):
			var c := (pts[idx[i + 2]] - pts[idx[i]]).cross(pts[idx[i + 1]] - pts[idx[i]])
			for k in 3:
				nor[idx[i + k]] += c
		for i in nor.size():
			nor[i] = nor[i].normalized()
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = pts
		arr[Mesh.ARRAY_NORMAL] = nor
		arr[Mesh.ARRAY_INDEX] = idx
		var im := ImporterMesh.new()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr)
		im.generate_lods(25.0, 60.0, [])
		var mesh := im.get_mesh()
		mesh.resource_name = "boulder_%d" % n
		ResourceSaver.save(mesh, OUT + "boulder_%d.res" % n, ResourceSaver.FLAG_COMPRESS)
		print("boulder ", n, " ", idx.size() / 3, " triangles, ", mesh.get_aabb().size)
	quit()


func _any(rng: RandomNumberGenerator) -> Vector3:
	return Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized()


## A ball made from a cube of n x n squares a side: [points, corners].
func _ball(n: int) -> Array:
	var pts := PackedVector3Array()
	var idx := PackedInt32Array()
	var at := {}
	for side in 6:
		var up: Vector3 = [Vector3.UP, Vector3.DOWN, Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD][side]
		var u := Vector3(up.y, up.z, up.x)
		var v := up.cross(u)
		var ids := []
		for j in n + 1:
			for i in n + 1:
				var p := up + u * tan((i * 2.0 / n - 1.0) * PI / 4.0) + v * tan((j * 2.0 / n - 1.0) * PI / 4.0)
				var key := Vector3i((p * 1000.0).round())
				if not at.has(key):
					at[key] = pts.size()
					pts.append(p.normalized())
				ids.append(at[key])
		for j in n:
			for i in n:
				var a: int = j * (n + 1) + i
				idx.append_array([ids[a], ids[a + n + 1], ids[a + 1], ids[a + 1], ids[a + n + 1], ids[a + n + 2]])
	return [pts, idx]
