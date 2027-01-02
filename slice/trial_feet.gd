class_name SliceTrialFeet
extends SliceLimbs
## In a blow a foot that is down stays exactly where it is. Where the clip lifts it, it goes with the
## clip; when the next clip wants it elsewhere, he lifts it and sets it down there, one foot at a time. Nobody glides.

const DOWN := 0.025 ## metres over the ground: lower than this the clip means the foot to stand
const FAR := 0.07 ## so far from where the clip wants it he steps
const MOST := 0.28 ## farther than this he does not wait for the other foot: the leg would be wrung

var hero: SliceHero
var steps := 0
var _k := 0.0
var _f: Array[Dictionary] = []


static func give(h: SliceHero) -> void:
	var m := SliceTrialFeet.new()
	m.name = "TrialFeet"
	m.hero = h
	h.skel.add_child(m)


func _process_modification_with_delta(dt: float) -> void:
	var sk := get_skeleton()
	var clip: String = hero.anim.current_animation if hero.anim else ""
	var on: bool = SliceTrialAngada.clean and hero.mover.grounded() and hero.close_t <= 0.0 and hero.vel.length() < 0.6 \
		and (hero.attacking() or clip in ["Idle", "Gada_Ready"])
	if not on:
		_k = move_toward(_k, 0.0, dt * 10.0)
		if _k <= 0.0:
			_f.clear()
			return
	else:
		_k = 1.0
	var out := sk.global_transform
	var into := out.affine_inverse()
	var up := (into.basis * Vector3.UP).normalized()
	var ground := hero.global_position.y
	for i in 2:
		var s: String = ["L", "R"][i]
		var want := out * sk.get_bone_global_pose(sk.find_bone("DEF-foot." + s)).origin
		var toe := out * sk.get_bone_global_pose(sk.find_bone("DEF-toe." + s)).origin
		var low := minf(want.y - sk.get_bone_global_rest(sk.find_bone("DEF-foot." + s)).origin.y, toe.y - sk.get_bone_global_rest(sk.find_bone("DEF-toe." + s)).origin.y) - ground
		if _f.size() <= i:
			_f.append({"off": _start(s, want), "t": -1.0, "from": Vector3.ZERO, "was": want})
		var f: Dictionary = _f[i]
		var moved: Vector3 = (want - f.was) * Vector3(1, 0, 1)
		f.was = want
		var lift := 0.0
		if f.t >= 0.0: # on his way
			f.t += dt / 0.15
			var t := minf(f.t, 1.0)
			f.off = (f.from as Vector3) * (1.0 - smoothstep(0.0, 1.0, t))
			lift = sin(PI * t) * 0.06
			if t >= 1.0:
				f.t = -1.0
				steps += 1
		elif low > DOWN: # the clip has lifted it
			f.off = (f.off as Vector3) * exp(-dt * 16.0)
		else:
			f.off -= moved
			var other: Dictionary = _f[1 - i] if _f.size() > 1 else {"t": -1.0}
			if (f.off as Vector3).length() > FAR and (other.t < 0.0 or (f.off as Vector3).length() > MOST):
				f.t = 0.0
				f.from = f.off
		if (f.off as Vector3).length() > 0.002 or lift > 0.0:
			_reach(sk, CHAINS["foot." + s], into * (want + (f.off as Vector3) * _k + Vector3.UP * lift), 1.0, Vector3.ZERO, true, up)


## Out of the run a foot begins where it was drawn last.
func _start(_s: String, _want: Vector3) -> Vector3:
	return Vector3.ZERO
