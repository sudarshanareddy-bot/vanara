class_name SliceIndiaView
extends Control
## One painted picture of the chapter map (india.gd) and all that lives in it: moving
## water, ashen or green land, fires, walking rakshasas, Kumbhakarna, the cave, birds,
## and the sky with its clouds. Land and sky are shaders (india_land, india_sky).

const FIGURES := "res://slice/assets/ui/maps/figures.png" ## tools/india_map/figures.gd
const STAMPS := "res://slice/assets/ui/map_stamps.png"
const CELL := 160.0
## One step of the patterns in each picture, in degrees; figures are measured by it.
const UNIT := {"india": 1.7, "south": 1.0, "kishkindha": 0.0092, "bridge": 0.125}
## Where rakshasas walk while a chapter is not freed: which kind, longitude, latitude.
const WALKERS := {
	"kishkindha": {1: [[0, 76.5035, 15.3575], [1, 76.4865, 15.3600], [2, 76.4960, 15.3475]], 2: [[0, 76.4570, 15.3300], [2, 76.4740, 15.3265]],
		3: [[1, 76.4995, 15.3310], [0, 76.4860, 15.3225]], 4: [[2, 76.4680, 15.3560], [0, 76.4840, 15.3575]]},
	"south": {4: [[0, 75.6, 15.6], [1, 77.4, 15.0]], 5: [[2, 77.0, 12.55], [0, 78.6, 12.2], [1, 77.5, 11.2]], 6: [[0, 77.55, 9.75], [1, 78.15, 9.9]], 7: [[2, 77.45, 8.75]],
		9: [[0, 80.25, 7.45], [2, 81.25, 7.75], [1, 80.35, 7.1]], 10: [[2, 80.45, 8.7], [0, 81.05, 8.35]]},
	"bridge": {9: [[0, 80.02, 8.93], [2, 80.25, 8.86], [1, 80.12, 9.05]]}}
const FIRES := {
	"kishkindha": {1: [[76.5015, 15.3625], [76.4870, 15.3540], [76.5045, 15.3530], [76.4905, 15.3650], [76.5000, 15.3490]]},
	"south": {9: [[80.5, 7.55], [80.95, 7.35], [80.35, 8.05], [81.2, 8.1], [80.25, 6.85], [80.1, 7.5]]},
	"bridge": {9: [[80.08, 8.86], [80.33, 8.95], [80.2, 9.08]]}, "india": {9: [[80.7, 7.6]]}}
const EYES := {"south": {5: [[78.1, 12.6], [76.9, 11.6]], 6: [[77.9, 9.9], [78.4, 10.5]], 7: [[77.2, 8.6]], 8: [[79.0, 9.9]], 9: [[80.3, 7.3], [81.2, 7.4], [80.6, 6.5]], 10: [[80.4, 8.9], [81.1, 8.5]]},
	"kishkindha": {2: [[76.4620, 15.3370]], 3: [[76.4950, 15.3330]], 4: [[76.4700, 15.3570]]}, "bridge": {8: [[79.55, 9.3]], 9: [[80.1, 9.0], [80.3, 8.85]]},
	"india": {9: [[81.6, 7.0]], 5: [[78.6, 11.8]]}}

var picture := ""
var map: SliceIndia
var cam := Rect2(0, 0, 1, 1)
var ink_time := 0.0
var _tex: Texture2D
var _life := Control.new()
var _glow := Control.new()
var _sky := ColorRect.new()
var _land := ShaderMaterial.new()
var _air := ShaderMaterial.new()
var _figures: Texture2D
var _stamps: Texture2D
var _px := 100.0 ## how many dots one step has on the screen now

static var _noise: NoiseTexture2D
static var _soft: GradientTexture2D


static func noise() -> NoiseTexture2D:
	if _noise == null:
		var f := FastNoiseLite.new()
		f.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		f.frequency = 0.011
		f.fractal_octaves = 4
		_noise = NoiseTexture2D.new() # made in the background
		_noise.width = 512
		_noise.height = 512
		_noise.seamless = true
		_noise.generate_mipmaps = true
		_noise.noise = f
		_soft = GradientTexture2D.new()
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(0.5, 0.5)
		_soft.fill_to = Vector2(1.0, 0.5)
		_soft.gradient = Gradient.new()
		_soft.gradient.set_color(0, Color.WHITE)
		_soft.gradient.set_color(1, Color(1, 1, 1, 0))
	return _noise


