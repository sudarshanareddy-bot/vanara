extends PolyStage
## Rama against a giant, at night: who=ravana (fire and purple) or who=kumbhakarna
## (red ground, blue smoke). The light tells who matters: warm on the giant's breast,
## a cold edge behind him, the glowing arrow on the other side.
##   godot --rendering-driver vulkan res://slice/poly/scenes/duel.tscn -- who=ravana out=/tmp/x.png

const LOOKS := {
	"ravana": {"high": Color(0.045, 0.03, 0.075), "smoke": Color(0.20, 0.09, 0.15), "gap": Color(0.50, 0.25, 0.15), "edge": Color(0.66, 0.20, 0.95), "ground": Color(0.62, 0.13, 0.05), "cloud": Color(0.16, 0.10, 0.15)},
	"kumbhakarna": {"high": Color(0.02, 0.02, 0.07), "smoke": Color(0.07, 0.05, 0.36), "gap": Color(0.55, 0.27, 0.14), "edge": Color(0.16, 0.10, 1.0), "ground": Color(0.75, 0.05, 0.03), "cloud": Color(0.10, 0.10, 0.24)}}


var who := "ravana"
var giant: Node3D
var rama: Node3D
var arms: Node3D
var bow := {}
var fires := []
var smoke: MultiMesh
var sparks: MultiMesh
var burst: MultiMesh ## earth thrown up where the club lands
var landed := Vector3.INF


func hill(x: float, z: float) -> float:
	return sin(x * 0.33 + z * 0.21) * 0.16 + 0.42 * exp(-pow((x - 4.4) / 3.0, 2.0) - pow((z - 4.0) / 2.6, 2.0)) # the rise Rama stands on


func _ready() -> void:
	rng.seed = 5
	options()
	who = opt.get("who", "ravana")
	floor_of = hill
	var l: Dictionary = LOOKS[who]
	light(Vector3(6, 9, -8), l.edge, 0.32, l.high, l.gap, 0.22, 0.0, l.smoke)
	_sky(l)
	lift_clouds(l)
	clouds(260, 150.0, l.cloud, Vector3(0, 0, -1), 900.0, 1.5)
	_land(l)
	_war()
	if who == "ravana":
		giant = person("ravana_empty", Vector3(-2.3, 0, 0), 0.42, 3.1, ["open", "grip"])
		arms = holder(blade)
		arms.scale = Vector3.ONE * 3.1
	else:
		giant = person("kumbhakarna_empty", Vector3(-4.2, 0, -4.8), 0.70, 6.2, ["grip", "grip"])
		arms = holder(club)
		arms.scale = Vector3.ONE * 6.2
	rama = person("rama_empty", Vector3(3.55, 0, 4.2), -0.50, 1.12, ["grip", "grip"])
	_bow()
	look(Vector3(0.3, 1.35, 13.5), Vector3(0.0, 3.25, 0.0), 37.0)
	begin(giant, 0.4)
	_giant_light(giant, l, 6.5)
	_rama_light(rama.position + Vector3.UP * hill(3.55, 4.2), l)
	play(_moment)


const CUTS := {"k_still": [[Vector3(0.3, 1.0, 14.6), Vector3(0.0, 5.05, 0.0), 46.0], [Vector3(0.3, 1.0, 14.6), Vector3(0.0, 5.05, 0.0), 46.0]],
	"k_wide": [[Vector3(1.2, 1.0, 15.4), Vector3(0.1, 5.2, 0.0), 46.0], [Vector3(0.2, 0.9, 14.2), Vector3(-0.2, 4.7, 0.0), 46.0]],
	"still": [[Vector3(0.3, 1.35, 13.5), Vector3(0.0, 3.25, 0.0), 37.0], [Vector3(0.3, 1.35, 13.5), Vector3(0.0, 3.25, 0.0), 37.0]],
	"wide": [[Vector3(1.0, 1.35, 14.2), Vector3(0.1, 3.25, 0.0), 37.0], [Vector3(0.2, 1.25, 13.0), Vector3(-0.1, 3.15, 0.0), 37.0]],
	"rama": [[Vector3(1.6, 1.9, 7.6), Vector3(3.45, 1.95, 4.1), 30.0], [Vector3(1.9, 1.9, 7.3), Vector3(3.45, 1.98, 4.1), 27.0]],
	"giant": [[Vector3(0.6, 3.2, 8.0), Vector3(-2.3, 4.4, 0.0), 33.0], [Vector3(0.1, 3.4, 6.8), Vector3(-2.3, 4.7, 0.0), 31.0]],
	"giant2": [[Vector3(1.8, 1.3, 9.0), Vector3(-3.7, 8.2, -4.8), 50.0], [Vector3(1.2, 1.3, 7.8), Vector3(-3.8, 9.2, -4.8), 50.0]]}


