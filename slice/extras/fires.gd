extends SliceExtra
## Agni's fire as it grows through chapter 7. All beacon bowls and lines of one level are in one extra:
##   bowls: {"id", "at": [x, z], "up": metres above the ground, "look": beacon | hearth | brush | pyre, "secs": how long it burns
##          (0: for good), "lit", "great": only a line or a great fire can light it (a beacon is), "dries": [line id, ...]}
##   lines: {"id", "to": bowl id, "way": [[x, z, metres above ground or water], ...] from the hand to the bowl, "wet": [from, to] in metres}
##   out:   bowls that must all be dark instead (false fires); "grows": {"to": 2, "when": [facts]}: from then on the power is a step farther
##   all:   bowls that must burn at the same moment; then this extra is done and "opens" hears of it.
## Step 1: he lights a line, and the fire runs along it. Step 2: he points at a burning fire and it comes home into his
## mace; the place goes dark, and the next throw is a great one. Step 3: the held click sets a ring of light round him.

const PACE := 4.0 ## metres a second along a line
const FAR := 46.0 ## how far a great fire answers and flies
const DRY := 6.0 ## seconds a fire needs to dry a line that lies beside it
const RING_SECS := 16.0
const LINE := """
shader_type spatial;
render_mode cull_disabled;
uniform vec2 burn = vec2(-9.0); // from here to here it burns or has burnt, in metres
uniform float fade = 0.0; // the oil has burnt off and wells up again
uniform vec2 wet = vec2(-9.0);
uniform float soak = 1.0;
void fragment() {
	float m = UV.x;
	float twist = sin((m * 34.0) + UV.y * 12.566);
	vec3 c = mix(vec3(0.20, 0.12, 0.055), vec3(0.40, 0.27, 0.13), 0.5 + 0.5 * twist);
	float damp = soak * smoothstep(wet.x - 0.4, wet.x + 0.4, m) * smoothstep(wet.y + 0.4, wet.y - 0.4, m);
	c = mix(c, vec3(0.035, 0.05, 0.05), damp * 0.8);
	ROUGHNESS = mix(0.55, 0.12, damp);
	float in_it = step(burn.x, m) * step(m, burn.y) * (1.0 - fade);
	float edge = min(abs(m - burn.x), abs(m - burn.y));
	float hot = in_it * exp(-edge * 0.55);
	float crawl = 0.6 + 0.4 * sin(m * 21.0 - TIME * 7.0 + twist);
	c = mix(c, vec3(0.02), in_it * 0.9);
	ALBEDO = c;
	EMISSION = vec3(3.2, 0.85, 0.10) * (hot * 1.6 + in_it * 0.16) * crawl;
	NORMAL_MAP = vec3(0.5 + 0.22 * twist, 0.5, 1.0);
}
"""

var bowls := {}
var lines := {}
var held := {} ## the great fire he carries: {"from": bowl}
var ring := {} ## {n, at, t}
var _target := {}
var _fx: Node3D
var _flame: SliceWonderStay
var _flying: Array = []
var _told := {}


func first() -> Dictionary:
	return {"bowls": [], "lines": [], "all": [], "out": [], "grows": {}, "holds": 1.0}


