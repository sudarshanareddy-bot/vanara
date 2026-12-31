extends SliceExtra
## A whole country of lamps that answers one great lamp (the last picture of the game): first one fire on the hill beyond the river,
## then others from crest to crest, and round each of them the lamps of its villages, the lamps on the river, and at last
## sparks as far as one sees. All of it is one mesh (lamp_lights.gd), so it costs next to nothing.
## {"do": "lamps_answer", "id", "at": [x, z] where they stand who look, "yaw": the way they look, "lit": [facts],
##  "first": [x, z] the hill that answers first, "rim": metres from "at" to the row of small lamps at their feet, 0: none}
## A scene begins it with fx "extra:<id>:go"; if the facts in "lit" hold already, everything burns.

const WIDE := 82.0 ## degrees to either side
const RAYS := 164
const RINGS := 66
const NEAR := 42.0
const GROWS := 1.0415 ## each ring so many times farther than the last: the outermost at 590 m

var _far: SliceLampLights
var _row: SliceLampLights
var _warm: OmniLight3D
var _t := -1.0
var _river: ShaderMaterial
var _fires: Array = [] ## [place, second]
var _rang := 0
var _eye := Vector3.ZERO
var _high := PackedFloat32Array() ## the ground, ray by ray, outwards
var _seen := PackedByteArray() ## not behind a ridge


func first() -> Dictionary:
	return {"yaw": 0.0, "lit": [], "first": [], "rim": 0.0}


## Before them the hill falls away at once: no lip of ground between them and the river.
func shape(w: SliceWorld) -> void:
	if d.rim <= 0.0:
		return
	var here: float = w.heights[int(d.at[1] - w.z0) * (w.wide + 1) + int(d.at[0] - w.x0)]
	for z in range(w.z0, w.z0 + w.deep + 1):
		for x in range(w.x0, w.x0 + w.wide + 1):
			var q := Vector2(x - d.at[0], z - d.at[1])
			var far := q.length()
			if far < 4.0 or far > 95.0:
				continue
			var off := absf(wrapf(rad_to_deg(atan2(q.x, q.y)) - float(d.yaw), -180.0, 180.0))
			if off > 58.0:
				continue
			var i := (z - w.z0) * (w.wide + 1) + x - w.x0
			var top := maxf(here + 0.05 - maxf(far - float(d.rim) - 0.6, 0.0) * 0.44, 1.8)
			w.heights[i] = lerpf(minf(w.heights[i], top), w.heights[i], smoothstep(38.0, 58.0, off))


func begin() -> void:
	position = Vector3.ZERO
	_eye = lv.ground(d.at) + Vector3(0, 2.4, 0)
	_look()
	_far = SliceLampLights.new(0.0115)
	_light_fires()
	_light_river()
	_light_villages()
	_light_edge()
	add_child(_far.node())
	_far.gone(-10.0)
	if d.rim > 0.0:
		_light_rim()
	if lv.water_mat and lv.has_node("Water"): # the river has a look of its own here: at night it shines
		_river = lv.water_mat.duplicate()
		lv.water_mat = _river
		lv.get_node("Water").material_override = _river


# ------------------------------------------------------------------ what one sees from there
func _ground(x: float, z: float) -> float:
	var w := lv.world
	if w.x0 < x and x < w.x0 + w.wide and w.z0 < z and z < w.z0 + w.deep:
		return lv.height_at(x, z)
	return w.country.lie(x, z)


func _way(ray: float) -> Vector3:
	var a := deg_to_rad(float(d.yaw) + lerpf(-WIDE, WIDE, ray / (RAYS - 1)))
	return Vector3(sin(a), 0, cos(a))


func _look() -> void:
	_high.resize(RAYS * RINGS)
	_seen.resize(RAYS * RINGS)
	for i in RAYS:
		var way := _way(i)
		var top := -INF
		for k in RINGS:
			var far := NEAR * pow(GROWS, k)
			var p := _eye + way * far
			var y := _ground(p.x, p.z)
			_high[i * RINGS + k] = y
			var up := (y + 3.0 - _eye.y) / far
			_seen[i * RINGS + k] = 1 if up > top else 0
			top = maxf(top, (y - _eye.y) / far)


func _dry(i: int, k: int) -> bool:
	return _high[i * RINGS + k] > lv.world.country.WATER + 1.5


## A place on ray i, ring k, both with a fraction.
func _spot(i: float, k: float) -> Vector3:
	var p := _eye + _way(i) * NEAR * pow(GROWS, k)
	var a := clampi(int(i), 0, RAYS - 1) * RINGS + clampi(int(k), 0, RINGS - 1)
	p.y = _high[a]
	return p


