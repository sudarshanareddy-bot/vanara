class_name SliceBreath
extends SkeletonModifier3D
## Whoever has fought hard breathes hard: chest and shoulders heave, the back is a little bent, and it calms
## down over a quarter of a minute. `spent` 0 (at rest) to 1 (out of breath). Lies on top of whatever he does.

const CALMS := 16.0 ## seconds from out of breath to rest

var spent := 0.0
var shows := true ## false while his body has other work (a blow, a leap, a climb)
var _seen := 0.0
var _t := 0.0


static func of(sk: Skeleton3D) -> SliceBreath:
	var b := sk.get_node_or_null("Breath") as SliceBreath
	if b == null:
		b = SliceBreath.new()
		b.name = "Breath"
		sk.add_child(b)
		sk.move_child(b, mini(1, sk.get_child_count() - 1))
	return b


func tire(by: float) -> void:
	spent = minf(1.0, spent + by)


func _process(dt: float) -> void:
	spent = move_toward(spent, 0.0, dt / CALMS)
	_seen = move_toward(_seen, spent if shows else 0.0, dt * (0.8 if shows else 5.0))
	_t += dt * TAU * lerpf(0.42, 0.85, spent) # breaths a second
	active = _seen > 0.02


func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null or sk.find_bone("DEF-spine.003") < 0:
		return
	var own := (sk.global_transform.basis.orthonormalized().inverse() * (sk.get_parent() as Node3D).global_transform.basis.orthonormalized())
	var right := (own * Vector3.LEFT).normalized() # turning round it by a positive angle leans him back
	var in_ := sin(_t) * 0.75 + sin(_t * 2.0 - 0.6) * 0.18 # in quickly, out slowly
	var k := smoothstep(0.0, 1.0, _seen)
	_turn(sk, "DEF-spine.002", Quaternion(right, k * (-0.055 + in_ * 0.022)))
	_turn(sk, "DEF-spine.003", Quaternion(right, k * (-0.035 + in_ * 0.045)))
	_turn(sk, "DEF-neck", Quaternion(right, k * (0.075 - in_ * 0.05))) # the eyes stay where they were
	var out := (own * Vector3.BACK).normalized()
	for s in ["L", "R"]:
		_turn(sk, "DEF-shoulder." + s, Quaternion(out, k * maxf(in_, -0.4) * (0.07 if s == "L" else -0.07)))


func _turn(sk: Skeleton3D, bone: String, q: Quaternion) -> void:
	var i := sk.find_bone(bone)
	if i < 0:
		return
	var g := sk.get_bone_global_pose(i)
	g.basis = Basis(q) * g.basis
	sk.set_bone_global_pose(i, g)
