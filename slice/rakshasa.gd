class_name SliceRakshasa
extends RefCounted
## The enemy kit: a rakshasa is a body, a weapon for each hand and a way to
## fight. New kinds are one entry in KINDS; the bodies and weapons are made by
## tools/rakshasa. Run the game with --old-enemies to see the former ones.

const DIR := "res://slice/assets/rakshasa/"

## body: which file, poly: his body in flat planes where it is not r_<body> (slice/poly/cast), right and left: weapons, tall: metres (he is grabbed and hit by it),
## tints: skins to pick from, idle and run: his clips, melee: takes his turn with the others,
## heavy: light blows do not stop him and he cannot be carried off,
## blows: clips he strikes with, windup: seconds of warning before one lands.
const KINDS := {
	"grunt": {"body": "warrior", "right": "khadga", "left": "", "tall": 1.9, "melee": true,
		"tints": [Color(1, 1, 1), Color(0.62, 0.7, 0.8), Color(0.95, 0.88, 0.66)],
		"idle": "Sword_Idle", "run": "Jog_Fwd", "hp": 58.0, "speed": 4.1, "dmg": 9.0, "reach": 1.9, "radius": 0.5,
		"blows": ["Zombie_Scratch", "Sword_Regular_A", "Sword_Regular_B", "Boss_Rise"], "windup": 0.62},
	"scout": {"body": "scout", "right": "spear", "left": "", "tall": 1.72, "melee": true,
		"tints": [Color(1, 1, 1), Color(1.0, 0.86, 0.72)],
		"idle": "Polearm_Idle", "run": "Polearm_Run", "hp": 40.0, "speed": 5.3, "dmg": 7.0, "reach": 2.5, "radius": 0.42,
		"blows": ["Spear_Thrust", "Boss_Lunge", "Boss_Cleave"], "windup": 0.5},
	"bruiser": {"body": "brute", "right": "club", "left": "", "tall": 2.65, "melee": true, "heavy": true,
		"tints": [Color(0.74, 0.74, 0.76)],
		"idle": "Idle", "run": "Walk", "hp": 190.0, "speed": 2.7, "dmg": 18.0, "reach": 2.9, "radius": 0.85,
		"blows": ["Two_Hand_Swing", "Boss_Cleave", "Boss_Hew"], "windup": 0.95},
	"archer": {"body": "archer", "right": "", "left": "bow", "tall": 2.0,
		"tints": [Color(1, 1, 1)],
		"idle": "Idle", "run": "Jog_Fwd", "hp": 42.0, "speed": 4.0, "dmg": 11.0, "reach": 15.0, "radius": 0.45,
		"blows": ["Bow_Draw"], "windup": 1.05},
	"spy": {"body": "sorcerer", "right": "staff", "left": "", "tall": 1.95,
		"tints": [Color(1, 1, 1)],
		"idle": "Spell_Simple_Idle", "walk": "Spell_Simple_Idle", "run": "Spell_Simple_Idle", "hp": 30.0, "speed": 4.6, "dmg": 8.0, "reach": 11.0, "radius": 0.45, "wards": true,
		"blows": ["Spell_Simple_Shoot"], "windup": 0.6},
	## The special ones: slice/ranks.gd says what they do and what answers them.
	"shield": {"ways": "r_shield", "body": "warrior", "right": "khadga", "left": "shield", "tall": 1.95, "melee": true, "shields": true,
		"tints": [Color(0.78, 0.7, 0.6), Color(0.7, 0.72, 0.78)],
		"idle": "Sword_Idle", "run": "Jog_Fwd", "hp": 80.0, "speed": 3.5, "dmg": 11.0, "reach": 2.0, "radius": 0.55,
		"blows": ["Sword_Regular_A", "Boss_Rise"], "windup": 0.7},
	"captain": {"poly": "r_general", "body": "warrior", "right": "parashu", "left": "", "tall": 2.3, "melee": true, "combo": 3,
		"tints": [Color(1, 1, 1)],
		"idle": "Sword_Idle", "run": "Jog_Fwd", "hp": 165.0, "speed": 3.9, "dmg": 12.0, "reach": 2.3, "radius": 0.6,
		"blows": ["Boss_Cleave", "Sword_Regular_B", "Boss_Hew", "Boss_Rise"], "windup": 0.62},
	"stalker": {"ways": "r_stalker", "body": "scout", "right": "khadga", "left": "", "tall": 1.74, "melee": true, "leaps": true,
		"tints": [Color(0.46, 0.4, 0.56)],
		"idle": "Sword_Idle", "run": "Jog_Fwd", "hp": 44.0, "speed": 5.4, "dmg": 9.0, "reach": 1.8, "radius": 0.42,
		"blows": ["Zombie_Scratch", "Sword_Regular_A"], "windup": 0.55},
	## Friends who spar with him (tasks/fight.gd): they yield, nobody is hurt.
	"sparrer": {"poly": "worker1", "body": "runner", "right": "", "left": "", "tall": 1.7, "melee": true, "heavy": true, "friend": ["Enough! You are quick, prince", "Ha! Well struck"],
		"tints": [Color("ffd2a0"), Color("c8d4e0"), Color("e0b888"), Color("ffffff")],
		"idle": "Idle", "run": "Jog_Fwd", "hp": 95.0, "speed": 5.0, "dmg": 5.0, "reach": 1.9, "radius": 0.45,
		"blows": ["Melee_Hook", "Zombie_Scratch"], "windup": 0.5},
	"ghoul": {"poly": "r_ghoul", "body": "scout", "right": "", "left": "", "tall": 1.72, "melee": true,
		"tints": [Color(0.55, 0.62, 0.55), Color(0.62, 0.55, 0.6)],
		"idle": "Zombie_Idle", "walk": "Walk", "run": "Jog_Fwd", "hp": 34.0, "speed": 3.6, "dmg": 8.0, "reach": 1.7, "radius": 0.42,
		"blows": ["Zombie_Scratch", "Melee_Hook"], "windup": 0.6},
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


## The head of a body alone (skin, then crown and earrings), as a mesh that hangs
## from the bone DEF-head: for Ravana, who has ten.
static var _heads := {}


static func head_mesh(meshes: Array, skel: Skeleton3D, body: String) -> Array:
	if _heads.has(body):
		return _heads[body]
	var root := skel.find_bone("DEF-head")
	var out := []
	for m: MeshInstance3D in meshes:
		if m.skin == null or m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			continue
		var on_head := {}
		for i in m.skin.get_bind_count():
			var b := skel.find_bone(m.skin.get_bind_name(i)) if m.skin.get_bind_name(i) != &"" else m.skin.get_bind_bone(i)
			while b >= 0 and b != root:
				b = skel.get_bone_parent(b)
			if b == root:
				on_head[i] = m.skin.get_bind_pose(i)
		var mesh := ArrayMesh.new()
		for s in m.mesh.get_surface_count():
			var a := m.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var w: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			var per := bones.size() / v.size()
			var main := PackedInt32Array()
			main.resize(v.size())
			for i in v.size():
				var best := i * per
				for k in per:
					if w[i * per + k] > w[best]:
						best = i * per + k
				main[i] = bones[best] if on_head.has(bones[best]) else -1
			var hang := skel.get_bone_global_rest(root).affine_inverse()
			var keep := PackedInt32Array()
			var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			for i in range(0, idx.size(), 3):
				if main[idx[i]] >= 0 and main[idx[i + 1]] >= 0 and main[idx[i + 2]] >= 0:
					keep.append_array([idx[i], idx[i + 1], idx[i + 2]])
			if keep.is_empty():
				continue
			var used := {}
			var nv := PackedVector3Array()
			var nn := PackedVector3Array()
			var nu := PackedVector2Array()
			var nc := PackedColorArray()
			var nt := PackedFloat32Array()
			var ni := PackedInt32Array()
			var uv: Variant = a[Mesh.ARRAY_TEX_UV]
			var col: Variant = a[Mesh.ARRAY_COLOR]
			var tan_: Variant = a[Mesh.ARRAY_TANGENT]
			for i in keep:
				if not used.has(i):
					used[i] = nv.size()
					var b := skel.find_bone(m.skin.get_bind_name(main[i])) if m.skin.get_bind_name(main[i]) != &"" else m.skin.get_bind_bone(main[i])
					var x: Transform3D = hang * skel.get_bone_global_rest(b) * (on_head[main[i]] as Transform3D)
					nv.append(x * v[i])
					nn.append((x.basis * a[Mesh.ARRAY_NORMAL][i]).normalized())
					if uv != null:
						nu.append(uv[i])
					if col != null:
						nc.append(col[i])
					if tan_ != null:
						var t := (x.basis * Vector3(tan_[i * 4], tan_[i * 4 + 1], tan_[i * 4 + 2])).normalized()
						nt.append_array([t.x, t.y, t.z, tan_[i * 4 + 3]])
				ni.append(used[i])
			var o := []
			o.resize(Mesh.ARRAY_MAX)
			o[Mesh.ARRAY_VERTEX] = nv
			o[Mesh.ARRAY_NORMAL] = nn
			o[Mesh.ARRAY_INDEX] = ni
			if nu.size() > 0:
				o[Mesh.ARRAY_TEX_UV] = nu
			if nc.size() > 0:
				o[Mesh.ARRAY_COLOR] = nc
			if nt.size() > 0:
				o[Mesh.ARRAY_TANGENT] = nt
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o)
		if mesh.get_surface_count() > 0:
			out.append([mesh, m.name.begins_with("Body")])
	_heads[body] = out
	return out