func _in_view(p: Vector3) -> bool:
	var q := p - _eye
	var far := Vector2(q.x, q.z).length()
	var a := wrapf(rad_to_deg(atan2(q.x, q.z)) - float(d.yaw), -180.0, 180.0)
	var i := roundi((a + WIDE) / (2.0 * WIDE) * (RAYS - 1))
	var k := roundi(log(maxf(far, NEAR) / NEAR) / log(GROWS))
	return i >= 0 and i < RAYS and k < RINGS and far > NEAR * 0.8 and _seen[i * RINGS + k] == 1


# ------------------------------------------------------------------ where they burn
## The skyline: on each ray the farthest dry place that is still seen.
func _crest(i: int) -> int:
	for k in range(RINGS - 1, 6, -1):
		if _seen[i * RINGS + k] and _dry(i, k):
			return k
	return -1


func _light_fires() -> void:
	var top := Vector3(INF, 0, 0)
	if not d.first.is_empty():
		var best := -INF
		for x in range(-40, 41, 8): # its very top
			for z in range(-40, 41, 8):
				var y := _ground(d.first[0] + x, d.first[1] + z)
				if y > best:
					best = y
					top = Vector3(d.first[0] + x, y, d.first[1] + z)
		_fires.append([top, 0.3])
		# the way up to it, lamp after lamp from the fire down to the river
		var foot := top.lerp(_eye, 0.62)
		for n in 46:
			var s := (n + 1) / 46.0
			var side := Vector3(cos(s * 15.0), 0, 0) * lerpf(5.0, 30.0, s)
			var p := top.lerp(foot, s * 0.8) + side
			p.y = _ground(p.x, p.z)
			if p.y > lv.world.country.WATER + 1.0:
				_far.add(p + Vector3.UP * 3.5, 1.7, 1.3 + s * 2.6)
	var r := RandomNumberGenerator.new()
	r.seed = 108
	var second := 1.7
	for i in [0.36, 0.72, 0.52, 0.20, 0.86, 0.44, 0.08, 0.63, 0.94]: # crest after crest, now left, now right
		var ray := roundi((i + r.randf_range(-0.02, 0.02)) * (RAYS - 1))
		var best := -1
		var high := -INF
		for q in range(maxi(ray - 6, 0), mini(ray + 7, RAYS)): # the highest place of the skyline near there
			var k := _crest(q)
			if k > 0 and _high[q * RINGS + k] > high:
				high = _high[q * RINGS + k]
				best = q
		if best < 0:
			continue
		var p := _spot(best, _crest(best))
		if _fires.any(func(f): return p.distance_to(f[0]) < 70.0):
			continue
		_fires.append([p, second])
		second += lerpf(1.1, 0.35, clampf(second / 5.0, 0.0, 1.0)) # quicker and quicker
	for f in _fires:
		_far.add(f[0] + Vector3.UP * 5.0, 4.0 + _eye.distance_to(f[0]) * 0.026, f[1], SliceLampLights.GREAT, 1.5)


## A lamp is lit when the light of the nearest great fire has come so far.
func _second(p: Vector3, r: RandomNumberGenerator) -> float:
	var s := INF
	for f in _fires:
		s = minf(s, f[1] + 0.9 + p.distance_to(f[0]) / 42.0)
	return minf(s, 7.5) + r.randf() * 0.9


func _light_villages() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var made := 0
	for n in 2600:
		if made >= 62:
			break
		var i := r.randi_range(4, RAYS - 5)
		var k := int(RINGS * sqrt(r.randf_range(0.10, 0.97))) # more of them far away, where there is more land
		if not (_seen[i * RINGS + k] and _dry(i, k)):
			continue
		made += 1
		var mid := _spot(i, k)
		var wide := r.randf_range(7.0, 21.0)
		for q in r.randi_range(6, 24):
			var a := r.randf() * TAU
			var p := mid + Vector3(cos(a), 0, sin(a) * 1.5) * wide * sqrt(r.randf())
			p.y = _ground(p.x, p.z)
			if p.y > lv.world.country.WATER + 1.0:
				_far.add(p + Vector3.UP * r.randf_range(2.5, 4.5), r.randf_range(1.0, 1.9), _second(p, r))
	for n in 520: # and lonely ones everywhere between
		var i := r.randi_range(0, RAYS - 1)
		var k := r.randi_range(6, RINGS - 1)
		if _seen[i * RINGS + k] and _dry(i, k):
			var p := _spot(i, k)
			_far.add(p + Vector3.UP * 3.5, r.randf_range(0.8, 1.5), _second(p, r), SliceLampLights.LAMP, 0.8)


