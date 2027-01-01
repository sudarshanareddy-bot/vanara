class_name PolyArcher
extends SliceLimbs
## Everybody who shoots with a bow. The clip "Bow_Draw" only says when; this says where, for a body
## of any size: he stands side-on, the arrow comes out of the quiver and lies on the string, his hand
## draws both back to his jaw, and bow, arrow and eye look along one line to what he aims at.
##   give(skeleton, bow) once; then skel.set_meta("aim_at", place in the world) while he aims.

const PICK := 0.10 ## seconds of the clip: the hand is at the quiver
const NOCK := 0.35 ## the arrow is on the string, the bow is up
const FULL := 0.95 ## drawn to the jaw
const LOOSE := 1.05 ## the arrow flies
const DOWN := 1.55 ## the bow sinks again
const BESIDE := Vector3(-0.022, 0.055, 0.0) ## where the arrow passes the grip, in the bow's own space
const TURNED := {"DEF-hips": 30.0, "DEF-spine.001": 44.0, "DEF-spine.002": 58.0, "DEF-spine.003": 68.0} ## degrees from the target: side-on, bottom to top

var bow: Node3D
var arrow: MeshInstance3D
var tip := Vector3(0, 0.785, -0.088) ## where the string is tied, in the bow's own space
var pull: Callable ## lays the string through a place in the bow's own space; INF: straight
var player: AnimationPlayer
var busy := 0.0 ## how far he has taken the archer's bearing, 0 to 1
var off := 0.0 ## for checks: degrees between arrow and target at the last picture
var way := Vector3.BACK ## and where it points, in the world
var other := false ## somebody else shows the arrow: a scene has its own, that shines
var from := Vector3.ZERO ## the arrow's nock in the world, at the last picture
var _dir := Vector3.BACK
var _out := 0.0 ## in a scene: seconds left in which the arms sink out of the draw
var _t := 0.0 ## and the moment of the draw at which it ended
var _mount := Transform3D() ## the bow as his hand holds it


static func give(sk: Skeleton3D, bow_: Node3D, anim: AnimationPlayer, pull_: Callable, tip_: Vector3) -> PolyArcher:
	var m := PolyArcher.new()
	m.name = "Archer"
	m.bow = bow_
	m.player = anim
	m.pull = pull_
	m.tip = tip_
	m.arrow = SliceRakshasa.weapon("arrow")
	var who := String(sk.get_meta("who", ""))
	if PolyGame.on and PolyArms.royal(who) and PolyArms.flying_arrow("arrow_royal"):
		m.arrow.mesh = PolyArms.flying_arrow("arrow_royal")
	m.arrow.visible = false
	m.arrow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sk.add_child(m)
	sk.add_child(m.arrow)
	if sk.has_node("PolyFingers"): # the fingers close after the arms are laid
		sk.move_child(sk.get_node("PolyFingers"), -1)
	return m


static func of(sk: Skeleton3D) -> PolyArcher:
	return sk.get_node_or_null("Archer") as PolyArcher if sk else null


func _anim() -> AnimationPlayer:
	if player == null and get_skeleton().has_meta("player"):
		player = get_skeleton().get_meta("player")
	return player


## Lets the string stand straight and puts the arrow away.
func _idle() -> void:
	if busy > 0.0 or arrow.visible:
		var fingers := get_skeleton().get_node_or_null("PolyFingers") as PolyFingers
		if fingers and has_meta("asked"):
			fingers.ask.R = get_meta("asked")
			remove_meta("asked")
		pull.call(Vector3.INF)
		var sword := get_skeleton().get_node_or_null("WeaponR") as Node3D
		if sword:
			sword.visible = true
	busy = 0.0
	arrow.visible = false