func _camera(t: float) -> void:
	var name: String = opt.get("cut", "still")
	var c: Array = CUTS[name if who == "ravana" or not CUTS.has("k_" + name) else "k_" + name]
	var u := smoothstep(0.0, 1.0, (t - float(opt.from)) / maxf(float(opt.to) - float(opt.from), 0.1))
	cam.fov = lerpf(c[0][2], c[1][2], u)
	var shake := Vector3.ZERO
	if who != "ravana" and t > HIT:
		shake = Vector3(sin(t * 61.0), sin(t * 47.0), 0) * 0.10 * exp(-(t - HIT) * 4.0)
	cam.look_at_from_position(c[0][0].lerp(c[1][0], u) + shake, c[0][1].lerp(c[1][1], u) + shake)


const PUFFS := 26
const LOOSE := 4.6 ## the arrow goes
const HIT := 4.0 ## the club comes down


func _moment(t: float) -> void:
	_camera(t)
	_fire(t)
	if who == "ravana":
		_ravana(t)
	else:
		_kumbhakarna(t)
	_archer(t)


func _archer(t: float) -> void:
	var f := rama
	var l := [0.27, -0.06, 0.45]
	var r := [-0.27, 0.08, -1.05]
	f.position.y = hill(f.position.x, f.position.z)
	var pull := smoothstep(0.8, 2.4, t)
	var gone := smoothstep(LOOSE, LOOSE + 0.12, t)
	begin(f, t, {"DEF-spine.001": [0, -0.12, 0], "DEF-spine.002": [-0.04, -0.22, 0.0], "DEF-spine.003": [-0.03, -0.18, 0.0], "DEF-neck": [0, -0.25, 0], "DEF-head": [-0.05, -0.42, 0.0]}, 0.055)
	feet(f, l, r)
	var own := f.global_transform.basis.orthonormalized()
	var k := f.scale.y
	var goal := bone_at(giant, "DEF-spine.003")
	var chin := bone_at(f, "DEF-head") + own * Vector3(-0.045, -0.045, 0.150) * k
	var d := (goal - chin).normalized()
	d = (d + Vector3.DOWN * 0.10).normalized()
	var up := (Vector3.UP - d * d.y + own * Vector3(0, 0, 0.12)).normalized()
	up = (up - d * up.dot(d)).normalized()
	var fist := chin + d * (0.66 + 0.02 * sin(t * 1.7)) * k
	grip(f, "R", fist, up, Vector3.DOWN - own * Vector3(0.2, 0, 0.6))
	var string := fist - d * lerpf(0.21, 0.60, pull * (1.0 - gone)) * k
	var hand := fist - d * lerpf(lerpf(0.24, 0.62, pull), 0.80, gone) * k
	grip(f, "L", hand + own * Vector3(0, 0, 0.0), up, -d + Vector3.UP * 0.25 + own * Vector3(0.3, 0, 0))
	var g := in_hand(f, "R")
	bow.node.global_transform = Transform3D(Basis(-d, up, (-d).cross(up)).scaled(Vector3.ONE * k), g.origin)
	var a: Vector3 = bow.node.global_transform * Vector3(0.205, 0.86, 0)
	var b: Vector3 = bow.node.global_transform * Vector3(0.205, -0.86, 0)
	string += g.origin - fist
	_between(bow.s1, a, string)
	_between(bow.s2, b, string)
	var tail := string
	if t > LOOSE:
		tail = string + d * (t - LOOSE) * 34.0
	bow.arrow.visible = t < LOOSE or (goal - tail).dot(d) > 0.6
	bow.arrow.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, d)).scaled(Vector3.ONE * k), tail)
	bow.lamp.position = tail + d * 0.8 if bow.arrow.visible else goal + Vector3(0.4, 0, 1.0)
	bow.lamp.light_energy = 0.9 if t < LOOSE else 2.0 if bow.arrow.visible else 7.0 * exp(-(t - LOOSE - 0.2) * 3.0)


