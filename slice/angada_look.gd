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
var world: SliceWorld ## the trees his hands and feet must rest on, not sink into
var _off := Vector3.ZERO
var gripping := false ## climbing: hands and feet reach for the bark
var perched := 0.0 ## 1: he squats on a branch (hero.gd)
var _hook := {} ## the branch his tail is wound round, when he hangs
var _hook_w := 0.0
var _reach := Vector3.ZERO ## what both hands reach for
var _reach_w := 0.0
var _reach_wide := 0.12 ## half the space between his hands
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
		var outline := ShaderMaterial.new()
		outline.shader = load("res://slice/angada_outline.gdshader")
		skin.next_pass = outline
		m.material_override = skin
		m.lod_bias = 100.0 # never swap in a cruder mesh
		_cast_from(m)
	if fur == null or skin == null:
		return
	fur.lod_bias = 100.0
	fur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fur.set_meta("albedo", skin.get_shader_parameter("albedo_tex"))
	set_fur(model, SliceLevel.quality)


## A light copy of the body casts the shadow (tools/make_shadow_body.py): the
## full one, drawn again for every shadow layer, was the dearest thing on screen.
static func _cast_from(body: MeshInstance3D) -> void:
	var src := (load("res://slice/assets/angada/angada_shadow.glb") as PackedScene).instantiate()
	var light: MeshInstance3D = SliceActor._all(src, "MeshInstance3D")[0]
	var caster := MeshInstance3D.new()
	caster.name = "ShadowBody"
	caster.mesh = light.mesh
	caster.skin = light.skin
	caster.transform = body.transform
	caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	body.get_parent().add_child(caster)
	caster.skeleton = body.skeleton
	src.free()
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## More layers look softer and cost more: none on Low, 8 on Medium, 14 on High.
static func set_fur(model: Node3D, quality: int) -> void:
	for m: MeshInstance3D in SliceActor._all(model, "MeshInstance3D"):
		if not m.name.begins_with("Fur") or m.has_meta("put_away"): # he wears another body: the first one's fur stays away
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


func _cloth(sk: Skeleton3D, f: float, b: float) -> void:
	_bend(sk, "cloth_f.01", Vector3.RIGHT, -f)
	_bend(sk, "cloth_f.02", Vector3.RIGHT, f * 0.35 + _front_v * 0.02)
	_bend(sk, "cloth_f.03", Vector3.RIGHT, f * 0.35 + _front_v * 0.03)
	_bend(sk, "cloth_b.01", Vector3.RIGHT, -b)
	_bend(sk, "cloth_b.02", Vector3.RIGHT, b * 0.2 + _back_v * 0.02)
	_bend(sk, "cloth_b.03", Vector3.RIGHT, b * 0.2 + _back_v * 0.03)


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
		if SliceTrialAngada.clean: # this was room for the first body's thick arms
			break
		# open the limb outwards; the foot turns back so the sole stays flat
		_bend(sk, "DEF-upper_arm" + s, Vector3.BACK, sg * ARM_OUT)
		_bend(sk, "DEF-forearm" + s, Vector3.BACK, -sg * ARM_OUT * 0.5)
		_bend(sk, "DEF-thigh" + s, Vector3.BACK, sg * LEG_OUT)
		_bend(sk, "DEF-foot" + s, Vector3.BACK, -sg * LEG_OUT)
	if _hook_w > 0.01:
		_hang_loose(sk)
	var l := _pitch(sk, ".L")
	var r := _pitch(sk, ".R")
	var hips := sk.find_bone("DEF-hips") # lying flat, as when he swims, his cloth lies along his legs and does not stand up
	var level_ := sk.get_bone_global_pose(hips).basis * sk.get_bone_global_rest(hips).basis.inverse()
	var lies := (1.0 - smoothstep(0.35, 0.7, level_.orthonormalized().y.y)) * (1.0 - minf(_hook_w, 1.0))
	if lies > 0.0:
		var turned := atan2(level_.y.z, level_.y.y)
		l = lerpf(l, wrapf(l + turned, -PI, PI), lies)
		r = lerpf(r, wrapf(r + turned, -PI, PI), lies)
	# cloth: pushed by whichever leg is in the way, springs back when it leaves
	var want_f := maxf(maxf(l, r), 0.0) * 0.8
	var want_b := minf(minf(l, r), 0.0) * 0.8 - 0.3 * speed * (1.0 - lies)
	if perched > 0.0: # bent low on a branch: it falls behind his heels and does not stand out like a board
		want_b += clampf(atan2(level_.y.z, level_.y.y), 0.0, 1.2) * 0.95 * perched
	if _hook_w > 0.0: # head down the cloth falls the other way
		want_f = lerpf(want_f, 2.1 + _lag_at.y, _hook_w)
		want_b = lerpf(want_b, -2.2 + _lag_at.y, _hook_w)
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
	if SliceTrialAngada.clean and SliceTrialAngada.his_clip(sk): # his skirt has its own movement
		pass
	else:
		_cloth(sk, f, b)
	# tail: lifts and streams behind when running, sways lazily when still
	for i in 10:
		var n := "tail.%02d" % (i + 1)
		var k := i / 9.0
		var wave := sin(clock * (1.5 + 3.0 * _lift) - i * 0.55)
		_bend(sk, n, Vector3.UP, wave * (0.035 + 0.05 * _lift) * (0.4 + k) - _swing * 0.12)
		_bend(sk, n, Vector3.RIGHT, _lift * (0.42 if i == 0 else (0.10 if i < 5 else -0.05)) + cos(clock * 1.1 - i * 0.5) * 0.02)
	_reach_new -= 1
	if _reach_new <= 0 and _reach_w > 0.0:
		_reach_w = move_toward(_reach_w, 0.0, _delta * 5.0)
	if _reach_w > 0.01:
		for s in [".L", ".R"]:
			_reach_hand(sk, s)
	if _hook_w > 0.01:
		_wind_tail(sk)
	elif world and not world.near_limbs(sk.global_position).is_empty():
		_lean_off(sk)
		for s in [".L", ".R"]:
			_rest(sk, "DEF-upper_arm" + s, "DEF-forearm" + s, "DEF-hand" + s, 0.11, 0.14)
			_rest(sk, "DEF-thigh" + s, "DEF-shin" + s, "DEF-foot" + s, 0.15, 0.13)


