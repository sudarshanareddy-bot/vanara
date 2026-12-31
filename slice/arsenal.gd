class_name SliceArsenal
extends Node3D
## The weapons themselves: their models, which one is in his fist and which
## hang on his back, and the streak of light behind a fast blow.

const IN_FIST := {"spear": Vector3(0, 0, 0), "sling": Vector3.ZERO, "tree": Vector3.ZERO}
## where the streak starts and ends along each weapon, in metres from his fist
const EDGE := {"gada": [0.3, 0.82], "spear": [0.55, 1.35], "sling": [0.2, 0.7], "tree": [1.2, 3.0], "club": [0.25, 0.85], "hammer": [0.6, 1.1], "bow": [0.0, 0.1], "limb": [0.0, 0.18], "fists": [0.0, 0.2]}

var sk: Skeleton3D
var hand: Node3D ## the bone his right fist follows
var grip := Transform3D()
var back: Node3D
var left: Node3D ## and his left one, for the bow
var archer: PolyArcher ## lays the arrow on the string, and aims
var models := {} ## name -> Node3D
var held := "gada"
var glow: StandardMaterial3D ## the gada's gold, which shines with Bhakti
var trail_on := false
var trail_glow := 1.0 ## how great the blow is: the gada's band grows with it
var trail_limb := false ## the streak follows his foot, not the weapon
var trail_colour := GOLD
const GOLD := Color(1.45, 0.68, 0.08)
## the colour of each weapon's band and how much light is in its heart
const BANDS := {"gada": [GOLD, 1.0], "spear": [Color(1.15, 0.95, 0.62), 0.6], "tree": [Color(0.45, 0.85, 0.16), 0.3], "club": [Color(1.2, 0.58, 0.18), 0.5],
	"hammer": [Color(0.92, 0.66, 0.42), 0.25], "sling": [Color(1.0, 0.9, 0.7), 0.3], "limb": [Color(1.0, 0.88, 0.7), 0.4], "fists": [Color(1.0, 0.88, 0.7), 0.4]}
const CLEAR := {"gada": 1.0, "tree": 0.9, "club": 0.9, "hammer": 1.0, "spear": 0.9, "sling": 0.22, "bow": 0.0, "fists": 0.4} ## how much of the streak is seen
const FADE := 0.13 ## seconds a streak lasts
var whirl := 0.0 ## how fast the sling turns, 0..1
var _spin := 0.0
var _points: Array = [] ## [base, tip, age, shoulder, how far the tip has come]
var _band := "" ## whose band is being drawn
var _gold := false ## the band being drawn is the gada's
var _way := Vector3.FORWARD ## which way the weapon last flew
var _ribbon: MeshInstance3D
var _mesh := ImmediateMesh.new()
var _foot := -1
var _hip := -1
var _shoulder := -1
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
	models.sling = make_sling()
	_cord = models.sling.get_child(0)
	for n in ["spear", "sling"]:
		hand.add_child(models[n])
		models[n].transform = grip
	left = _left_mount(sk)
	models.club = SliceGoods.club()
	models.hammer = SliceGoods.hammer()
	models.hammer.set_meta("hold", Transform3D(Basis(), Vector3(0, -0.08, 0)))
	models.bow = SliceGoods.bow()
	models.bow.set_meta("mount", left)
	for n in ["club", "hammer", "bow"]:
		(models[n].get_meta("mount", hand) as Node3D).add_child(models[n])
	_foot = sk.find_bone("DEF-foot.L") # every kick is his left
	_hip = sk.find_bone("DEF-thigh.L")
	_shoulder = sk.find_bone("DEF-upper_arm.R")
	_ribbon = MeshInstance3D.new()
	_ribbon.mesh = _mesh
	_ribbon.top_level = true
	_ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ribbon.extra_cull_margin = 1000.0
	_ribbon.material_override = SliceGoldArc.paint()
	add_child(_ribbon)
	draw("gada")
	sk.skeleton_updated.connect(_sample)


## Where his weapon burns: the head of it, or his fist.
func hot_end() -> Vector3:
	if models.has(held) and EDGE.has(held):
		return models[held].global_transform * Vector3(0, lerpf(EDGE[held][0], EDGE[held][1], 0.6), 0)
	return hand.global_position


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


var laid_aside := false: ## he came without weapons
	set(yes):
		if yes != laid_aside:
			laid_aside = yes
			_arrange()


var _laid: Node3D ## the weapon he laid beside him


