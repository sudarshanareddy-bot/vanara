class_name Figure3D
extends SubViewport
## A solid 3D character (Angada, enemies, allies, animals), built from simple
## 3D shapes and animated in code (walk, run, attack, jump, roll, hurt, fall).
##
## Each figure renders itself into a small picture that the 2D world draws at
## the character's feet, so it sorts correctly behind and in front of trees.
##
## How it looks comes from data/characters/<id>.json (colours, crown, tail,
## horns, weapon, size...). To use a real artist-made model instead, drop
## art/models/char_<id>.glb next to the game (or in the project); if the file has
## animations named idle / walk / attack they are played automatically.

const PX_PER_UNIT := 100.0     # screen pixels for one model unit (about Angada's height)
var res := 2.0                 # rendered at twice the size for crisp edges
const PITCH := 0.56            # camera looks down by about 32 degrees
const FEET_ROW := 0.8          # feet sit 80% of the way down the picture
const INK := Color("2b1d14")

var style: Dictionary
var body_kind := ""            # "" = person; boar, snake, vulture, crab, croc, elephant
var span := 1.9
var model: Node3D              # turns to face the walking direction
var body: Node3D               # hips: bobs, squashes, rolls and falls
var parts := {}                # named joints
var holder: CanvasItem = null  # the 2D thing that draws this figure
var weapon_node: Node3D
var weapon_id := "?"
var weapon_col := ""
var anim: AnimationPlayer = null
var _t := 0.0
var _last_clock := -1.0
var _yaw := 0.0
var _seed := 0.0
var _mat_cache := {}


func _init(st: Dictionary, kind := "", resolution := 2.0) -> void:
	style = st
	res = resolution
	body_kind = kind
	_seed = float(str(st.get("id", "")).hash() % 1000) * 0.01
	transparent_bg = true
	own_world_3d = true
	msaa_3d = Viewport.MSAA_4X
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var sc := float(style.get("scale", 1.0))
	var wide := 1.0
	if body_kind in ["croc", "elephant", "snake"]:
		wide = 1.35
	span = 1.9 * sc * wide
	var px := int(ceil(span * PX_PER_UNIT * res))
	size = Vector2i(px, px)
	var root := Node3D.new()
	add_child(root)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(1.0, 0.96, 0.9)
	e.ambient_light_energy = 0.55
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.95, -0.6, 0.0)
	sun.light_energy = 1.05
	root.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = span
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.near = 0.1
	cam.far = 80.0
	cam.rotation = Vector3(-PITCH, 0, 0)
	var cy := (FEET_ROW - 0.5) * span / cos(PITCH)
	cam.position = Vector3(0, cy, 0) + cam.transform.basis.z * 30.0
	root.add_child(cam)
	cam.current = true
	model = Node3D.new()
	model.scale = Vector3.ONE * sc
	root.add_child(model)
	body = Node3D.new()
	model.add_child(body)
	if not _load_custom():
		match body_kind:
			"": _build_person()
			"snake": _build_snake()
			"vulture": _build_bird()
			"crab": _build_crab()
			"croc": _build_croc()
			"elephant": _build_elephant()
			_: _build_boar()


# ------------------------------------------------------------------ drawing
func draw_on(ci: CanvasItem, feet: Vector2, flash := false, zoom := 1.0) -> void:
	## Draw the rendered picture with the feet at `feet` (local coordinates of ci).
	holder = ci
	var s := Vector2(size) / res * zoom
	var r := Rect2(feet - Vector2(s.x * 0.5, s.y * FEET_ROW), s)
	ci.draw_texture_rect(get_texture(), r, false, Color(3.5, 3.5, 3.5) if flash else Color.WHITE)


func _process(_dt: float) -> void:
	# only render while on screen
	if holder == null or not is_instance_valid(holder) or not holder.is_visible_in_tree():
		render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	var vp := holder.get_viewport()
	var at := holder.get_global_transform_with_canvas().origin
	var on: bool = vp.get_visible_rect().grow(float(size.x) / res + 80.0).has_point(at)
	render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED


# ------------------------------------------------------------------ materials and shapes
func _col(key: String, fallback: String) -> Color:
	var v: Variant = style.get(key, fallback)
	if v == null or str(v) == "":
		return Color(0, 0, 0, 0)
	return Color(str(v))


func _mat(c: Color, glow := false) -> StandardMaterial3D:
	var key := c.to_html() + ("g" if glow else "")
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.85
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	m.specular_mode = BaseMaterial3D.SPECULAR_TOON
	if glow:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = 0.8
	_mat_cache[key] = m
	return m


