class_name SliceBowClip
## Raising, drawing and loosing the bow for Angada. No free clip shows it, so
## it is made here by pointing his arms: the left at the enemy, the right back
## to his cheek. He faces +Z and his left side is +X.

const KEYS := [ ## time, how far the bow is raised, how far the string is drawn
	[0.0, 0.0, 0.0], [0.35, 1.0, 0.0], [0.95, 1.0, 1.0], [1.05, 1.0, 1.0], [1.12, 1.0, 1.25], [1.5, 1.0, 0.9], [1.9, 0.0, 0.0]]
const TWIST := {"DEF-spine.001": -14.0, "DEF-spine.002": -34.0, "DEF-spine.003": -56.0, "DEF-neck": -28.0, "DEF-head": -4.0}
const NEXT := {"DEF-shoulder": "DEF-upper_arm", "DEF-upper_arm": "DEF-forearm", "DEF-forearm": "DEF-hand", "DEF-hand": "DEF-f_middle.01"}


static func add(lib: AnimationLibrary, sk: Skeleton3D) -> void:
	if lib.has_animation("Bow_Draw"):
		return
	var stance: Animation = lib.get_animation("Sword_Idle")
	var root := str(stance.track_get_path(0)).get_slice(":", 0)
	var a := Animation.new()
	a.length = KEYS[-1][0]
	var tracks := {}
	for k in KEYS:
		var pose := _pose(sk, stance, root, k[1], k[2])
		for bone in pose:
			if not tracks.has(bone):
				tracks[bone] = a.add_track(Animation.TYPE_ROTATION_3D)
				a.track_set_path(tracks[bone], NodePath(root + ":" + bone))
			a.rotation_track_insert_key(tracks[bone], k[0], pose[bone])
	var hips := stance.find_track(NodePath(root + ":DEF-hips"), Animation.TYPE_POSITION_3D)
	if hips >= 0:
		var t := a.add_track(Animation.TYPE_POSITION_3D)
		a.track_set_path(t, NodePath(root + ":DEF-hips"))
		a.position_track_insert_key(t, 0.0, stance.position_track_interpolate(hips, 0.0))
	lib.add_animation("Bow_Draw", a)


static func _pose(sk: Skeleton3D, stance: Animation, root: String, raised: float, drawn: float) -> Dictionary:
	var d := clampf(drawn, 0.0, 1.0)
	var aim := {
		"DEF-shoulder.L": Vector3(0.35, 0.0, 1.0), "DEF-upper_arm.L": Vector3(0.05, 0.0, 1.0), "DEF-forearm.L": Vector3(-0.03, 0.02, 1.0), "DEF-hand.L": Vector3(-0.03, 0.02, 1.0),
		"DEF-upper_arm.R": Vector3(0.25, -0.12, 0.95).lerp(Vector3(-0.62, 0.12, -0.72), drawn),
		"DEF-forearm.R": Vector3(0.45, 0.1, 0.9).lerp(Vector3(0.62, 0.05, 0.78), d), "DEF-hand.R": Vector3(0.35, 0.05, 0.95).lerp(Vector3(0.3, 0.0, 0.95), d)}
	var out := {}
	var glob := {}
	for i in sk.get_bone_count():
		var n := sk.get_bone_name(i)
		var up: Quaternion = glob.get(sk.get_bone_parent(i), Quaternion.IDENTITY)
		var track := stance.find_track(NodePath(root + ":" + n), Animation.TYPE_ROTATION_3D)
		var own: Quaternion = stance.rotation_track_interpolate(track, 0.0) if track >= 0 else sk.get_bone_rest(i).basis.get_rotation_quaternion()
		var g := up * own
		var rest := sk.get_bone_global_rest(i)
		var rq := rest.basis.get_rotation_quaternion()
		if TWIST.has(n):
			g = g.slerp(Quaternion(Vector3.UP, deg_to_rad(TWIST[n])) * rq, raised)
		elif aim.has(n):
			var side := n.right(2)
			var along := (sk.get_bone_global_rest(sk.find_bone(NEXT[n.left(-2)] + side)).origin - rest.origin).normalized()
			var to: Vector3 = aim[n].normalized()
			var q := Quaternion(along, to)
			if side == ".L" and not "shoulder" in n:
				# the thumb up, so that the bow stands straight
				var thumb := (sk.get_bone_global_rest(sk.find_bone("DEF-f_index.01.L")).origin - sk.get_bone_global_rest(sk.find_bone("DEF-f_pinky.01.L")).origin).normalized()
				thumb = q * (thumb - along * thumb.dot(along)).normalized()
				q = Quaternion(to, thumb.signed_angle_to((Vector3.UP - to * to.y).normalized(), to)) * q
			g = g.slerp(q * rq, raised)
		glob[i] = g
		if track >= 0 or TWIST.has(n) or aim.has(n):
			out[n] = (up.inverse() * g).normalized()
	return out