## He sits down to pray: his weapon lies on the ground at his right hand.
func lay_down(yes: bool, h: SliceHero) -> void:
	if yes == is_instance_valid(_laid):
		return
	if yes:
		_laid = Node3D.new()
		if models.has(held) and held != "tree":
			var m: Node3D = models[held].duplicate(0)
			m.transform = Transform3D()
			m.visible = true
			_laid.add_child(m)
		h.get_parent().add_child(_laid)
		var ahead := h.forward()
		var right := ahead.cross(Vector3.UP).normalized()
		var at := h.global_position + right * 1.15 - ahead * 0.05 # well clear of his knee and hand: one must see that he has laid it down
		if h.get_parent().has_method("height_at"):
			at.y = maxf(h.get_parent().height_at(at.x, at.z), h.global_position.y - 0.3)
		at.y += 0.14 if held == "gada" else 0.05
		_laid.global_transform = Transform3D(Basis(right, ahead, right.cross(ahead)), at)
	else:
		_laid.queue_free()
		_laid = null
	free_hands(yes)
	_arrange()


func _arrange() -> void:
	for n in models:
		var m: Node3D = models[n]
		if is_instance_valid(_laid):
			m.visible = false
			continue
		if laid_aside:
			m.visible = false
			continue
		var in_fist: bool = n == held and not _hands_free
		var on_back: bool = not in_fist and (n == held or n == "gada") and not (n == "gada" and _hands_free and held != "gada")
		m.visible = in_fist or (on_back and n != "sling")
		if not m.visible:
			continue
		var to: Node3D = m.get_meta("mount", hand) if in_fist else back
		if m.get_parent() != to:
			m.reparent(to, false)
		m.transform = (grip if to == hand else Transform3D()) * (m.get_meta("hold", Transform3D()) as Transform3D) if in_fist else Transform3D()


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


## The club once iron spikes are driven in.
func spike_the_club() -> void:
	if models.club.has_meta("spiked"):
		return
	var c := SliceGoods.club(true)
	c.set_meta("spiked", true)
	models.club.get_parent().add_child(c)
	models.club.queue_free()
	models.club = c
	_arrange()


## Where his left hand closes round a bow: up along the thumb side, the belly
## of the bow away from him.
static func _left_mount(skel: Skeleton3D) -> Node3D:
	var att := BoneAttachment3D.new()
	att.name = "BowHand"
	att.bone_name = "DEF-hand.L"
	skel.add_child(att)
	var hold := Node3D.new()
	att.add_child(hold)
	var wrist := skel.get_bone_global_rest(skel.find_bone("DEF-hand.L"))
	var idx := skel.get_bone_global_rest(skel.find_bone("DEF-f_index.01.L")).origin
	var pky := skel.get_bone_global_rest(skel.find_bone("DEF-f_pinky.01.L")).origin
	var up := (idx - pky).normalized()
	var out := ((idx + pky) * 0.5 - wrist.origin)
	out = (out - up * out.dot(up)).normalized()
	var palm := Vector3.LEFT
	palm = (palm - up * palm.dot(up)).normalized()
	hold.transform = wrist.affine_inverse() * Transform3D(Basis(up.cross(out), up, out), wrist.origin.lerp((idx + pky) * 0.5, 0.95) + palm * 0.03)
	return hold


func left_fist() -> Vector3:
	return left.global_position


func fist() -> Vector3:
	return (hand.global_transform * grip).origin


func tick(dt: float) -> void:
	for p in _points:
		p[2] += dt * (1.0 if trail_on else 1.35) # once the blow is over it hurries away
	while not _points.is_empty() and _points[0][2] > _lasts():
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


## Called when the body has taken its pose, so that the streak starts at the weapon.
func _sample() -> void:
	if trail_on:
		_mark()
	_draw_ribbon()


func _mark() -> void:
	var what := "limb" if trail_limb else held
	var gold := what == "gada"
	if what != _band and BANDS.has(what):
		_points.clear()
		_band = what
		_gold = gold
		trail_colour = BANDS[what][0]
		_ribbon.material_override = SliceGoldArc.paint(BANDS[what][1], trail_colour)
	var a: Vector3
	var b: Vector3
	if trail_limb:
		var f := sk.global_transform * sk.get_bone_global_pose(_foot)
		a = f.origin
		b = f * Vector3(0, 0.24, 0)
	elif models.has(held):
		var x: Transform3D = models[held].global_transform
		var e: Array = EDGE[held]
		a = x * Vector3(0, e[0] if not gold else lerpf(0.34, 0.0, clampf(trail_glow - 0.6, 0.0, 1.0)), 0)
		b = x * Vector3(0, e[1], 0)
	elif held == "fists":
		a = hand.global_position
		b = hand.global_transform.orthonormalized() * Vector3(0, 0.22, 0)
	else:
		return
	if not _points.is_empty() and (_points[-1][1] as Vector3).distance_to(b) < 0.02:
		return
	var far := 0.0
	if not _points.is_empty():
		_way = b - (_points[-1][1] as Vector3)
		far = _points[-1][4] + _way.length()
	_points.append([a, b, 0.0, (sk.global_transform * sk.get_bone_global_pose(_shoulder if not trail_limb else _hip)).origin, far])