## Holds head, chest and hips off the bark, whatever pose they are in.
func _lean_off(sk: Skeleton3D) -> void:
	var xf := sk.global_transform
	var push := Vector3.ZERO
	for turn in 2:
		for part in [["DEF-head", 0.12, 0.21], ["DEF-spine.003", 0.05, 0.25], ["DEF-spine.001", 0.0, 0.24], ["DEF-hips", 0.0, 0.24]]:
			var g := sk.get_bone_global_pose(sk.find_bone(part[0]))
			var at: Vector3 = xf * g.origin + (xf.basis * g.basis.y).normalized() * part[1] + push
			push += world.clear_wood(at, part[2]) - at
	push = push.limit_length(0.5)
	# out at once, back gently, so that he never trembles on rough bark
	_off = _off.lerp(push, 0.6 if push.length() > _off.length() else 0.2)
	if _off.length() < 0.002:
		return
	var i := sk.find_bone("DEF-hips")
	var hips := sk.get_bone_global_pose(i)
	hips.origin += xf.basis.inverse() * _off
	sk.set_bone_global_pose(i, hips)


## Bends an arm or a leg so that its end lies on the bark instead of in it.
func _rest(sk: Skeleton3D, top: String, middle: String, end: String, joint: float, sole: float) -> void:
	var xf := sk.global_transform
	var ids := [sk.find_bone(top), sk.find_bone(middle), sk.find_bone(end)]
	var a: Vector3 = xf * sk.get_bone_global_pose(ids[0]).origin
	var b: Vector3 = xf * sk.get_bone_global_pose(ids[1]).origin
	var c: Vector3 = xf * sk.get_bone_global_pose(ids[2]).origin
	var to := world.clear_wood(c, sole)
	if gripping and to.distance_to(c) < 0.001:
		# reach in until something is felt, but no further than a hand's length
		var inward := xf.basis.z.normalized()
		for k in 5:
			var q := c + inward * 0.05 * (k + 1)
			var r := world.clear_wood(q, sole)
			to = r
			if r.distance_to(q) > 0.001:
				break
			to = c
	var knee := world.clear_wood(b, joint)
	if to.distance_to(c) < 0.004 and knee.distance_to(b) < 0.004:
		return
	var l1 := a.distance_to(b)
	var l2 := b.distance_to(c)
	var way := to - a
	var far := clampf(way.length(), absf(l1 - l2) + 0.01, (l1 + l2) * 0.995)
	way = way.normalized()
	var pole := knee - a
	pole = (pole - way * pole.dot(way))
	if pole.length() < 0.01:
		return
	pole = pole.normalized()
	var along := (l1 * l1 - l2 * l2 + far * far) / (2.0 * far)
	var out := sqrt(maxf(l1 * l1 - along * along, 0.0))
	var b2 := a + way * along + pole * out
	var c2 := a + way * far
	_aim(sk, ids[0], b - a, b2 - a)
	_aim(sk, ids[1], xf * sk.get_bone_global_pose(ids[2]).origin - xf * sk.get_bone_global_pose(ids[1]).origin, c2 - b2)
	# the hand or foot itself lies along the bark
	var g := sk.get_bone_global_pose(ids[2])
	var tip := (xf.basis * g.basis.y).normalized()
	var at: Vector3 = xf * g.origin + tip * 0.16
	var free := world.clear_wood(at, 0.085)
	if free.distance_to(at) > 0.002:
		_aim(sk, ids[2], tip, free - xf * g.origin)


