class_name SliceBrush
extends RefCounted
## Remembers where bodies went through the plants, so that a plant bends when it
## is touched, stays bent while somebody stands in it, and swings back after.
## The plants read it in slice/brush.gdshaderinc.

const SQUARE := 0.25 ## metres; the same in the shader
const SQUARES := 64
const STIFF := 13.0 ## how quickly a plant gives way; the same in the shader

static var _map := PackedFloat32Array()
static var _img: Image
static var _tex: ImageTexture
var _now := 100.0
var _dirty := false


## Before any plant is drawn.
static func prepare() -> void:
	if _tex != null:
		return
	_map.resize(SQUARES * SQUARES * 4)
	_img = Image.create_from_data(SQUARES, SQUARES, false, Image.FORMAT_RGBAF, _map.to_byte_array())
	_tex = ImageTexture.create_from_image(_img)
	RenderingServer.global_shader_parameter_add("brushed", RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, _tex)
	RenderingServer.global_shader_parameter_add("brush_now", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4())


func _init() -> void:
	prepare()
	_map.fill(0.0)
	_dirty = true


## A body stands or passes here. way: which way it goes; wide: its half width.
func touch(at: Vector3, way: Vector3, wide: float, hard := 1.0) -> void:
	var a := Vector2(at.x, at.z)
	var least := Vector2i(((a - Vector2(wide, wide)) / SQUARE).floor())
	var most := Vector2i(((a + Vector2(wide, wide)) / SQUARE).floor())
	for z in range(least.y, most.y + 1):
		for x in range(least.x, most.x + 1):
			var off := (Vector2(x, z) + Vector2(0.5, 0.5)) * SQUARE - a
			if off.length() > wide:
				continue
			var i := ((z & (SQUARES - 1)) * SQUARES + (x & (SQUARES - 1))) * 4
			var ago := _now - _map[i]
			if ago > 0.12 or _map[i + 3] <= 0.0: # touched afresh: from as far as it leans now
				var left := 0.0
				if ago < 2.6 and _map[i + 3] > 0.0:
					left = clampf((1.0 - exp(-(_map[i] - _map[i + 1]) * STIFF)) * exp(-ago * 2.6) * cos(ago * 8.25), 0.0, 0.9)
				_map[i + 1] = _now + log(1.0 - left) / STIFF
				_map[i + 2] = atan2(way.x, way.z) if way.length_squared() > 0.04 else atan2(off.x, off.y)
			_map[i] = _now
			_map[i + 3] = hard
			_dirty = true


## Once a frame, after the touches. middle: where he is.
func tick(dt: float, middle: Vector3) -> void:
	if _dirty:
		_dirty = false
		_img.set_data(SQUARES, SQUARES, false, Image.FORMAT_RGBAF, _map.to_byte_array())
		_tex.update(_img)
	RenderingServer.global_shader_parameter_set("brush_now", Vector4(middle.x, middle.z, _now, 0))
	_now += dt
