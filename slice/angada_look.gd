class_name AngadaLook
extends SkeletonModifier3D
## Angada's decided look (Reddy's character sheet, 22 Dec 2026): the Meshy
## model rigged by tools/rig_angada.py. Runs after the animation each frame and
## moves what the shared clips know nothing about: the tail, the hanging front
## and back cloth, and a little extra room for his thick arms and legs.

const MODEL := "res://slice/assets/angada/angada.glb"
const GADA := "res://slice/assets/angada/gada.glb"
const ARM_OUT := 0.16 ## radians each arm is held further from the body
const LEG_OUT := 0.07

static var library: AnimationLibrary

var speed := 0.0 ## 0..1 of run speed, set by the hero
var turn := 0.0 ## turning speed, radians a second
var clock := 0.0
var _front := 0.0
var _front_v := 0.0
var _back := 0.0
var _back_v := 0.0
var _lift := 0.0
var _swing := 0.0
var _todo := 0.0


## The shared clips, copied for his longer body: bone positions come from his
## own skeleton, and only the hips keep their up-and-down movement.
static func clips(skel: Skeleton3D) -> AnimationLibrary:
	if library:
		return library
	var ual: Node = (load(AnimLib.BASE) as PackedScene).instantiate()
	AnimLib.prepare(ual)
	var us: Skeleton3D = SliceActor._find(ual, "Skeleton3D")
	var from := us.get_bone_rest(us.find_bone("DEF-hips")).origin
	ual.free()
	var to := skel.get_bone_rest(skel.find_bone("DEF-hips")).origin
	library = AnimationLibrary.new()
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
				for k in a.track_get_key_count(t):
					var v: Vector3 = a.track_get_key_value(t, k)
					a.track_set_key_value(t, k, to + (v - from) * 1.07)
		library.add_animation(n, a)
	return library


## Puts the clearer skin on the body and the layers of fur over it.
static func dress(model: Node3D) -> void:
	var skin: ShaderMaterial
	var fur: MeshInstance3D
	for m: MeshInstance3D in SliceActor._all(model, "MeshInstance3D"):
		if m.name.begins_with("Fur"):
			fur = m
			continue
		var src: BaseMaterial3D = m.mesh.surface_get_material(0)
		skin = ShaderMaterial.new()
		skin.shader = load("res://slice/angada_skin.gdshader")
		skin.set_shader_parameter("albedo_tex", src.albedo_texture)
		skin.set_shader_parameter("mr_tex", src.metallic_texture if src.metallic_texture else src.orm_texture)
		skin.set_shader_parameter("normal_tex", src.normal_texture)
		skin.set_shader_parameter("uv_per_metre", 0.387)
		skin.set_shader_parameter("ao_tex", load("res://slice/assets/angada/angada_ao.png"))
		m.material_override = skin
		m.lod_bias = 100.0 # never swap in a cruder mesh
	if fur == null or skin == null:
		return
	fur.lod_bias = 100.0
	fur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fur.set_meta("albedo", skin.get_shader_parameter("albedo_tex"))
	set_fur(model, SliceLevel.quality)


## More layers look softer and cost more: none on Low, 8 on Medium, 14 on High.
static func set_fur(model: Node3D, quality: int) -> void:
	for m: MeshInstance3D in SliceActor._all(model, "MeshInstance3D"):
		if not m.name.begins_with("Fur"):
			continue
		var count: int = [0, 8, 14][clampi(quality, 0, 2)]
		m.visible = count > 0
		var next: ShaderMaterial = null
		for i in range(count, 0, -1):
			var sm := ShaderMaterial.new()
			sm.shader = load("res://slice/angada_fur.gdshader")
			sm.set_shader_parameter("albedo_tex", m.get_meta("albedo"))
			sm.set_shader_parameter("layer", float(i) / count)
			sm.next_pass = next
			next = sm
		m.material_override = next


func step(dt: float) -> void:
	_todo += dt


func _bend(sk: Skeleton3D, bone: String, axis: Vector3, angle: float) -> void:
	var i := sk.find_bone(bone)
	var g := sk.get_bone_global_pose(i)
	g.basis = Basis(axis, angle) * g.basis
	sk.set_bone_global_pose(i, g)


