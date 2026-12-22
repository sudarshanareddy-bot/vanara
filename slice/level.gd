class_name SliceLevel
extends Node3D
## "Prologue: The Burned Grove", the dark vertical slice.
## Builds the night forest (terrain, scanned rocks and dead trees, fires,
## fog, moonlight), runs the camera, the fights, the shrine, Shuka's ward
## and the boss, and owns hit feedback (hit-stop, numbers, blood, ash).

signal finished(stats)

const ENV := "res://slice/assets/env/"
const CAM_PITCH := 49.0
const CAM_DIST := 10.5

## Walkable area: capsules [a, b, radius] on the XZ plane.
const SHAPES := [
	[Vector2(0, -2), Vector2(0, 20), 4.0],
	[Vector2(0, 28), Vector2(0, 28), 11.5],
	[Vector2(0, 30), Vector2(8, 50), 3.8],
	[Vector2(8, 50), Vector2(8, 50), 7.5],
	[Vector2(8, 50), Vector2(2, 74), 3.8],
	[Vector2(2, 74), Vector2(2, 74), 12.5],
	[Vector2(2, 80), Vector2(-4, 100), 3.8],
	[Vector2(-4, 108), Vector2(-4, 108), 15.0],
]
const START := Vector3(0, 0, 0)
const SHRINE := Vector3(8, 0, 50)
const WARD_Z := 87.0
const BOSS_C := Vector3(-4, 0, 108)

var hero: SliceHero
var hud: Node
var audio: SliceAudio
var cam: Camera3D
var demons: Array = []
var wildlife: Array = []
var bolts: Array = []
var orbs: Array = []
var mode := "title" ## title, play, done
var stage := "intro" ## intro, a1, shrine, a2, ward, boss, won
var checkpoint := START
var shrine_lit := false
var ward_up := true
var ward: Node3D
var ward_light: OmniLight3D
var boss: SliceDemon
var boss_started := false
var using_pad := false
var shake_enabled := true
var elapsed := 0.0
var cam_dist := CAM_DIST
var _kick := Vector3.ZERO
var _cam_pos := Vector3.ZERO
var _title_t := 0.0
var _hitstop_until := 0.0
var _noise := FastNoiseLite.new()
var _noise2 := FastNoiseLite.new()
var _scenes := {}
var _a2_wave2 := false
var _respawn_t := -1.0
var shrine_flame: Node3D
var _waves := {}
var env: Environment
var _won_t := -1.0


func _ready() -> void:
	_noise.seed = 11
	_noise.frequency = 0.08
	_noise2.seed = 4
	_noise2.frequency = 0.025
	_noise2.fractal_octaves = 4
	audio = SliceAudio.new()
	add_child(audio)
	_build_environment()
	_build_ground()
	_dress()
	_build_story_props()
	_build_shrine()
	_build_ward()
	_build_wildlife()
	cam = Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.5
	cam.far = 140.0
	add_child(cam)
	cam.current = true
	var embers := SliceFx.ambient_embers()
	embers.name = "Embers"
	add_child(embers)
	hero = SliceHero.new()
	add_child(hero)
	hero.position = START
	hero.setup(self)
	hero.died.connect(_on_hero_died)
	hero.visible = false
	_cam_pos = _cam_target(Vector3(0, 0, 18))


# ------------------------------------------------------------------ world shape
func shape_dist(p: Vector2) -> float:
	## Signed distance to the walkable area (negative inside).
	var best := INF
	for s in SHAPES:
		var a: Vector2 = s[0]
		var b: Vector2 = s[1]
		var ab := b - a
		var t := 0.0 if ab.length_squared() < 0.001 else clampf((p - a).dot(ab) / ab.length_squared(), 0, 1)
		var d := p.distance_to(a + ab * t) - float(s[2])
		best = minf(best, d)
	return best


func height_at(x: float, z: float) -> float:
	var d := shape_dist(Vector2(x, z))
	var inside := _noise.get_noise_2d(x, z) * 0.12
	if d <= 0.0:
		return inside
	var k := smoothstep(0.0, 13.0, d)
	return inside + pow(k, 1.3) * 7.0 + (_noise2.get_noise_2d(x, z) * 0.5 + 0.5) * 3.0 * smoothstep(0.0, 7.0, d)


func clamp_walk(p: Vector3, r: float) -> Vector3:
	var q := Vector2(p.x, p.z)
	var best := Vector2.ZERO
	var best_d := INF
	for s in SHAPES:
		var a: Vector2 = s[0]
		var b: Vector2 = s[1]
		var rad: float = float(s[2]) - r
		var ab := b - a
		var t := 0.0 if ab.length_squared() < 0.001 else clampf((q - a).dot(ab) / ab.length_squared(), 0, 1)
		var c := a + ab * t
		var off := q - c
		var inside := q if off.length() <= rad else c + off.normalized() * rad
		var dd := inside.distance_to(q)
		if dd < best_d:
			best_d = dd
			best = inside
			if dd == 0.0:
				break
	if ward_up and best.y > WARD_Z - 0.6:
		best.y = WARD_Z - 0.6
	return Vector3(best.x, p.y, best.y)


func aim_point() -> Vector3:
	if using_pad or cam == null or not is_inside_tree():
		var rs := Input.get_vector("s_aim_left", "s_aim_right", "s_aim_up", "s_aim_down")
		if rs.length() > 0.3:
			var right := Vector3(-1, 0, 1).normalized()
			var fwd := Vector3(1, 0, 1).normalized()
			return hero.global_position + (right * rs.x - fwd * rs.y) * 3.0
		return hero.global_position + hero.forward() * 3.0
	var mp := get_viewport().get_mouse_position()
	var o := cam.project_ray_origin(mp)
	var d := cam.project_ray_normal(mp)
	var plane := Plane(Vector3.UP, hero.global_position.y + 1.0)
	var hit: Variant = plane.intersects_ray(o, d)
	if hit == null:
		return hero.global_position + hero.forward() * 3.0
	return hit


