extends SliceExtra
## Indrajit's rite: black posts that burn, and from post to post a thread of smoke that feeds the next one. A struck post
## goes dark, but whatever is still fed lights again at once. So he looks for the one that nothing feeds. A raised WALL
## across a thread cuts it (smoke flows round a single stone); a bronze fire wagon that rolls round its track feeds the
## posts it passes, and any stone in its way holds it. All dark and every wagon held: the ring is done for good.
##   "posts": [[x, z], ...], "feeds": [[from, to], ...] (numbers of posts),
##   "wagon": {"mid": [x, z], "half": [rx, rz], "pace": 2.6, "reach": 6.5, "from": 0..1 of its round}   or left out
## Checked by thought beforehand: tools/levels/rework/ch10.py solve(). Played by a robot: tools/check.sh posts:rw_rite_2

const RELIGHTS := 0.9 ## seconds until a fed post burns again
const EDGE := 1.1 ## so far must a wall reach past the thread on both sides
const HIGH := 2.3 ## of a post, to its bowl
const THREAD := """
shader_type spatial;
render_mode blend_mix, cull_disabled, shadows_disabled, unshaded, depth_draw_never;
uniform float lit = 1.0;
uniform float cut = 1.0;
uniform float pulse = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { VERTEX.y += (n(vec2(UV.x * 0.5 - TIME * 0.35, 3.0)) - 0.5) * 0.5; }
void fragment() {
	float t = TIME * 2.2;
	float a = n(vec2(UV.x * 0.9 - t, UV.y * 3.0)) * 0.6 + n(vec2(UV.x * 2.6 - t * 1.4, UV.y * 6.0 + 7.0)) * 0.4;
	float mid = 1.0 - abs(UV.y * 2.0 - 1.0);
	float body = smoothstep(0.42, 0.95, a * 0.95 + mid * 0.45) * smoothstep(0.0, 0.3, mid);
	float ember = smoothstep(0.88, 0.97, n(vec2(UV.x * 3.0 - t * 2.4, UV.y * 9.0))) * mid;
	float edge = body * (1.0 - smoothstep(0.25, 0.8, mid));
	float gone = 1.0 - smoothstep(cut - 0.6, cut, UV.x);
	ALBEDO = mix(vec3(0.035, 0.015, 0.05), vec3(0.42, 0.07, 0.26), edge * 0.45 + pulse * 0.4) + ember * vec3(2.4, 0.5, 0.25);
	ALPHA = clamp(body * 0.85 + ember, 0.0, 1.0) * lit * gone;
}
"""

var posts: Array = [] ## {at, lit, hot: it still feeds the next one (a fed post only flickers when struck, however quick he is), wait, fire, light, shake, node}
var feeds: Array = [] ## {a, b, mat, long, cut: how far the smoke gets, open: it reaches the next}
var wagon := {} ## {node, fire, k, held, feeds: post or -1, mat, thread}
var _told := {}
static var _shader: Shader


func first() -> Dictionary:
	return {"posts": [], "feeds": [], "wagon": {}}


func keeps_clear(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	if d.posts.any(func(q): return p.distance_to(Vector2(q[0], q[1])) < 4.5):
		return true
	for f in d.feeds:
		var a := Vector2(d.posts[f[0]][0], d.posts[f[0]][1])
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, Vector2(d.posts[f[1]][0], d.posts[f[1]][1]))) < 3.5:
			return true
	if d.wagon.is_empty():
		return false
	var r := Vector2((x - d.wagon.mid[0]) / d.wagon.half[0], (z - d.wagon.mid[1]) / d.wagon.half[1]).length()
	return absf(r - 1.0) * minf(d.wagon.half[0], d.wagon.half[1]) < 3.0


func begin() -> void:
	for q in d.posts:
		posts.append(_post(lv.ground(q)))
	for f in d.feeds:
		var m := _thread()
		feeds.append({"a": int(f[0]), "b": int(f[1]), "node": m, "mat": m.material_override, "long": _bowl(f[0]).distance_to(_bowl(f[1])), "cut": 99.0, "open": true, "pulse": 0.0})
		_lay(feeds[-1].node, _bowl(f[0]), _bowl(f[1]))
	if not d.wagon.is_empty():
		_build_wagon()