## Nine more heads beside his own: four on one side, five on the other.
static func ten_heads(meshes: Array, skel: Skeleton3D, body: String, tint: Color) -> void:
	var at := BoneAttachment3D.new()
	at.bone_name = "DEF-head"
	skel.add_child(at)
	# the bone's own axes: which way is up, and which way he looks
	var up := skel.get_bone_global_rest(skel.find_bone("DEF-head")).basis.orthonormalized().inverse()
	var hm := head_mesh(meshes, skel, body)
	for i in 9:
		var k := i - 4 if i < 4 else i - 3
		var h := Node3D.new()
		var turn := Basis(Vector3.UP, k * 0.16)
		h.transform = Transform3D(up * turn * up.inverse(), up * Vector3(k * 0.178, -absf(k) * 0.008, -absf(k) * absf(k) * 0.012)).scaled_local(Vector3.ONE * (1.0 - absf(k) * 0.045))
		for m in hm:
			if not m[1]:
				continue # his own head alone wears the great headdress
			var o := MeshInstance3D.new()
			o.mesh = m[0]
			for s in o.mesh.get_surface_count():
				o.set_surface_override_material(s, skin_mat(body, tint))
			h.add_child(o)
		h.add_child(crown(Transform3D(up * Basis.from_scale(Vector3(0.82, 0.8, 0.82)), Vector3.ZERO)))
		at.add_child(h)
	at.add_child(crown(Transform3D(up * Basis.from_scale(Vector3(1.12, 1.5, 1.12)), Vector3.ZERO))) # the greatest on his own


