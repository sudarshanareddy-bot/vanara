class_name SliceStride
extends SkeletonModifier3D
## Legs that go on walking while the arms do something else. A shot is one clip for the whole body,
## made standing; whoever moves during it would glide. Then hips and legs come from his running clip,
## turned to where he really goes (backwards too), and the upper body stays with the shot.

const LEGS := ["DEF-thigh.L", "DEF-shin.L", "DEF-foot.L", "DEF-toe.L", "DEF-thigh.R", "DEF-shin.R", "DEF-foot.R", "DEF-toe.R"]
const FROM := 0.35 ## metres a second: slower than this he stands

var much := 0.0 ## how far the legs walk, 0 to 1
var going := Vector3.ZERO ## metres a second over the ground, in the world; the owner says it at every step
var gait: Animation
var pace := 3.6 ## metres a second the clip was made for
var _phase := 0.0
var _turned := 0.0
var _tracks := {}


static func give(sk: Skeleton3D, clip: Animation, pace_: float) -> SliceStride:
	var m := SliceStride.new()
	m.name = "Stride"
	m.pace = pace_
	sk.add_child(m)
	m.use(clip)
	return m


## Takes another run: every clip has its tracks in its own order.
func use(clip: Animation) -> void:
	gait = clip
	_tracks.clear()
	for n in LEGS + ["DEF-hips"]:
		for i in clip.get_track_count():
			if str(clip.track_get_path(i)).ends_with(":" + n):
				_tracks[n + ("@" if clip.track_get_type(i) == Animation.TYPE_POSITION_3D else "")] = i


## Tells it at every step where he goes, and whether the clip that plays leaves the legs to it.
func walk(dt: float, vel: Vector3, on: bool) -> void:
	going = vel * Vector3(1, 0, 1)
	var fast := going.length()
	much = move_toward(much, 1.0 if on and fast > FROM else 0.0, dt * 8.0)
	if much <= 0.0:
		_phase = 0.0
		return
	if fast > FROM:
		var sk := get_skeleton()
		var way := (sk.global_transform.basis.orthonormalized().inverse() * going).normalized()
		var a := atan2(way.x, way.z)
		var back := absf(a) > deg_to_rad(105.0)
		if back:
			a = wrapf(a + PI, -PI, PI)
		_turned = lerp_angle(_turned, clampf(a, -1.4, 1.4), clampf(dt * 10.0, 0.0, 1.0))
		# short steps at a walk: slower than the run, but never so slow that he wades
		_phase = fposmod(_phase + dt * maxf(fast / pace, 0.62) * (-1.0 if back else 1.0), gait.length)


func _process_modification_with_delta(_dt: float) -> void:
	if much <= 0.0 or gait == null:
		return
	var sk := get_skeleton()
	var hips := sk.find_bone("DEF-hips")
	var spine := sk.find_bone("DEF-spine.001")
	var k := smoothstep(0.0, 1.0, much)
	var upper := sk.get_bone_global_pose(spine).basis
	var small := clampf(going.length() / pace, 0.35, 1.0) # how far the legs swing out of the way they stand
	var h := gait.rotation_track_interpolate(_tracks["DEF-hips"], _phase)
	h = Quaternion(Vector3.UP, _turned) * h
	sk.set_bone_pose_rotation(hips, sk.get_bone_pose_rotation(hips).slerp(h, k))
	if _tracks.has("DEF-hips@"):
		sk.set_bone_pose_position(hips, sk.get_bone_pose_position(hips).lerp(gait.position_track_interpolate(_tracks["DEF-hips@"], _phase) * sk.motion_scale, k))
	for n in LEGS:
		if _tracks.has(n):
			var b := sk.find_bone(n)
			var q := gait.rotation_track_interpolate(_tracks[n], _phase)
			q = sk.get_bone_rest(b).basis.get_rotation_quaternion().slerp(q, lerpf(0.55, 1.0, small))
			sk.set_bone_pose_rotation(b, sk.get_bone_pose_rotation(b).slerp(q, k))
	var now := sk.get_bone_global_pose(spine)
	sk.set_bone_global_pose(spine, Transform3D(upper, now.origin))
