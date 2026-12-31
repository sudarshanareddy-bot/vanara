class_name SliceLimbs
extends SkeletonModifier3D
## Puts hands and feet exactly where they belong, whatever clip is playing: a
## grip on a giant's shoulder, two hands round Angada's ankle. Runs last.
##   aim("hand.R", where in the world, how firmly 0..1, which way elbow or knee points)
##   bend: the back leans forward (radians), twist: the chest turns, sink: metres the hips drop
## A limb that is not aimed again goes back to its clip by itself.

const CHAINS := {
	"hand.L": ["DEF-upper_arm.L", "DEF-forearm.L", "DEF-hand.L"], "hand.R": ["DEF-upper_arm.R", "DEF-forearm.R", "DEF-hand.R"],
	"foot.L": ["DEF-thigh.L", "DEF-shin.L", "DEF-foot.L"], "foot.R": ["DEF-thigh.R", "DEF-shin.R", "DEF-foot.R"],
}

var bend := 0.0
var twist := 0.0
var sink := 0.0
var look_up := 0.0 ## the head is raised (radians)
var flat_feet := true ## soles on the ground; false: they follow the shin (climbing)
var calm := false ## in a scene: a hand travels to a new place in its own time and is not there at once
var at_once := false ## for one moment: after a cut every hand is already where it belongs
var _goals := {}


static func on(skel: Skeleton3D) -> SliceLimbs:
	var l := skel.get_node_or_null("Limbs") as SliceLimbs
	if l == null:
		l = SliceLimbs.new()
		l.name = "Limbs"
		skel.add_child(l)
	return l


## skin: if given, the palm (or the ball of the foot) lies on `at` and this is the
## way out of what he holds; along: where fingers or toes point. grab: how far the
## fingers close.
func aim(limb: String, at: Vector3, firm := 1.0, pole := Vector3.ZERO, skin := Vector3.ZERO, along := Vector3.ZERO, grab := 0.5) -> void:
	var g: Dictionary = _goals.get_or_add(limb, {"k": 0.0})
	if calm and g.has("at") and g.k > 0.05 and limb.begins_with("hand"):
		var jump: Vector3 = g.at - at
		if jump.length() > 0.1: # a new place: from where it is, on its way
			g.off = jump + g.get("off", Vector3.ZERO) * g.get("way", 0.0)
			g.way = 1.0
	g.at = at
	g.firm = firm
	g.pole = pole
	g.new = 3
	g.skin = skin
	g.along = along
	g.grab = grab


## Feet wide apart, knees bent, his weight leaned against whoever comes: a man
## whom nobody moves. k: 0 he only stands, 1 he bears the blow.
func brace(k: float) -> void:
	var sk := get_skeleton()
	var body := sk.get_parent() as Node3D
	var up := sk.global_transform.basis.y.length()
	var hip := sk.get_bone_global_rest(sk.find_bone("DEF-hips")).origin.y * up
	var ankle := sk.get_bone_global_rest(sk.find_bone("DEF-foot.L")).origin.y * up
	sink = hip * lerpf(0.1, 0.24, k)
	bend = lerpf(0.05, 0.3, k)
	twist = lerpf(0.15, 0.4, k)
	var b := body.global_transform.basis.orthonormalized()
	var o := body.global_position
	aim("foot.L", o + b * Vector3(0.17, 0, 0.24 + 0.14 * k) * hip + Vector3(0, ankle, 0), 1.0, b * Vector3(0.35, 0.3, 1.0))
	aim("foot.R", o + b * Vector3(-0.2, 0, -0.3 - 0.16 * k) * hip + Vector3(0, ankle, 0), 1.0, b * Vector3(-0.6, 0.2, 1.0))
	aim("hand.L", o + b * Vector3(0.14, 1.12 - 0.1 * k, 0.42 + 0.08 * k) * hip, 0.4 + 0.6 * k, b * Vector3(1.0, -0.4, 0))
	aim("hand.R", o + b * Vector3(-0.16, 1.05 - 0.1 * k, 0.36 + 0.1 * k) * hip, 0.4 + 0.6 * k, b * Vector3(-1.0, -0.4, 0))


