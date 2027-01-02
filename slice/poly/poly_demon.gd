class_name PolyDemon
extends RefCounted
## The rakshasas in flat planes: bodies made by trials/blocky/tools/sculpt/rakshasa.py
## on Angada's bones, weapons from poly_arms.gd. A body is chosen by "poly" in his
## line in SliceRakshasa.KINDS or in the boss's look; otherwise r_<body>.

const MAN := 1.86 ## height of the figures to the top of the head
const ARMS := ["khadga", "spear", "trident", "parashu", "mace", "angada_gada", "sapling", "club", "bow", "staff", "shield", "gada", "axe", "broadaxe", "pike", "knife", "cudgel", "targe"]

static var _lib: AnimationLibrary


static func file_of(look: Dictionary) -> String:
	return "res://slice/poly/cast/%s.json" % look.get("poly", "r_" + str(look.get("body", "")))


static func can(look: Dictionary) -> bool:
	return PolyAngada.there(file_of(look))


## Angada's clips and the drawing of the bow.
static func clips(skel: Skeleton3D) -> AnimationLibrary:
	if _lib == null:
		_lib = AnimationLibrary.new()
		var all := AngadaLook.clips(skel)
		for n in all.get_animation_list():
			_lib.add_animation(n, all.get_animation(n))
		SliceRakshasa._bow_clips(_lib, skel)
	return _lib


static func build(d: SliceActor, look: Dictionary) -> void:
	d.load_model(AngadaLook.MODEL, float(look.tall) / MAN)
	for m in d.meshes:
		m.visible = false
		m.set_meta("dressed", true)
	d.meshes.clear()
	d.anim.remove_animation_library("")
	var ways: String = look.get("ways", SliceCharacters.name_of(file_of(look))) # whose movements: his body's, or those of his trade
	var own := SliceManners.library(ways, clips(d.skel))
	d.anim.add_animation_library("", own if own else clips(d.skel))
	if d is SliceDemon:
		d.manner = ways if own else ""
	var body := PolyAngada.body(d.skel, file_of(look))
	body.set_meta("dressed", true)
	paint(body)
	if float(look.tall) < 2.8: # the common ones: gold gone dull, cloth gone dark, so that the prince shines among them
		for s in body.mesh.get_surface_count():
			body.get_surface_override_material(s).set_shader_parameter("dull", 0.25 if d is SliceDemon and d.outlaw else 1.0) # the hunters wear no gold and nothing bright
	body.material_overlay = d.flash_mat
	d.meshes.append(body)
	PolySway.give(d.skel).clear = float(SliceCharacters.card(SliceCharacters.name_of(file_of(look))).get("cloth_clear", 0.0))


static func give(skel: Skeleton3D, what: String, side: String) -> MeshInstance3D:
	var o: MeshInstance3D = PolyArms.make("unstrung" if what == "bow" else what) if what in ARMS else SliceRakshasa.weapon(what)
	SliceRakshasa.hold(skel, o, side, 1.0, what in ["bow", "shield", "targe"])
	if what in ARMS:
		paint(o)
	if what == "bow":
		PolyString.on(o, skel, skel.get_meta("player") if skel.has_meta("player") else null)
	return o


## Every one his own materials, because the burning is per body.
static func paint(m: MeshInstance3D) -> void:
	for s in m.mesh.get_surface_count():
		var was := m.mesh.surface_get_material(s) as StandardMaterial3D
		var mat := ShaderMaterial.new()
		mat.shader = load("res://slice/poly/poly_body.gdshader")
		mat.set_shader_parameter("noise_tex", SliceRakshasa.noise())
		mat.set_shader_parameter("rough", was.roughness)
		mat.set_shader_parameter("metal", was.metallic)
		if was.albedo_texture: # an artist's model brings pictures instead of coloured planes
			mat.set_shader_parameter("painted", 1.0)
			mat.set_shader_parameter("skin_tex", was.albedo_texture)
			mat.set_shader_parameter("own", was.albedo_color)
			if was.normal_enabled:
				mat.set_shader_parameter("bump_tex", was.normal_texture)
				mat.set_shader_parameter("bump", was.normal_scale)
			if was.metallic_texture:
				mat.set_shader_parameter("parts", 1.0)
				mat.set_shader_parameter("metal_tex", was.metallic_texture)
			if was.emission_enabled and was.emission_texture:
				mat.set_shader_parameter("ember", was.emission_energy_multiplier)
				mat.set_shader_parameter("ember_tex", was.emission_texture)
		m.set_surface_override_material(s, mat)
