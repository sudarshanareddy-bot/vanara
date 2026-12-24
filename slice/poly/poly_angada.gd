class_name PolyAngada
extends RefCounted
## Angada in flat planes (trials/blocky/tools/sculpt/angada.py, run with RIG=...),
## on the bones of the Angada the game already has: every clip, the tail, the
## hanging cloth and the weapons go on as before.

const DATA := "res://slice/poly/angada_poly.json"


static func wear(hero: SliceHero) -> MeshInstance3D:
	for m in hero.meshes:
		m.visible = false
	for m in SliceActor._all(hero.model, "MeshInstance3D"):
		if m.name == "ShadowBody":
			m.visible = false
	var out := body(hero.skel, "res://slice/poly/cast/angada_empty.json" if PolyGame.on else DATA)
	_mace(hero)
	return out


## One of the others, standing by himself: Rama, Sita, Hanuman... (angada.py with WHO=<name>).
## `hands`: [left, right], each "grip", "open" or "flat"; empty: as he was made.
## `moving`: his clothes hang and swing (PolyCloth); otherwise they follow the bones.
static func figure(who: String, clip := "Idle", hands := [], moving := false) -> Node3D:
	var model := (load(AngadaLook.MODEL) as PackedScene).instantiate() as Node3D
	for m in SliceActor._all(model, "MeshInstance3D"):
		m.visible = false
	var skel: Skeleton3D = SliceActor._find(model, "Skeleton3D")
	var anim := AnimationPlayer.new()
	model.add_child(anim)
	anim.add_animation_library("", AngadaLook.clips(skel))
	var out := body(skel, "res://slice/poly/cast/%s.json" % who, null, hands, moving)
	if out.has_meta("cloth"):
		model.set_meta("cloth", out.get_meta("cloth"))
	anim.play(clip)
	model.set_meta("anim", anim)
	return model


## A companion of the game in his new shape, on the bones he already has.
static func friend(v: SliceActor, who := "") -> bool:
	var file := "res://slice/poly/cast/%s_bare.json" % (who if who != "" else v.look)
	if v.skel == null or not FileAccess.file_exists(file):
		return false
	var model := (load(AngadaLook.MODEL) as PackedScene).instantiate()
	var out := body(v.skel, file, SliceActor._find(model, "Skeleton3D"))
	out.set_meta("dressed", true)
	model.free()
	if who != "":
		for m in v.meshes:
			m.visible = false
	return true


static var _read := {}
static var _meshes := {}


static func _data(file: String) -> Dictionary:
	if not _read.has(file):
		_read[file] = JSON.parse_string(FileAccess.get_file_as_string(file))
	return _read[file]


