class_name SliceStreak
extends MeshInstance3D
## The crescent a weapon leaves in the air (everybody but Angada; his is in slice/arsenal.gd). One edge of it is the weapon as
## it is now, the other thins out to where it was a moment ago.
##   var s := SliceStreak.behind(weapon, 0.5, 1.2)    from here to there along its shaft
##   s.on = true                                      while the blow is under way

var fade := 0.18 ## seconds it lasts

var on := false
var colour := Color(1.1, 0.86, 0.6):
	set(c):
		if c != colour:
			colour = c
			material_override = paint(c)
var from := 0.0
var to := 1.0
var _of: Node3D
var _rows: Array = [] ## [how the weapon lay, age]
var _im := ImmediateMesh.new()
var _drawn := false
var strength := 1.0 ## less than 1: it is torn from the start


static func behind(weapon: Node3D, a: float, b: float) -> SliceStreak:
	var s := SliceStreak.new()
	s._of = weapon
	s.from = a
	s.to = b
	weapon.add_child(s)
	return s


## Along its shaft: where the blade or head begins, and the point.
static func along(weapon: Node3D) -> SliceStreak:
	var far := 0.6
	for m in weapon.find_children("*", "MeshInstance3D", true, false) + ([weapon] if weapon is MeshInstance3D else []):
		var box: AABB = weapon.global_transform.affine_inverse() * m.global_transform * m.get_aabb()
		far = maxf(far, box.end.y)
	return behind(weapon, far * 0.45, far)


## A speck put together like a crescent, for the loading page (warm.gd).
static func speck() -> ImmediateMesh:
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for p: Vector3 in [Vector3.ZERO, Vector3.RIGHT, Vector3.UP]:
		im.surface_set_color(Color.WHITE)
		im.surface_set_uv(Vector2(p.x, p.y))
		im.surface_add_vertex(p)
	im.surface_end()
	return im


func _init() -> void:
	mesh = _im
	top_level = true
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 1000.0
	material_override = paint(colour)


## Each boss his own colour, all of them hot or sick: never Angada's gold.
const BOSSES := {"vikata": Color(0.46, 0.13, 0.80), "vikarala": Color(1.35, 0.36, 0.10), "karkasha": Color(1.25, 0.40, 0.10), "asura": Color(0.42, 0.70, 0.10), "indrajit": Color(0.20, 0.36, 1.35), "guardian": Color(0.75, 0.85, 1.0),
	"chhayagrahi": Color(0.12, 0.60, 0.50), "shuka": Color(0.22, 0.70, 0.12), "vajra": Color(0.28, 0.75, 1.15), "kumbhakarna": Color(1.3, 0.24, 0.14), "narantaka": Color(1.5, 0.16, 0.30), "mahaparshva": Color(1.4, 0.42, 0.20), "ten-faced": Color(1.5, 0.12, 0.10)}
const DANGER := Color(1.5, 0.28, 0.12) ## every other foe


static func of_boss(plan: Dictionary) -> Color:
	var who := str(plan.get("name", "")).to_lower()
	for k in BOSSES:
		if who.contains(k):
			return BOSSES[k]
	return DANGER


## What every streak is made of: slice/gold_arc.gd, with little light in its heart.
static func paint(tint := DANGER) -> ShaderMaterial:
	return SliceGoldArc.paint(0.25, tint)


## The tail of an arrow or a stone, along +z from where it is: broad at its head, a point at its end.
static func tail(length: float, wide: float, col: Color) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for turn in [Vector3.RIGHT, Vector3.UP]:
		for i in 6:
			var q := []
			for j in [i, i + 1]:
				var f: float = j / 6.0
				for side in [-1.0, 1.0]:
					q.append([turn * side * wide * (1.0 - f) + Vector3(0, 0, f * length), Color(col, col.a * pow(1.0 - f, 1.6))])
			for k in [0, 1, 3, 0, 3, 2]:
				st.set_color(q[k][1])
				st.add_vertex(q[k][0])
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = mat
	m.cast_shadow = SHADOW_CASTING_SETTING_OFF
	return m


func _ready() -> void:
	global_transform = Transform3D.IDENTITY


func _process(dt: float) -> void:
	if not on and _rows.is_empty(): # most of the time
		if _drawn:
			_drawn = false
			_im.clear_surfaces()
		return
	_drawn = true
	for r in _rows:
		r[1] += dt
	while not _rows.is_empty() and _rows[0][1] > fade:
		_rows.pop_front()
	if on and is_instance_valid(_of):
		var x := _of.global_transform
		var tip := x * Vector3(0, to, 0)
		if _rows.is_empty() or tip.distance_to((_rows[-1][0] as Transform3D) * Vector3(0, to, 0)) > 0.03:
			_rows.append([x, 0.0, _rows[-1][2] + tip.distance_to((_rows[-1][0] as Transform3D) * Vector3(0, to, 0)) if _rows else 0.0])
	_im.clear_surfaces()
	var n := _rows.size()
	if n < 2:
		return
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var was: Array = []
	for i in n - 1:
		var steps := clampi(ceili(((_rows[i][0] as Transform3D) * Vector3(0, to, 0)).distance_to((_rows[i + 1][0] as Transform3D) * Vector3(0, to, 0)) / 0.09), 1, 8) # as many as the curve needs
		for k in (steps + 1 if i == n - 2 else steps):
			var f := float(k) / steps
			var x: Transform3D = (_rows[i][0] as Transform3D).interpolate_with(_rows[i + 1][0], f) # round, however few pictures there are
			var row := [x * Vector3(0, from, 0), x * Vector3(0, to, 0), 1.0 - clampf(lerpf(_rows[i][1], _rows[i + 1][1], f) / fade, 0.0, 1.0), lerpf(_rows[i][2], _rows[i + 1][2], f)]
			row[0] = (row[1] as Vector3).lerp(row[0], 0.35 + 0.65 * row[2]) # it narrows as it dies
			if not was.is_empty():
				for v in [[was, 0], [was, 1], [row, 1], [was, 0], [row, 1], [row, 0]]:
					_im.surface_set_color(Color(colour, v[0][2] * strength))
					_im.surface_set_uv(Vector2(v[1], v[0][3]))
					_im.surface_add_vertex(v[0][v[1]])
			was = row
	_im.surface_end()