# ------------------------------------------------------------------ environment
func _build_environment() -> void:
	## Lush daytime Kishkindha jungle: warm afternoon sun, blue sky, light haze.
	var we := WorldEnvironment.new()
	env = Environment.new()
	var sky := Sky.new()
	var pano := PanoramaSkyMaterial.new()
	pano.panorama = load(ENV + "sky/kloofendal_48d_partly_cloudy_puresky_2k.hdr")
	sky.sky_material = pano
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.95
	env.ssao_enabled = true
	env.ssao_radius = 1.2
	env.ssao_intensity = 1.6
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.02
	env.glow_hdr_threshold = 1.2
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.006
	env.volumetric_fog_albedo = Color(0.85, 0.9, 0.95)
	env.volumetric_fog_anisotropy = 0.5
	env.volumetric_fog_length = 80.0
	env.volumetric_fog_ambient_inject = 0.25
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.74, 0.86)
	env.fog_density = 0.003
	env.fog_sky_affect = 0.0
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.12
	we.environment = env
	add_child(we)
	apply_quality(quality)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = Color(1.0, 0.9, 0.74)
	sun.light_energy = 2.1
	sun.rotation_degrees = Vector3(-50, 145, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = [30.0, 45.0, 60.0][quality]
	sun.light_volumetric_fog_energy = 0.6
	add_child(sun)
	# rakshasa smoke hangs only over the corrupted clearings
	for c in CORRUPT:
		var fv := FogVolume.new()
		fv.size = Vector3(c.z * 2.2, 5.0, c.z * 2.2)
		fv.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
		fv.position = Vector3(c.x, 1.5, c.y)
		var fm := FogMaterial.new()
		fm.density = 0.07
		fm.albedo = Color(0.28, 0.25, 0.25)
		fm.height_falloff = 0.8
		fm.edge_fade = 0.6
		fv.material = fm
		add_child(fv)


## Rakshasa-corrupted clearings: x, z, radius. Everything else is lush jungle.
const CORRUPT := [Vector3(0, 28, 13.0), Vector3(2, 74, 13.5), Vector3(-4, 108, 17.0)]


## Graphics preset: effects and render scale change at once; plant density on next start.
func apply_quality(q: int) -> void:
	quality = q
	env.ssao_enabled = q >= 2
	env.volumetric_fog_enabled = q >= 1
	env.glow_enabled = q >= 1
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 4096][q], true)
	RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][q])
	RenderingServer.environment_set_volumetric_fog_volume_size(64 if q < 2 else 96, 48 if q < 2 else 64)
	var vp := get_viewport()
	if vp:
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if q < 1 else Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = [0.7, 1.0, 1.0][q]
		vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][q]
	if hero and hero.look:
		AngadaLook.set_fur(hero.model, q)
	var sun := get_node_or_null("Sun") as DirectionalLight3D
	if sun:
		sun.directional_shadow_max_distance = [30.0, 45.0, 60.0][q]


func corruption_at(x: float, z: float) -> float:
	var c := 0.0
	for v in CORRUPT:
		var d := Vector2(x - v.x, z - v.y).length()
		c = maxf(c, 1.0 - smoothstep(v.z * 0.55, v.z, d))
	return c


func _tex(path: String) -> Texture2D:
	return load(ENV + path)


