class_name SliceMasks
extends Node3D
## The Ten-Faced Guard's ten carved masks, fanned out behind his head before a
## golden ring. The one he fights with burns; those already beaten hang dark.

const HUES := ["9fc4d6", "e08a1e", "b3200f", "3f8f4a", "1f3f8c", "8a5a2a", "0f7f78", "e6dcc0", "5a2f86", "17131a"]

static var _face: ArrayMesh
var _looks: Array[ShaderMaterial] = []
var _faces: Array[Node3D] = []


func _init() -> void:
	scale = Vector3.ONE * 1.55 # wider than his mane
	var ring := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.40
	t.outer_radius = 0.43
	t.rings = 48
	t.ring_segments = 8
	ring.mesh = t
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.9, 0.6, 0.18)
	gold.metallic = 0.8
	gold.roughness = 0.35
	ring.material_override = gold
	ring.rotation.x = PI / 2
	ring.position = Vector3(0, 0.1, -0.13)
	add_child(ring)
	for i in HUES.size():
		var m := MeshInstance3D.new()
		m.mesh = face()
		var s := ShaderMaterial.new()
		s.shader = load("res://slice/boss/mask.gdshader")
		s.set_shader_parameter("base", Color(HUES[i]))
		m.material_override = s
		var a := (i - 4.5) * 0.39
		m.position = Vector3(sin(a) * 0.64, 0.1 + cos(a) * 0.56, -0.08)
		m.basis = Basis(Vector3.BACK, -a * 0.62) * Basis(Vector3.RIGHT, -0.12) * Basis.from_scale(Vector3.ONE * 0.128)
		add_child(m)
		_looks.append(s)
		_faces.append(m)


## Which mask he fights with now; the ones before it are beaten.
func show_stage(n: int) -> void:
	for i in _looks.size():
		_looks[i].set_shader_parameter("lit", 1.0 if i == n else 0.0)
		_looks[i].set_shader_parameter("dead", 1.0 if i < n else 0.0)
		_faces[i].scale = Vector3.ONE * (0.165 if i == n else 0.128)


static func _bump(x: float, y: float, cx: float, cy: float, rx: float, ry: float) -> float:
	return exp(-pow((x - cx) / rx, 2.0) - pow((y - cy) / ry, 2.0))


## How far the carving stands out at x, y, and its paint: r, g, b, and how much
## of the mask's own colour shows (alpha). Outside the mask: z = -1.
static func _carve(x: float, y: float) -> Array:
	var ax := absf(x)
	var gold := Color(0.95, 0.62, 0.16, 0.0)
	if y > 0.72: # the crown: three tiers and a point
		var u := (y - 0.72) / 1.25
		var tier := 0.84 * pow(maxf(0.0, 1.0 - u), 0.75) * (1.0 + 0.13 * sin(u * 19.0))
		if u >= 1.0 or ax > tier:
			return [-1.0, gold]
		var z := 0.42 * sqrt(maxf(0.0, 1.0 - pow(ax / tier, 2.0))) + 0.05 * sin(u * 38.0)
		var gem := Vector2(x, (u - 0.24) * 1.25).length() < 0.13
		return [z + (0.1 if gem else 0.0), Color(0.75, 0.02, 0.04, 0.0) if gem else (gold if sin(u * 38.0) > -0.35 else Color(0.32, 0.03, 0.02, 0.0))]
	var w := 0.86 - 0.26 * smoothstep(0.0, -1.25, y)
	var r := pow(ax / w, 2.0) + (pow(y / 1.22, 2.0) if y < 0.0 else pow(y / 1.6, 2.0))
	if r > 1.0:
		return [-1.0, gold]
	var z := 0.5 * sqrt(1.0 - r)
	var c := Color(1, 1, 1, 1.0)
	z += 0.12 * _bump(ax, y, 0.5, -0.12, 0.17, 0.17) # cheeks
	if y > -0.2 and y < 0.42: # nose
		var down := (0.42 - y) / 0.62
		z += (0.1 + 0.26 * down) * exp(-pow(x / (0.075 + 0.075 * down), 2.0)) * smoothstep(-0.2, -0.1, y)
	z += 0.1 * _bump(ax, y, 0.13, -0.1, 0.07, 0.07)
	var brow := absf(y - (0.4 + 0.42 * ax - 0.28 * ax * ax))
	if ax > 0.07 and ax < 0.68:
		z += 0.13 * exp(-pow(brow / 0.075, 2.0))
		if brow < 0.065:
			c = Color(0.02, 0.015, 0.015, 0.0)
	var e := Vector2((ax - 0.34) / 0.2, (y - 0.2 - (ax - 0.34) * 0.25) / 0.15).length()
	if e < 1.0: # eyes that bulge
		z += 0.16 * sqrt(1.0 - e * e)
		var p := Vector2(ax - 0.31, y - 0.19).length()
		c = Color(0.01, 0.0, 0.0, 0.0) if p < 0.05 else (Color(0.8, 0.12, 0.02, 0.0) if p < 0.085 else Color(0.95, 0.9, 0.78, 0.0))
	elif e < 1.22:
		c = Color(0.02, 0.01, 0.01, 0.0)
	var my := y + 0.56 - 0.35 * ax * ax
	var q := Vector2(x / 0.46, my / 0.2).length()
	if q < 1.0: # a grinning mouth full of teeth
		z -= 0.03
		var gap := absf(fposmod(x * 9.0, 1.0) - 0.5) > 0.42 or absf(my) < 0.02
		c = Color(0.12, 0.0, 0.0, 0.0) if gap else Color(0.96, 0.92, 0.8, 0.0)
		if not gap:
			z += 0.06
	elif q < 1.28:
		z += 0.09
		c = Color(0.55, 0.02, 0.02, 0.0)
	if ax > 0.27 and ax < 0.4 and y < -0.42 and y > -0.42 - 0.38 * (1.0 - absf(ax - 0.335) / 0.065): # tusks
		z += 0.14
		c = Color(0.98, 0.95, 0.84, 0.0)
	if ax < 0.035 and y > 0.42: # the mark on the forehead
		c = Color(0.85, 0.05, 0.02, 0.0)
	if c.a > 0.5 and absf(Vector2(ax - 0.52, y + 0.12).length() - 0.13) < 0.022: # a curl painted on each cheek
		c = Color(0.97, 0.93, 0.82, 0.0)
	if r > 0.83:
		c = gold
		z += 0.07
	return [z, c]


static func face() -> ArrayMesh:
	if _face:
		return _face
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const NX := 56
	const NY := 92
	var at := {}
	var n := 0
	for j in NY + 1:
		for i in NX + 1:
			var x := lerpf(-0.95, 0.95, float(i) / NX)
			var y := lerpf(-1.25, 1.98, float(j) / NY)
			var q := _carve(x, y)
			if q[0] < 0.0:
				continue
			st.set_color(q[1])
			st.add_vertex(Vector3(x, y, q[0]))
			at[j * 1000 + i] = n
			n += 1
	for j in NY:
		for i in NX:
			var k := j * 1000 + i
			if at.has(k) and at.has(k + 1) and at.has(k + 1000) and at.has(k + 1001):
				for v in [k, k + 1000, k + 1, k + 1, k + 1000, k + 1001]:
					st.add_index(at[v])
	st.generate_normals()
	_face = st.commit()
	return _face