func _bowl(i: int) -> Vector3:
	return posts[i].at + Vector3(0, HIGH - 0.75, 0)


func _post(at: Vector3) -> Dictionary:
	var n := Node3D.new()
	add_child(n)
	n.global_position = at
	var m := SliceMason.new()
	m.box("ash", Vector3(0, -0.4, 0), Vector3(1.5, 0.62, 1.5), 0.1)
	m.box("iron", Vector3(0, 0.22, 0), Vector3(1.05, 0.2, 1.05), 0.15, PI / 4)
	m.turned("iron", Vector3(0, 0.4, 0), [[0.34, 0], [0.24, 0.25], [0.2, 0.9], [0.3, 1.0], [0.2, 1.1], [0.24, 1.4], [0.16, 1.5]], 8, 0.0, 0.12)
	for i in 4: # serpents' hoods that hold the bowl
		var a := i * TAU / 4
		m.bar("iron", Vector3(cos(a) * 0.2, 1.55, sin(a) * 0.2), Vector3(cos(a) * 0.52, 2.12, sin(a) * 0.52), 0.06)
	m.turned("bronze", Vector3(0, 1.85, 0), [[0.0, 0], [0.26, 0.05], [0.42, 0.26], [0.47, 0.42], [0.41, 0.4]], 14)
	m.turned("glow", Vector3(0, 2.1, 0), [[0.38, 0.0], [0.2, 0.08], [0.0, 0.1]], 10)
	m.put(n)
	var fire := SliceFx.fire(1.25, false)
	n.add_child(fire)
	fire.position = Vector3(0, HIGH - 0.2, 0)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.36, 0.2)
	light.omni_range = 7.5
	light.light_energy = 1.7
	light.position = Vector3(0, HIGH + 0.6, 0)
	n.add_child(light)
	var c := Vector2(at.x, at.z)
	lv.world.add_box(c, Vector2(0.55, 0.55), 0.0, at.y - 1.0, at.y + 2.2)
	return {"at": at, "lit": true, "wait": 0.0, "fire": fire, "light": light, "node": n, "shake": 0.0, "hot": true}


func _thread() -> MeshInstance3D:
	if not _shader:
		_shader = Shader.new()
		_shader.code = THREAD
	var n := MeshInstance3D.new()
	var m := ShaderMaterial.new()
	m.shader = _shader
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("hangs", true)
	add_child(n)
	return n