func _build_ground() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x0 := -55.0
	var z0 := -30.0
	var w := 110
	var h := 175
	var step := 1.0
	var heights := PackedFloat32Array()
	heights.resize((w + 1) * (h + 1))
	for j in h + 1:
		for i in w + 1:
			heights[j * (w + 1) + i] = height_at(x0 + i * step, z0 + j * step)
	for j in h:
		for i in w:
			var p := [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]
			for idx in [0, 1, 2, 0, 2, 3]:
				var g: Vector2i = p[idx]
				var v := Vector3(x0 + g.x * step, heights[g.y * (w + 1) + g.x], z0 + g.y * step)
				var sd := shape_dist(Vector2(v.x, v.z))
				st.set_color(Color(1.0 - smoothstep(-1.5, 1.2, sd), corruption_at(v.x, v.z), 0.0))
				st.set_uv(Vector2(v.x, v.z))
				st.add_vertex(v)
	st.generate_normals()
	st.generate_tangents()
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
uniform sampler2D ga : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D gn : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D pa : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D pn : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D ba : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D bn : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D ra : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rn : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D mask : repeat_enable;
varying vec3 wp;
varying vec3 wn;
varying vec2 pc;
void vertex() { wp = VERTEX; wn = NORMAL; pc = COLOR.rg; }
void fragment() {
	vec2 uv = wp.xz * 0.22;
	float m = texture(mask, wp.xz * 0.03).r;
	// lush grass outside, red laterite earth on the trail with grass creeping in
	float path = smoothstep(0.25, 0.75, pc.x + (m - 0.5) * 0.9);
	vec3 a = mix(texture(ga, uv).rgb * vec3(0.62, 0.86, 0.42), texture(pa, uv * 0.8).rgb, path);
	vec3 n = mix(texture(gn, uv).rgb, texture(pn, uv * 0.8).rgb, path);
	// scorched earth only in the rakshasa clearings
	float burn = smoothstep(0.2, 0.7, pc.y + (m - 0.5) * 0.6);
	a = mix(a, texture(ba, uv * 0.7).rgb * 0.8, burn);
	n = mix(n, texture(bn, uv * 0.7).rgb, burn);
	float slope = smoothstep(0.18, 0.5, 1.0 - wn.y);
	vec2 ruv = vec2(wp.x + wp.z, wp.y * 1.4) * 0.16;
	a = mix(a, texture(ra, ruv).rgb, slope * 0.85);
	n = mix(n, texture(rn, ruv).rgb, slope * 0.85);
	ALBEDO = a;
	NORMAL_MAP = n;
	ROUGHNESS = 0.92;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("ga", _tex("leafy_grass/leafy_grass_diff_1k.jpg"))
	mat.set_shader_parameter("gn", _tex("leafy_grass/leafy_grass_nor_gl_1k.jpg"))
	mat.set_shader_parameter("pa", _tex("red_laterite_soil_stones/red_laterite_soil_stones_diff_1k.jpg"))
	mat.set_shader_parameter("pn", _tex("red_laterite_soil_stones/red_laterite_soil_stones_nor_gl_1k.jpg"))
	mat.set_shader_parameter("ba", _tex("burned_ground_01/burned_ground_01_diff_1k.jpg"))
	mat.set_shader_parameter("bn", _tex("burned_ground_01/burned_ground_01_nor_gl_1k.jpg"))
	mat.set_shader_parameter("ra", _tex("mossy_rock/mossy_rock_diff_1k.jpg"))
	mat.set_shader_parameter("rn", _tex("mossy_rock/mossy_rock_nor_gl_1k.jpg"))
	var nt := NoiseTexture2D.new()
	var nn := FastNoiseLite.new()
	nn.frequency = 0.02
	nn.fractal_octaves = 4
	nt.noise = nn
	nt.seamless = true
	mat.set_shader_parameter("mask", nt)
	mi.material_override = mat
	add_child(mi)


func _scene(name: String) -> PackedScene:
	if not _scenes.has(name):
		_scenes[name] = load(ENV + name + "/" + name + ".gltf")
	return _scenes[name]


func _place(name: String, pos: Vector3, scale_v: float, yaw: float, tilt := 0.0) -> Node3D:
	var n := _scene(name).instantiate() as Node3D
	n.position = pos
	n.rotation = Vector3(tilt, yaw, tilt * 0.5)
	n.scale = Vector3.ONE * scale_v
	add_child(n)
	return n


func _dress() -> void:
	## Lush tropical jungle, scattered with MultiMeshes so thousands of plants stay cheap.
	## Rakshasa clearings (CORRUPT) get dead, burning trees instead.
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var cam_dir := Vector2(1, 1).normalized()
	var ground := ["fern_02", "calathea_orbifolia_01", "anthurium_botany_01", "flower_gazania", "shrub_sorrel_01", "fern_02", "shrub_03"]
	var z := -28.0
	while z < 140.0:
		var x := -52.0
		while x < 52.0:
			var px := x + rng.randf_range(-0.7, 0.7)
			var pz := z + rng.randf_range(-0.7, 0.7)
			var d := shape_dist(Vector2(px, pz))
			var cor := corruption_at(px, pz)
			var y := height_at(px, pz)
			var pos := Vector3(px, y - 0.05, pz)
			var yaw := rng.randf() * TAU
			# would a tall thing here hide the hero from the camera?
			var blocks := false
			for k in [3.0, 6.0, 9.0, 12.0]:
				var q: Vector2 = Vector2(px, pz) + cam_dir * k
				if shape_dist(q) < 1.5:
					blocks = true
			var r := rng.randf()
			# camera-side slopes rise toward the lens: keep them to bare grass and rock
			if blocks and d > 1.0 and y > 1.6:
				r = 2.0
			if d < -0.5:
				# a few grass tufts and flowers on the trail edges, none in fights
				if cor < 0.3 and d > -1.6 and r < 0.18:
					_mm_add(["flower_gazania", "shrub_sorrel_01", "shrub_03"][rng.randi() % 3], pos, rng.randf_range(0.2, 0.35), yaw)
			elif cor > 0.45:
				if d > 0.3 and d < 3.0 and r < 0.3:
					_mm_add(["root_cluster_01", "tree_stump_01", "dead_tree_trunk"][rng.randi() % 3], pos, rng.randf_range(0.5, 1.2), yaw, true)
				elif d >= 3.0 and r < 0.12 and not blocks:
					_dead_tree(Vector3(px, y - 0.2, pz), rng.randf_range(0.9, 1.5), rng.randi(), rng.randf() < 0.12)
			elif d < 2.5:
				if r < 0.55:
					_mm_add(ground[rng.randi() % ground.size()], pos, rng.randf_range(0.5, 1.0), yaw)
				elif r < 0.8:
					_mm_add(["flower_gazania", "shrub_sorrel_01", "shrub_03"][rng.randi() % 3], pos, rng.randf_range(0.25, 0.45), yaw)
				elif r < 0.9:
					_mm_add("rock_moss_set_01", pos - Vector3(0, 0.1, 0), rng.randf_range(0.4, 0.8), yaw, true)
			else:
				if not blocks and r < 0.07 and d < 16.0:
					if rng.randf() < 0.25:
						_mm_add("jacaranda", pos - Vector3(0, 0.3, 0), rng.randf_range(10.0, 14.0), yaw)
					else:
						_mm_add("island_tree", pos - Vector3(0, 0.2, 0), rng.randf_range(6.5, 10.0), yaw)
				elif not blocks and r < 0.16:
					_mm_add(["pachira_aquatica_01", "calathea_orbifolia_01", "shrub_04"][rng.randi() % 3], pos, rng.randf_range(1.6, 3.0), yaw)
				elif r < 0.75:
					_mm_add(ground[rng.randi() % ground.size()], pos, rng.randf_range(0.6, 1.3), yaw)
				elif r <= 1.0:
					_mm_add(["flower_gazania", "shrub_sorrel_01", "shrub_03"][rng.randi() % 3], pos, rng.randf_range(0.3, 0.5), yaw)
			x += 1.5
		z += 1.5
	# fires the rakshasas set at the edge of each clearing
	for p in [Vector3(9, 0, 22), Vector3(-10, 0, 34), Vector3(12, 0, 80), Vector3(-9, 0, 70), Vector3(-15, 0, 104), Vector3(8, 0, 112)]:
		p.y = height_at(p.x, p.z)
		_dead_tree(p, 1.3, int(p.x * 7 + p.z), true)
	_mm_build()


var _mm := {}


const LITE := ["jacaranda", "island_tree", "pachira_aquatica_01", "anthurium_botany_01", "calathea_orbifolia_01",
	"shrub_04", "fern_02", "shrub_03", "flower_gazania", "shrub_sorrel_01"]
const TREES := ["jacaranda", "island_tree"]
## 0 low, 1 medium, 2 high. Set by the menu before the level is built.
static var quality := 1


func _mm_path(name: String) -> String:
	if name in LITE:
		return ENV + "lite/" + name + ".glb"
	return ENV + name + "/" + name + ".gltf"


## Queues one copy of a model (a random variant if the file holds several),
## scaled so it stands `height` metres tall, or by `height` when raw is true.
func _mm_add(name: String, pos: Vector3, height: float, yaw: float, raw := false) -> void:
	if not _mm.has(name):
		var inst := (load(_mm_path(name)) as PackedScene).instantiate() as Node3D
		var vars := []
		var meshes := SliceActor._all(inst, "MeshInstance3D", [])
		# Poly Haven packs lay several variants side by side: one variant per mesh,
		# except trees and pachira, whose meshes form one plant.
		var whole := name in ["jacaranda", "island_tree", "pachira_aquatica_01"] or meshes.size() == 1
		var groups := [meshes] if whole else meshes.map(func(m): return [m])
		for g in groups:
			var box := AABB()
			var parts := []
			for i in g.size():
				var xf := _rel_xform(inst, g[i])
				parts.append([g[i].mesh, xf])
				var bb: AABB = xf * g[i].mesh.get_aabb()
				box = bb if i == 0 else box.merge(bb)
			var off := Transform3D(Basis(), -Vector3(box.get_center().x, box.position.y, box.get_center().z))
			for part in parts:
				part[1] = off * part[1]
			vars.append({"parts": parts, "h": maxf(box.size.y, 0.01), "list": []})
		inst.free()
		_mm[name] = vars
	if not name in TREES and randf() > [0.45, 0.7, 1.0][quality]:
		return
	var vs: Array = _mm[name]
	var e: Dictionary = vs[randi() % vs.size()]
	var sc: float = height if raw else height / e.h
	e.list.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc), pos))


