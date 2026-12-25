class_name SliceFall
extends SkeletonModifier3D
## A body that falls with its own weight. Fifteen points of him (hips, chest,
## head, joints, hands and feet) are free to move, held together by his bones,
## and each of them meets the ground, steps, rocks and walls by itself. So he
## folds over an edge, slides down stairs and lies as the ground lies.
## Begins from the pose and the speed he has; sleeps once he lies still.

const BONES := ["DEF-hips", "DEF-spine.003", "DEF-head", "DEF-upper_arm.L", "DEF-forearm.L", "DEF-hand.L", "DEF-upper_arm.R", "DEF-forearm.R", "DEF-hand.R",
	"DEF-thigh.L", "DEF-shin.L", "DEF-foot.L", "DEF-thigh.R", "DEF-shin.R", "DEF-foot.R"]
## [a, b]: what never changes its length
const HOLDS := [[0, 1], [1, 2], [1, 3], [1, 6], [3, 6], [0, 9], [0, 12], [9, 12], [3, 4], [4, 5], [6, 7], [7, 8], [9, 10], [10, 11], [12, 13], [13, 14],
	[1, 9], [1, 12], [3, 9], [6, 12], [3, 12], [6, 9], [2, 3], [2, 6], [0, 3], [0, 6]]
## [a, b, share]: never nearer than this share of the length made straight
const APART := [[3, 5, 0.42], [6, 8, 0.42], [9, 11, 0.5], [12, 14, 0.5], [10, 13, 0.55], [2, 0, 0.8], [11, 14, 0.4], [4, 0, 0.7], [7, 0, 0.7]]
const THICK := [0.13, 0.15, 0.13, 0.09, 0.06, 0.05, 0.09, 0.06, 0.05, 0.11, 0.08, 0.07, 0.11, 0.08, 0.07]
const HEAVY := [3.0, 3.0, 1.2, 1.6, 0.8, 0.5, 1.6, 0.8, 0.5, 2.0, 1.2, 0.7, 2.0, 1.2, 0.7]
const LIMBS := [[3, 4], [4, 5], [6, 7], [7, 8], [9, 10], [10, 11], [12, 13], [13, 14]]
const STEP := 1.0 / 60.0

var world: SliceWorld
var size := 1.0
var asleep := false
var lower := 0.0 ## metres the ash has sunk
var hit_ground := Callable() ## (where, how hard) the first times he strikes the ground
var _p := PackedVector3Array()
var _q := PackedVector3Array() ## where they were a step ago
var _long := PackedFloat32Array()
var _near := PackedFloat32Array()
var _ids := PackedInt32Array()
var _push := Vector3.ZERO
var _left := 0.0
var _still := 0.0
var _age := 0.0
var _rest_hip := Basis()
var _rest_chest := Basis()
var _thuds := 0
var _was_on := PackedByteArray()


## push: metres a second his chest is thrown with.
static func begin(sk: Skeleton3D, w: SliceWorld, push: Vector3, tall: float) -> SliceFall:
	var f := SliceFall.new()
	f.name = "Fall"
	f.world = w
	f._push = push
	f.size = tall / 1.8
	sk.add_child(f)
	return f


func _frame(up: Vector3, side: Vector3) -> Basis:
	up = up.normalized()
	var z := side.cross(up).normalized()
	return Basis(up.cross(z), up, z)


func _start(sk: Skeleton3D) -> void:
	var g := sk.global_transform
	for b in BONES:
		_ids.append(sk.find_bone(b))
	if _ids.has(-1):
		active = false
		return
	for i in _ids.size():
		var at := g * sk.get_bone_global_pose(_ids[i]).origin
		_p.append(at)
		# the chest goes first and the feet last, so he turns over in the air
		var share: float = [0.85, 1.0, 1.05, 1.0, 0.9, 0.8, 1.0, 0.9, 0.8, 0.75, 0.55, 0.4, 0.75, 0.55, 0.4][i]
		_q.append(at - (_push * share + Vector3(randf_range(-0.4, 0.4), 0, randf_range(-0.4, 0.4))) * STEP)
		_was_on.append(0)
	var rest := PackedVector3Array()
	for i in _ids:
		rest.append(g.basis * sk.get_bone_global_rest(i).origin)
	for h in HOLDS:
		_long.append(rest[h[0]].distance_to(rest[h[1]]))
	for h in APART:
		_near.append(rest[h[0]].distance_to(rest[h[1]]) * h[2])
	_near[6] = 0.12 * size # the feet
	_near[4] = 0.10 * size # the knees
	_rest_hip = _frame(rest[1] - rest[0], rest[9] - rest[12])
	_rest_chest = _frame(rest[2] - rest[1], rest[3] - rest[6])