func _between(n: Node3D, a: Vector3, b: Vector3) -> void:
	n.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, (b - a).normalized())) * Basis.from_scale(Vector3(1, (b - a).length(), 1)), a)


func _bow() -> void:
	var wood := mat(Color(0.33, 0.14, 0.07), 0.6)
	var gold := mat(Color(0.95, 0.58, 0.12), 0.35, 0.5)
	bow.node = holder(func() -> void:
		var last := Vector3.ZERO
		for i in 15:
			var u := i / 7.0 - 1.0
			var p := Vector3(0.27 * u * u - 0.6 * maxf(0.0, absf(u) - 0.86), u * 0.88, 0)
			if i > 0:
				var w := 0.010 + 0.011 * (1.0 - absf(u))
				rod(last, p, [w, w], gold if i in [1, 7, 8, 14] else wood, 6)
			last = p)
	for q in ["s1", "s2"]:
		bow[q] = holder(func() -> void: rod(Vector3.ZERO, Vector3.UP, [0.004, 0.004], mat(Color(0.95, 0.92, 0.85)), 4))
	var m := mat(Color(0.7, 0.9, 1.0))
	m.emission_enabled = true
	m.emission = Color(0.45, 0.75, 1.0)
	m.emission_energy_multiplier = 5.0
	bow.arrow = holder(func() -> void:
		rod(Vector3.ZERO, Vector3(0, 0.80, 0), [0.009, 0.009], m, 5)
		rod(Vector3(0, 0.78, 0), Vector3(0, 0.92, 0), [0.035, 0.0], m, 4))
	bow.lamp = lamp(Vector3.ZERO, Color(0.45, 0.75, 1.0), 0.9, 3.0)


func _ravana(t: float) -> void:
	var g := giant
	var up := smoothstep(0.6, 2.8, t)
	var hurt := smoothstep(LOOSE + 0.18, LOOSE + 0.42, t) * (1.0 - 0.6 * smoothstep(LOOSE + 0.9, LOOSE + 2.0, t))
	var breath := 0.02 * sin(t * 1.4)
	g.position.y = -0.02
	begin(g, t * 0.6, {"DEF-spine.001": [-0.02 - 0.10 * hurt, 0, 0], "DEF-spine.002": [-0.05 + breath - 0.16 * hurt, 0.08, 0.0], "DEF-spine.003": [-0.04 + breath, 0.05, 0.0], "DEF-head": [0.12 + 0.20 * hurt, 0.18 + 0.05 * sin(t * 0.7), 0.03 * sin(t)]}, 0.10 + 0.03 * hurt, Vector3(0, 0, -0.05 * hurt))
	feet(g, [0.34, 0.10, 0.45], [-0.36, 0.02, -0.60])
	var own := g.global_transform.basis.orthonormalized()
	var way := own * Vector3(lerpf(-0.55, -0.62, up), lerpf(0.40, 0.78, up), lerpf(0.72, 0.10, up))
	grip(g, "R", g.global_transform * Vector3(lerpf(-0.55, -0.72, up), lerpf(0.98, 1.36, up) + breath, lerpf(0.30, 0.30, up)), way, own * Vector3(-0.4, -1.0, -0.4))
	arms.global_transform = in_hand(g, "R").scaled_local(Vector3.ONE * 3.1)
	# the other hand dares the archer to come
	point(g, "L", bone_at(g, "DEF-upper_arm.L") + own * Vector3(0.85, -0.42 + 0.2 * hurt, 0.65), 0.90, own * Vector3(0.2, -1, -0.5), own * Vector3(0, 0.6, 0.6))