func _rel_xform(root: Node3D, n: Node3D) -> Transform3D:
	var xf := Transform3D()
	var c: Node = n
	while c != root and c is Node3D:
		xf = (c as Node3D).transform * xf
		c = c.get_parent()
	return xf


const CELL := 16.0


func _mm_build() -> void:
	## One MultiMesh per mesh per 16 m cell, so plants off screen are culled.
	for name in _mm:
		var tree: bool = name in TREES
		for e in _mm[name]:
			var cells := {}
			for xf in e.list:
				var k := Vector2i(floori(xf.origin.x / CELL), floori(xf.origin.z / CELL))
				if not cells.has(k):
					cells[k] = []
				cells[k].append(xf)
			for k in cells:
				var list: Array = cells[k]
				for part in e.parts:
					var mm := MultiMesh.new()
					mm.transform_format = MultiMesh.TRANSFORM_3D
					mm.mesh = part[0]
					mm.instance_count = list.size()
					for i in list.size():
						mm.set_instance_transform(i, list[i] * part[1])
					var mmi := MultiMeshInstance3D.new()
					mmi.multimesh = mm
					mmi.name = "MM_" + name
					mmi.visibility_range_end = 70.0 if tree else 42.0
					mmi.visibility_range_end_margin = 6.0
					mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
					var shadows: bool = (tree and quality >= 1) or (name == "rock_moss_set_01" and quality >= 2)
					if not shadows:
						mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					add_child(mmi)


## Procedural gnarled dead tree, merged into one mesh. Burning ones get fire.
func _dead_tree(pos: Vector3, s: float, seed_v: int, burning: bool) -> void:
	var key := "tree%d" % (absi(seed_v) % 7)
	if not _scenes.has(key):
		_scenes[key] = _make_tree_mesh(absi(seed_v) % 7)
	var mi := MeshInstance3D.new()
	mi.mesh = _scenes[key]
	mi.position = pos
	mi.rotation.y = float(seed_v % 628) / 100.0
	mi.scale = Vector3.ONE * s
	add_child(mi)
	if burning:
		var f := SliceFx.fire(1.1)
		f.position = pos + Vector3(0, 2.6 * s, 0)
		add_child(f)
		var f2 := SliceFx.fire(0.6, false)
		f2.position = pos + Vector3(0.4, 4.2 * s, 0.3)
		add_child(f2)
		audio.attach_loop(f, "fire", -4.0)


func _make_tree_mesh(variant: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77 + variant * 13
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bark := StandardMaterial3D.new()
	bark.albedo_texture = _tex("dead_tree_trunk/textures/dead_tree_trunk_diff_1k.jpg")
	bark.normal_enabled = true
	bark.normal_texture = _tex("dead_tree_trunk/textures/dead_tree_trunk_nor_gl_1k.jpg")
	bark.albedo_color = Color(0.32, 0.28, 0.26)
	bark.uv1_scale = Vector3(2, 3, 1)
	bark.roughness = 0.95
	st.set_material(bark)
	_branch(st, rng, Transform3D(), 0.42, 4.2 + rng.randf() * 1.5, 0)
	st.generate_normals()
	return st.commit()


func _branch(st: SurfaceTool, rng: RandomNumberGenerator, xf: Transform3D, r: float, length: float, depth: int) -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = r * 0.62
	cyl.bottom_radius = r
	cyl.height = length
	cyl.radial_segments = 7 if depth < 2 else 5
	cyl.rings = 1
	st.append_from(cyl, 0, xf * Transform3D(Basis(), Vector3(0, length * 0.5, 0)))
	if depth >= 3 or r < 0.05:
		return
	var tip := xf * Transform3D(Basis(), Vector3(0, length * 0.92, 0))
	var n := rng.randi_range(2, 3)
	for i in n:
		var yaw := TAU * i / n + rng.randf_range(-0.5, 0.5)
		var pitch := rng.randf_range(0.35, 0.9)
		var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
		_branch(st, rng, tip * Transform3D(b, Vector3.ZERO), r * 0.6, length * rng.randf_range(0.55, 0.75), depth + 1)


func _build_story_props() -> void:
	# The slain: fallen vanara scouts near the start and in the first clearing.
	var corpse := StandardMaterial3D.new()
	corpse.albedo_color = Color(0.13, 0.08, 0.05)
	corpse.roughness = 0.9
	for p in [Vector3(2.2, 0, 6), Vector3(-1.8, 0, 11), Vector3(3, 0, 24), Vector3(-4, 0, 30), Vector3(5, 0, 33)]:
		var c := (load(AnimLib.BASE) as PackedScene).instantiate() as Node3D
		c.position = Vector3(p.x, height_at(p.x, p.z), p.z)
		c.rotation = Vector3(0, randf() * TAU, 0)
		add_child(c)
		var ap := SliceActor._find(c, "AnimationPlayer") as AnimationPlayer
		if ap:
			ap.play("Death01")
			ap.seek(ap.get_animation("Death01").length - 0.01, true)
			ap.pause()
		for m in SliceActor._all(c, "MeshInstance3D"):
			for s in m.mesh.get_surface_count():
				m.set_surface_override_material(s, corpse)
		SliceFx.stain(self, c.position, 2.6)
	# Rakshasa stakes with tattered banners
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.08, 0.05, 0.035)
	wood.roughness = 0.9
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.22, 0.03, 0.02)
	cloth.roughness = 1.0
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	for p in [Vector3(3.4, 0, 15), Vector3(-3.4, 0, 17), Vector3(9, 0, 30), Vector3(-9.5, 0, 23), Vector3(-2, 0, 64), Vector3(9, 0, 68), Vector3(-1.5, 0, 82), Vector3(4, 0, 84)]:
		var stake := MeshInstance3D.new()
		var cy := CylinderMesh.new()
		cy.top_radius = 0.02
		cy.bottom_radius = 0.07
		cy.height = 3.2
		stake.mesh = cy
		stake.material_override = wood
		stake.position = Vector3(p.x, height_at(p.x, p.z) + 1.5, p.z)
		stake.rotation = Vector3(randf_range(-0.15, 0.15), 0, randf_range(-0.15, 0.15))
		add_child(stake)
		var ban := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.6, 1.3)
		ban.mesh = q
		ban.material_override = cloth
		ban.position = Vector3(0.32, 0.7, 0)
		stake.add_child(ban)
		var skull := MeshInstance3D.new()
		var sp := SphereMesh.new()
		sp.radius = 0.12
		sp.height = 0.26
		skull.mesh = sp
		var bone := StandardMaterial3D.new()
		bone.albedo_color = Color(0.42, 0.37, 0.3)
		skull.material_override = bone
		skull.position = Vector3(0, 1.65, 0)
		stake.add_child(skull)


