class_name SliceArsenal
extends Node3D
## The weapons themselves: their models, which one is in his fist and which
## hang on his back, and the streak of light behind a fast blow.

const IN_FIST := {"spear": Vector3(0, 0, 0), "sling": Vector3.ZERO, "tree": Vector3.ZERO}
## where the streak starts and ends along each weapon, in metres from his fist
const EDGE := {"gada": [0.3, 0.82], "spear": [0.55, 1.35], "sling": [0.2, 0.7], "tree": [1.2, 3.0], "limb": [0.0, 0.18]}

var sk: Skeleton3D
var hand: Node3D ## the bone his right fist follows
var grip := Transform3D()
var back: Node3D
var models := {} ## name -> Node3D
var held := "gada"
var glow: StandardMaterial3D ## the gada's gold, which shines with Bhakti
var trail_on := false
var trail_limb := false ## the streak follows his foot, not the weapon
var trail_colour := Color(1.0, 0.75, 0.35)
var whirl := 0.0 ## how fast the sling turns, 0..1
var _spin := 0.0
var _points: Array = [] ## [base, tip, age]
var _ribbon: MeshInstance3D
var _mesh := ImmediateMesh.new()
var _foot := -1
var _cord: Node3D
var _hands_free := false


func setup(skel: Skeleton3D) -> void:
	sk = skel
	glow = AngadaLook.arm_him(sk)
	hand = sk.get_node("GadaHand")
	back = AngadaLook.back_mount(sk)
	models.gada = hand.get_child(0)
	grip = models.gada.transform
	models.spear = make_spear()
	models.sling = _make_sling()
	for n in ["spear", "sling"]:
		hand.add_child(models[n])
		models[n].transform = grip
	_foot = sk.find_bone("DEF-foot.R")
	_ribbon = MeshInstance3D.new()
	_ribbon.mesh = _mesh
	_ribbon.top_level = true
	_ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ribbon.extra_cull_margin = 1000.0
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	m.no_depth_test = false
	_ribbon.material_override = m
	add_child(_ribbon)
	draw("gada")
	sk.skeleton_updated.connect(_sample)


## Takes a weapon in his fist. The gada rides on his back when it is not used.
func draw(what: String) -> void:
	held = what
	_points.clear()
	_arrange()


## Both hands free, to climb or to hang: whatever he holds goes on his back.
func free_hands(yes: bool) -> void:
	if yes != _hands_free:
		_hands_free = yes
		_arrange()


func _arrange() -> void:
	for n in models:
		var m: Node3D = models[n]
		var in_fist: bool = n == held and not _hands_free
		var on_back: bool = not in_fist and (n == held or n == "gada") and not (n == "gada" and _hands_free and held != "gada")
		m.visible = in_fist or (on_back and n != "sling")
		if not m.visible:
			continue
		var to := hand if in_fist else back
		if m.get_parent() != to:
			m.reparent(to, false)
		m.transform = grip * (m.get_meta("hold", Transform3D()) as Transform3D) if in_fist else Transform3D()


## A palm torn from the ground, made by the level.
func take_tree(tree: Node3D) -> void:
	drop_tree()
	models.tree = tree
	tree.set_meta("hold", Transform3D(Basis(), Vector3(0, -0.55, 0)))
	hand.add_child(tree)
	draw("tree")


func drop_tree() -> void:
	if models.has("tree"):
		models.tree.queue_free()
		models.erase("tree")


func tip() -> Vector3:
	var x: Transform3D = models[held].global_transform if models.has(held) else hand.global_transform
	return x * Vector3(0, 1.0 if held != "tree" else 3.0, 0)


func fist() -> Vector3:
	return (hand.global_transform * grip).origin


func tick(dt: float) -> void:
	for p in _points:
		p[2] += dt
	while not _points.is_empty() and _points[0][2] > 0.16:
		_points.pop_front()
	if _cord:
		# the sling hangs from his fist, or whirls round it
		_spin += dt * lerpf(0.0, 26.0, whirl)
		var hang: Basis = models.sling.global_transform.basis.orthonormalized().inverse()
		if whirl > 0.02:
			var a := _spin
			var out := Vector3(cos(a), 0.25, sin(a)).normalized()
			_cord.basis = hang * Basis(Quaternion(Vector3.UP, out))
		else:
			_cord.basis = hang * Basis(Quaternion(Vector3.UP, Vector3(0.05, -1, 0).normalized()))
	_draw_ribbon()