func _process_modification_with_delta(dt: float) -> void:
	var sk := get_skeleton()
	var ap := _anim()
	var draws := ap != null and ap.current_animation == "Bow_Draw"
	_out = 0.5 if draws and other and busy > 0.3 else maxf(_out - dt, 0.0)
	if ap == null or not (draws or _out > 0.0) or not is_instance_valid(bow) or not bow.is_visible_in_tree() or not bow.get_parent() is Node3D:
		_idle()
		return
	if draws:
		_t = ap.current_animation_position
	var t := _t if draws else maxf(_t, LOOSE)
	busy = smoothstep(0.0, NOCK * 0.8, t) * (1.0 - smoothstep(DOWN - 0.15, 1.9, t))
	if not draws:
		busy *= smoothstep(0.0, 0.5, _out)
	if busy <= 0.001:
		_idle()
		return
	var into := sk.global_transform.affine_inverse()
	var size := sk.get_bone_global_rest(sk.find_bone("DEF-head")).origin.y / 1.62
	var hips := sk.find_bone("DEF-hips")
	var head := sk.find_bone("DEF-head")
	# along which line
	var want := Vector3.BACK
	if sk.has_meta("aim_at"):
		var nock: Vector3 = into * from if from != Vector3.ZERO else Vector3(0, 1.45 * size, 0)
		want = into * (sk.get_meta("aim_at") as Vector3) - nock
	if want.length() < 0.05:
		want = Vector3.BACK
	want = want.normalized()
	var yaw := clampf(atan2(want.x, want.z), -1.3, 1.3)
	var pitch := clampf(asin(want.y), -0.9, 1.1)
	_dir = Basis(Vector3.UP, yaw) * Vector3(0, sin(pitch), cos(pitch))
	var side := _dir.cross(Vector3.UP).normalized() # to his right, seen along the arrow
	# what the clip has now, to come out of it and go back into it
	var had := {}
	var bones := [hips]
	for n in ["DEF-spine.001", "DEF-spine.002", "DEF-spine.003", "DEF-neck", "DEF-head", "DEF-shoulder.L", "DEF-upper_arm.L", "DEF-forearm.L", "DEF-hand.L", "DEF-shoulder.R", "DEF-upper_arm.R", "DEF-forearm.R", "DEF-hand.R", "DEF-thigh.L", "DEF-shin.L", "DEF-foot.L", "DEF-thigh.R", "DEF-shin.R", "DEF-foot.R"]:
		bones.append(sk.find_bone(n))
	for b in bones:
		had[b] = sk.get_bone_pose_rotation(b)
	var hips_at := sk.get_bone_pose_position(hips)
	# side-on and upright; the slope of the shot comes from the waist
	var stride := sk.get_node_or_null("Stride") as SliceStride
	var stands: float = 1.0 - (stride.much if stride else 0.0)
	for n: String in TURNED:
		var b := sk.find_bone(n)
		if n == "DEF-hips" and stands < 0.99:
			continue
		var lean: float = 0.0 if n == "DEF-hips" else pitch * {"DEF-spine.001": 0.25, "DEF-spine.002": 0.5, "DEF-spine.003": 0.7}[n]
		_lay(sk, b, Basis(side, lean) * Basis(Vector3.UP, yaw - deg_to_rad(TURNED[n])))
	if stands >= 0.99: # feet apart along the line of the shot
		var up_ := sk.get_bone_global_rest(sk.find_bone("DEF-foot.L")).origin.y
		var high := sk.get_bone_global_rest(hips).origin
		sk.set_bone_global_pose(hips, Transform3D(sk.get_bone_global_pose(hips).basis, Vector3(0, high.y * 0.945, 0)))
		var along := Basis(Vector3.UP, yaw) * Vector3.BACK
		for q in [["foot.L", along * 0.31 * size, -8.0], ["foot.R", -along * 0.31 * size - side * 0.04 * size, 72.0]]:
			var foot := sk.find_bone("DEF-" + q[0])
			_lay(sk, foot, Basis(Vector3.UP, yaw - deg_to_rad(q[2])))
			var way := Basis(Vector3.UP, yaw - deg_to_rad(q[2])) * Vector3.BACK
			_reach(sk, CHAINS[q[0]], q[1] + Vector3(0, up_, 0), 1.0, way, true, Vector3.UP)
	_lay(sk, sk.find_bone("DEF-neck"), Basis(side, pitch * 0.75) * Basis(Vector3.UP, yaw - deg_to_rad(28.0)))
	_lay(sk, head, Basis(side, pitch * 0.9) * Basis(Vector3.UP, yaw - deg_to_rad(4.0)))
	# the line of the arrow ends at his jaw
	var h := sk.get_bone_global_pose(head)
	var face := h.basis * sk.get_bone_global_rest(head).basis.inverse()
	var jaw := h.origin + face * Vector3(-0.055, -0.03, 0.085) * size
	# the bow: upright, square to the arrow, as far away as his arm is long
	var top := (Vector3.UP - _dir * _dir.y).normalized()
	top = Basis(_dir, deg_to_rad(6.0)) * top # its upper end a little to the right, as archers hold it
	var across := top.cross(_dir)
	var stand := Basis(across, top, _dir)
	var hand_l := sk.find_bone("DEF-hand.L")
	var mount := bow.transform
	var p := bow.get_parent()
	while p is Node3D and not p is BoneAttachment3D:
		mount = (p as Node3D).transform * mount
		p = p.get_parent()
	var grown := mount.basis.get_scale().x
	_mount = mount.orthonormalized()
	var hand := Transform3D(stand, Vector3.ZERO) * _mount.affine_inverse() # the hand, if the grip were at 0
	var pass_ := stand * BESIDE * grown # the arrow lies on his fist
	var s := sk.get_bone_global_pose(sk.find_bone("DEF-upper_arm.L")).origin
	var arm := (sk.get_bone_global_rest(sk.find_bone("DEF-forearm.L")).origin - sk.get_bone_global_rest(sk.find_bone("DEF-upper_arm.L")).origin).length() + (sk.get_bone_global_rest(hand_l).origin - sk.get_bone_global_rest(sk.find_bone("DEF-forearm.L")).origin).length()
	var c := jaw - pass_ + hand.origin - s # wrist = s + c + dir * far
	var half := c.dot(_dir)
	var far := -half + sqrt(maxf(0.0, half * half - c.length_squared() + pow(arm * 0.985, 2)))
	var grip := jaw - pass_ + _dir * far
	_reach(sk, CHAINS["hand.L"], grip + hand.origin, 1.0, -top + side * 0.5, false, Vector3.UP)
	var g := sk.get_bone_global_pose(hand_l)
	sk.set_bone_global_pose(hand_l, Transform3D(hand.basis, g.origin))
	grip = g.origin - hand.origin # where it really is, should the arm not reach
	# the string, the arrow and the hand on both
	var drawn := _drawn(t)
	var rest := grip + pass_ + _dir * tip.z * grown
	var nock := rest.lerp(jaw, drawn)
	var fly := (grip + pass_ - nock).normalized()
	var flown := t >= LOOSE
	var hold := nock
	var points := fly
	var closed := t > PICK and not flown
	var quiver := sk.get_bone_global_pose(sk.find_bone("DEF-upper_arm.R")).origin + (Vector3.UP * 0.20 - _dir * 0.05 + side * 0.06) * size
	if t < NOCK: # out of the quiver and round onto the string
		var k := smoothstep(PICK, NOCK, t)
		hold = quiver.lerp(rest, k) + (top * 0.16 + side * 0.20) * size * sin(PI * k)
		points = Vector3.DOWN.slerp(fly, smoothstep(0.1, 0.9, k)) if fly.dot(Vector3.DOWN) > -0.99 else fly
	elif flown: # the hand goes on back past his ear
		hold = jaw + (side * 0.05 - _dir * 0.13 + top * 0.02) * size * smoothstep(LOOSE, LOOSE + 0.1, t)
	var way_ := points if t < NOCK else _dir
	var wrist := hold - way_ * 0.105 * size + side * 0.012 * size
	var pole := (-_dir + Vector3.UP * 0.12 + side * 0.5).lerp(side + Vector3.DOWN * 0.3, 1.0 - drawn)
	_reach(sk, CHAINS["hand.R"], wrist, 1.0, pole, false, Vector3.UP)
	var hand_r := sk.find_bone("DEF-hand.R")
	var r := sk.get_bone_global_pose(hand_r)
	var palm := -side if absf(way_.dot(side)) < 0.95 else top
	palm = (palm - way_ * palm.dot(way_)).normalized()
	sk.set_bone_global_pose(hand_r, Transform3D(_laid(sk, "hand.R", way_, palm), r.origin))
	hold += r.origin - wrist # should the arm not reach
	# out of the clip and back into it
	if busy < 1.0:
		for b in bones:
			sk.set_bone_pose_rotation(b, (had[b] as Quaternion).slerp(sk.get_bone_pose_rotation(b), busy))
		sk.set_bone_pose_position(hips, hips_at.lerp(sk.get_bone_pose_position(hips), busy))
	var fingers := sk.get_node_or_null("PolyFingers") as PolyFingers
	if fingers:
		if not has_meta("asked"):
			set_meta("asked", fingers.ask.R)
		fingers.ask.R = "grip" if closed else "open"
	var real := sk.get_bone_global_pose(hand_l) * mount
	arrow.visible = closed and busy > 0.5 and not other
	var sword := sk.get_node_or_null("WeaponR") as Node3D # what the right hand held before is out of the way
	if sword:
		sword.visible = busy < 0.3
	arrow.transform = Transform3D(Basis(Quaternion(Vector3.UP, points)).scaled(Vector3.ONE * grown * 1.08), hold)
	if t >= NOCK and not flown:
		pull.call(real.affine_inverse() * hold)
	elif flown and t < LOOSE + 0.35: # it sings for a moment
		pull.call(Vector3(0, BESIDE.y * 0.5, tip.z + 0.05 * sin((t - LOOSE) * 90.0) * (1.0 - (t - LOOSE) / 0.35)))
	else:
		pull.call(Vector3.INF)
	from = sk.global_transform * hold
	way = (sk.global_transform.basis * points).normalized()
	if sk.has_meta("aim_at"):
		off = rad_to_deg((sk.global_transform.basis * points).angle_to((sk.get_meta("aim_at") as Vector3) - from))


static func _drawn(t: float) -> float:
	return smoothstep(NOCK + 0.03, FULL - 0.05, t) if t < LOOSE else 1.0


## Lays a bone so: `turn` applied to the way it rests, whatever hangs above it.
func _lay(sk: Skeleton3D, b: int, turn: Basis) -> void:
	var g := sk.get_bone_global_pose(b)
	sk.set_bone_global_pose(b, Transform3D(turn * sk.get_bone_global_rest(b).basis, g.origin))
