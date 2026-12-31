extends "res://slice/extras/great_leap.gd"
## Hanuman fetches the mountain of herbs (The Road of the Wounded, its beginning; Valmiki's Ramayana, Yuddha Kanda 74): one leap by night
## over the sea and over the hills of Kishkindha to the snow. The mountain hides its herbs: each light goes out when he comes near.
## Three rounds, three lights; then he takes the whole peak with both arms.  at, yaw, when, who, size, says as in great_leap.gd.
##   moments of "says": press, sea, hills, snow, hides, dark, lifts, home

const FAR := 11 ## acts of its own, after those of great_leap
const HILLS := 12
const SNOW := 13
const ROUNDS := 14
const GRIP := 15
const HOME := 16
const NAMED := {FAR: "far", HILLS: "hills", SNOW: "snow", ROUNDS: "rounds", GRIP: "grip", HOME: "home"}

const LAND := 1000.0 ## along his course: here the coast begins
const COLD := 2150.0 ## and here the snow
const PEAK := 3120.0 ## the mountain that shines stands here
const END := 3560.0
const ROUND := 92.0 ## how far from its middle he flies round it
const TALL := 104.0
const FOOT := 14.0
const LIFT := 3.4 ## seconds he pulls
const LIGHTS := [[0.54, 34.0], [-4.46, 66.0], [-10.06, 46.0]] ## the turn at which he comes to it, its height
const HERBS := [Color(1.0, 0.86, 0.45), Color(0.55, 1.0, 0.78), Color(1.0, 0.62, 0.72), Color(0.62, 0.86, 1.0)]

var turn_ := PI ## his way round the mountain
var wide := ROUND
var found := 0 ## lights that have gone out before him
var _hill := FastNoiseLite.new()
var _mountain: Node3D
var _glows: Array = [] ## {n, light, on}
var _grip := 0.0
var _rises := 0.0
var _snowing := 0.0


func begin() -> void:
	super()
	_hill.seed = 31
	_hill.frequency = 0.006


func part() -> String:
	return NAMED[act] if NAMED.has(act) else super()


func _start() -> void:
	super()
	lv.weather.hold = ["night", "clear", 1.0]
	_build_land()


func _leap() -> void:
	super()
	for q in _trees: # nobody's trees go with him tonight
		q.n.queue_free()
	_trees.clear()


func tick(dt: float) -> void:
	if act <= RISE:
		super(dt)
		if act == SEA:
			_go(FAR)
		return
	if act == OVER:
		return
	_t += dt
	_all += dt
	_speak(dt)
	match act:
		FAR, HILLS, SNOW: _travels(dt)
		ROUNDS: _round(dt)
		GRIP: _pulls(dt)
		HOME: _bears(dt)
	if act == OVER:
		return
	_heaven(dt)
	_draw_man(dt)
	_picture(dt)
	var h := lv.hero
	h.position = man.position
	h.mover.pos = man.position
	h.invuln = 1.0
	_veil.color.a = maxf(0.0, _veil.color.a - dt * 0.7)


# ------------------------------------------------------------------ the land in the north
## How high it lies there: x along his course, z to the right. A river valley runs up through the hills, a pass through the snow.
func high(x: float, z: float) -> float:
	var n := _hill.get_noise_2d(x, z) * 0.5 + 0.5
	var fine := _hill.get_noise_2d(x * 4.0 + 90.0, z * 4.0) * 0.5 + 0.5
	var bend := sin(x * 0.008) * 16.0
	var off := smoothstep(14.0, 90.0, absf(z - bend))
	var coast := smoothstep(LAND, LAND + 130.0, x + (n - 0.5) * 120.0)
	var hills := -9.0 + coast * (11.0 + off * (n * 62.0 + fine * 12.0))
	var cold := smoothstep(COLD - 260.0, COLD + 260.0, x)
	var peaks := pow(smoothstep(30.0, 210.0, absf(z - bend * (1.0 - cold))), 1.2) * (70.0 + n * 130.0) + absf(fine - 0.5) * 34.0 * off + 12.0
	var y := lerpf(hills, peaks, cold)
	var round_ := Vector2(x - PEAK, z).length() # the mountain stands free, and between two peaks
	if round_ < 230.0:
		y = lerpf(minf(y, FOOT + absf(fine - 0.5) * 8.0), y, smoothstep(120.0, 230.0, round_))
	for side in [-1.0, 1.0]:
		y = maxf(y, 215.0 - Vector2(x - PEAK - 40.0, z - side * 235.0).length() * 1.25 + (fine - 0.5) * 40.0)
	return y + SliceCountry.WATER