func _kumbhakarna(t: float) -> void:
	var g := giant
	var down := pow(clampf((t - HIT + 0.55) / 0.55, 0.0, 1.0), 2.2)
	var ready := smoothstep(0.0, 2.6, t) * (1.0 - down)
	var breath := 0.015 * sin(t * 1.4)
	g.position.y = -0.05
	begin(g, t * 0.5, {"DEF-spine.001": [0.02 - 0.08 * ready + 0.34 * down, 0, 0], "DEF-spine.002": [-0.02 - 0.08 * ready + 0.22 * down + breath, 0, 0], "DEF-head": [0.30 + 0.05 * ready - 0.25 * down, 0.0, 0.0]}, 0.10 + 0.20 * down, Vector3(0, 0, 0.10 * down))
	feet(g, [0.30, 0.26, 0.25], [-0.34, -0.14, -0.55])
	var own := g.global_transform.basis.orthonormalized()
	var a := lerpf(lerpf(1.05, 1.62, smoothstep(0.0, 2.6, t)), -0.78, down) # from over his head to the ground
	var mid := (bone_at(g, "DEF-upper_arm.L") + bone_at(g, "DEF-upper_arm.R")) * 0.5
	var r := lerpf(0.46, 0.52, down) * g.scale.y
	var at := mid + own * Vector3(-0.02, sin(a) * r, cos(a) * r + 0.10 * g.scale.y * (1.0 - down))
	var b := a + lerpf(0.55, 0.0, down)
	var ax := (own * Vector3(-0.50 * (1.0 - down), sin(b), cos(b))).normalized()
	grip(g, "R", at, ax, own * Vector3(-1.0, -0.3, 0.2))
	grip(g, "L", at - ax * 0.125 * g.scale.y, ax, own * Vector3(1.0, -0.3, 0.2))
	var h := in_hand(g, "R")
	arms.global_transform = h.scaled_local(Vector3.ONE * 6.2)
	if t < HIT:
		return
	if landed == Vector3.INF:
		landed = arms.global_transform * Vector3(0, 1.0, 0)
		landed.y = hill(landed.x, landed.z)
	for i in 44:
		var q := t - HIT
		var way := Vector3(sin(i * 2.4), 1.5 + 1.3 * fposmod(i * 0.618, 1.0), cos(i * 2.4)) * (1.6 + 2.6 * fposmod(i * 0.37, 1.0))
		var p := landed + way * q + Vector3.DOWN * 4.9 * q * q
		p.y = maxf(p.y, hill(p.x, p.z) + 0.03)
		var w := 0.07 + 0.22 * pow(fposmod(i * 0.77, 1.0), 2.0)
		burst.set_instance_transform(i, Transform3D(Basis(Vector3(1, i % 3, 0.4).normalized(), minf(q, 1.2) * 6.0 + i).scaled(Vector3.ONE * w), p))


