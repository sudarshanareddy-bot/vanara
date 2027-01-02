class_name PolyFingers
extends SkeletonModifier3D
## The fingers of a polygon body bend on their own joints. A hand that carries something closes
## round it; an empty one does what his movement asks, or stays open or flat if he was told so.

const NAMES := ["DEF-thumb.0%d.", "DEF-f_index.0%d.", "DEF-f_middle.0%d.", "DEF-f_ring.0%d.", "DEF-f_pinky.0%d."]

var ask := {"L": "", "R": ""} ## "", "grip", "open" or "flat"
var _bones := {} # side: bone ids
var _pose := {} # side + kind: how each of them is turned
var _now := {"L": "", "R": ""} # what it is doing
var _much := {"L": 0.0, "R": 0.0} # and how far it is there


## Moves the finger joints to where this body has them. `hands`: [left, right].
static func fit(skel: Skeleton3D, d: Dictionary, hands := []) -> PolyFingers:
	var m := PolyFingers.new()
	m.name = "PolyFingers"
	for s in ["L", "R"]:
		var ids := PackedInt32Array()
		for n in NAMES:
			for j in [1, 2, 3]:
				var name: String = n % j + s
				var b := skel.find_bone(name)
				var up := skel.get_bone_global_rest(skel.get_bone_parent(b))
				var p: Array = d.fingers[name]
				var rest := skel.get_bone_rest(b)
				rest.origin = up.affine_inverse() * Vector3(p[0], p[1], p[2])
				skel.set_bone_rest(b, rest)
				skel.set_bone_pose_position(b, rest.origin)
				ids.append(b)
		m._bones[s] = ids
		for kind in d.bends:
			var list: Array[Quaternion] = []
			for b in ids:
				var e: Array = d.bends[kind][skel.get_bone_name(b)]
				var rest := skel.get_bone_global_rest(b).basis.get_rotation_quaternion()
				list.append(skel.get_bone_rest(b).basis.get_rotation_quaternion() * Quaternion((rest.inverse() * Vector3(e[0], e[1], e[2])).normalized(), e[3]))
			m._pose[s + kind] = list
	for i in hands.size():
		m.ask[["L", "R"][i]] = hands[i]
	skel.add_child(m)
	return m


func _holds(side: String) -> bool:
	for c in get_skeleton().get_children():
		if c is BoneAttachment3D and c.bone_name == "DEF-hand." + side and c.visible and _shown(c):
			return true
	return false


static func _shown(n: Node3D) -> bool:
	for o in n.get_children():
		if o is Node3D and o.visible and (o is MeshInstance3D and o.mesh or _shown(o)):
			return true
	return false


func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if SliceTrialAngada.clean and sk.has_meta("trial") and SliceTrialAngada.his_clip(sk): # his own clip closes his hands
		return
	for s in ["L", "R"]:
		var want: String = "grip" if _holds(s) else ask[s]
		if want != "" and want != _now[s] and _much[s] < 0.35:
			_now[s] = want
		_much[s] = move_toward(_much[s], 1.0 if want != "" and want == _now[s] else 0.0, delta * 9.0) if delta > 0.0 and _now[s] != "" else _much[s]
		if _much[s] <= 0.0 or _now[s] == "":
			continue
		var list: Array = _pose[s + _now[s]]
		var ids: PackedInt32Array = _bones[s]
		for i in ids.size():
			sk.set_bone_pose_rotation(ids[i], sk.get_bone_pose_rotation(ids[i]).slerp(list[i], _much[s]))
