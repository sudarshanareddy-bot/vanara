class_name SliceRakshasa
extends RefCounted
## The enemy kit: a rakshasa is a body, a weapon for each hand and a way to
## fight. New kinds are one entry in KINDS; the bodies and weapons are made by
## tools/rakshasa. Run the game with --old-enemies to see the former ones.

const DIR := "res://slice/assets/rakshasa/"

## body: which file, right and left: weapons, tall: metres (he is grabbed and hit by it),
## tints: skins to pick from, idle and run: his clips, melee: takes his turn with the others,
## heavy: light blows do not stop him and he cannot be carried off,
## blows: clips he strikes with, windup: seconds of warning before one lands.
const KINDS := {
	"grunt": {"body": "warrior", "right": "khadga", "left": "", "tall": 1.9, "melee": true,
		"tints": [Color(1, 1, 1), Color(0.62, 0.7, 0.8), Color(0.95, 0.88, 0.66)],
		"idle": "Sword_Idle", "run": "Jog_Fwd", "hp": 58.0, "speed": 4.1, "dmg": 9.0, "reach": 1.9, "radius": 0.5,
		"blows": ["Zombie_Scratch", "Sword_Regular_A", "Sword_Regular_B"], "windup": 0.62},
	"scout": {"body": "scout", "right": "spear", "left": "", "tall": 1.72, "melee": true,
		"tints": [Color(1, 1, 1), Color(1.0, 0.86, 0.72)],
		"idle": "Polearm_Idle", "run": "Polearm_Run", "hp": 40.0, "speed": 5.3, "dmg": 7.0, "reach": 2.5, "radius": 0.42,
		"blows": ["Spear_Thrust"], "windup": 0.5},
	"bruiser": {"body": "brute", "right": "club", "left": "", "tall": 2.65, "melee": true, "heavy": true,
		"tints": [Color(0.74, 0.74, 0.76)],
		"idle": "Idle", "run": "Walk", "hp": 190.0, "speed": 2.7, "dmg": 18.0, "reach": 2.9, "radius": 0.85,
		"blows": ["Two_Hand_Swing"], "windup": 0.95},
	"archer": {"body": "archer", "right": "", "left": "bow", "tall": 2.0,
		"tints": [Color(1, 1, 1)],
		"idle": "Idle", "run": "Jog_Fwd", "hp": 42.0, "speed": 4.0, "dmg": 11.0, "reach": 15.0, "radius": 0.45,
		"blows": ["Bow_Draw"], "windup": 1.05},
	"spy": {"body": "sorcerer", "right": "staff", "left": "", "tall": 1.95,
		"tints": [Color(1, 1, 1)],
		"idle": "Spell_Simple_Idle", "walk": "Spell_Simple_Idle", "run": "Spell_Simple_Idle", "hp": 30.0, "speed": 4.6, "dmg": 8.0, "reach": 11.0, "radius": 0.45,
		"blows": ["Spell_Simple_Shoot"], "windup": 0.6},
	## Friends who spar with him (tasks/fight.gd): they yield, nobody is hurt.
	"sparrer": {"body": "runner", "right": "", "left": "", "tall": 1.7, "melee": true, "heavy": true, "friend": ["Enough! You are quick, prince", "Ha! Well struck"],
		"tints": [Color("ffd2a0"), Color("c8d4e0"), Color("e0b888"), Color("ffffff")],
		"idle": "Idle", "run": "Jog_Fwd", "hp": 95.0, "speed": 5.0, "dmg": 5.0, "reach": 1.9, "radius": 0.45,
		"blows": ["Melee_Hook", "Zombie_Scratch"], "windup": 0.5},
	"ghoul": {"body": "scout", "right": "", "left": "", "tall": 1.72, "melee": true,
		"tints": [Color(0.55, 0.62, 0.55), Color(0.62, 0.55, 0.6)],
		"idle": "Zombie_Idle", "walk": "Walk", "run": "Jog_Fwd", "hp": 34.0, "speed": 3.6, "dmg": 8.0, "reach": 1.7, "radius": 0.42,
		"blows": ["Zombie_Scratch"], "windup": 0.6},
	"brute": {"body": "vikata", "right": "parashu", "left": "", "tall": 3.7, "heavy": true,
		"tints": [Color(1, 1, 1)],
		"idle": "Idle", "run": "Walk", "hp": 700.0, "speed": 3.2, "dmg": 22.0, "reach": 3.5, "radius": 1.1,
		"blows": ["Sword_Attack"], "windup": 0.7},
}
## What stands in for the new kinds when the former enemies are asked for.
const BEFORE := {"scout": "grunt", "bruiser": "grunt", "archer": "spy"}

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
		m.lod_bias = 0.4 # a whole camp of them must stay cheap; nobody sees it from 10 m
		for s in m.mesh.get_surface_count():
			var skin: bool = m.name.begins_with("Body")
			m.set_surface_override_material(s, skin_mat(body, tint) if skin else gear_mat())
		# a coarse copy throws the shadow: it is drawn again for every step of the sun's shadow
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var dark := MeshInstance3D.new()
		dark.name = m.name + "Shadow"
		dark.mesh = m.mesh
		dark.skin = m.skin
		dark.lod_bias = 0.05
		dark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		m.add_sibling(dark)
		dark.transform = m.transform
		dark.skeleton = m.skeleton


