class_name SliceIndiaView
extends Control
## The land of the chapter map (india.gd): its pictures, one laid over the other, the nearer
## the finer, and all that lives on it: moving water, ashen or green land, fires, walking
## rakshasas, Kumbhakarna, the cave, birds, and the sky with its clouds. Land and sky are
## shaders (india_land, india_sky). Pictures are read only when they are near.

## Each picture: west, east, south, in degrees; the same as in tools/india_map/ground.py. From how many degrees across it is seen.
const PICTURES := {"india": [54.0, 112.0, 0.0, 999.0], "south": [70.2, 89.2, 5.2, 24.0], "forest": [76.28, 79.28, 11.28, 9.0], "tip": [75.9, 79.3, 7.72, 9.0], "lanka": [79.2, 82.4, 7.04, 9.0],
	"bridge": [78.95, 80.6, 8.70, 6.5], "ayodhya": [80.2, 84.2, 25.6, 11.0], "kishkindha": [0, 0, 0, 8.5]}
const FIGURES := "res://slice/assets/ui/maps/figures.png" ## tools/india_map/figures.gd
const CELL := 160.0
## Where rakshasas walk while a chapter is not freed: which kind, longitude, latitude.
const WALKERS := {1: [[0, 76.5010, 15.3515], [1, 76.4830, 15.3575], [2, 76.5070, 15.3590]], 2: [[0, 76.4770, 15.3440], [2, 76.4905, 15.3385]], 3: [[1, 76.5010, 15.3310], [0, 76.4930, 15.3215]],
	4: [[2, 76.4640, 15.3560], [0, 76.4720, 15.3615]], 5: [[2, 77.05, 12.35], [0, 78.55, 12.10], [1, 77.95, 11.75]], 6: [[0, 77.62, 9.50], [1, 77.98, 9.22]], 7: [[2, 77.70, 8.62], [1, 77.52, 8.38]],
	8: [[0, 79.92, 9.00]], 9: [[0, 80.48, 8.02], [2, 80.42, 7.62], [1, 80.62, 8.30]], 10: [[2, 81.02, 8.42], [0, 81.10, 7.80], [1, 80.95, 7.30]]}
const FIRES := {1: [[76.5040, 15.3560], [76.4900, 15.3510], [76.5010, 15.3625], [76.5075, 15.3545], [76.4965, 15.3500]], 9: [[80.55, 7.86], [80.95, 8.12], [80.42, 8.16], [80.90, 7.72], [80.75, 7.42], [80.30, 7.94]], 8: [[80.12, 8.93]]}
const EYES := {2: [[76.4830, 15.3390]], 3: [[76.4960, 15.3300]], 4: [[76.4690, 15.3570]], 5: [[78.1, 12.5], [77.2, 11.8], [78.6, 11.7]], 6: [[77.6, 9.7], [77.9, 9.3]], 7: [[77.6, 8.5]], 8: [[79.2, 9.5], [79.6, 9.2]], 9: [[80.4, 8.2], [80.6, 7.7]], 10: [[81.1, 8.3], [81.0, 7.6]], 11: [[82.0, 26.6]]}
const BRIDGE := [Vector2(79.44, 9.165), Vector2(79.695, 9.09)]
const CAVE := [77.55, 9.30]
const FALLS := [77.80, 12.14]

var map: SliceIndia
var _pics := {} ## name -> Pic
var _life := Control.new()
var _glow := Control.new()
var _sky := ColorRect.new()
var _air := ShaderMaterial.new()
var _figures: Texture2D
var _rocks: Texture2D
var _px := 100.0 ## how large a figure's step is on the screen now
var _small := 1.0 ## 0 when the map is so far that small things are not drawn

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


static func ground(picture: String) -> Rect2:
	if picture == "kishkindha":
		return SliceIndia.city()
	var p: Array = PICTURES[picture]
	var h: float = (p[1] - p[0]) * 9.0 / 16.0
	return Rect2(p[0], SliceIndia.deg(p[2]) - h, p[1] - p[0], h)


