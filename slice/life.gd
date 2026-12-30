class_name SliceLife
extends Node
## Life that comes back to a dead land where water is: a map of the level, one dot a metre, that the ground, the rock,
## the grass and the leaves read (alive() in mood.gdshaderinc). SliceLife.of(lv).wake(at, 4.0) makes a place green;
## it spreads from its middle. `stays` false: the ground drinks it, and it is grey again after a while.

const SPREAD := 3.0 ## metres a second the green runs
const FADES := 7.0 ## seconds until the cursed ground has drunk what does not stay

var lv: SliceLevel
var _img: Image
var _tex: ImageTexture
var _keeps := PackedFloat32Array() ## how alive each metre is for good
var _now := PackedFloat32Array() ## and just now
var _wide := 0
var _deep := 0
var _runs: Array = [] ## {at, r, t, stays, much}
var _dirty := false
var _due := 0.0
static var _known := false


static func declare() -> void:
	if _known:
		return
	_known = true
	var none := Image.create(1, 1, false, Image.FORMAT_R8)
	RenderingServer.global_shader_parameter_add("life_map", RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, ImageTexture.create_from_image(none))
	RenderingServer.global_shader_parameter_add("life_box", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(0, 0, 0, 0))


static func of(level: SliceLevel) -> SliceLife:
	var n: SliceLife = level.get_node_or_null("Life")
	if n == null:
		n = SliceLife.new()
		n.name = "Life"
		n.lv = level
		level.add_child(n)
		n._begin()
	return n


func _begin() -> void:
	_wide = lv.world.wide + 1
	_deep = lv.world.deep + 1
	_keeps.resize(_wide * _deep)
	_now.resize(_wide * _deep)
	_img = Image.create(_wide, _deep, false, Image.FORMAT_R8)
	_tex = ImageTexture.create_from_image(_img)
	RenderingServer.global_shader_parameter_set("life_map", _tex)
	RenderingServer.global_shader_parameter_set("life_box", Vector4(lv.world.x0 - 0.5, lv.world.z0 - 0.5, 1.0 / _wide, 1.0 / _deep))


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("life_box", Vector4(0, 0, 0, 0))


## How alive the land is here, 0 to 1.
func at(x: float, z: float) -> float:
	var i := roundi(x) - lv.world.x0
	var j := roundi(z) - lv.world.z0
	return _now[j * _wide + i] if i >= 0 and j >= 0 and i < _wide and j < _deep else 0.0


## Life runs out from here, r metres far.
func wake(where: Vector3, r: float, stays := true, much := 1.0) -> void:
	_runs.append({"at": Vector2(where.x, where.z), "r": r, "t": 0.0, "stays": stays, "much": much, "soft": randf() * 9.0})


## Along a line, one place after the other.
func wake_line(a: Vector3, b: Vector3, r: float, pace := 8.0) -> void:
	var n := maxi(1, int(a.distance_to(b) / maxf(r * 0.7, 0.5)))
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		_runs.append({"at": Vector2(p.x, p.z), "r": r, "t": -a.distance_to(p) / pace, "stays": true, "much": 1.0, "soft": randf() * 9.0})


func _process(dt: float) -> void:
	if _runs.is_empty() and not _dirty:
		return
	_due -= dt
	for q in _runs:
		q.t += dt
	if _due > 0.0:
		return
	_due = 0.1
	var left: Array = []
	for q in _runs:
		if q.t < 0.0:
			left.append(q)
			continue
		var full: float = q.r / SPREAD
		if q.stays:
			_lay(_keeps, q, minf(q.t * SPREAD, q.r), 1.0)
			if q.t < full + 0.3:
				left.append(q)
		elif q.t < FADES:
			left.append(q)
	_runs = left
	_now = _keeps.duplicate()
	for q in _runs:
		if not q.stays and q.t >= 0.0:
			_lay(_now, q, minf(q.t * SPREAD, q.r), 1.0 - smoothstep(FADES * 0.35, FADES, q.t))
	_dirty = not _runs.is_empty()
	var bytes := PackedByteArray()
	bytes.resize(_now.size())
	for i in _now.size():
		if _now[i] > 0.0:
			bytes[i] = int(_now[i] * 255.0)
	_img.set_data(_wide, _deep, false, Image.FORMAT_R8, bytes)
	_tex.update(_img)


func _lay(on: PackedFloat32Array, q: Dictionary, r: float, k: float) -> void:
	if r <= 0.0 or k <= 0.0:
		return
	var c: Vector2 = q.at - Vector2(lv.world.x0, lv.world.z0)
	for j in range(maxi(int(c.y - r) - 1, 0), mini(int(c.y + r) + 2, _deep)):
		for i in range(maxi(int(c.x - r) - 1, 0), mini(int(c.x + r) + 2, _wide)):
			var v := Vector2(i, j) - c
			var d := v.length() * (1.0 + 0.16 * sin(v.angle() * 3.0 + q.soft) + 0.09 * sin(v.angle() * 7.0 + q.soft * 2.0))
			var a: float = (1.0 - smoothstep(r * 0.55, r, d)) * k * q.much
			if a > on[j * _wide + i]:
				on[j * _wide + i] = a


## For the save.
func memory() -> String:
	var bytes := PackedByteArray()
	bytes.resize(_keeps.size())
	for i in _keeps.size():
		bytes[i] = int(_keeps[i] * 255.0)
	return Marshalls.raw_to_base64(bytes.compress(FileAccess.COMPRESSION_DEFLATE))


func recall(s: String) -> void:
	if s == "":
		return
	var bytes := Marshalls.base64_to_raw(s).decompress(_keeps.size(), FileAccess.COMPRESSION_DEFLATE)
	if bytes.size() == _keeps.size():
		for i in bytes.size():
			_keeps[i] = bytes[i] / 255.0
		_dirty = true