## `made_on`: the bones the shape was made on, when they are not the ones it goes on.
static func body(skel: Skeleton3D, file: String, made_on: Skeleton3D = null, hands := [], moving := false) -> MeshInstance3D:
	var d: Dictionary = _data(file)
	var shift: float = d.get("shift", 0.0)
	if shift != 0.0 and made_on == null: # narrower shoulders than Angada's
		for s in ["L", "R"]:
			var b := skel.find_bone("DEF-upper_arm." + s)
			var up := skel.get_bone_global_rest(skel.get_bone_parent(b)).basis
			var rest := skel.get_bone_rest(b)
			rest.origin += up.inverse() * Vector3(-shift if s == "L" else shift, 0, 0)
			skel.set_bone_rest(b, rest)
			skel.set_bone_pose_position(b, rest.origin)
	if d.has("held") and made_on == null: # where the fist closes, from the wrist (SliceRakshasa.hold)
		skel.set_meta("held", d.held)
	var off := {} # the triangles of the hands he does not wear
	var wear := [int(d.hold[0]), int(d.hold[1])] if d.has("hold") else []
	for i in hands.size():
		wear[i] = 1 + i * 3 + ["grip", "open", "flat"].find(hands[i])
	for h in d.get("hands", []):
		if not int(h[2]) in wear:
			for i in range(int(h[0]), int(h[1])):
				off[i] = true
	if moving:
		off.merge(PolyCloth.of_faces(d))
	var skin := Skin.new()
	for n in d.bones:
		if made_on == null:
			skin.add_named_bind(n, skel.get_bone_global_rest(skel.find_bone(n)).affine_inverse())
			continue
		var to: String = n if skel.find_bone(n) >= 0 else "DEF-hips"
		var from := made_on.get_bone_global_rest(made_on.find_bone(n))
		if to != n: # cloth without bones of its own hangs from the hips
			from = made_on.get_bone_global_rest(made_on.find_bone(to))
		if shift != 0.0 and (n.contains("arm") or n.contains("hand") or n.contains("f_") or n.contains("thumb")) and not n.contains("cloth"):
			from.origin.x -= shift if n.ends_with(".L") else -shift
		skin.add_named_bind(to, from.affine_inverse())
	var key := "%s %s %s" % [file, hands, moving]
	var mesh: ArrayMesh = _meshes.get(key, ArrayMesh.new()) # the same body twice is read once
	for metal in (0 if _meshes.has(key) else 2):
		var pos := PackedVector3Array()
		var nor := PackedVector3Array()
		var col := PackedColorArray()
		var bones := PackedInt32Array()
		var weights := PackedFloat32Array()
		for i in d.f.size():
			if int(d.g[i]) != metal or off.has(i):
				continue
			var p := []
			for k in [0, 2, 1]: # the sculpting tool winds its triangles the other way round
				var v: Array = d.v[int(d.f[i][k])]
				p.append(Vector3(v[0], v[1], v[2]))
				for q in 4:
					bones.append(int(d.b[int(d.f[i][k])][q]))
					weights.append(d.w[int(d.f[i][k])][q])
			var n: Vector3 = (p[2] - p[0]).cross(p[1] - p[0]).normalized()
			var shade := (0.92 if metal else 0.80) + (fposmod(i * 0.618, 1.0) - 0.5) * 0.05
			for k in 3:
				pos.append(p[k])
				nor.append(n)
				col.append(Color(d.c[i][0] * shade, d.c[i][1] * shade, d.c[i][2] * shade))
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = pos
		a[Mesh.ARRAY_NORMAL] = nor
		a[Mesh.ARRAY_COLOR] = col
		a[Mesh.ARRAY_BONES] = bones
		a[Mesh.ARRAY_WEIGHTS] = weights
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.roughness = 0.42 if metal else 0.82
		mat.metallic = 0.32 if metal else 0.0
		mesh.surface_set_material(metal, mat)
	_meshes[key] = mesh
	var out := MeshInstance3D.new()
	out.name = "PolyBody"
	out.mesh = mesh
	out.skin = skin
	skel.add_child(out)
	out.skeleton = NodePath("..")
	out.extra_cull_margin = 1.0
	if moving and d.has("cloth"):
		var c := PolyCloth.new()
		skel.add_child(c)
		c.setup(skel, d, skin)
		out.set_meta("cloth", c)
	return out


## His gada in the same planes: eight sides, a full round head with a ridge and a spike.
static func _mace(hero: SliceHero) -> void:
	var g: Node3D = hero.arsenal.models.gada
	for m in SliceActor._all(g, "MeshInstance3D"):
		m.visible = false
	var gold := SliceArsenal._mat(Color(0.80, 0.50, 0.10), 0.42, 0.32)
	var wood := SliceArsenal._mat(Color(0.40, 0.10, 0.06), 0.8, 0.0)
	for part in [[wood, [[0.024, -0.22], [0.024, 0.42]]],
			[gold, [[0.0, -0.28], [0.042, -0.25], [0.024, -0.21]]], [gold, [[0.024, 0.09], [0.040, 0.11], [0.024, 0.13]]],
			[gold, [[0.024, 0.36], [0.055, 0.40], [0.125, 0.47], [0.165, 0.57], [0.180, 0.585], [0.165, 0.60], [0.135, 0.70], [0.06, 0.77], [0.045, 0.79], [0.0, 0.90]]]]:
		var m := SliceArsenal._lathe(g, part[1], part[0], 9)
		var a := m.mesh.surface_get_arrays(0)
		var pos := PackedVector3Array()
		var nor := PackedVector3Array()
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for t in range(0, ix.size(), 3): # flat: every face has corners of its own
			var p: Vector3 = a[Mesh.ARRAY_VERTEX][ix[t]]
			var q: Vector3 = a[Mesh.ARRAY_VERTEX][ix[t + 1]]
			var r: Vector3 = a[Mesh.ARRAY_VERTEX][ix[t + 2]]
			var n := (r - p).cross(q - p).normalized()
			if n.dot(a[Mesh.ARRAY_NORMAL][ix[t]]) < 0.0:
				n = -n
			pos.append_array([p, q, r])
			nor.append_array([n, n, n])
		var o := []
		o.resize(Mesh.ARRAY_MAX)
		o[Mesh.ARRAY_VERTEX] = pos
		o[Mesh.ARRAY_NORMAL] = nor
		var flat := ArrayMesh.new()
		flat.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o)
		m.mesh = flat
