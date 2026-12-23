class_name SliceRakshasa
extends RefCounted
## The enemy kit: a rakshasa is a body, a weapon for each hand and a way to
## fight. New kinds are one entry in KINDS; the bodies and weapons are made by
## tools/rakshasa. Run the game with --old-enemies to see the former ones.

const DIR := "res://slice/assets/rakshasa/"

## body: which file. size: its scale. right, left: weapons. tints: skins to pick from.
const KINDS := {
	"grunt": {"body": "warrior", "size": 1.0, "right": "khadga", "left": "",
		"tints": [Color(1, 1, 1), Color(0.78, 0.86, 1.0), Color(1.12, 1.0, 0.8)]},
	"scout": {"body": "scout", "size": 1.0, "right": "spear", "left": "", "tints": [Color(1, 1, 1)]},
	"bruiser": {"body": "brute", "size": 1.0, "right": "club", "left": "", "tints": [Color(1, 1, 1)]},
	"archer": {"body": "archer", "size": 1.0, "right": "", "left": "bow", "tints": [Color(1, 1, 1)]},
	"spy": {"body": "sorcerer", "size": 1.0, "right": "staff", "left": "", "tints": [Color(1, 1, 1)]},
	"brute": {"body": "vikata", "size": 1.0, "right": "parashu", "left": "", "tints": [Color(1, 1, 1)]},
}

static var old := false ## the former enemies, for comparison
static var _libs := {}
static var _mats := {}
static var _noise: Texture2D
static var _weapons := {}


static func noise() -> Texture2D:
	if _noise == null:
		var n := FastNoiseLite.new()
		n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n.frequency = 0.02
		n.fractal_octaves = 4
		var im := n.get_seamless_image(256, 256)
		im.convert(Image.FORMAT_L8)
		im.generate_mipmaps()
		_noise = ImageTexture.create_from_image(im)
	return _noise


## Puts skin and gear materials on a freshly loaded body. Each one gets his own
## copies, because the burning is per body.
static func dress(meshes: Array, body: String, tint: Color) -> void:
	for m: MeshInstance3D in meshes:
		for s in m.mesh.get_surface_count():
			var skin: bool = m.name.begins_with("Body")
			m.set_surface_override_material(s, skin_mat(body, tint) if skin else gear_mat())


static func skin_mat(body: String, tint: Color) -> ShaderMaterial:
	if not _mats.has(body):
		var m := ShaderMaterial.new()
		m.shader = load("res://slice/rakshasa_skin.gdshader")
		m.set_shader_parameter("albedo_tex", load(DIR + body + "_skin.png"))
		m.set_shader_parameter("normal_tex", load(DIR + body + "_normal.png"))
		m.set_shader_parameter("noise_tex", noise())
		if ResourceLoader.exists(DIR + body + "_glow.png"):
			m.set_shader_parameter("glow_tex", load(DIR + body + "_glow.png"))
			m.set_shader_parameter("ember_power", 4.0)
		_mats[body] = m
	var c: ShaderMaterial = _mats[body].duplicate()
	c.set_shader_parameter("tint", tint)
	return c


static func gear_mat() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://slice/rakshasa_gear.gdshader")
	m.set_shader_parameter("noise_tex", noise())
	return m


## The shared clips, with the hips at this body's own height. The bodies have
## their own bone lengths, so only turns are copied.
static func clips(skel: Skeleton3D, body: String) -> AnimationLibrary:
	if _libs.has(body):
		return _libs[body]
	var ual: Node = (load(AnimLib.BASE) as PackedScene).instantiate()
	AnimLib.prepare(ual)
	var us: Skeleton3D = SliceActor._find(ual, "Skeleton3D")
	var from := us.get_bone_rest(us.find_bone("DEF-hips")).origin
	ual.free()
	var to := skel.get_bone_rest(skel.find_bone("DEF-hips")).origin
	var k := to.length() / from.length()
	var lib := AnimationLibrary.new()
	for n in AnimLib.library.get_animation_list():
		var a: Animation = AnimLib.library.get_animation(n).duplicate(true)
		for t in range(a.get_track_count() - 1, -1, -1):
			var ty := a.track_get_type(t)
			if ty == Animation.TYPE_SCALE_3D:
				a.remove_track(t)
			elif ty == Animation.TYPE_POSITION_3D:
				if not str(a.track_get_path(t)).ends_with(":DEF-hips"):
					a.remove_track(t)
					continue
				for i in a.track_get_key_count(t):
					a.track_set_key_value(t, i, to + (a.track_get_key_value(t, i) - from) * k)
		lib.add_animation(n, a)
	_libs[body] = lib
	return lib


static func weapon(what: String) -> MeshInstance3D:
	if _weapons.is_empty():
		var w: Node = (load(DIR + "weapons.glb") as PackedScene).instantiate()
		for m in SliceActor._all(w, "MeshInstance3D"):
			_weapons[str(m.name)] = m.mesh
		w.free()
	var o := MeshInstance3D.new()
	o.name = what
	o.mesh = _weapons[what]
	o.set_surface_override_material(0, gear_mat())
	return o


## Closes a fist round the weapon. side: "R" or "L".
static func give(skel: Skeleton3D, what: String, side: String, size := 1.0) -> MeshInstance3D:
	var att := BoneAttachment3D.new()
	att.name = "Weapon" + side
	att.bone_name = "DEF-hand." + side
	skel.add_child(att)
	var o := weapon(what)
	att.add_child(o)
	# between the palm and the curled fingers: the middle finger's root shows where
	var hand := skel.get_bone_global_rest(skel.find_bone("DEF-hand." + side))
	var knuckle := skel.get_bone_global_rest(skel.find_bone("DEF-f_middle.01." + side)).origin
	var along := (knuckle - hand.origin).normalized()
	# in the T-pose the palms look down and the thumbs point forward (+Z)
	var palm := Vector3.DOWN
	var at := knuckle + along * 0.012 * size + palm * 0.034 * size
	# shaft along the thumb side, the edge of a blade away from the palm
	var up := Vector3.BACK
	var edge := along
	var b := Basis(edge, up, edge.cross(up))
	o.transform = hand.affine_inverse() * Transform3D(b.scaled(Vector3.ONE * size), at)
	return o
