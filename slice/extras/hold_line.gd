extends SliceExtra
## The host runs away from Kumbhakarna, and Angada makes a line of those who stand (chapter 10, The Waking Giant).
## He takes a runner by the arm: that one runs to the line of old spears, plants his feet and spreads his arms. Whoever
## runs into him stops too. A man alone is swept along after `alone` seconds; he holds when his arms meet the rock, or
## somebody who holds. Where the way is shut the stream turns to what is still open. No gap left: the host stands.
##   {"do": "hold_line", "id", "at": [x, z] middle of the line, "wide": metres from rock to rock, "way": [x, z] where they run to,
##    "when": [facts], "pace": m/s, "run": how far left and right of the middle they come, "n": how many at a time,
##    "bears": every so many-th is a bear (0: none), "rocks": [[from, to, [facts]], ...] what stands fast in the middle,
##    "says": [words of the runners], "hint": a word when the first one is swept away, "opens": [step]}

const MAN := 3.7 ## metres he holds to each side
const BEAR := 5.8
const TOUCH := 0.45 ## so far apart their hands still meet
const CATCH := 2.8
const NEAR := 7.0 ## metres before and behind the line from where one can still be led to it
const LEAST := 0.7 ## a gap that nobody fits through

var way := Vector3.BACK
var side := Vector3.RIGHT
var runs: Array = [] ## {node, u, v, to, bear, rate}
var men: Array = [] ## {node, u, v, bear, t, firm, state: "comes" | "holds" | "swept"}
var crowd: Array = [] ## those who ran into the line, and stay
var strip: MeshInstance3D
var _pick := {}
var _wait := 0.0
var _word := 3.0
var _said := {}
var _shut := 0.0
var _n := 0
var _shown := false
var _seen := 0.0


func first() -> Dictionary:
	return {"wide": 20.0, "way": [0, -1], "when": [], "pace": 4.4, "run": 99.0, "n": 14, "bears": 0, "rocks": [], "alone": 8.0, "far": 30.0, "says": [], "hint": "", "crowd": 14}


func keeps_clear(x: float, z: float) -> bool:
	var w := Vector2(d.way[0], d.way[1]).normalized()
	var p := Vector2(x - d.at[0], z - d.at[1])
	return absf(p.dot(w)) < 9.0 and absf(p.dot(Vector2(w.y, -w.x))) < d.wide * 0.5 + 1.0


func begin() -> void:
	way = Vector3(d.way[0], 0, d.way[1]).normalized()
	side = Vector3(way.z, 0, -way.x)
	# where the line runs: spears of an older battle, left standing in the ground
	var k := -float(d.wide) * 0.5 + 1.2
	var i := 0
	while k < d.wide * 0.5 - 0.6:
		if not _rock_at(k):
			var m := SliceMason.new()
			var lean := Vector3(sin(i * 2.4) * 0.22, 1.25 + 0.35 * sin(i * 1.7), cos(i * 3.1) * 0.22)
			m.bar("wood", Vector3(0, -0.35, 0), lean, 0.03, 5)
			if i % 3 == 0:
				m.box("red", lean * 0.62 + Vector3(0.0, 0, 0), Vector3(0.05, 0.46, 0.42), 0.3, i * 1.3)
			else:
				m.turned("iron", lean, [[0.05, -0.04], [0.06, 0.04], [0.0, 0.3]], 4)
			var n := Node3D.new()
			add_child(n)
			n.global_position = place(k, 0.5)
			m.put(n, 60.0)
		k += 2.9
		i += 1
	strip = MeshInstance3D.new()
	strip.mesh = ImmediateMesh.new()
	strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.no_depth_test = false
	strip.material_override = mat
	strip.top_level = true
	add_child(strip)
	strip.global_transform = Transform3D()


func _rock_at(u: float) -> bool:
	return d.rocks.any(func(r): return u > r[0] - 0.5 and u < r[1] + 0.5)


