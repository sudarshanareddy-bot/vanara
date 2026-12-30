class_name SlicePond
extends Node3D
## Still water in the meadow, knee-deep: lotus on it, rushes round it, rings
## where Angada wades. The basin itself is dug in world.gd.

var lv: SliceLevel


func build(level: SliceLevel) -> void:
	lv = level
	var mat := SliceWater.mat("pool.gdshader", "pond")
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	for i in lv.plan.ponds.size():
		var p: Vector4 = lv.plan.ponds[i]
		var y: float = lv.world.pond_level[i]
		var mi := MeshInstance3D.new()
		mi.mesh = _sheet(p)
		mi.material_override = mat
		mi.position = Vector3(p.x, y, p.y)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 60.0
		add_child(mi)
		# lotus in two or three rafts, open water between them
		for raft in 3:
			var a := raft * 2.3 + 0.6
			var mid := Vector2(p.x, p.y) + Vector2(cos(a), sin(a)) * p.z * 0.56
			for k in 5:
				var at := mid + Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * 1.25
				if lv.world.pond_at(at.x, at.y) > 0.7:
					if lv.plan.realm.id != "cave": # they need the sun
						lv._mm_add("k_lotus", Vector3(at.x, y + 0.02, at.y), rng.randf_range(0.55, 0.95), rng.randf() * TAU, true)
		# a few mossy stones at the edge
		for k in 7:
			var a := rng.randf() * TAU
			for step in 60:
				var at := Vector2(p.x, p.y) + Vector2(cos(a), sin(a)) * (p.z * 1.5 - step * 0.1)
				if lv.world.pond_at(at.x, at.y) > -0.42:
					at -= Vector2(cos(a), sin(a)) * -0.15
					lv._mm_add("rock_moss_set_01", Vector3(at.x, lv.height_at(at.x, at.y) - 0.12, at.y), rng.randf_range(0.25, 0.5), rng.randf() * TAU, true)
					break


## The water, only where the pond is: on a slope a square sheet would stick out of the ground at its corners.
func _sheet(p: Vector4) -> ArrayMesh:
	const STEP := 0.5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	var n := int(ceil((p.z * 1.25 + 0.5) / STEP))
	for j in range(-n, n):
		for i in range(-n, n):
			var c := [Vector2(i, j) * STEP, Vector2(i + 1, j) * STEP, Vector2(i + 1, j + 1) * STEP, Vector2(i, j + 1) * STEP]
			if not c.any(func(v): return lv.world.pond_at(p.x + v.x, p.y + v.y) > -0.42):
				continue
			for k in [0, 1, 2, 0, 2, 3]:
				st.set_uv(c[k])
				st.add_vertex(Vector3(c[k].x, 0, c[k].y))
	st.generate_tangents()
	return st.commit()