func _build_land() -> void:
	const STEP := 13.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var nx := int((END - LAND + 160.0) / STEP)
	var nz := 46
	var pts := {}
	for i in nx + 1:
		for j in nz + 1:
			var x := LAND - 80.0 + i * STEP + sin(j * 12.9 + i * 4.1) * 2.6
			var z := (j - nz * 0.5) * STEP * (1.0 + absf(j - nz * 0.5) * 0.018) + cos(i * 7.7 + j * 3.3) * 2.6
			pts[Vector2i(i, j)] = Vector3(x, high(x, z), z)
	for i in nx:
		for j in nz:
			var a: Vector3 = pts[Vector2i(i, j)]
			var b: Vector3 = pts[Vector2i(i + 1, j)]
			var c: Vector3 = pts[Vector2i(i + 1, j + 1)]
			var e: Vector3 = pts[Vector2i(i, j + 1)]
			if maxf(maxf(a.y, b.y), maxf(c.y, e.y)) < SliceCountry.WATER - 2.0:
				continue
			for tri in ([[a, b, c], [a, c, e]] if (i + j) % 2 == 0 else [[a, b, e], [b, c, e]]):
				var mid: Vector3 = (tri[0] + tri[1] + tri[2]) / 3.0
				var steep := 1.0 - absf((tri[1] - tri[0]).cross(tri[2] - tri[0]).normalized().y)
				var white := smoothstep(COLD - 200.0, COLD + 60.0, mid.x + mid.y * 1.5)
				var col := Color(0.13, 0.24, 0.12).lerp(Color(0.20, 0.30, 0.13), fposmod(mid.x * 0.37 + mid.z * 0.73, 1.0)).lerp(Color(0.27, 0.24, 0.21), smoothstep(0.24, 0.42, steep))
				col = col.lerp(Color(0.86, 0.88, 0.92).lerp(Color(0.42, 0.42, 0.47), smoothstep(0.42, 0.72, steep) * 0.75), white)
				for v in tri:
					st.set_color(col)
					st.add_vertex(at(v))
	st.generate_normals()
	var stuff := StandardMaterial3D.new()
	stuff.vertex_color_use_as_albedo = true
	stuff.vertex_color_is_srgb = true
	stuff.roughness = 0.95
	stuff.cull_mode = BaseMaterial3D.CULL_DISABLED
	var land := SliceSeaWonders._mi(self, st.commit(), stuff)
	land.name = "Land"
	land.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_woods()
	_build_mountain()


func _woods() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var some := {"k_mango": [], "k_peepal": []}
	for t in 1500:
		var x := rng.randf_range(LAND + 60.0, COLD - 60.0)
		var z := rng.randf_range(-190.0, 190.0) * rng.randf_range(0.3, 1.0)
		var y := high(x, z)
		if y < SliceCountry.WATER + 2.0 or absf(high(x + 3.0, z) - y) + absf(high(x, z + 3.0) - y) > 3.4:
			continue
		some[["k_mango", "k_peepal"][t % 2]].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.5)), at(Vector3(x, y - 0.8, z))))
	for kind in some:
		_many(self, kind, some[kind])


func _many(on_: Node3D, kind: String, places: Array) -> void:
	var e := SliceSeaWonders.tree_parts(lv, kind)
	for q in e.parts:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = q[0]
		mm.instance_count = places.size()
		for i in places.size():
			mm.set_instance_transform(i, places[i] * Transform3D(Basis().scaled(Vector3.ONE * 8.0 / float(e.h)), Vector3.ZERO) * (q[1] as Transform3D))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		on_.add_child(mi)


## How far the rock reaches out at a height (0 foot, 1 top) and in a direction.
func _girth(k: float, a: float) -> float:
	var ridge := _hill.get_noise_3d(cos(a) * 95.0, k * 150.0, sin(a) * 95.0)
	return lerpf(58.0, 13.0, pow(k, 0.72)) * (1.0 + ridge * 0.42 + 0.07 * sin(a * 5.0 + k * 4.0))


