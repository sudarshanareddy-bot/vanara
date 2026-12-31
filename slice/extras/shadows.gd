extends SliceExtra
## Shadows that something in the sea reaches for (The Stolen Shadows). Each fire of an extra "fires" throws them away
## from itself, long and black. A watchman whose shadow reaches the water stands like stone; once it does not, he is free.
##   watch: {"id", "at": [x, z], "yaw", "look": a body from vanara.gd}
##   teach: throw (a small flame), carry (call one home, throw it on) or ring: the buttons for it, shown while he is near
##   solve: what the test robot does: [["throw", bowl], ["call", bowl], ["ring", [x, z]]]
##   dusk: which way shadows fall while no fire is near, in degrees; long: metres; all freed: done, "opens" hears of it.

const SHADE := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform float held = 0.0;
uniform float dark = 0.75;
float line(vec2 p, vec2 a, vec2 b, float r) { vec2 q = p - a; vec2 w = b - a; return length(q - w * clamp(dot(q, w) / dot(w, w), 0.0, 1.0)) - r; }
void fragment() {
	// u along the shadow from the feet, v across: a man with his arms a little out
	vec2 p = vec2(UV.x * 1.9, abs(UV.y - 0.5) * 1.15);
	float pull = held * 0.03 * sin(UV.x * 30.0 - TIME * 9.0);
	p.y += pull;
	float s = min(line(p, vec2(0.0, 0.10), vec2(0.85, 0.09), 0.075), line(p, vec2(0.8, 0.0), vec2(1.4, 0.0), 0.17));
	s = min(s, line(p, vec2(1.36, 0.16), vec2(0.82, 0.30), 0.055));
	s = min(s, length((p - vec2(1.72, 0.0)) * vec2(1.0, 1.15)) - 0.125);
	float soft = 0.015 + UV.x * 0.07;
	float a = smoothstep(soft, -soft, s);
	float rim = smoothstep(0.10, 0.0, abs(s)) * held;
	ALBEDO = mix(vec3(0.006, 0.008, 0.016), vec3(0.045, 0.012, 0.10) * (1.2 + sin(TIME * 6.0 + UV.x * 14.0)), rim * 0.8);
	ALPHA = clamp(a * mix(dark, 0.94, held) * (1.0 - UV.x * 0.25) + rim * 0.2, 0.0, 1.0);
}
"""
const N := 18

var watch: Array = []


func first() -> Dictionary:
	return {"watch": [], "dusk": 90.0, "long": 9.0, "teach": "", "solve": [], "when": []}


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	for q in d.watch:
		var w := SlicePlan.filled(q, {"yaw": 90.0, "look": "runner", "id": ""})
		var v := SliceVanara.new()
		if w.has("who"):
			v.set_meta("who", w.who)
		add_child(v)
		v.setup(w.look)
		v.position = lv.ground(w.at)
		v.rotation.y = deg_to_rad(w.yaw)
		var c := caster(v)
		c.id = w.id
		c.held = true
		watch.append(c)
	_still.call_deferred()


func _still() -> void:
	for c in watch:
		if c.held:
			c.who.play_clip("idle", 0.0)
			c.who.anim.advance(0.4)
			for i in 3: # a scene may begin at once: the shadow lies there already
				follow(c, 1.0)
			c.who.anim.speed_scale = 0.0


## One who throws a shadow: {who, way, long, held, tip}. The Seizer's fight uses these too.
func caster(who: Node3D) -> Dictionary:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = SHADE
	m.render_priority = 1
	var o := MeshInstance3D.new()
	o.material_override = m
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o)
	var a := deg_to_rad(d.dusk)
	return {"who": who, "mesh": o, "mat": m, "way": Vector2(sin(a), cos(a)), "long": float(d.long), "held": false, "free": 0.0, "tip": Vector3.ZERO, "id": "", "drawn": Vector2.ZERO}


## The nearest fire decides, and the ring of light before all others. Inside the ring there is no shadow at all.
func cast_by(p: Vector3) -> Dictionary:
	var best := {}
	var least := INF
	for x in lv.extras:
		if x.has_method("lights"):
			for l in x.lights():
				var off := Vector2(p.x - l.at.x, p.z - l.at.z).length()
				var cost := off - (100.0 if l.id == "ring" else 0.0)
				if off < float(l.far) and cost < least:
					least = cost
					best = l
	return best


func follow(c: Dictionary, dt: float) -> void:
	var p: Vector3 = c.who.position
	var l := cast_by(p)
	var a := deg_to_rad(d.dusk)
	var way := Vector2(sin(a), cos(a))
	var long := float(d.long)
	if not l.is_empty():
		var off := Vector2(p.x - l.at.x, p.z - l.at.z)
		way = off.normalized() if off.length() > 0.1 else way
		if l.id == "ring" and off.length() < 2.6:
			long = 0.0
	var turn: float = c.way.angle_to(way)
	c.way = c.way.rotated(turn * minf(dt * 3.5, 1.0)) # it swings round, one sees where it goes
	c.long = lerpf(c.long, long, minf(dt * 4.0, 1.0))
	c.tip = p + Vector3(c.way.x, 0, c.way.y) * c.long
	c.wet = c.long > 1.5 and lv.world.height(c.tip.x, c.tip.z) < SliceCountry.WATER - 0.05
	c.mat.set_shader_parameter("held", move_toward(float(c.mat.get_shader_parameter("held") if c.mat.get_shader_parameter("held") != null else 0.0), 1.0 if c.held else 0.0, dt * 2.0))
	var now := Vector2(c.way.angle(), c.long)
	if now.distance_to(c.drawn) > 0.004 or not c.has("at") or c.at.distance_to(p) > 0.01:
		c.drawn = now
		c.at = p
		_drape(c, p)


func _drape(c: Dictionary, p: Vector3) -> void:
	c.mesh.visible = c.long > 0.3
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var along := Vector3(c.way.x, 0, c.way.y)
	var side := Vector3(-c.way.y, 0, c.way.x)
	for i in N + 1:
		var k := float(i) / N
		for s in [0.0, 1.0]:
			var q: Vector3 = p + along * (k * c.long) + side * (s - 0.5) * lerpf(1.3, 2.7, k)
			q.y = maxf(lv.world.height(q.x, q.z), SliceCountry.WATER + 0.04) + 0.05
			im.surface_set_uv(Vector2(k, s))
			im.surface_add_vertex(q)
	im.surface_end()
	c.mesh.mesh = im


func tick(dt: float) -> void:
	for c in watch:
		follow(c, dt)
		if not c.held:
			continue
		c.free = 0.0 if c.wet else c.free + dt
		if c.free > 0.8:
			c.held = false
			c.who.anim.speed_scale = 1.0
			SliceBits.of(lv).wave(c.who.position, 2.4, Color(1.6, 1.2, 0.6), 0.5, true, 0.8)
			lv.audio.play_at("ward", c.who.position, -2.0, 1.2)
	_teach()
	if not on and not watch.is_empty() and watch.all(func(c): return not c.held):
		finish()


const LANDINGS := preload("res://slice/extras/landings.gd")


## The buttons for what helps here, as long as somebody near him is still held.
func _teach() -> void:
	if d.teach == "" or on or not lv.story.holds(d.when) or lv.tip != "":
		return
	if not watch.any(func(c): return c.held and c.who.position.distance_to(lv.hero.position) < 15.0):
		return
	match d.teach:
		"throw": lv.tip = LANDINGS.throw_words() + ":  light the bowl on the sea side"
		"ring": lv.tip = LANDINGS.ring_words() + ":  stand between the men and the sea"
		"carry":
			var w: Object = lv.gifts.ways.get("agni") if lv.gifts is SlicePowers else null
			if w and not w.held.is_empty():
				lv.tip = LANDINGS.throw_words() + " at a dark bowl:  throw the flame there"
			elif w and not w.bowls.values().any(func(b): return b.burns):
				lv.tip = LANDINGS.throw_words() + ":  light the pile of wood again"
			else:
				lv.tip = LANDINGS.throw_words() + " at a burning fire:  call the flame to you"


## Where the next fire belongs or is to be fetched: the sign stands there while he learns it.
func _next_fire() -> Vector3:
	if d.teach == "" or not lv.story.holds(d.when) or d.solve.is_empty():
		return Vector3.INF
	if d.teach == "ring":
		return lv.ground(d.solve[0][1])
	var w: Object = lv.gifts.ways.get("agni") if lv.gifts is SlicePowers else null
	if w == null or not w.bowls.has(d.solve[0][1]):
		return Vector3.INF
	var carries: bool = not w.held.is_empty()
	for s in d.solve:
		var b: Dictionary = w.bowls[s[1]]
		if s[0] == "throw" and not b.burns and (d.teach == "throw" or carries):
			if d.teach == "throw" or watch.any(func(c): return c.held and c.who.position.distance_to(w.top(b)) < 9.0):
				return w.top(b)
	if d.teach == "carry" and not carries:
		for b in w.bowls.values():
			if b.burns:
				return w.top(b)
		return w.top(w.bowls[d.solve[0][1]]) # all dark: the small bowl can be lit again
	return Vector3.INF


## The first who is still held.
func sign_at() -> Vector3:
	var best := super()
	var fire := _next_fire()
	if fire != Vector3.INF:
		return fire + Vector3(0, 1.2, 0)
	var least := INF
	for c in watch:
		var far: float = c.who.position.distance_to(lv.hero.position)
		if c.held and far < least:
			least = far
			best = c.who.position + Vector3(0, 2.0, 0)
	return best


## The test robot (tests/walk_tests.gd).
func robot(w: Object, m: SliceTask) -> bool:
	if not m.id in d.opens:
		return false
	var h := lv.hero
	for step: Array in d.solve:
		if step[0] == "ring":
			await w._go(lv.ground(step[1]), 0.8)
			w._stop()
			w._slay()
			lv.gifts._kindle(h)
			await w.t._frames(150)
			continue
		var f: SliceExtra = lv.extras.filter(func(x): return x.has_method("lights") and x.bowls.has(step[1]))[0]
		var at: Vector3 = f.top(f.bowls[step[1]])
		await w._go(at + Vector3(-5.0, 0, 0), 2.0)
		w._stop()
		w._slay()
		await w.t._frames(30)
		lv.gifts.aim.fixed = at
		lv.gifts.use(h)
		lv.gifts.aim.fixed = Vector3.INF
		await w.t._frames(170)
	w.t._check(on, "%s: every shadow is free (%s)" % [m.id, watch.map(func(c): return not c.held)])
	return true


func memory() -> Dictionary:
	return {"on": on, "free": watch.filter(func(c): return not c.held).map(func(c): return c.id)}


func recall(m: Dictionary) -> void:
	super.recall(m)
	for c in watch:
		if c.id in m.get("free", []):
			c.held = false
			c.who.anim.speed_scale = 1.0


func offers() -> String:
	return "stolen shadows" if d.teach != "" and not on and lv.story.holds(d.when) and lv.hero.position.distance_to(sign_at()) < 40.0 else ""
