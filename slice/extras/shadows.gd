extends SliceExtra
## Shadows that something in the sea reaches for (The Stolen Shadows). Each fire of an extra "fires" throws them away
## from itself, long and black. A watchman whose shadow reaches the water stands like stone; once it does not, he is free.
##   watch: {"id", "at": [x, z], "yaw", "look": a body from vanara.gd}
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
	return {"watch": [], "dusk": 90.0, "long": 9.0}


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	for q in d.watch:
		var w := SlicePlan.filled(q, {"yaw": 90.0, "look": "runner", "id": ""})
		var v := SliceVanara.new()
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
			c.who.play_clip("idle")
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
	if not on and not watch.is_empty() and watch.all(func(c): return not c.held):
		finish()


func memory() -> Dictionary:
	return {"on": on, "free": watch.filter(func(c): return not c.held).map(func(c): return c.id)}


func recall(m: Dictionary) -> void:
	super.recall(m)
	for c in watch:
		if c.id in m.get("free", []):
			c.held = false
			c.who.anim.speed_scale = 1.0