## Two bands crossed, so that it has a body from every side, sagging a little between its ends.
func _lay(n: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var long := a.distance_to(b)
	var side := (b - a).cross(Vector3.UP).normalized()
	for w in [side * 0.95, Vector3(0, 0.8, 0)]:
		for i in 14:
			var u := i / 14.0
			var v := (i + 1) / 14.0
			var p := a.lerp(b, u) - Vector3(0, sin(u * PI) * 0.35, 0)
			var q := a.lerp(b, v) - Vector3(0, sin(v * PI) * 0.35, 0)
			for c in [[p - w, u, 0], [q - w, v, 0], [q + w, v, 1], [p - w, u, 0], [q + w, v, 1], [p + w, u, 1]]:
				s.set_uv(Vector2(c[1] * long, c[2]))
				s.add_vertex(c[0] - global_position)
	n.mesh = s.commit()


# ------------------------------------------------------------------ the wagon
func _way(k: float) -> Vector3:
	var a := k * TAU
	return lv.ground([d.wagon.mid[0] + cos(a) * d.wagon.half[0], d.wagon.mid[1] + sin(a) * d.wagon.half[1]])


func _build_wagon() -> void:
	d.wagon = SlicePlan.filled(d.wagon, {"pace": 2.6, "reach": 6.5, "from": 0.0})
	var track := SliceMason.new() # its ruts are a ring of worn slabs
	var n := 56
	for i in n:
		var p := _way(float(i) / n)
		var q := _way((i + 1.0) / n)
		track.box("ash" if i % 3 else "deep", (p + q) * 0.5 - global_position - Vector3(0, 0.36, 0), Vector3(1.9, 0.42, p.distance_to(q) * 0.93), 0.04, atan2(q.x - p.x, q.z - p.z))
	track.put(self)
	var body := Node3D.new()
	add_child(body)
	var m := SliceMason.new()
	m.box("bronze", Vector3(0, 0.62, 0), Vector3(1.15, 0.22, 1.9))
	m.box("iron", Vector3(0, 0.84, 0), Vector3(0.95, 0.12, 1.6), 0.1)
	m.turned("bronze", Vector3(0, 0.94, 0), [[0.24, 0], [0.18, 0.18], [0.5, 0.42], [0.72, 0.72], [0.66, 0.9], [0.56, 0.84]], 16, 0.0, 0.06)
	m.turned("glow", Vector3(0, 1.62, 0), [[0.55, 0.0], [0.3, 0.1], [0.0, 0.13]], 12)
	m.bar("iron", Vector3(-0.75, 0.45, 0.62), Vector3(0.75, 0.45, 0.62), 0.05)
	m.bar("iron", Vector3(-0.75, 0.45, -0.62), Vector3(0.75, 0.45, -0.62), 0.05)
	m.put(body)
	var wheels := []
	for q in [Vector3(-0.72, 0.45, 0.62), Vector3(0.72, 0.45, 0.62), Vector3(-0.72, 0.45, -0.62), Vector3(0.72, 0.45, -0.62)]:
		var w := Node3D.new()
		body.add_child(w)
		w.position = q
		var o := SliceMason.new()
		o.at = Transform3D(Basis(Vector3.FORWARD, PI / 2), Vector3.ZERO)
		o.ring("bronze", Vector3.ZERO, 0.38, 0.07, 18)
		for i in 4:
			var a := i * TAU / 8
			o.bar("bronze", Vector3(cos(a) * 0.38, 0, sin(a) * 0.38), Vector3(-cos(a) * 0.38, 0, -sin(a) * 0.38), 0.035)
		o.turned("bronze", Vector3(0, -0.1, 0), [[0.0, 0], [0.12, 0.0], [0.12, 0.2], [0.0, 0.2]], 8)
		o.put(w)
		wheels.append(w)
	var fire := SliceFx.fire(1.5, true)
	body.add_child(fire)
	fire.position = Vector3(0, 1.75, 0)
	var th := _thread()
	wagon = {"node": body, "wheels": wheels, "k": float(d.wagon.from), "held": false, "feeds": -1, "thread": th, "mat": th.material_override, "slow": 1.0, "at": Vector3.ZERO, "box": lv.world.add_box(Vector2.ZERO, Vector2(0.7, 1.0), 0.0, 0.0, 1.7)}
	_roll(0.0)


## A stone of his just before it?
func _barred() -> bool:
	var p: Vector3 = wagon.at + Vector3(0, 0.4, 0)
	var ahead := _way(wagon.k + 2.0 / _round_long()) + Vector3(0, 0.4, 0)
	for m in lv.gifts.stones():
		if not m.has("doom") and m.box.y1 - m.low > 0.3 and (m.box.crosses(p, ahead) or _inside(m, ahead, 0.55)):
			return true
	return false


func _inside(m: Dictionary, p: Vector3, more: float) -> bool:
	var q: Vector2 = m.box.local(p).abs()
	return q.x < m.box.h.x + more and q.y < m.box.h.y + more


func _round_long() -> float:
	var a: float = d.wagon.half[0]
	var b: float = d.wagon.half[1]
	return PI * (3.0 * (a + b) - sqrt((3.0 * a + b) * (a + 3.0 * b)))


func _roll(dt: float) -> void:
	var barred := _barred() if dt > 0.0 else false
	var h := lv.hero
	var foot: bool = dt > 0.0 and Vector2(h.position.x - wagon.at.x, h.position.z - wagon.at.z).length() < 2.2 and h.position.y < wagon.at.y + 1.5 and (h.position - wagon.at).dot(wagon.node.global_basis.z) > 0.4
	if barred and not wagon.held:
		wagon.held = true
		lv.audio.play_at("slam", wagon.at, -3.0, 1.3)
		lv.kick(0.12)
	elif not barred:
		wagon.held = false
	wagon.slow = move_toward(wagon.slow, 0.0 if barred or foot else 1.0, dt * (12.0 if barred or foot else 1.5)) # it waits for whoever stands in its way
	# metres to share of the round: on an ellipse the same angle is not the same way
	var a: float = wagon.k * TAU
	var per := maxf(Vector2(sin(a) * d.wagon.half[0], cos(a) * d.wagon.half[1]).length() * TAU, 0.1)
	var go: float = float(d.wagon.pace) * float(wagon.slow) * dt
	wagon.k = fposmod(wagon.k + go / per, 1.0)
	var p := _way(wagon.k)
	var on_ := _way(wagon.k + 0.01)
	wagon.at = p
	wagon.node.global_position = p + Vector3(0, 0.05, 0)
	wagon.node.look_at(p + (p - on_) + Vector3(0, 0.05, 0)) # its own +z leads
	for w in wagon.wheels:
		w.rotate_x(go / 0.42)
	var b: SliceWorld.Box = wagon.box
	b.c = Vector2(p.x, p.z)
	b.yaw = atan2(on_.x - p.x, on_.z - p.z)
	b.y0 = p.y - 0.3
	b.y1 = p.y + 1.6
	# the nearest post in reach is fed
	var best := -1
	var far: float = d.wagon.reach
	for i in posts.size():
		var l := Vector2(posts[i].at.x - p.x, posts[i].at.z - p.z).length()
		if l < far:
			far = l
			best = i
	wagon.feeds = best
	wagon.thread.visible = best >= 0
	if best >= 0:
		_lay(wagon.thread, p + Vector3(0, 1.7, 0), _bowl(best))


# ------------------------------------------------------------------ stones of his
## Where a thread is cut by one of his walls: metres from its beginning, or -1.
func _cut_at(a: Vector3, b: Vector3) -> float:
	for m in lv.gifts.stones():
		if m.has("doom") or not m.wall:
			continue
		var p: Vector2 = m.box.local(a)
		var q: Vector2 = m.box.local(b)
		if p.y * q.y >= 0.0:
			continue
		var k := p.y / (p.y - q.y)
		if absf(lerpf(p.x, q.x, k)) < m.box.h.x - EDGE:
			return a.distance_to(b) * k
	return -1.0


## A wall clicks across the nearest thread, square to it; nothing is raised in the wagon itself or in a post.
func stone_spot(p: Vector3, wall: bool) -> Dictionary:
	if on:
		return {}
	if not wagon.is_empty() and Vector2(p.x - wagon.at.x, p.z - wagon.at.z).length() < (3.2 if wall else 2.1):
		return {"at": lv.ground([p.x, p.z]), "yaw": 0.0, "no": "The wagon is in the way"}
	if not wall:
		return {}
	var best := {}
	var far := 2.8
	for f in feeds:
		var a: Vector3 = posts[f.a].at
		var b: Vector3 = posts[f.b].at
		var q := Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(a.x, a.z), Vector2(b.x, b.z))
		var l := q.distance_to(Vector2(p.x, p.z))
		if l < far:
			far = l
			var way := Vector2(b.x - a.x, b.z - a.z)
			var k := clampf((q - Vector2(a.x, a.z)).length() / way.length(), 2.4 / way.length(), 1.0 - 2.4 / way.length())
			var at := Vector2(a.x, a.z) + way * k
			best = {"at": lv.ground([at.x, at.y]), "yaw": atan2(way.x, way.y)}
	return best