func _build_shrine() -> void:
	var stone := StandardMaterial3D.new()
	stone.albedo_texture = _tex("rocky_trail/rocky_trail_diff_1k.jpg")
	stone.albedo_color = Color(0.45, 0.42, 0.4)
	stone.uv1_scale = Vector3(2, 1, 1)
	stone.roughness = 0.9
	var base := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 2.0
	cy.bottom_radius = 2.3
	cy.height = 0.45
	base.mesh = cy
	base.material_override = stone
	base.position = SHRINE + Vector3(0, height_at(SHRINE.x, SHRINE.z) + 0.15, 0)
	add_child(base)
	var post := MeshInstance3D.new()
	var bx := BoxMesh.new()
	bx.size = Vector3(0.45, 3.0, 0.45)
	post.mesh = bx
	post.material_override = stone
	post.position = base.position + Vector3(0, 1.7, 0)
	add_child(post)
	var arm := MeshInstance3D.new()
	var bx2 := BoxMesh.new()
	bx2.size = Vector3(1.4, 0.2, 0.25)
	arm.mesh = bx2
	arm.material_override = stone
	arm.position = post.position + Vector3(0.5, 1.4, 0)
	add_child(arm)
	var lamp := _place("brass_diya_lantern", arm.position + Vector3(0.95, -1.25, 0), 3.2, 0.0)
	lamp.name = "Diya"
	shrine_flame = Node3D.new()
	shrine_flame.position = lamp.position + Vector3(0, 0.35, 0)
	add_child(shrine_flame)
	SliceFx.stain(self, base.position + Vector3(0.5, 0.3, 0.6), 3.2)
	for i in 6:
		var a := TAU * i / 6.0
		var d := _place("brass_diya_lantern", base.position + Vector3(cos(a) * 1.6, 0.22, sin(a) * 1.6), 0.9, a, 1.3 if i % 2 == 0 else 0.0)
		d.name = "Offering%d" % i