func keeps_clear(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	for b in d.bowls:
		if p.distance_to(Vector2(b.at[0], b.at[1])) < 2.6:
			return true
	for l in d.lines:
		for i in l.way.size() - 1:
			if Geometry2D.get_closest_point_to_segment(p, Vector2(l.way[i][0], l.way[i][1]), Vector2(l.way[i + 1][0], l.way[i + 1][1])).distance_to(p) < 1.6:
				return true
	return false


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	for q in d.bowls:
		_make_bowl(SlicePlan.filled(q, {"up": 0.0, "look": "beacon", "secs": 45.0, "lit": false, "great": q.get("look", "beacon") == "beacon", "dries": [], "yaw": 0.0}))
	for q in d.lines:
		_make_line(SlicePlan.filled(q, {"to": "", "wet": []}))
	if lv.gifts is SlicePowers:
		lv.gifts.ways["agni"] = self


func step() -> int:
	return lv.gifts.grown("agni")


# ------------------------------------------------------------------ what it looks like
static func _metal(c: Color, rough := 0.42) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = 0.85
	m.roughness = rough
	return m


## Turned on a wheel: pairs of [radius, height], with `n` sides.
static func turned(profile: Array, n := 24) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in profile.size() - 1:
		for j in n:
			var a := TAU * j / n
			var b := TAU * (j + 1) / n
			var p := func(k: int, t: float) -> Vector3: return Vector3(cos(t) * profile[k][0], profile[k][1], sin(t) * profile[k][0])
			for v in [p.call(i, a), p.call(i + 1, b), p.call(i + 1, a), p.call(i, a), p.call(i, b), p.call(i + 1, b)]:
				st.set_smooth_group(i if n > 12 else -1)
				st.add_vertex(v)
	st.generate_normals()
	return st.commit()


func _make_bowl(q: Dictionary) -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = lv.ground(q.at) + Vector3(0, float(q.up), 0)
	n.rotation.y = deg_to_rad(q.yaw)
	var b := {"d": q, "id": q.id, "n": n, "burns": false, "t": 0.0, "flame": null, "top": 0.5, "size": 0.7}
	bowls[q.id] = b
	var stone := SliceBoulders._mat
	match q.look:
		"beacon": # a carved foot of granite, a lotus, and the bronze bowl on it
			b.top = 2.35
			b.size = 1.9
			_put(n, turned([[1.25, -1.2], [1.25, 0.18], [1.12, 0.26], [1.12, 0.34], [0.8, 0.5], [0.72, 0.62], [0.74, 1.0], [0.62, 1.12], [0.62, 1.22]], 8), stone)
			_put(n, turned([[0.62, 1.22], [0.96, 1.36], [1.0, 1.46], [0.7, 1.5]], 16), stone)
			_put(n, turned([[0.35, 1.48], [0.75, 1.6], [1.12, 1.86], [1.26, 2.12], [1.36, 2.2], [1.28, 2.26], [1.12, 2.12], [0.7, 1.86], [0.0, 1.74]], 28), _metal(Color(0.40, 0.25, 0.10)))
			for i in 8: # flames cast in bronze round the rim
				var a := TAU * i / 8.0
				var leaf := _put(n, turned([[0.0, -0.02], [0.1, 0.05], [0.07, 0.16], [0.0, 0.34]], 6), _metal(Color(0.55, 0.36, 0.12)))
				leaf.position = Vector3(cos(a) * 1.31, 2.2, sin(a) * 1.31)
				leaf.scale = Vector3(1, 1, 0.5)
			for i in 9:
				_log(n, Vector3(cos(i * 2.4) * 0.35, 2.12 + (i % 3) * 0.09, sin(i * 2.4) * 0.35), 1.5, i * 1.3, 0.09)
			if float(q.up) < 0.1:
				lv.world.add_box(Vector2(n.position.x, n.position.z), Vector2(1.0, 1.0), n.rotation.y, n.position.y - 1.0, n.position.y + 2.1)
		"hearth": # stones in a ring
			b.top = 0.25
			b.size = 0.9
			for i in 9:
				var a := TAU * i / 9.0
				var s := _put(n, SliceBoulders.models()[i % 5], stone)
				s.position = Vector3(cos(a), 0.06, sin(a)) * Vector3(0.85, 1, 0.85)
				s.scale = Vector3.ONE * randf_range(0.2, 0.28)
				s.rotation.y = i * 1.7
			for i in 6:
				_log(n, Vector3(0, 0.12 + 0.05 * (i % 2), 0), 1.1, i * 1.05, 0.07)
		"pyre": # what rakshasas pile up: black wood, tied crosswise, with horns
			b.top = 1.1
			b.size = 1.5
			for i in 7:
				var a := TAU * i / 7.0
				var l := _log(n, Vector3(cos(a) * 0.45, 0.75, sin(a) * 0.45), 1.9, 0.0, 0.1, Color(0.07, 0.05, 0.05))
				l.basis = Basis(Vector3(sin(a), 0, -cos(a)), 0.42)
			for i in 5:
				_log(n, Vector3(0, 0.2, 0), 1.7, i * 1.26, 0.1, Color(0.07, 0.05, 0.05))
		_: # brush: driftwood the sea has thrown up
			b.top = 0.35
			b.size = 1.0
			for i in 14:
				_log(n, Vector3(cos(i * 2.4) * 0.5, 0.12 + 0.05 * (i % 5), sin(i * 2.4) * 0.5), randf_range(0.9, 1.7), i * 2.1, randf_range(0.03, 0.08), Color(0.42, 0.37, 0.30))
	if q.lit:
		_light(b, true)


func _put(on: Node3D, m: Mesh, mat: Material) -> MeshInstance3D:
	var o := MeshInstance3D.new()
	o.mesh = m
	o.material_override = mat
	on.add_child(o)
	return o


func _log(on: Node3D, at: Vector3, long: float, turn: float, r: float, c := Color(0.24, 0.15, 0.08)) -> MeshInstance3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c * randf_range(0.8, 1.15)
	m.roughness = 0.95
	var o := _put(on, turned([[0.0, -long * 0.5], [r * 1.05, -long * 0.5], [r, 0.0], [r * 0.7, long * 0.5], [0.0, long * 0.5]], 7), m)
	o.position = at
	o.basis = Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, PI * 0.5 + randf_range(-0.12, 0.12))
	return o