# ------------------------------------------------------------------ play
func _fed(i: int) -> bool:
	if not wagon.is_empty() and wagon.feeds == i:
		return true
	return feeds.any(func(f): return f.b == i and f.open and posts[f.a].hot)


func struck(h: SliceHero, _c: Dictionary) -> void:
	if on:
		return
	for i in posts.size():
		var p: Dictionary = posts[i]
		var to: Vector3 = p.at - h.position
		if absf(to.y) < 2.5 and Vector2(to.x, to.z).length() < 2.9 and Vector3(to.x, 0, to.z).normalized().dot(Vector3(sin(h.facing), 0, cos(h.facing))) > 0.1:
			p.shake = 0.3
			if p.lit:
				_dark(i)


func _dark(i: int) -> void:
	var p: Dictionary = posts[i]
	p.lit = false
	p.hot = _fed(i)
	p.wait = 0.0
	lv.audio.play_at("ward", p.at, -4.0, 1.4)
	SliceBits.of(lv).throw("shard", 8, p.at + Vector3(0, HIGH, 0), {"spread": 70.0, "speed": [1.5, 4.0], "fall": 9.0, "life": [0.4, 0.8], "size": [0.03, 0.08], "colours": [Color(2.4, 0.7, 0.25), Color(0.1, 0.07, 0.1)]})
	if _fed(i):
		for f in feeds:
			if f.b == i and f.open and posts[f.a].hot:
				f.pulse = 1.0
		_tell("fed", "The smoke lights it again. Something is feeding it")


