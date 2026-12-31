extends SliceExtra
## The great lamp of Kishkindha as a thing that stands there (The Lamps of Ayodhya, last part): dark, until a scene lights it
## (fx "extra:<id>:light") or the facts in "lit" hold. {"do": "great_lamp", "id", "at": [x, z], "lit": [facts]}

const HIGH := 1.62 ## the rim of the bowl: a child on the step reaches it

var _flame: Node3D
var _light: OmniLight3D
var _k := -1.0


func first() -> Dictionary:
	return {"lit": []}


func begin() -> void:
	position = lv.ground(d.at)
	var m := SliceMason.new()
	m.turned("stone", Vector3(0, -0.4, 0), [[1.5, 0.0], [1.5, 0.52], [1.42, 0.58], [1.1, 0.58], [1.1, 0.72], [1.02, 0.76], [0.0, 0.76]], 16)
	m.turned("bronze", Vector3(0, 0.34, 0), [[0.40, 0.0], [0.42, 0.10], [0.20, 0.22], [0.13, 0.40], [0.19, 0.50], [0.12, 0.60], [0.14, 0.86], [0.34, 0.98], [0.62, 1.10], [0.74, 1.24], [0.76, 1.29], [0.68, 1.29], [0.30, 1.16], [0.0, 1.14]], 18)
	m.put(self)
	lv.world.add_box(Vector2(position.x, position.z), Vector2(0.78, 0.78), 0.0, position.y - 0.5, position.y + 1.6)
	_flame = Node3D.new()
	add_child(_flame)
	_flame.position.y = HIGH - 0.10
	_flame.add_child(SliceFx.fire(1.15, true))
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