func _build_mountain() -> void:
	_mountain = Node3D.new()
	add_child(_mountain)
	_mountain.position = at(Vector3(PEAK, SliceCountry.WATER + FOOT, 0))
	const RINGS := 15
	const SIDES := 34
	var p := func(r: int, s: int) -> Vector3:
		var k := (r - 2) / float(RINGS - 2)
		var a := TAU * s / SIDES + (0.09 if r % 2 else 0.0)
		if k < 0.0: # under the ground: what comes out with it, rough and narrower
			return Vector3(cos(a), 0, sin(a)) * _girth(0.0, a) * (0.86 if r == 1 else 0.5) + Vector3.UP * (-13.0 if r == 1 else -24.0 + 4.0 * sin(s * 2.4))
		return Vector3(cos(a), 0, sin(a)) * _girth(k, a) + Vector3.UP * (k * TALL + sin(s * 1.7 + r) * 2.4)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var top := Vector3(0, TALL + 9.0, 0)
	for r in RINGS + 1:
		for s in SIDES:
			var a: Vector3 = p.call(r, s)
			var b: Vector3 = p.call(r, (s + 1) % SIDES)
			var tris: Array = [[a, top, b]] if r == RINGS else [[a, p.call(r + 1, s), p.call(r + 1, (s + 1) % SIDES)], [a, p.call(r + 1, (s + 1) % SIDES), b]]
			for tri in tris:
				var up := absf((tri[1] - tri[0]).cross(tri[2] - tri[0]).normalized().y)
				var col := Color(0.34, 0.33, 0.36).lerp(Color(0.16, 0.34, 0.18), smoothstep(0.24, 0.46, up)) if r >= 2 else Color(0.25, 0.19, 0.14)
				for v in tri:
					st.set_color(col)
					st.add_vertex(v)
	for s in SIDES: # its underside, where he holds it
		for v in [p.call(0, s), p.call(0, (s + 1) % SIDES), Vector3(0, -21.0, 0)]:
			st.set_color(Color(0.36, 0.27, 0.20))
			st.add_vertex(v)
	st.generate_normals()
	var stuff := StandardMaterial3D.new()
	stuff.vertex_color_use_as_albedo = true
	stuff.vertex_color_is_srgb = true
	stuff.roughness = 0.9
	stuff.cull_mode = BaseMaterial3D.CULL_DISABLED
	SliceSeaWonders._mi(_mountain, st.commit(), stuff).name = "Rock"
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var trees: Array = []
	for i in 110:
		var k := pow(rng.randf(), 1.3) * 0.86
		var a := rng.randf() * TAU
		trees.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.6, 1.1)), Vector3(cos(a), 0, sin(a)) * (_girth(k, a) - 1.8) + Vector3.UP * (k * TALL - 1.0)))
	_many(_mountain, "k_peepal", trees)
	# the herbs: four kinds, all over it, and thick where the three lights are
	for g in LIGHTS.size() + 1:
		var node := Node3D.new()
		_mountain.add_child(node)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		var ball := SphereMesh.new()
		ball.radius = 0.42
		ball.height = 0.84
		ball.radial_segments = 6
		ball.rings = 3
		mm.mesh = ball
		mm.instance_count = 150 if g == LIGHTS.size() else 95
		var mid := Vector3.ZERO
		for i in mm.instance_count:
			var a := rng.randf() * TAU
			var y := rng.randf_range(4.0, TALL * 0.92)
			if g < LIGHTS.size():
				a = float(LIGHTS[g][0]) - 0.12 + rng.randfn(0.0, 0.2)
				y = float(LIGHTS[g][1]) - 4.0 + rng.randfn(0.0, 7.0)
			# the mountain's own x is his course, its z the side: turned into the world as at() does
			var way := _ahead * cos(a) + _side * sin(a)
			var spot := way * (_girth(clampf(y / TALL, 0.0, 1.0), atan2(way.z, way.x)) + 0.5) + Vector3.UP * y
			mid += spot / mm.instance_count
			mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.5, 1.5)), spot))
			mm.set_instance_color(i, HERBS[i % 4])
		var shine := StandardMaterial3D.new()
		shine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		shine.vertex_color_use_as_albedo = true
		shine.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		shine.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		shine.albedo_color = Color(1.7, 1.7, 1.7)
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = shine
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(mi)
		var lamp := OmniLight3D.new()
		lamp.light_color = Color(1.0, 0.88, 0.6)
		lamp.omni_range = 62.0 if g < LIGHTS.size() else 150.0
		lamp.light_energy = 0.0
		lamp.position = mid * Vector3(1.45, 1, 1.45) if g < LIGHTS.size() else Vector3(0, TALL + 34.0, 0)
		node.add_child(lamp)
		_glows.append({"lamp": lamp, "stuff": shine, "k": 1.0, "full": 7.0 if g < LIGHTS.size() else 3.0, "want": 1.0, "mid": mid})


