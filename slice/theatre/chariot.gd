class_name SliceChariot
extends Node3D
## A war chariot with two horses: Ravana's black one, and the golden one that
## Indra sent down for Rama with its green horses (Valmiki, Yuddha Kanda 102).
## Whoever rides stands on `deck`. The wheels and the stride keep time with the
## ground it covers.

const KINDS := {
	"indra": {"body": Color(0.95, 0.68, 0.25), "trim": Color(1.0, 0.85, 0.5), "panel": Color(0.05, 0.3, 0.42), "horse": Color(0.42, 0.62, 0.36), "mane": Color(0.85, 0.75, 0.4), "flag": Color(0.95, 0.72, 0.2), "gold": true},
	"ravana": {"body": Color(0.14, 0.1, 0.1), "trim": Color(0.62, 0.32, 0.12), "panel": Color(0.32, 0.02, 0.03), "horse": Color(0.12, 0.1, 0.11), "mane": Color(0.06, 0.03, 0.03), "flag": Color(0.09, 0.02, 0.03), "skull": true},
}
const WHEEL := 0.78

var deck: Node3D
var flag: MeshInstance3D
var _wheels: Array[Node3D] = []
var _horses: Array[Node3D] = []
var _was := Vector3.INF
var _gait := 0.0
var _beat := 0.0


func _init(kind := "indra") -> void:
	var k: Dictionary = KINDS[kind]
	var body := SliceArsenal._mat(k.body, 0.4, 0.75)
	var trim := SliceArsenal._mat(k.trim, 0.28, 0.9)
	var panel := SliceArsenal._mat(k.panel, 0.55, 0.2)
	var wood := SliceArsenal._mat(Color(0.2, 0.11, 0.06), 0.8)
	deck = Node3D.new()
	deck.position.y = 1.0
	add_child(deck)
	_box(self, Vector3(1.9, 0.14, 2.0), Vector3(0, 0.93, 0), wood)
	_box(self, Vector3(1.96, 0.07, 2.06), Vector3(0, 0.98, 0), trim)
	# the breastwork: panels in a half circle, highest in front
	for i in 9:
		var a := deg_to_rad(-104.0 + 26.0 * i)
		var tall := 0.62 + 0.34 * cos(a * 0.8)
		var at := Vector3(sin(a) * 0.95, 0, cos(a) * 1.0 - 0.02)
		var p := Node3D.new()
		p.position = at + Vector3(0, 1.0, 0)
		p.rotation.y = a
		add_child(p)
		_box(p, Vector3(0.46, tall, 0.06), Vector3(0, tall * 0.5, 0), body)
		_box(p, Vector3(0.32, tall * 0.62, 0.05), Vector3(0, tall * 0.48, 0.02), panel)
		_box(p, Vector3(0.48, 0.06, 0.1), Vector3(0, tall, 0), trim)
		_ball(p, 0.055, Vector3(0, tall * 0.48, 0.05), trim)
	for side: float in [-1.0, 1.0]:
		var w := Node3D.new()
		w.position = Vector3(side * 1.18, WHEEL, -0.15)
		add_child(w)
		_wheels.append(w)
		_ring(w, WHEEL, 0.075, body)
		_ring(w, WHEEL + 0.012, 0.03, trim)
		_ring(w, 0.2, 0.05, trim)
		for i in 8:
			var s := SliceTask._rod(Vector3.ZERO, Vector3(0, cos(TAU * i / 8), sin(TAU * i / 8)) * (WHEEL - 0.05), 0.032, body, w)
			s.name = "Spoke%d" % i
		var hub := SliceTask._rod(Vector3(-0.14, 0, 0), Vector3(0.14, 0, 0), 0.11, trim, w)
		hub.name = "Hub"
	SliceTask._rod(Vector3(-1.2, WHEEL, -0.15), Vector3(1.2, WHEEL, -0.15), 0.06, wood, self)
	SliceTask._rod(Vector3(0, 0.95, 0.8), Vector3(0, 1.42, 3.5), 0.07, wood, self)
	SliceTask._rod(Vector3(-0.95, 1.5, 3.5), Vector3(0.95, 1.5, 3.5), 0.055, trim, self)
	for side: float in [-1.0, 1.0]:
		var h := SliceLord._horse()
		h.scale = Vector3.ONE * 0.84
		h.position = Vector3(side * 0.62, 0, 3.1)
		h.get_meta("looks")[0].set_shader_parameter("tint", k.horse)
		h.get_meta("looks")[1].set_shader_parameter("tint", k.mane)
		add_child(h)
		_horses.append(h)
		_ring(h, 0.42, 0.045, trim, Vector3(0, 1.55, 0.95), Vector3(65, 0, 0), true)
		SliceTask._rod(Vector3(side * 0.62, 1.72, 4.25), Vector3(side * 0.16, 2.0, 0.95), 0.012, wood, self)
	# the standard flies behind the riders
	SliceTask._rod(Vector3(-0.75, 1.0, -0.85), Vector3(-0.75, 4.6, -0.95), 0.045, trim, self)
	flag = MeshInstance3D.new()
	var cloth := PlaneMesh.new()
	cloth.orientation = PlaneMesh.FACE_X
	cloth.size = Vector2(1.7, 0.9)
	cloth.subdivide_width = 14
	cloth.subdivide_depth = 6
	flag.mesh = cloth
	var m := ShaderMaterial.new()
	m.shader = load("res://slice/theatre/flag.gdshader")
	m.set_shader_parameter("cloth", k.flag)
	m.set_shader_parameter("hem", k.trim)
	flag.material_override = m
	flag.position = Vector3(-0.75, 4.05, -1.8)
	add_child(flag)
	if k.get("skull", false): # Ravana's banner bears a man's head
		_skull(Vector3(-0.75, 4.74, -0.95))
	else:
		_ball(self, 0.1, Vector3(-0.75, 4.7, -0.95), trim)


