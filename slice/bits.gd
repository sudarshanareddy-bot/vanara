class_name SliceBits
extends Node3D
## Everything that flies, puffs, splashes or flashes, as small solid facets like
## the people themselves: no smoke pictures, nothing see-through.
## Each kind of piece is one MultiMesh of a fixed size. A piece is written once,
## when it is born; slice/bits.gdshader works out where it is from its age. So a
## hundred of them cost one draw call and no work per frame.
##   SliceBits.of(node).throw("puff", 12, at, {...})     see throw() for the keys

const HOLDS := {"puff": 380, "shard": 260, "leaf": 160, "drop": 320, "glow": 640, "star": 24, "wave": 40, "ripple": 60, "halo": 24, "print": 60}
const SHAPE := {"puff": 0, "shard": 1, "leaf": 2, "drop": 3, "glow": 3, "star": 4, "wave": 5, "ripple": 5, "halo": 5, "print": 6}
const SHINES := ["glow", "star", "halo"]

static var _meshes := {}
static var _shaders := {}

var now := 0.0
var _pool := {} ## kind -> {node, mat, next, until}


static func of(n: Node) -> SliceBits:
	var root: Node = n.get_tree().root
	var b: SliceBits = root.get_meta("bits") if root.has_meta("bits") and is_instance_valid(root.get_meta("bits")) else null
	if b == null:
		b = SliceBits.new()
		b.name = "Bits"
		b.top_level = true
		# it lives with the level, so that a pause stops it too
		var home: Node = n
		while home.get_parent() and home.get_parent() != root and not home is SliceLevel:
			home = home.get_parent()
		home.add_child(b)
		root.set_meta("bits", b)
	return b


func _init() -> void:
	for k in HOLDS:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = _mesh(k)
		mm.instance_count = HOLDS[k]
		for i in HOLDS[k]: # none of them is born yet
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.ZERO, Vector3(-100, 0.1, 0), Vector3.ZERO), Vector3.ZERO))
		mm.custom_aabb = AABB(Vector3(-4000, -400, -4000), Vector3(8000, 1200, 8000))
		var o := MultiMeshInstance3D.new()
		o.multimesh = mm
		o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		o.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		var mat := ShaderMaterial.new()
		mat.shader = _shader("rim" if k in ["halo", "wave"] else "shines" if k in SHINES else "stain" if k == "print" else "smoke" if k == "puff" else "water" if k == "ripple" else "")
		mat.set_shader_parameter("shape", SHAPE[k])
		o.material_override = mat
		o.visible = false
		add_child(o)
		_pool[k] = {"node": o, "mm": mm, "mat": mat, "next": 0, "until": 0.0}


func _exit_tree() -> void:
	if get_tree().root.has_meta("bits") and get_tree().root.get_meta("bits") == self:
		get_tree().root.remove_meta("bits")


func _process(dt: float) -> void:
	now += dt
	for k in _pool:
		var p: Dictionary = _pool[k]
		if p.until > now:
			p.mat.set_shader_parameter("now", now)
		elif p.node.visible:
			p.node.visible = false


## Throws n pieces. All keys of h may be left out.
##   dir, spread (degrees), speed [least, most]    where they fly
##   out [least, most]     speed away from the middle, along the ground
##   round, high           they start within this radius and height
##   ring                  they start on a circle of this radius
##   fall, drag            pull of the ground, and of the air
##   life [least, most], size [least, most]
##   colours               one is picked for each
##   floor                 height at which they bounce and lie; none if left out
##   spin                  turns a second
##   long                  drop, glow: how far they are drawn out along their way
##   delay                 seconds before they start, spread over all of them
func throw(kind: String, n: int, at: Vector3, h := {}) -> void:
	var p: Dictionary = _pool[kind]
	var mm: MultiMesh = p.mm
	var dir: Vector3 = (h.get("dir", Vector3.UP) as Vector3).normalized()
	var spread := deg_to_rad(h.get("spread", 60.0))
	var speed: Array = h.get("speed", [1.0, 3.0])
	var out: Array = h.get("out", [0.0, 0.0])
	var life: Array = h.get("life", [0.5, 0.8])
	var size: Array = h.get("size", [0.1, 0.2])
	var cols: Array = h.get("colours", [Color.WHITE])
	var ring: float = h.get("ring", 0.0)
	var round_: float = h.get("round", 0.0)
	var high: float = h.get("high", 0.0)
	var delay: float = h.get("delay", 0.0)
	var low: float = h.floor - at.y if h.has("floor") else -1000.0
	var side := dir.cross(Vector3.RIGHT if absf(dir.x) < 0.9 else Vector3.UP).normalized()
	if not p.node.visible:
		p.node.visible = true
	p.mat.set_shader_parameter("now", now)
	n = mini(n, mm.instance_count)
	for j in n:
		var a := TAU * (j + randf()) / n
		var flat := Vector3(cos(a), 0, sin(a))
		var v := dir.rotated(side, spread * sqrt(randf())).rotated(dir, randf() * TAU) * randf_range(speed[0], speed[1]) + flat * randf_range(out[0], out[1])
		var from := flat * (ring + round_ * sqrt(randf())) + Vector3(0, high * randf(), 0)
		var t := randf_range(life[0], life[1])
		var born := now + delay * randf()
		var i: int = p.next
		p.next = (i + 1) % mm.instance_count
		mm.set_instance_transform(i, Transform3D(Basis(v, Vector3(born, t, randf_range(size[0], size[1])), Vector3(h.get("fall", 9.0), h.get("drag", 1.0), low - from.y)), at + from))
		var c: Color = cols[randi() % cols.size()]
		mm.set_instance_color(i, c)
		mm.set_instance_custom_data(i, Color(randf(), h.get("spin", 1.5), h.get("long", 1.0), h.get("thick", 1.0)))
		p.until = maxf(p.until, born + t)