func _build_ward() -> void:
	ward = Node3D.new()
	ward.position = Vector3(-0.8, height_at(-0.8, WARD_Z), WARD_Z)
	add_child(ward)
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform float fade = 1.0;
void fragment() {
	vec2 uv = UV;
	float w = sin(uv.y * 40.0 - TIME * 3.0 + sin(uv.x * 12.0 + TIME) * 2.0) * 0.5 + 0.5;
	float runes = step(0.93, fract(sin(dot(floor(uv * vec2(18.0, 8.0)), vec2(12.9, 78.2))) * 43758.5)) * (0.6 + 0.4 * sin(TIME * 4.0));
	float edge = smoothstep(0.0, 0.25, uv.x) * smoothstep(1.0, 0.75, uv.x) * smoothstep(1.0, 0.4, uv.y);
	vec3 c = vec3(0.55, 0.18, 0.85) * (0.25 + w * 0.5) + vec3(0.9, 0.5, 1.0) * runes;
	ALBEDO = c * edge * fade;
	ALPHA = edge * fade;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	var wall := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(10.0, 5.0)
	wall.mesh = q
	wall.material_override = m
	wall.position.y = 2.3
	wall.rotation.y = 0.3
	wall.name = "Wall"
	ward.add_child(wall)
	ward_light = OmniLight3D.new()
	ward_light.light_color = Color(0.55, 0.2, 0.9)
	ward_light.light_energy = 2.0
	ward_light.omni_range = 9.0
	ward_light.position = Vector3(0, 2, -1)
	ward.add_child(ward_light)


## Living jungle: kind, home (x, z), perch height above ground (kites only).
## Only in the healthy forest; animals stay away from the rakshasa clearings.
const WILDLIFE := [
	["dhole", Vector2(3.6, 7.5), 0.0],
	["dhole", Vector2(2.6, 10.5), 0.0],
	["dhole", Vector2(11.5, 53.5), 0.0],
	["dhole", Vector2(7.6, 60.0), 0.0],
	["kite", Vector2(0.5, 8.5), -1.0],
	["kite", Vector2(8.0, 50.0), 3.35],
]


func _build_wildlife() -> void:
	for w in WILDLIFE:
		var a := SliceWildlife.new()
		add_child(a)
		a.setup(self, w[0], w[1], w[2])
		wildlife.append(a)


# ------------------------------------------------------------------ flow
func start_play() -> void:
	mode = "play"
	hero.visible = true
	hero.position = START
	stage = "intro"
	hud.story("PROLOGUE", "The Burned Grove", "Southern forest of Kishkindha. Shuka, Ravana's spy, has led rakshasas into the sacred grove.")
	hud.objective("Follow the smoke into the grove")
	_cam_pos = _cam_target(hero.global_position)


func _process(dt: float) -> void:
	if mode == "title":
		_title_t += dt
		var c := Vector3(0, 0, 22)
		var a := _title_t * 0.06
		cam.global_position = c + Vector3(sin(a) * 16.0, 9.0, -cos(a) * 16.0)
		cam.look_at(c + Vector3(0, 1.5, 0))
		return
	elapsed += dt
	if hero:
		hero.tick(dt)
	for d in demons.duplicate():
		if is_instance_valid(d):
			d.tick(dt)
	_separate()
	_tick_bolts(dt)
	_tick_orbs(dt)
	_tick_stage(dt)
	_tick_camera(dt)
	if _respawn_t >= 0.0:
		_respawn_t -= dt / maxf(Engine.time_scale, 0.01)
		if _respawn_t < 0.0:
			_respawn()
	var embers := get_node_or_null("Embers")
	if embers:
		embers.global_position = hero.global_position
	audio.set_combat(_live_demons() > 0 or (boss_started and boss and not boss.dead))


func _cam_target(focus: Vector3) -> Vector3:
	var p := deg_to_rad(CAM_PITCH)
	var back := Vector3(-1, 0, -1).normalized() * cam_dist * cos(p)
	return focus + back + Vector3(0, cam_dist * sin(p), 0)


func _tick_camera(dt: float) -> void:
	var focus := hero.global_position
	var want := _cam_target(focus)
	_cam_pos = _cam_pos.lerp(want, clampf(dt * 6.0, 0, 1))
	_kick = _kick.lerp(Vector3.ZERO, clampf(dt * 14.0, 0, 1))
	cam.global_position = _cam_pos + _kick
	cam.look_at(_cam_pos + _kick - _cam_target(Vector3.ZERO) + Vector3(0, 1.0, 0))


func kick(amount: float) -> void:
	if not shake_enabled:
		return
	_kick += Vector3(randf_range(-1, 1), randf_range(-0.5, 0.5), randf_range(-1, 1)).normalized() * amount


func _live_demons() -> int:
	var n := 0
	for d in demons:
		if is_instance_valid(d) and not d.dead and d.state != "dormant":
			n += 1
	return n


func _group_left(g: String) -> int:
	var n := 0
	for d in demons:
		if is_instance_valid(d) and not d.dead and d.group == g:
			n += 1
	return n


func _tick_stage(_dt: float) -> void:
	if hero.dead:
		return
	var hp := hero.global_position
	match stage:
		"intro":
			if hp.z > 15.0:
				stage = "a1"
				_spawn_group("a1", [Vector3(-6, 0, 31), Vector3(5, 0, 34), Vector3(-2, 0, 37), Vector3(7, 0, 26), Vector3(-8, 0, 24)], [])
				hud.objective("Slay the rakshasas")
				hud.toast("Rakshasas rise from the ash")
		"a1":
			hud.objective("Slay the rakshasas  %d left" % _group_left("a1"))
			if _group_left("a1") == 0:
				stage = "shrine"
				hud.objective("Light the defiled diya at the shrine  [E]")
				hud.toast("The grove's shrine lies ahead")
		"shrine":
			if hp.distance_to(SHRINE) < 3.6:
				hud.prompt("Press E to light the diya")
				if Input.is_action_just_pressed("s_interact"):
					light_shrine()
			else:
				hud.prompt("")
		"a2":
			if hp.z > 64.0 and not _waves.has("a2"):
				_waves["a2"] = true
				_spawn_group("a2", [Vector3(-6, 0, 76), Vector3(8, 0, 78), Vector3(2, 0, 83), Vector3(-3, 0, 70)], [Vector3(-7, 0, 82), Vector3(10, 0, 72)])
				hud.toast("Shuka's spies guard the ward")
			if _waves.has("a2"):
				var spies := 0
				for d in demons:
					if is_instance_valid(d) and not d.dead and d.group == "a2" and d.kind == "spy":
						spies += 1
				hud.objective("Break Shuka's ward: slay his spies  %d left" % spies)
				if not _a2_wave2 and _group_left("a2") <= 3:
					_a2_wave2 = true
					_spawn_group("a2", [Vector3(-9, 0, 68), Vector3(11, 0, 76), Vector3(0, 0, 63)], [])
				if spies == 0 and _a2_wave2:
					break_ward()
		"ward":
			if hp.z > 96.0:
				_start_boss()
		"boss":
			if boss and is_instance_valid(boss) and not boss.dead:
				hud.boss_bar(boss.title, boss.hp / boss.max_hp, boss.enraged)


func _spawn_group(g: String, grunts: Array, spies: Array) -> void:
	for p in grunts:
		_spawn("grunt", p, g)
	for p in spies:
		_spawn("spy", p, g)


func _spawn(kind: String, p: Vector3, g: String, wake_now := true) -> SliceDemon:
	var d := SliceDemon.new()
	add_child(d)
	d.position = clamp_walk(Vector3(p.x, 0, p.z), 0.6)
	d.position.y = height_at(d.position.x, d.position.z)
	var to_hero := hero.global_position - d.position
	d.facing = atan2(to_hero.x, to_hero.z)
	d.setup(self, kind)
	d.group = g
	demons.append(d)
	d.visible = false
	if wake_now:
		get_tree().create_timer(randf_range(0.0, 0.7)).timeout.connect(func():
			if is_instance_valid(d):
				d.wake())
	return d


func light_shrine() -> void:
	shrine_lit = true
	stage = "a2"
	checkpoint = SHRINE + Vector3(0, 0, 3.5)
	hud.prompt("")
	var f := SliceFx.fire(0.35)
	var l := f.get_child(f.get_child_count() - 1) as FlickerLight
	if l:
		l.light_color = Color(1.0, 0.72, 0.35)
		l.base_energy = 4.5
		l.omni_range = 12.0
		l.shadow_enabled = true
	shrine_flame.add_child(f)
	SliceFx.burst(self, SHRINE + Vector3(0, 0.5, 0), "gold", Vector3.UP, 1.6)
	audio.play("ignite", -4.0)
	audio.play("bell", -2.0, 0.0)
	hero.bhakti = hero.max_bhakti
	hero.hp = hero.max_hp
	hero.salves = hero.max_salves
	hud.toast("Bhakti restored. Salves refilled. The diya will guide you back.")
	hud.objective("Push on toward the violet light")


func break_ward() -> void:
	ward_up = false
	stage = "ward"
	audio.play("ward", 0.0, 0.0)
	SliceFx.burst(self, ward.global_position + Vector3(0, 2, 0), "violet", Vector3.UP, 2.5)
	var wall := ward.get_node("Wall") as MeshInstance3D
	var tw := create_tween()
	tw.tween_method(func(v): wall.material_override.set_shader_parameter("fade", v), 1.0, 0.0, 1.2)
	tw.parallel().tween_property(ward_light, "light_energy", 0.0, 1.2)
	tw.tween_callback(ward.queue_free)
	hud.toast("Shuka's ward shatters")
	hud.objective("Find the rakshasa captain")


func _start_boss() -> void:
	stage = "boss"
	boss_started = true
	checkpoint = Vector3(-2, 0, 92)
	boss = _spawn("brute", BOSS_C + Vector3(0, 0, 4), "boss", false)
	boss.died.connect(func(_b): _on_boss_dead())
	get_tree().create_timer(0.6).timeout.connect(func():
		if is_instance_valid(boss):
			boss.wake()
			kick(0.6))
	hud.story("", "VIKATA", "The Smoke Captain. Ravana's butcher of the southern woods.")


func boss_summon(b: SliceDemon) -> void:
	for i in 3:
		var a := TAU * i / 3.0 + randf()
		_spawn("grunt", BOSS_C + Vector3(cos(a), 0, sin(a)) * 11.0, "boss")
	hud.toast("Vikata calls his warband")


func _on_boss_dead() -> void:
	stage = "won"
	hud.boss_bar("", -1.0, false)
	for d in demons:
		if is_instance_valid(d) and not d.dead and d != boss:
			d.die(Vector3.UP)
	Engine.time_scale = 0.25
	get_tree().create_timer(1.2, true, false, true).timeout.connect(func(): Engine.time_scale = 1.0)
	hud.story("", "VIKATA FALLS", "The grove is quiet. In the ashes Angada finds Shuka's seal. The spy has fled south, toward Lanka.")
	get_tree().create_timer(7.0, true, false, true).timeout.connect(func():
		mode = "done"
		finished.emit({"time": elapsed, "kills": hero.kills, "deaths": hero.deaths}))


func _on_hero_died(_h) -> void:
	hud.death()
	audio.play("roar", -10.0, 0.0)
	_respawn_t = 3.5


func _respawn() -> void:
	hero.revive(checkpoint)
	hud.revive()
	if stage == "boss" and boss and is_instance_valid(boss) and not boss.dead:
		boss.hp = boss.max_hp
		boss.enraged = false
		boss.summons_done = 0
		boss.position = BOSS_C + Vector3(0, 0, 4)
		for d in demons:
			if is_instance_valid(d) and not d.dead and d != boss and d.group == "boss":
				d.queue_free()
		demons = demons.filter(func(x): return is_instance_valid(x) and (x == boss or x.group != "boss"))
	_cam_pos = _cam_target(hero.global_position)


# ------------------------------------------------------------------ combat
func hero_strike(h: SliceHero, c: Dictionary) -> void:
	var slam: bool = c.move == "slam"
	var center := h.global_position + (h.forward() * 1.3 if slam else Vector3.ZERO)
	var any := false
	var killed := false
	for d in demons:
		if not is_instance_valid(d) or d.dead or d.state in ["dormant", "emerge", "blink"]:
			continue
		var to: Vector3 = d.global_position - center
		to.y = 0
		var dist: float = to.length() - d.radius
		if dist > c.range:
			continue
		if not slam and dist > 0.3:
			var ang := rad_to_deg(h.forward().angle_to(to.normalized()))
			if ang > c.arc * 0.5:
				continue
		var crit := randf() < 0.15
		var raw: float = c.dmg * randf_range(0.85, 1.15) * (1.9 if crit else 1.0)
		var amount: float = raw * (1.7 if d.state == "exposed" else 1.0)
		var before_dead: bool = d.dead
		d.take_hit(raw, h.global_position, 1.6 if slam else 1.0)
		any = true
		h.bhakti = minf(h.max_bhakti, h.bhakti + 2.5)
		var hp_pos: Vector3 = d.global_position + Vector3(0, 1.3 * (2.0 if d.kind == "brute" else 1.0), 0)
		SliceFx.burst(self, hp_pos, "ichor", (to.normalized() + Vector3.UP * 0.5).normalized(), 1.0 if not slam else 1.4)
		damage_number(hp_pos + Vector3(0, 0.4, 0), amount, crit)
		audio.play_at("hit%d" % (randi() % 3), d.global_position, 0.0 if crit else -2.0)
		if d.dead and not before_dead:
			killed = true
	if any:
		hitstop(0.11 if killed else (0.075 if slam else 0.055))
		kick(0.12 if not slam else 0.25)


func hitstop(dur: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	_hitstop_until = maxf(_hitstop_until, now + dur)
	if Engine.time_scale < 0.9:
		return
	Engine.time_scale = 0.04
	_end_hitstop()


func _end_hitstop() -> void:
	while Time.get_ticks_msec() / 1000.0 < _hitstop_until:
		await get_tree().create_timer(0.01, true, false, true).timeout
	if stage != "won":
		Engine.time_scale = 1.0


func damage_number(pos: Vector3, amount: float, crit: bool) -> void:
	var l := Label3D.new()
	l.text = str(int(round(amount)))
	l.font = load("res://slice/assets/fonts/Cinzel.ttf")
	l.font_size = 72 if crit else 52
	l.outline_size = 14
	l.modulate = Color(1.0, 0.82, 0.3) if crit else Color(0.95, 0.92, 0.88)
	l.outline_modulate = Color(0.08, 0.0, 0.0)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.pixel_size = 0.006
	l.position = pos + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3))
	add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "position:y", l.position.y + 1.3, 0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.8).set_delay(0.35)
	tw.tween_callback(l.queue_free)