## The rope hangs a little between its posts; on land it lies along forked driftwood.
func _make_line(q: Dictionary) -> void:
	var l := {"d": q, "id": q.id, "pts": [], "at": [], "long": 0.0, "lo": -9.0, "hi": -9.0, "live_lo": false, "live_hi": false, "fade": 0.0, "wet": not q.wet.is_empty(), "dry": 0.0, "fx": []}
	var tops := []
	for w in q.way:
		var g := maxf(lv.height_at(w[0], w[1]), SliceCountry.WATER)
		tops.append(Vector3(w[0], g + (float(w[2]) if w.size() > 2 else 0.9), w[1]))
	if bowls.has(q.to):
		var b: Dictionary = bowls[q.to]
		tops[-1] = b.n.position + Vector3(0, b.top, 0) + ((tops[-2] - b.n.position) * Vector3(1, 0, 1)).normalized() * float(b.size) * 0.62
	for i in tops.size() - 1:
		var a: Vector3 = tops[i]
		var b: Vector3 = tops[i + 1]
		var parts := maxi(int(a.distance_to(b) / 0.8), 2)
		for k in parts + (1 if i == tops.size() - 2 else 0):
			var t := float(k) / parts
			var p := a.lerp(b, t) - Vector3(0, sin(t * PI) * a.distance_to(b) * 0.045, 0)
			if not l.pts.is_empty():
				l.long += p.distance_to(l.pts[-1])
			l.pts.append(p)
			l.at.append(l.long)
		_post(a, i == 0)
	l.mat = ShaderMaterial.new()
	l.mat.shader = Shader.new()
	l.mat.shader.code = LINE
	if l.wet:
		l.mat.set_shader_parameter("wet", Vector2(q.wet[0], q.wet[1]))
	_put(self, _rope(l), l.mat)
	lines[q.id] = l


## A forked post under the rope; at the hand's end a jar from which oil wells up into it.
func _post(top: Vector3, jar: bool) -> void:
	var foot := lv.height_at(top.x, top.z)
	var n := Node3D.new()
	add_child(n)
	n.position = Vector3(top.x, foot, top.z)
	n.rotation.y = randf() * TAU
	var high := top.y - foot
	var wood := Color(0.40, 0.35, 0.28)
	if high < 14.0:
		var trunk := _log(n, Vector3(0, high * 0.5 - 0.3, 0), high + 0.6, 0.0, 0.09, wood)
		trunk.basis = Basis(Vector3.BACK, 0.04)
		for s in [-1.0, 1.0]:
			var fork := _log(n, Vector3(0.09 * s, high + 0.04, 0), 0.34, 0.0, 0.05, wood)
			fork.basis = Basis(Vector3.BACK, -0.5 * s)
	if jar:
		var clay := StandardMaterial3D.new()
		clay.albedo_color = Color(0.46, 0.22, 0.12)
		clay.roughness = 0.7
		var pot := _put(n, turned([[0.0, 0.0], [0.24, 0.02], [0.42, 0.3], [0.40, 0.55], [0.2, 0.74], [0.18, 0.82], [0.27, 0.9], [0.2, 0.88], [0.0, 0.8]], 20), clay)
		pot.position = Vector3(0.45, 0, 0.1)


