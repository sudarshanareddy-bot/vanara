extends PolyStage
## Sita in the ashoka grove, in the first light of morning: flowers, broad leaves, soft sun.
##   godot --rendering-driver vulkan res://slice/poly/scenes/grove.tscn -- at=1 out=/tmp/x.png

var sita: Node3D


func ground(x: float, z: float) -> float:
	return sin(x * 0.5 + z * 0.3) * 0.06


func _ready() -> void:
	rng.seed = 21
	options()
	floor_of = ground
	light(Vector3(-6, 6.0, 5.0), Color(1.0, 0.84, 0.60), 3.4, Color(0.40, 0.66, 0.70), Color(0.86, 0.90, 0.66), 0.75, 0.014, Color(0.74, 0.82, 0.52))
	_land()
	_wood()
	sita = person("sita", Vector3(0, 0, 0), 0.22, 1.0, ["open", "open"])
	look(Vector3(0.75, 1.55, 3.6), Vector3(0.0, 1.30, 0), 30.0)
	play(_moment)


func _land() -> void:
	var pts := PackedVector3Array()
	var tris := []
	var col := []
	for j in 41:
		for i in 61:
			var x := (i - 30) * 0.8 + rng.randf_range(-0.2, 0.2)
			var z := 6.0 - j * 0.8 + rng.randf_range(-0.2, 0.2)
			pts.append(Vector3(x, ground(x, z) + rng.randf_range(-0.02, 0.02), z))
			if i < 60 and j < 40:
				var a := j * 61 + i
				tris.append_array([a, a + 61, a + 1, a + 1, a + 61, a + 62])
				for q in 2:
					col.append(Color(0.30, 0.44, 0.17).lerp(Color(0.42, 0.48, 0.20), rng.randf()))
	var m := mat(Color.WHITE, 0.95)
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	put(flat(pts, tris, col), m, Vector3.ZERO)


func _tree(at: Vector3, high: float, seed_v: int, red: bool) -> void: # a trunk of flat planes, roots that grip, a crown of rounded heads
	var r := RandomNumberGenerator.new()
	r.seed = seed_v
	var bark := mat(Color(0.36, 0.24, 0.17), 0.95)
	var bend := Vector3(r.randf_range(-0.5, 0.5), 0, r.randf_range(-0.3, 0.3))
	var p := at + Vector3.DOWN * 0.1
	for i in 4:
		var q := at + bend * pow((i + 1) / 4.0, 2.0) + Vector3(0, high * 0.62 * (i + 1) / 4.0, 0)
		rod(p, q + (q - p) * 0.04, [lerpf(0.36, 0.17, i / 4.0), lerpf(0.36, 0.17, (i + 1) / 4.0)], bark, 7)
		p = q
	for i in 6:
		var a := TAU * i / 6.0 + r.randf()
		rod(at + Vector3(cos(a) * 0.18, 0.55, sin(a) * 0.18), at + Vector3(cos(a), -0.06, sin(a)) * r.randf_range(0.75, 1.1), [0.16, 0.04], bark, 5)
	var w := PolyGreen.wind()
	for i in 9:
		var a := TAU * i / 9.0 * 1.618
		var o := Vector3(cos(a) * 1.35, 0.25 + 1.1 * fposmod(i * 0.618, 1.0), sin(a) * 1.2) * (0.35 if i == 0 else 1.0)
		if i % 3 == 0:
			rod(p, p + o * 0.8, [0.12, 0.05], bark, 5)
		put(PolyGreen.bush(seed_v + i, Color(0.25, 0.46, 0.17), Color(0.96, 0.36, 0.12) if red else Color(0, 0, 0, 0)), w, p + o, Vector3.ONE * r.randf_range(1.5, 2.1), r.randf() * TAU)