func ground_impact(pos: Vector3, power: float) -> void:
	SliceFx.burst(self, pos + Vector3(0, 0.1, 0), "dust", Vector3.UP, power)
	SliceFx.burst(self, pos + Vector3(0, 0.2, 0), "embers", Vector3.UP, power * 0.6)
	SliceFx.stain(self, pos, 2.2 * power, true)
	audio.play_at("slam", pos, -2.0 + power * 2.0, 1.0 / sqrt(power))
	kick(0.2 * power)


func bhakti_wave(pos: Vector3) -> void:
	audio.play("conch", -2.0, 0.0)
	SliceFx.burst(self, pos + Vector3(0, 0.6, 0), "gold", Vector3.UP, 1.5)
	var ring := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(2, 2)
	ring.mesh = q
	var mat := SliceFx.ring_mat(Color(1.0, 0.7, 0.25))
	ring.material_override = mat
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)
	ring.global_position = pos + Vector3(0, 0.15, 0)
	var flash := OmniLight3D.new()
	flash.light_color = Color(1.0, 0.75, 0.4)
	flash.light_energy = 8.0
	flash.omni_range = 14.0
	add_child(flash)
	flash.global_position = pos + Vector3(0, 2, 0)
	var tw := create_tween()
	tw.tween_property(ring, "scale", Vector3(7.5, 1, 7.5), 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_method(func(v): mat.set_shader_parameter("alpha", v), 1.0, 0.0, 0.6)
	tw.parallel().tween_property(flash, "light_energy", 0.0, 0.7)
	tw.tween_callback(ring.queue_free)
	tw.tween_callback(flash.queue_free)
	var any := false
	for d in demons:
		if not is_instance_valid(d) or d.dead or d.state in ["dormant", "emerge"]:
			continue
		var dist: float = d.global_position.distance_to(pos)
		if dist < 7.5 + d.radius:
			var amount := 45.0 * randf_range(0.9, 1.1)
			d.take_hit(amount, pos, 4.0)
			damage_number(d.global_position + Vector3(0, 2.0, 0), amount, true)
			any = true
	if any:
		hitstop(0.09)
	kick(0.3)


func on_demon_died(d: SliceDemon, push: Vector3) -> void:
	hero.kills += 1
	hero.bhakti = minf(hero.max_bhakti, hero.bhakti + 8.0)
	var big := 2.4 if d.kind == "brute" else 1.0
	SliceFx.burst(self, d.global_position + Vector3(0, 1.0 * big, 0), "ash", Vector3.UP, big)
	SliceFx.burst(self, d.global_position + Vector3(0, 1.0 * big, 0), "embers", Vector3.UP, big)
	SliceFx.burst(self, d.global_position + Vector3(0, 1.0 * big, 0), "ichor", (push.normalized() + Vector3.UP).normalized(), 1.5 * big)
	SliceFx.stain(self, d.global_position, 2.4 * big, true)
	audio.play_at("death", d.global_position, 0.0, 0.7 if d.kind == "brute" else randf_range(0.9, 1.2))
	if d.kind != "brute" and randf() < 0.35:
		_drop_orb(d.global_position)


func _drop_orb(p: Vector3) -> void:
	var o := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.16
	s.height = 0.32
	o.mesh = s
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.5, 0.02, 0.02)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.1, 0.05)
	m.emission_energy_multiplier = 3.0
	o.material_override = m
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.15, 0.08)
	l.light_energy = 1.2
	l.omni_range = 2.5
	o.add_child(l)
	add_child(o)
	o.global_position = p + Vector3(randf_range(-0.6, 0.6), 0.5, randf_range(-0.6, 0.6))
	orbs.append(o)