func _sample() -> void:
	if not trail_on:
		return
	var a: Vector3
	var b: Vector3
	if trail_limb:
		var f := sk.global_transform * sk.get_bone_global_pose(_foot)
		a = f.origin
		b = f * Vector3(0, 0.24, 0)
	elif models.has(held):
		var x: Transform3D = models[held].global_transform
		var e: Array = EDGE[held]
		a = x * Vector3(0, e[0], 0)
		b = x * Vector3(0, e[1], 0)
	else:
		return
	if not _points.is_empty() and (_points[-1][1] as Vector3).distance_to(b) < 0.02:
		return
	_points.append([a, b, 0.0])


func _draw_ribbon() -> void:
	_mesh.clear_surfaces()
	if _points.size() < 3:
		return
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var n := _points.size()
	for i in n - 1:
		for k in 6:
			var f := k / 6.0
			var age: float = lerpf(_points[i][2], _points[i + 1][2], f)
			var fade := pow(clampf(1.0 - age / 0.16, 0, 1), 1.5)
			for side in 2:
				var p: Vector3 = (_points[i][side] as Vector3).cubic_interpolate(_points[i + 1][side], _points[maxi(i - 1, 0)][side], _points[mini(i + 2, n - 1)][side], f)
				var c := trail_colour * fade * (0.75 if side == 1 else 0.05)
				_mesh.surface_set_color(Color(c.r, c.g, c.b, 1.0))
				_mesh.surface_add_vertex(p)
	_mesh.surface_end()


# ------------------------------------------------------------------ models
static func _mat(col: Color, rough: float, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m


## Turns an outline [radius, height] round the shaft.
static func _lathe(root: Node3D, outline: Array, mat: Material, sides := 12, flat := 1.0) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in outline.size() - 1:
		for i in sides:
			var q := []
			for c in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
				var a: float = TAU * c[0] / sides
				q.append(Vector3(cos(a) * outline[c[1]][0], outline[c[1]][1], sin(a) * outline[c[1]][0] * flat))
			for k in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(q[k])
	st.index()
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = mat
	if mat is StandardMaterial3D:
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	root.add_child(m)
	return m


## A bamboo spear with a leaf-shaped iron head and a red tassel. His fist is at 0.
static func make_spear() -> Node3D:
	var root := Node3D.new()
	var shaft := []
	var y := -0.95
	while y < 1.02:
		# the joints of the bamboo
		shaft.append_array([[0.0165, y], [0.0165, y + 0.2], [0.021, y + 0.212], [0.0165, y + 0.224]])
		y += 0.225
	_lathe(root, shaft, _mat(Color(0.46, 0.33, 0.13), 0.55))
	_lathe(root, [[0.0, -1.0], [0.02, -0.97], [0.022, -0.9], [0.018, -0.88]], _mat(Color(0.36, 0.22, 0.08), 0.35, 0.9))
	_lathe(root, [[0.019, 0.98], [0.026, 1.0], [0.024, 1.08], [0.014, 1.1]], _mat(Color(0.5, 0.31, 0.1), 0.35, 0.9))
	_lathe(root, [[0.014, 1.08], [0.05, 1.16], [0.056, 1.2], [0.04, 1.3], [0.018, 1.41], [0.0, 1.46]], _mat(Color(0.42, 0.42, 0.44), 0.28, 0.85), 4, 0.22)
	var cloth := _mat(Color(0.55, 0.05, 0.03), 0.9)
	for i in 7:
		var a := TAU * i / 7.0
		var t := _lathe(root, [[0.012, 0.0], [0.016, -0.1], [0.004, -0.2 - 0.03 * (i % 3)]], cloth, 5, 0.4)
		t.position = Vector3(cos(a) * 0.02, 0.98, sin(a) * 0.02)
		t.rotation = Vector3(sin(a) * 0.22, a, -cos(a) * 0.22)
	return root


func _make_sling() -> Node3D:
	var root := Node3D.new()
	_cord = Node3D.new()
	root.add_child(_cord)
	var cord := _mat(Color(0.42, 0.33, 0.2), 1.0)
	for side in [-1.0, 1.0]:
		var c := _lathe(_cord, [[0.006, 0.0], [0.005, 0.32], [0.007, 0.62]], cord, 5)
		c.rotation.z = side * 0.05
	_lathe(_cord, [[0.0, 0.58], [0.05, 0.6], [0.065, 0.66], [0.05, 0.72], [0.0, 0.73]], _mat(Color(0.3, 0.16, 0.08), 0.95), 8, 0.7)
	_lathe(_cord, [[0.0, 0.62], [0.035, 0.64], [0.045, 0.68], [0.03, 0.72], [0.0, 0.735]], _mat(Color(0.35, 0.33, 0.3), 0.9), 7)
	return root