## Turns a bone (and all that hangs on it) from one world direction to another.
func _aim(sk: Skeleton3D, bone: int, from: Vector3, to: Vector3) -> void:
	if from.length() < 0.001 or to.length() < 0.001:
		return
	var turn := Quaternion(from.normalized(), to.normalized())
	var s := sk.global_transform.basis.orthonormalized()
	var g := sk.get_bone_global_pose(bone)
	g.basis = s.inverse() * Basis(turn) * s * g.basis
	sk.set_bone_global_pose(bone, g)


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
	# the shaft lies against the small of his back, the head just clears the shoulder blade
	var up := Vector3(0.60, 0.78, -0.17).normalized()
	var at := Vector3(-0.28, spine.origin.y - 0.44, spine.origin.z - 0.13)
	var side := up.cross(Vector3.BACK).normalized()
	hold.transform = spine.affine_inverse() * Transform3D(Basis(side, up, side.cross(up)), at)
	return hold


# ------------------------------------------------------------------ hanging
## The hero says each frame which branch holds him ({} for none).
func tail_hold(b: Dictionary, dt: float) -> void:
	if not b.is_empty():
		_hook = b
	_hook_w = move_toward(_hook_w, 0.0 if b.is_empty() else 1.0, dt * (9.0 if b.is_empty() else 5.0))


## Has to be said again at every step: whoever forgets to let go does not leave him with stiff arms.
func reach_to(p: Vector3, w: float, wide := 0.12) -> void:
	_reach_new = 4
	_reach_wide = wide
	_reach = p
	_reach_w = w


var _reach_new := 0
var _lag := Vector3.ZERO ## where his arms and his loose leg are, behind the swing (metres)
var _lag_v := Vector3.ZERO
var _was := Vector3.ZERO
var _lag_at := Vector2.ZERO ## the same, as his body sees it: to his left, to his front

## Head down on a swing: what hangs loose comes after, and overshoots.
func drag(vel: Vector3, body: Basis, dt: float) -> void:
	var push := (vel - _was) / maxf(dt, 0.004)
	_was = vel
	var left := minf(dt, 0.1)
	while left > 0.0:
		var h := minf(left, 1.0 / 90.0)
		left -= h
		_lag_v += (-push.limit_length(30.0) - _lag * 46.0 - _lag_v * 3.4) * h
		_lag += _lag_v * h
	_lag = _lag.limit_length(0.8)
	_lag_at = Vector2(_lag.dot(body.x), _lag.dot(body.z))


func _hang_loose(sk: Skeleton3D) -> void:
	var way := Vector3(_lag_at.x, 0, _lag_at.y)
	if way.length() < 0.002:
		return
	var axis := Vector3.UP.cross(way).normalized()
	var a := way.length() * _hook_w
	for one in [["DEF-spine.001", 0.12], ["DEF-spine.002", 0.16], ["DEF-spine.003", 0.2], ["DEF-head", 0.25], ["DEF-upper_arm.L", 0.75], ["DEF-upper_arm.R", 0.85], ["DEF-forearm.L", 0.6], ["DEF-forearm.R", 0.5], ["DEF-hand.L", 0.4], ["DEF-hand.R", 0.4]]:
		_bend(sk, one[0], axis, a * float(one[1]))
	_bend(sk, "DEF-thigh.R", axis, a * 0.45)
	_bend(sk, "DEF-shin.R", axis, a * 0.6)