## A wave that runs outward over the ground. `shines`: light, not earth.
func wave(at: Vector3, far: float, col: Color, life := 0.45, shines := false, thick := 1.0) -> void:
	throw("halo" if shines else "wave", 1, at, {"speed": [0, 0], "fall": 0.0, "life": [life, life], "size": [far, far], "colours": [col], "thick": thick})


## A ring that runs out over the water.
func ripple(at: Vector3, far: float, life := 1.1) -> void:
	throw("ripple", 1, at, {"speed": [0, 0], "fall": 0.0, "life": [life, life], "size": [far, far], "colours": [Color(0.72, 0.86, 0.88)], "thick": 1.1})


## The flash where a blow lands.
func star(at: Vector3, size: float, col := Color(2.6, 1.9, 0.9), life := 0.13) -> void:
	throw("star", 1, at, {"speed": [0, 0], "fall": 0.0, "life": [life, life], "size": [size, size], "colours": [col]})


## A footprint. dark: 0..1. side: 0 the left foot, 1 the right.
func mark(at: Vector3, way: Vector3, side: int, dark: float, world: SliceWorld) -> void:
	var p: Dictionary = _pool.print
	var g := world.grad(at.x, at.z)
	var up := Vector3(-g.x, 1.0, -g.y).normalized()
	var on := world.height(at.x, at.z)
	if absf(on - at.y) > 0.3: # on a stone or a branch
		up = Vector3.UP
		on = at.y
	var i: int = p.next
	p.next = (i + 1) % (p.mm as MultiMesh).instance_count
	p.mm.set_instance_transform(i, Transform3D(Basis(way.normalized() * (1.0 if side == 0 else 1.0001), Vector3(now, 9.0, 0.27), up), Vector3(at.x, on + 0.025, at.z)))
	p.mm.set_instance_color(i, Color(1.0 - dark, 1.0 - dark * 0.95, 1.0 - dark * 0.85))
	p.mm.set_instance_custom_data(i, Color(randf(), 0, -1.0 if side == 0 else 1.0, 1))
	p.node.visible = true
	p.mat.set_shader_parameter("now", now)
	p.until = maxf(p.until, now + 9.0)


# ------------------------------------------------------------------ what they are made of
static func _shader(how: String) -> Shader:
	if not _shaders.has(how):
		var s := Shader.new()
		var code: String = (load("res://slice/bits.gdshader") as Shader).code
		match how:
			"shines":
				code = code.replace("specular_disabled", "unshaded")
			"rim": # a front of light, bright on its crest and gone at both feet
				code = code.replace("specular_disabled", "unshaded, depth_draw_never").replace("ALBEDO = tint;", "ALBEDO = tint; ALPHA = band * band * fade * 0.55;")
			"smoke": # a soft cloud that always faces the eye: thick in its middle, ragged at its edge
				code = code.replace("cull_disabled", "cull_disabled, depth_draw_never")
				code = code.replace("p = m * p * size * big + way;", "vec2 flat_ = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p.xy; cloud = vec3(p.xy * 2.0, luck); p = (vec3(VIEW_MATRIX[0].x, VIEW_MATRIX[1].x, VIEW_MATRIX[2].x) * flat_.x + vec3(VIEW_MATRIX[0].y, VIEW_MATRIX[1].y, VIEW_MATRIX[2].y) * flat_.y + vec3(VIEW_MATRIX[0].z, VIEW_MATRIX[1].z, VIEW_MATRIX[2].z) * 0.45) * size * big * 1.5 + way;")
				code = code.replace("n = m * n;", "n = vec3(0.0, 1.0, 0.0);")
				code = code.replace("varying vec3 tint;", "varying vec3 tint;\nvarying vec3 cloud;\nfloat lump(vec2 q) { return sin(q.x * 3.1 + sin(q.y * 2.3)) * sin(q.y * 3.7 + sin(q.x * 1.9)) * 0.5 + sin(q.x * 6.7 + q.y * 5.3) * 0.18; }")
				code = code.replace("ALBEDO = tint;", "float far_ = length(cloud.xy) + lump(cloud.xy * 1.3 + cloud.z * 40.0) * 0.28; ALBEDO = tint; ALPHA = smoothstep(0.92, 0.12, far_) * fade * 0.6;")
			"water": # a swell, not a hoop
				code = code.replace("specular_disabled", "depth_draw_never").replace("ALBEDO = tint;", "ALBEDO = tint; ALPHA = band * band * fade * 0.38;").replace("ROUGHNESS = 1.0", "ROUGHNESS = 0.15")
			"stain":
				code = code.replace("specular_disabled", "unshaded, blend_mul, depth_draw_never").replace("ALBEDO = tint;", "ALBEDO = mix(vec3(1.0), tint, fade);")
		s.code = code
		_shaders[how] = s
	return _shaders[how]