func _war() -> void: # what a battle leaves behind
	var wood := mat(Color(0.22, 0.11, 0.07), 0.9)
	var iron := mat(Color(0.42, 0.40, 0.42), 0.4, 0.4)
	for i in 26: # spears left standing, and shields
		var x := rng.randf_range(-11, 11)
		var z := rng.randf_range(-13, 1.0)
		if absf(x + 2.6) < 2.6:
			x += 5.5 * signf(x + 2.6)
		var p := Vector3(x, hill(x, z) - 0.1, z)
		var d := Vector3(rng.randfn() * 0.28, 1, rng.randfn() * 0.28).normalized()
		if i % 4 < 3:
			rod(p, p + d * 2.1, [0.028, 0.022], wood, 5)
			rod(p + d * 2.05, p + d * 2.45, [0.06, 0.0], iron, 4)
			if i % 6 == 0: # a torn banner
				var u := Vector3(1, 0, 0.3).normalized()
				put(flat(PackedVector3Array([p + d * 2.0, p + d * 1.95 + u * 0.55, p + d * 1.5 + u * 0.85, p + d * 1.35 + u * 0.5, p + d * 1.2]), [0, 1, 4, 1, 3, 4, 1, 2, 3, 0, 4, 1, 1, 4, 3, 1, 3, 2]), mat(Color(0.45, 0.05, 0.04), 0.95), Vector3.ZERO)
		else:
			rod(p + Vector3(0, 0.15, 0), p + Vector3(0, 0.15, 0) + Vector3(d.x, 0.35, 0.8).normalized() * 0.13, [0.50, 0.42, 0.10, 0.0], mat(Color(0.50, 0.26, 0.10), 0.5, 0.3), 9)
	for c in [Vector3(7.0, 0.0, -3.0), Vector3(-9.0, 0.0, -5.0)]: # a broken chariot wheel
		var q := Basis(Vector3(0.3, 1, 0.1).normalized(), 0.5) * Basis(Vector3.RIGHT, 0.35)
		for i in 12:
			if i in [3, 4]:
				continue
			var e := func(k: float, w: float) -> Vector3: return c + Vector3(0, 0.75, 0) + q * Vector3(cos(TAU * k / 12.0), sin(TAU * k / 12.0), 0) * w
			rod(e.call(i, 1.0), e.call(i + 1, 1.0), [0.075, 0.075], wood, 5)
			if i % 2 == 0:
				rod(e.call(i, 0.0), e.call(i, 1.0), [0.05, 0.035], wood, 5)
	# fires, each with a light of its own; smoke that climbs from them; sparks
	var hot := mat(Color(1.0, 0.45, 0.08))
	hot.emission_enabled = true
	hot.emission = Color(1.0, 0.30, 0.04)
	hot.emission_energy_multiplier = 2.6
	var core := mat(Color(1.0, 0.8, 0.3))
	core.emission_enabled = true
	core.emission = Color(1.0, 0.62, 0.16)
	core.emission_energy_multiplier = 4.0
	for p in [[Vector3(7.4, 0, -3.6), 1.0], [Vector3(-8.2, 0, -5.8), 1.3], [Vector3(2.4, 0, -10.0), 1.5], [Vector3(-13.0, 0, -13.0), 2.0], [Vector3(12.5, 0, -14.0), 2.2], [Vector3(5.9, 0, -20.0), 1.8]]:
		p[0].y = hill(p[0].x, p[0].z)
		var tongues := []
		for i in 9:
			var a := TAU * i / 9.0 * 1.618
			var o := Vector3(cos(a), 0, sin(a)) * 0.10 * i * 0.5
			var h := lerpf(1.25, 0.45, i / 9.0)
			tongues.append(holder(func() -> void: rod(Vector3.ZERO, Vector3(0, h, 0), [0.10, 0.20, 0.13, 0.0], core if i < 3 else hot, 5)))
			tongues[i].position = p[0] + o * p[1]
		fires.append({"t": tongues, "at": p[0], "k": p[1], "l": lamp(p[0] + Vector3(0, 0.9 * p[1], 0.3), Color(1.0, 0.42, 0.12), 3.0, 6.5 * p[1])})
	var dark := ShaderMaterial.new() # soft at its edge, lit a little from the fire below
	dark.shader = Shader.new()
	dark.shader.code = """shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
varying float high;
void vertex() { high = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y; }
void fragment() {
	float f = max(dot(NORMAL, VIEW), 0.0);
	ALBEDO = mix(vec3(0.20, 0.055, 0.018), vec3(0.018, 0.013, 0.026), smoothstep(0.5, 6.0, high));
	ALPHA = pow(f, 1.8) * 0.42;
}"""
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 14
	ball.rings = 7
	smoke = many(ball, dark, _none(6 * PUFFS), false).multimesh
	burst = many(stone(93, 1, 6, 0.15), mat(Color(0.30, 0.13, 0.09), 0.95), _none(44)).multimesh
	sparks = many(stone(92, 0, 1, 0.2), core, _none(130), false).multimesh


func _none(n: int) -> Array:
	var l := []
	for i in n:
		l.append(Transform3D(Basis.IDENTITY, Vector3(0, -50, 0)))
	return l


func _fire(t: float) -> void:
	for j in fires.size():
		var f: Dictionary = fires[j]
		for i in f.t.size():
			var s := sin(t * (7.0 + i * 0.9) + i * 2.1 + j)
			f.t[i].scale = Vector3(1.0 - 0.12 * s, 1.0 + 0.24 * s + 0.12 * sin(t * 13.0 + i), 1.0 - 0.12 * s) * f.k
			f.t[i].rotation.z = 0.14 * sin(t * 3.1 + i) - 0.06
		f.l.light_energy = 3.0 + 0.7 * sin(t * 11.0 + j) + 0.4 * sin(t * 17.0)
		for i in PUFFS:
			var u := fposmod(i / float(PUFFS) + t * 0.045 + j * 0.13, 1.0)
			var w: float = f.k * (0.25 + 1.75 * u) * smoothstep(0.0, 0.08, u) * (1.0 - smoothstep(0.90, 1.0, u))
			var at: Vector3 = f.at + Vector3(u * u * 4.0 + (0.25 + 1.1 * u) * sin(i * 2.4 + t * 0.4), 1.0 + u * 8.5, -0.5 + 0.8 * u * cos(i * 1.7)) * f.k
			smoke.set_instance_transform(j * PUFFS + i, Transform3D(Basis(Vector3(0.3, 1, 0.2).normalized(), i * 1.7 + t * 0.25).scaled(Vector3(w, w * 0.85, w) * 0.72 + Vector3.ONE * 0.001), at))
	for i in 130:
		var u := fposmod(i * 0.618 + t * (0.10 + 0.05 * (i % 3)), 1.0)
		var p := Vector3(fposmod(i * 7.31, 22.0) - 11.0 + sin(t * 1.3 + i) * 0.5 + u * 1.5, u * 7.0, fposmod(i * 3.77, 14.0) - 9.0)
		sparks.set_instance_transform(i, Transform3D(Basis(Vector3.UP, t * 3.0 + i).scaled(Vector3.ONE * 0.016 * (1.0 - u) + Vector3.ONE * 0.001), p))


