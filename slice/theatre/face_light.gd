class_name SliceFaceLight
extends OmniLight3D
## A soft light beside the eye of the picture, for the face it looks at. By day
## it only fills the shadows; at dusk and by night, or when the sun stands
## behind him, it is what lets one read his face. Used by scenes and talks.

var lv: SliceLevel
var _want := 0.0


static func on(level: SliceLevel, parent: Node) -> SliceFaceLight:
	var l := SliceFaceLight.new()
	l.lv = level
	l.light_color = Color(1.0, 0.86, 0.7)
	l.light_specular = 0.25
	l.omni_attenuation = 0.9
	l.shadow_enabled = false
	l.light_energy = 0.0
	parent.add_child(l)
	return l


## head: where his face is; big: his height against a man's; eye: where the picture is seen from.
func shine(head: Vector3, big: float, eye: Vector3, dt: float, cut := false) -> void:
	var out := (eye - head) * Vector3(1, 0, 1)
	out = out.normalized() if out.length() > 0.05 else Vector3.BACK
	var side := out.cross(Vector3.UP)
	var at := head + (out * 1.35 + side * 0.75 + Vector3.UP * 0.45) * big
	global_position = at if cut else global_position.lerp(at, 1.0 - exp(-dt * 6.0))
	omni_range = 3.6 * big
	var sun := lv.get_node_or_null("Sun") as DirectionalLight3D
	if sun == null:
		return
	var dark := 1.0 - clampf(sun.light_energy * (0.2126 * sun.light_color.r + 0.7152 * sun.light_color.g + 0.0722 * sun.light_color.b) / 1.5, 0.0, 1.0)
	var behind := clampf(sun.global_basis.z.dot(-out) + 0.2, 0.0, 1.0)
	_want = (0.3 + 0.75 * dark + 0.45 * behind) * sqrt(big)
	light_energy = _want if cut else move_toward(light_energy, _want, dt * 3.0)


func fade(dt: float) -> void:
	light_energy = move_toward(light_energy, 0.0, dt * 3.0)