func _lasts() -> float:
	return FADE if not _gold else 0.15 + 0.07 * trail_glow


## The way his weapon flies at this moment; sparks go with it.
func way() -> Vector3:
	return _way.normalized() if trail_on and _way.length() > 0.01 else Vector3.ZERO


## A thin crescent behind the edge: clear where the weapon is now, down to
## nothing where it was a moment ago. Between two moments it runs round his
## shoulder, so that it is a curve however fast the blow is.
func _draw_ribbon() -> void:
	_mesh.clear_surfaces()
	var n := _points.size()
	if n < 2 or not is_inside_tree(): # his body was changed for another
		return
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var much: float = 1.0 if trail_limb else CLEAR.get(held, 1.0)
	var before: Array = []
	var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	var lean := Vector3.ZERO
	var eye := cam.global_position if cam else Vector3.ZERO
	for i in n - 1:
		var steps := clampi(ceili((_points[i][1] as Vector3).distance_to(_points[i + 1][1]) / 0.07), 1, 8) # as many as the curve needs
		for k in (steps + 1 if i == n - 2 else steps):
			var f := float(k) / steps
			var mid: Vector3 = (_points[i][3] as Vector3).lerp(_points[i + 1][3], f)
			var tip := _round(_points[i][1], _points[i][3], _points[i + 1][1], _points[i + 1][3], f)
			var base := _round(_points[i][0], _points[i][3], _points[i + 1][0], _points[i + 1][3], f)
			var life := 1.0 - clampf(lerpf(_points[i][2], _points[i + 1][2], f) / _lasts(), 0.0, 1.0)
			var row := [mid + tip, mid + tip.lerp(base, 0.4 + 0.6 * life if _gold else 0.2 + 0.75 * life), life * much, lerpf(_points[i][4], _points[i + 1][4], f)]
			if _gold and not before.is_empty():
				var plain: Vector3 = row[1] - row[0]
				lean = lean.lerp(_towards(plain, row[0] - before[0], row[0], eye, before[1] - before[0]) - plain, 0.18) # little by little, or there is a step in it
				row[1] = row[0] + plain + lean
			if not before.is_empty():
				for v in [[before, 1], [before, 0], [row, 0], [before, 1], [row, 0], [row, 1]]:
					_mesh.surface_set_color(Color(trail_colour, v[0][2]))
					_mesh.surface_set_uv(Vector2(1.0 - v[1], v[0][3]))
					_mesh.surface_add_vertex(v[0][v[1]])
			before = row
	_mesh.surface_end()


## A band seen edge on would be a mere line (every blow straight ahead, from the play
## camera): it turns its broad side a little towards the eye.
static func _towards(across: Vector3, along: Vector3, at: Vector3, eye: Vector3, last: Vector3) -> Vector3:
	var flat := across.cross(along)
	var view := eye - at
	if view.length() < 0.1:
		return across
	var shows := absf(flat.normalized().dot(view.normalized())) if flat.length() > 0.2 * across.length() * along.length() else 0.0
	if shows > 0.35:
		return across
	var turned := along.cross(view)
	if turned.length() < 0.00001:
		return across
	turned = turned.normalized() * across.length() * 0.75
	if turned.dot(last) < 0.0: # never over to the other side: that would be a kink
		turned = -turned
	return across.lerp(turned, 1.0 - shows / 0.35)


## From a to b as an arm goes: round the shoulder, not straight across.
static func _round(a: Vector3, from: Vector3, b: Vector3, to: Vector3, f: float) -> Vector3:
	var p := a - from
	var q := b - to
	if p.length() < 0.05 or q.length() < 0.05 or p.angle_to(q) > 2.9:
		return p.lerp(q, f)
	return p.normalized().slerp(q.normalized(), f) * lerpf(p.length(), q.length(), f)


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


static func make_sling() -> Node3D:
	var root := Node3D.new()
	var swings := Node3D.new()
	root.add_child(swings)
	var cord := _mat(Color(0.42, 0.33, 0.2), 1.0)
	for side in [-1.0, 1.0]:
		var c := _lathe(swings, [[0.006, 0.0], [0.005, 0.32], [0.007, 0.62]], cord, 5)
		c.rotation.z = side * 0.05
	_lathe(swings, [[0.0, 0.58], [0.05, 0.6], [0.065, 0.66], [0.05, 0.72], [0.0, 0.73]], _mat(Color(0.3, 0.16, 0.08), 0.95), 8, 0.7)
	_lathe(swings, [[0.0, 0.62], [0.035, 0.64], [0.045, 0.68], [0.03, 0.72], [0.0, 0.735]], _mat(Color(0.35, 0.33, 0.3), 0.9), 7)
	return root