static func _mesh(kind: String) -> ArrayMesh:
	if _meshes.has(kind):
		return _meshes[kind]
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var tris: Array[Vector3] = []
	match kind:
		"puff": # turned to the eye by the shader
			for q in [[-1, -1], [1, -1], [1, 1], [-1, -1], [1, 1], [-1, 1]]:
				tris.append(Vector3(q[0], q[1], 0) * 0.5)
		"shard": # a splinter of stone or wood
			var v: Array[Vector3] = [Vector3(0, 0.62, 0.05), Vector3(0.3, -0.2, 0.22), Vector3(-0.34, -0.12, 0.16), Vector3(0.04, -0.3, -0.34), Vector3(0.1, -0.5, 0.0)]
			for f in [[0, 1, 2], [0, 3, 1], [0, 2, 3], [4, 2, 1], [4, 1, 3], [4, 3, 2]]:
				tris.append_array([v[f[0]], v[f[1]], v[f[2]]])
		"leaf": # folded along the middle, both sides
			var a := Vector3(0, 0.55, 0)
			var b := Vector3(0, -0.5, 0)
			for s in [[Vector3(0.24, 0.05, 0.12)], [Vector3(-0.24, 0.05, 0.12)]]:
				tris.append_array([a, s[0], b, a, b, s[0]])
		"drop", "glow": # drawn out along the way it flies (y)
			for i in 4:
				var p := Vector3(cos(i * PI / 2), 0, sin(i * PI / 2)) * 0.36
				var q := Vector3(cos((i + 1) * PI / 2), 0, sin((i + 1) * PI / 2)) * 0.36
				tris.append_array([Vector3(0, 0.5, 0), q, p, Vector3(0, -0.8, 0), p, q])
		"print": # the sole of a bare foot: heel, ball and toes
			var sole := [[-0.13, -0.47], [0.13, -0.47], [0.19, -0.33], [0.13, -0.05], [0.24, 0.16], [0.2, 0.3], [-0.2, 0.3], [-0.2, 0.1], [-0.06, -0.08], [-0.17, -0.33]]
			for i in sole.size():
				var j := (i + 1) % sole.size()
				tris.append_array([Vector3(0.02, 0, 0.0), Vector3(sole[i][0], 0, sole[i][1]), Vector3(sole[j][0], 0, sole[j][1])])
			for i in 5:
				var c := Vector3(-0.17 + i * 0.09, 0, 0.42 - i * 0.022)
				var r := 0.055 if i == 0 else 0.036
				tris.append_array([c + Vector3(-r, 0, 0), c + Vector3(0, 0, r), c + Vector3(r, 0, 0), c + Vector3(-r, 0, 0), c + Vector3(r, 0, 0), c + Vector3(0, 0, -r)])
		"star": # a heart of light with thin uneven spikes
			for i in 11:
				var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized()
				var far := rng.randf_range(0.45, 1.0)
				var s := d.cross(Vector3.UP if absf(d.y) < 0.8 else Vector3.RIGHT).normalized()
				var c := s.cross(d)
				var w := 0.085
				for e in 3:
					var p := (s * cos(e * TAU / 3) + c * sin(e * TAU / 3)) * w
					var q := (s * cos((e + 1) * TAU / 3) + c * sin((e + 1) * TAU / 3)) * w
					tris.append_array([d * far, q, p, d * -0.12, p, q])
		"wave", "halo", "ripple": # x, z: the direction; y: 0 at the back foot, 1 on the crest, 2 at the front foot
			var n := 36 if kind == "wave" else 40
			var r: Array[float] = []
			for i in n:
				r.append(rng.randf_range(0.94, 1.05) if kind == "wave" else 1.0)
			for i in n:
				var j := (i + 1) % n
				var p := Vector3(cos(TAU * i / n) * r[i], 0, sin(TAU * i / n) * r[i])
				var q := Vector3(cos(TAU * j / n) * r[j], 0, sin(TAU * j / n) * r[j])
				var u := Vector3.UP
				tris.append_array([p, q, q + u, p, q + u, p + u, p + u, q + u, q + u * 2, p + u, q + u * 2, p + u * 2])
	var pos := PackedVector3Array()
	var nor := PackedVector3Array()
	for i in range(0, tris.size(), 3):
		var m := (tris[i + 2] - tris[i]).cross(tris[i + 1] - tris[i]).normalized()
		pos.append_array([tris[i], tris[i + 1], tris[i + 2]])
		nor.append_array([m, m, m])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = nor
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_meshes[kind] = mesh
	return mesh
