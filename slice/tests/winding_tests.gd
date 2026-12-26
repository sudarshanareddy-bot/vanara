extends RefCounted
## Looks for shapes that are inside out: Godot leaves out the back of a face, so
## a shape wound the wrong way round shows its far inner side, hollow and hovering,
## or nothing at all. The space a shape encloses comes out negative then.
##   godot --headless --fixed-fps 60 -- --blocky old-world --slice-tests part=winding [level=<id>]

var _bad := {}
var _done := {}


func run(tests: Node, lv: SliceLevel) -> void:
	var h := lv.hero
	SliceGodFx.frost(lv, [[h.position, 1.0, 0.0, Vector3.ZERO]])
	SliceGodFx.shell(h, 1.0, 1.0)
	for k in ["club", "hammer", "bow"]:
		if h.arsenal.has_method("draw") and SliceMoves.KIT.has(k):
			h.arsenal.draw(k)
			await tests.get_tree().process_frame
	_gallery(lv)
	await tests.get_tree().process_frame
	_walk(tests.get_tree().root)
	for q in _bad:
		print("  INSIDE OUT %s  %s" % [q, _bad[q]])
	print("  %d shapes looked at" % _done.size())
	tests._check(_bad.is_empty(), "no shape is inside out")


## Every kind of thing the game builds out of numbers, each once.
func _gallery(lv: SliceLevel) -> void:
	var put := func(what: String, n: Node) -> void:
		if n:
			n.name = what
			lv.add_child(n)
	var r := RandomNumberGenerator.new()
	for k in ["trunk", "banyan", "gold", "lanka", "stack", "crystal"]:
		put.call("pillar_" + k, SliceGrounds.pillar(k, 1.0, 3))
	for k in ["dead_tree", "banyan", "standard", "black_standard", "spears", "teeth", "sea_rock", "gold_column"]:
		put.call("tall_" + k, SliceGrounds._tall(k, 7.0, r))
	for k in ["arrows", "wheel", "shield", "ribs", "shards", "kelp"]:
		put.call("low_" + k, SliceGrounds._low(k, r))
	for k in ["sandalwood", "pool", "pool_ice", "thread", "seal", "gold_leaf", "wedge", "sledge", "post", "lances", "meal", "flower", "sack", "jar", "water", "honey", "chest", "block", "weight", "timber", "flame", "turtle", "squirrel", "nest", "eyrie", "chick", "child", "cage", "thorns", "chain", "banner", "black_banner", "mortar", "brazier", "altar", "herb", "jewel", "chudamani", "snare", "diya", "drum", "chariot", "arrows", "boat", "wreck", "plate", "stone", "rock"]:
		put.call("prop_" + k, SliceProps.make(k))
	for k in ["mango", "coconut", "banana", "bamboo", "softwood", "hardwood", "rope", "sap", "leaf", "neem", "lotus", "stone", "iron"]:
		put.call("good_" + k, SliceGoods.make(k))
	put.call("club", SliceGoods.club(true))
	put.call("hammer", SliceGoods.hammer())
	put.call("bow", SliceGoods.bow())
	put.call("arrow", SliceGoods.arrow())
	for k in ["stone", "boulder", "log", "pot", "firepot"]:
		put.call("loose_" + k, SliceLooseModels.make(k))
	for k in ["gada", "khadga", "spear", "trident", "parashu", "club", "bow", "staff", "shield", "mace", "sapling", "sling", "arrow", "lotus", "kodanda", "unstrung"]:
		put.call("arm_" + k, PolyArms.make(k))
	var one := func(what: String, m: Mesh) -> void:
		var q := MeshInstance3D.new()
		q.mesh = m
		put.call(what, q)
	one.call("hewn", lv._stone_mesh(Vector3(1, 2, 1)))
	one.call("lord_crystal", SliceLord._crystal(1.0))
	for i in SliceMasks.KINDS.size():
		one.call("mask_" + SliceMasks.KINDS[i][0], SliceMasks.face(i))
	for k in ["drop", "star", "shard"]:
		var m := SliceBits._mesh(k)
		if m:
			one.call("bit_" + k, m)


func _walk(n: Node) -> void:
	if n is MeshInstance3D and n.mesh:
		for i in n.mesh.get_surface_count():
			var m: Material = n.get_active_material(i)
			_look(n, n.mesh, i, m)
	elif n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh:
		for i in n.multimesh.mesh.get_surface_count():
			_look(n, n.multimesh.mesh, i, n.material_override if n.material_override else n.multimesh.mesh.surface_get_material(i))
	for c in n.get_children():
		_walk(c)


func _look(n: Node, mesh: Mesh, i: int, m: Material) -> void:
	if not mesh is ArrayMesh or mesh.surface_get_primitive_type(i) != Mesh.PRIMITIVE_TRIANGLES:
		return
	var k := "%d.%d" % [mesh.get_instance_id(), i]
	if _done.has(k):
		return
	_done[k] = true
	if m is BaseMaterial3D and m.cull_mode != BaseMaterial3D.CULL_BACK:
		return
	if m is ShaderMaterial and m.shader and (m.shader.code.contains("cull_disabled") or m.shader.code.contains("cull_front")):
		return
	var on: Script = n.get_parent().get_script() if n.get_parent() else null
	if on and on.resource_path.get_file() in ["far.gd", "level.gd", "arena.gd"] and maxf(mesh.get_aabb().size.x, mesh.get_aabb().size.z) > 5.0 and mesh.get_aabb().size.y < 80.0:
		return # the land is an open sheet: it encloses nothing
	var arr := mesh.surface_get_arrays(i)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var ix = arr[Mesh.ARRAY_INDEX]
	var count: int = ix.size() if ix != null and ix.size() > 0 else v.size()
	if count < 12:
		return
	var mid := Vector3.ZERO
	for q in v:
		mid += q / v.size()
	var space := 0.0
	var full := 0.0
	for t in range(0, count - 2, 3):
		var a := v[ix[t] if ix else t] - mid
		var b := v[ix[t + 1] if ix else t + 1] - mid
		var c := v[ix[t + 2] if ix else t + 2] - mid
		var s := -a.dot(b.cross(c)) # clockwise is outward in Godot
		space += s
		full += absf(s)
	if full > 0.0 and space < -0.25 * full:
		var where := ""
		var up := n
		while up and where.length() < 90:
			var sc: Script = up.get_script()
			where = "/" + (String(up.name) if not sc else sc.resource_path.get_file()) + where
			up = up.get_parent()
		var key := "%s %s" % [mesh.resource_path.get_file(), where]
		_bad[key] = "%.2f, %d corners, %s, surface %d %s" % [space / full, count, mesh.get_aabb().size, i, mesh.surface_get_name(i)]