func _init(picture_: String, map_: SliceIndia) -> void:
	picture = picture_
	map = map_
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	modulate.a = 0.0
	_land.shader = load("res://slice/ui/india_land.gdshader")
	_air.shader = load("res://slice/ui/india_sky.gdshader")
	var g := SliceIndia.ground(picture)
	_land.set_shader_parameter("ground", Vector4(g.position.x, g.position.y, g.size.x, g.size.y))
	_air.set_shader_parameter("south", 0.0 if picture == "kishkindha" else 1.0)
	_air.set_shader_parameter("north_rim", SliceIndia.deg(14.3))
	for m: ShaderMaterial in [_land, _air]:
		m.set_shader_parameter("noise", noise())
		m.set_shader_parameter("unit", UNIT[picture])
	material = _land
	for c: Control in [_life, _glow, _sky]:
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
	_life.draw.connect(_draw_life)
	_glow.draw.connect(_draw_glow)
	var light := CanvasItemMaterial.new()
	light.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = light
	_sky.material = _air
	_figures = load(FIGURES)
	_stamps = load(STAMPS)


func _path() -> String:
	return "res://slice/assets/ui/maps/%s.jpg" % picture


func _ready() -> void:
	ResourceLoader.load_threaded_request(_path()) # large: read in the background


func _exit_tree() -> void: # what was asked for must be fetched
	if _tex == null:
		ResourceLoader.load_threaded_get(_path())


func put(lon: float, lat: float) -> Vector2:
	return (Vector2(lon, SliceIndia.deg(lat)) - cam.position) / cam.size * size


func _process(_dt: float) -> void:
	if _tex == null and ResourceLoader.load_threaded_get_status(_path()) == ResourceLoader.THREAD_LOAD_LOADED:
		_tex = ResourceLoader.load_threaded_get(_path())
	visible = modulate.a > 0.0 # what is not seen costs nothing
	if not visible or size.x < 10.0:
		return
	_px = UNIT[picture] / cam.size.x * size.x
	var way := PackedVector4Array()
	var state := PackedVector4Array()
	for i in 11:
		way.append(_way(i + 1))
		state.append(Vector4(_reach(i + 1), map.open[i], map.freed[i] if i != 3 or picture == "kishkindha" else map.freed_city(), 0))
	for m: ShaderMaterial in [_land, _air]:
		m.set_shader_parameter("clock", map.time)
		m.set_shader_parameter("way", way)
		m.set_shader_parameter("state", state)
	_air.set_shader_parameter("cam", Vector4(cam.position.x, cam.position.y, cam.size.x, cam.size.y))
	_air.set_shader_parameter("dots", size)
	if map.reached >= 11:
		_air.set_shader_parameter("south", 0.0)
	var wet: Array = SliceChapters.ALL[2].at
	_air.set_shader_parameter("rain", Vector4(wet[0], SliceIndia.deg(wet[1]), 0.0125, (1.0 - 0.45 * map.freed[2]) * map.open[2]) if picture == "kishkindha" else Vector4(0, 0, 1, 0))
	var c: Array = SliceChapters.ALL[maxi(map.chapter, 1) - 1].at
	_air.set_shader_parameter("calm", Vector3(c[0], SliceIndia.deg(c[1]), UNIT[picture] * 1.5))
	_air.set_shader_parameter("fires", Vector4(80.7, SliceIndia.deg(7.6), 1.3, 1.0 - map.freed[10]))
	queue_redraw()
	_life.queue_redraw()
	_glow.queue_redraw()


## How far a chapter's land reaches, in degrees. 0: it has none in this picture.
func _reach(n: int) -> float:
	match picture:
		"kishkindha": return 0.0145 if n <= 4 else 0.0
		"bridge": return 0.0 if n < 7 else 0.42 if n == 8 else 0.55
	return 0.0 if n < 4 or n == 11 else 2.0 if n == 4 else 1.05 if n in [9, 10, 6, 7] else 1.35