func _rope(l: Dictionary) -> ArrayMesh:
	const R := 0.055
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in l.pts.size():
		var way: Vector3 = (l.pts[mini(i + 1, l.pts.size() - 1)] - l.pts[maxi(i - 1, 0)]).normalized()
		var side := way.cross(Vector3.UP).normalized()
		var up := side.cross(way)
		for j in 7:
			var a := TAU * j / 6.0
			var o := side * cos(a) + up * sin(a)
			st.set_normal(o)
			st.set_tangent(Plane(way, 1.0))
			st.set_uv(Vector2(l.at[i], j / 6.0))
			st.add_vertex(l.pts[i] + o * R)
	for i in l.pts.size() - 1:
		for j in 6:
			var a: int = i * 7 + j
			for v in [a, a + 7, a + 1, a + 1, a + 7, a + 8]:
				st.add_index(v)
	return st.commit()


func point(l: Dictionary, m: float) -> Vector3:
	var i := clampi(l.at.bsearch(m), 1, l.at.size() - 1)
	return l.pts[i - 1].lerp(l.pts[i], clampf(inverse_lerp(l.at[i - 1], l.at[i], m), 0.0, 1.0))


# ------------------------------------------------------------------ fire
func top(b: Dictionary) -> Vector3:
	return b.n.position + Vector3(0, b.top, 0)


func burning(id: String) -> bool:
	return bowls.has(id) and bowls[id].burns


func _light(b: Dictionary, quiet := false) -> void:
	b.t = 0.0
	if b.burns:
		return
	b.burns = true
	if is_instance_valid(b.flame):
		b.flame.queue_free()
	b.flame = SliceFx.fire(b.size)
	b.n.add_child(b.flame)
	if b.d.look == "beacon": # a tall, broad flame that is read as burning from 60 m away
		var tall := SliceGlory.tail(2.2, 90, 1.0)
		b.flame.add_child(tall)
		b.flame.move_child(tall, 0)
		var halo := SliceGlory.put(b.flame, SliceGlory.quad(7.0), SliceGlory._glow(Color(1.0, 0.42, 0.10, 0.55)))
		halo.position.y = 1.2
		b.flame.move_child(halo, 0)
	b.flame.position.y = b.top
	var lamp: Light3D = b.flame.get_child(b.flame.get_child_count() - 1) as Light3D
	if lamp and b.d.look == "beacon": # seen over land and water
		lamp.omni_range = 22.0
		lamp.base_energy *= 1.5
	if not quiet:
		var at := top(b)
		SliceBits.of(lv).throw("glow", 60, at, {"dir": Vector3.UP, "spread": 50.0, "speed": [2.0, 9.0], "round": b.size * 0.5, "fall": 4.0, "drag": 1.2, "life": [0.6, 1.8], "size": [0.04, 0.12], "long": 1.4, "colours": [Color(3.0, 1.6, 0.4), Color(2.8, 0.8, 0.1)]})
		SliceBits.of(lv).star(at, b.size * 2.0, Color(3.2, 1.9, 0.6), 0.22)
		lv.audio.play_at("bolt", at, 2.0, 0.5)


func _dark(b: Dictionary) -> void:
	if not b.burns:
		return
	b.burns = false
	var f: Node3D = b.flame
	b.flame = null
	if is_instance_valid(f):
		for c in f.get_children():
			if c is GPUParticles3D:
				c.emitting = false
			else:
				c.queue_free()
		get_tree().create_timer(3.0).timeout.connect(f.queue_free)


## Every fire that throws light just now, for whoever asks about shadows: [{at, far}].
func lights() -> Array:
	var out := []
	for b in bowls.values():
		if b.burns:
			out.append({"at": top(b), "far": 24.0 if b.d.look == "beacon" else 16.0, "id": b.id})
	if not ring.is_empty():
		out.append({"at": ring.at + Vector3(0, 0.6, 0), "far": 18.0, "id": "ring"})
	return out