func _process(dt: float) -> void:
	if _was == Vector3.INF:
		_was = global_position
	var pace := (global_position - _was).dot(global_transform.basis.z.normalized()) / maxf(dt, 0.001)
	_was = global_position
	_gait = move_toward(_gait, clampf(pace / 5.0, 0.0, 1.0), dt * 2.0)
	_beat = fposmod(_beat + dt * clampf(pace / 4.6, 0.0, 2.4), 1.0)
	for w in _wheels:
		w.rotation.x += pace * dt / WHEEL
	for i in _horses.size():
		for s: ShaderMaterial in _horses[i].get_meta("looks"):
			s.set_shader_parameter("beat", _beat + 0.13 * i)
			s.set_shader_parameter("gait", _gait)
		_horses[i].position.y = (0.04 + 0.08 * sin(TAU * (_beat + 0.13 * i))) * _gait


static func _put(on: Node3D, mesh: Mesh, at: Vector3, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.position = at
	on.add_child(m)
	return m


static func _box(on: Node3D, size: Vector3, at: Vector3, mat: Material) -> void:
	var b := BoxMesh.new()
	b.size = size
	_put(on, b, at, mat)


static func _ball(on: Node3D, r: float, at: Vector3, mat: Material) -> void:
	var b := SphereMesh.new()
	b.radius = r
	b.height = r * 2.0
	b.radial_segments = 16
	b.rings = 8
	_put(on, b, at, mat)


## A ring standing like a wheel, unless it is given another turn.
static func _ring(on: Node3D, r: float, thick: float, mat: Material, at := Vector3.ZERO, turn := Vector3(0, 0, 90), _flat := false) -> void:
	var t := TorusMesh.new()
	t.outer_radius = r
	t.inner_radius = r - thick * 2.0
	t.rings = 32
	t.ring_segments = 8
	_put(on, t, at, mat).rotation_degrees = turn


## Weathered bone upon the staff: a crown, hollow cheeks and a jaw, in few planes.
func _skull(at: Vector3) -> void:
	var bone := SliceArsenal._mat(Color(0.42, 0.36, 0.27), 0.95)
	var dark := SliceArsenal._mat(Color(0.03, 0.015, 0.01), 1.0)
	var n := Node3D.new()
	n.position = at
	add_child(n)
	for b in [[Vector3(0, 0.05, -0.02), Vector3(0.115, 0.11, 0.135), bone], [Vector3(0, -0.035, 0.055), Vector3(0.075, 0.06, 0.06), bone], [Vector3(0, -0.105, 0.05), Vector3(0.05, 0.035, 0.05), bone],
			[Vector3(-0.043, 0.022, 0.098), Vector3(0.03, 0.026, 0.02), dark], [Vector3(0.043, 0.022, 0.098), Vector3(0.03, 0.026, 0.02), dark], [Vector3(0, -0.025, 0.112), Vector3(0.012, 0.02, 0.01), dark]]:
		var m := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 1.0
		s.height = 2.0
		s.radial_segments = 8
		s.rings = 4
		m.mesh = s
		m.material_override = b[2]
		m.position = b[0]
		m.scale = b[1]
		n.add_child(m)
