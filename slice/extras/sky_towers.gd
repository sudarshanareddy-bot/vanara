class_name SliceSkyTowers
extends SliceExtra
## The Serpent Towers: round towers above a sea of clouds, and what lives on them. Needs the extra "wings".
##   tops   {"id", "at": [x, z], "r", "top": metres}: a place to land
##   holes  {"id", "on": top, "off": [dx, dz], "grate": true: a blow shuts and opens it}
##   snakes {"id", "on", "off"}: flees from open wings (wings.gd flared) into the nearest free hole and comes back. It
##          never flees past him, nor into a hole that is shut, taken or covered. With no hole left it goes over the edge.
##   posts  {"on", "off", "falls": [dx, dz]}: a stone lamp that blows knock over; it covers a hole where it falls
##   vents  {"id", "on", "off", "r", "top", "lid": "open" | "pull" (a blow) | "stone" (only a dive breaks it), "fire": group}
##          warm air. Of one fire only the shaft opened last draws; the others fall shut.
##   nest   {"on", "off", "young": 3, "down": top where the first ones go, "up": top for the smallest}
##   great  {"at", "top", "opens"}: the great serpent round its tower; a dive on its head, three times
##   moves  {"when": facts, "to": top or [x, z], "from": top | "sky" | "ground"}: Garuda carries him there (a short fade)
##   goals  {flag: {"snakes": [...]}}: the flag (flag.gd) is done when they are all gone

const REACH := 8.0
const BLOCK := 2.8
const CLOUD := """shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.86, 0.74);
uniform vec3 deep : source_color = vec3(0.62, 0.55, 0.68);
uniform float shift = 0.0;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float a = 0.5; float s = 0.0; for (int k = 0; k < 4; k++) { s += a * n(p); p = p * 2.03 + 7.1; a *= 0.5; } return s; }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = w.xz * 0.028 + vec2(TIME * 0.006, TIME * 0.003) + shift * 3.7;
	float a = fbm(q + fbm(q * 1.7) * 0.7);
	ALBEDO = mix(deep, tint, smoothstep(0.30, 0.72, a));
	ALPHA = clamp(smoothstep(0.18, 0.62, a + shift * 0.10), 0.0, 1.0) * (shift < 0.5 ? 1.0 : 0.62);
}
"""
const AIR := """shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
varying vec2 u;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { u = UV; }
void fragment() {
	float s = n(vec2(u.x * 14.0, u.y * 5.0 + TIME * 1.3)) * n(vec2(u.x * 29.0 + 4.0, u.y * 9.0 + TIME * 2.2));
	float rim = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 1.5);
	ALBEDO = vec3(1.0, 0.72, 0.38);
	ALPHA = smoothstep(0.16, 0.5, s) * smoothstep(0.0, 0.25, u.y) * smoothstep(0.0, 0.06, 1.0 - u.y) * (0.16 + 0.3 * rim);
}
"""
const SCALES := Color(0.13, 0.2, 0.15)

var tops := {}
var holes := {}
var snakes := {}
var vents := {}
var posts: Array = []
var young: Array = []
var wings: SliceWings
var gone := {} ## what is over: snakes, vents that broke, young ones that are safe
var _great := {}
var _told := {}
var _sat := 0.0
var _sea: Array = []
var _far: Array = []
var _going := {}
var _wait := 0.0
var _bitten := false


func first() -> Dictionary:
	return {"tops": [], "holes": [], "snakes": [], "posts": [], "vents": [], "nest": {}, "great": {}, "goals": {}, "clouds": 7.0, "start": "", "moves": []}


func keeps_clear(_x: float, _z: float) -> bool:
	return false


func begin() -> void:
	global_position = Vector3.ZERO
	for x in lv.extras:
		if x is SliceWings:
			wings = x
	wings.dived.connect(_dived)
	_clouds()
	_far = lv.get_children().filter(func(n): return n is SliceFar)
	for t in d.tops:
		_top(t)
	for q in d.holes:
		_hole(q)
	for q in d.posts:
		_post(q)
	for q in d.vents:
		_vent(q)
	for q in d.snakes:
		_snake(q)
	if not d.nest.is_empty():
		_nest()
	if not d.great.is_empty():
		_make_great()
	if d.start != "":
		wings.home = tops[d.start]


