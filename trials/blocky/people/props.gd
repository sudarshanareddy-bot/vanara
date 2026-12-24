class_name Props
extends RefCounted
## Hand-held things, stones and logs.

const WOOD := Color("6b3a1e")


## A mace with a lotus-bud head. Its grip is at the origin, the head up +Y.
static func gada(size := 1.0) -> MeshInstance3D:
	var s := Shape.new(null, 5)
	var up := Vector3.UP
	s.tube([up * -0.22, up * 0.62], [0.017, 0.021], 7, Color("7b2417"), Callable(), Shape.PLAIN, Vector3.RIGHT)
	for y in [-0.23, -0.02, 0.1, 0.5]:
		s.ball(up * y, Vector3(0.034, 0.022, 0.034), Figure.GOLD, Callable(), Shape.GOLD, 0, 0)
	var rows := []
	for r in [[0.55, 0.035], [0.60, 0.085], [0.70, 0.145], [0.80, 0.150], [0.90, 0.105], [0.97, 0.045]]:
		var ring := Shape.ring(up * r[0], Vector3(r[1], 0, 0), Vector3(0, 0, r[1]), 16)
		for i in 16: # eight petals
			if i % 2:
				ring[i] = Vector3(ring[i].x * 0.82, ring[i].y, ring[i].z * 0.82)
		rows.append(ring)
	s.loft(rows, func(_i: int, j: int) -> Color: return Figure.GOLD if j % 4 < 2 else Figure.GOLD_DEEP, Callable(), Shape.GOLD)
	s.spike(up * 0.96, up * 1.08, Vector3(0.036, 0, 0), Vector3(0, 0, 0.036), 6, Figure.GOLD, Callable(), Shape.GOLD)
	var n := s.node()
	n.scale = Vector3.ONE * size
	return n


static func bow() -> MeshInstance3D:
	var s := Shape.new(null, 6)
	var path := []
	var rad := []
	for i in 13:
		var t := i / 6.0 - 1.0
		path.append(Vector3(0, t * 0.80, 0.02 - 0.20 * t * t + (0.13 * pow(absf(t), 7.0))))
		rad.append(lerpf(0.021, 0.009, absf(t)))
	s.tube(path, rad, 6, func(i: int, _j: int) -> Color: return Color("e6a93a") if i in [1, 5, 6, 10] else Color("7a2f18"), Callable(), Shape.PLAIN, Vector3.RIGHT)
	s.tube([path[0], path[12]], [0.0028, 0.0028], 3, Color("f6ead0"), Callable(), Shape.PLAIN, Vector3.RIGHT)
	return s.node()


static func staff() -> MeshInstance3D:
	var s := Shape.new(null, 7)
	s.tube([Vector3(0, -1.0, 0), Vector3(0.02, -0.4, 0), Vector3(-0.01, 0.2, 0.01), Vector3(0.03, 0.62, 0), Vector3(-0.03, 0.8, 0), Vector3(-0.1, 0.78, 0)], [0.022, 0.026, 0.028, 0.034, 0.036, 0.02], 6, WOOD, Callable(), Shape.PLAIN, Vector3.BACK)
	return s.node()


static var _font: Font
## A stone with Rama's name in white on its flat face (+Z).
static func stone(size: Vector3, seed_v: int, named := true, col := Color("55545a")) -> Node3D:
	var n := Node3D.new()
	var s := Shape.new(null, seed_v)
	s.shade = 0.07
	s.ball(Vector3.ZERO, size, col, Callable(), Shape.PLAIN, 0.16, 1, 0.72)
	var m := s.node()
	m.mesh.surface_set_material(0, Land.granite())
	n.add_child(m)
	if named:
		if _font == null:
			_font = load("res://slice/assets/fonts/Eczar.ttf")
		var l := Label3D.new()
		l.text = "राम"
		l.font = _font
		l.font_size = 160
		l.outline_size = 0
		l.modulate = Color("fff3dc")
		l.pixel_size = minf(size.x, size.y) * 0.0046
		l.shaded = true
		l.position = Vector3(0, 0, size.z * 0.72 + 0.006)
		l.name = "Name"
		n.add_child(l)
	return n


static func log_(length: float, seed_v: int) -> MeshInstance3D:
	var s := Shape.new(null, seed_v)
	var h := length * 0.5
	s.tube([Vector3(-h, 0, 0), Vector3(-h * 0.4, 0.03, 0.02), Vector3(h * 0.4, -0.02, 0), Vector3(h, 0.02, 0.01)], [0.17, 0.15, 0.14, 0.12], 7, func(_i: int, j: int) -> Color: return Color("7a4a28") if j % 2 else Color("643a1f"))
	for x in [-h, h]:
		var r := 0.13 if x < 0 else 0.095
		s.loft([Shape.ring(Vector3(x, 0.0, 0), Vector3(0, r, 0), Vector3(0, 0, r), 7), Shape.ring(Vector3(x * 1.004, 0, 0), Vector3(0, r, 0), Vector3(0, 0, r), 7)], Color("d8a868"))
	return s.node()


static func spiked_club() -> MeshInstance3D:
	var s := Shape.new(null, 9)
	var up := Vector3.UP
	s.tube([up * -0.2, up * 0.4, up * 0.95, up * 1.05], [0.025, 0.045, 0.10, 0.07], 7, Color("2d2523"), Callable(), Shape.PLAIN, Vector3.RIGHT)
	for i in 12:
		var a := i * 2.4
		var d := Vector3(cos(a), 0.15, sin(a))
		s.spike(up * (0.5 + i * 0.045) + d * 0.05, up * (0.5 + i * 0.045) + d * 0.16, up * 0.02, d.cross(up) * 0.02, 4, Color("b9b2a6"))
	return s.node()