func _tick_orbs(_dt: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for o in orbs.duplicate():
		if not is_instance_valid(o):
			orbs.erase(o)
			continue
		o.position.y = height_at(o.position.x, o.position.z) + 0.5 + sin(t * 3.0 + o.position.x) * 0.1
		if not hero.dead and o.global_position.distance_to(hero.global_position + Vector3(0, 0.5, 0)) < 1.3 and hero.hp < hero.max_hp:
			hero.hp = minf(hero.max_hp, hero.hp + 18.0)
			audio.play("bell", -16.0)
			SliceFx.burst(self, o.global_position, "embers", Vector3.UP, 0.3)
			orbs.erase(o)
			o.queue_free()


func spawn_bolt(from: Vector3, to: Vector3, dmg: float) -> void:
	var b := Node3D.new()
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.18
	s.height = 0.36
	m.mesh = s
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.9, 0.6, 1.0)
	mat.emission_enabled = true
	m.material_override = mat
	b.add_child(m)
	var l := OmniLight3D.new()
	l.light_color = Color(0.6, 0.25, 1.0)
	l.light_energy = 2.5
	l.omni_range = 4.0
	b.add_child(l)
	var pm := ParticleProcessMaterial.new()
	pm.spread = 180
	pm.initial_velocity_min = 0.1
	pm.initial_velocity_max = 0.5
	pm.gravity = Vector3.ZERO
	pm.color_ramp = SliceFx.ramp([Color(0.7, 0.3, 1, 0.8), Color(0.2, 0.05, 0.3, 0)], [0, 1])
	var trail := SliceFx.particles(30, 0.5, 0.4, SliceFx.billboard_mat(SliceFx.smoke_tex(), true), pm)
	trail.local_coords = false
	b.add_child(trail)
	add_child(b)
	b.global_position = from
	var dir := to - from
	dir.y = 0
	bolts.append({"node": b, "dir": dir.normalized(), "life": 3.0, "dmg": dmg})


func _tick_bolts(dt: float) -> void:
	for bd in bolts.duplicate():
		var b: Node3D = bd.node
		bd.life -= dt
		b.global_position += bd.dir * 9.0 * dt
		var hit := false
		if not hero.dead and b.global_position.distance_to(hero.global_position + Vector3(0, 1.0, 0)) < 0.8:
			hit = hero.take_hit(bd.dmg, b.global_position)
			if hit or hero.invuln > 0.0:
				hit = true
		var gp := b.global_position
		if hit or bd.life <= 0.0 or clamp_walk(gp, 0.0).distance_to(gp) > 0.5:
			SliceFx.burst(self, gp, "violet", Vector3.UP, 0.6)
			b.queue_free()
			bolts.erase(bd)


func _separate() -> void:
	var all: Array = [hero]
	for d in demons:
		if is_instance_valid(d) and not d.dead and d.state != "dormant" and d.visible:
			all.append(d)
	for i in all.size():
		for j in range(i + 1, all.size()):
			var a: SliceActor = all[i]
			var b: SliceActor = all[j]
			var dv := b.position - a.position
			dv.y = 0
			var min_d := a.radius + b.radius
			var dist := dv.length()
			if dist < min_d and dist > 0.0001:
				var push := dv / dist * (min_d - dist)
				if a == hero:
					b.position += push * 0.85
					a.position -= push * 0.15
				else:
					a.position -= push * 0.5
					b.position += push * 0.5
