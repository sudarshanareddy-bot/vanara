class_name SliceBanner
extends Node3D
## A war standard that flies in the wind: "rama" (saffron, with the sun of his
## house), "lanka" (black and red, a horned skull) or "camp" (a small ragged one
## on a rakshasa stake). The pole stands at the node's own place.

const HOW := { ## pole, length and height of the cloth
	"rama": {"tall": 3.7, "long": 1.75, "high": 1.0, "cloth": Color(0.93, 0.36, 0.03), "hem": Color(1.0, 0.72, 0.2), "sign": 1, "torn": 0.0, "wood": Color(0.42, 0.25, 0.11), "metal": Color(0.92, 0.64, 0.22)},
	"lanka": {"tall": 3.6, "long": 1.65, "high": 1.0, "cloth": Color(0.07, 0.025, 0.03), "hem": Color(0.62, 0.05, 0.03), "sign": 2, "torn": 1.0, "wood": Color(0.1, 0.06, 0.045), "metal": Color(0.3, 0.28, 0.27)},
	"camp": {"tall": 3.1, "long": 1.25, "high": 0.8, "cloth": Color(0.3, 0.025, 0.02), "hem": Color(0.72, 0.6, 0.42), "sign": 2, "torn": 1.0, "wood": Color(0.08, 0.05, 0.035), "metal": Color(0.3, 0.28, 0.27)},
}

static var _mats := {}
static var _meshes := {}


static func make(kind: String, tall := 1.0) -> SliceBanner:
	var k: Dictionary = HOW[kind]
	var b := SliceBanner.new()
	var h: float = k.tall * tall
	b._rod(0.032, 0.05, h, h * 0.5, k.wood)
	b._rod(0.055, 0.055, 0.06, h - 0.06, k.metal)
	b._rod(0.055, 0.055, 0.06, h - 0.14 - k.high, k.metal)
	if kind == "rama": # a small pot of brass and a lotus bud, as on a temple
		b._rod(0.05, 0.1, 0.09, h + 0.04, k.metal)
		b._rod(0.1, 0.03, 0.07, h + 0.12, k.metal)
		b._rod(0.0, 0.05, 0.2, h + 0.25, k.metal)
	else: # an iron point
		b._rod(0.0, 0.055, 0.34, h + 0.16, k.metal)
	var m := MeshInstance3D.new()
	m.mesh = _cloth(k.long, k.high)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://slice/war_banner.gdshader")
	mat.set_shader_parameter("cloth", k.cloth)
	mat.set_shader_parameter("hem", k.hem)
	mat.set_shader_parameter("sign_", k.sign)
	mat.set_shader_parameter("torn", k.torn)
	mat.set_shader_parameter("wide", k.long / k.high)
	mat.set_shader_parameter("own", randf() * 6.0)
	m.material_override = mat
	m.position = Vector3(0.03, h - 0.1 - k.high * 0.5, 0)
	m.extra_cull_margin = 0.4
	b.add_child(m)
	return b


func _rod(top: float, foot: float, long: float, y: float, col: Color) -> void:
	var key := [top, foot, long]
	if not _meshes.has(key):
		var c := CylinderMesh.new()
		c.top_radius = top
		c.bottom_radius = foot
		c.height = long
		c.radial_segments = 8
		c.rings = 0
		_meshes[key] = c
	if not _mats.has(col):
		var s := StandardMaterial3D.new()
		s.albedo_color = col
		s.roughness = 0.5
		s.metallic = 0.6 if col.b > 0.2 else 0.0
		_mats[col] = s
	var m := MeshInstance3D.new()
	m.mesh = _meshes[key]
	m.material_override = _mats[col]
	m.position.y = y
	add_child(m)


## Hangs from x = 0 towards +x.
static func _cloth(long: float, high: float) -> Mesh:
	var key := [long, high]
	if not _meshes.has(key):
		var p := PlaneMesh.new()
		p.orientation = PlaneMesh.FACE_Z
		p.size = Vector2(long, high)
		p.subdivide_width = 16
		p.subdivide_depth = 4
		p.center_offset = Vector3(long * 0.5, 0, 0)
		_meshes[key] = p
	return _meshes[key]