func _tell(what: String, words: String) -> void:
	if not _told.has(what):
		_told[what] = true
		lv.hud.toast(words)


func tick(dt: float) -> void:
	if not wagon.is_empty() and not on:
		_roll(dt)
	for f in feeds:
		var a: Vector3 = posts[f.a].at
		var b: Vector3 = posts[f.b].at
		var c := _cut_at(a, b) if not on else -1.0
		f.open = c < 0.0
		if not f.open:
			_tell("cut", "The wall holds the smoke back")
		f.cut = lerpf(f.cut, c if c >= 0.0 else f.long + 1.0, minf(dt * 5.0, 1.0))
		f.pulse = move_toward(f.pulse, 0.0, dt * 1.1)
		var lit: float = f.mat.get_shader_parameter("lit") if f.mat.get_shader_parameter("lit") != null else 1.0
		f.mat.set_shader_parameter("lit", move_toward(lit, 1.0 if posts[f.a].lit else 0.0, dt * 2.2))
		f.mat.set_shader_parameter("cut", f.cut)
		f.mat.set_shader_parameter("pulse", f.pulse)
	for i in posts.size():
		var p: Dictionary = posts[i]
		if not p.lit and not on and (p.hot or _fed(i)):
			p.hot = true
			p.wait += dt
			if p.wait > RELIGHTS:
				p.lit = true
				lv.audio.play_at("ignite", p.at, -6.0, 0.8)
		else:
			p.wait = 0.0
		p.fire.visible = p.lit
		p.light.light_energy = move_toward(p.light.light_energy, 1.7 + sin(Time.get_ticks_msec() * 0.011 + i * 2.0) * 0.25 if p.lit else 0.0, dt * 9.0)
		if p.shake > 0.0:
			p.shake = maxf(p.shake - dt, 0.0)
			p.node.rotation.z = sin(p.shake * 60.0) * p.shake * 0.08
	if not on and not posts.any(func(p): return p.hot):
		if wagon.is_empty() or wagon.held:
			_done()
		else:
			_tell("wagon", "The wagon still rolls. It will light them again")


func _done() -> void:
	if not wagon.is_empty():
		wagon.thread.visible = false
	lv.kick(0.25)
	lv.audio.play_at("ward", posts[0].at, 0.0, 0.5)
	finish()


## What still burns, for the check and the sign over the goal.
func burning() -> Array:
	return range(posts.size()).filter(func(i): return posts[i].hot)


func sign_at() -> Vector3:
	var mid := Vector3.ZERO
	for p in posts:
		mid += p.at / posts.size()
	return mid + Vector3(0, 3.5, 0)


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		for p in posts:
			p.lit = false
			p.hot = false
		if not wagon.is_empty():
			wagon.thread.visible = false
