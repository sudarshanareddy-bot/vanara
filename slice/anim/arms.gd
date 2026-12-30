class_name SliceArms
extends RefCounted
## What an arm can do, measured: how far the elbow is folded, and whether it stands over the shoulder while the
## hand hangs below (a broken wing). Used by tools/arms_check.gd (every clip) and slice/tests/arms_tests.gd (in play).

const FOLD := 146.0 ## degrees an elbow bends at most
const WING := 25.0 ## degrees the upper arm may stand over the chest's level while the hand is below elbow and shoulder
const GAIT_FOLD := 128.0 ## and for whoever walks or runs
const GAIT_WING := 0.0
const LONG := 0.09 ## seconds: shorter than this nobody sees it


## [the elbow's fold, the elbow over the shoulder] of the worse arm, in degrees. `gait`: he goes; then up is up,
## however far he leans.
static func now(sk: Skeleton3D, gait: bool) -> Array:
	var worst := [0.0, -90.0]
	var y := Vector3.UP if gait else sk.get_bone_global_pose(sk.find_bone("DEF-spine.003")).basis.y.normalized()
	for s in ["L", "R"]:
		var up := sk.get_bone_global_pose(sk.find_bone("DEF-upper_arm." + s)).origin
		var low := sk.get_bone_global_pose(sk.find_bone("DEF-forearm." + s)).origin
		var hand := sk.get_bone_global_pose(sk.find_bone("DEF-hand." + s)).origin
		var a := (low - up).normalized()
		worst[0] = maxf(worst[0], rad_to_deg(a.angle_to(hand - low)))
		if (hand - low).dot(y) < 0.0 and (hand - up).dot(y) < -0.04:
			worst[1] = maxf(worst[1], rad_to_deg(asin(clampf(a.dot(y), -1.0, 1.0))))
	return worst


## The same, as far as each lies over what is allowed.
static func over(worst: Array, gait: bool) -> bool:
	return worst[0] > (GAIT_FOLD if gait else FOLD) or worst[1] > (GAIT_WING if gait else WING)