## The road to a chapter, as from and to: along it the dark clouds have parted.
func _way(n: int) -> Vector4:
	var b: Array = SliceChapters.ALL[n - 1].at
	var a: Array = SliceChapters.ALL[n - 2].at if n > 4 and n < 11 else b
	if picture == "bridge" and n >= 9: # Lanka's near shore
		return Vector4(80.0, SliceIndia.deg(8.95), 80.45, SliceIndia.deg(8.9))
	return Vector4(a[0], SliceIndia.deg(a[1]), b[0], SliceIndia.deg(b[1]))


func _draw() -> void:
	if _tex == null:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.17, 0.36, 0.42))
		return
	var g := SliceIndia.ground(picture)
	draw_texture_rect(_tex, Rect2((g.position - cam.position) / cam.size * size, g.size / cam.size * size), false)


# ------------------------------------------------------------------ what lives in it
func _seen(p: Vector2, by := 160.0) -> bool:
	return Rect2(Vector2.ZERO, size).grow(by).has_point(p)


func _stamp(ci: Control, name_: String, foot: Vector2, wide: float, tint := Color.WHITE) -> void:
	var i := SlicePainting.STAMPS.find(name_)
	ci.draw_texture_rect_region(_stamps, Rect2(foot - Vector2(wide * 0.5, wide * 0.94), Vector2(wide, wide)), Rect2(i % 8 * 192.0, i / 8 * 192.0, 192, 192), tint)


func _puff(ci: Control, at: Vector2, r: float, col: Color) -> void:
	ci.draw_texture_rect(_soft, Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), false, col)


## How much a chapter still belongs to the rakshasas, 0 to 1.
func _held(n: int) -> float:
	return 1.0 - (map.freed_city() if n == 4 and picture != "kishkindha" else map.freed[n - 1])


func _draw_life() -> void:
	if _px < 6.0:
		return
	if picture == "south":
		_dead_wood()
		_falls()
		_cave(_life)
		_giant()
	if picture == "bridge":
		_whirlpool()
	for n: int in FIRES.get(picture, {}):
		var k: float = _held(11 if n == 9 else n) # Lanka burns until the war is over
		for i in FIRES[picture][n].size():
			if k > float(i) / FIRES[picture][n].size():
				var q: Array = FIRES[picture][n][i]
				_fire(put(q[0], q[1]), _px * (0.20 if picture != "india" else 0.5), i * 1.7)
	for n: int in WALKERS.get(picture, {}):
		var list: Array = WALKERS[picture][n]
		for i in list.size():
			if _held(n) > float(i) / list.size():
				_walker(list[i], n * 3.1 + i * 2.3)
	for i in 11: # birds come back over free land
		if map.freed[i] > 0.6 and _reach(i + 1) > 0.0:
			var a: Array = SliceChapters.ALL[i].at
			_birds(put(a[0], a[1]), i)
	if picture == "south":
		_birds(put(77.9, 7.5), 20)
		_birds(put(82.6, 9.9), 21)
	if picture == "bridge":
		_birds(put(79.2, 8.95), 22)
	if picture == "kishkindha":
		_wind()


func _walker(w: Array, seed_: float) -> void:
	var t := map.time * 0.22 + seed_
	var p := put(w[1], w[2]) + Vector2(sin(t) * 0.34, sin(t * 0.63 + seed_) * 0.07) * _px
	if not _seen(p):
		return
	var pace := cos(t)
	var frame := int(map.time * [7.0, 8.0, 6.0][w[0]] * clampf(absf(pace) * 1.6, 0.25, 1.0) + seed_) % 8
	var s: float = _px * [0.44, 0.42, 0.56][w[0]]
	_puff(_life, p, s * 0.26, Color(0, 0, 0, 0.42))
	_life.draw_set_transform(p, 0.0, Vector2(signf(pace) if pace != 0.0 else 1.0, 1.0))
	_figure(Rect2(frame * CELL, w[0] * CELL, CELL, CELL), Rect2(-s * 0.5, -s * 0.90, s, s))
	_life.draw_set_transform(Vector2.ZERO)


## With an ink line round it, like the rest of the painting.
func _figure(from: Rect2, to: Rect2, tint := Color.WHITE) -> void:
	var d := clampf(to.size.y * 0.012, 0.7, 2.2)
	for o in [Vector2(d, 0), Vector2(-d, 0), Vector2(0, d), Vector2(0, -d)]:
		_life.draw_texture_rect_region(_figures, Rect2(to.position + o, to.size), from, Color(0.10, 0.05, 0.05, 0.85))
	_life.draw_texture_rect_region(_figures, to, from, tint)