func _init(map_: SliceIndia) -> void:
	map = map_
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for p in PICTURES:
		var v := Pic.new()
		v.file = "res://slice/assets/ui/maps/%s.jpg" % p
		v.ground = ground(p)
		v.far = PICTURES[p][3]
		v.whole = v.ground
		_pics[p] = v
		add_child(v)
	for p in PICTURES: # and sixteen finer pieces of each, for the nearest zoom
		if not ResourceLoader.exists("res://slice/assets/ui/maps/near_%s_0.jpg" % p):
			continue
		for k in 16:
			var v := Pic.new()
			var g := ground(p)
			v.file = "res://slice/assets/ui/maps/near_%s_%d.jpg" % [p, k]
			v.ground = Rect2(g.position + g.size * Vector2(k % 4, k / 4) * 0.25, g.size * 0.25)
			v.whole = g
			v.far = g.size.x * 0.55
			v.blur = 4.0
			_pics["%s_%d" % [p, k]] = v
			add_child(v)
	_air.shader = load("res://slice/ui/india_sky.gdshader")
	_air.set_shader_parameter("north_rim", SliceIndia.deg(14.3))
	_air.set_shader_parameter("noise", noise())
	for c: Control in [_life, _glow, _sky]:
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		add_child(c)
	_life.draw.connect(_draw_life)
	_glow.draw.connect(_draw_glow)
	var light := CanvasItemMaterial.new()
	light.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = light
	_sky.material = _air
	_figures = load(FIGURES)
	_rocks = load("res://slice/assets/ui/maps/rocks.png")


func put(lon: float, lat: float) -> Vector2:
	return map.spot(lon, lat)


## How far a chapter's land reaches, in degrees.
static func reach(n: int) -> float:
	return [0.30, 0.17, 0.20, 0.24, 1.0, 0.62, 0.62, 0.42, 0.62, 0.62, 2.2][n - 1]


## The road to a chapter, as from and to: along it the dark clouds have parted.
static func way_to(n: int) -> Vector4:
	var b: Array = SliceChapters.ALL[n - 1].get("heart", SliceChapters.ALL[n - 1].at)
	var a: Array = SliceChapters.ALL[n - 2].at if n > 4 and n < 11 else b
	var p := SliceIndia.geo(a[0], a[1])
	var q := SliceIndia.geo(b[0], b[1])
	return Vector4(p.x, p.y, q.x, q.y)


func _process(_dt: float) -> void:
	if size.x < 10.0:
		return
	var cam := map.cam
	var w := cam.size.x
	_px = 185.0 * pow(2.3 / w, 0.42) * size.x / 1600.0
	_small = 1.0 - smoothstep(9.0, 15.0, w)
	var way := PackedVector4Array()
	var state := PackedVector4Array()
	for i in 11:
		way.append(way_to(i + 1))
		state.append(Vector4(reach(i + 1), map.open[i], map.freed[i], 0))
	for p: Pic in _pics.values():
		p.look(cam, size, map.time, way, state)
	# the clouds have two sizes at once, so that they never jump when it is zoomed
	var step := log(w / 6.0) / log(2.0)
	_air.set_shader_parameter("unit", pow(2.0, floorf(step)))
	_air.set_shader_parameter("between", step - floorf(step))
	_air.set_shader_parameter("clock", map.time)
	_air.set_shader_parameter("way", way)
	_air.set_shader_parameter("state", state)
	_air.set_shader_parameter("cam", Vector4(cam.position.x, cam.position.y, cam.size.x, cam.size.y))
	_air.set_shader_parameter("dots", size)
	_air.set_shader_parameter("south", 0.0 if map.reached >= 11 else 1.0)
	var wet: Array = SliceChapters.ALL[2].at
	var r := SliceIndia.geo(wet[0], wet[1])
	_air.set_shader_parameter("rain", Vector4(r.x, r.y, 0.22, (1.0 - 0.45 * map.freed[2]) * map.open[2]))
	var c: Array = SliceChapters.ALL[maxi(map.chapter, 1) - 1].at
	var q := SliceIndia.geo(c[0], c[1])
	_air.set_shader_parameter("calm", Vector3(q.x, q.y, w * 0.30))
	_air.set_shader_parameter("fires", Vector4(80.75, SliceIndia.deg(7.8), 0.9, 1.0 - map.freed[9]))
	_life.queue_redraw()
	_glow.queue_redraw()


