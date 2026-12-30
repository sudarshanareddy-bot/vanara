extends SliceExtra
## Surya's second step: the long ray. The small sun, laid into the open hands of a bronze figure, becomes a ray that goes
## on from mirror to mirror until stone stops it. Along all of it lotuses open, what lives in the dark turns to stone,
## black water clears and false walls come apart. The way of the light is worked out from what really stands there.
## Angles are those of the whole game: yaw 0 looks along +z, 90 along +x. A ray along u or v (kit6.py) turns by a
## quarter on a mirror that looks to 0, 90, 180 or 270.
##   hands:   {"id", "at", "yaw": where the ray leaves, "lock": flag: light that comes back into the empty hands raises it}
##   mirrors: {"id", "at", "sets": [normal, ...] each a yaw or {"from": [x, z, y], "to": [x, z, y]}, "now": which one,
##             "rail": [[x, z], [x, z]] he pushes it along by walking against it, "stops": [0..1, ...] where it settles, "place": 0..1,
##             "who": "hero" (E turns it) or a name: only turn() from outside does}
##   wheels:  {"id", "at", "y": middle, "yaw": where it looks, "r", "stay": seconds it goes on turning (-1: for good), "opens": flag}
##   walls:   {"id", "at", "yaw", "size": [wide, high, deep]}: false ones. No joints, no dust; light shows it was never there.
##   pools:   {"id", "at", "r", "opens": flag}: black water that clears where the ray passes over it.

const Flag := preload("res://slice/extras/flag.gd")
const HIGH := 1.75 ## metres above the floor the light runs
const NEAR := 2.6
const WIDE := 1.5 ## so far beside the ray its light still counts
const PACE := 2.0 ## of a mirror on wheels
const LAMPS := 12
signal struck_by(what: Dictionary) ## the light has just reached a wheel, a hand or a wall

var hands: Array = [] ## {d, at (the light in his hands), way, node, box, glow}
var mirrors: Array = [] ## {d, id, node, head, face, at, now, sets, rail, place, box, glow, turning}
var wheels: Array = [] ## {d, id, disc, at, way, lit (seconds left), k}
var walls: Array = [] ## {d, id, node, box, gone}
var pools: Array = [] ## {d, id, mat, at, clear}
var held := -1 ## the hand that holds the sun
var path: Array[Vector3] = []
var reached: Array = [] ## what the light falls on now, pieces of the arrays above
var _bars: Array = []
var _lamps: Array = []
var _spot: MeshInstance3D
var _mine := {} ## boxes that do not stop the light
var _look_t := 0.0
var _grip := 0.0
var _hum := 0.0