func rest() -> void:
	bend = 0.0
	twist = 0.0
	sink = 0.0
	look_up = 0.0
	_goals.clear()


func _turn(sk: Skeleton3D, i: int, q: Quaternion) -> void:
	var g := sk.get_bone_global_pose(i)
	g.basis = Basis(q) * g.basis
	sk.set_bone_global_pose(i, g)


func _process_modification_with_delta(dt: float) -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	var into := sk.global_transform.affine_inverse()
	var turn := into.basis.orthonormalized()
	# the body's own directions, as the skeleton sees them
	var owner_b := (sk.get_parent() as Node3D).global_transform.basis.orthonormalized()
	var right := (turn * (owner_b * Vector3.LEFT)).normalized()
	var up := (turn * (owner_b * Vector3.UP)).normalized()
	if absf(sink) > 0.001:
		var hips := sk.find_bone("DEF-hips")
		var g := sk.get_bone_global_pose(hips)
		g.origin -= up * sink * into.basis.get_scale().x
		sk.set_bone_global_pose(hips, g)
	for b in ["DEF-spine.001", "DEF-spine.002", "DEF-spine.003"]:
		var i := sk.find_bone(b)
		if absf(bend) > 0.001:
			_turn(sk, i, Quaternion(-right, bend / 3.0))
		if absf(twist) > 0.001:
			_turn(sk, i, Quaternion(up, twist / 3.0))
	if absf(look_up) > 0.001:
		_turn(sk, sk.find_bone("DEF-head"), Quaternion(right, look_up))
	for limb: String in _goals.keys():
		var g: Dictionary = _goals[limb]
		g.new -= 1
		var want: float = g.firm if g.new > 0 else 0.0
		g.k = move_toward(g.k, want, dt * (2.4 if calm and limb.begins_with("hand") else 7.0))
		if g.k <= 0.0:
			if g.new <= 0:
				_goals.erase(limb)
			continue
		if at_once and g.new > 0:
			g.k = want
			g.way = 0.0
		var to: Vector3 = g.at
		if g.get("way", 0.0) > 0.0:
			g.way = maxf(0.0, g.way - dt * 2.2)
			to += (g.off as Vector3) * smoothstep(0.0, 1.0, g.way)
		var k: float = g.firm * smoothstep(0.0, 1.0, g.k / maxf(g.firm, 0.01)) if calm else g.k
		var lay := Basis()
		var size := into.basis.get_scale().x
		if g.skin != Vector3.ZERO: # how the hand lies, and where the wrist then has to be
			var n: Vector3 = (turn * (g.skin as Vector3)).normalized()
			var f: Vector3 = turn * (g.along as Vector3)
			f = (f - n * f.dot(n)).normalized()
			if limb.begins_with("foot"): # he stands on the ball of it, the heel out in the air
				var toes := (f * 0.62 - n * 0.78).normalized()
				lay = _laid(sk, limb, toes, (-f * 0.78 - n * 0.62).normalized())
				to += turn.inverse() * (-toes * 0.13 + (f * 0.78 + n * 0.62).normalized() * 0.07)
			else:
				lay = _laid(sk, limb, f, -n)
				to += turn.inverse() * (-f * 0.095 + n * 0.04)
		_reach(sk, CHAINS[limb], into * to, k, (turn * (g.pole as Vector3)) if g.pole != Vector3.ZERO else Vector3.ZERO, limb.begins_with("foot"), up)
		if g.skin != Vector3.ZERO:
			var c := sk.find_bone(CHAINS[limb][2])
			var p := sk.get_bone_global_pose(c)
			p.basis = Basis(p.basis.get_rotation_quaternion().slerp(lay.get_rotation_quaternion(), k))
			sk.set_bone_global_pose(c, p)
			if limb.begins_with("hand"):
				_close(sk, limb, g.grab, k)
	at_once = false


## The turn of a hand or foot whose fingers (toes) point along f and whose palm
## (sole) looks along n, both as the skeleton sees them.
func _laid(sk: Skeleton3D, limb: String, f: Vector3, n: Vector3) -> Basis:
	var r := _made(sk, limb)
	return Basis(n, f, n.cross(f)) * (r.lay as Basis).inverse() * (r.bone as Basis)