func _process_modification_with_delta(dt: float) -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	if _p.is_empty():
		_start(sk)
		if not active:
			return
	if not asleep:
		_left = minf(_left + dt, 0.1)
		while _left >= STEP:
			_left -= STEP
			_step()
	_lay(sk)


func middle() -> Vector3:
	return _p[0] if not _p.is_empty() else Vector3.INF


static var cost := 0.0 ## microseconds, for the tests
static var steps := 0


func _step() -> void:
	var from := Time.get_ticks_usec()
	_move()
	cost += Time.get_ticks_usec() - from
	steps += 1


func _move() -> void:
	_age += STEP
	var most := 0.0
	var fall := Vector3(0, -20.0 * STEP * STEP, 0)
	for i in _p.size():
		var v := (_p[i] - _q[i]) * 0.992
		_q[i] = _p[i]
		_p[i] += v + fall
		most = maxf(most, v.length())
	for round_ in 5:
		for j in HOLDS.size():
			var a: int = HOLDS[j][0]
			var b: int = HOLDS[j][1]
			var d := _p[b] - _p[a]
			var l := d.length()
			if l < 0.0001:
				continue
			var off := d * ((l - _long[j]) / l)
			var k: float = HEAVY[b] / (HEAVY[a] + HEAVY[b])
			_p[a] += off * k
			_p[b] -= off * (1.0 - k)
		for j in APART.size():
			var a: int = APART[j][0]
			var b: int = APART[j][1]
			var d := _p[b] - _p[a]
			var l := d.length()
			if l > _near[j] or l < 0.0001:
				continue
			var off := d * ((l - _near[j]) / l) * 0.5
			_p[a] += off
			_p[b] -= off
	for i in _p.size():
		var r: float = THICK[i] * size
		if i in [0, 1, 2, 11, 14]: # walls, rocks and trunks stop the big parts of him
			var c := world.collide(_p[i] - Vector3(0, r, 0), r)
			if c.n != Vector3.ZERO:
				_p[i].x = c.p.x
				_p[i].z = c.p.z
				_q[i] = _q[i].lerp(_p[i], 0.5)
		var y: float = world.floor_at(Vector3(_p[i].x, _q[i].y, _p[i].z), 0.25, false).y + r
		if _p[i].y < y:
			var speed := (_q[i].y - _p[i].y) / STEP
			_p[i].y = y
			_q[i].y = y
			var drag := 0.55 if i in [0, 1] else 0.4 # cloth and hide on earth
			_q[i].x = lerpf(_q[i].x, _p[i].x, drag)
			_q[i].z = lerpf(_q[i].z, _p[i].z, drag)
			if i in [0, 1] and _was_on[i] == 0 and speed > 2.2 and _thuds < 3 and hit_ground.is_valid():
				_thuds += 1
				hit_ground.call(Vector3(_p[i].x, y - r, _p[i].z), speed)
			_was_on[i] = 1
		elif _p[i].y > y + 0.15:
			_was_on[i] = 0
	_still = _still + STEP if most < 0.0045 else 0.0
	if _still > 0.35 or _age > 6.0:
		asleep = true


## His bones follow the points.
func _lay(sk: Skeleton3D) -> void:
	var into := sk.global_transform.affine_inverse() * Transform3D(Basis(), Vector3(0, -lower, 0))
	var turn := into.basis.orthonormalized()
	var flip := sk.global_transform.basis.orthonormalized()
	var hip := _frame(_p[1] - _p[0], _p[9] - _p[12]) * _rest_hip.inverse()
	var chest := _frame(_p[2] - _p[1], _p[3] - _p[6]) * _rest_chest.inverse()
	# the turn since the pose he was made in, as the skeleton sees it
	var a := Quaternion((turn * hip * flip).orthonormalized())
	var b := Quaternion((turn * chest * flip).orthonormalized())
	var hips := _ids[0]
	sk.set_bone_global_pose(hips, Transform3D(Basis(a) * sk.get_bone_global_rest(hips).basis, into * _p[0]))
	var k := 0
	for n in ["DEF-spine.001", "DEF-spine.002", "DEF-spine.003"]:
		k += 1
		var i := sk.find_bone(n)
		if i < 0:
			continue
		var g := sk.get_bone_global_pose(i)
		g.basis = Basis(a.slerp(b, k / 3.0)) * sk.get_bone_global_rest(i).basis
		sk.set_bone_global_pose(i, g)
	for l in LIMBS:
		var i := _ids[l[0]]
		var g := sk.get_bone_global_pose(i)
		var now := sk.get_bone_global_pose(_ids[l[1]]).origin - g.origin
		var want := into * _p[l[1]] - g.origin
		if now.length() < 0.0001 or want.length() < 0.0001:
			continue
		g.basis = Basis(Quaternion(now.normalized(), want.normalized())) * g.basis
		sk.set_bone_global_pose(i, g)