## A place on the ground: u along the line, v in the way they run.
func place(u: float, v: float) -> Vector3:
	var x: float = d.at[0] + side.x * u + way.x * v
	var z: float = d.at[1] + side.z * u + way.z * v
	return Vector3(x, lv.height_at(x, z), z)


func _uv(p: Vector3) -> Vector2:
	var q := p - Vector3(d.at[0], p.y, d.at[1])
	return Vector2(q.dot(side), q.dot(way))


func live() -> bool:
	return not on and lv.mode == "play" and lv.story.holds(d.when)


func _reach(m: Dictionary) -> float:
	return BEAR if m.bear else MAN


# ------------------------------------------------------------------ what is held, what is open
## What stands fast by itself: the rock at both ends, and what `rocks` says.
func _fast() -> Array:
	var h: float = d.wide * 0.5
	var out := [[-INF, -h], [h, INF]]
	for r in d.rocks:
		if lv.story.holds(r[2] if r.size() > 2 else []):
			out.append([float(r[0]), float(r[1])])
	return out


## Who holds: his arms meet the rock, or somebody who holds.
func weigh() -> void:
	var fast := _fast()
	var left := men.filter(func(m): return m.state == "holds")
	for m in left:
		m.firm = false
	var grew := true
	while grew:
		grew = false
		for m in left:
			if m.firm:
				continue
			var a: float = m.u - _reach(m) - TOUCH
			var b: float = m.u + _reach(m) + TOUCH
			if fast.any(func(s): return a <= s[1] and b >= s[0]):
				m.firm = true
				fast.append([m.u - _reach(m), m.u + _reach(m)])
				grew = true


## The gaps that are still open, from left to right: [from, to]. solid: only those count who will stay.
func gaps(solid := false) -> Array:
	var h: float = d.wide * 0.5
	var held := []
	for r in d.rocks: # a hill is in the way, whether anybody stands on it or not
		held.append([float(r[0]), float(r[1])])
	for m in men:
		if m.state == "holds" and (m.firm or not solid):
			held.append([m.u - _reach(m), m.u + _reach(m)])
	held.sort_custom(func(a, b): return a[0] < b[0])
	var out := []
	var at_ := -h
	for s in held:
		if s[0] - at_ > LEAST:
			out.append([at_, s[0]])
		at_ = maxf(at_, s[1])
	if h - at_ > LEAST:
		out.append([at_, h])
	return out


## Where a runner goes who would come through at u: there if it is open, else through the nearest gap.
func _through(u: float) -> float:
	var best := u
	var least := INF
	for g in gaps():
		var lip := minf(0.9, (g[1] - g[0]) * 0.5)
		var q := clampf(u, g[0] + lip, g[1] - lip)
		if absf(q - u) < least:
			least = absf(q - u)
			best = q
	return best


# ------------------------------------------------------------------ the people
func _person(bear: bool) -> SliceVanara:
	var v := SliceVanara.new()
	v.set_meta("who", "bear" if bear else PolyGame.of_crowd("runner", "", _n))
	add_child(v)
	v.top_level = true
	v.setup("jambavan" if bear else "runner", [Color("ffffff"), Color("e0c8a8"), Color("c8c0b8")][_n % 3])
	_n += 1
	return v


func _spawn(v := INF) -> void:
	var bear: bool = d.bears > 0 and _n % int(d.bears) == int(d.bears) - 1
	var h := minf(d.wide * 0.5 - 1.2, d.run)
	var u := randf_range(-h, h) * (0.6 if bear else 1.0)
	var r := {"node": _person(bear), "u": u, "v": v if v < INF else -float(d.far) - randf() * 5.0, "to": u, "bear": bear, "rate": randf_range(0.9, 1.12)}
	r.node.global_position = place(r.u, r.v)
	r.node.rotation.y = atan2(way.x, way.z)
	runs.append(r)