func _shine(dt: float) -> void:
	for i in _glows.size():
		var g: Dictionary = _glows[i]
		g.k = move_toward(g.k, g.want, dt * (1.1 if g.want < g.k else 0.5))
		var beat: float = g.k * (0.88 + 0.12 * sin(_all * 2.1 + i * 1.7))
		g.lamp.light_energy = g.full * beat
		g.lamp.visible = g.k > 0.01
		g.stuff.albedo_color = Color(1.7, 1.7, 1.7) * beat


# ------------------------------------------------------------------ the way there
func _travels(dt: float) -> void:
	_fly(dt)
	var under := maxf(high(pos.x, pos.z), high(pos.x + pace * 0.9, pos.z)) + (15.0 if act == HILLS else 6.0)
	if pos.x > LAND - 40.0 and pos.y < under:
		pos.y = lerpf(pos.y, under, 1.0 - exp(-dt * 5.0))
		vel.y = maxf(vel.y, 0.0)
	_shine(dt)
	match act:
		FAR:
			if pos.x > LAND - 60.0:
				_go(HILLS)
				say("hills")
				lv.hud.toast("Below him the woods of Kishkindha are asleep")
				_lay_winds(pos.x + 120.0, 5)
		HILLS:
			if pos.x > COLD - 80.0:
				_go(SNOW)
				say("snow")
				lv.hud.toast("The snow of the north. Between two peaks a mountain shines")
				_lay_winds(pos.x + 90.0, 3)
		SNOW:
			_snowing = minf(1.0, _snowing + dt * 0.3)
			var near := smoothstep(PEAK - 420.0, PEAK - ROUND - 30.0, pos.x)
			pos.z = lerpf(pos.z, 0.0, near * (1.0 - exp(-dt * 3.0)))
			pos.y = lerpf(pos.y, 46.0, near * (1.0 - exp(-dt * 2.0)))
			pace = lerpf(pace, 36.0, near * (1.0 - exp(-dt * 3.0)))
			if pos.x > PEAK - ROUND - 8.0:
				_begin_rounds()
	if _snowing > 0.0 and Engine.get_process_frames() % 2 == 0:
		_flakes()


func _flakes() -> void:
	SliceBits.of(lv).throw("glow", 4, _eye + (_look - _eye).normalized() * randf_range(9.0, 34.0) + Vector3(randf_range(-16, 16), randf_range(0, 12), randf_range(-16, 16)), {"dir": Vector3.DOWN, "spread": 40.0, "speed": [1.0, 3.0], "round": 5.0, "fall": 0.4, "drag": 0.4, "life": [1.6, 2.8], "size": [0.05, 0.12], "colours": [Color(0.85, 0.92, 1.0, 0.8)]})


# ------------------------------------------------------------------ three times round it
func _begin_rounds() -> void:
	_go(ROUNDS)
	turn_ = PI
	wide = ROUND + 8.0
	pos.x = PEAK - wide
	for w in _winds:
		w.n.visible = false
	lv.hud.toast("The herbs are up there, where it shines")


