class_name SliceTrialAngada
extends SkeletonModifier3D
## TEST COPY ONLY: the new Angada's own clips, laid on the game's bones, and a probe that tells which of our
## modifiers changes his pose and by how much. Needs slice/characters/angada.glb to be the trial model.

const MINE := {"Idle": "Idle", "Walk": "Walk", "Run": "Jog_Fwd", "Climb": "Climb_Wall", "Leap_Air": "Leap_Fly"} ## his clip: the game's name for it; the rest keep theirs
const ALSO := {"Gada_Ready": "Idle", "Air_Leap": "Leap_Up", "Freefall": "Leap_Fall", "Perch_Land": "Perch"} ## the game's clip: which of his plays instead
const LOOPS := ["Idle", "Walk", "Run", "Rope", "Pot_Carry", "Block_Push", "Leap_Air", "Leap_Fall", "Climb", "Perch", "Meditate_Breathe"]
const LIES := ["Roll", "Meditate", "Climb", "Perch", "Leap_Up", "Leap_Fly", "Leap_Fall"]
const SHIFT := {"Perch": Vector3(0, -1.655, 0)} ## the top of his bough stands so high in the clip
const FILE := "res://slice/characters/angada.glb"


## Every clip of his file as a clip for our bones: each joint stands where his own stands.
static func dress(skel: Skeleton3D, anim: AnimationPlayer, fit: Dictionary) -> void:
	var lib := AnimationLibrary.new() # the shared one belongs to everybody
	var old := anim.get_animation_library("")
	for n in old.get_animation_list():
		lib.add_animation(n, old.get_animation(n))
	var path := str(old.get_animation("Idle").track_get_path(0)).get_slice(":", 0)
	var scene := (load(FILE) as PackedScene).instantiate()
	var their: Skeleton3D = SliceActor._find(scene, "Skeleton3D")
	var player: AnimationPlayer = SliceActor._find(scene, "AnimationPlayer")
	var worst := 0.0
	for n: String in player.get_animation_list():
		var as_: String = MINE.get(n, n)
		var from := player.get_animation(n)
		if from == null:
			push_error("no clip " + n)
			continue
		var a := Animation.new()
		a.length = from.length
		a.loop_mode = Animation.LOOP_LINEAR if n in LOOPS else Animation.LOOP_NONE
		var track := {}
		for i in skel.get_bone_count():
			var b := String(skel.get_bone_name(i))
			if fit.have.has(b) and not b.begins_with("swing_"):
				track[i] = a.add_track(Animation.TYPE_ROTATION_3D)
				a.track_set_path(track[i], NodePath(path + ":" + b))
		var hips := skel.find_bone("DEF-hips")
		var slides := {} # the pads slide as the arm rises
		for i in track:
			if "pad" in String(skel.get_bone_name(i)):
				slides[i] = a.add_track(Animation.TYPE_POSITION_3D)
				a.track_set_path(slides[i], NodePath(path + ":" + String(skel.get_bone_name(i))))
		var at := a.add_track(Animation.TYPE_POSITION_3D)
		a.track_set_path(at, NodePath(path + ":DEF-hips"))
		for k in roundi(from.length * 24.0) + 1:
			var t := minf(k / 24.0, from.length)
			_pose(their, from, t)
			var theirs: Array[Transform3D] = [] # a skeleton outside the scene does not work these out itself
			for i in their.get_bone_count():
				var up := their.get_bone_parent(i)
				theirs.append((theirs[up] if up >= 0 else Transform3D()) * their.get_bone_pose(i))
			var now := {}
			for i in skel.get_bone_count():
				var up := skel.get_bone_parent(i)
				var above: Transform3D = now.get(up, Transform3D())
				if not track.has(i):
					now[i] = above * skel.get_bone_rest(i)
					continue
				var b := String(skel.get_bone_name(i))
				var q: int = fit.have[b]
				var carry := Transform3D(fit.turn[b], fit.place[b] - fit.turn[b] * (fit.was[b] as Vector3))
				var w: Transform3D = fit.whole
				var want := w * theirs[q] * their.get_bone_global_rest(q).affine_inverse() * w.affine_inverse() * carry.affine_inverse() * skel.get_bone_global_rest(i)
				if i == hips:
					want.origin += SHIFT.get(n, Vector3.ZERO)
				var local := above.affine_inverse() * want
				if i != hips and not slides.has(i):
					local.origin = skel.get_bone_rest(i).origin
				local.basis = local.basis.orthonormalized()
				now[i] = above * local
				if b.begins_with("DEF-") and not SHIFT.has(n):
					worst = maxf(worst, (now[i] as Transform3D).origin.distance_to(want.origin))
				a.rotation_track_insert_key(track[i], t, local.basis.get_rotation_quaternion())
				if slides.has(i):
					a.position_track_insert_key(slides[i], t, local.origin / skel.motion_scale)
				if i == hips: # the game multiplies places by the size of the stride
					a.position_track_insert_key(at, t, local.origin / skel.motion_scale)
		if lib.has_animation(as_):
			lib.remove_animation(as_)
		lib.add_animation(as_, a)
		ours[as_] = n
	for n in ALSO:
		if lib.has_animation(n):
			lib.remove_animation(n)
		lib.add_animation(n, lib.get_animation(MINE.get(ALSO[n], ALSO[n])))
		ours[n] = ALSO[n]
	SliceTrialSwing.give(skel)
	scene.free()
	anim.remove_animation_library("")
	anim.add_animation_library("", lib)
	skel.set_meta("his_player", anim)
	print("TRIAL clips laid on; farthest joint %.1f mm from his own" % (worst * 1000.0))