func tick(dt: float) -> void:
	if on:
		_stand_there(dt)
		return
	if not live():
		if _shown:
			_clear()
		return
	var far := lv.hero.position.distance_to(place(clampf(_uv(lv.hero.position).x, -d.wide * 0.5, d.wide * 0.5), 0.0))
	if far > 58.0 and not _shown:
		return
	if not _shown:
		_shown = true
		for i in int(d.n): # they are running already when he comes
			_spawn(randf_range(-float(d.far), 16.0))
	weigh()
	_run(dt)
	_hold(dt)
	_arm(dt)
	_lay_strip()
	var open_ := gaps(true)
	_shut = _shut + dt if open_.is_empty() else 0.0
	if _shut > 0.8:
		_closed()


func _run(dt: float) -> void:
	_wait -= dt
	if runs.size() < int(d.n) and _wait <= 0.0:
		_wait = 0.16
		_spawn()
	var h := _uv(lv.hero.position)
	for r in runs.duplicate():
		var before: float = r.v
		if r.v < -1.0:
			r.to = _through(r.u)
		var pace: float = d.pace * r.rate
		var off: float = h.x - r.u
		var push := 0.0
		if absf(off) < 1.3 and h.y - r.v > -0.5 and h.y - r.v < 5.0: # he runs round Angada
			push = -signf(off if off != 0.0 else 0.1) * (1.3 - absf(off)) * 2.4
		var over: float = clampf((r.to - r.u) * 1.1 + push, -pace * 0.85, pace * 0.85)
		r.u += over * dt
		r.v += pace * dt
		var n: SliceVanara = r.node
		var p := place(r.u, r.v)
		n.global_position = p
		var go := way * pace + side * over
		n.rotation.y = lerp_angle(n.rotation.y, atan2(go.x, go.z), minf(dt * 9.0, 1.0))
		n.play_clip("Jog_Fwd", 0.15, pace / n.stride)
		if before < -1.3 and r.v >= -1.3 and not _open_at(r.u): # he runs into those who stand
			runs.erase(r)
			if crowd.size() < int(d.crowd):
				crowd.append({"node": n, "u": r.u, "v": randf_range(1.6, 5.4), "bear": r.bear, "t": randf()})
			else:
				n.queue_free()
			continue
		if r.v > 26.0:
			n.queue_free()
			runs.erase(r)
	_word -= dt
	if _word <= 0.0 and not d.says.is_empty() and not lv.hud.speaking():
		_word = randf_range(7.0, 11.0)
		var near := runs.filter(func(r): return r.node.global_position.distance_to(lv.hero.position) < 11.0)
		if not near.is_empty():
			lv.hud.say("Bear" if near[0].bear else "Vanara", d.says[int(_said.get("n", 0)) % d.says.size()], 2.6, near[0].node)
			_said.n = int(_said.get("n", 0)) + 1


func _open_at(u: float) -> bool:
	return gaps().any(func(g): return u > g[0] and u < g[1])


func _hold(dt: float) -> void:
	for m in men.duplicate():
		var n: SliceVanara = m.node
		match m.state:
			"comes":
				var to := place(m.u, 0.0) - n.global_position
				to.y = 0.0
				var step := minf(6.0 * dt, to.length())
				if to.length() < 0.15:
					m.state = "holds"
					m.t = 0.0
					lv.audio.play_at("slam", n.global_position, -14.0, 1.5)
					SliceFx.burst(lv, n.global_position + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.6)
					weigh()
					_after_one(m)
				else:
					var p := n.global_position + to.normalized() * step
					n.global_position = Vector3(p.x, lv.height_at(p.x, p.z), p.z)
					n.rotation.y = lerp_angle(n.rotation.y, atan2(to.x, to.z), minf(dt * 10.0, 1.0))
					n.play_clip("Jog_Fwd", 0.12, 6.0 / n.stride)
			"holds":
				n.rotation.y = lerp_angle(n.rotation.y, atan2(-way.x, -way.z), minf(dt * 8.0, 1.0))
				n.play_clip("Idle", 0.25)
				_arms(m, dt)
				m.t = 0.0 if m.firm else m.t + dt
				if m.t > d.alone:
					m.state = "swept"
					m.t = 0.0
					SliceLimbs.on(n.skel).rest()
					if not _said.has("swept"):
						_said.swept = true
						lv.hud.toast(d.hint)
			"swept": # the stream takes him along
				m.t += dt
				m.v = m.get("v", 0.0) + d.pace * dt
				n.global_position = place(m.u, m.v)
				n.rotation.y = lerp_angle(n.rotation.y, atan2(way.x, way.z), minf(dt * 9.0, 1.0))
				n.play_clip("Jog_Fwd", 0.15, d.pace / n.stride)
				if m.v > 24.0:
					n.queue_free()
					men.erase(m)
	for c in crowd:
		_join(c, dt)


