class_name SliceSeaChain
extends MultiMeshInstance3D
## An iron chain between two places, old and rusty: hang(a, b, slack). snap() lets it fall into pieces.

const LINK := 0.46
var _slack := -1.0
var _a := Vector3.INF
var _b := Vector3.INF


func _init(most := 40) -> void:
	top_level = true
	set_meta("dressed", true)
	set_meta("hangs", true)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.13
	ring.outer_radius = 0.25
	ring.rings = 10
	ring.ring_segments = 6
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = ring
	multimesh.instance_count = most
	material_override = iron()
	custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 100, 800))


static func iron() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.20, 0.115, 0.075)
	m.metallic = 0.55
	m.roughness = 0.62
	return m


## slack: how far its middle hangs down, but never below the floor (low).
func hang(a: Vector3, b: Vector3, slack: float, low := -99.0) -> void:
	if a.distance_squared_to(_a) + b.distance_squared_to(_b) + absf(slack - _slack) < 0.0004:
		return
	_a = a
	_b = b
	_slack = slack
	var n := clampi(ceili(a.distance_to(b) * (1.0 + slack * 0.1) / (LINK * 0.8)), 2, multimesh.instance_count)
	multimesh.visible_instance_count = n
	var last := a
	for i in n:
		var u := (i + 0.5) / n
		var p := a.lerp(b, u) - Vector3(0, 4.0 * slack * u * (1.0 - u), 0)
		p.y = maxf(p.y, low + 0.1)
		var d := p - last if i > 0 else b - a
		last = p
		var z := d.normalized()
		var x := z.cross(Vector3(0.13, 1, 0.07)).normalized()
		var basis_ := Basis(x, z.cross(x), z).rotated(z, PI * 0.5 * (i % 2) + 0.2)
		multimesh.set_instance_transform(i, Transform3D(basis_ * Basis.from_scale(Vector3(0.85, 1.0, 1.45)), p))


func snap(lv: SliceLevel, at: Vector3) -> void:
	SliceBits.of(lv).throw("shard", 26, at, {"dir": Vector3.UP, "spread": 80.0, "speed": [2.0, 7.0], "fall": 13.0, "life": [0.5, 1.2], "size": [0.05, 0.16], "colours": [Color(0.24, 0.14, 0.09), Color(0.42, 0.36, 0.30)]})
	lv.audio.play_at("slam", at, 0.0, 1.3)
	lv.kick(0.35)
	hide()


## A block of stone on the sea floor with a ring in it, where a chain ends.
static func anchor(lv: SliceLevel, at: Vector3, yaw := 0.3) -> Node3D:
	var n := Node3D.new()
	var b := MeshInstance3D.new()
	b.mesh = SliceCauseway._block()
	b.scale = Vector3(1.5, 1.1, 1.3)
	b.position.y = 0.32
	b.material_override = SliceCauseway.stone(lv)
	b.set_meta("dressed", true)
	n.add_child(b)
	n.add_child(collar(0.34, 0.09))
	(n.get_child(1) as Node3D).position.y = 0.92
	lv.add_child(n)
	n.global_position = at
	n.rotation.y = yaw
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.7, 0.6), yaw, at.y - 1.0, at.y + 0.85)
	return n


## An iron ring, upright, looking along z.
static func collar(r: float, thick: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = r - thick
	t.outer_radius = r + thick
	t.rings = 26
	t.ring_segments = 8
	m.mesh = t
	m.rotation.x = PI / 2
	m.material_override = iron()
	m.set_meta("dressed", true)
	return m
