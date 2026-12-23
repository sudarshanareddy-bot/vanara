class_name SliceScout
extends SliceActor
## A captured vanara scout: stand-in body, brown fur, a face with a muzzle, a tail.

var _tail: Array[Node3D] = []
var _path: Array = []
var _t := 0.0


func setup() -> void:
	load_model(AnimLib.BASE, 0.88)
	var fur := StandardMaterial3D.new()
	fur.albedo_color = Color(0.34, 0.2, 0.11)
	fur.roughness = 0.95
	set_skin(fur)
	var pale := StandardMaterial3D.new()
	pale.albedo_color = Color(0.62, 0.42, 0.3)
	pale.roughness = 0.8
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.75, 0.36, 0.08)
	cloth.roughness = 1.0
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	var head := _on_bone("DEF-head")
	_ball(head, Vector3(0, 0.05, 0.1), Vector3(0.062, 0.05, 0.06), pale)
	_ball(head, Vector3(0, 0.1, 0.075), Vector3(0.075, 0.05, 0.045), pale)
	for side in [-1.0, 1.0]:
		_ball(head, Vector3(side * 0.095, 0.1, 0.0), Vector3(0.02, 0.045, 0.035), pale)
	var hips := _on_bone("DEF-hips")
	var kilt := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.17
	c.bottom_radius = 0.25
	c.height = 0.34
	c.cap_top = false
	c.cap_bottom = false
	kilt.mesh = c
	kilt.material_override = cloth
	kilt.position = Vector3(0, -0.08, 0)
	hips.add_child(kilt)
	var parent := hips
	for i in 8:
		var seg := Node3D.new()
		seg.position = Vector3(0, -0.02, -0.12) if i == 0 else Vector3(0, 0, -0.12)
		parent.add_child(seg)
		var m := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.034 - i * 0.002
		cap.height = 0.18
		m.mesh = cap
		m.material_override = fur
		m.rotation.x = PI / 2
		m.position.z = -0.06
		seg.add_child(m)
		_tail.append(seg)
		parent = seg
	play_clip("Idle_Hurt", 0.0, 0.6)


func _on_bone(bone: String) -> Node3D:
	var att := BoneAttachment3D.new()
	att.bone_name = bone
	skel.add_child(att)
	var n := Node3D.new()
	n.scale = Vector3.ONE / maxf(skel.global_transform.basis.get_scale().x, 0.0001) * 0.88
	att.add_child(n)
	return n


func _ball(parent: Node3D, at: Vector3, size: Vector3, mat: Material) -> void:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 1.0
	s.height = 2.0
	s.radial_segments = 12
	s.rings = 7
	m.mesh = s
	m.material_override = mat
	m.position = at
	m.scale = size
	parent.add_child(m)


func _process(dt: float) -> void:
	_t += dt
	for i in _tail.size():
		_tail[i].rotation.x = -0.1 - 0.06 * i + sin(_t * 2.0 + i * 0.5) * 0.05
		_tail[i].rotation.y = sin(_t * 1.5 + i * 0.6) * 0.14
	if action != "":
		action_left -= dt
		if action_left <= 0.0:
			action = ""
	if _path.is_empty():
		return
	# bows his head, then bounds up into the trees
	var k := _t - 1.6
	if k < 0.0:
		return
	var a: Vector3 = _path[0]
	var b: Vector3 = _path[1]
	var run := smoothstep(0.0, 1.0, k / 1.5)
	global_position = a.lerp(b, run) + Vector3(0, sin(run * PI) * 2.2, 0)
	var flat := (b - a) * Vector3(1, 0, 1)
	global_rotation.y = lerp_angle(global_rotation.y, atan2(flat.x, flat.z), clampf(dt * 10.0, 0, 1))
	play_clip("NinjaJump_Idle", 0.15)
	if k > 1.5:
		get_parent().get_parent().lv.rustle(b, 1.2)
		queue_free()


func go_free(_m: Node, to: Vector3) -> void:
	_t = 0.0
	_path = [global_position, to]
	play_clip("Idle", 0.3)