## Kumbhakarna sleeps in Lanka until his chapter comes; then he stands up.
func _giant() -> void:
	if map.freed[9] >= 1.0:
		return
	var p := put(80.85, 6.72)
	var s := _px * 1.45
	if not _seen(p, s):
		return
	if map.reached >= 10:
		var f := int(map.time * 4.0) % 8
		_puff(_life, p, s * 0.4, Color(0, 0, 0, 0.45))
		_figure(Rect2(f * CELL, 3 * CELL, CELL, CELL), Rect2(p + Vector2(-s * 0.6, -s * 1.1), Vector2(s, s) * 1.2))
		return
	var breath := sin(map.time * 1.1)
	_puff(_life, p + Vector2(0, s * 0.05), s * 0.55, Color(0, 0, 0, 0.40))
	_life.draw_set_transform(p, 0.0, Vector2(1.0, 1.0 + 0.030 * breath))
	_figure(Rect2(0, 4 * CELL, CELL * 4, CELL * 2), Rect2(-s * 0.6, -s * 0.34, s * 1.2, s * 0.6))
	_life.draw_set_transform(Vector2.ZERO)
	for i in 3: # his breath blows the dust away
		var k := fposmod(map.time * 0.175 + i * 0.12, 1.0)
		if k < 0.6:
			_puff(_life, p + Vector2(-s * (0.42 + k * 0.5), -s * (0.10 + k * 0.10)), s * (0.05 + k * 0.13), Color(0.93, 0.88, 0.76, 0.55 * (1.0 - k / 0.6)))


func _fire(p: Vector2, h: float, seed_: float) -> void:
	if not _seen(p):
		return
	var t := map.time + seed_
	for i in 7: # smoke
		var k := fposmod(t * 0.16 + i / 7.0, 1.0)
		_puff(_life, p + Vector2(k * h * 1.3 + sin(t + i) * h * 0.12, -h * (0.7 + k * 3.4)), h * (0.22 + k * 0.75), Color(0.13, 0.10, 0.11, 0.42 * (1.0 - k) * minf(1.0, k * 5.0)))
	for part in [[1.0, 0.62, Color(0.72, 0.13, 0.05)], [0.76, 0.46, Color(0.94, 0.42, 0.08)], [0.46, 0.28, Color(1.0, 0.84, 0.32)]]:
		for j in [-1, 1, 0]:
			var beat: float = 0.84 + 0.16 * sin(t * (7.0 + j) + j * 2.0)
			var long: float = h * part[0] * beat * (1.0 if j == 0 else 0.66)
			_life.draw_colored_polygon(SliceUi.petal(p + Vector2(j * h * 0.17 * part[0], 0), long, h * part[1] * (1.0 if j == 0 else 0.7), j * 0.22 + 0.10 * sin(t * 5.0 + j)), part[2])


func _birds(at: Vector2, seed_: int) -> void:
	for i in 4:
		var a := map.time * (0.20 + 0.02 * i) + seed_ * 1.9 + i * 0.42
		var p := at + Vector2(cos(a) * (0.95 + 0.1 * i), sin(a) * 0.42 - 0.35) * _px
		if not _seen(p, 20.0):
			continue
		var s := clampf(_px * 0.055, 4.0, 11.0)
		var flap := sin(map.time * 7.0 + i * 1.3 + seed_) * 0.7
		var way := Vector2(-sin(a), cos(a) * 0.45).normalized() * s * 0.35
		for q in [[Vector2(0, 5), Color(0, 0, 0, 0.18)], [Vector2.ZERO, Color(0.99, 0.97, 0.90)]]:
			_life.draw_polyline(PackedVector2Array([p + q[0] + Vector2(-s, -flap * s * 0.6) - way, p + q[0] + Vector2(-s * 0.4, -s * 0.28), p + q[0], p + q[0] + Vector2(s * 0.4, -s * 0.28), p + q[0] + Vector2(s, -flap * s * 0.6) - way]), q[1], 2.2, true)


