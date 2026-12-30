class_name SliceBrush
extends RefCounted
## Remembers where bodies went through the plants, so that a plant bends when it
## is touched, stays bent while somebody stands in it, and swings back after.
## The plants read it in slice/brush.gdshaderinc.

const SQUARE := 0.25 ## metres; the same in the shader
const SQUARES := 64
const STIFF := 13.0 ## how quickly a plant gives way; the same in the shader

const NEAR := 7.6 ## metres from him: farther off no plant asks the map (its squares repeat every 16 m)
const WIDE := 0.5 ## metres: a square of what lasts; that map repeats every 32 m
const FAR := 15.0
const RISES := 14.0 ## seconds a flattened plant takes to stand up again; the same in the shader

static var _map := PackedFloat32Array()
static var _img: Image
static var _tex: ImageTexture
static var _held := PackedFloat32Array() ## what lasts: flat until when, how flat, scorched when, which 32 m of land
static var _held_img: Image
static var _held_tex: ImageTexture
var plain := false ## Low: every plant asks one square only
var _now := 100.0
var _dirty := false
var _held_dirty := false
var _mid := Vector3.ZERO


## Before any plant is drawn.
static func prepare() -> void:
	if _tex != null:
		return
	_map.resize(SQUARES * SQUARES * 4)
	_img = Image.create_from_data(SQUARES, SQUARES, false, Image.FORMAT_RGBAF, _map.to_byte_array())
	_tex = ImageTexture.create_from_image(_img)
	RenderingServer.global_shader_parameter_add("brushed", RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, _tex)
	RenderingServer.global_shader_parameter_add("brush_now", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4())
	_held.resize(SQUARES * SQUARES * 4)
	_held_img = Image.create_from_data(SQUARES, SQUARES, false, Image.FORMAT_RGBAF, _held.to_byte_array())
	_held_tex = ImageTexture.create_from_image(_held_img)
	RenderingServer.global_shader_parameter_add("pressed", RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, _held_tex)


func _init() -> void:
	prepare()
	_map.fill(0.0)
	_held.fill(0.0)
	_dirty = true
	_held_dirty = true


## A body stands or passes here. way: which way it goes; wide: its half width.
func touch(at: Vector3, way: Vector3, wide: float, hard := 1.0) -> void:
	var a := Vector2(at.x, at.z)
	if maxf(absf(at.x - _mid.x), absf(at.z - _mid.z)) > NEAR + wide: # it would stir the plants beside him instead
		return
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


## A blow goes through the plants: from "from" to "to" (angles round "at", as atan2(x, z)), out to "reach".
## Every plant in its way is swept along with the stroke, not away from him.
func sweep(at: Vector3, from: float, to: float, reach: float, hard := 1.0) -> void:
	var steps := maxi(2, int(absf(to - from) * reach / 0.3))
	for i in steps + 1:
		var a := lerpf(from, to, float(i) / steps)
		var out := Vector3(sin(a), 0, cos(a))
		var along := Vector3(out.z, 0, -out.x) * signf(to - from)
		for r in [0.45, 0.75, 1.0]:
			if reach * r > 0.5:
				touch(at + out * reach * r, along * 6.0, 0.3, hard)


## Something heavy lies or fell here: the plants under it are pressed flat for "secs", then rise slowly.
func press(at: Vector3, wide: float, hard := 1.0, secs := 0.0) -> void:
	for i in _squares(at, wide):
		_held[i] = maxf(_held[i], _now + secs)
		_held[i + 1] = maxf(_held[i + 1] if _now - _held[i] < RISES else 0.0, hard)


## Fire went over this ground: what grows here is black for a while.
func scorch(at: Vector3, wide: float) -> void:
	for i in _squares(at, wide):
		_held[i + 2] = _now


func _squares(at: Vector3, wide: float) -> Array:
	var out := []
	if maxf(absf(at.x - _mid.x), absf(at.z - _mid.z)) > FAR + wide:
		return out
	var a := Vector2(at.x, at.z)
	var least := Vector2i(((a - Vector2(wide, wide)) / WIDE).floor())
	var most := Vector2i(((a + Vector2(wide, wide)) / WIDE).floor())
	for z in range(least.y, most.y + 1):
		for x in range(least.x, most.x + 1):
			if ((Vector2(x, z) + Vector2(0.5, 0.5)) * WIDE - a).length() > maxf(wide, WIDE * 0.5):
				continue
			var i := ((z & (SQUARES - 1)) * SQUARES + (x & (SQUARES - 1))) * 4
			var land := float(posmod((x >> 6) * 7 + (z >> 6) * 13, 61) + 1)
			if _held[i + 3] != land: # a mark left when he was somewhere else
				_held[i] = 0.0
				_held[i + 1] = 0.0
				_held[i + 2] = 0.0
				_held[i + 3] = land
			out.append(i)
			_held_dirty = true
	return out


## Once a frame, after the touches. middle: where he is.
func tick(dt: float, middle: Vector3) -> void:
	_mid = middle
	if _held_dirty:
		_held_dirty = false
		_held_img.set_data(SQUARES, SQUARES, false, Image.FORMAT_RGBAF, _held.to_byte_array())
		_held_tex.update(_held_img)
	if _dirty:
		_dirty = false
		_img.set_data(SQUARES, SQUARES, false, Image.FORMAT_RGBAF, _map.to_byte_array())
		_tex.update(_img)
	RenderingServer.global_shader_parameter_set("brush_now", Vector4(middle.x, middle.z, _now, 1.0 if plain else 0.0))
	_now += dt
