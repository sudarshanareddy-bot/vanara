class_name SliceTrunk
extends RefCounted
## How deep somebody's chest and where his chin is, so that a hand that touches him really lies there and no hand is
## inside him. Used when clips are made (tools/forge_manners.gd) and looked over (tools/pose_check.gd).

## In a gesture (slice/anim/gestures.gd) these stand for a hand's distance forward:
const ON_CHEST := -9.0 ## the palm lies on his chest or belly, at that height
const ON_CHIN := -8.0 ## at his chin (its height, too, is found)
const AT_MOUTH := -7.0 ## a hand's breadth before his mouth


## Puts what was found on this body in place of those numbers.
static func fit(v: SliceVanara, clips: Dictionary) -> void:
	var made := trunk(v)
	var chin := _chin(v)
	var c3 := v.skel.get_bone_global_rest(v.skel.find_bone("DEF-spine.003")).origin
	var mid := (v.skel.get_bone_global_rest(v.skel.find_bone("DEF-upper_arm.L")).origin + v.skel.get_bone_global_rest(v.skel.find_bone("DEF-upper_arm.R")).origin) * 0.5
	for n in clips:
		for m in clips[n].at:
			for h in ["rh", "lh"]:
				if not m[1].has(h):
					continue
				var a: Array = m[1][h]
				if a.size() < 3 or a[2] > -6.0:
					continue
				a = a.duplicate()
				match a[2]:
					ON_CHEST:
						var deep := 0.0
						for up in [-0.04, 0.0, 0.04]: # the hand is as high as two slices
							var slice: Array = made.get(roundi((mid.y + a[1] + up - c3.y) / 0.05), [0.18, 0.14, 0.1])
							deep = maxf(deep, slice[1] * pow(1.0 - pow(minf(absf(a[0]) / maxf(slice[0], 0.05), 0.95), 3.0), 1.0 / 3.0))
						a[2] = c3.z + deep + 0.035 - mid.z
					ON_CHIN:
						a[1] = chin.y - 0.045 - mid.y
						a[2] = chin.z + 0.02 - mid.z
					AT_MOUTH:
						a[1] = chin.y + a[1] - mid.y
						a[2] = chin.z + 0.035 - mid.z
				m[1][h] = a


## The front of his jaw. Beards, hair and necklaces hang lower: the height comes from the bone of the head.
static func _chin(v: SliceVanara) -> Vector3:
	var y := v.skel.get_bone_global_rest(v.skel.find_bone("DEF-head")).origin.y - 0.11
	var front := 0.0
	for p in _hangs_on(v, ["DEF-head"], 0.8):
		if absf(p.y - y) < 0.03 and absf(p.x) < 0.05:
			front = maxf(front, p.z)
	return Vector3(0, y, front if front > 0.05 else 0.34) # a bear has no chin there


## The points of his body that hang on these bones.
static func _hangs_on(v: SliceVanara, names: Array, share: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	var m := v.meshes[0]
	var on := {}
	var there: Array[Transform3D] = [] # from the mesh to where he stands at rest
	for i in m.skin.get_bind_count():
		var b: String = m.skin.get_bind_name(i) if m.skin.get_bind_name(i) != &"" else v.skel.get_bone_name(m.skin.get_bind_bone(i))
		var j := v.skel.find_bone(b)
		there.append((v.skel.get_bone_global_rest(j) if j >= 0 else Transform3D()) * m.skin.get_bind_pose(i))
		if names.any(func(n): return b.begins_with(n)):
			on[i] = true
	for k in m.mesh.get_surface_count():
		var a := m.mesh.surface_get_arrays(k)
		var pts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = a[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
		var per := bones.size() / pts.size()
		for i in pts.size():
			var w := 0.0
			var at := Vector3.ZERO
			for j in per:
				if on.has(bones[i * per + j]):
					w += weights[i * per + j]
				if weights[i * per + j] > 0.0:
					at += there[bones[i * per + j]] * pts[i] * weights[i * per + j]
			if w >= share:
				out.append(at)
	return out


## The shape of chest and belly in slices of 5 cm, from the points that hang on the spine: [half width, front, back].
static func trunk(v: SliceVanara) -> Dictionary:
	var out := {}
	var c3 := v.skel.get_bone_global_rest(v.skel.find_bone("DEF-spine.003")).origin
	for at in _hangs_on(v, ["DEF-spine", "DEF-hips", "DEF-cloth", "cloth", "DEF-shoulder", "DEF-breast"], 0.55):
		var p := at - c3
		var s := roundi(p.y / 0.05)
		if not out.has(s):
			out[s] = [0.0, 0.0, 0.0]
		out[s][0] = maxf(out[s][0], absf(p.x))
		out[s][1] = maxf(out[s][1], p.z)
		out[s][2] = maxf(out[s][2], -p.z)
	return out


## How deep the middle of a hand lies in chest or belly.
static func depth(v: SliceVanara, made: Dictionary, s: String) -> float:
	var hand := v.skel.get_bone_global_pose(v.skel.find_bone("DEF-hand." + s)).origin
	var knuckle := v.skel.get_bone_global_pose(v.skel.find_bone("DEF-f_middle.01." + s)).origin
	var p := hand.lerp(knuckle, 0.7)
	var b := v.skel.find_bone("DEF-spine.003")
	var hips := v.skel.find_bone("DEF-hips")
	var c3 := v.skel.get_bone_global_rest(b).origin
	var up := v.skel.get_bone_global_rest(b) * (v.skel.get_bone_global_pose(b).affine_inverse() * p) # back to where it would be if he stood straight
	if up.y < c3.y - 0.22: # beside the belly: with the hips
		up = v.skel.get_bone_global_rest(hips) * (v.skel.get_bone_global_pose(hips).affine_inverse() * p)
	var q := up - c3
	var slice: Array = made.get(roundi(q.y / 0.05), [])
	if slice.is_empty() or slice[0] < 0.03:
		return 0.0
	var deep: float = slice[1] if q.z > 0.0 else slice[2]
	var r := sqrt(pow(q.x / slice[0], 2.0) + pow(q.z / maxf(deep, 0.03), 2.0))
	return (1.0 - r) * minf(slice[0], maxf(deep, 0.03)) if r < 1.0 else 0.0
