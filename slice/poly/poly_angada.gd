class_name PolyAngada
extends RefCounted
## Angada in flat planes (trials/blocky/tools/sculpt/angada.py, run with RIG=...),
## on the bones of the Angada the game already has: every clip, the tail, the
## hanging cloth and the weapons go on as before.

const DATA := "res://slice/poly/angada_poly.json"


const HIS_OWN := 1 << 18 ## the light layer that only Angada is on


static func wear(hero: SliceHero) -> MeshInstance3D:
	if hero.bird: # he has another body altogether
		return null
	for m in hero.meshes:
		m.visible = false
		m.set_meta("put_away", true)
	for m in SliceActor._all(hero.model, "MeshInstance3D"):
		if m.name == "ShadowBody":
			m.visible = false
	var card := SliceCharacters.of(hero.me.body)
	var made := PolyGame.on and SliceCharacters.has_model(hero.me.body)
	var out := body(hero.skel, "res://slice/poly/cast/%s.json" % card.body if PolyGame.on else DATA)
	# behind a trunk or a pillar he glows through, as the first Angada did
	var glow := ShaderMaterial.new()
	glow.shader = load("res://slice/angada_outline.gdshader")
	for i in out.mesh.get_surface_count():
		var m: Material = out.mesh.surface_get_material(i).duplicate()
		m.next_pass = glow
		if m is StandardMaterial3D: # an edge of light all round him: he is found at a glance among rakshasas in red and gold
			m.rim_enabled = true
			m.rim = SliceWeather.look.rim if SliceWeather.look.on else 0.7
			m.rim_enabled = m.rim > 0.0
			m.rim_tint = 0.35
		out.set_surface_override_material(i, m)
	_mace(hero)
	if made:
		PolySecondHand.give(hero)
		if hero.skel.has_meta("trial"):
			SliceTrialAngada.dress(hero.skel, hero.anim, hero.skel.get_meta("trial"))
			SliceTrialFeet.give(hero)
			hero.stride.use(hero.anim.get_animation("Jog_Fwd"))
	if PolyGame.on: # his own warm light from above; it falls on nobody else and not on the ground
		out.layers |= HIS_OWN
		var lamp := OmniLight3D.new()
		lamp.light_cull_mask = HIS_OWN
		lamp.light_color = Color(1.0, 0.90, 0.70)
		lamp.light_energy = SliceWeather.look.lamp if SliceWeather.look.on else 1.5
		lamp.visible = lamp.light_energy > 0.0
		lamp.light_specular = 0.6
		lamp.omni_range = 4.5
		lamp.position = Vector3(0, 3.3, 0)
		lamp.set_meta("his_light", true)
		hero.add_child(lamp)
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
	if v.skel == null or not there(file):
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


## The body as slice/poly/bake.gd laid it down for a build: read in a few milliseconds, where
## the sculptor's own file takes a quarter of a second, long enough to see the game stop.
static func _baked(file: String) -> ArrayMesh:
	var res := file.trim_suffix(".json") + ".res"
	return load(res) if ResourceLoader.exists(res) else null


static func there(file: String) -> bool:
	return SliceCharacters.has_model(SliceCharacters.name_of(file)) or FileAccess.file_exists(file) or ResourceLoader.exists(file.trim_suffix(".json") + ".res")


static func _data(file: String) -> Dictionary:
	if not _read.has(file):
		_read[file] = JSON.parse_string(FileAccess.get_file_as_string(file))
	return _read[file]


## `made_on`: the bones the shape was made on, when they are not the ones it goes on.
static func body(skel: Skeleton3D, file: String, made_on: Skeleton3D = null, hands := [], moving := false) -> MeshInstance3D:
	if made_on == null and SliceCharacters.has_model(SliceCharacters.name_of(file)): # an artist has made him
		return SliceCharacters.put(skel, SliceCharacters.name_of(file), hands)
	var ready := _baked(file) if not moving else null
	var d: Dictionary = ready.get_meta("d") if ready else _data(file)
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
	if d.has("fingers") and made_on == null: # his own finger joints
		PolyFingers.fit(skel, d, hands)
	var off := {} # triangles that something else draws
	if moving:
		off.merge(PolyCloth.of_faces(d))
	var skin := Skin.new()
	for n in d.bones:
		if made_on == null:
			var b := PolyPad.joint(skel, n) if n.begins_with("pad.") else skel.find_bone(n)
			skin.add_named_bind(n, skel.get_bone_global_rest(b).affine_inverse())
			continue
		var to: String = n if skel.find_bone(n) >= 0 else "DEF-hips"
		var from := made_on.get_bone_global_rest(made_on.find_bone(n))
		if to != n: # cloth without bones of its own hangs from the hips
			from = made_on.get_bone_global_rest(made_on.find_bone(to))
		if shift != 0.0 and (n.contains("arm") or n.contains("hand") or n.contains("f_") or n.contains("thumb")) and not n.contains("cloth"):
			from.origin.x -= shift if n.ends_with(".L") else -shift
		skin.add_named_bind(to, from.affine_inverse())
	var key := "%s %s" % [file, moving]
	if ready:
		_meshes[key] = ready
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


## Angada's own mace, the signs of the nine gods still hidden (SliceMaceLines shows those he has).
static func gada() -> Node3D:
	var out := (load("res://slice/characters/weapons/angada_gada.glb") as PackedScene).instantiate() as Node3D
	for m: MeshInstance3D in SliceActor._all(out, "MeshInstance3D"):
		m.set_meta("dressed", true)
		if m.name.begins_with("mark_"):
			m.visible = false
			m.set_surface_override_material(0, m.mesh.surface_get_material(0).duplicate())
	return out


## His own weapons in flat planes, held where his fingers close.
static func _mace(hero: SliceHero) -> void:
	var a := hero.arsenal
	for n in a.models: # the plane cutter would eat a thin shaft or a cord
		for m in SliceActor._all(a.models[n], "MeshInstance3D"):
			m.set_meta("dressed", true)
	for w in [["gada", "mace"], ["spear", "spear"], ["sling", "sling"]]:
		var to: Node3D = a.models[w[0]]
		if w[0] == "sling":
			to = to.get_child(0) # what swings
		for m in SliceActor._all(to, "MeshInstance3D"):
			m.visible = false
		to.add_child(gada() if w[0] == "gada" and hero.skel.has_meta("trial") else PolyArms.make(w[1]))
	if PolyGame.on and hero.skel.has_meta("held"):
		var d := {"held": hero.skel.get_meta("held")}
		var wrist := hero.skel.get_bone_global_rest(hero.skel.find_bone("DEF-hand.R"))
		a.grip.origin = wrist.affine_inverse() * (wrist.origin + Vector3(d.held.R[0], d.held.R[1], d.held.R[2]))
		if hero.skel.has_meta("shaft"): # his fist closes round a shaft that lies like this
			var to: Vector3 = (wrist.basis.inverse() * (hero.skel.get_meta("shaft") as Vector3)).normalized()
			print("TRIAL shaft %.0f degrees from ours" % rad_to_deg(to.angle_to(a.grip.basis.y.normalized())))
			a.grip.basis = Basis(Quaternion(a.grip.basis.y.normalized(), to)) * a.grip.basis
		wrist = hero.skel.get_bone_global_rest(hero.skel.find_bone("DEF-hand.L"))
		a.left.position = wrist.affine_inverse() * (wrist.origin + Vector3(d.held.L[0], d.held.L[1], d.held.L[2]))
		a.draw(a.held)
