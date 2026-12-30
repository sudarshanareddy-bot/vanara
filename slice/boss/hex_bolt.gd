class_name SliceHexBolt
extends Node3D
## A sorcerer's bolt: a knot of cold fire with a torn tail. Whoever made it moves it.

var tint := SliceDread.HEX
var lv: SliceLevel
var _was := Vector3.INF
var _t := 0.0


func _ready() -> void:
	var l := OmniLight3D.new()
	l.light_color = tint.clamp()
	l.light_energy = 2.5
	l.omni_range = 4.0
	add_child(l)


func _process(dt: float) -> void:
	var at := global_position
	if lv == null or _was == Vector3.INF or dt <= 0.0:
		_was = at
		return
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.022
	var way := (_was - at).normalized() if at.distance_to(_was) > 0.001 else Vector3.UP
	_was = at
	var b := SliceBits.of(lv)
	b.throw("flame", 2, at, {"dir": way, "spread": 10.0, "speed": [0.4, 1.6], "round": 0.05, "fall": 0.0, "drag": 1.0, "life": [0.14, 0.30], "size": [0.30, 0.46], "colours": [tint, tint * 0.8]})
	b.throw("glow", 1, at, {"dir": way, "spread": 40.0, "speed": [0.4, 1.8], "round": 0.1, "fall": 0.5, "drag": 1.5, "life": [0.3, 0.7], "size": [0.02, 0.04], "colours": [tint * 1.5]})


## It breaks on somebody or something.
static func breaks(level: SliceLevel, at: Vector3, tint_ := SliceDread.HEX) -> void:
	var b := SliceBits.of(level)
	b.throw("flame", 7, at, {"spread": 180.0, "speed": [1.5, 3.6], "round": 0.1, "fall": -0.6, "drag": 4.0, "life": [0.18, 0.36], "size": [0.24, 0.44], "colours": [tint_]})
	b.throw("glow", 14, at, {"spread": 180.0, "speed": [1.5, 5.0], "fall": 3.0, "drag": 1.6, "life": [0.3, 0.8], "size": [0.025, 0.05], "long": 0.8, "colours": [tint_ * 1.5]})
	b.throw("puff", 5, at, {"spread": 90.0, "speed": [0.4, 1.4], "round": 0.2, "fall": -0.8, "drag": 2.0, "life": [0.5, 1.0], "size": [0.2, 0.4], "colours": [Color(0.16, 0.07, 0.22), Color(0.10, 0.05, 0.13)], "thick": 0.7})
	SliceWonder.light(level, at, tint_.clamp(), 3.5, 5.0, 0.35, 0.03)