static func _pose(their: Skeleton3D, a: Animation, t: float) -> void:
	their.reset_bone_poses()
	for i in a.get_track_count():
		var b := their.find_bone(str(a.track_get_path(i)).get_slice(":", 1))
		if b < 0:
			continue
		match a.track_get_type(i):
			Animation.TYPE_ROTATION_3D: their.set_bone_pose_rotation(b, a.rotation_track_interpolate(i, t))
			Animation.TYPE_POSITION_3D: their.set_bone_pose_position(b, a.position_track_interpolate(i, t))


static var ours := {} ## the game's clip: his
static var clean := "clean" in OS.get_cmdline_user_args() ## our corrections for the old body stay away from his clips


static func his_clip(sk: Skeleton3D) -> bool:
	var p: AnimationPlayer = sk.get_meta("his_player") if sk.has_meta("his_player") else null
	return p != null and ours.has(p.current_animation)


# ---- his limits (angada_joint_limits.json) ----
static var limits := {}


## {bone: degrees over the hard limit} for a list of poses (bone number: pose beside the bone above it).
static func over(sk: Skeleton3D, pose: Array[Transform3D]) -> Dictionary:
	if limits.is_empty():
		limits = JSON.parse_string(FileAccess.get_file_as_string("/tmp/limits.json")).character.joints
	var fit: Dictionary = sk.get_meta("trial")
	var w: Basis = (fit.whole as Transform3D).basis.orthonormalized()
	var all: Array[Basis] = []
	var turned := {}
	for i in sk.get_bone_count():
		var up := sk.get_bone_parent(i)
		all.append((all[up] if up >= 0 else Basis()) * pose[i].basis)
		var b := String(sk.get_bone_name(i))
		if fit.turn.has(b):
			turned[b] = (w.inverse() * all[i] * sk.get_bone_global_rest(i).basis.inverse() * (fit.turn[b] as Basis) * w).orthonormalized().get_rotation_quaternion()
	var out := {}
	for b: String in limits:
		var l: Dictionary = limits[b]
		if not turned.has(b) or not turned.has(l.parent):
			continue
		var q: Quaternion = (turned[l.parent] as Quaternion).inverse() * (turned[b] as Quaternion)
		if q.w < 0.0:
			q = -q
		var is_ := {"total": rad_to_deg(q.get_angle())}
		if l.axes.has("twist"):
			var x := _v(l.axes.twist)
			is_.twist = rad_to_deg(2.0 * atan2(Vector3(q.x, q.y, q.z).dot(x), q.w))
			var t := Quaternion(x, deg_to_rad(is_.twist))
			var s := q * t.inverse() if l.order == "swing_after_twist" else t.inverse() * q
			if s.w < 0.0:
				s = -s
			var v := s.get_axis() * rad_to_deg(s.get_angle()) if s.get_angle() > 0.0001 else Vector3.ZERO
			is_.bend = v.dot(_v(l.axes.bend))
			is_.side = v.dot(_v(l.axes.side))
		for k in l.limits:
			if is_.has(k):
				var h: Array = l.limits[k].hard
				var much: float = maxf(h[0] - is_[k], is_[k] - h[1])
				if much > 0.5:
					out[b.trim_prefix("DEF-") + " " + k] = much
	return out


static func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2]).normalized()


# ---- the probe ----
static var chain := [] ## all probes, first to last
var after := "" ## whose work it measures
var seen: Array[Transform3D] = []


static func probes(skel: Skeleton3D) -> void:
	chain.clear()
	var mods := skel.get_children().filter(func(c: Node) -> bool: return c is SkeletonModifier3D)
	var first := SliceTrialAngada.new()
	first.after = "clip"
	skel.add_child(first)
	skel.move_child(first, 0)
	chain.append(first)
	for m: Node in mods:
		var p := SliceTrialAngada.new()
		p.after = m.name if not m.name.begins_with("@") else String(m.get_script().resource_path.get_file())
		skel.add_child(p)
		skel.move_child(p, m.get_index() + 1)
		chain.append(p)
	print("TRIAL our modifiers: ", ", ".join(chain.map(func(p): return p.after)))


func _process_modification_with_delta(_dt: float) -> void:
	var sk := get_skeleton()
	seen.resize(sk.get_bone_count())
	for i in seen.size():
		seen[i] = sk.get_bone_pose(i)


## {modifier: {bone: degrees}} at this moment, only what is over `least`; the hips' shift in cm as "hips cm".
static func changes(sk: Skeleton3D, least := 1.0) -> Dictionary:
	var out := {}
	for k in range(1, chain.size()):
		var a: Array = chain[k - 1].seen
		var b: Array = chain[k].seen
		if a.size() != b.size():
			continue
		var d := {}
		for i in a.size():
			var n := String(sk.get_bone_name(i))
			if not n.begins_with("DEF-"):
				continue
			var q := rad_to_deg((a[i] as Transform3D).basis.get_rotation_quaternion().angle_to((b[i] as Transform3D).basis.get_rotation_quaternion()))
			if q > least:
				d[n.trim_prefix("DEF-")] = q
			if n == "DEF-hips" and a[i].origin.distance_to(b[i].origin) > 0.005:
				d["hips cm"] = a[i].origin.distance_to(b[i].origin) * 100.0
		if not d.is_empty():
			out[chain[k].after] = d
	return out