# ------------------------------------------------------------------ what lives in it
func _seen(p: Vector2, by := 160.0) -> bool:
	return Rect2(Vector2.ZERO, size).grow(by).has_point(p)


func _puff(ci: Control, at: Vector2, r: float, col: Color) -> void:
	ci.draw_texture_rect(_soft, Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), false, col)


## How much a chapter still belongs to the rakshasas, 0 to 1.
func _held(n: int) -> float:
	return 1.0 - map.freed[n - 1]


func _draw_life() -> void:
	if size.x < 10.0:
		return
	_bridge()
	if _small > 0.05:
		_life.modulate.a = _small
		_falls()
		_whirlpool()
		_giant()
	for n: int in FIRES:
		var k: float = _held(10 if n >= 8 else n) # Lanka burns until the war is over
		for i in FIRES[n].size():
			if k > float(i) / FIRES[n].size() and _small > 0.05:
				_fire(put(FIRES[n][i][0], FIRES[n][i][1]), _px * 0.17, i * 1.7)
	if _small > 0.05:
		for n: int in WALKERS:
			for i in WALKERS[n].size():
				if _held(n) > float(i) / WALKERS[n].size():
					_walker(WALKERS[n][i], n * 3.1 + i * 2.3)
		for i in 11: # birds come back over free land
			if map.freed[i] > 0.6:
				var a: Array = SliceChapters.ALL[i].at
				_birds(put(a[0], a[1]), i)
		_birds(put(78.2, 8.05), 20)
		_birds(put(79.25, 8.95), 22)
		_birds(put(76.4600, 15.3420), 23)
		_wind()


func _walker(w: Array, seed_: float) -> void:
	var t := map.time * 0.22 + seed_
	var p := put(w[1], w[2]) + Vector2(sin(t) * 0.34, sin(t * 0.63 + seed_) * 0.07) * _px
	if not _seen(p):
		return
	var pace := cos(t)
	var frame := int(map.time * [7.0, 8.0, 6.0][w[0]] * clampf(absf(pace) * 1.6, 0.25, 1.0) + seed_) % 8
	var s: float = _px * [0.40, 0.38, 0.50][w[0]]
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
	var p := put(81.35, 7.38)
	var s := _px * 1.25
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


## Stones in the sea: faint until the bridge is built. A road seen from every height.
func _bridge() -> void:
	if map.open[7] < 0.3:
		return
	var a := put(BRIDGE[0].x, BRIDGE[0].y)
	var b := put(BRIDGE[1].x, BRIDGE[1].y)
	var far := a.distance_to(b)
	if far < 9.0 or not Rect2(Vector2.ZERO, size).grow(700).has_point(a):
		return
	var built := map.freed[7]
	var r := clampf(far / 26.0, 2.2, 17.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var n := int(far / r / 0.62)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n) + Vector2(0, sin(float(i) / n * 9.0) * r * 0.5)
		var there: bool = float(i) / n < built or built >= 1.0
		for side in [-0.62, 0.15, 0.80]:
			var q := p + Vector2(rng.randf_range(-0.35, 0.35), side * 0.9 + rng.randf_range(-0.2, 0.2)) * r
			var s := r * rng.randf_range(1.15, 1.7)
			var which := rng.randi() % 7
			if there:
				_puff(_life, q + Vector2(0, s * 0.30), s * 0.95, Color(0.85, 0.96, 0.95, 0.30))
			_life.draw_texture_rect_region(_rocks, Rect2(q - Vector2(s, s) * 0.9, Vector2(s, s) * 1.8), Rect2(which * 96, 0, 96, 96), Color.WHITE if there else Color(0.42, 0.62, 0.64, 0.42))


