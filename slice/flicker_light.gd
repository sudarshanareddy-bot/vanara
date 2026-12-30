class_name FlickerLight
extends OmniLight3D
## A warm point light that flickers like a real flame. At night fires are the
## light of the world: they shine farther, and the nearest few throw soft
## shadows that move with the flame (weather.gd chooses which, level.gd how fine).

static var deep := 0.0 ## 1 in a cave: fires count for more where no sky helps (weather.gd)
static var night := 0.0 ## 0 by day, 1 in the dark of night (weather.gd)
static var sway := 1.0 ## how far the heart of the flame wanders, which is what moves the shadows; 0 on Low
static var soft := 0.0 ## how wide the flame is for its shadows: wider = softer edges far from the foot (High)
static var cube := false ## shadows drawn on six sides (finer, High) or on two (cheaper)
var base_energy := 2.0
var shade := false ## this fire is one of the nearest: it may throw shadows
var by_day := false ## it threw shadows before anybody chose: it may by day as well
var _t := 0.0
var _seed := 0.0
var _off := Vector3.ZERO
var _grown := 1.0
var _hue := Color.WHITE
var _tint := -1.0
const GOLD := Color(1.0, 0.60, 0.25) ## firelight in the dark: orange-gold, not red


func _ready() -> void:
	add_to_group("firelight") # whoever stands in it is seen at night
	_seed = randf() * 100.0
	light_energy = base_energy
	_hue = light_color
	by_day = shadow_enabled
	shade = shadow_enabled
	shadow_opacity = 1.0 if shade else 0.0
	shadow_blur = 2.0
	shadow_bias = 0.2
	shadow_normal_bias = 2.0
	distance_fade_enabled = true # a fire far behind the hills costs nothing
	distance_fade_begin = 70.0
	distance_fade_length = 15.0


func _process(dt: float) -> void:
	_t += dt
	var f := sin(_t * 9.0 + _seed) * 0.08 + sin(_t * 23.0 + _seed * 2.0) * 0.06 + sin(_t * 3.1 + _seed) * 0.1
	light_energy = base_energy * (0.88 + f) * (1.0 + 0.7 * deep) * (1.0 + 1.3 * night)
	# it reaches farther in the dark and falls off more slowly; whoever set the range after us is not undone
	var grow := 1.0 + 0.85 * night
	if absf(grow - _grown) > 0.01:
		omni_range = omni_range / _grown * grow
		_grown = grow
	if absf(night - _tint) > 0.02:
		_tint = night
		light_color = _hue.lerp(GOLD, 0.7 * night) if _hue.r > _hue.b else _hue # cold lights (a sorcerer's) keep their colour
	# shadows come and go softly, never with a jump
	shadow_opacity = move_toward(shadow_opacity, 1.0 if shade else 0.0, dt * 1.6)
	var on := shadow_opacity > 0.02
	if on != shadow_enabled:
		shadow_enabled = on
	if not on:
		if _off != Vector3.ZERO:
			position -= _off
			_off = Vector3.ZERO
		return
	if light_size != soft:
		light_size = soft
	var mode := OmniLight3D.SHADOW_CUBE if cube else OmniLight3D.SHADOW_DUAL_PARABOLOID
	if omni_shadow_mode != mode:
		omni_shadow_mode = mode
	# the flame leans and leaps: its light moves a hand's breadth, and every shadow with it
	var reach := clampf(omni_range * 0.012, 0.03, 0.14) * sway
	var off := Vector3(sin(_t * 6.3 + _seed) + 0.5 * sin(_t * 14.1 + _seed * 3.0), 0.6 * sin(_t * 8.7 + _seed * 1.7), sin(_t * 5.1 + _seed * 2.3) + 0.5 * sin(_t * 12.4 + _seed)) * reach
	position += off - _off
	_off = off
