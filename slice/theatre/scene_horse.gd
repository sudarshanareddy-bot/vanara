class_name SliceSceneHorse
extends Node3D
## A horse in a scene (look "horse"): its stride keeps time with the way it is moved. Somebody rides it when he is given the same way, 1.15 m up.

var _was := Vector3.INF
var _gait := 0.0
var _beat := 0.0
var _horse: Node3D


func _init() -> void:
	_horse = SliceLord._horse()
	add_child(_horse)
	var looks: Array = _horse.get_meta("looks")
	(looks[0] as ShaderMaterial).set_shader_parameter("tint", Color(1.25, 1.2, 1.12)) # white
	(looks[1] as ShaderMaterial).set_shader_parameter("tint", Color(0.85, 0.8, 0.74))


func _process(dt: float) -> void:
	if _was == Vector3.INF:
		_was = global_position
	var pace := Vector2(global_position.x - _was.x, global_position.z - _was.z).length() / maxf(dt, 0.001)
	_was = global_position
	_gait = move_toward(_gait, clampf(pace / 5.0, 0.0, 1.0), dt * 3.0)
	_beat = fposmod(_beat + dt * clampf(pace / 5.2, 0.9 * signf(_gait), 2.6), 1.0)
	for s in _horse.get_meta("looks"):
		(s as ShaderMaterial).set_shader_parameter("beat", _beat)
		(s as ShaderMaterial).set_shader_parameter("gait", _gait)
	_horse.position.y = (0.05 + 0.09 * sin(TAU * _beat)) * _gait