## They stop behind him, out of breath, and turn round.
func _join(c: Dictionary, dt: float) -> void:
	var n: SliceVanara = c.node
	var to := place(c.u, c.v) - n.global_position
	to.y = 0.0
	if to.length() > 0.12:
		var p := n.global_position + to.normalized() * minf(2.6 * dt, to.length())
		n.global_position = Vector3(p.x, lv.height_at(p.x, p.z), p.z)
		n.play_clip("Walk", 0.2)
	else:
		n.rotation.y = lerp_angle(n.rotation.y, atan2(-way.x, -way.z), minf(dt * 4.0, 1.0))
		n.play_clip("Idle", 0.3)


## His arms are spread; one who stands alone is pushed about, and one sees it.
func _arms(m: Dictionary, _dt: float) -> void:
	var n: SliceVanara = m.node
	var l := SliceLimbs.on(n.skel)
	var tall: float = 1.35 if m.bear else 1.0
	var b := Basis(Vector3.UP, n.rotation.y)
	var shake := 0.0 if m.firm else sin(lv.elapsed * 17.0 + m.u) * 0.07 * clampf(m.t / float(d.alone) + 0.2, 0.0, 1.0)
	l.brace(0.5 if m.firm else 0.9)
	l.bend = 0.04 + shake
	l.aim("hand.L", n.global_position + b * Vector3(0.72, 1.28 + shake, 0.12) * tall, 1.0, b * Vector3(0, -1, -0.4))
	l.aim("hand.R", n.global_position + b * Vector3(-0.72, 1.28 - shake, 0.12) * tall, 1.0, b * Vector3(0, -1, -0.4))


func _after_one(m: Dictionary) -> void:
	if m.firm and not _said.has("firm"):
		_said.firm = true
		lv.hud.toast("His hand is on the rock. He will not be moved")


# ------------------------------------------------------------------ Angada takes one by the arm
func _arm(_dt: float) -> void:
	_pick = {}
	var hp := lv.hero.position
	if absf(_uv(hp).y) > NEAR or not lv.hero.input_enabled:
		return
	var least := CATCH
	for r in runs:
		var far: float = r.node.global_position.distance_to(hp)
		if far < least and absf(r.v) < NEAR:
			least = far
			_pick = r
	if _pick.is_empty():
		return
	lv.tip = "[s_interact]  Take the bear by the arm" if _pick.bear else "[s_interact]  Take him by the arm"
	if Input.is_action_just_pressed("s_interact"):
		take(_pick)


## This one stops, and goes to the line where he is.
func take(r: Dictionary) -> void:
	runs.erase(r)
	var h := maxf(0.0, d.wide * 0.5 - (BEAR if r.bear else MAN) * 0.85) # no nearer to the rock than his arms are long
	var u := clampf(r.u, -h, h)
	for s in d.rocks:
		if u > s[0] - 0.8 and u < s[1] + 0.8:
			u = s[0] - 0.8 if u < (s[0] + s[1]) * 0.5 else s[1] + 0.8
	men.append({"node": r.node, "u": u, "bear": r.bear, "t": 0.0, "firm": false, "state": "comes"})
	var he := lv.hero
	var to: Vector3 = r.node.global_position - he.position
	he.facing = atan2(to.x, to.z)
	he.play_action("Interact", 1.6)
	lv.audio.play_at("swing2", r.node.global_position, -8.0, 0.8)


