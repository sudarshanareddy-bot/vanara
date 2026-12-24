class_name SliceBeast
extends Node3D
## Makara, the beast of the deep: a crocodile's jaws, an elephant's trunk, a
## fish's scales. Only the neck and head rise from the water. Made of rings
## along a curve that is drawn anew every frame.

const RINGS := 26
const SIDES := 14

var down := 0.0 ## 1: the head lies on the ground
var _want := 0.0
var _spot := Vector3.ZERO ## where it lies
var _t := 0.0
var _mesh: ArrayMesh
var _body: MeshInstance3D
var _head: Node3D
var _pts: Array[Vector3] = []


func _ready() -> void:
	_body = MeshInstance3D.new()
	_mesh = ArrayMesh.new()
	_body.mesh = _mesh
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.35
	m.metallic = 0.15
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_body.material_override = m
	_body.top_level = true
	add_child(_body)
	_head = Node3D.new()
	_head.top_level = true
	add_child(_head)
	var hide := Color(0.12, 0.3, 0.27)
	for q in [["ball", 1.35, Vector3(0, 0.1, 0.2), Vector3(0.9, 0.75, 1.1), hide], ["box", 1.0, Vector3(0, 0.05, 2.0), Vector3(1.25, 0.42, 2.6), hide.lightened(0.05)], ["box", 1.0, Vector3(0, -0.55, 1.8), Vector3(1.1, 0.3, 2.4), Color(0.55, 0.5, 0.36)],
			["ball", 0.27, Vector3(0.62, 0.72, 0.75), Vector3.ONE, Color(1.0, 0.62, 0.08)], ["ball", 0.27, Vector3(-0.62, 0.72, 0.75), Vector3.ONE, Color(1.0, 0.62, 0.08)], ["ball", 0.13, Vector3(0.7, 0.74, 0.96), Vector3.ONE, Color(0.02, 0.02, 0.02)], ["ball", 0.13, Vector3(-0.7, 0.74, 0.96), Vector3.ONE, Color(0.02, 0.02, 0.02)]]:
		_part(q)
	for i in 6: # the trunk curls up over the snout
		var a := i / 5.0 * 3.4
		_part(["ball", 0.36 - i * 0.035, Vector3(0, 0.3 + sin(a) * 0.85, 3.1 + (1.0 - cos(a)) * 0.55), Vector3.ONE, hide.lightened(0.02 * i)])
	for s in [-1.0, 1.0]:
		for i in 6:
			_part(["cone", 0.1, Vector3(s * 0.52, -0.27, 1.1 + i * 0.36), Vector3.ONE, Color(0.95, 0.92, 0.8)])
		_part(["cone", 0.17, Vector3(s * 0.62, -0.1, 3.0), Vector3(1, 2.4, 1), Color(0.95, 0.92, 0.8)])
		_part(["box", 1.0, Vector3(s * 1.35, 0.5, -0.3), Vector3(0.9, 0.1, 1.0), Color(0.62, 0.2, 0.1)])


func _part(q: Array) -> void:
	var m := MeshInstance3D.new()
	match q[0]:
		"ball":
			var s := SphereMesh.new()
			s.radius = q[1]
			s.height = q[1] * 2.0
			m.mesh = s
		"box":
			var b := BoxMesh.new()
			m.mesh = b
		"cone":
			var c := CylinderMesh.new()
			c.bottom_radius = 0.0
			c.top_radius = q[1]
			c.height = 0.34
			m.mesh = c
	m.position = q[2]
	m.scale = q[3]
	m.material_override = SliceProps._mat(q[4])
	_head.add_child(m)


func lay(at: Vector3) -> void:
	_spot = at
	_want = 1.0


func lift() -> void:
	_want = 0.0


## The places to climb over: from the snout up to the back of the head... the
## chain sits half way down the neck, where the water ends.
func way() -> Array[Vector3]:
	var out: Array[Vector3] = [_head.global_position]
	for i in [20, 15, 10]:
		out.append(_pts[i] + Vector3(0, 0.7, 0) if _pts.size() > i else global_position)
	return out


func tick(dt: float, state: String, st_t: float, wind: float) -> void:
	_t += dt
	down = move_toward(down, _want, dt * (4.5 if _want > down else 1.1))
	var root := get_parent() as Node3D
	var f := Vector3(sin(root.rotation.y), 0, cos(root.rotation.y))
	var base := Vector3(root.position.x, SliceCountry.WATER - 3.0, root.position.z)
	var rear := clampf(st_t / wind, 0, 1) if state == "palm" else 0.0
	var top := base + Vector3(0, 11.5 + rear * 2.0 + sin(_t * 0.9) * 0.5, 0) + f * (2.0 - rear * 2.5) + f.cross(Vector3.UP) * sin(_t * 0.6) * 1.2
	var nose := top + f * 3.2 + Vector3(0, -1.0 + sin(_t * 1.3) * 0.2, 0)
	if down > 0.0:
		var k := smoothstep(0.0, 1.0, down)
		nose = nose.lerp(_spot + Vector3(0, 0.9, 0) - f * 1.6, k)
		top = top.lerp(base.lerp(_spot, 0.5) + Vector3(0, 7.5, 0), k)
	_pts.clear()
	for i in RINGS + 1:
		var s := i / float(RINGS)
		var a := base.lerp(top, s)
		var b := top.lerp(nose, s)
		_pts.append(a.lerp(b, s))
	_draw_neck()
	var dir := (_pts[RINGS] - _pts[RINGS - 2]).normalized()
	dir = (dir + f * 1.5 * (1.0 - down)).normalized()
	_head.global_position = _pts[RINGS]
	_head.look_at(_pts[RINGS] - dir, Vector3.UP)


func _draw_neck() -> void:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var ix := PackedInt32Array()
	for i in RINGS + 1:
		var s := i / float(RINGS)
		var d := (_pts[mini(i + 1, RINGS)] - _pts[maxi(i - 1, 0)]).normalized()
		var x := d.cross(Vector3(0.01, 0, 1)).normalized()
		var y := x.cross(d).normalized()
		var r := lerpf(2.1, 1.05, smoothstep(0.0, 1.0, s)) * (1.0 + 0.05 * (i % 2))
		for j in SIDES + 1:
			var a := TAU * j / SIDES
			var o := x * cos(a) + y * sin(a)
			v.append(_pts[i] + o * r)
			n.append(o)
			var belly := smoothstep(0.2, 0.8, -o.y + 0.2)
			c.append(Color(0.1, 0.27, 0.25).lerp(Color(0.5, 0.48, 0.34), belly) * (0.8 + 0.35 * ((i + j) % 2)))
			if i < RINGS and j < SIDES:
				var k := i * (SIDES + 1) + j
				ix.append_array([k, k + 1, k + SIDES + 1, k + 1, k + SIDES + 2, k + SIDES + 1])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_INDEX] = ix
	_mesh.clear_surfaces()
	_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
