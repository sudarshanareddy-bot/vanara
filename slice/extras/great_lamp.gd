extends SliceExtra
## The great lamp of Kishkindha as a thing that stands there (The Lamps of Ayodhya, last part): dark, until a scene lights it
## (fx "extra:<id>:light") or the facts in "lit" hold. {"do": "great_lamp", "id", "at": [x, z], "lit": [facts],
## "opens_view": metres: no tree stands so far on the side of +z (turned by "yaw"), so that one sees over the valley}

const HIGH := 1.15 ## the rim of the bowl: a child reaches it

var _flame: Node3D
var _light: OmniLight3D
var _k := -1.0


func first() -> Dictionary:
	return {"lit": [], "opens_view": 0.0, "yaw": 0.0}


func no_trees(x: float, z: float) -> bool:
	var p := Vector2(x - d.at[0], z - d.at[1]).rotated(deg_to_rad(d.yaw)) # +y: the way he looks
	return p.length() < 7.0 or p.y > 4.0 and p.length() < float(d.opens_view) and absf(p.x) < 9.0 + p.y * 0.9


func sees_over(x: float, z: float) -> bool:
	return d.opens_view > 0.0 and no_trees(x, z)


func begin() -> void:
	position = lv.ground(d.at)
	var m := SliceMason.new()
	m.turned("stone", Vector3(0, -0.4, 0), [[0.92, 0.0], [0.92, 0.50], [0.86, 0.55], [0.0, 0.55]], 16)
	m.turned("bronze", Vector3(0, 0.15, 0), [[0.36, 0.0], [0.38, 0.08], [0.18, 0.18], [0.13, 0.28], [0.18, 0.36], [0.12, 0.44], [0.14, 0.54], [0.34, 0.66], [0.66, 0.80], [0.80, 0.94], [0.82, 1.0], [0.72, 1.0], [0.30, 0.86], [0.0, 0.84]], 18)
	m.put(self)
	lv.world.add_box(Vector2(position.x, position.z), Vector2(0.78, 0.78), 0.0, position.y - 0.5, position.y + 1.15)
	_flame = Node3D.new()
	add_child(_flame)
	_flame.position.y = HIGH + 0.26
	_flame.add_child(SliceFx.fire(1.3, true))
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.64, 0.30)
	_light.omni_range = 26.0
	_light.position.y = HIGH + 1.0
	_light.light_energy = 0.0
	add_child(_light)
	_flame.visible = false


func cue(word: String, _at: Vector3, _scene: SliceScene) -> void:
	if word == "light" and _k < 0.0:
		_k = 0.0
		_flame.visible = true
		lv.audio.play_at("fire", global_position, -4.0) if lv.audio.has_method("play_at") else null


func _process(dt: float) -> void:
	if lv == null or _flame == null:
		return
	if _k < 0.0:
		if not d.lit.is_empty() and lv.story.holds(d.lit):
			cue("light", Vector3.ZERO, null)
		return
	_k = minf(_k + dt / 1.6, 1.0)
	_flame.scale = Vector3.ONE * lerpf(0.12, 1.0, smoothstep(0.0, 1.0, _k))
	_light.light_energy = 4.2 * _k * (0.93 + 0.07 * sin(Time.get_ticks_msec() * 0.011))
