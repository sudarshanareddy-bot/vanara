extends SceneTree
## Builds the land of the chapter map in 3D from the game's own trees, granite and temples
## and photographs it from high above. The view leans, but the ground is stretched by the
## same measure, so every place stays where the flat map has it (ui/india.gd, spot()).
##   python3 tools/india_map/ground.py kishkindha
##   godot -s tools/india_map/land3d.gd -- view=kishkindha out=/tmp/x.png [from=x,y wide=2250 size=1600x900]
## from, wide: which part, in dots of the full picture (3840 wide). Needs a graphics driver.
## All pictures of the game, on a PC with a real graphics card: tools/india_map/render_all.sh

const LEAN := 0.68 ## how far the view leans from straight down, radians
const DOT := 0.1 ## one dot of the picture in metres of this model
const GROUND := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D ground : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D water : filter_linear;
uniform sampler2D grass : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec3 at;
void vertex() { at = VERTEX; }
void fragment() {
	float w = smoothstep(0.42, 0.58, texture(water, UV).r);
	float shore = smoothstep(0.05, 0.42, texture(water, UV).r) * (1.0 - w);
	vec3 g = texture(grass, at.xz * 0.16).rgb;
	vec3 c = texture(ground, UV).rgb * (0.45 + 1.5 * dot(g, vec3(0.34)) / 0.42 * 0.55);
	c = mix(c, c * vec3(0.62, 0.52, 0.42), shore * 0.7);
	float n = texture(noise, at.xz * vec2(0.020, 0.028)).r;
	float n2 = texture(noise, at.xz * 0.11).r;
	float deep = smoothstep(0.5, 1.0, texture(water, UV).r);
	vec3 sea = mix(vec3(0.085, 0.165, 0.14), vec3(0.014, 0.058, 0.070), deep * (0.55 + 0.7 * n));
	ALBEDO = mix(c, sea, w);
	ROUGHNESS = mix(0.95, 0.16 + 0.25 * n2, w);
	SPECULAR = mix(0.2, 0.6, w);
	vec2 d = vec2(texture(noise, at.xz * 0.22).r - texture(noise, at.xz * 0.22 + vec2(0.01, 0.0)).r, texture(noise, at.xz * 0.22).r - texture(noise, at.xz * 0.22 + vec2(0.0, 0.01)).r);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(d.x, 0.0, d.y, 0.0)).xyz * mix(1.0, 3.0, w));
}
"""
const STONE := """
shader_type spatial;
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap;
uniform float size = 1.0;
varying vec3 at;
varying vec3 side;
void vertex() { at = VERTEX; side = abs(NORMAL); }
void fragment() {
	vec3 k = pow(side, vec3(4.0)); k /= k.x + k.y + k.z;
	vec3 q = at * 0.30;
	vec3 r = texture(rock, q.yz).rgb * k.x + texture(rock, q.xz).rgb * k.y + texture(rock, q.xy).rgb * k.z;
	float gold = step(0.45, COLOR.g);
	float ochre = step(0.45, COLOR.b);
	vec3 c = mix(vec3(0.40, 0.29, 0.20), vec3(0.42, 0.17, 0.10), ochre) * (0.30 + 1.3 * r);
	c *= 0.62 + 0.38 * smoothstep(0.0, 1.0, fract(at.y * 0.9)); // rain has darkened every storey from below
	ALBEDO = mix(c, vec3(0.95, 0.62, 0.20), gold);
	METALLIC = gold * 0.75;
	ROUGHNESS = mix(0.9, 0.35, gold);
}
"""

const WHITE := ["stone_temple", "royal_platform", "hall", "mandapa"]

var land := {}
var high: PackedFloat32Array
var top := 0.0
var fine := false ## for the very near pieces the trees keep more leaves


func _initialize() -> void:
	_run.call_deferred()


## Beyond its edge the land goes on as its own mirror image. The outermost dots are left out too:
## the drawn ground has a false beach there. Gives 0 to 1.
func folded(a: float, whole: float) -> float:
	const RIM := 36.0
	a = RIM + absf(a - RIM)
	a = whole - RIM - absf(whole - RIM - a)
	return clampf(a / whole, 0.0, 1.0)


func height(x: float, y: float) -> float:
	var u: float = folded(x, land.wide) * (land.cols - 1)
	var v: float = folded(y, land.tall) * (land.rows - 1)
	var i := mini(int(u), int(land.cols) - 2)
	var j := mini(int(v), int(land.rows) - 2)
	var w := int(land.cols)
	return lerpf(lerpf(high[j * w + i], high[j * w + i + 1], u - i), lerpf(high[(j + 1) * w + i], high[(j + 1) * w + i + 1], u - i), v - j) * top


func place(x: float, y: float) -> Vector3:
	return Vector3(x * DOT, height(x, y), y * DOT / cos(LEAN))


func _run() -> void:
	var o := {"view": "kishkindha", "out": "/tmp/land.png", "from": "300,560", "wide": "2250", "size": "1600x900", "rise": "1", "land": "/tmp/geo/land", "piece": "400x300", "tiles": "0"}
	for a in OS.get_cmdline_user_args():
		o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	var from := "%s/%s/" % [o.land, o.view]
	land = JSON.parse_string(FileAccess.get_file_as_string(from + "land.json"))
	high = FileAccess.get_file_as_bytes(from + "height.bin").to_float32_array()
	top = float(o.rise)
	fine = int(o.tiles) > 0
	var seen := Rect2(float(o.from.get_slice(",", 0)), float(o.from.get_slice(",", 1)), float(o.wide), float(o.wide) * float(o.size.get_slice("x", 1)) / float(o.size.get_slice("x", 0)))
	var view := SubViewport.new()
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.mesh_lod_threshold = 3.0
	view.positional_shadow_atlas_size = 0
	var whole := Vector2i(int(o.size.get_slice("x", 0)), int(o.size.get_slice("x", 1)))
	var parts := Vector2i(ceili(whole.x / float(o.piece.get_slice("x", 0))), ceili(whole.y / float(o.piece.get_slice("x", 1)))) # piece by piece: a slow machine can do it too
	var part := Vector2i(ceili(float(whole.x) / parts.x), ceili(float(whole.y) / parts.y))
	const BORDER := 32 ## taken round every piece and cut off again: the shading is wrong at the rim
	view.size = part + Vector2i(BORDER, BORDER) * 2
	root.add_child(view)
	RenderingServer.directional_shadow_atlas_set_size(4096, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	_light(view)
	_ground(view, from)
	_things(view, seen.grow(300.0))
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.far = 400.0
	view.add_child(cam)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var picture := Image.create(whole.x, whole.y, false, Image.FORMAT_RGB8)
	var dots: float = seen.size.x / whole.x
	cam.size = view.size.y * dots * DOT
	for j in parts.y:
		for i in parts.x:
			var c: Vector2 = seen.position + (Vector2(i, j) + Vector2(0.5, 0.5)) * Vector2(part) * dots
			var mid := Vector3(c.x * DOT, 0.0, c.y * DOT / cos(LEAN))
			cam.look_at_from_position(mid + Vector3(0, cos(LEAN), sin(LEAN)) * 160.0, mid, Vector3(0, 0, -1))
			for k in 2:
				await process_frame
			await RenderingServer.frame_post_draw
			var im := view.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			picture.blit_rect(im, Rect2i(Vector2i(BORDER, BORDER), part), Vector2i(i, j) * part)
		print("row ", j + 1, " of ", parts.y)
	var n := int(o.tiles) ## cut into n x n pieces beside the whole one, for when it is seen from very near
	for k in n * n:
		var s := whole / n
		picture.get_region(Rect2i(Vector2i(k % n, k / n) * s, s)).save_jpg("%s_%d.jpg" % [o.out.get_basename(), k], 0.86)
	if n > 0:
		picture.resize(whole.x / 2, whole.y / 2, Image.INTERPOLATE_LANCZOS)
	if o.out.ends_with("jpg"):
		picture.save_jpg(o.out, 0.92)
	else:
		picture.save_png(o.out)
	print("saved ", o.out)
	quit()


func _light(view: Node) -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.62, -0.95, 0) # late afternoon, from the upper left
	sun.light_color = Color(1.0, 0.86, 0.66)
	sun.light_energy = 2.1
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 330.0
	view.add_child(sun)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.55, 0.66, 0.74)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.62, 0.74, 0.92)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.ssao_enabled = true
	e.ssao_radius = 2.4
	e.ssao_intensity = 2.6
	we.environment = e
	view.add_child(we)


func _ground(view: Node, from: String) -> void:
	const SKIRT := 80 ## rows beyond the edge, so that no sky shows under high ground
	var cols := int(land.cols) + SKIRT * 2
	var rows := int(land.rows) + SKIRT * 2
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in rows:
		for i in cols:
			var at := Vector2(float(i - SKIRT) / (int(land.cols) - 1), float(j - SKIRT) / (int(land.rows) - 1))
			st.set_uv(Vector2(folded(land.wide * at.x, land.wide), folded(land.tall * at.y, land.tall)))
			st.add_vertex(place(land.wide * at.x, land.tall * at.y))
	for j in rows - 1:
		for i in cols - 1:
			var a := j * cols + i
			for k in [a, a + 1, a + cols, a + 1, a + cols + 1, a + cols]:
				st.add_index(k)
	st.generate_normals()
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = GROUND
	for q in [["ground", from + "ground.jpg"], ["water", from + "water.png"]]:
		var im := Image.load_from_file(q[1])
		im.generate_mipmaps()
		m.set_shader_parameter(q[0], ImageTexture.create_from_image(im))
	m.set_shader_parameter("grass", load("res://slice/assets/env/leafy_grass/leafy_grass_diff_1k.jpg"))
	var f := FastNoiseLite.new()
	f.frequency = 0.012
	f.fractal_octaves = 4
	m.set_shader_parameter("noise", ImageTexture.create_from_image(f.get_seamless_image(512, 512)))
	var g := MeshInstance3D.new()
	g.mesh = st.commit()
	g.material_override = m
	view.add_child(g)


func _things(view: Node, seen: Rect2) -> void:
	var sorts := {}
	var all: Array = land.things.duplicate()
	for t in land.things: # high ground at the lower edge shows what lies beyond it
		if t[2] > land.tall - 300.0 and (t[0].begins_with("k_") or t[0].begins_with("boulder")):
			all.append([t[0], t[1], 2.0 * land.tall - t[2], t[3], t[4]])
	for t in all:
		if seen.has_point(Vector2(t[1], t[2])):
			sorts.get_or_add("%s %d %d" % [t[0], int(t[1] / 320.0), int(t[2] / 320.0)], []).append(t) # in patches, so that only what is seen is drawn
	var stone := ShaderMaterial.new()
	stone.shader = Shader.new()
	stone.shader.code = STONE
	var rock := load("res://slice/assets/env/granite/rock_boulder_dry_diff_1k.jpg")
	stone.set_shader_parameter("rock", rock)
	var granite := StandardMaterial3D.new()
	granite.albedo_texture = rock
	granite.albedo_color = Color(0.58, 0.52, 0.46)
	granite.uv1_triplanar = true
	granite.roughness = 0.95
	var models := {}
	for key: String in sorts:
		var n := key.get_slice(" ", 0)
		var parts: Array = models[n][0] if models.has(n) else [] ## [mesh, transform, material]
		var box: AABB = models[n][1] if models.has(n) else AABB()
		if models.has(n):
			pass
		elif n.begins_with("boulder"):
			var b := load("res://slice/assets/env/granite/%s.res" % n) as Mesh
			parts.append([b, Transform3D(), granite])
			box = b.get_aabb()
		else:
			var tree := n.begins_with("k_")
			var m: Node3D = (load("res://slice/assets/%s%s.glb" % ["env/kish/" if tree else "build/", n]) as PackedScene).instantiate()
			for p: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
				var xf := p.transform
				var up := p.get_parent()
				while up != null and up is Node3D:
					xf = (up as Node3D).transform * xf
					up = up.get_parent()
				var was := p.get_active_material(0) as BaseMaterial3D
				if n in WHITE and was and was.albedo_texture: # photographed in hard light
					was.albedo_color = Color(0.55, 0.50, 0.44)
				parts.append([p.mesh, xf, stone if not tree and (was == null or was.albedo_texture == null) else null])
				var a := xf * p.mesh.get_aabb()
				box = a if box.size == Vector3.ZERO else box.merge(a)
			m.free()
		models[n] = [parts, box]
		var wide := maxf(box.size.x, box.size.z)
		for part in parts:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = part[0]
			mm.instance_count = sorts[key].size()
			for i in sorts[key].size():
				var t: Array = sorts[key][i]
				var s: float = t[3] * DOT / wide
				var b := Basis(Vector3.UP, t[4]).scaled(Vector3(s, s, s))
				var foot := place(t[1], t[2]) - Vector3(0, 0.12 * t[3] * DOT if n.begins_with("boulder") else 0.02 * t[3] * DOT, 0)
				mm.set_instance_transform(i, Transform3D(b, foot - b * Vector3(box.get_center().x, box.position.y, box.get_center().z)) * part[1])
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.lod_bias = (0.02 if not fine else 0.2) if n in ["k_banyan", "k_mango", "k_peepal"] else 1.0 # thousands of them, each a thumb high
			if part[2]:
				mi.material_override = part[2]
			view.add_child(mi)