func _wood() -> void:
	for t in [[Vector3(-1.7, 0, -1.9), 4.6, 3, true], [Vector3(2.5, 0, -4.2), 5.2, 17, true], [Vector3(-5.0, 0, -6.0), 6.0, 31, false], [Vector3(6.4, 0, -8.0), 6.4, 45, false], [Vector3(-0.8, 0, -10.5), 6.5, 59, false], [Vector3(-10, 0, -11.0), 7.0, 73, true], [Vector3(3.2, 0, -14.0), 7.0, 87, false]]:
		_tree(t[0], t[1], t[2], t[3])
	for i in 16: # the wood goes on
		_tree(Vector3(rng.randf_range(-16, 16), 0, rng.randf_range(-24, -12)), rng.randf_range(5.5, 8.0), 100 + i * 11, i % 5 == 0)
	var w := PolyGreen.wind()
	var back := []
	for i in 60: # and closes behind
		var s := rng.randf_range(2.5, 5.0)
		back.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * 1.2, s)), Vector3(rng.randf_range(-34, 34), rng.randf_range(-0.5, 2.0), rng.randf_range(-34, -25))))
	many(PolyGreen.bush(8, Color(0.20, 0.40, 0.16)), w, back, false)
	var lists := {"plant": [], "fern": [], "grass": [], "red": [], "gold": []}
	for i in 420:
		var x := rng.randf_range(-9, 9)
		var z := rng.randf_range(-13, 2.6)
		if absf(x - z * 0.12) < 0.75 and z > -3.0:
			continue
		var kind: String = ["grass", "grass", "grass", "fern", "plant", "red", "gold", "grass"][i % 8]
		var s := rng.randf_range(0.7, 1.15) * {"plant": 1.0, "fern": 0.9, "grass": 1.0, "red": 0.55, "gold": 0.45}[kind] as float
		if z > 1.0:
			s *= 0.55
		lists[kind].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x, ground(x, z), z)))
	many(PolyGreen.plant(1), w, lists.plant)
	many(PolyGreen.fern(2), w, lists.fern)
	many(PolyGreen.grass(3), w, lists.grass)
	many(PolyGreen.bush(5, Color(0.28, 0.48, 0.18), Color(0.93, 0.25, 0.30)), w, lists.red)
	many(PolyGreen.bush(6, Color(0.30, 0.50, 0.18), Color(1.0, 0.78, 0.20)), w, lists.gold)


func _moment(t: float) -> void:
	if opt.get("cut", "") == "walk":
		_stroll(t)
		return
	var u := smoothstep(0.0, 1.0, (t - float(opt.from)) / maxf(float(opt.to) - float(opt.from), 0.1))
	cam.fov = lerpf(34.0, 27.0, u) if opt.get("cut", "") != "near" else 21.0
	cam.look_at_from_position(Vector3(1.3, 1.40, 5.0).lerp(Vector3(0.65, 1.52, 3.2), u), Vector3(-0.15, 1.00, 0).lerp(Vector3(0.0, 1.38, 0), u))
	var f := sita
	begin(f, t * 0.8, {"DEF-spine.001": [0.0, 0.0, 0.10], "DEF-spine.002": [0.0 + 0.012 * sin(t * 1.6), 0.0, 0.08], "DEF-spine.003": [0.0, 0.0, -0.06], "DEF-neck": [0.0, 0.10, -0.05], "DEF-head": [0.10 - 0.12 * smoothstep(0.5, 2.2, t), 0.10 - 0.42 * smoothstep(0.5, 2.2, t), -0.10]}, 0.012, Vector3(0.05, 0, 0))
	feet(f, [0.08, 0.03, 0.15], [-0.08, 0.0, -0.15])
	var own := f.global_transform.basis.orthonormalized()
	# one hand at her heart, the other resting
	palm(f, "R", f.global_transform * Vector3(0.015, 1.40 + 0.004 * sin(t * 1.6), 0.175), own * Vector3(-0.12, 0.10, 1.0), own * Vector3(1.0, 0.42, 0.0), own * Vector3(-0.8, -1.0, -0.1))


## She walks through the grove in the wind, so that skirt and veil can be seen to move.
func _stroll(t: float) -> void:
	var f := sita
	PolyCloth.wind = Vector3(-3.6 - 2.0 * sin(t * 1.3), 0.3, -1.0)
	walk(f, func(s: float) -> Vector3: return Vector3(-1.7 + s * 0.96, 0, 0.55 + s * 0.28), 0.66 * t, 0.33, 0.06, t, {"DEF-spine.002": [0.0, 0, 0.03 * sin(t * 5.5)], "DEF-head": [0.02, 0.25, 0.0]}, 0.02, 0.06)
	var own := f.global_transform.basis.orthonormalized()
	palm(f, "R", f.global_transform * Vector3(0.015, 1.36, 0.19), own * Vector3(-0.12, 0.10, 1.0), own * Vector3(1.0, 0.42, 0.0), own * Vector3(-0.8, -1.0, -0.1))
	cam.fov = 30.0
	cam.look_at_from_position(f.position + Vector3(0.9, 1.25, 4.3), f.position + Vector3(-0.12, 0.92, 0))