## Always the same way round: turn_ goes down, the mountain is at his left hand.
func _round(dt: float) -> void:
	var s := _stick()
	size = lerpf(size, 1.6, 1.0 - exp(-dt * 0.8))
	pace = lerpf(pace, 36.0, 1.0 - exp(-dt * 1.4))
	vel.y = lerpf(vel.y, s.y * 20.0, 1.0 - exp(-dt * 3.0))
	pos.y = clampf(pos.y + vel.y * dt, FOOT + 8.0, FOOT + TALL + 8.0)
	wide = clampf(wide - s.x * 24.0 * dt, 68.0, 112.0)
	turn_ -= pace / wide * dt
	pos.x = PEAK + cos(turn_) * wide
	pos.z = sin(turn_) * wide
	vel.x = 0.0
	vel.z = s.x * 14.0
	_shine(dt)
	if Engine.get_process_frames() % 2 == 0:
		_flakes()
	lv.guide.steps(["Fly to the lights on the mountain:  [move]  and  [s_jump]  up,  %s  down" % ("[s_dodge]" if SliceKeys.pad else "[s_crouch]")], 0)
	if found < LIGHTS.size():
		var g: Dictionary = _glows[found]
		var spot: Vector3 = _mountain.position + g.mid
		var off := absf(angle_difference(turn_, LIGHTS[found][0]))
		if off < 0.55 and absf(spot.y - man.position.y) < 13.0 and g.want > 0.0: # and it hides from him
			g.want = 0.0
			found += 1
			lv.audio.tone("bell", -6.0, 0.9 - 0.12 * found)
			lv.hud.toast(["The light went out as he came near", "It hides from him again", "Now the whole mountain is dark"][found - 1])
			if found == LIGHTS.size():
				_glows[found].want = 0.0
				_t = 0.0
				say("dark")
			else:
				say("hides")
	elif _t > 3.6 and cos(turn_) < -0.8:
		_begin_grip()


func sign_at() -> Vector3:
	return _mountain.position + _glows[found].mid if act == ROUNDS and found < LIGHTS.size() else _from


# ------------------------------------------------------------------ with both arms
func _begin_grip() -> void:
	_go(GRIP)
	_grip = 0.0
	_veil.color.a = 0.75
	size = 8.0
	pos = Vector3(PEAK - _girth(0.0, atan2((-_ahead).z, (-_ahead).x)) - 7.0, SliceCountry.WATER + FOOT, 0.0)
	vel = Vector3.ZERO
	_fresh = true
	say("lifts")


func _pulls(dt: float) -> void:
	size = lerpf(size, 11.0, 1.0 - exp(-dt * 0.5))
	pos.y = maxf(SliceCountry.WATER + FOOT - 2.0, high(pos.x, pos.z))
	var held := Input.is_action_pressed("s_interact")
	_grip = clampf(_grip + (dt if held else -dt * 0.6), 0.0, LIFT)
	lv.guide.hold("s_interact", "Lift the mountain", _grip / LIFT)
	var k := _grip / LIFT
	_mountain.position = at(Vector3(PEAK, SliceCountry.WATER + FOOT + 5.0 * k * k, 0)) + (Vector3(randf() - 0.5, 0, randf() - 0.5) * 0.5 * k if held else Vector3.ZERO)
	if held:
		lv.kick(0.06 + 0.3 * k)
		if Engine.get_process_frames() % 5 == 0:
			var a := randf() * TAU
			SliceFx.burst(lv, _mountain.position + Vector3(cos(a) * 56.0, 2.0, sin(a) * 56.0), "dust", Vector3.UP, 5.0)
			SliceBits.of(lv).throw("puff", 4, man.position + _side * randf_range(-22.0, 22.0) + _ahead * 7.0, {"spread": 40.0, "speed": [3.0, 9.0], "round": 5.0, "fall": 3.0, "drag": 0.8, "life": [1.0, 2.0], "size": [1.0, 3.0], "colours": [Color(0.7, 0.72, 0.78), Color(0.5, 0.46, 0.42)]})
		if randf() < dt * 3.0:
			lv.audio.play_at("slam", man.position, -2.0, 0.35)
	if k >= 1.0:
		_go(HOME)
		_rises = 0.0
		lv.kick(1.0)
		lv.audio.play_at("slam", man.position, 5.0, 0.3)
		lv.audio.tone("roar", -2.0, 0.55)
		say("home")
		_veil.color.a = 0.5
		_fresh = true