# ------------------------------------------------------------------ shut
func _closed() -> void:
	lv.audio.play_at("conch", place(0, 0), 2.0, 0.9)
	lv.kick(0.15)
	for r in runs: # who is still coming stops as well
		if r.v < 0.0 and crowd.size() < int(d.crowd) + 8:
			crowd.append({"node": r.node, "u": r.u, "v": randf_range(-6.0, -1.8), "bear": r.bear, "t": randf()})
		else:
			crowd.append({"node": r.node, "u": r.u, "v": minf(r.v + 2.0, 9.0), "bear": r.bear, "t": randf()})
	runs.clear()
	finish()
	_lay_strip()
	for i in crowd.size():
		if i % 3 == 0:
			crowd[i].node.gesture("Cheer")


## They stay, and look towards Lanka, while he is anywhere near.
func _stand_there(dt: float) -> void:
	_seen -= dt
	if _seen > 0.0:
		return
	var near: bool = lv.hero.position.distance_to(place(0, 0)) < d.wide * 0.5 + 34.0
	if not near:
		_seen = 0.5
	for m in men + crowd:
		if is_instance_valid(m.node):
			m.node.visible = near
			m.node.process_mode = Node.PROCESS_MODE_INHERIT if near else Node.PROCESS_MODE_DISABLED
	if not near:
		return
	for m in men:
		if m.state != "swept":
			_arms(m, dt)
	for c in crowd:
		_join(c, dt)


func _clear() -> void:
	_shown = false
	for m in runs + men + crowd:
		if is_instance_valid(m.node):
			m.node.queue_free()
	runs.clear()
	men.clear()
	crowd.clear()
	strip.mesh.clear_surfaces()


## A streak on the ground shows how far each one reaches: gold where it holds, red where he is alone.
func _lay_strip() -> void:
	var im: ImmediateMesh = strip.mesh
	im.clear_surfaces()
	var some := men.filter(func(m): return m.state == "holds")
	if some.is_empty() or on:
		return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for m in some:
		var r := _reach(m)
		var beat := 1.0 if m.firm else 0.55 + 0.45 * sin(lv.elapsed * (5.0 + 8.0 * m.t / d.alone))
		var col := Color(1.0, 0.76, 0.3) if m.firm else Color(0.9, 0.22, 0.1)
		const N := 10
		for i in N:
			var a: float = lerpf(-r, r, float(i) / N)
			var b: float = lerpf(-r, r, float(i + 1) / N)
			var wa := 0.05 + 0.13 * (1.0 - pow(absf(a) / r, 4.0))
			var wb := 0.05 + 0.13 * (1.0 - pow(absf(b) / r, 4.0))
			var q := [place(m.u + a, -wa), place(m.u + b, -wb), place(m.u + b, wb), place(m.u + a, wa)]
			for k in [0, 1, 2, 0, 2, 3]:
				var on_edge: float = absf(a if k in [0, 3] else b) / r
				im.surface_set_color(Color(col, 0.75 * beat * (1.0 - 0.6 * on_edge)))
				im.surface_add_vertex(q[k] + Vector3(0, 0.09, 0))
	im.surface_end()


func again() -> void:
	if not on:
		_clear()
		_said.erase("swept")


func recall(m: Dictionary) -> void:
	super(m)
	if on: # the line stands there as he left it
		var h: float = d.wide * 0.5
		var u := -h + 2.0
		while u < h - 1.0:
			if not _rock_at(u):
				var n := _person(false)
				n.global_position = place(u, 0.0)
				n.rotation.y = atan2(-way.x, -way.z)
				men.append({"node": n, "u": u, "bear": false, "t": 0.0, "firm": true, "state": "holds"})
			u += 6.0


## The sign hovers where the way is still open.
func sign_at() -> Vector3:
	var g := gaps()
	if g.is_empty():
		return place(0, 0)
	var u := _uv(lv.hero.position).x
	g.sort_custom(func(a, b): return absf(clampf(u, a[0], a[1]) - u) < absf(clampf(u, b[0], b[1]) - u))
	return place((g[0][0] + g[0][1]) * 0.5, 0.0)