## The Wind's hill: long white strokes that curl.
func _wind() -> void:
	var c: Array = SliceChapters.ALL[3].at
	for i in 5:
		var k := fposmod(map.time * 0.13 + i * 0.21, 1.0)
		var line := PackedVector2Array()
		var from := put(c[0], c[1]) + Vector2(-1.7 + 2.6 * k, -0.75 + 0.36 * i) * _px
		for j in 22:
			var u := j / 21.0
			var curl := maxf(0.0, u - 0.62) * 13.0
			line.append(from + Vector2(u * 0.9 - (0.16 * (1.0 - cos(curl)) if curl > 0.0 else 0.0), sin(u * 4.0 + i) * 0.05 - 0.12 * sin(curl) * float(curl > 0.0)) * _px)
		_life.draw_polyline(line, Color(1, 1, 1, 0.62 * sin(k * PI) * map.open[3]), 2.4, true)


## The forest of the curse: bare trees, until he has brought the water back.
func _dead_wood() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var c: Array = SliceChapters.ALL[4].at
	var all := []
	for i in 16:
		var a := rng.randf() * TAU
		all.append([c[1] + sin(a) * rng.randf_range(0.42, 1.05), c[0] + cos(a) * rng.randf_range(0.5, 1.2), rng.randf()])
	all.sort_custom(func(a, b): return a[0] > b[0])
	for q in all:
		_stamp(_life, "dead" if q[2] >= map.freed[4] else "tree", put(q[1], q[0]), _px * 0.36)


func _falls() -> void:
	var p := put(77.22, 12.02)
	var s := _px
	_stamp(_life, "hill", p + Vector2(-0.20, 0.02) * s, s * 0.55)
	_stamp(_life, "hill", p + Vector2(0.20, 0.02) * s, s * 0.55)
	_life.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.10, -0.30) * s, p + Vector2(0.10, -0.30) * s, p + Vector2(0.13, 0.04) * s, p + Vector2(-0.13, 0.04) * s]), Color(0.36, 0.60, 0.66))
	for i in 9:
		var x := (i - 4) * 0.026
		for j in 2:
			var k := fposmod(map.time * (0.75 + 0.11 * (i % 3)) + i * 0.37 + j * 0.5, 1.0)
			_life.draw_line(p + Vector2(x, -0.30 + 0.27 * k) * s, p + Vector2(x * 1.15, -0.30 + minf(0.34, 0.27 * k + 0.10)) * s, Color(0.95, 0.99, 1.0, 0.85), maxf(1.0, s * 0.012), true)
	for i in 6:
		var k := fposmod(map.time * 0.35 + i / 6.0, 1.0)
		_puff(_life, p + Vector2(sin(i * 2.4) * 0.17, 0.04 - 0.16 * k) * s, s * (0.06 + 0.10 * k), Color(1, 1, 1, 0.55 * (1.0 - k)))


const CAVE := [78.02, 9.02]


func _cave(ci: Control) -> void:
	var p := put(CAVE[0], CAVE[1])
	var s := _px
	_stamp(ci, "mountain", p, s * 0.95)
	for part in [[0.30, 0.42, Color(0.17, 0.09, 0.09)], [0.25, 0.37, Color(0.42, 0.20, 0.05)], [0.17, 0.27, Color(0.93, 0.62, 0.16)], [0.09, 0.16, Color(1.0, 0.93, 0.62)]]:
		var arch := PackedVector2Array()
		for i in 15:
			var a := PI * i / 14.0
			arch.append(p + Vector2(-cos(a) * part[0] * 0.5, -0.06 - pow(maxf(sin(a), 0.0), 0.75) * part[1] * 0.85) * s)
		ci.draw_colored_polygon(arch, part[2])


func _whirlpool() -> void:
	var p := put(79.86, 9.30)
	for i in 5:
		var line := PackedVector2Array()
		for j in 26:
			var u := j / 25.0
			var a := -map.time * 0.9 + i * TAU / 5.0 + u * 3.6
			line.append(p + Vector2(cos(a), sin(a) * 0.5) * _px * lerpf(0.95, 0.06, u))
		_life.draw_polyline(line, Color(0.90, 0.98, 0.95, 0.55), 2.6, true)
	_puff(_life, p, _px * 0.3, Color(0.02, 0.08, 0.13, 0.8))