## Sets a line alight where the fire touched it. It runs both ways.
func _catch(l: Dictionary, m: float) -> void:
	if l.live_lo or l.live_hi or l.fade > 0.0 and l.fade < 0.6:
		return
	if _soaked(l, m):
		_hiss(point(l, m))
		_say("wet", "The rope is wet here. A fire beside it would dry it")
		return
	l.lo = m
	l.hi = m
	l.fade = 0.0
	l.live_lo = true
	l.live_hi = true
	lv.audio.play_at("bolt", point(l, m), -2.0, 0.9)


func _soaked(l: Dictionary, m: float) -> bool:
	return l.wet and m > float(l.d.wet[0]) and m < float(l.d.wet[1])


func _hiss(at: Vector3) -> void:
	SliceBits.of(lv).throw("puff", 18, at, {"dir": Vector3.UP, "spread": 40.0, "speed": [0.6, 2.0], "fall": -1.0, "drag": 1.0, "life": [0.8, 1.8], "size": [0.25, 0.6], "colours": [Color(0.75, 0.78, 0.8), Color(0.55, 0.58, 0.6)]})
	lv.audio.play_at("ward", at, -4.0, 1.7)


func _say(what: String, words: String) -> void:
	if not _told.has(what) or Time.get_ticks_msec() - _told[what] > 12000:
		_told[what] = Time.get_ticks_msec()
		lv.hud.toast(words)


func gifted(what: String, at: Vector3, _dir: Vector3, reach: float) -> void:
	if what == "agni":
		touched(at, reach, false)


## Fire has come down here: what stands close enough takes it.
func touched(at: Vector3, r: float, great: bool) -> void:
	for b in bowls.values():
		var p := top(b)
		if b.burns or Vector2(p.x - at.x, p.z - at.z).length() > r + 0.6 or absf(p.y - at.y) > 4.5:
			continue
		if b.d.great and not great:
			_say("great", "So small a flame goes out in the great bowl. It needs the whole length of a burning rope")
			continue
		_light(b)
	for l in lines.values():
		var best := INF
		var m := 0.0
		for i in l.pts.size():
			var o: float = l.pts[i].distance_to(at + Vector3(0, 0.5, 0))
			if o < best:
				best = o
				m = l.at[i]
		if best < r + 0.7:
			_catch(l, 0.0 if m < 2.5 else m)


# ------------------------------------------------------------------ the power, second step: a fire comes home and flies again
func own_span() -> float:
	return FAR if not held.is_empty() else SlicePowers.REACH.agni


func own_spots() -> Array:
	var out := []
	for b in bowls.values():
		if not b.burns and (not b.d.great or not held.is_empty()):
			out.append(top(b))
	if held.is_empty():
		for l in lines.values():
			if not l.live_hi and not l.live_lo and not burning(l.d.to):
				out.append(l.pts[0])
	return out


func _pointed(h: SliceHero, spot: Vector3) -> Dictionary:
	var by_mouse: bool = not lv.using_pad and lv.gifts.aim.fixed == Vector3.INF and lv.cam and not lv.gifts.pad.pointing()
	var best := 1.0
	var out := {}
	for b in bowls.values():
		var p := top(b)
		if Vector2(p.x - h.position.x, p.z - h.position.z).length() > FAR:
			continue
		var off := INF
		if by_mouse:
			if lv.cam.is_position_behind(p):
				continue
			var view := lv.get_viewport().get_visible_rect().size.y
			off = lv.cam.unproject_position(p + Vector3(0, 0.4, 0)).distance_to(lv.get_viewport().get_mouse_position()) / (view * 0.075)
		else:
			off = Vector2(p.x - spot.x, p.z - spot.z).length() / 3.6
		if off < best:
			best = off
			out = b
	return out


func own_plan(h: SliceHero) -> bool:
	_target = {}
	if step() < 2:
		return false
	var aim: SliceAim = lv.gifts.aim
	aim.point(FAR, 2.0)
	var b := _pointed(h, aim.spot)
	if held.is_empty():
		if b.is_empty() or not b.burns:
			return false
		_target = b
		aim.spot = top(b)
		return true
	if not b.is_empty() and not b.burns:
		_target = b
		aim.spot = top(b)
	else:
		aim.point(26.0, 2.0)
		aim.prey = lv.gifts._round(aim.spot, 4.6)
	return true