func _pitch(sk: Skeleton3D, side: String) -> float:
	## How far forward (+) or back (-) a thigh points.
	var d := sk.get_bone_global_pose(sk.find_bone("DEF-shin" + side)).origin - sk.get_bone_global_pose(sk.find_bone("DEF-thigh" + side)).origin
	return atan2(d.z, maxf(-d.y, 0.05))


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	for s in [".L", ".R"]:
		var sg := 1.0 if s == ".L" else -1.0
		# open the limb outwards; the foot turns back so the sole stays flat
		_bend(sk, "DEF-upper_arm" + s, Vector3.BACK, sg * ARM_OUT)
		_bend(sk, "DEF-forearm" + s, Vector3.BACK, -sg * ARM_OUT * 0.5)
		_bend(sk, "DEF-thigh" + s, Vector3.BACK, sg * LEG_OUT)
		_bend(sk, "DEF-foot" + s, Vector3.BACK, -sg * LEG_OUT)
	var l := _pitch(sk, ".L")
	var r := _pitch(sk, ".R")
	# cloth: pushed by whichever leg is in the way, springs back when it leaves
	var want_f := maxf(maxf(l, r), 0.0) * 0.8
	var want_b := minf(minf(l, r), 0.0) * 0.8 - 0.3 * speed
	var left := minf(_todo, 0.5)
	_todo = 0.0
	while left > 0.0:
		var h := minf(left, 1.0 / 120.0)
		left -= h
		clock += h
		_front_v += ((want_f - _front) * 260.0 - _front_v * 20.0) * h
		_front += _front_v * h
		_back_v += ((want_b - _back) * 160.0 - _back_v * 14.0) * h
		_back += _back_v * h
		_lift = lerpf(_lift, speed, h * 5.0)
		_swing = lerpf(_swing, clampf(turn * 0.12, -0.6, 0.6), h * 6.0)
	var f := maxf(_front, want_f * 0.85)
	var b := minf(_back, want_b * 0.85)
	_bend(sk, "cloth_f.01", Vector3.RIGHT, -f)
	_bend(sk, "cloth_f.02", Vector3.RIGHT, f * 0.35 + _front_v * 0.02)
	_bend(sk, "cloth_f.03", Vector3.RIGHT, f * 0.35 + _front_v * 0.03)
	_bend(sk, "cloth_b.01", Vector3.RIGHT, -b)
	_bend(sk, "cloth_b.02", Vector3.RIGHT, b * 0.2 + _back_v * 0.02)
	_bend(sk, "cloth_b.03", Vector3.RIGHT, b * 0.2 + _back_v * 0.03)
	# tail: lifts and streams behind when running, sways lazily when still
	for i in 10:
		var n := "tail.%02d" % (i + 1)
		var k := i / 9.0
		var wave := sin(clock * (1.5 + 3.0 * _lift) - i * 0.55)
		_bend(sk, n, Vector3.UP, wave * (0.035 + 0.05 * _lift) * (0.4 + k) - _swing * 0.12)
		_bend(sk, n, Vector3.RIGHT, _lift * (0.42 if i == 0 else (0.10 if i < 5 else -0.05)) + cos(clock * 1.1 - i * 0.5) * 0.02)


## Puts the gada in his right fist: shaft across the palm, head past the thumb.
static func arm_him(sk: Skeleton3D) -> StandardMaterial3D:
	var att := BoneAttachment3D.new()
	att.name = "GadaHand"
	att.bone_name = "DEF-hand.R"
	sk.add_child(att)
	var g: Node3D = (load(GADA) as PackedScene).instantiate()
	att.add_child(g)
	var hand := sk.get_bone_global_rest(sk.find_bone("DEF-hand.R"))
	var idx := sk.get_bone_global_rest(sk.find_bone("DEF-f_index.01.R")).origin
	var pky := sk.get_bone_global_rest(sk.find_bone("DEF-f_pinky.01.R")).origin
	var up := (idx - pky).normalized()
	var fwd := ((idx + pky) * 0.5 - hand.origin).normalized()
	var palm := Vector3.RIGHT # his right palm faces his body, which is +X
	palm = (palm - up * palm.dot(up)).normalized()
	var at := hand.origin.lerp((idx + pky) * 0.5, 0.95) + palm * 0.035
	g.transform = hand.affine_inverse() * Transform3D(Basis(palm.cross(up).normalized() * -1.0, up, palm).orthonormalized(), at)
	var mat: StandardMaterial3D
	for m in SliceActor._all(g, "MeshInstance3D"):
		var o: StandardMaterial3D = m.mesh.surface_get_material(0)
		if o and o.metallic > 0.5:
			if mat == null:
				mat = o.duplicate()
				mat.emission_enabled = true
				mat.emission = SliceFx.GOLD
				mat.emission_energy_multiplier = 0.0
			m.material_override = mat
	return mat


## Where the gada hangs when he climbs or swims: slung across his back.
static func back_mount(sk: Skeleton3D) -> Node3D:
	var att := BoneAttachment3D.new()
	att.bone_name = "DEF-spine.003"
	sk.add_child(att)
	var spine := sk.get_bone_global_rest(sk.find_bone("DEF-spine.003"))
	var hold := Node3D.new()
	att.add_child(hold)
	var up := Vector3(0.62, 0.78, 0.0).normalized()
	var at := Vector3(-0.30, spine.origin.y - 0.38, spine.origin.z - 0.30)
	hold.transform = spine.affine_inverse() * Transform3D(Basis(up.cross(Vector3.BACK).normalized(), up, Vector3.BACK).orthonormalized(), at)
	return hold
