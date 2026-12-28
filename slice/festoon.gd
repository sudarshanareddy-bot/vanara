class_name SliceFestoon
extends Node3D
## A city on a day of joy. In a level's file:
##   "garlands": [[x, up, z, x, up, z], ...]   strings of marigolds and mango leaves, from here to there
##   "windows":  the id of a step of type "marks": with every lamp that is lit there, more windows of the houses light up

const EVERY := 0.17 ## metres from flower to flower

var lv: SliceLevel
var _panes: Array[MeshInstance3D] = []
var _lit := 0.0


func setup(level: SliceLevel) -> void:
	lv = level
	_strings(lv.plan.d.garlands)
	if lv.plan.d.windows != "":
		_panes = lv.buildings.homes
		_shine()


func _strings(lines: Array) -> void:
	var flowers: Array[Transform3D] = []
	var leaves: Array[Transform3D] = []
	for one in lines:
		var g: Array = [one.at[0], one.up, one.at[1], one.to[0], one.up, one.to[1]] if one is Dictionary else one # from the level builder: {at, to, up}
		var a := Vector3(g[0], lv.height_at(g[0], g[2]) + g[1], g[2])
		var b := Vector3(g[3], lv.height_at(g[3], g[5]) + g[4], g[5])
		var n := maxi(4, int(a.distance_to(b) / EVERY))
		var along := (b - a).normalized()
		var sag := a.distance_to(b) * 0.085
		for i in n + 1:
			var k := float(i) / n
			var p := a.lerp(b, k) - Vector3(0, sag * 4.0 * k * (1.0 - k), 0)
			flowers.append(Transform3D(Basis.from_euler(Vector3(i * 1.3, i * 2.1, 0)), p))
			if i % 3 == 1: # a mango leaf hangs under every third
				leaves.append(Transform3D(Basis(Vector3.UP, atan2(along.x, along.z) + PI / 2 + sin(i * 1.7) * 0.4), p - Vector3(0, 0.05, 0)))
	if flowers.is_empty():
		return
	var s := SphereMesh.new()
	s.radius = 0.105
	s.height = 0.16
	s.radial_segments = 6
	s.rings = 3
	var bloom := StandardMaterial3D.new()
	bloom.vertex_color_use_as_albedo = true
	bloom.roughness = 0.85
	s.material = bloom
	_lay(s, flowers, [Color(0.92, 0.23, 0.01), Color(0.95, 0.30, 0.01), Color(0.98, 0.47, 0.02)])
	var leaf := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(0, 0, 0), Vector3(0.05, -0.12, 0.02), Vector3(0, -0.34, 0), Vector3(-0.05, -0.12, 0.02)])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3(0, 0, 1), Vector3(0.4, 0, 0.9), Vector3(0, 0, 1), Vector3(-0.4, 0, 0.9)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	leaf.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var green := StandardMaterial3D.new()
	green.vertex_color_use_as_albedo = true
	green.cull_mode = BaseMaterial3D.CULL_DISABLED
	green.roughness = 0.7
	leaf.surface_set_material(0, green)
	_lay(leaf, leaves, [Color(0.12, 0.3, 0.05), Color(0.17, 0.36, 0.07)])


func _lay(mesh: Mesh, at: Array[Transform3D], colours: Array) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
		mm.set_instance_color(i, colours[i % colours.size()])
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	m.set_meta("dressed", true)
	add_child(m)


func tick(dt: float) -> void:
	if _panes.is_empty():
		return
	var t := lv._mission(lv.plan.d.windows)
	var all := _panes.size() + 1.0 if t.done else float(t.got.size()) / maxf(1.0, t.d.marks.size()) * _panes.size()
	if is_equal_approx(all, _lit):
		return
	_lit = move_toward(_lit, all, dt * maxf(1.0, _panes.size() / 5.0)) if lv.elapsed > 1.0 else all
	_shine()


## House after house, the nearest to the lamps first.
func _shine() -> void:
	for i in _panes.size():
		_panes[i].set_instance_shader_parameter("lit", clampf(_lit - i, 0.0, 1.0))