var _rests := {}


## The same three directions in the pose he was made in.
func _made(sk: Skeleton3D, limb: String) -> Dictionary:
	if not _rests.has(limb):
		var s := limb.right(2)
		var c := sk.get_bone_global_rest(sk.find_bone(CHAINS[limb][2]))
		var f: Vector3
		var n: Vector3
		var tall := (sk.get_bone_global_rest(sk.find_bone("DEF-head")).origin - sk.get_bone_global_rest(sk.find_bone("DEF-hips")).origin).normalized()
		if limb.begins_with("foot"):
			f = sk.get_bone_global_rest(sk.find_bone("DEF-toe" + s)).origin - c.origin
			f = (f - tall * f.dot(tall)).normalized()
			n = -tall
		else:
			var a := sk.get_bone_global_rest(sk.find_bone("DEF-f_index.01" + s)).origin
			var b := sk.get_bone_global_rest(sk.find_bone("DEF-f_pinky.01" + s)).origin
			f = ((a + b) * 0.5 - c.origin).normalized()
			n = (b - a).cross(f).normalized()
			# the thumb lies on the side of the palm
			var th := sk.get_bone_global_rest(sk.find_bone("DEF-thumb.03" + s)).origin - (a + b) * 0.5
			if n.dot(th) < 0.0:
				n = -n
		_rests[limb] = {"lay": Basis(n, f, n.cross(f)), "bone": c.basis.orthonormalized()}
	return _rests[limb]


func _close(sk: Skeleton3D, limb: String, grab: float, k: float) -> void:
	var s := limb.right(2)
	var r := _made(sk, limb)
	var hand := sk.get_bone_global_pose(sk.find_bone(CHAINS[limb][2])).basis.orthonormalized()
	var now: Basis = hand * (r.bone as Basis).inverse() * (r.lay as Basis)
	var over := now.y.cross(now.x).normalized() # turns the fingers towards the palm
	for one in ["f_index", "f_middle", "f_ring", "f_pinky"]:
		for i in 3:
			var b := sk.find_bone("DEF-%s.0%d%s" % [one, i + 1, s])
			if b < 0:
				continue
			sk.set_bone_pose_rotation(b, sk.get_bone_pose_rotation(b).slerp(sk.get_bone_rest(b).basis.get_rotation_quaternion(), k))
			_turn(sk, b, Quaternion(over, grab * k * (0.7 if i == 0 else 1.0)))


## Two bones and a hinge: the elbow or knee goes where the lengths ask for it.
func _reach(sk: Skeleton3D, chain: Array, to: Vector3, k: float, pole: Vector3, foot: bool, up: Vector3) -> void:
	var a := sk.find_bone(chain[0])
	var b := sk.find_bone(chain[1])
	var c := sk.find_bone(chain[2])
	var pa := sk.get_bone_global_pose(a).origin
	var pb := sk.get_bone_global_pose(b).origin
	var pc := sk.get_bone_global_pose(c).origin
	var end := sk.get_bone_global_pose(c).basis
	to = pc.lerp(to, k)
	var l1 := pa.distance_to(pb)
	var l2 := pb.distance_to(pc)
	var way := to - pa
	var d := clampf(way.length(), absf(l1 - l2) + 0.01, (l1 + l2) * 0.995)
	var dir := way.normalized()
	var out := pole if pole != Vector3.ZERO else pb - (pa + pc) * 0.5
	out = out - dir * out.dot(dir)
	if out.length() < 0.001:
		out = dir.cross(up)
	out = out.normalized()
	var along := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var knee := pa + dir * along + out * sqrt(maxf(0.0, l1 * l1 - along * along))
	_turn(sk, a, Quaternion((pb - pa).normalized(), (knee - pa).normalized()))
	pb = sk.get_bone_global_pose(b).origin
	pc = sk.get_bone_global_pose(c).origin
	_turn(sk, b, Quaternion((pc - pb).normalized(), (pa + dir * d - pb).normalized()))
	if foot and flat_feet: # the sole stays as the clip had it
		var g := sk.get_bone_global_pose(c)
		g.basis = end
		sk.set_bone_global_pose(c, g)