## Is this place on top of a tower? (plan_check.gd)
func aloft(p: Array) -> bool:
	return tops.values().any(func(t): return Vector2(t.x - p[0], t.z - p[1]).length() < 9.0)


## The robot of part=walk plays the towers by hand (tests/sky_robot.gd).
func robot(w, m: SliceTask) -> bool:
	return await load("res://slice/tests/sky_robot.gd").new().play(w, self, m)


func spot(q: Dictionary) -> Vector3:
	var o: Array = q.get("off", [0, 0])
	return tops[q.on] + Vector3(o[0], 0, o[1])


func _clouds() -> void:
	for i in 3:
		var m := MeshInstance3D.new()
		var p := PlaneMesh.new()
		p.size = Vector2(1400, 1400)
		m.mesh = p
		var s := ShaderMaterial.new()
		s.shader = Shader.new()
		s.shader.code = CLOUD
		s.set_shader_parameter("shift", i * 0.45)
		s.render_priority = i
		m.material_override = s
		m.position = Vector3(60, float(d.clouds) + i * 1.7, 60)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		_sea.append(m)


func _top(t: Dictionary) -> void:
	var at := Vector2(t.at[0], t.at[1])
	var size: float = float(t.r) / 7.8
	var y := float(t.top)
	tops[t.id] = Vector3(at.x, y, at.y)
	var n := (load(SliceBuildings.DIR + "wl_top.glb") as PackedScene).instantiate() as Node3D
	n.position = Vector3(at.x, y - 40.0 * size, at.y)
	n.scale = Vector3.ONE * size
	n.rotation.y = randf() * 0.0 + at.x
	add_child(n)
	lv.buildings._dress(lv, n, "wl_top")
	for m: MeshInstance3D in SliceActor._all(n, "MeshInstance3D", []):
		m.visibility_range_end = 0.0
	for b in [[6.0, -60.0, y - 5.0 * size], [7.8, y - 5.0 * size, y]]:
		for k in 4: # eight sides
			lv.world.add_box(at, Vector2(b[0] * 0.98, b[0] * 0.40) * size, k * PI / 4.0, b[1], b[2])


func _metal(c: Color, rough := 0.4) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = 0.75
	m.roughness = rough
	return m