func _falls() -> void:
	var p := put(FALLS[0], FALLS[1])
	if not _seen(p):
		return
	var s := _px * 0.8
	for i in 9:
		var x := (i - 4) * 0.022
		for j in 2:
			var k := fposmod(map.time * (0.75 + 0.11 * (i % 3)) + i * 0.37 + j * 0.5, 1.0)
			_life.draw_line(p + Vector2(x, -0.22 + 0.24 * k) * s, p + Vector2(x * 1.15, -0.22 + minf(0.30, 0.24 * k + 0.10)) * s, Color(0.95, 0.99, 1.0, 0.8), maxf(1.0, s * 0.014), true)
	for i in 7:
		var k := fposmod(map.time * 0.35 + i / 7.0, 1.0)
		_puff(_life, p + Vector2(sin(i * 2.4) * 0.17, 0.08 - 0.16 * k) * s, s * (0.06 + 0.12 * k), Color(1, 1, 1, 0.5 * (1.0 - k)))


func _whirlpool() -> void:
	var p := put(79.62, 9.27)
	for i in 5:
		var line := PackedVector2Array()
		for j in 26:
			var u := j / 25.0
			var a := -map.time * 0.9 + i * TAU / 5.0 + u * 3.6
			line.append(p + Vector2(cos(a), sin(a) * 0.5) * _px * lerpf(0.50, 0.04, u))
		_life.draw_polyline(line, Color(0.90, 0.98, 0.95, 0.55), 2.6, true)
	_puff(_life, p, _px * 0.17, Color(0.02, 0.08, 0.13, 0.8))


# ------------------------------------------------------------------ light
func _draw_glow() -> void:
	if size.x < 10.0:
		return
	for n: int in FIRES:
		var k: float = _held(10 if n >= 8 else n)
		for i in FIRES[n].size():
			if k > float(i) / FIRES[n].size():
				var p := put(FIRES[n][i][0], FIRES[n][i][1])
				if not _seen(p):
					continue
				_puff(_glow, p - Vector2(0, _px * 0.08), _px * (0.55 + 0.04 * sin(map.time * 9.0 + i * 2.0)), Color(1.0, 0.36, 0.08, 0.40))
				for j in 5:
					var u := fposmod(map.time * 0.4 + j * 0.2 + i * 0.13, 1.0)
					_glow.draw_circle(p + Vector2(sin(j * 5.0 + u * 5.0) * 0.14, -0.1 - u * 0.75) * _px, 1.7, Color(1.0, 0.6, 0.2, (1.0 - u) * _small))
	var p := put(CAVE[0], CAVE[1]) + Vector2(0, _px * 0.10)
	if _seen(p):
		_puff(_glow, p, _px * 0.62, Color(1.0, 0.62, 0.16, 0.42 + 0.10 * sin(map.time * 1.6)))
		for i in 9: # light falls out of it
			var a := PI * (0.12 + 0.76 * i / 8.0) + 0.05 * sin(map.time * 0.7 + i)
			var far := _px * (0.62 + 0.16 * sin(map.time * 1.1 + i * 1.7))
			_glow.draw_polygon(PackedVector2Array([p, p + Vector2.from_angle(a - 0.05) * far, p + Vector2.from_angle(a + 0.05) * far]), PackedColorArray([Color(1, 0.72, 0.28, 0.32), Color(1, 0.75, 0.3, 0), Color(1, 0.75, 0.3, 0)]))
		for i in 8:
			var u := fposmod(map.time * 0.22 + i / 8.0, 1.0)
			_glow.draw_circle(p + Vector2(sin(i * 4.1 + u * 3.0) * 0.24, 0.1 - u * 0.55) * _px, 1.9, Color(1.0, 0.86, 0.45, sin(u * PI) * _small))