## Little boats of leaves with a flame in each: they come round the bend and drift down the river.
func _light_river() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 31
	var way: PackedVector2Array = lv.world.country.river
	var gone := 0.0
	for i in way.size() - 1:
		var a := way[i]
		var b := way[i + 1]
		var long := a.distance_to(b)
		var side := (b - a).normalized().orthogonal()
		var at := 0.0
		while at < long:
			at += r.randf_range(0.7, 3.4)
			var q := a.lerp(b, at / long) + side * r.randf_range(-12.0, 12.0)
			var p := Vector3(q.x, lv.world.country.WATER + 0.35, q.y)
			if lv.world.country.wet(p.x, p.z) > 4.0 and _in_view(p):
				_far.add(p, r.randf_range(1.3, 2.1), 3.2 + _eye.distance_to(p) / 95.0 + r.randf() * 1.4, SliceLampLights.FLOATS, 0.9)
		gone += long


## Beyond the last hill that is built: sparks before the blue mountains.
func _light_edge() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 12
	for n in 260:
		var i := r.randf() * (RAYS - 1)
		var far := r.randf_range(700.0, 980.0)
		var p := _eye + _way(i) * far + Vector3.UP * far * (0.002 + 0.030 * pow(r.randf(), 2.2))
		_far.add(p, 2.0, 6.0 + r.randf() * 2.6, SliceLampLights.LAMP, r.randf_range(0.35, 0.8))


## Clay lamps in the grass at the edge of the hill, set down by all who have come up.
func _light_rim() -> void:
	_row = SliceLampLights.new()
	var turn := Basis(Vector3.UP, deg_to_rad(d.yaw))
	var here := lv.ground(d.at)
	var r := RandomNumberGenerator.new()
	r.seed = 8
	var m := SliceMason.new()
	for i in 19:
		var x := (i - 9) * 0.82 + r.randf_range(-0.16, 0.16)
		if absf(x) < 0.9: # nobody stands in the light he looks past
			continue
		var p := here + turn * Vector3(x, 0, float(d.rim) + 0.028 * x * x * -1.0 + r.randf_range(-0.15, 0.15))
		p.y = lv.height_at(p.x, p.z)
		m.turned("deep", p, [[0.17, -0.2], [0.15, 0.24], [0.0, 0.24]], 7, r.randf())
		m.turned("clay", p + Vector3.UP * 0.24, [[0.05, 0.0], [0.13, 0.06], [0.14, 0.08], [0.11, 0.07], [0.0, 0.04]], 10)
		_row.add(p + Vector3.UP * 0.39, 0.62, r.randf() * 0.7)
	m.put(self, 60.0)
	add_child(_row.node())
	_row.gone(-10.0)
	_warm = OmniLight3D.new()
	_warm.light_color = Color(1.0, 0.60, 0.26)
	_warm.omni_range = 11.0
	_warm.light_energy = 0.0
	add_child(_warm)
	_warm.position = here + turn * Vector3(0, 0.9, float(d.rim) + 0.3)


# ------------------------------------------------------------------ one after another
func cue(word: String, _at: Vector3, _scene: SliceScene) -> void:
	if word == "go" and _t < 0.0:
		_t = 0.0


func settle() -> void: # for a still: everything burns
	_t = 100.0


func _process(dt: float) -> void:
	if _far == null:
		return
	if _t < 0.0:
		if d.lit.is_empty() or not lv.story.holds(d.lit):
			return
		_t = 100.0 # he comes back later: they burn as he left them
	_t += dt
	if _t > 200.0:
		return
	_far.gone(_t)
	if _river:
		_river.set_shader_parameter("body", Vector3(0.008, 0.034, 0.026).lerp(Vector3(0.024, 0.044, 0.078), smoothstep(0.0, 5.0, _t)))
	while _rang < _fires.size() and _t > _fires[_rang][1]:
		if _t < 20.0:
			lv.audio.tone("ignite", -16.0 - _eye.distance_to(_fires[_rang][0]) * 0.02, 0.8)
		_rang += 1
	if _row:
		_row.gone(_t)
		_warm.light_energy = 1.5 * minf(_t / 1.5, 1.0)


func tell() -> String:
	return "%d lamps, %d great fires" % [_far.many(), _fires.size()]