func _mesh(on: Node3D, mesh: Mesh, mat: Material, at := Vector3.ZERO, turn := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.position = at
	m.rotation = turn
	on.add_child(m)
	return m


func _drum(r0: float, r1: float, high: float, sides := 24) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.bottom_radius = r0
	c.top_radius = r1
	c.height = high
	c.radial_segments = sides
	c.rings = 1
	return c


func _ring(r: float, thick: float) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = r - thick
	t.outer_radius = r + thick
	t.rings = 32
	t.ring_segments = 8
	return t


# ------------------------------------------------------------------ holes, grates, stone lamps
func _hole(q: Dictionary) -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = spot(q)
	var black := StandardMaterial3D.new()
	black.albedo_color = Color(0.01, 0.01, 0.015)
	black.roughness = 1.0
	_mesh(n, _drum(0.86, 0.86, 0.05), black, Vector3(0, 0.05, 0))
	_mesh(n, _ring(0.98, 0.13), _metal(Color(0.78, 0.52, 0.18)), Vector3(0, 0.08, 0))
	var h := {"id": q.id, "on": q.on, "at": n.position, "shut": false, "by": "", "covered": false, "node": n, "grate": null}
	if q.get("grate", false): # a bronze lattice, standing open on its hinge
		var g := Node3D.new()
		n.add_child(g)
		g.position = Vector3(0, 0.12, 1.0)
		var iron := _metal(Color(0.36, 0.42, 0.38), 0.55)
		_mesh(g, _ring(0.86, 0.07), iron, Vector3(0, 0, -1.0))
		for i in 5:
			var b := BoxMesh.new()
			b.size = Vector3(0.07, 0.06, 2.0 * sqrt(maxf(0.74 - pow(i * 0.34 - 0.68, 2), 0.05)))
			_mesh(g, b, iron, Vector3(i * 0.34 - 0.68, 0, -1.0))
			var c := b.duplicate()
			_mesh(g, c, iron, Vector3(0, 0.02, i * 0.34 - 1.68), Vector3(0, PI / 2, 0))
		g.rotation.x = 1.9
		h.grate = g
	holes[q.id] = h


func _shut(h: Dictionary, yes: bool, quiet := false) -> void:
	h.shut = yes
	var tw := create_tween()
	tw.tween_property(h.grate, "rotation:x", 0.0 if yes else 1.9, 0.28).set_trans(Tween.TRANS_BOUNCE if yes else Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if not quiet:
		lv.audio.play_at("slam" if yes else "click", h.at, -8.0, 1.6)
	if yes and h.by != "": # one is in there: it stays there
		_away(h.by)


func _post(q: Dictionary) -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = spot(q)
	n.add_child(SliceProps.make("brazier"))
	n.scale = Vector3.ONE * 1.6
	posts.append({"node": n, "blows": 2, "to": tops[q.on] + Vector3(q.falls[0], 0, q.falls[1]), "down": false, "id": "post%d" % posts.size()})


func _topple(p: Dictionary, quiet := false) -> void:
	p.down = true
	gone[p.id] = true
	var way: Vector3 = p.to - p.node.position
	var turn := Basis(Vector3.UP.cross(way.normalized()).normalized(), 1.5)
	if quiet:
		p.node.basis = turn * p.node.basis
		p.node.position = p.to - way.normalized() * 1.2
	else:
		var tw := create_tween()
		tw.tween_property(p.node, "basis", turn * p.node.basis, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(p.node, "position", p.to - way.normalized() * 1.2, 0.5)
		tw.tween_callback(func(): lv.ground_impact(p.to, 0.6))
	for h in holes.values():
		if h.at.distance_to(p.to) < 1.4:
			h.covered = true


# ------------------------------------------------------------------ warm air
func _vent(q: Dictionary) -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = spot(q)
	var r := float(q.get("r", 2.6))
	var bronze := _metal(Color(0.72, 0.47, 0.18))
	_mesh(n, _ring(1.5, 0.22), bronze, Vector3(0, 0.16, 0))
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(1.6, 0.62, 0.16)
	_mesh(n, _drum(1.35, 1.35, 0.04), glow, Vector3(0, 0.06, 0))
	var high: float = float(q.top) - n.position.y
	var pipe := _drum(1.4, r, high, 28)
	pipe.cap_top = false
	pipe.cap_bottom = false
	var s := ShaderMaterial.new()
	s.shader = Shader.new()
	s.shader.code = AIR
	var col := _mesh(n, pipe, s, Vector3(0, high / 2.0, 0))
	col.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lid := Node3D.new()
	n.add_child(lid)
	var kind: String = q.get("lid", "open")
	if kind == "stone":
		var st := StandardMaterial3D.new()
		st.albedo_color = Color(0.52, 0.49, 0.47)
		st.roughness = 0.95
		_mesh(lid, _drum(1.95, 1.8, 0.5, 9), st, Vector3(0, 0.4, 0))
		_mesh(lid, _ring(1.0, 0.1), bronze, Vector3(0, 0.66, 0))
	else:
		_mesh(lid, _drum(1.75, 0.5, 0.62), bronze, Vector3(0, 0.55, 0))
		_mesh(lid, _ring(0.32, 0.07), bronze, Vector3(0, 1.05, 0), Vector3(PI / 2, 0, 0))
	var v := {"id": q.id, "on": q.on, "at": n.position, "kind": kind, "fire": q.get("fire", ""), "lid": lid, "col": col, "open": false, "coil": q.get("coil", ""), "tail": false, "air": wings.add_air(n.position, r + 0.6, float(q.top)), "stamp": 0.0}
	vents[q.id] = v
	_open(v, kind == "open", true)


func _open(v: Dictionary, yes: bool, quiet := false) -> void:
	v.open = yes
	v.stamp = lv.elapsed
	if yes and v.fire != "":
		for o in vents.values():
			if o.id != v.id and o.fire == v.fire and o.open:
				_open(o, false, quiet)
	var tw := create_tween()
	if yes and v.kind == "stone":
		v.lid.visible = false
		gone[v.id] = true
	else:
		tw.tween_property(v.lid, "position", Vector3(2.7, 0, 1.4) if yes else Vector3.ZERO, 0.01 if quiet else 0.45).set_trans(Tween.TRANS_BACK)
	if not quiet:
		lv.audio.play_at("ignite" if yes else "slam", v.at, -4.0, 0.8)
		if yes:
			SliceFx.burst(lv, v.at + Vector3(0, 0.6, 0), "embers", Vector3.UP, 1.6)


# ------------------------------------------------------------------ the serpents
func _snake(q: Dictionary) -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = spot(q)
	var up := SliceSerpent.reared(0.17)
	n.add_child(up)
	var run := SliceSerpent.flying(4.2, 0.2, 0.34)
	run.position.y = 0.22
	run.visible = false
	n.add_child(run)
	snakes[q.id] = {"id": q.id, "on": q.on, "home": n.position, "node": n, "up": up, "run": run, "state": "up", "t": 0.0, "hole": "", "goes": [], "bite": 1.0}


func _seen_over(s: Dictionary) -> bool:
	return s.state == "gone"


func _away(id_: String, quiet := false) -> void:
	var s: Dictionary = snakes[id_]
	s.state = "gone"
	s.node.visible = false
	gone[id_] = true
	if not quiet:
		lv.hud.toast("Shut in" if s.hole != "" else "It is gone, into the sea", true)
	for f in d.goals:
		if d.goals[f].snakes.all(func(k): return snakes[k].state == "gone"):
			_done(f, quiet)
	if not quiet:
		lv.progress.want()


func _done(flag: String, quiet := false) -> void:
	for x in lv.extras:
		if x.id == flag and not x.on:
			if quiet:
				x.on = true
			else:
				x.finish()


func _flee(s: Dictionary) -> void:
	var best := {}
	var he := lv.hero.position
	for h in holes.values():
		if h.on != s.on or h.shut or h.covered or h.by != "" or Vector2(he.x - h.at.x, he.z - h.at.z).length() < BLOCK:
			continue
		if best.is_empty() or s.node.position.distance_to(h.at) < s.node.position.distance_to(best.at):
			best = h
	s.state = "runs"
	s.t = 0.0
	s.up.visible = false
	s.run.visible = true
	lv.audio.play_at("swing1", s.node.position, -2.0, 0.6)
	if best.is_empty():
		var c: Vector3 = tops[s.on]
		var out: Vector3 = (s.node.position - he) * Vector3(1, 0, 1)
		out = out.normalized() if out.length() > 0.3 else Vector3(0, 0, 1)
		s.hole = ""
		s.goes = [s.node.position, c + out * 9.5, c + out * 12.0 + Vector3(0, -26, 0)]
	else:
		s.hole = best.id
		best.by = s.id
		s.goes = [s.node.position, best.at]


func _tick_snake(s: Dictionary, dt: float) -> void:
	s.t += dt
	var h := lv.hero
	match s.state:
		"up":
			var to: Vector3 = (h.position - s.node.position) * Vector3(1, 0, 1)
			var near := h.position.distance_to(s.node.position)
			if near < 24.0:
				s.node.rotation.y = lerp_angle(s.node.rotation.y, atan2(to.x, to.z), clampf(dt * 3.0, 0, 1))
			if s.t > 0.5 and wings.flared(s.node.position, REACH):
				_flee(s)
				return
			s.bite -= dt
			if near < 3.4 and not h.dead:
				if s.bite < 0.5:
					s.up.rotation.x = lerpf(s.up.rotation.x, -0.35, dt * 8.0) # it draws back: the warning
				if s.bite <= 0.0:
					s.bite = 2.0
					var tw := create_tween()
					tw.tween_property(s.up, "rotation:x", 0.75, 0.1)
					tw.tween_property(s.up, "rotation:x", 0.0, 0.5)
					if h.position.distance_to(s.node.position) < 3.0:
						h.take_hit(13.0, s.node.position)
			else:
				s.bite = maxf(s.bite, 0.9)
				s.up.rotation.x = lerpf(s.up.rotation.x, 0.0, dt * 4.0)
		"runs":
			var a: Vector3 = s.goes[0]
			var b: Vector3 = s.goes[1]
			var secs := maxf(a.distance_to(b) / 9.0, 0.3)
			if s.t < secs:
				s.node.position = a.lerp(b, s.t / secs)
				s.node.rotation = Vector3(0, atan2(b.x - a.x, b.z - a.z), 0)
			elif s.hole != "":
				s.state = "in"
				s.t = 0.0
				s.node.visible = false
				if holes[s.hole].shut:
					_away(s.id)
			elif s.t < secs + 1.3:
				var k: float = (s.t - secs) / 1.3
				s.node.position = b.lerp(s.goes[2], k * k)
				s.node.rotation.x = lerpf(0.0, 1.3, minf(k * 2.0, 1.0))
			else:
				_away(s.id)
		"in":
			var hole: Dictionary = holes[s.hole]
			var back: bool = h.position.distance_to(s.home) > 2.6 and not wings.flared(s.home, REACH)
			if s.t > 6.0 and back and not hole.shut:
				hole.by = ""
				s.hole = ""
				s.state = "up"
				s.t = 0.0
				s.node.visible = true
				s.node.position = s.home
				s.node.rotation = Vector3.ZERO
				s.up.visible = true
				s.run.visible = false


# ------------------------------------------------------------------ the young eagles
func _nest() -> void:
	var at := spot(d.nest)
	var e := SliceProps.make("eyrie")
	e.scale = Vector3.ONE * 2.6
	add_child(e)
	e.position = at
	for i in int(d.nest.young):
		var small: bool = i == int(d.nest.young) - 1
		var b := SliceProps.make("chick")
		add_child(b)
		b.scale = Vector3.ONE * (1.5 if small else 2.3)
		var place := at + Vector3([0.8, -0.8, 0.0][i % 3], 0.45, [0.2, 0.4, -0.9][i % 3])
		b.position = place
		young.append({"node": b, "small": small, "state": "nest", "place": place})


func _tick_young(dt: float) -> void:
	var h := lv.hero
	var at := spot(d.nest)
	var on_top: bool = absf(h.position.y - at.y) < 2.5
	for y in young.duplicate():
		if y.state == "back":
			var goal: Vector3 = tops[d.nest.up if y.small else d.nest.down]
			if h.mover.grounded() and h.position.distance_to(goal) < 9.0:
				wings.load_up(null)
				h.mover.laden = false
				for o in young:
					if o.state == "back":
						o.state = "safe"
						gone["young%d" % young.find(o)] = true
						if o.node.get_parent() != self:
							o.node.reparent(self)
						o.node.rotation = Vector3.ZERO
						o.node.position = goal + Vector3(-2.0 + young.find(o) * 1.5, 0, -1.5)
				SliceFx.burst(lv, y.node.position + Vector3.UP, "leaves", Vector3.UP, 1.0)
				lv.audio.play_at("bell", goal, -6.0, 1.3)
				if y.small:
					_done(d.nest.get("flag_up", ""))
				elif young.filter(func(k): return not k.small).all(func(k): return k.state == "safe"):
					_done(d.nest.get("flag_down", ""))
				lv.progress.want()
			return
	if not on_top or h.position.distance_to(at) > 4.6 or snakes.values().any(func(s): return s.on == d.nest.on and s.state != "gone"):
		return
	var next: Dictionary = {}
	for y in young:
		if y.state == "nest":
			next = y
			break
	if next.is_empty():
		return
	if not next.small:
		lv.tip = "[s_interact]  Take it on your back"
		if Input.is_action_just_pressed("s_interact") and h.input_enabled:
			_take(next)
	elif not _bitten:
		lv.tip = "[s_interact]  Take the smallest one"
		if Input.is_action_just_pressed("s_interact") and h.input_enabled:
			_bitten = true
			_sat = 0.0
			h.hp = maxf(h.hp - 2.0, 1.0)
			lv.hud.say("Angada", "Ow. All right. I'd have done that too.", 4.0)
			lv.audio.play_at("click", at, 0.0, 1.4)
	else:
		lv.hud.objective("Turn your back to the nest and wait")
		var away: Vector3 = (at - h.position) * Vector3(1, 0, 1)
		var still: bool = h.mover.vel.length() < 0.3 and h.forward().dot(away.normalized()) < 0.2
		_sat = _sat + dt if still else maxf(_sat - dt * 2.0, 0.0)
		next.node.position = next.place.lerp(h.position - h.forward() * 0.7, smoothstep(1.5, 4.5, _sat))
		if _sat > 4.8:
			_take(next)
			_step_two()


func _step_two(quiet := false) -> void:
	lv.gifts.grow("garuda", 2)
	gone["warm"] = true
	if not quiet:
		lv.hud.say("Garuda", "Do not flap. The warm air rises above the kitchens of Lanka. Lie down on it.", 7.0)


func _take(y: Dictionary) -> void:
	y.state = "back"
	if not y.small: # the two bigger ones go together
		for o in young:
			if not o.small and o != y:
				o.state = "back"
				o.node.reparent(y.node)
				o.node.position = Vector3(0.45, 0.1, -0.35) / y.node.scale.x
	wings.load_up(y.node)
	lv.audio.play_at("swing2", lv.hero.position, -6.0, 1.3)


# ------------------------------------------------------------------ the great serpent
func _make_great() -> void:
	var g: Dictionary = d.great
	var at := Vector3(g.at[0], 0, g.at[1])
	var top := float(g.top)
	var way: Array = []
	for i in 90: # five times round the tower, its head laid over the edge of the roof
		var k := i / 89.0
		var a := k * TAU * 5.0
		way.append(at + Vector3(cos(a) * lerpf(9.4, 7.2, k), lerpf(top - 34.0, top - 1.0, k), sin(a) * lerpf(9.4, 7.2, k)))
	var body := SliceSerpent.body(way, 1.0, {"breathe": 0.10}, false)
	add_child(body)
	var head := Node3D.new()
	add_child(head)
	var neck := SliceSerpent.reared(0.62)
	head.add_child(neck)
	head.position = at + Vector3(0, top - 0.42, 0)
	_great = {"at": at, "top": top, "body": body, "head": head, "neck": neck, "hits": 0, "spit": 3.0, "t": 0.0, "over": false, "hurt": 0.0, "marks": g.get("tails", [])}
	head.visible = true


func crown() -> Vector3: ## where a dive must strike it
	return _great.head.global_position + _great.head.global_basis * Vector3(0, 8.4, 1.0)


func _tick_great(dt: float) -> void:
	var g := _great
	var h := lv.hero
	if g.over:
		return
	var c := crown()
	var to: Vector3 = (h.position - g.head.position) * Vector3(1, 0, 1)
	var far := h.position.distance_to(c)
	g.hurt = maxf(g.hurt - dt, 0.0)
	wings.prey = c if g.hurt <= 0.0 else Vector3.INF
	var stirs: bool = far < 75.0 and lv.gifts.grown("garuda") >= 3
	if not stirs:
		return
	if not wings.folded: # it looks for his wings
		g.head.rotation.y = lerp_angle(g.head.rotation.y, atan2(to.x, to.z), clampf(dt * 1.6, 0, 1))
	g.neck.scale = g.neck.scale.lerp(Vector3(1, 0.45 if g.hurt > 0.0 else 1.0, 1), clampf(dt * 5.0, 0, 1))
	if wings.spread and not wings.folded and g.hurt <= 0.0:
		g.spit -= dt
		if g.spit <= 0.0:
			g.spit = 2.9 - 0.5 * g.hits
			for i in 1 + g.hits:
				lv.spawn_bolt(c, h.position + Vector3(0, 0.8, 0) + h.mover.vel * (c.distance_to(h.position) / 24.0) + Vector3(randf_range(-2, 2), randf_range(-1, 1), randf_range(-2, 2)) * i, 10.0)
			lv.audio.play_at("bolt", c, 0.0, 0.7)
	if wings.spread and not wings.folded and g.hurt <= 0.0 and h.position.y > c.y + 14.0 and Vector2(h.position.x - c.x, h.position.z - c.z).length() < 14.0:
		lv.tip = "[s_dodge]  Fold your wings"
	if wings.folded and g.hurt <= 0.0 and h.position.y < c.y + 3.5 and h.position.y > c.y - 5.0 and Vector2(h.position.x - c.x, h.position.z - c.z).length() < 4.2:
		if wings.height_fallen() < 12.0:
			wings.bounce(7.0, _great.at)
			g.hurt = 1.0
			lv.hud.toast("Too low. Fall from higher up!", true)
			return
		_strike_great()


func _strike_great(quiet := false) -> void:
	var g := _great
	g.hits += 1
	gone["great%d" % g.hits] = true
	g.hurt = 5.0
	if quiet:
		if g.hits < 3:
			_lay_tail()
		return
	SliceFx.burst(lv, crown(), "gold", Vector3.UP, 2.4)
	SliceBits.of(lv).star(crown(), 4.0)
	lv.audio.tone("roar", 0.0, 0.7)
	if g.hits < 3:
		wings.bounce(16.0, _great.at)
		_lay_tail()
		lv.hud.toast(["", "Its tail lies over the warm air. Find another shaft", "One shaft is left, under stone"][g.hits], true)
		lv.progress.want()
	else:
		g.over = true
		wings.prey = Vector3.INF
		wings.bounce(16.0, _great.at)
		_fall_of_it()


func _lay_tail() -> void:
	var n: int = _great.hits - 1
	if n < _great.marks.size():
		var v: Dictionary = vents[_great.marks[n]]
		v.tail = true
		var way: Array = []
		for i in 26:
			var a := i * TAU / 9.0
			way.append(v.at + Vector3(cos(a) * (2.3 - i * 0.05), 0.4 + i * 0.05, sin(a) * (2.3 - i * 0.05)))
		var end: Vector3 = _great.at + Vector3(0, float(_great.top) - 20.0, 0)
		way.append(v.at + (end - v.at) * 0.12 + Vector3(0, 1.0, 0))
		way.append(v.at + (end - v.at) * 0.5 + Vector3(0, -3.0, 0))
		way.append(end)
		way.reverse()
		add_child(SliceSerpent.body(way, 0.7, {"breathe": 0.06}, false))


func _fall_of_it() -> void:
	var g := _great
	lv.slow_motion(1.6, 0.35)
	var tw := create_tween().set_parallel()
	tw.tween_property(g.body, "position:y", -60.0, 5.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(0.8)
	tw.tween_property(g.head, "position:y", g.head.position.y - 70.0, 4.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(0.6)
	tw.tween_property(g.head, "rotation:x", 1.2, 2.0).set_delay(0.5)
	for i in 9:
		tw.tween_callback(func():
			var p: Vector3 = g.at + Vector3(randf_range(-7, 7), float(g.top) - i * 3.5, randf_range(-7, 7))
			SliceFx.burst(lv, p, "stones", Vector3.UP, 2.5)
			SliceFx.burst(lv, p, "dust", Vector3.UP, 3.0)
			lv.kick(0.35, "quake")
			lv.audio.play_at("slam", p, 0.0, 0.6)).set_delay(0.9 + i * 0.42)
	tw.chain().tween_callback(func():
		g.body.visible = false
		g.head.visible = false
		_done(d.great.get("opens_flag", "")))


# ------------------------------------------------------------------ blows, dives, time
func struck(h: SliceHero, c: Dictionary) -> void:
	var at := h.position + h.forward() * 1.5
	for q in holes.values():
		if q.grate and _hits(at, q.at, 2.4):
			_shut(q, not q.shut)
			return
	for p in posts:
		if not p.down and _hits(at, p.node.position, 2.2):
			p.blows -= 2 if c.dmg >= 28.0 else 1
			lv.spark(p.node.position + Vector3(0, 1, 0), 1.0)
			if p.blows <= 0:
				_topple(p)
			return
	for v in vents.values():
		if not v.open and not v.tail and _hits(at, v.at, 2.8):
			if v.coil != "" and snakes[v.coil].state == "up":
				lv.hud.toast("A serpent lies on it", true)
			elif v.kind == "stone":
				lv.spark(v.at + Vector3(0, 0.7, 0), 1.0)
				if step3():
					lv.hud.toast("The mace only chips it. It needs a greater fall", true)
				else:
					lv.hud.toast("Solid stone", true)
			else:
				_open(v, true)
			return
	for s in snakes.values():
		if s.state == "up" and _hits(at, s.node.position, 2.6):
			lv.spark(s.node.position + Vector3(0, 1.4, 0), 1.0)
			if not _told.has("scales"):
				_told.scales = true
				lv.hud.say("Angada", "Scales like iron. A mace won't do it. What are they afraid of?", 5.0)
			return


func step3() -> bool:
	return lv.gifts.grown("garuda") >= 3


func _hits(a: Vector3, b: Vector3, r: float) -> bool:
	return absf(a.y - b.y) < 2.5 and Vector2(a.x - b.x, a.z - b.z).length() < r


func _dived(at: Vector3) -> void:
	for v in vents.values():
		if not v.open and not v.tail and v.kind == "stone" and _hits(at, v.at, 3.6):
			if v.coil != "" and snakes[v.coil].state == "up":
				continue
			SliceFx.burst(lv, v.at + Vector3.UP, "stones", Vector3.UP, 2.2)
			_open(v, true)
	for h in holes.values():
		if h.grate and not h.shut and _hits(at, h.at, 2.4):
			_shut(h, true)


## Garuda's own wings: from the field to the first tower, back to the nest, home at the end.
func _carry(dt: float) -> void:
	var h := lv.hero
	if _going.is_empty():
		for q in d.moves:
			var here: bool = h.position.y < 14.0 if q.from == "ground" else h.position.y > 14.0 if q.from == "sky" else h.mover.grounded() and h.position.distance_to(tops[q.from]) < 9.0
			if here and lv.story.holds(q.when):
				_wait += dt
				if _wait > float(q.get("secs", 1.5)):
					_wait = 0.0
					_going = q
					if q.has("says"):
						lv.hud.say("Garuda", q.says, 5.0)
					lv.audio.play("swing2", -2.0)
					lv.hud.fade_to(1.0, 0.5)
				return
		_wait = 0.0
		return
	_wait += dt
	if _wait > 0.6:
		var to: Variant = _going.to
		wings.home = tops[to] if to is String else Vector3.INF
		if to is String:
			wings._close()
			wings._put(tops[to])
		else:
			wings._close()
			lv.stand_at(Vector3(to[0], 0, to[1]))
		_going = {}
		_wait = 0.0
		lv.hud.fade_to(0.0, 0.7)
		lv.progress.want()


func tick(dt: float) -> void:
	if lv.story.holds(["done:t4"]): # whoever falls in the battle below does not wake on a tower
		wings.home = Vector3.INF
	_carry(dt)
	var above := lv.cam.global_position.y > float(d.clouds) + 3.0
	for m in _sea:
		m.visible = above
	for f in _far: # the country round about lies under the clouds
		f.visible = not above
	if not _great.is_empty() and lv.gifts.grown("garuda") < 3 and not d.great.get("from", []).is_empty() and lv.story.holds(d.great.from):
		lv.gifts.grow("garuda", 3)
		lv.hud.say("Garuda", "The great one looks for your wings. Rise above it. Then fold them.", 7.0)
	for s in snakes.values():
		if s.state != "gone":
			_tick_snake(s, dt)
	for v in vents.values():
		v.air.on = v.open and not v.tail
		v.col.visible = v.air.on and lv.gifts.grown("garuda") >= 2
	if not young.is_empty():
		_tick_young(dt)
	if not _great.is_empty():
		_tick_great(dt)


func again() -> void:
	for y in young:
		if y.state == "back":
			y.state = "nest"
			if y.node.get_parent() != self:
				y.node.reparent(self)
			y.node.rotation = Vector3.ZERO
			y.node.position = y.place
	wings.load_up(null)
	lv.hero.mover.laden = false


func memory() -> Dictionary:
	return {"on": on, "gone": gone.keys(), "home": [wings.home.x, wings.home.y, wings.home.z] if wings and wings.home != Vector3.INF else []}


func recall(m: Dictionary) -> void:
	on = m.get("on", false)
	for k in m.get("gone", []):
		if snakes.has(k):
			_away(k, true)
		elif vents.has(k):
			_open(vents[k], true, true)
		elif k == "warm":
			_step_two(true)
		elif k.begins_with("great"):
			_strike_great(true)
		elif k.begins_with("post"):
			_topple(posts[int(k.trim_prefix("post"))], true)
		elif k.begins_with("young"):
			var y: Dictionary = young[int(k.trim_prefix("young"))]
			y.state = "safe"
			y.node.position = tops[d.nest.up if y.small else d.nest.down] + Vector3(-2.0 + young.find(y) * 1.5, 0, -1.5)
		gone[k] = true
	var p: Array = m.get("home", [])
	if p.size() == 3:
		wings.home = Vector3(p[0], p[1], p[2])
		wings.again()