func own_show(h: SliceHero) -> void:
	var aim: SliceAim = lv.gifts.aim
	aim.area("ring", aim.spot, {"far": 1.7 if not _target.is_empty() else 4.6})
	var way := []
	for i in 25:
		way.append(_arc(lv.gifts._hand(h), aim.spot, i / 24.0))
	aim.lines([way], 0.2)


static func _arc(a: Vector3, b: Vector3, k: float) -> Vector3:
	return a.lerp(b, k) + Vector3(0, sin(k * PI) * (0.6 + a.distance_to(b) * 0.13), 0)


func own_cast(h: SliceHero) -> bool:
	if held.is_empty():
		_call(_target)
		return false
	var from: Vector3 = lv.gifts._hand(h)
	var to: Vector3 = lv.gifts.aim.spot
	_flying.append({"fx": SliceGlory.fireball(lv, from, 0.85), "from": from, "to": to, "t": 0.0, "secs": maxf(from.distance_to(to) / 24.0, 0.3), "bowl": _target})
	lv.audio.play_at("bolt", from, 3.0, 0.45)
	_drop()
	return true


func _call(b: Dictionary) -> void:
	_dark(b)
	SliceWonder.call_fire(lv, top(b), func() -> Vector3: return lv.hero.arsenal.hot_end(), func() -> void:
		if held.is_empty():
			_take(b))
	lv.audio.play_at("bolt", top(b), 2.0, 0.6)


func _drop() -> void:
	held = {}
	if is_instance_valid(_flame):
		_flame.end()
	if is_instance_valid(_fx):
		_fx.queue_free()


func _take(b: Dictionary) -> void:
	held = {"from": b.id}
	_fx = Node3D.new()
	lv.add_child(_fx)
	_fx.global_position = lv.hero.arsenal.hot_end()
	_flame = SliceWonder.held_fire(lv, _fx, Vector3.ZERO, 1.7)
	lv.audio.play_at("ward", lv.hero.position, 0.0, 0.7)
	SliceKeys.feel("agni")
	SliceBits.of(lv).wave(lv.hero.position, 3.0, Color(2.4, 0.8, 0.1), 0.45, true, 1.0)


# ------------------------------------------------------------------ third step: the ring of light
func own_held(h: SliceHero) -> void:
	if step() < 3:
		return
	if not ring.is_empty() and is_instance_valid(ring.n):
		ring.n.end()
	ring = {"n": SliceWonder.fire_ring(lv, h.position, 3.6, RING_SECS), "at": h.position, "t": 0.0}
	lv.audio.play_at("slam", h.position, 0.0, 0.7)
	for q in lv.gifts._round(h.position, 3.8):
		lv.gifts.ail(q, "fire", 5.0)
	lv.gifts.used.emit("agni_ring", h.position, Vector3.ZERO, 18.0)


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	if Engine.get_process_frames() % 20 == 0 and lv.gifts is SlicePowers and lv.gifts.ways.get("agni") != self and _far() < lv.gifts.ways.agni._far():
		var was: SliceExtra = lv.gifts.ways.agni
		if held.is_empty() and not was.held.is_empty(): # the flame in his mace goes with him from place to place
			held = was.held
			_fx = was._fx
			_flame = was._flame
			was.held = {}
			was._fx = null
			was._flame = null
		lv.gifts.ways["agni"] = self # several fire places in one level: the nearest answers him
	if not d.grows.is_empty() and lv.gifts is SlicePowers and step() < int(d.grows.to) and lv.story.holds(d.grows.when):
		lv.gifts.grow("agni", int(d.grows.to))
	for l in lines.values():
		_run(l, dt)
	for b in bowls.values():
		if b.burns:
			b.t += dt
			if is_instance_valid(b.flame) and float(b.d.secs) > 0.0: # the last ten seconds it sinks: he sees that time runs out
				b.flame.scale = Vector3.ONE * lerpf(0.35, 1.0, clampf((float(b.d.secs) - b.t) / 10.0, 0.0, 1.0))
			if float(b.d.secs) > 0.0 and b.t > float(b.d.secs) and not (on and b.id in d.all):
				_dark(b)
	for f in _flying.duplicate():
		f.t += dt
		var k := clampf(f.t / f.secs, 0.0, 1.0)
		f.fx.node.global_position = _arc(f.from, f.to, k)
		if k >= 1.0:
			_flying.erase(f)
			f.fx.node.queue_free()
			_arrived(f)
	if not held.is_empty() and is_instance_valid(_fx):
		_fx.global_position = lv.hero.arsenal.hot_end()
		lv.gifts.burns = maxf(lv.gifts.burns, 0.3) # whoever is struck with it burns
	if not ring.is_empty():
		ring.t += dt
		if ring.t > RING_SECS:
			ring = {}
	if not on and not d.out.is_empty() and not d.out.any(burning):
		finish()
	if not on and not d.all.is_empty() and d.all.all(burning):
		finish()
		for id in d.all: # they have done it: now they burn on
			bowls[id].t = 0.0