## Red eyes open and close in the dark clouds. Drawn over the sky, by the map.
func draw_eyes(ci: Control) -> void:
	for n: int in EYES:
		if map.open[n - 1] > 0.4:
			continue
		for i in EYES[n].size():
			var k := clampf(sin(map.time * 0.55 + n * 1.7 + i * 2.6) * 2.2 - 0.5, 0.0, 1.0)
			var q: Array = EYES[n][i]
			var p := put(q[0], q[1]) + Vector2(sin(map.time * 0.3 + i + n) * 10.0, 0)
			if k <= 0.0 or not _seen(p, 20.0):
				continue
			var s := clampf(_px * 0.075, 6.0, 15.0)
			for side in [-1.0, 1.0]:
				var e: Vector2 = p + Vector2(side * s * 1.15, 0)
				_puff(ci, e, s * 2.0, Color(1.0, 0.12, 0.04, 0.45 * k))
				ci.draw_colored_polygon(PackedVector2Array([e + Vector2(-side * s * 0.8, s * 0.35 * k + 0.4), e + Vector2(0, -s * 0.22 * k - 0.2), e + Vector2(side * s * 0.85, -s * 0.5 * k - 0.4), e + Vector2(side * s * 0.2, s * 0.42 * k + 0.4)]), Color(1.0, 0.36, 0.10, k))


## One picture of the land, soft at its rim so that it melts into the one below.
class Pic extends Control:
	var file := ""
	var ground := Rect2()
	var whole := Rect2()
	var blur := 3.0
	var _unused := 0.0
	var far := 0.0 ## seen when no more than so many degrees are across the screen
	var _tex: Texture2D
	var _asked := false
	var _mat := ShaderMaterial.new()
	var _at := Rect2()
	var _in := 0.0 ## it comes up softly once it is read

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_mat.shader = load("res://slice/ui/india_land.gdshader")
		_mat.set_shader_parameter("noise", SliceIndiaView.noise())
		material = _mat

	func _exit_tree() -> void: # what was asked for must be fetched
		if _asked and _tex == null:
			ResourceLoader.load_threaded_get(file)

	func look(cam: Rect2, screen: Vector2, clock: float, way: PackedVector4Array, state: PackedVector4Array) -> void:
		var near := 1.0 - smoothstep(log(far * 0.62), log(far), log(cam.size.x)) if far < 900.0 else 1.0
		var seen := near > 0.0 and cam.intersects(ground)
		if not _asked and (far > 900.0 or cam.size.x < far * 1.5 and cam.grow(cam.size.x * 0.5).intersects(ground)):
			_asked = true
			ResourceLoader.load_threaded_request(file) # large: read in the background
		if _asked and _tex == null and ResourceLoader.load_threaded_get_status(file) == ResourceLoader.THREAD_LOAD_LOADED:
			_tex = ResourceLoader.load_threaded_get(file)
		_unused = _unused + get_process_delta_time() if not seen else 0.0
		if _tex and _unused > 4.0 and blur > 3.0: # the finer pieces are many: only those near are kept
			_tex = null
			_asked = false
			_in = 0.0
		visible = seen and _tex != null or far > 900.0
		if not visible:
			return
		_in = minf(1.0, _in + get_process_delta_time() * 2.5) if _tex else 0.0
		_at = Rect2((ground.position - cam.position) / cam.size * screen, ground.size / cam.size * screen)
		_mat.set_shader_parameter("ground", Vector4(ground.position.x, ground.position.y, ground.size.x, ground.size.y))
		_mat.set_shader_parameter("whole", Vector4(whole.position.x, whole.position.y, whole.size.x, whole.size.y))
		_mat.set_shader_parameter("blur", blur)
		_mat.set_shader_parameter("unit", cam.size.x * 0.10)
		_mat.set_shader_parameter("clock", clock)
		_mat.set_shader_parameter("way", way)
		_mat.set_shader_parameter("state", state)
		_mat.set_shader_parameter("here", near * (_in if far < 900.0 else 1.0))
		_mat.set_shader_parameter("rim", 0.0 if far > 900.0 else 0.10)
		queue_redraw()

	func _draw() -> void:
		if _tex:
			draw_texture_rect(_tex, _at, false)
		else:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.16, 0.18))
