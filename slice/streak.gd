class_name SliceStreak
extends MeshInstance3D
## The crescent a heavy weapon leaves in the air. One edge of it is the weapon as
## it is now, the other thins out to where it was a moment ago.
##   var s := SliceStreak.behind(weapon, 0.5, 1.2)    from here to there along its shaft
##   s.on = true                                      while the blow is under way

const FADE := 0.15

var on := false
var colour := Color(1.0, 0.86, 0.66)
var from := 0.0
var to := 1.0
var _of: Node3D
var _rows: Array = [] ## [how the weapon lay, age]
var _im := ImmediateMesh.new()
var _drawn := false

static var _mat: ShaderMaterial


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


func _init() -> void:
	mesh = _im
	top_level = true
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 1000.0
	material_override = paint()


## What every streak is made of: bright at its edge, a breath of light within.
static func paint() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = Shader.new()
		_mat.shader.code = """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix;
void fragment() {
	float k = COLOR.a;
	float across = UV.x;
	// a bright thin edge outside, a breath of it within
	float a = smoothstep(0.80, 0.97, across) * 0.85 + pow(across, 2.5) * 0.30;
	ALBEDO = COLOR.rgb * (1.0 + 0.7 * smoothstep(0.85, 1.0, across));
	ALPHA = a * k * smoothstep(0.0, 0.35, k);
}
"""
	return _mat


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
	while not _rows.is_empty() and _rows[0][1] > FADE:
		_rows.pop_front()
	if on and is_instance_valid(_of):
		var x := _of.global_transform
		var tip := x * Vector3(0, to, 0)
		if _rows.is_empty() or tip.distance_to((_rows[-1][0] as Transform3D) * Vector3(0, to, 0)) > 0.03:
			_rows.append([x, 0.0])
	_im.clear_surfaces()
	var n := _rows.size()
	if n < 2:
		return
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var was: Array = []
	for i in n - 1:
		for k in (9 if i == n - 2 else 8):
			var f := k / 8.0
			var x: Transform3D = (_rows[i][0] as Transform3D).interpolate_with(_rows[i + 1][0], f) # round, however few pictures there are
			var row := [x * Vector3(0, from, 0), x * Vector3(0, to, 0), 1.0 - clampf(lerpf(_rows[i][1], _rows[i + 1][1], f) / FADE, 0.0, 1.0)]
			row[0] = (row[1] as Vector3).lerp(row[0], 0.35 + 0.65 * row[2]) # it narrows as it dies
			if not was.is_empty():
				for v in [[was, 0], [was, 1], [row, 1], [was, 0], [row, 1], [row, 0]]:
					_im.surface_set_color(Color(colour, v[0][2]))
					_im.surface_set_uv(Vector2(v[1], 0))
					_im.surface_add_vertex(v[0][v[1]])
			was = row
	_im.surface_end()