## Where the sign hovers: over a false fire that still burns, or over the end of the first rope whose bowl is dark.
func sign_at() -> Vector3:
	for id_ in d.out:
		if burning(id_):
			return top(bowls[id_])
	for id_ in d.all:
		if not burning(id_):
			for l in lines.values():
				if l.d.to == id_:
					return l.pts[0]
			return top(bowls[id_])
	return super()


func _arrived(f: Dictionary) -> void:
	var at: Vector3 = f.to
	if not f.bowl.is_empty():
		_light(f.bowl)
		touched(at, 1.5, true)
		return
	SliceGlory.blaze(lv, at, 4.6)
	lv.ground_impact(at, 1.8)
	lv.kick(0.5)
	for q in lv.gifts._round(at, 4.6):
		lv.gifts._blow(q, 70.0, at, 3.0, "down" if not q.heavy() else "", 45.0)
		lv.gifts.ail(q, "fire", 8.0)
	touched(at, 4.0, true)
	lv.gifts.used.emit("agni_great", at, Vector3.ZERO, 4.6)
	lv.noise(at, SliceSenses.FIGHT)


func _run(l: Dictionary, dt: float) -> void:
	if l.wet:
		for b in bowls.values():
			if b.burns and l.id in b.d.dries:
				if l.dry == 0.0:
					_hiss(point(l, (float(l.d.wet[0]) + float(l.d.wet[1])) * 0.5))
				l.dry += dt / DRY
				l.mat.set_shader_parameter("soak", 1.0 - l.dry)
				if fmod(l.dry * DRY, 0.8) < dt:
					SliceBits.of(lv).throw("puff", 5, point(l, randf_range(l.d.wet[0], l.d.wet[1])), {"dir": Vector3.UP, "spread": 20.0, "speed": [0.4, 1.2], "fall": -0.6, "drag": 0.8, "life": [0.8, 1.6], "size": [0.2, 0.5], "colours": [Color(0.75, 0.78, 0.8)]})
				if l.dry >= 1.0:
					l.wet = false
	if l.live_hi:
		l.hi += PACE * dt
		if _soaked(l, l.hi):
			l.live_hi = false
			_hiss(point(l, l.hi))
			_say("wet", "The rope is wet here. A fire beside it would dry it")
		elif l.hi >= l.long:
			l.hi = l.long
			l.live_hi = false
			if bowls.has(l.d.to):
				_light(bowls[l.d.to])
	if l.live_lo:
		l.lo -= PACE * dt
		if _soaked(l, l.lo) or l.lo <= 0.0:
			l.lo = maxf(l.lo, 0.0)
			l.live_lo = false
	var live: bool = l.live_lo or l.live_hi
	for i in 2:
		var runs: bool = l.live_hi if i == 0 else l.live_lo
		if runs and l.fx.size() <= i:
			var n := Node3D.new()
			add_child(n)
			n.add_child(SliceGlory.tail(0.75, 60, 0.7))
			SliceGlory.shine(n, Vector3.ZERO, Color(1.0, 0.55, 0.2), 3.2, 8.0)
			SliceGlory.put(n, SliceGlory.quad(1.5), SliceGlory._glow(Color(1.0, 0.42, 0.10, 0.6)))
			l.fx.append(n)
		if l.fx.size() > i:
			l.fx[i].visible = runs
			(l.fx[i].get_child(0) as GPUParticles3D).emitting = runs
			if runs:
				l.fx[i].global_position = point(l, l.hi if i == 0 else l.lo)
	if not live and l.hi > -5.0:
		l.fade += dt / 5.0
		if l.fade >= 1.0:
			l.hi = -9.0
			l.lo = -9.0
			l.fade = 0.0
	l.mat.set_shader_parameter("burn", Vector2(l.lo, l.hi))
	l.mat.set_shader_parameter("fade", l.fade)