## A prince's tall crown: three tiers of beaten gold, red cloth between, a gem.
static func crown(where := Transform3D.IDENTITY) -> Node3D:
	var n := Node3D.new()
	n.transform = where
	var gold := SliceArsenal._mat(Color(0.9, 0.6, 0.18), 0.32, 0.85)
	SliceArsenal._lathe(n, [[0.128, 0.09], [0.138, 0.1], [0.138, 0.125], [0.122, 0.135], [0.126, 0.175], [0.136, 0.185], [0.128, 0.2], [0.102, 0.215], [0.106, 0.25], [0.112, 0.258], [0.1, 0.272], [0.07, 0.29], [0.072, 0.315], [0.078, 0.322], [0.06, 0.34], [0.02, 0.38], [0.026, 0.395], [0.0, 0.425]], gold, 20)
	SliceArsenal._lathe(n, [[0.127, 0.135], [0.13, 0.155], [0.128, 0.175]], SliceArsenal._mat(Color(0.35, 0.02, 0.03), 0.8), 20)
	for i in 9: # leaves of gold standing round the brow
		var a := TAU * i / 9.0
		var leaf := SliceArsenal._lathe(n, [[0.0, 0.0], [0.024, 0.018], [0.026, 0.035], [0.012, 0.065], [0.0, 0.09]], gold, 6, 0.3)
		leaf.transform = Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.16), Vector3(sin(a), 0, cos(a)) * 0.138 + Vector3(0, 0.11, 0))
	var gem := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.016
	s.height = 0.04
	gem.mesh = s
	gem.position = Vector3(0, 0.15, 0.142)
	gem.material_override = SliceArsenal._mat(Color(0.75, 0.01, 0.04), 0.08, 0.2)
	n.add_child(gem)
	return n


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
	if what == "arrow" and PolyGame.on and PolyArms.flying_arrow():
		var a := MeshInstance3D.new()
		a.name = what
		a.mesh = PolyArms.flying_arrow()
		a.set_meta("dressed", true)
		return a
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
	if PolyGame.on and what in PolyDemon.ARMS: # the thin limbs of the old bow are lost in facets
		var kind := "unstrung" if what == "bow" else what
		if what == "bow" and PolyArms.royal(String(skel.get_meta("who", ""))) and ResourceLoader.exists(PolyArms.FILES + "bow_royal.glb"):
			kind = "bow_royal"
		var p := PolyArms.make(kind)
		hold(skel, p, side, size, what in ["bow", "shield", "targe"])
		if what == "bow":
			PolyString.on(p, skel, skel.get_meta("player") if skel.has_meta("player") else null)
		return p
	var o := weapon(what)
	hold(skel, o, side, size, what in ["bow", "shield", "targe"])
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
	if skel.has_meta("held"): # a polygon hand knows where its own fingers close
		var h: Array = skel.get_meta("held")[side]
		at = hand.origin + Vector3(h[0], h[1], h[2])
	# shaft along the thumb side; the edge of a blade, or the belly of a bow, away from him
	var up := Vector3.BACK
	var b := Basis(along, up, along.cross(up))
	if bow:
		b = Basis(up.cross(along), up, along) * Basis(Vector3.UP, skel.get_meta("bow_turn", 0.0))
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
