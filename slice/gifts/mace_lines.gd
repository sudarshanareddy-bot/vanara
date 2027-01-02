class_name SliceMaceLines
extends MeshInstance3D
## The band round the head of the mace in which each god leaves one line when his gift goes
## home (mace_lines.gdshader). Which are there follows from the chapter; light() lets one or
## all of them glow, as in Nine fathers.
##   SliceMaceLines.of(hero).light("indra", 1.0)

const HIGH := 0.085

var _there := PackedFloat32Array()
var _lit := PackedFloat32Array()
var _m: ShaderMaterial
var _signs := {} ## god: the piece with his sign, where the mace has them


static func of(h: SliceHero) -> SliceMaceLines:
	var mace: Node3D = h.arsenal.models.get("gada") if h.arsenal else null
	if mace == null:
		return null
	var n := mace.get_node_or_null("Lines") as SliceMaceLines
	if n == null:
		n = SliceMaceLines.new()
		n.name = "Lines"
		mace.add_child(n)
		n._make(h)
	return n


## One line glows for a while; stays: it is there from now on.
static func show_on(h: SliceHero, id: String, stays := true) -> void:
	var n := of(h)
	if n:
		if stays:
			n.cut(id)
		n.light(id, 1.0, 0.7)
		var tw := n.create_tween()
		tw.tween_interval(2.6)
		tw.tween_callback(func() -> void: n.light(id, 0.0, 1.8))


func _make(h: SliceHero) -> void:
	_there.resize(9)
	_lit.resize(9)
	for m in get_parent().find_children("mark_*", "MeshInstance3D", true, false): # his new mace has every sign as a piece of its own
		_signs[String(m.name).trim_prefix("mark_")] = m
	if not _signs.is_empty():
		_count(h)
		return
	var girth := _girth(get_parent())
	var widest := girth.find(Array(girth).max()) * STEP
	var low := widest + 0.03 # just past the jewels
	var c := CylinderMesh.new()
	c.bottom_radius = _round(girth, low)
	c.top_radius = _round(girth, low + HIGH)
	var over := 0.0 # it lies on the ribs, not in them
	for k in range(ceili(low / STEP), floori((low + HIGH) / STEP) + 1):
		over = maxf(over, girth[k] - lerpf(c.bottom_radius, c.top_radius, (k * STEP - low) / HIGH))
	c.bottom_radius += over + 0.002
	c.top_radius += over + 0.002
	c.height = HIGH
	c.radial_segments = 27
	c.rings = 1
	c.cap_top = false
	c.cap_bottom = false
	var a := c.get_mesh_arrays() # only its side, with the whole sheet wound round it
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	for i in uv.size():
		uv[i].y = clampf(uv[i].y * 2.0, 0.0, 1.0)
	a[Mesh.ARRAY_TEX_UV] = uv
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	mesh = am
	position.y = low + HIGH * 0.5
	set_meta("dressed", true)
	_m = ShaderMaterial.new()
	_m.shader = preload("res://slice/gifts/mace_lines.gdshader")
	material_override = _m
	var lights := PackedVector3Array()
	for id in SliceGiftLight.ORDER:
		var t: Color = SliceWonder.OF[id]
		lights.append(Vector3(t.r, t.g, t.b))
	_m.set_shader_parameter("light", lights)
	_count(h)


func _count(h: SliceHero) -> void:
	var now: int = SliceChapters.of(h.level.plan.d.id) if h.level and h.level.plan else 0
	for i in 9: # chapter 2 brings the first, chapter 10 the last
		if now > i + 2:
			_there[i] = 1.0
	_tell()


const STEP := 0.01


## How thick the mace is, every centimetre up its length: he has a different one in each look.
func _girth(mace: Node3D) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(140)
	for m: MeshInstance3D in mace.find_children("*", "MeshInstance3D", true, false) + ([mace] if mace is MeshInstance3D else []):
		if m == self or m.mesh == null or not m.visible:
			continue
		var to := mace.global_transform.affine_inverse() * m.global_transform
		for i in m.mesh.get_surface_count():
			for v: Vector3 in m.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
				var p := to * v
				var k := roundi(p.y / STEP)
				if k >= 0 and k < out.size():
					out[k] = maxf(out[k], Vector2(p.x, p.z).length())
	return out


## Between two rows of corners the metal runs straight.
func _round(girth: PackedFloat32Array, y: float) -> float:
	var k := y / STEP
	var a := floori(k)
	var b := a + 1
	while a > 0 and girth[a] <= 0.0:
		a -= 1
	while b < girth.size() - 1 and girth[b] <= 0.0:
		b += 1
	return lerpf(girth[a], girth[b], (k - a) / (b - a))


func cut(id: String) -> void:
	var i := SliceGiftLight.ORDER.find(id)
	if i >= 0:
		create_tween().tween_method(func(v: float) -> void:
			_there[i] = maxf(_there[i], v)
			_tell(), 0.0, 1.0, 1.2)


func light(id: String, much: float, secs := 0.8) -> void:
	for i in 9:
		if id == "all" or SliceGiftLight.ORDER[i] == id:
			create_tween().tween_method(func(v: float) -> void:
				_lit[i] = v
				_tell(), _lit[i], much, secs)


func _tell() -> void:
	for id in _signs:
		var i := SliceGiftLight.ORDER.find(id)
		var m: MeshInstance3D = _signs[id]
		m.visible = _there[i] > 0.02
		var mat := m.get_active_material(0) as StandardMaterial3D
		if mat and (_lit[i] > 0.0 or mat.emission_enabled):
			mat.emission_enabled = true
			mat.emission = SliceWonder.OF[id]
			mat.emission_energy_multiplier = _lit[i] * 2.5
	if not _signs.is_empty():
		return
	_m.set_shader_parameter("there", _there)
	_m.set_shader_parameter("lit", _lit)