# ------------------------------------------------------------------ light
func _draw_glow() -> void:
	if _px < 6.0:
		return
	for n: int in FIRES.get(picture, {}):
		var k: float = _held(11 if n == 9 else n)
		for i in FIRES[picture][n].size():
			if k > float(i) / FIRES[picture][n].size():
				var q: Array = FIRES[picture][n][i]
				var p := put(q[0], q[1])
				if not _seen(p):
					continue
				_puff(_glow, p - Vector2(0, _px * 0.08), _px * (0.52 + 0.04 * sin(map.time * 9.0 + i * 2.0)), Color(1.0, 0.38, 0.08, 0.42))
				for j in 5:
					var u := fposmod(map.time * 0.4 + j * 0.2 + i * 0.13, 1.0)
					_glow.draw_circle(p + Vector2(sin(j * 5.0 + u * 5.0) * 0.14, -0.1 - u * 0.75) * _px, 1.8, Color(1.0, 0.6, 0.2, 1.0 - u))
	if picture == "south":
		var p := put(CAVE[0], CAVE[1]) - Vector2(0, _px * 0.16)
		var beat := 0.5 + 0.12 * sin(map.time * 1.6)
		_puff(_glow, p, _px * 0.75, Color(1.0, 0.66, 0.18, beat))
		for i in 9: # light falls out of it
			var a := PI * (0.12 + 0.76 * i / 8.0) + 0.05 * sin(map.time * 0.7 + i)
			var far := _px * (0.75 + 0.18 * sin(map.time * 1.1 + i * 1.7))
			_glow.draw_polygon(PackedVector2Array([p, p + Vector2.from_angle(a - 0.05) * far, p + Vector2.from_angle(a + 0.05) * far]), PackedColorArray([Color(1, 0.75, 0.3, 0.34), Color(1, 0.75, 0.3, 0), Color(1, 0.75, 0.3, 0)]))
		for i in 8:
			var u := fposmod(map.time * 0.22 + i / 8.0, 1.0)
			_glow.draw_circle(p + Vector2(sin(i * 4.1 + u * 3.0) * 0.28, 0.1 - u * 0.65) * _px, 2.0, Color(1.0, 0.86, 0.45, sin(u * PI)))
	if picture == "kishkindha": # the hill of the Sun
		var c: Array = SliceChapters.ALL[1].at
		var p := put(c[0], c[1])
		for i in 12:
			var a := i * TAU / 12.0 + map.time * 0.06
			var far := _px * (0.80 + 0.12 * sin(map.time * 1.3 + i * 2.0))
			_glow.draw_polygon(PackedVector2Array([p + Vector2.from_angle(a - 0.12) * _px * 0.1, p + Vector2.from_angle(a - 0.05) * far, p + Vector2.from_angle(a + 0.05) * far, p + Vector2.from_angle(a + 0.12) * _px * 0.1]), PackedColorArray([Color(1, 0.8, 0.35, 0.5), Color(1, 0.7, 0.3, 0), Color(1, 0.7, 0.3, 0), Color(1, 0.8, 0.35, 0.5)]) if map.open[1] > 0.5 else PackedColorArray([Color.TRANSPARENT]))


## Red eyes open and close in the dark clouds. Drawn over the sky, by the map.
func draw_eyes(ci: Control) -> void:
	for n: int in EYES.get(picture, {}):
		if map.open[n - 1] > 0.4:
			continue
		for i in EYES[picture][n].size():
			var k := clampf(sin(map.time * 0.55 + n * 1.7 + i * 2.6) * 2.2 - 0.5, 0.0, 1.0)
			var q: Array = EYES[picture][n][i]
			var p := put(q[0], q[1]) + Vector2(sin(map.time * 0.3 + i + n) * 10.0, 0)
			if k <= 0.0 or not _seen(p, 20.0):
				continue
			var s := clampf(_px * 0.075, 6.0, 15.0)
			for side in [-1.0, 1.0]:
				var e: Vector2 = p + Vector2(side * s * 1.15, 0)
				_puff(ci, e, s * 2.0, Color(1.0, 0.12, 0.04, 0.45 * k))
				ci.draw_colored_polygon(PackedVector2Array([e + Vector2(-side * s * 0.8, s * 0.35 * k + 0.4), e + Vector2(0, -s * 0.22 * k - 0.2), e + Vector2(side * s * 0.85, -s * 0.5 * k - 0.4), e + Vector2(side * s * 0.2, s * 0.42 * k + 0.4)]), Color(1.0, 0.36, 0.10, k))