## Lays the tail along a line from its root up to the branch and round it.
func _wind_tail(sk: Skeleton3D) -> void:
	var xf := sk.global_transform
	var inv := xf.affine_inverse()
	var first := sk.find_bone("tail.01")
	var root: Vector3 = xf * sk.get_bone_global_pose(first).origin
	var axis: Vector3 = _hook.axis
	var r: float = _hook.r + 0.045
	var c: Vector3 = _hook.p
	# meets the branch on the side his back is turned to
	var out := root - c
	out = (out - axis * out.dot(axis)).normalized()
	var side := axis.cross(out).normalized()
	var line: Array[Vector3] = []
	var touch := c + side * r
	var bend := root.lerp(touch, 0.5) - xf.basis.z.normalized() * 0.16
	for i in 13:
		var t := i / 12.0
		line.append(root.lerp(bend, t).lerp(bend.lerp(touch, t), t))
	# then winds up and over, and along the branch
	for i in range(1, 40):
		var a := i * 0.28
		line.append(c + side.rotated(axis, a) * r + axis * a * 0.03)
	var bones: Array[int] = []
	for i in 10:
		bones.append(sk.find_bone("tail.%02d" % (i + 1)))
	var size: float = 0.0
	for i in 9:
		size += sk.get_bone_global_rest(bones[i]).origin.distance_to(sk.get_bone_global_rest(bones[i + 1]).origin)
	var straight := root.distance_to(touch)
	# a long drop: the tail gives a little, so that some is left to hold on with
	var stretch := clampf((straight + 0.5) / size, 1.0, 1.35)
	var at := 0
	var here := root
	for i in 10:
		var step: float = (size / 9.0 if i == 9 else sk.get_bone_global_rest(bones[i]).origin.distance_to(sk.get_bone_global_rest(bones[i + 1]).origin)) * stretch
		var left := step
		var p := here
		while at < line.size() - 1 and p.distance_to(line[at + 1]) < left:
			left -= p.distance_to(line[at + 1])
			at += 1
			p = line[at]
		if at < line.size() - 1:
			p += (line[at + 1] - p).normalized() * left
		var g := sk.get_bone_global_pose(bones[i])
		var y := (inv.basis * (p - here)).normalized()
		var turn := Quaternion(g.basis.y.normalized(), y)
		var want := Transform3D(Basis(turn) * g.basis, inv * here)
		if _hook_w < 1.0:
			want = g.interpolate_with(want, smoothstep(0.0, 1.0, _hook_w))
		sk.set_bone_global_pose(bones[i], want)
		here = p


## Straightens an arm towards the thing he takes hold of.
func _reach_hand(sk: Skeleton3D, s: String) -> void:
	var xf := sk.global_transform
	var ids := [sk.find_bone("DEF-upper_arm" + s), sk.find_bone("DEF-forearm" + s), sk.find_bone("DEF-hand" + s)]
	var a: Vector3 = xf * sk.get_bone_global_pose(ids[0]).origin
	var b: Vector3 = xf * sk.get_bone_global_pose(ids[1]).origin
	var c: Vector3 = xf * sk.get_bone_global_pose(ids[2]).origin
	var sg := 1.0 if s == ".L" else -1.0
	var to := c.lerp(_reach + xf.basis.x.normalized() * sg * _reach_wide, _reach_w)
	var l1 := a.distance_to(b)
	var l2 := b.distance_to(c)
	var way := to - a
	var far := clampf(way.length(), absf(l1 - l2) + 0.02, (l1 + l2) * 0.99)
	way = way.normalized()
	var pole := xf.basis.x.normalized() * sg - xf.basis.z.normalized() * 0.4
	pole = (pole - way * pole.dot(way)).normalized()
	var along := (l1 * l1 - l2 * l2 + far * far) / (2.0 * far)
	var b2 := a + way * along + pole * sqrt(maxf(l1 * l1 - along * along, 0.0))
	_aim(sk, ids[0], b - a, a.lerp(b2, 1.0) - a)
	_aim(sk, ids[1], xf * sk.get_bone_global_pose(ids[2]).origin - xf * sk.get_bone_global_pose(ids[1]).origin, a + way * far - b2)
