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
var _goals := {}


static func on(skel: Skeleton3D) -> SliceLimbs:
	var l := skel.get_node_or_null("Limbs") as SliceLimbs
	if l == null:
		l = SliceLimbs.new()
		l.name = "Limbs"
		skel.add_child(l)
	return l


func aim(limb: String, at: Vector3, firm := 1.0, pole := Vector3.ZERO) -> void:
	var g: Dictionary = _goals.get_or_add(limb, {"k": 0.0})
	g.at = at
	g.firm = firm
	g.pole = pole
	g.new = 3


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
		g.k = move_toward(g.k, want, dt * 7.0)
		if g.k <= 0.0:
			if g.new <= 0:
				_goals.erase(limb)
			continue
		_reach(sk, CHAINS[limb], into * (g.at as Vector3), g.k, (turn * (g.pole as Vector3)) if g.pole != Vector3.ZERO else Vector3.ZERO, limb.begins_with("foot"), up)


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