func lift_clouds(l: Dictionary) -> void: # a little light from the fires below, so that their planes can be read
	var up := DirectionalLight3D.new()
	up.light_color = l.gap
	up.light_energy = 0.55
	up.shadow_enabled = false
	add_child(up)
	up.look_at_from_position(Vector3(4, -6, -5), Vector3.ZERO)


func _sky(l: Dictionary) -> void:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = """shader_type sky;
uniform vec3 high : source_color; uniform vec3 smoke : source_color; uniform vec3 gap : source_color;
uniform sampler2D n : filter_linear_mipmap, repeat_enable;
void sky() {
	vec2 u = EYEDIR.xy / max(-EYEDIR.z, 0.25);
	float h = u.y + 0.06 * (texture(n, u * vec2(0.35, 0.9)).r - 0.5);
	float s = texture(n, u * 0.30 + 0.17).r * 0.65 + texture(n, u * 0.95).r * 0.35;
	vec3 c = mix(high, smoke, smoothstep(0.38, 0.78, s + 0.16 * smoothstep(0.3, -0.7, u.x)));
	c = mix(gap * mix(0.8, 1.15, s), c, smoothstep(-0.02, 0.17, h - 0.05 * u.x));
	COLOR = c;
}"""
	var t := NoiseTexture2D.new()
	t.width = 512
	t.height = 512
	t.seamless = true
	var f := FastNoiseLite.new()
	f.frequency = 0.008
	f.fractal_octaves = 5
	f.domain_warp_enabled = true
	t.noise = f
	m.set_shader_parameter("n", t)
	m.set_shader_parameter("high", l.high)
	m.set_shader_parameter("smoke", l.smoke)
	m.set_shader_parameter("gap", l.gap)
	env.sky.sky_material = m


func _land(l: Dictionary) -> void:
	var pts := PackedVector3Array()
	var tris := []
	for j in 41:
		for i in 61:
			var x := (i - 30) * 1.6 + rng.randf_range(-0.4, 0.4)
			var z := 12.0 - j * 1.6 + rng.randf_range(-0.4, 0.4)
			var y := hill(x, z) + rng.randf_range(-0.03, 0.03)
			pts.append(Vector3(x, y, z))
			if i < 60 and j < 40:
				var a := j * 61 + i
				tris.append_array([a, a + 61, a + 1, a + 1, a + 61, a + 62])
	put(flat(pts, tris), mat(Color(0.46, 0.17, 0.10), 0.95), Vector3.ZERO)
	var dark := mat(l.cloud * 0.55, 1.0)
	for k in 9: # table mountains, only an outline against the glow
		var s := stone(k + 20, 1, 12, 0.10)
		put(s, dark, Vector3(-52 + k * 13.0 + rng.randf_range(-3, 3), 0.5, -62 + rng.randf_range(-6, 6)), Vector3(11, rng.randf_range(3.0, 7.0) * (0.45 if k in [4, 5, 6] else 1.2), 6))
	for k in 26:
		var s := rng.randf_range(0.15, 0.7)
		put(stone(k + 60, 1, 8, 0.08), mat(Color(0.20, 0.10, 0.10), 0.95), Vector3(rng.randf_range(-12, 12), 0.05, rng.randf_range(-9, 1.0)), Vector3(s * 1.3, s * 0.7, s), k)


func _spot(at: Vector3, to: Vector3, col: Color, power: float, wide: float, far := 22.0, shade := true) -> void:
	var s := SpotLight3D.new()
	add_child(s)
	s.look_at_from_position(at, to)
	s.light_color = col
	s.light_energy = power
	s.spot_angle = wide
	s.spot_angle_attenuation = 0.7
	s.spot_range = far
	s.spot_attenuation = 0.8
	s.shadow_enabled = shade
	s.shadow_blur = 0.8