const WATER := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float clear = 0.0;
uniform float r = 3.0;
varying vec3 wp;
varying vec2 lp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; lp = VERTEX.xz; }
void fragment() {
	float a = texture(noise, wp.xz * 0.16 + vec2(TIME * 0.013, TIME * 0.008)).r;
	float b = texture(noise, wp.xz * 0.23 - vec2(TIME * 0.016, -TIME * 0.006)).r;
	float d = length(lp) / r;
	float here = smoothstep(clear * 1.35 - 0.02, clear * 1.35 - 0.34, d + (a - 0.5) * 0.25); // it clears from the middle outward
	float web = pow(1.0 - clamp(abs(a - b) * 5.0, 0.0, 1.0), 5.0);
	float film = smoothstep(0.42, 0.60, texture(noise, wp.xz * 0.5 + a * 0.2).r);
	vec3 foul = mix(vec3(0.004, 0.005, 0.006), vec3(0.030, 0.026, 0.034), film);
	vec3 pure = mix(vec3(0.03, 0.30, 0.34), vec3(0.10, 0.55, 0.55), a) + vec3(1.0, 0.85, 0.5) * web * 0.55;
	ALBEDO = mix(foul, pure, here);
	EMISSION = here * (vec3(0.02, 0.16, 0.18) + vec3(1.0, 0.75, 0.35) * web * 0.35);
	ROUGHNESS = mix(0.22, 0.04, here);
	SPECULAR = 0.7;
	vec2 g = vec2(a - 0.5, b - 0.5) * 0.35;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(g.x, 1.0, g.y)), 0.0)).xyz);
}
"""


func first() -> Dictionary:
	return {"hands": [], "mirrors": [], "wheels": [], "walls": [], "pools": [], "gold": 0.5, "tint": [0.62, 0.53, 0.42]}


static func dir_of(yaw: float) -> Vector3:
	var a := deg_to_rad(yaw)
	return Vector3(sin(a), 0, cos(a))


func _spot_at(q: Array) -> Vector3:
	var p := lv.ground(q)
	return Vector3(p.x, float(q[2]) if q.size() > 2 else p.y + HIGH, p.z)


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	for q: Dictionary in d.hands:
		_hand(q)
	for q: Dictionary in d.mirrors:
		_mirror(q)
	for q: Dictionary in d.wheels:
		_wheel(q)
	for q: Dictionary in d.walls:
		_false_wall(q)
	for q: Dictionary in d.pools:
		_pool(q)
	for i in LAMPS:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.78, 0.45)
		l.omni_range = 7.5
		l.omni_attenuation = 1.2
		l.light_volumetric_fog_energy = 0.7
		l.visible = false
		add_child(l)
		_lamps.append(l)
	_spot = SliceGlory.put(self, SliceGlory.quad(3.4), SliceGlory.mat("pool", Color(1.0, 0.82, 0.5)))
	_spot.visible = false


func _stone(kind := "courses") -> ShaderMaterial:
	return Carved.stone(float(d.gold), kind, SliceRealm.col(d.tint))


static func _bronze(shine := 0.35) -> StandardMaterial3D:
	var b := StandardMaterial3D.new()
	b.albedo_color = Color(0.66, 0.42, 0.19)
	b.metallic = 0.7
	b.roughness = shine
	return b


# ------------------------------------------------------------------ what stands there
## A bronze servant of the sun on a carved foot, both hands held out like a bowl.
func _hand(q: Dictionary) -> void:
	var n := Node3D.new()
	add_child(n)
	n.global_position = lv.ground(q.at)
	n.rotation.y = deg_to_rad(float(q.yaw))
	Carved._put(n, Carved.turned([[1.05, -0.4], [1.05, 0.10], [0.98, 0.16], [0.80, 0.22], [0.80, 0.30]], 12), _stone("vine"))
	var f := SliceVanara.new()
	n.add_child(f)
	f.setup("prince")
	f.position.y = 0.30
	f.scale = Vector3.ONE * 1.12
	f.play_clip("Idle", 0.0)
	f.anim.seek(0.4, true)
	f.anim.speed_scale = 0.0
	f.set_meta("hangs", true)
	var metal := _bronze()
	for x in SliceActor._all(f, "MeshInstance3D"):
		x.material_override = metal
	var bowl := Carved._put(n, Carved.turned([[0.02, -0.16], [0.14, -0.14], [0.27, -0.05], [0.34, 0.06], [0.31, 0.06], [0.24, -0.02], [0.02, -0.08]], 20), Carved.stone(1.0, "beads", Color(0.6, 0.45, 0.3), 1.0), Vector3(0, HIGH - 0.22, 0.72))
	bowl.rotation.y = 0.0
	var halo := Carved._put(n, Carved.disc_mesh(0.62), Carved.stone(1.0, "sun", Color(0.6, 0.45, 0.3), 1.0), Vector3(0, 2.02, -0.32), PI)
	var halo2 := Carved._put(n, Carved.disc_mesh(0.62), Carved.stone(1.0, "sun", Color(0.6, 0.45, 0.3), 1.0), Vector3(0, 2.02, -0.34))
	var p := n.global_position
	var b := lv.world.add_box(Vector2(p.x, p.z), Vector2(0.75, 0.75), n.rotation.y, p.y - 1.0, p.y + 2.6)
	_mine[b] = true
	var way := dir_of(float(q.yaw))
	hands.append({"d": q, "id": q.id, "at": p + Vector3(0, HIGH, 0) + way * 0.72, "foot": p, "way": way, "node": n, "fig": f, "halo": [halo, halo2], "lit": 0.0})
	_reach_out.call_deferred(hands[-1])


## His two hands under the bowl.
func _reach_out(h: Dictionary) -> void:
	var sk: Skeleton3D = h.fig.skel
	if sk == null:
		return
	for s in ["L", "R"]:
		var up := sk.find_bone("DEF-upper_arm." + s)
		var low := sk.find_bone("DEF-forearm." + s)
		var hand := sk.find_bone("DEF-hand." + s)
		if up < 0 or low < 0 or hand < 0:
			return
		var to: Vector3 = h.at + Vector3(0, -0.24, 0) + h.way.cross(Vector3.UP) * (0.17 if s == "R" else -0.17) - h.way * 0.10
		_bend(sk, up, low, hand, sk.global_transform.affine_inverse() * to, sk.global_transform.basis.inverse() * Vector3.DOWN)


## Two bones reach a point; `pole`: where the elbow points. (skeleton space)
static func _bend(sk: Skeleton3D, a: int, b: int, c: int, to: Vector3, pole: Vector3) -> void:
	var pa := sk.get_bone_global_pose(a)
	var pb := sk.get_bone_global_pose(b)
	var pc := sk.get_bone_global_pose(c)
	var la := pa.origin.distance_to(pb.origin)
	var lb := pb.origin.distance_to(pc.origin)
	var way := to - pa.origin
	var far := clampf(way.length(), 0.05, (la + lb) * 0.995)
	var x := (la * la - lb * lb + far * far) / (2.0 * far)
	var side := (pole - way.normalized() * pole.dot(way.normalized())).normalized()
	var elbow := pa.origin + way.normalized() * x + side * sqrt(maxf(la * la - x * x, 0.0))
	pa.basis = Basis(Quaternion((pb.origin - pa.origin).normalized(), (elbow - pa.origin).normalized())) * pa.basis
	sk.set_bone_global_pose(a, pa)
	pb = sk.get_bone_global_pose(b)
	pc = sk.get_bone_global_pose(c)
	pb.basis = Basis(Quaternion((pc.origin - pb.origin).normalized(), (to - pb.origin).normalized())) * pb.basis
	sk.set_bone_global_pose(b, pb)


func _mirror(q: Dictionary) -> void:
	var m := {"d": q, "id": q.id, "now": int(q.get("now", 0)), "sets": [], "glow": 0.0, "turning": 0.0, "place": float(q.get("place", 0.0)), "rail": [], "rolls": 0.0, "wait": 0.0, "speed": 0.0}
	var n := Node3D.new()
	add_child(n)
	if q.has("rail"):
		m.rail = [lv.ground(q.rail[0]), lv.ground(q.rail[1])]
		_rail(m.rail[0], m.rail[1], q.get("stops", []))
		n.global_position = m.rail[0].lerp(m.rail[1], m.place)
		_cart(n, m)
	else:
		n.global_position = lv.ground(q.at)
		SliceOrnatePieces.put(n, "mirror_foot", "sandstone", lv)
	SliceOrnatePieces.put(n, "mirror_stem", "bronze", lv)
	m.node = n
	var at := n.global_position + Vector3(0, HIGH, 0)
	for s in q.sets:
		if s is Dictionary:
			var c := at
			m.sets.append(((_spot_at(s.to) - c).normalized() - (c - _spot_at(s.from)).normalized()).normalized())
		else:
			m.sets.append(dir_of(float(s)))
	var head := Node3D.new()
	head.position.y = HIGH
	n.add_child(head)
	SliceOrnatePieces.put(head, "mirror_frame", "bronze", lv)
	var face := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 0.80
	disc.bottom_radius = 0.80
	disc.height = 0.05
	disc.radial_segments = 40
	face.mesh = disc
	face.rotation.x = PI / 2
	face.position.z = 0.05
	var sheen := StandardMaterial3D.new()
	sheen.albedo_color = Color(1.0, 0.86, 0.55)
	sheen.metallic = 1.0
	sheen.roughness = 0.10
	sheen.emission_enabled = true
	sheen.emission = Color(1.0, 0.74, 0.36)
	sheen.emission_energy_multiplier = 0.12
	face.material_override = sheen
	face.set_meta("dressed", true)
	head.add_child(face)
	m.head = head
	m.face = sheen
	head.quaternion = _facing(m)
	var p := n.global_position
	m.box = lv.world.add_box(Vector2(p.x, p.z), Vector2(0.78, 0.78), 0.0 if m.rail.is_empty() else n.rotation.y, p.y - 1.0, p.y + 2.9)
	_mine[m.box] = true
	mirrors.append(m)


static func _turned_to(normal: Vector3) -> Quaternion:
	return Basis.looking_at(-normal, Vector3.UP).get_rotation_quaternion()


func _facing(m: Dictionary) -> Quaternion:
	return (m.node.global_transform.basis.get_rotation_quaternion().inverse() * _turned_to(m.sets[m.now])).normalized()


## A little chariot of the sun: a carved car, four spoked wheels, two bronze horses' heads would be too much here.
func _cart(n: Node3D, m: Dictionary) -> void:
	var way: Vector3 = (m.rail[1] - m.rail[0]) * Vector3(1, 0, 1)
	n.rotation.y = atan2(way.x, way.z)
	Carved.panel(n, Vector3(1.15, 0.34, 1.45), Vector3(0, 0.44, 0), _stone("vine"))
	Carved.panel(n, Vector3(1.30, 0.10, 1.60), Vector3(0, 0.66, 0), _stone("beads"))
	m.spokes = []
	var gold := Carved.stone(1.0, "sun", Color(0.6, 0.45, 0.3), 1.0)
	for x in [-1.0, 1.0]:
		for z in [-0.48, 0.48]:
			var hub := Node3D.new()
			n.add_child(hub)
			hub.position = Vector3(x * 0.66, 0.36, z)
			var out := Carved._put(hub, Carved.disc_mesh(0.35), gold, Vector3(x * 0.05, 0, 0), -x * PI * 0.5)
			out.set_meta("dressed", true)
			Carved._put(hub, Carved.disc_mesh(0.35), gold, Vector3(-x * 0.03, 0, 0), x * PI * 0.5)
			var rim := MeshInstance3D.new()
			var t := TorusMesh.new()
			t.inner_radius = 0.30
			t.outer_radius = 0.37
			t.rings = 24
			t.ring_segments = 8
			rim.mesh = t
			rim.material_override = _bronze()
			rim.rotation.z = PI * 0.5
			rim.set_meta("dressed", true)
			hub.add_child(rim)
			m.spokes.append(hub)
	var stem := Carved._put(n, Carved.turned([[0.42, 0.70], [0.36, 0.76], [0.20, 0.80]], 12), _stone("beads"))
	stem.set_meta("dressed", true)


## Two bronze grooves in the floor, and a small lotus where a mirror settles.
func _rail(a: Vector3, b: Vector3, stops: Array) -> void:
	var way := (b - a) * Vector3(1, 0, 1)
	var n := Node3D.new()
	add_child(n)
	n.global_position = (a + b) * 0.5
	n.rotation.y = atan2(way.x, way.z)
	var long := way.length() + 1.7
	Carved.panel(n, Vector3(1.78, 0.30, long), Vector3(0, -0.115, 0), _stone("courses"))
	for x in [-0.66, 0.66]:
		var bar := Carved.panel(n, Vector3(0.13, 0.12, long - 0.1), Vector3(x, 0.0, 0), _stone())
		bar.material_override = _bronze(0.28)
	for z in [-1.0, 1.0]: # a stone at each end stops it
		Carved.panel(n, Vector3(1.6, 0.42, 0.24), Vector3(0, 0.12, z * (long * 0.5 + 0.05)), _stone("beads"))
	for s in stops:
		var disc := Carved._put(n, Carved.disc_mesh(0.42), Carved.stone(1.0, "lotus", Color(0.6, 0.45, 0.3), 1.0), Vector3(0, 0.045, (float(s) - 0.5) * way.length()))
		disc.rotation.x = -PI * 0.5


func _wheel(q: Dictionary) -> void:
	var r: float = q.get("r", 1.5)
	var n := Node3D.new()
	add_child(n)
	var p := lv.ground(q.at)
	n.global_position = Vector3(p.x, float(q.get("y", p.y + HIGH)), p.z)
	n.rotation.y = deg_to_rad(float(q.yaw))
	Carved._put(n, Carved.turned([[r * 1.20, -0.35], [r * 1.20, 0.02], [r * 1.12, 0.10], [r * 1.02, 0.10], [r * 1.0, 0.0]], 36), _stone("vine")).rotation.x = PI * 0.5
	var disc := Node3D.new()
	n.add_child(disc)
	disc.position.z = 0.08
	var gold := Carved.stone(1.0, "sun", Color(0.6, 0.45, 0.3), 1.0).duplicate()
	Carved._put(disc, Carved.disc_mesh(r), gold, Vector3.ZERO, PI)
	var back := Carved._put(disc, Carved.disc_mesh(r), gold, Vector3(0, 0, -0.02))
	back.set_meta("dressed", true)
	if q.get("post", false): # it stands free, on two carved posts
		for s in [-1.0, 1.0]:
			var post := Vector3(s * (r * 1.2 + 0.2), p.y - n.global_position.y, 0)
			Carved.panel(n, Vector3(0.45, n.global_position.y - p.y + r + 0.9, 0.45), post + Vector3(0, (n.global_position.y - p.y + r) * 0.5 - 0.2, 0), _stone("vine"))
		Carved.panel(n, Vector3(r * 2.4 + 1.3, 0.4, 0.6), Vector3(0, r * 1.2 + 0.25, 0), _stone("frieze"))
		Carved.panel(n, Vector3(r * 2.4 + 1.1, 0.7, 0.8), Vector3(0, p.y - n.global_position.y + 0.05, 0), _stone("frieze"))
		_mine[lv.world.add_box(Vector2(p.x, p.z), Vector2(r * 1.2 + 0.5, 0.4), n.rotation.y, p.y - 1.0, n.global_position.y + r + 1.0)] = true
	wheels.append({"d": q, "id": q.id, "disc": disc, "mat": gold, "at": n.global_position + dir_of(float(q.yaw)) * 0.1, "way": dir_of(float(q.yaw)), "r": r, "lit": 0.0, "k": 0.0, "tick": 0.0})


## Too clean: one face without a joint, and no dust before it.
func _false_wall(q: Dictionary) -> void:
	var n := Node3D.new()
	add_child(n)
	n.global_position = lv.ground(q.at)
	n.rotation.y = deg_to_rad(float(q.yaw))
	var s: Array = q.size
	Carved.panel(n, Vector3(s[0], s[1] + 0.6, s[2]), Vector3(0, float(s[1]) * 0.5 - 0.3, 0), Carved.stone(float(d.gold), str(q.get("carve", "lotus")), SliceRealm.col(d.tint)))
	var p := n.global_position
	var box := lv.world.add_box(Vector2(p.x, p.z), Vector2(float(s[0]) * 0.5, maxf(float(s[2]) * 0.5, 0.3)), n.rotation.y, p.y - 1.0, p.y + maxf(float(s[1]), 7.5))
	_mine[box] = true
	walls.append({"d": q, "id": q.id, "node": n, "box": box, "at": p, "size": Vector3(s[0], s[1], s[2]), "yaw": n.rotation.y, "gone": false, "burn": 0.0})


func _pool(q: Dictionary) -> void:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = WATER
	m.set_shader_parameter("noise", SliceRakshasa.noise())
	m.set_shader_parameter("r", float(q.r))
	var c := CylinderMesh.new()
	c.top_radius = float(q.r)
	c.bottom_radius = float(q.r)
	c.height = 0.02
	c.radial_segments = 48
	var at := lv.ground(q.at)
	if q.has("y"):
		at.y = float(q.y)
	Carved._put(self, c, m, at + Vector3(0, float(q.get("up", 0.05)), 0)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pools.append({"d": q, "id": q.id, "mat": m, "at": at, "clear": 0.0, "goes": false})


# ------------------------------------------------------------------ by name
func piece(id_: String) -> Dictionary:
	for list: Array in [hands, mirrors, wheels, walls, pools]:
		for x: Dictionary in list:
			if x.id == id_:
				return x
	return {}


## Somebody turns a mirror (to = -1: one on).
func turn(id_: String, to := -1) -> void:
	var m := piece(id_)
	m.now = posmod(m.now + 1 if to < 0 else to, m.sets.size())
	m.turning = 0.45
	lv.audio.play_at("click", m.node.global_position, 0.0, 0.7)
	_look_t = 0.0


func sun() -> SliceExtra:
	return other("small_sun")


## He lays the sun into the hands before him (small_sun.gd asks when he presses the button).
func takes(h: SliceHero) -> bool:
	for i in hands.size():
		if _by(hands[i].foot, NEAR):
			held = i
			sun().at = hands[i].at
			sun()._pop = 1.0
			h.facing = atan2(hands[i].foot.x - h.position.x, hands[i].foot.z - h.position.z)
			lv.audio.play_at("bell", hands[i].at, 0.0, 0.8)
			lv.audio.play_at("ward", hands[i].at, -3.0, 1.3)
			if not on: # the first time, the whole hall sees it
				on = true
				SliceGlory.dawn_burst(lv, hands[i].foot, 5.0)
				lv.kick(0.15)
			_look_t = 0.0
			return true
	return false


func _by(p: Vector3, far: float) -> bool:
	var h := lv.hero
	return h.mover.grounded() and absf(h.position.y - p.y) < 1.5 and Vector2(h.position.x - p.x, h.position.z - p.z).length() < far


## Does light of the ray fall on somebody who stands at p?
func lit(p: Vector3, more := 0.0) -> bool:
	for i in path.size() - 1:
		var q := Geometry3D.get_closest_point_to_segment(p + Vector3(0, 1.2, 0), path[i], path[i + 1])
		if Vector2(q.x - p.x, q.z - p.z).length() < WIDE + more and absf(q.y - p.y - 1.2) < 2.0:
			return true
	return false


# ------------------------------------------------------------------ the way of the light
func trace() -> void:
	path.clear()
	reached.clear()
	if held < 0:
		return
	var at: Vector3 = hands[held].at
	var way: Vector3 = hands[held].way
	var last: Variant = hands[held]
	path.append(at)
	for i in 14:
		var hit := _next(at, way, last)
		path.append(hit.at)
		if hit.what.is_empty():
			return
		reached.append(hit.what)
		if not hit.has("normal") or hit.what.turning > 0.0:
			return
		var n: Vector3 = hit.normal
		if way.dot(n) > -0.15: # it falls on the back of the mirror
			return
		at = hit.at
		way = _aim(at, way.bounce(n), hit.what)
		last = hit.what


## The hand of the builder of this house: a mirror that almost meets the next one meets it.
func _aim(at: Vector3, way: Vector3, but: Dictionary) -> Vector3:
	for x: Dictionary in mirrors + wheels:
		if x != but:
			var to: Vector3 = (_mid(x) - at).normalized()
			if to.dot(way) > 0.997:
				return to
	return way


func _mid(x: Dictionary) -> Vector3:
	return x.node.global_position + Vector3(0, HIGH, 0) if x.has("sets") else x.at


func _next(at: Vector3, way: Vector3, but: Dictionary) -> Dictionary:
	var best := {"far": _to_stone(at, way, 90.0), "what": {}}
	var look := func(far: float, what: Dictionary, normal: Variant = null) -> void:
		if far > 0.3 and far < best.far:
			best.far = far # (changed, not replaced: a lambda keeps its own copy of the name)
			best.what = what
			best.erase("normal")
			if normal != null:
				best.normal = normal
	for m: Dictionary in mirrors:
		if m != but:
			var c := _mid(m) - at
			var far := c.dot(way)
			if (c - way * far).length() < 0.62:
				look.call(far, m, m.sets[m.now])
	for w: Dictionary in wheels:
		var turned_ := way.dot(w.way)
		if turned_ < -0.2:
			var far: float = (w.at - at).dot(w.way) / turned_
			if (at + way * far).distance_to(w.at) < w.r:
				look.call(far, w)
	for h: Dictionary in hands:
		if h != but:
			var c: Vector3 = h.foot + Vector3(0, HIGH, 0) - at
			if (c - way * c.dot(way)).length() < 0.6:
				look.call(c.dot(way) - 0.7, h)
	for w: Dictionary in walls:
		if not w.gone:
			look.call(_through(w.box, at, way), w)
	best.at = at + way * best.far
	if best.has("normal"):
		best.at = _mid(best.what)
	return best


## Where it goes into this box; INF if it does not.
static func _through(b: SliceWorld.Box, at: Vector3, way: Vector3) -> float:
	var p := b.local(at)
	var v := Vector2(way.x, way.z).rotated(b.yaw)
	var near := 0.0
	var far := INF
	for q: Array in [[p.x, v.x, -b.h.x, b.h.x], [p.y, v.y, -b.h.y, b.h.y], [at.y, way.y, b.y0, b.y1]]:
		if absf(q[1]) < 0.00001:
			if q[0] < q[2] or q[0] > q[3]:
				return INF
			continue
		var a: float = (q[2] - q[0]) / q[1]
		var c: float = (q[3] - q[0]) / q[1]
		near = maxf(near, minf(a, c))
		far = minf(far, maxf(a, c))
	return near if near <= far else INF


func _to_stone(at: Vector3, way: Vector3, far: float) -> float:
	var s := 0.4
	while s < far:
		var p := at + way * s
		if lv.world.height(p.x, p.z) > p.y:
			break
		s += 0.4
	far = minf(s, far)
	for b in lv.world.boxes:
		if not _mine.has(b) and b.y1 > b.y0:
			var t := _through(b, at, way)
			if t > 0.05 and t < far:
				far = t
	return far


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	var s := sun()
	if s and s.how != "hands":
		held = -1
	_buttons(dt)
	for m: Dictionary in mirrors:
		m.turning = maxf(m.turning - dt, 0.0)
		m.head.quaternion = m.head.quaternion.slerp(_facing(m), 1.0 - exp(-9.0 * dt))
	_look_t -= dt
	if _look_t <= 0.0 or mirrors.any(func(m): return m.speed != 0.0 or m.turning > 0.0):
		_look_t = 0.2
		trace()
	_shine(dt)
	for m: Dictionary in mirrors:
		m.glow = move_toward(m.glow, 1.0 if m in reached else 0.0, dt * 4.0)
		m.face.emission_energy_multiplier = 0.12 + 2.6 * m.glow
	for w: Dictionary in wheels:
		_tick_wheel(w, dt)
	for h: Dictionary in hands:
		if h.d.has("lock"):
			h.lit = h.lit + dt if h in reached else 0.0
			if h.lit > 0.4:
				Flag.raise(lv, h.d.lock)
	for w: Dictionary in walls:
		if not w.gone and w in reached:
			w.burn += dt
			if w.burn > 0.7:
				_fade(w)
	for p: Dictionary in pools:
		if not p.goes and over(p.at, float(p.d.r) * 0.8):
			clear(p)
		if p.goes and p.clear < 1.0:
			p.clear = minf(p.clear + dt * 0.45, 1.0)
			p.mat.set_shader_parameter("clear", p.clear)


func over(at: Vector3, far: float) -> bool:
	for i in path.size() - 1:
		var q := Geometry3D.get_closest_point_to_segment(at + Vector3(0, HIGH, 0), path[i], path[i + 1])
		if Vector2(q.x - at.x, q.z - at.z).length() < far and absf(q.y - at.y - HIGH) < 4.0:
			return true
	return false


func clear(p: Dictionary) -> void:
	p.goes = true
	lv.audio.play_at("ward", p.at, -4.0, 1.5)
	if p.d.has("opens"):
		Flag.raise(lv, p.d.opens)


func _fade(w: Dictionary) -> void:
	w.gone = true
	var up: Vector3 = Vector3(0, w.size.y * 0.5, 0)
	SliceWonder.untrue(lv, w.at + up * 0.4, w.size.x, w.size.y)
	lv.audio.play_at("ward", w.at, 0.0, 0.7)
	_drop(w)
	struck_by.emit(w)
	if w.d.has("opens"):
		Flag.raise(lv, w.d.opens)
	_look_t = 0.0


func _drop(w: Dictionary) -> void:
	w.gone = true
	w.node.visible = false
	lv.world.boxes.erase(w.box)


func _tick_wheel(w: Dictionary, dt: float) -> void:
	var stay: float = w.d.get("stay", -1.0)
	var was: bool = w.lit > 0.0
	if w in reached:
		w.lit = stay if stay > 0.0 else INF
		if not was:
			lv.audio.play_at("bell", w.at, 0.0, 0.7)
			struck_by.emit(w)
	else:
		w.lit = maxf(w.lit - dt, 0.0)
	var now: bool = w.lit > 0.0
	if now != was and w.d.has("opens"):
		Flag.raise(lv, w.d.opens, now)
	w.k = move_toward(w.k, 1.0 if now else 0.0, dt * 1.5)
	if w.k > 0.0:
		var slow := 1.0 if stay < 0.0 else clampf(w.lit / minf(stay, 8.0), 0.15, 1.0) # one sees that it is running down
		w.disc.rotation.z += dt * 0.9 * w.k * slow
		w.mat.set_shader_parameter("glow", 1.3 * w.k * (0.45 + 0.55 * slow))
		if now and stay > 0.0 and not w in reached:
			w.tick -= dt
			if w.tick <= 0.0:
				w.tick = 1.0 if w.lit > 8.0 else 0.45
				lv.audio.play_at("click", w.at, -8.0, 1.1)


func _world_stick() -> Vector3:
	var s := lv.hero._stick()
	return lv.views.right() * s.x + lv.views.ahead() * s.y


func _buttons(dt: float) -> void:
	var h := lv.hero
	if not h.input_enabled or h.dead:
		return
	var s := sun()
	for q: Dictionary in hands:
		if s and s.how == "hand" and _by(q.foot, NEAR):
			lv.tip = "[s_gift]  Lay the sun into his hands"
	var pushed := false
	for m: Dictionary in mirrors:
		var c: Vector3 = m.node.global_position
		m.wait = maxf(m.wait - dt, 0.0)
		m.speed = 0.0
		if m.rail.is_empty():
			if m.d.get("who", "hero") == "hero":
				_turn_button(m)
			continue
		var rail: Vector3 = m.rail[1] - m.rail[0]
		var long := rail.length()
		var along := rail.normalized()
		var off := (h.position - c) * Vector3(1, 0, 1)
		var move := _world_stick()
		var side := signf(-off.dot(along)) # which way he would push it
		var beside := (off - along * off.dot(along)).length()
		if _by(c, 1.75) and beside < 0.8 and move.dot(along * side) > 0.55 and h.mover.state == "ground" and h.action in ["", "Push"]:
			_grip += dt
			pushed = true
			if _grip > 0.12:
				h.facing = lerp_angle(h.facing, atan2(along.x * side, along.z * side), minf(12.0 * dt, 1.0))
				if h.action != "Push":
					h.stop_action()
					h.play_action("Push", 1.0, 0.15)
				h.action_left = 0.15
				if m.wait <= 0.0:
					m.speed = PACE * side
		if m.speed == 0.0 and not pushed: # let go near a lotus, it rolls into it
			for k in m.d.get("stops", []):
				var to: float = (float(k) - m.place) * long
				if absf(to) > 0.01 and absf(to) < 0.8:
					m.speed = signf(to) * minf(0.9, absf(to) / dt)
		if m.speed != 0.0:
			var was: float = m.place
			m.place = clampf(m.place + m.speed * dt / long, 0.0, 1.0)
			for k: float in m.d.get("stops", []):
				if pushed and (was - k) * (m.place - k) < 0.0 or absf(m.place - k) < 0.0001 and absf(was - k) > 0.0001:
					m.place = k
					m.wait = 0.55
					lv.audio.play_at("click", c, -2.0, 0.6)
			var gone: float = (m.place - was) * long
			m.node.global_position = m.rail[0].lerp(m.rail[1], m.place)
			m.box.c = Vector2(m.node.global_position.x, m.node.global_position.z)
			lv.world.moved(m.box)
			for hub in m.spokes:
				hub.rotation.x += gone / 0.36
			m.rolls -= absf(gone)
			if m.rolls < 0.0:
				m.rolls = 0.7
				lv.audio.play_at("slam", c, -17.0, 1.6)
			if gone == 0.0:
				m.speed = 0.0
		_turn_button(m)
	if not pushed:
		_grip = 0.0
		if h.action == "Push":
			h.stop_action()


func _turn_button(m: Dictionary) -> void:
	if not _by(m.node.global_position, 2.1):
		return
	lv.tip = "[s_interact]  Turn the mirror" + ("" if m.rail.is_empty() else "      Walk against it to push it")
	if Input.is_action_just_pressed("s_interact") and m.turning <= 0.0:
		turn(m.id)


# ------------------------------------------------------------------ how it looks
func _bar(i: int) -> Dictionary:
	while _bars.size() <= i:
		var set_ := {"a": Vector3.INF, "b": Vector3.INF, "t": 0.0, "rods": []}
		for wide: float in [1.15, 0.46]:
			var c := CylinderMesh.new()
			c.top_radius = wide * 0.5
			c.bottom_radius = wide * 0.5
			c.height = 1.0
			c.radial_segments = 16
			c.rings = 1
			c.cap_top = false
			c.cap_bottom = false
			var m := SliceGlory.mat("ray", Color(1.0, 0.70, 0.24, 0.9 if wide < 1.0 else 0.42))
			var n := SliceGlory.put(self, c, m)
			set_.rods.append([n, m])
		_bars.append(set_)
	return _bars[i]


func _shine(dt: float) -> void:
	var gone := 0.0
	for i in maxi(_bars.size(), path.size() - 1):
		var b := _bar(i)
		if i >= path.size() - 1:
			b.a = Vector3.INF
			for r in b.rods:
				r[0].visible = false
			continue
		var from := path[i]
		var to := path[i + 1]
		var long := from.distance_to(to)
		if b.a.distance_to(from) > 1.5 or b.b.distance_to(to) > 3.0 and absf((b.b - b.a).normalized().dot((to - from).normalized())) < 0.99:
			b.t = -gone / 40.0 # it shoots out anew
		b.t += dt
		if b.a != from or b.b != to:
			b.a = from
			b.b = to
			var up := (to - from).normalized()
			var turned_ := Basis(Quaternion(Vector3.UP, up)) if absf(up.y) < 0.999 else Basis()
			for r in b.rods:
				r[0].global_transform = Transform3D(turned_ * Basis.from_scale(Vector3(1, maxf(long, 0.01), 1)), (from + to) * 0.5)
				r[1].set_shader_parameter("long", long)
		for r in b.rods:
			r[0].visible = b.t > 0.0
			r[1].set_shader_parameter("t", maxf(b.t, 0.0))
		gone += long
	var total := gone
	var step := maxf(total / LAMPS, 5.0)
	for i in LAMPS:
		var l: OmniLight3D = _lamps[i]
		var s := (i + 0.5) * step
		l.visible = s < total
		if l.visible:
			l.global_position = _along(s) + Vector3(0, 0.2, 0)
			l.light_energy = lerpf(l.light_energy, 1.9 + 0.12 * sin(lv.elapsed * 2.3 + i), minf(dt * 8.0, 1.0))
		else:
			l.light_energy = 0.0
	_spot.visible = path.size() > 1 and (reached.is_empty() or reached.size() < path.size() - 1)
	if _spot.visible:
		var back := (path[-2] - path[-1]).normalized()
		_spot.global_position = path[-1] + back * 0.12
		_spot.look_at(path[-1] - back, Vector3.UP if absf(back.y) < 0.95 else Vector3.RIGHT)
		if randf() < dt * 14.0:
			SliceBits.of(lv).throw("glow", 1, path[-1] + back * 0.2, {"spread": 80.0, "speed": [0.2, 0.9], "round": 0.5, "high": 0.4, "fall": -0.4, "life": [0.6, 1.5], "size": [0.02, 0.05], "colours": [Color(3.0, 2.2, 0.8)]})
	for q: Dictionary in hands:
		for x: MeshInstance3D in q.halo:
			x.rotation.z += dt * (0.5 if held >= 0 and hands[held] == q or q in reached else 0.0)


func _along(s: float) -> Vector3:
	for i in path.size() - 1:
		var long := path[i].distance_to(path[i + 1])
		if s <= long:
			return path[i].lerp(path[i + 1], s / maxf(long, 0.01))
		s -= long
	return path[-1]


# ------------------------------------------------------------------ again, save, robot
func again() -> void:
	held = -1


func memory() -> Dictionary:
	return {"on": on, "mirrors": mirrors.map(func(m): return [m.id, m.now, snappedf(m.place, 0.001)]), "gone": walls.filter(func(w): return w.gone).map(func(w): return w.id),
		"clear": pools.filter(func(p): return p.goes).map(func(p): return p.id), "wheels": wheels.filter(func(w): return w.lit == INF).map(func(w): return w.id)}


func recall(m: Dictionary) -> void:
	super.recall(m)
	for q in m.get("mirrors", []):
		var x := piece(q[0])
		if x.is_empty():
			continue
		x.now = int(q[1]) % x.sets.size()
		if not x.rail.is_empty():
			x.place = float(q[2])
			x.node.global_position = x.rail[0].lerp(x.rail[1], x.place)
			x.box.c = Vector2(x.node.global_position.x, x.node.global_position.z)
			lv.world.moved(x.box)
	for w in walls:
		if w.id in m.get("gone", []) and not w.gone:
			_drop(w)
	for p in pools:
		if p.id in m.get("clear", []):
			p.goes = true
	for w in wheels:
		if w.id in m.get("wheels", []):
			w.lit = INF


func stands_open() -> void:
	for w in walls:
		if not w.gone:
			_drop(w)