## He bears it over his head and flies home with it, and the herbs shine again.
func _bears(dt: float) -> void:
	size = 11.0
	_rises += dt
	for g in _glows:
		g.want = 1.0
	_shine(dt)
	var up := 6.0 * _rises * _rises * 0.5 if _rises < 3.0 else 27.0 + 18.0 * (_rises - 3.0)
	vel = Vector3(-14.0 * smoothstep(1.5, 5.0, _rises), 0, 0)
	pos.x += vel.x * dt
	if _rises <= dt * 1.5:
		pos.x = PEAK
	pos.y = SliceCountry.WATER + FOOT - 14.0 + up
	_mountain.position = at(Vector3(pos.x, pos.y + 20.0 + 2.05 * size, 0))
	if _rises < 4.0 and Engine.get_process_frames() % 3 == 0:
		SliceBits.of(lv).throw("puff", 3, _mountain.position + Vector3(randf_range(-40, 40), -14.0, randf_range(-40, 40)), {"dir": Vector3.DOWN, "spread": 20.0, "speed": [2.0, 7.0], "round": 6.0, "fall": 9.0, "drag": 0.3, "life": [1.2, 2.2], "size": [0.8, 2.6], "colours": [Color(0.42, 0.34, 0.28), Color(0.6, 0.62, 0.68)]})
	if _rises > 6.6 and not on:
		lv.world.flung = false
		lv.hud.scene(false)
		lv.hud.board.visible = false
		lv.hud.coach.visible = false
		finish()
	if _rises > 12.0:
		_go(OVER)
		lv.hud.fade_to(1.0, 1.0)


# ------------------------------------------------------------------ how it looks
func _heaven(dt: float) -> void:
	super(dt)
	SliceSeaWonders.cloud_light(Color(0.42, 0.50, 0.70), Color(0.13, 0.17, 0.29), (lv.get_node("Sun") as Node3D).global_basis.z)
	for q in _clouds:
		q.n.visible = q.n.visible and act < SNOW and q.p.x < LAND + 500.0


func _way_round() -> Vector3:
	return (_ahead * sin(turn_) - _side * cos(turn_)).normalized()


func _draw_man(dt: float) -> void:
	if act in [GRIP, HOME]:
		var facing := _ahead if act == GRIP else -_ahead
		man.transform = Transform3D(Basis(Vector3.UP, atan2(facing.x, facing.z)).scaled(Vector3.ONE * size), at(pos))
		man.play_clip("Mountain_Strain" if act == GRIP else "Mountain_Bear", 0.4)
		return
	if act != ROUNDS:
		super(dt)
		return
	var way := _way_round()
	_bank = lerpf(_bank, 0.5 + vel.z * 0.03, 1.0 - exp(-dt * 3.0))
	_pitch = lerpf(_pitch, PI * 0.5 - atan2(vel.y, 36.0) * 0.9 - 0.16, 1.0 - exp(-dt * 4.0))
	var b := Basis(Vector3.UP, atan2(way.x, way.z)) * Basis(Vector3.BACK, _bank) * Basis(Vector3.RIGHT, _pitch)
	var mid := Vector3(0, 0.95, 0) * size
	man.transform = Transform3D(b.scaled(Vector3.ONE * size), at(pos) + mid - b * mid)
	man.play_clip("Soar", 0.3)


func _picture(dt: float) -> void:
	if act not in [ROUNDS, GRIP, HOME]:
		super(dt)
		return
	var here := man.position + Vector3(0, 0.95 * size, 0)
	var eye: Vector3
	var look: Vector3
	var fov := 58.0
	var soft := 6.0
	match act:
		ROUNDS: # behind him and a little outside: the mountain fills the left
			var way := _way_round()
			var out := (_ahead * cos(turn_) + _side * sin(turn_)).normalized()
			eye = here - way * 13.0 + out * 11.0 + Vector3(0, 3.0, 0)
			look = here + way * 15.0 - out * 21.0 + Vector3(0, 1.5, 0)
		GRIP: # low behind him, the whole mountain over him
			eye = here - _ahead * (58.0 - 6.0 * _grip / LIFT) + _side * 30.0 + Vector3(0, -4.0, 0)
			look = here + _ahead * 26.0 + Vector3(0, 27.0, 0)
			fov = 62.0
			soft = 2.0
		HOME: # from the pass he came through: he rises and comes towards the picture
			eye = at(Vector3(PEAK - 205.0, 0, 34.0))
			eye.y = maxf(SliceCountry.WATER + 44.0, high(PEAK - 205.0, 34.0) + 8.0)
			look = here + Vector3(0, 30.0, 0)
			fov = 60.0
			soft = 2.0
	eye.y = maxf(eye.y, SliceCountry.WATER + FOOT + 2.0)
	var k := 1.0 if _fresh else 1.0 - exp(-dt * soft)
	_eye = _eye.lerp(eye, k)
	_look = _look.lerp(look, k)
	_fresh = false
	lv.frame_shot(_eye, _look, fov, 1.0, 99.0)
