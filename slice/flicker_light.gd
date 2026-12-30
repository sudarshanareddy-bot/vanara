class_name FlickerLight
extends OmniLight3D
## A warm point light that flickers like a real flame.

static var deep := 0.0 ## 1 in a cave: fires count for more where no sky helps (weather.gd)
var base_energy := 2.0
var _t := 0.0
var _seed := 0.0


func _ready() -> void:
	add_to_group("firelight") # whoever stands in it is seen at night
	_seed = randf() * 100.0
	light_energy = base_energy


func _process(dt: float) -> void:
	_t += dt
	var f := sin(_t * 9.0 + _seed) * 0.08 + sin(_t * 23.0 + _seed * 2.0) * 0.06 + sin(_t * 3.1 + _seed) * 0.1
	light_energy = base_energy * (0.88 + f) * (1.0 + 0.7 * deep)