func _ink_mat() -> StandardMaterial3D:
	if _mat_cache.has("ink"):
		return _mat_cache["ink"]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = _col("ink", "2b1d14")
	m.cull_mode = BaseMaterial3D.CULL_FRONT
	m.grow = true
	m.grow_amount = 0.022
	_mat_cache["ink"] = m
	return m


func _add(parent: Node3D, mesh: Mesh, c: Color, pos := Vector3.ZERO, rot := Vector3.ZERO, scl := Vector3.ONE, outline := true, glow := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _mat(c, glow)
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	parent.add_child(mi)
	if outline:
		var o := MeshInstance3D.new()
		o.mesh = mesh
		o.material_override = _ink_mat()
		mi.add_child(o)
	return mi


func _joint(parent: Node3D, name_: String, pos: Vector3) -> Node3D:
	var j := Node3D.new()
	j.position = pos
	parent.add_child(j)
	parts[name_] = j
	return j


static func sphere(r: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 18
	m.rings = 9
	return m


static func capsule(r: float, h: float) -> CapsuleMesh:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = maxf(h, r * 2.0 + 0.001)
	m.radial_segments = 14
	m.rings = 4
	return m


static func cyl(top: float, bottom: float, h: float, seg := 14) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = h
	m.radial_segments = seg
	m.rings = 1
	return m


static func box(sz: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = sz
	return m


func _limb(parent: Node3D, name_: String, pos: Vector3, length: float, r: float, c: Color) -> Node3D:
	## A joint with a capsule hanging down from it (arms, legs, tail pieces).
	var j := _joint(parent, name_, pos)
	_add(j, capsule(r, length + r * 2.0), c, Vector3(0, -length * 0.5, 0))
	return j


# ------------------------------------------------------------------ people
func _build_person() -> void:
	var skin := _col("head", "c98a4b")
	var bulk := float(style.get("bulk", 1.0))
	var cloth := _col("cloth", "")
	var armor := _col("armor", "")
	var limb_c := skin
	body.position = Vector3(0, 0.46, 0)
	_joint(body, "hips", Vector3.ZERO)
	var hips: Node3D = parts.hips
	# legs
	for side in [-1.0, 1.0]:
		var nm := "L" if side < 0 else "R"
		var th := _limb(hips, "thigh" + nm, Vector3(0.065 * side * bulk, -0.02, 0), 0.2, 0.047 * bulk, limb_c)
		var sh := _limb(th, "shin" + nm, Vector3(0, -0.2, 0), 0.2, 0.04 * bulk, limb_c)
		_add(sh, box(Vector3(0.075, 0.045, 0.13)), skin.darkened(0.15), Vector3(0, -0.215, 0.03))
	# waist cloth (dhoti)
	if cloth.a > 0:
		_add(hips, cyl(0.115 * bulk, 0.15 * bulk, 0.17), cloth, Vector3(0, -0.05, 0))
		_add(hips, box(Vector3(0.07, 0.16, 0.02)), cloth.darkened(0.12), Vector3(0, -0.12, 0.12 * bulk), Vector3(0.12, 0, 0), Vector3.ONE, false)
	# torso
	var chest := _joint(hips, "chest", Vector3(0, 0.02, 0))
	var tc := armor if armor.a > 0 else skin
	_add(chest, capsule(0.115 * bulk, 0.38), tc, Vector3(0, 0.15, 0), Vector3.ZERO, Vector3(1.12, 1.0, 0.82))
	var muz := _col("muzzle", "")
	if muz.a > 0 and armor.a <= 0:
		_add(chest, sphere(0.085), muz, Vector3(0, 0.14, 0.055), Vector3.ZERO, Vector3(1.0, 1.4, 0.6), false)
	if armor.a > 0:
		_add(chest, cyl(0.13 * bulk, 0.12 * bulk, 0.05), armor.darkened(0.25), Vector3(0, 0.02, 0))
	var sash := _col("sash", "")
	if sash.a > 0:
		_add(chest, box(Vector3(0.035, 0.36, 0.025)), sash, Vector3(0, 0.16, 0.095 * bulk), Vector3(0, 0, 0.6), Vector3.ONE, false)
		_add(chest, box(Vector3(0.035, 0.36, 0.025)), sash, Vector3(0, 0.16, -0.095 * bulk), Vector3(0, 0, -0.6), Vector3.ONE, false)
	if style.get("dots", false):
		for i in 5:
			_add(chest, sphere(0.018), INK, Vector3(cos(i * 1.3) * 0.06, 0.1 + i * 0.04, 0.1), Vector3.ZERO, Vector3.ONE, false)
	# arms
	for side in [-1.0, 1.0]:
		var nm := "L" if side < 0 else "R"
		var ua := _limb(chest, "arm" + nm, Vector3(0.15 * side * bulk, 0.29, 0), 0.165, 0.039 * bulk, limb_c)
		var fa := _limb(ua, "fore" + nm, Vector3(0, -0.165, 0), 0.155, 0.035 * bulk, limb_c)
		var hand := _joint(fa, "hand" + nm, Vector3(0, -0.17, 0))
		_add(hand, sphere(0.045 * bulk), skin, Vector3.ZERO)
		if armor.a > 0:
			_add(ua, sphere(0.06 * bulk), armor, Vector3(0, -0.01, 0), Vector3.ZERO, Vector3(1.1, 0.8, 1.1))
	weapon_node = _joint(parts.handR, "weapon", Vector3.ZERO)
	# head
	var neck := _joint(chest, "neck", Vector3(0, 0.33, 0))
	var head := _joint(neck, "head", Vector3(0, 0.1, 0))
	var hr := 0.115 * float(style.get("head_size", 12.0)) / 12.0
	_add(head, sphere(hr), skin)
	if style.get("ears", false):
		for side in [-1.0, 1.0]:
			_add(head, sphere(0.045), skin, Vector3(hr * 0.98 * side, 0.0, -0.01), Vector3.ZERO, Vector3(0.55, 1.0, 1.0))
			_add(head, sphere(0.028), muz if muz.a > 0 else skin.lightened(0.2), Vector3(hr * 1.02 * side, 0.0, 0.005), Vector3.ZERO, Vector3(0.4, 0.8, 0.8), false)
	if muz.a > 0:
		_add(head, sphere(0.07), muz, Vector3(0, -0.035, hr * 0.72), Vector3.ZERO, Vector3(1.15, 0.8, 0.75))
		_add(head, sphere(0.012), INK, Vector3(-0.018, -0.015, hr * 0.72 + 0.05), Vector3.ZERO, Vector3.ONE, false)
		_add(head, sphere(0.012), INK, Vector3(0.018, -0.015, hr * 0.72 + 0.05), Vector3.ZERO, Vector3.ONE, false)
	var eye := _col("eye", "")
	for side in [-1.0, 1.0]:
		var ep := Vector3(0.042 * side, 0.025, hr * 0.86)
		if eye.a > 0:
			_add(head, sphere(0.024), eye, ep, Vector3.ZERO, Vector3(1, 1, 0.6), false, true)
		else:
			_add(head, sphere(0.027), Color.WHITE, ep, Vector3.ZERO, Vector3(1, 1.1, 0.6), false)
			_add(head, sphere(0.015), INK, ep + Vector3(0, 0, 0.016), Vector3.ZERO, Vector3(1, 1.1, 0.6), false)
		if style.get("angry", false):
			_add(head, box(Vector3(0.05, 0.012, 0.012)), INK, ep + Vector3(-0.004 * side, 0.035, 0.01), Vector3(0, 0, -0.45 * side), Vector3.ONE, false)
	if style.get("beard", false):
		_add(head, cyl(0.07, 0.0, 0.16, 10), Color("f2e6cf"), Vector3(0, -hr - 0.03, hr * 0.5), Vector3(0.25, 0, 0))
	var hair := _col("hair", "")
	if hair.a > 0:
		_add(head, sphere(hr * 1.04), hair, Vector3(0, 0.025, -0.012), Vector3.ZERO, Vector3(1.0, 0.75, 1.0))
		if style.get("topknot", false):
			_add(head, sphere(0.045), hair, Vector3(0, hr + 0.03, -0.02))
	if style.get("horns", false):
		for side in [-1.0, 1.0]:
			_add(head, cyl(0.0, 0.026, 0.12, 8), Color("f2ead2"), Vector3(0.06 * side, hr * 0.8, 0), Vector3(0, 0, -0.5 * side))
	var crown := _col("crown", "")
	if crown.a > 0:
		_add(head, cyl(0.075, 0.085, 0.065), crown, Vector3(0, hr * 0.82, 0))
		for i in 3:
			_add(head, cyl(0.0, 0.022, 0.07, 6), crown, Vector3((i - 1) * 0.045, hr * 0.82 + 0.06, 0.06 - absf(i - 1) * 0.015), Vector3.ZERO, Vector3.ONE, false)
		_add(head, sphere(0.016), Color("e0402a"), Vector3(0, hr * 0.82, 0.085), Vector3.ZERO, Vector3.ONE, false, true)
	# tail
	var tailc := _col("tail", "")
	if tailc.a > 0:
		var prev := _joint(hips, "tail0", Vector3(0, -0.04, -0.1))
		for i in 7:
			_add(prev, capsule(0.024 - i * 0.0015, 0.1), tailc, Vector3(0, 0.04, 0))
			prev = _joint(prev, "tail%d" % (i + 1), Vector3(0, 0.08, 0))
	_set_weapon(str(style.get("weapon", "none")), "")


func _set_weapon(w: String, col_override: String) -> void:
	if weapon_node == null or (w == weapon_id and col_override == weapon_col):
		return
	weapon_id = w
	weapon_col = col_override
	for c in weapon_node.get_children():
		c.queue_free()
	var big := float(style.get("weapon_size", 1.0))
	var wc := Color(col_override) if col_override != "" else _col("weapon_color", "f3c23f")
	var wood := Color("6b4423")
	var steel := Color("c9ced4")
	var n := Node3D.new()
	weapon_node.add_child(n)
	match w:
		"gada":
			_add(n, cyl(0.016, 0.02, 0.36 * big), wood, Vector3(0, -0.14 * big, 0))
			_add(n, sphere(0.085 * big), wc, Vector3(0, -0.34 * big, 0), Vector3.ZERO, Vector3(1, 1.12, 1))
			_add(n, cyl(0.03 * big, 0.03 * big, 0.03), wc.darkened(0.3), Vector3(0, -0.25 * big, 0), Vector3.ZERO, Vector3.ONE, false)
			_add(n, cyl(0.0, 0.03 * big, 0.06), wc, Vector3(0, -0.45 * big, 0), Vector3(PI, 0, 0), Vector3.ONE, false)
		"club":
			_add(n, cyl(0.05 * big, 0.022, 0.4 * big), Color("8a5a30"), Vector3(0, -0.2 * big, 0))
		"sword":
			_add(n, box(Vector3(0.025, 0.38 * big, 0.06)), steel, Vector3(0, -0.24 * big, 0))
			_add(n, box(Vector3(0.12, 0.025, 0.04)), wc, Vector3(0, -0.04, 0), Vector3.ZERO, Vector3.ONE, false)
		"spear":
			_add(n, cyl(0.014, 0.014, 0.8 * big), Color("8a5a30"), Vector3(0, -0.2 * big, 0))
			_add(n, cyl(0.0, 0.035, 0.12, 8), steel, Vector3(0, -0.66 * big, 0), Vector3(PI, 0, 0))
		"axe":
			_add(n, cyl(0.016, 0.016, 0.46 * big), wood, Vector3(0, -0.2 * big, 0))
			_add(n, box(Vector3(0.025, 0.12 * big, 0.14 * big)), steel, Vector3(0, -0.38 * big, 0.06))
		"staff":
			_add(n, cyl(0.016, 0.016, 0.7), Color("8a5a30"), Vector3(0, -0.15, 0))
			_add(n, sphere(0.05), _col("weapon_color", "8fd3ff"), Vector3(0, -0.52, 0), Vector3.ZERO, Vector3.ONE, true, true)
		"bow":
			for i in 7:
				var a := -1.0 + i / 3.0
				_add(n, cyl(0.012, 0.012, 0.1, 6), Color("8a5a30"), Vector3(0, -0.12 + sin(a) * 0.25, cos(a) * 0.1 - 0.04), Vector3(a, 0, 0), Vector3.ONE, false)
			_add(n, cyl(0.003, 0.003, 0.42, 4), Color("f2ead2"), Vector3(0, -0.12, -0.06), Vector3.ZERO, Vector3.ONE, false)
		"sling":
			_add(n, cyl(0.008, 0.008, 0.22, 4), Color("8a5a30"), Vector3(0, -0.11, 0), Vector3.ZERO, Vector3.ONE, false)
			_add(n, sphere(0.035), Color("c8c2b8"), Vector3(0, -0.23, 0))
		"drum":
			_add(n, cyl(0.08, 0.08, 0.1), Color("c0502a"), Vector3(0, -0.04, 0.06), Vector3(PI / 2, 0, 0))
		"fan":
			_add(n, sphere(0.09), Color("d8b04a"), Vector3(0, -0.06, 0.03), Vector3.ZERO, Vector3(1, 1, 0.2))
		"tree":
			_add(n, cyl(0.04, 0.05, 0.7), Color("7a5030"), Vector3(0, -0.3, 0))
			_add(n, sphere(0.22), Color("3f8f2a"), Vector3(0, -0.72, 0))


# ------------------------------------------------------------------ animals
func _legs4(c: Color, hip_y: float, dx: float, dz: float, length: float, r: float) -> void:
	var i := 0
	for p in [Vector3(-dx, 0, dz), Vector3(dx, 0, dz), Vector3(-dx, 0, -dz), Vector3(dx, 0, -dz)]:
		var l := _limb(body, "leg%d" % i, p + Vector3(0, hip_y, 0), length, r, c)
		_add(l, cyl(r * 1.1, r * 1.2, 0.03), c.darkened(0.35), Vector3(0, -length - r * 0.5, 0), Vector3.ZERO, Vector3.ONE, false)
		i += 1


func _eyes(parent: Node3D, at: Vector3, gap: float, r := 0.022) -> void:
	var eye := _col("eye", "")
	for side in [-1.0, 1.0]:
		var p := at + Vector3(gap * side, 0, 0)
		if eye.a > 0:
			_add(parent, sphere(r), eye, p, Vector3.ZERO, Vector3.ONE, false, true)
		else:
			_add(parent, sphere(r), Color.WHITE, p, Vector3.ZERO, Vector3.ONE, false)
			_add(parent, sphere(r * 0.6), INK, p + Vector3(0, 0, r * 0.6), Vector3.ZERO, Vector3.ONE, false)


func _build_boar() -> void:
	var c := _col("head", "6b4a32")
	_legs4(c, 0.2, 0.1, 0.17, 0.15, 0.04)
	_add(body, sphere(0.25), c, Vector3(0, 0.3, 0), Vector3.ZERO, Vector3(0.85, 0.75, 1.25))
	_add(body, box(Vector3(0.04, 0.08, 0.4)), c.darkened(0.35), Vector3(0, 0.49, -0.02), Vector3.ZERO, Vector3.ONE, false)
	var head := _joint(body, "head", Vector3(0, 0.33, 0.3))
	_add(head, sphere(0.13), c, Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.95, 1.1))
	_add(head, cyl(0.05, 0.06, 0.08), c.lightened(0.25), Vector3(0, -0.03, 0.14), Vector3(PI / 2, 0, 0))
	for side in [-1.0, 1.0]:
		_add(head, cyl(0.0, 0.015, 0.09, 6), Color("f2ead2"), Vector3(0.05 * side, -0.04, 0.13), Vector3(-0.6, 0, 0.3 * side), Vector3.ONE, false)
		_add(head, cyl(0.0, 0.035, 0.07, 6), c, Vector3(0.07 * side, 0.12, -0.02), Vector3(-0.3, 0, -0.4 * side))
	_eyes(head, Vector3(0, 0.04, 0.1), 0.05)
	var tail := _joint(body, "tail0", Vector3(0, 0.35, -0.3))
	_add(tail, capsule(0.015, 0.1), c, Vector3(0, 0.04, -0.02), Vector3(-0.6, 0, 0), Vector3.ONE, false)


func _build_snake() -> void:
	var c := _col("head", "5a9a3a")
	for i in 11:
		var seg := _joint(body, "seg%d" % i, Vector3(0, 0.06, -0.42 + i * 0.08))
		_add(seg, sphere(0.06 + 0.012 * sin(i * 0.3)), c if i % 3 else c.darkened(0.25))
	var head: Node3D = parts["seg10"]
	_add(head, sphere(0.085), c, Vector3(0, 0.02, 0.06), Vector3.ZERO, Vector3(1.1, 0.8, 1.3))
	_eyes(head, Vector3(0, 0.07, 0.1), 0.04, 0.018)
	_add(head, box(Vector3(0.008, 0.008, 0.08)), Color("e0402a"), Vector3(0, 0.0, 0.2), Vector3.ZERO, Vector3.ONE, false)
	parts.head = head


func _build_bird() -> void:
	var c := _col("head", "6a5040")
	for side in [-1.0, 1.0]:
		_limb(body, "leg" + ("L" if side < 0 else "R"), Vector3(0.06 * side, 0.22, 0), 0.2, 0.018, Color("e0b040"))
	_add(body, sphere(0.2), c, Vector3(0, 0.36, 0), Vector3(0.4, 0, 0), Vector3(0.85, 0.85, 1.25))
	for side in [-1.0, 1.0]:
		var w := _joint(body, "wing" + ("L" if side < 0 else "R"), Vector3(0.15 * side, 0.45, 0))
		_add(w, box(Vector3(0.5, 0.03, 0.22)), c.darkened(0.2), Vector3(0.25 * side, 0, -0.02))
	var head := _joint(body, "head", Vector3(0, 0.58, 0.16))
	_add(head, sphere(0.09), c.lightened(0.35))
	_add(head, cyl(0.0, 0.03, 0.1, 8), Color("f0c040"), Vector3(0, -0.01, 0.11), Vector3(PI / 2, 0, 0))
	_eyes(head, Vector3(0, 0.03, 0.07), 0.045, 0.018)


func _build_crab() -> void:
	var c := _col("head", "d0603a")
	for i in 3:
		for side in [-1.0, 1.0]:
			var l := _joint(body, "leg%d%s" % [i, "L" if side < 0 else "R"], Vector3(0.16 * side, 0.14, -0.08 + i * 0.08))
			_add(l, capsule(0.02, 0.2), c.darkened(0.15), Vector3(0.08 * side, -0.05, 0), Vector3(0, 0, 1.0 * side))
	_add(body, sphere(0.22), c, Vector3(0, 0.18, 0), Vector3.ZERO, Vector3(1.2, 0.5, 0.95))
	for side in [-1.0, 1.0]:
		var cl := _joint(body, "claw" + ("L" if side < 0 else "R"), Vector3(0.2 * side, 0.2, 0.18))
		_add(cl, sphere(0.08), c, Vector3(0, 0, 0.04), Vector3.ZERO, Vector3(1, 0.7, 1.3))
		_add(body, cyl(0.01, 0.01, 0.08, 6), c, Vector3(0.06 * side, 0.3, 0.12), Vector3.ZERO, Vector3.ONE, false)
	_eyes(body, Vector3(0, 0.35, 0.12), 0.06, 0.02)


func _build_croc() -> void:
	var c := _col("head", "4a7a3a")
	_legs4(c, 0.1, 0.13, 0.15, 0.07, 0.035)
	_add(body, sphere(0.2), c, Vector3(0, 0.14, 0), Vector3.ZERO, Vector3(0.85, 0.45, 1.6))
	for i in 5:
		_add(body, cyl(0.0, 0.02, 0.04, 4), c.darkened(0.3), Vector3(0, 0.23, -0.2 + i * 0.1), Vector3.ZERO, Vector3.ONE, false)
	var head := _joint(body, "head", Vector3(0, 0.15, 0.3))
	_add(head, box(Vector3(0.16, 0.08, 0.3)), c, Vector3(0, 0, 0.12))
	_eyes(head, Vector3(0, 0.06, 0.02), 0.05, 0.02)
	var prev := _joint(body, "tail0", Vector3(0, 0.13, -0.3))
	for i in 5:
		_add(prev, capsule(0.07 - i * 0.012, 0.14), c, Vector3(0, 0, -0.06), Vector3(PI / 2, 0, 0))
		prev = _joint(prev, "tail%d" % (i + 1), Vector3(0, 0, -0.11))


func _build_elephant() -> void:
	var c := _col("head", "8a8a90")
	_legs4(c, 0.32, 0.15, 0.2, 0.3, 0.07)
	_add(body, sphere(0.32), c, Vector3(0, 0.52, 0), Vector3.ZERO, Vector3(0.9, 0.85, 1.2))
	_add(body, box(Vector3(0.5, 0.06, 0.4)), Color("c0402a"), Vector3(0, 0.78, -0.02))
	var head := _joint(body, "head", Vector3(0, 0.62, 0.38))
	_add(head, sphere(0.2), c)
	for side in [-1.0, 1.0]:
		_add(head, cyl(0.15, 0.15, 0.03), c.darkened(0.08), Vector3(0.2 * side, 0.02, -0.05), Vector3(0, 0, PI / 2), Vector3(1, 1, 1.2))
		_add(head, cyl(0.0, 0.025, 0.22, 6), Color("f2ead2"), Vector3(0.08 * side, -0.14, 0.14), Vector3(-1.9, 0, 0), Vector3.ONE, false)
	_eyes(head, Vector3(0, 0.05, 0.17), 0.09, 0.022)
	var prev := _joint(head, "trunk0", Vector3(0, -0.06, 0.18))
	for i in 5:
		_add(prev, capsule(0.055 - i * 0.007, 0.12), c, Vector3(0, -0.05, 0))
		prev = _joint(prev, "trunk%d" % (i + 1), Vector3(0, -0.09, 0))


# ------------------------------------------------------------------ custom model files
func _load_custom() -> bool:
	var id := str(style.get("id", ""))
	if id == "":
		return false
	var file := "char_%s.glb" % id
	var paths := [Game.external_dir("art").path_join("models").path_join(file), ProjectSettings.globalize_path("res://art/models/" + file)]
	var scene: Node = null
	if ResourceLoader.exists("res://art/models/" + file):
		var ps: Variant = load("res://art/models/" + file)
		if ps is PackedScene:
			scene = ps.instantiate()
	if scene == null:
		for p in paths:
			if FileAccess.file_exists(p):
				var doc := GLTFDocument.new()
				var st := GLTFState.new()
				if doc.append_from_file(p, st) == OK:
					scene = doc.generate_scene(st)
					break
	if scene == null:
		return false
	body.add_child(scene)
	anim = scene.find_child("AnimationPlayer", true, false) as AnimationPlayer
	return true


# ------------------------------------------------------------------ animation
func pose_to(pose: Dictionary) -> void:
	var clock := Game.clock
	var dt := 0.016 if _last_clock < 0.0 else clampf(clock - _last_clock, 0.0, 0.1)
	_last_clock = clock
	_t += dt
	var face: Vector2 = pose.get("face", Vector2(0, 1))
	if face.length() > 0.01:
		_yaw = lerp_angle(_yaw, atan2(face.x, face.y), 1.0 - exp(-dt * 16.0))
	model.rotation.y = _yaw
	var sc := float(style.get("scale", 1.0)) * float(pose.get("scale", 1.0))
	model.scale = Vector3.ONE * sc
	if anim:
		_play_custom(pose)
		return
	if body_kind == "":
		_anim_person(pose, dt)
	else:
		_anim_animal(pose)


func _play_custom(pose: Dictionary) -> void:
	var want := "idle"
	if pose.has("arm"):
		want = "attack"
	elif pose.get("moving", false):
		want = "walk"
	if anim.has_animation(want) and anim.current_animation != want:
		anim.play(want)


func _rx(name_: String, v: float) -> void:
	if parts.has(name_):
		parts[name_].rotation.x = v


func _anim_person(pose: Dictionary, dt: float) -> void:
	var moving: bool = pose.get("moving", false)
	var ph: float = pose.get("walk", 0.0)
	var sw := sin(ph) if moving else 0.0
	var t := _t + _seed
	var air: bool = pose.get("air", false)
	var sq: float = pose.get("sq", 1.0)
	# hips: bob, squash, lean
	body.position = Vector3(0, 0.46 + (absf(sin(ph)) * 0.03 if moving else sin(t * 2.2) * 0.006), 0)
	body.rotation = Vector3(0.12 if moving else 0.0, 0, 0)
	body.scale = Vector3(2.0 - sq, sq, 2.0 - sq)
	# legs
	if air:
		_rx("thighL", -1.0); _rx("shinL", 1.4); _rx("thighR", -0.5); _rx("shinR", 0.9)
	else:
		_rx("thighL", -sw * 0.75); _rx("thighR", sw * 0.75)
		_rx("shinL", (0.15 + maxf(0.0, sin(ph - 1.3)) * 0.9) if moving else 0.05)
		_rx("shinR", (0.15 + maxf(0.0, sin(ph - 1.3 + PI)) * 0.9) if moving else 0.05)
	# arms
	var breathe := sin(t * 2.2) * 0.04
	_rx("armL", sw * 0.6 + breathe)
	_rx("foreL", -0.35 - (0.3 if moving else 0.0))
	parts.armL.rotation.z = -0.12
	parts.armR.rotation.z = 0.12
	var arm: Variant = pose.get("arm", null)
	var wpn := str(pose.get("weapon", style.get("weapon", "none")))
	if pose.get("carry", false):
		_rx("armL", -PI + 0.25); _rx("armR", -PI + 0.25); _rx("foreL", -0.4); _rx("foreR", -0.4)
		parts.armL.rotation.z = -0.35
		parts.armR.rotation.z = 0.35
		wpn = "none"
	elif arm != null:
		var a: float = arm
		_rx("armR", a - PI / 2.0)
		_rx("foreR", -0.15)
		parts.chest.rotation.y = clampf(-(a + 0.9) * 0.35, -0.6, 0.6)
	else:
		_rx("armR", -sw * 0.6 - 0.25 + breathe)
		_rx("foreR", -0.55)
		parts.chest.rotation.y = 0.0
	_set_weapon(wpn, str(pose.get("weapon_color", "")))
	# head
	var head: Node3D = parts.head
	head.rotation = Vector3(-0.35 if pose.get("ouch", false) else 0.0, 0.0 if moving else sin(t * 0.6) * 0.35, 0)
	# tail: curls up and sways
	for i in 8:
		var nm := "tail%d" % i
		if parts.has(nm):
			var j: Node3D = parts[nm]
			j.rotation = Vector3((-1.25 if i == 0 else 0.32) + sin(t * 2.6 + i * 0.7) * 0.06, sin(t * 2.0 + i * 0.5) * 0.22, 0)
	# whole-body moves
	if float(pose.get("roll", 0.0)) > 0.0:
		var k := 1.0 - float(pose.roll)
		body.rotation.x = k * TAU
		body.position.y = 0.3
		_rx("thighL", -1.6); _rx("thighR", -1.6); _rx("shinL", 2.0); _rx("shinR", 2.0)
	if float(pose.get("dead", 0.0)) > 0.0:
		var k2 := minf(1.0, float(pose.dead) * 3.0)
		body.rotation.x = -k2 * PI / 2.0
		body.position.y = lerpf(0.46, 0.12, k2)
	if pose.has("rise"):
		var up := float(pose.rise)
		body.position.y -= (1.0 - up) * 0.2
		if up < 0.5:
			_rx("thighL", -1.3); _rx("thighR", -1.3); _rx("shinL", 2.2); _rx("shinR", 2.2)
	if pose.get("kneel", false):
		body.position.y = 0.3
		_rx("thighL", -1.5); _rx("shinL", 1.5); _rx("thighR", 0.0); _rx("shinR", 1.5)


func _anim_animal(pose: Dictionary) -> void:
	var moving: bool = pose.get("moving", false)
	var ph: float = pose.get("walk", 0.0)
	var t := _t + _seed
	var sw := sin(ph) if moving else 0.0
	body.position = Vector3(0, absf(sin(ph)) * 0.02 if moving else 0.0, 0)
	body.rotation = Vector3.ZERO
	for i in 4:
		_rx("leg%d" % i, sw * 0.6 * (1.0 if i in [0, 3] else -1.0))
	match body_kind:
		"snake":
			var up := float(pose.get("rise", 0.0))
			for i in 11:
				var j: Node3D = parts["seg%d" % i]
				var lift := maxf(0.0, (i - 6) / 4.0) * up * 0.3
				j.position = Vector3(sin(t * 6.0 + i * 0.7) * 0.05, 0.06 + lift, -0.42 + i * 0.08)
		"vulture":
			var flap := sin(t * (12.0 if moving else 2.0)) * (0.7 if moving else 0.1)
			if parts.has("wingL"):
				parts.wingL.rotation.z = flap
				parts.wingR.rotation.z = -flap
			_rx("legL", sw * 0.5); _rx("legR", -sw * 0.5)
		"crab":
			for i in 3:
				for s in ["L", "R"]:
					var nm := "leg%d%s" % [i, s]
					if parts.has(nm):
						parts[nm].rotation.y = sin(ph * 2.0 + i) * 0.4 if moving else 0.0
			if pose.has("arm"):
				parts.clawR.rotation.x = -0.8
			else:
				parts.clawR.rotation.x = sin(t * 3.0) * 0.1
		"croc", "elephant":
			for i in 6:
				var nm := ("tail%d" if body_kind == "croc" else "trunk%d") % i
				if parts.has(nm):
					if body_kind == "croc":
						parts[nm].rotation.y = sin(t * 3.0 + i * 0.6) * 0.18
					else:
						parts[nm].rotation.x = 0.18 + sin(t * 1.5 + i * 0.5) * 0.12
	if parts.has("head"):
		var h: Node3D = parts.head
		h.rotation.x = -0.5 if pose.has("arm") else 0.0
	if float(pose.get("dead", 0.0)) > 0.0:
		var k := minf(1.0, float(pose.dead) * 3.0)
		body.rotation.z = k * PI / 2.0
		body.position.y = k * 0.1