static func dir_of(body: String) -> String:
	return DIR if ResourceLoader.exists(DIR + body + ".glb") else "res://slice/assets/vanara/"


static func skin_mat(body: String, tint: Color) -> ShaderMaterial:
	if not _mats.has(body):
		var m := ShaderMaterial.new()
		m.shader = load("res://slice/rakshasa_skin.gdshader")
		m.set_shader_parameter("albedo_tex", load(dir_of(body) + body + "_skin.png"))
		m.set_shader_parameter("normal_tex", load(dir_of(body) + body + "_normal.png"))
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
	if body == "archer":
		_bow_clips(lib, skel)
	_libs[body] = lib
	return lib


## Weapons are made for a man of 1.9 m. Big ones hold bigger ones, but not in full measure.
static func grip(look: Dictionary) -> float:
	return lerpf(1.0, look.tall / 1.9, 0.75 if look.tall > 1.95 else 0.0)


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
	var o := weapon(what)
	hold(skel, o, side, size, what in ["bow", "shield"])
	return o


## The same for anything whose shaft lies along Y with the fist at 0.
static func hold(skel: Skeleton3D, o: Node3D, side: String, size := 1.0, bow := false) -> void:
	var att := BoneAttachment3D.new()
	att.name = "Weapon" + side
	att.bone_name = "DEF-hand." + side
	skel.add_child(att)
	att.add_child(o)
	# between the palm and the curled fingers: the middle finger's root shows where
	var hand := skel.get_bone_global_rest(skel.find_bone("DEF-hand." + side))
	var knuckle := skel.get_bone_global_rest(skel.find_bone("DEF-f_middle.01." + side)).origin
	var along := (knuckle - hand.origin).normalized()
	# in the T-pose the palms look down and the thumbs point forward (+Z)
	var palm := Vector3.DOWN
	var at := knuckle + along * 0.012 * size + palm * 0.034 * size
	# shaft along the thumb side; the edge of a blade, or the belly of a bow, away from him
	var up := Vector3.BACK
	var b := Basis(along, up, along.cross(up))
	if bow:
		b = Basis(up.cross(along), up, along)
	o.transform = hand.affine_inverse() * Transform3D(b.scaled(Vector3.ONE * size), at)