func again() -> void:
	_drop()


## How far he is from the nearest rope or bowl of this place.
func _far() -> float:
	var p := lv.hero.position
	var best := INF
	for l in lines.values():
		best = minf(best, l.pts[0].distance_squared_to(p))
	for b in bowls.values():
		best = minf(best, b.n.position.distance_squared_to(p))
	return best


# ------------------------------------------------------------------ the test robot (tests/walk_tests.gd)
func robot(w: Object, m: SliceTask) -> bool:
	if not m.id in d.opens:
		return false
	var h := lv.hero
	var fire := func(p: Vector3) -> void:
		lv.gifts.aim.fixed = p
		lv.gifts.use(h)
		lv.gifts.aim.fixed = Vector3.INF
		await w.t._frames(50)
	for id_ in d.out: # a false fire is called home, and thrown where it harms nobody
		if burning(id_):
			await w._go(top(bowls[id_]) + Vector3(-4.0, 0, 0), 2.5)
			await fire.call(top(bowls[id_]))
			for i in 60: # until the flame has come to him
				if not held.is_empty():
					break
				await w.t._frames(5)
			await w.t._frames(20)
			await fire.call(top(bowls[id_]) + Vector3(18.0, -2.0, 0))
			await w.t._frames(30)
	for turn in 3:
		if on or d.all.is_empty():
			break
		for l in lines.values(): # dry first
			for b in bowls.values():
				if l.wet and l.id in b.d.dries:
					await w._go(b.n.position + Vector3(-3.5, 0, 0), 1.5)
					if not b.burns:
						await fire.call(top(b))
					while l.wet and b.burns:
						await w.t._frames(5)
		var order := lines.values().filter(func(l): return l.d.to in d.all)
		order.sort_custom(func(a, b): return a.long > b.long)
		var gone := 0.0
		for i in order.size():
			var l: Dictionary = order[i]
			await w._go(l.pts[0] + Vector3(-1.5, 0, 0), 2.5)
			if i > 0: # not too soon: the shorter one would burn out first
				while gone + l.long / PACE < order[0].long / PACE and order[0].live_hi:
					gone += 5.0 / 60.0
					await w.t._frames(5)
			await fire.call(l.pts[0])
			gone += 50.0 / 60.0
		if step() >= 2: # where no rope leads, a fire is carried
			for id_ in d.all:
				if lines.values().any(func(l): return l.d.to == id_):
					continue
				for b in bowls.values(): # nothing burns that he could take: he lights the driftwood again
					if not b.d.great and not b.burns and held.is_empty():
						await w._go(b.n.position + Vector3(-3.5, 0, 0), 1.5)
						await fire.call(top(b))
						await w.t._frames(40)
				for b in bowls.values():
					if b.burns and not b.id in d.all and held.is_empty():
						await fire.call(top(b))
						for i in 60:
							if not held.is_empty():
								break
							await w.t._frames(5)
				await fire.call(top(bowls[id_]))
		for i in 260:
			if on:
				break
			await w.t._frames(5)
	w.t._check(on, "%s: the fires burn together" % m.id)
	await w.t._frames(10)
	return true


func memory() -> Dictionary:
	return {"on": on, "dry": lines.values().filter(func(l): return not l.wet).map(func(l): return l.id)}


func recall(m: Dictionary) -> void:
	super.recall(m)
	for id in m.get("dry", []):
		if lines.has(id):
			lines[id].wet = false
			lines[id].mat.set_shader_parameter("soak", 0.0)
	if on:
		for id in d.all:
			_light(bowls[id], true)
		for id in d.out:
			_dark(bowls[id])