func _rama_light(at: Vector3, l: Dictionary) -> void:
	_spot(at + Vector3(-1.6, 2.2, 4.4), at + Vector3(0, 0.9, 0), l.ground.lerp(Color(1.0, 0.62, 0.38), 0.68) * 1.5, 4.5, 26.0, 9.0)


## A broad curved sword: y towards the point, the edge towards -x.
func blade() -> void:
	var back := [[0.0, 0.03], [0.18, 0.05], [0.42, 0.06], [0.66, 0.13], [0.88, 0.27], [1.05, 0.42]]
	var edge := [[0.0, -0.05], [0.18, -0.08], [0.42, -0.14], [0.66, -0.15], [0.88, -0.02], [1.05, 0.42]]
	var pts := PackedVector3Array()
	var tris := []
	for k in back.size():
		var mid := Vector2(lerpf(back[k][1], edge[k][1], 0.35), 0.026 if k < 5 else 0.0)
		pts.append(Vector3(back[k][1], back[k][0], 0))
		pts.append(Vector3(mid.x, back[k][0], mid.y))
		pts.append(Vector3(edge[k][1], edge[k][0], 0))
		pts.append(Vector3(mid.x, back[k][0], -mid.y))
	for k in back.size() - 1:
		for i in 4:
			var a := k * 4 + i
			var b := k * 4 + (i + 1) % 4
			tris.append_array([a, a + 4, b, b, a + 4, b + 4])
	var steel := mat(Color(0.72, 0.70, 0.74), 0.35, 0.35)
	steel.cull_mode = BaseMaterial3D.CULL_DISABLED
	put(flat(pts, tris), steel, Vector3(0, 0.085, 0))
	var gold := mat(Color(0.95, 0.58, 0.12), 0.35, 0.5)
	rod(Vector3(0, -0.10, 0), Vector3(0, 0.085, 0), [0.017, 0.016, 0.017], mat(Color(0.35, 0.10, 0.06)))
	rod(Vector3(0, 0.065, 0), Vector3(0, 0.10, 0), [0.03, 0.085, 0.05], gold)
	rod(Vector3(0, -0.16, 0), Vector3(0, -0.09, 0), [0.0, 0.040, 0.02], gold)


## A tree of a club, bound with gold and set with spikes; y towards its head.
func club() -> void:
	var tree := mat(Color(0.34, 0.17, 0.11))
	var gold := mat(Color(0.95, 0.58, 0.12), 0.35, 0.5)
	rod(Vector3(0, -0.26, 0), Vector3(0, 1.20, 0), [0.017, 0.018, 0.022, 0.050, 0.095, 0.125, 0.130, 0.095], tree, 8)
	rod(Vector3(0, 1.195, 0), Vector3(0, 1.24, 0), [0.096, 0.0], tree, 8)
	rod(Vector3(0, 0.40, 0), Vector3(0, 0.45, 0), [0.056, 0.076, 0.072], gold, 8)
	rod(Vector3(0, -0.31, 0), Vector3(0, -0.24, 0), [0.0, 0.040, 0.020], gold)
	for k in 5:
		for i in 6:
			var a := TAU * (i + 0.5 * (k % 2)) / 6.0
			var d := Vector3(cos(a), 0, sin(a))
			var r: float = [0.083, 0.108, 0.122, 0.126, 0.112][k]
			rod(Vector3(0, 0.54 + k * 0.14, 0) + d * r * 0.88, Vector3(0, 0.54 + k * 0.14, 0) + d * (r + 0.060), [0.022, 0.0], gold, 4)


func _giant_light(g: Node3D, l: Dictionary, power: float) -> void:
	var c := bone_at(g, "DEF-spine.003")
	var k := g.scale.y / 2.95
	_spot(c + Vector3(3.4, 1.6, 5.2) * k, c + Vector3(0, 0.5, 0) * k, Color(1.0, 0.76, 0.48), power * k, 38.0, 22.0 * k) # fire on his breast, falling off to the legs
	_spot(c + Vector3(-5.0, 1.0, -3.5) * k, c, l.edge, 7.0 * k, 40.0, 22.0 * k) # the cold edge
	_spot(c + Vector3(5.0, -0.5, -4.0) * k, c, l.edge.lerp(Color(1, 0.3, 0.2), 0.3), 5.0 * k, 40.0, 22.0 * k)
	_spot(Vector3(1.5, 6.0, 8.0), Vector3(0.5, 0, 2.5), l.ground, 2.6, 42.0, 22.0, false)