## Raising, drawing and loosing the bow: no free clip shows it, so it is made
## here by pointing his arms. He faces +Z, his left side is +X.
static func _bow_clips(lib: AnimationLibrary, skel: Skeleton3D) -> void:
	var stance: Animation = lib.get_animation("Sword_Idle")
	# time, how far the bow is raised, how far the string is drawn
	for c in [["Bow_Draw", [[0.0, 0.0, 0.0], [0.35, 1.0, 0.0], [0.95, 1.0, 1.0], [1.05, 1.0, 1.0], [1.12, 1.0, 1.25], [1.5, 1.0, 0.9], [1.9, 0.0, 0.0]]]]:
		var a := Animation.new()
		var keys: Array = c[1]
		a.length = keys[-1][0]
		var tracks := {}
		for k in keys:
			var pose := _bow_pose(skel, stance, k[1], k[2])
			for bone in pose:
				if not tracks.has(bone):
					var t := a.add_track(Animation.TYPE_ROTATION_3D)
					a.track_set_path(t, _path(stance, bone))
					tracks[bone] = t
				a.rotation_track_insert_key(tracks[bone], k[0], pose[bone])
		var hips := stance.find_track(_path(stance, "DEF-hips"), Animation.TYPE_POSITION_3D)
		if hips >= 0:
			var t := a.add_track(Animation.TYPE_POSITION_3D)
			a.track_set_path(t, _path(stance, "DEF-hips"))
			a.position_track_insert_key(t, 0.0, stance.position_track_interpolate(hips, 0.0))
		lib.add_animation(c[0], a)
	AnimLib.hit_times["Bow_Draw"] = 1.05


static func _path(like: Animation, bone: String) -> NodePath:
	return NodePath(str(like.track_get_path(0)).get_slice(":", 0) + ":" + bone)


static func _bow_pose(skel: Skeleton3D, stance: Animation, raised: float, drawn: float) -> Dictionary:
	var twist := {"DEF-spine.001": -14.0, "DEF-spine.002": -34.0, "DEF-spine.003": -56.0, "DEF-neck": -28.0, "DEF-head": -4.0}
	var d := clampf(drawn, 0.0, 1.0)
	var aim := {
		"DEF-shoulder.L": Vector3(0.35, 0.0, 1.0), "DEF-upper_arm.L": Vector3(0.05, 0.0, 1.0), "DEF-forearm.L": Vector3(-0.03, 0.02, 1.0), "DEF-hand.L": Vector3(-0.03, 0.02, 1.0),
		"DEF-upper_arm.R": Vector3(0.25, -0.12, 0.95).lerp(Vector3(-0.62, 0.12, -0.72), drawn),
		"DEF-forearm.R": Vector3(0.45, 0.1, 0.9).lerp(Vector3(0.62, 0.05, 0.78), d), "DEF-hand.R": Vector3(0.35, 0.05, 0.95).lerp(Vector3(0.3, 0.0, 0.95), d)}
	var out := {}
	var glob := {}
	for i in skel.get_bone_count():
		var n := skel.get_bone_name(i)
		var par := skel.get_bone_parent(i)
		var up: Quaternion = glob.get(par, Quaternion.IDENTITY)
		var track := stance.find_track(_path(stance, n), Animation.TYPE_ROTATION_3D)
		var own: Quaternion = stance.rotation_track_interpolate(track, 0.0) if track >= 0 else skel.get_bone_rest(i).basis.get_rotation_quaternion()
		var g := up * own
		var rest := skel.get_bone_global_rest(i)
		var rq := rest.basis.get_rotation_quaternion()
		if twist.has(n):
			g = g.slerp(Quaternion(Vector3.UP, deg_to_rad(twist[n])) * rq, raised)
		elif aim.has(n):
			var side := 1.0 if n.ends_with(".L") else -1.0
			var to: Vector3 = aim[n].normalized()
			var q := Quaternion(Vector3(side, 0, 0), to)
			if side > 0.0 and not "shoulder" in n:
				# the thumb up, so that the bow stands straight
				var thumb := q * Vector3.BACK
				q = Quaternion(to, thumb.signed_angle_to((Vector3.UP - to * to.y).normalized(), to)) * q
			g = g.slerp(q * rq, raised)
		glob[i] = g
		if track >= 0 or twist.has(n) or aim.has(n):
			out[n] = (up.inverse() * g).normalized()
	return out
