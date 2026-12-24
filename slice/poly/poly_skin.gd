class_name PolySkin
extends RefCounted
## The "polygonal skin": gives whatever already stands in a level the look of
## folded paper planes. Nothing is remade by hand. Every mesh is cut down to a few
## hundred flat faces, each face takes one colour from the picture that was on it,
## and the bump pictures are left out. Bones, wind, moods and rain go on working,
## because the materials keep their own shaders with only the fine grain taken out.
##   PolySkin.dress(level)      everything under a node
## Trial only: started with  -- --poly , never by the game itself.

const BLUR := 5.0 ## which small copy of a tiling picture gives a face its colour

static var report := {} ## kind -> [meshes, triangles before, triangles after, ms]
static var _meshes := {}
static var _mats := {}
static var _shaders := {}
static var _small := {}


## "full": everything, with round crowns and a soft ground.
## "mixed": people, animals, movable things, buildings and the far country only.
static var mode := "full"
const CROWNS := ["k_banyan", "k_banyan_old", "k_peepal", "k_mango", "island_tree", "k_bush", "k_ixora", "shrub_04"] ## leaves grow in round heads


static func dress(root: Node) -> void:
	for n in _all(root):
		if n.is_queued_for_deletion():
			continue
		if n is SliceFar and mode == "full":
			far(n)
		elif n is SliceVanara:
			person(n)
		elif n is SliceWildlife and n.kind == "peacock": # his train is a lace of feathers: planes would tear it
			for m in _all(n):
				m.set_meta("dressed", true)
	for n in _all(root):
		if n.has_meta("dressed") or n.is_queued_for_deletion():
			continue
		if n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh:
			if mode == "mixed" or n.material_override and _skip(n.material_override):
				continue
			var mm: MultiMesh = n.multimesh
			mm.mesh = mesh_of(mm.mesh, str(n.get_meta("plant", "far")), n.material_override)
			if n.material_override:
				n.material_override = material_of(n.material_override)
		elif n is MeshInstance3D and n.mesh and not (mode == "mixed" and _nature(n)):
			dress_one(n)


## What the mixed look leaves as it is: ground, plants, water, great rocks.
static func _nature(n: MeshInstance3D) -> bool:
	var m := n.get_active_material(0) if n.mesh.get_surface_count() else null
	if m is ShaderMaterial and m.shader.resource_path.get_file() in ["foliage.gdshader", "granite.gdshader", "grass.gdshader"]:
		return true
	return n.get_parent() is SliceLevel and not n.skin or n.get_parent() is SlicePond


## Fur is many thin layers of dots: a figure of flat planes has none.
static func person(p: SliceVanara) -> void:
	if PolyAngada.friend(p):
		for m in p.meshes:
			m.visible = false
			m.set_meta("dressed", true)
	for f in p._furs:
		if f.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			f.visible = false


# --- the far country ----------------------------------------------------------------------

static func far(f: SliceFar) -> void:
	var trees := {}
	for n in f.get_children():
		if n is MultiMeshInstance3D and n.multimesh.mesh == SliceFar._card:
			_gather(n, trees)
			n.queue_free()
		elif n is MultiMeshInstance3D:
			n.multimesh.mesh = _facets(n.multimesh.mesh, 90)
			n.set_meta("dressed", true)
		elif n is MeshInstance3D: # the ground: its own twelve-metre squares, flat
			n.mesh = _facets(n.mesh, 0)
			n.set_meta("dressed", true)
	_forest(f, f.lv, trees, 0.0)
	var near := {} # the land's own trees, from sixty metres on
	for n in f.lv.get_children():
		if n is MultiMeshInstance3D and n.multimesh.mesh == SliceFar._card:
			_gather(n, near)
			n.queue_free()
	_forest(f.lv, f.lv, near, SliceFar.NEAR)


static func _gather(n: MultiMeshInstance3D, out: Dictionary) -> void:
	for i in n.multimesh.instance_count:
		var c := n.multimesh.get_instance_custom_data(i)
		var kind: String = SliceFar.TREES[int(c.r + 0.5) + int(c.g + 0.5) * 5]
		var xf := n.multimesh.get_instance_transform(i)
		var cell := Vector2i((Vector2(xf.origin.x, xf.origin.z) / (150.0 if n.visibility_range_begin == 0.0 else 24.0)).floor())
		out.get_or_add([kind, cell], []).append(Transform3D(Basis(Vector3.UP, c.a * TAU).scaled(Vector3.ONE * xf.basis.x.length() / SliceFar.WIDE[kind]), xf.origin))


static func _forest(to: Node, lv: SliceLevel, trees: Dictionary, begin: float) -> void:
	for k in trees:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _far_tree(lv, k[0])
		mm.instance_count = trees[k].size()
		for i in trees[k].size():
			mm.set_instance_transform(i, trees[k][i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_begin = begin
		mi.visibility_range_begin_margin = 4.0 if begin > 0.0 else 0.0
		mi.set_meta("dressed", true)
		to.add_child(mi)


static var _far := {}


## A tree one metre tall in some eighty planes that carry their own colours.
static func _far_tree(lv: SliceLevel, kind: String) -> ArrayMesh:
	if _far.has(kind):
		return _far[kind]
	lv._mm_load(kind)
	var e: Dictionary = lv._mm[kind][0]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for part in e.parts:
		var xf: Transform3D = Transform3D(Basis().scaled(Vector3.ONE / e.h), Vector3.ZERO) * part[1]
		for s in part[0].get_surface_count():
			var a: Array = part[0].surface_get_arrays(s)
			var m: Material = part[0].surface_get_material(s)
			var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(a[Mesh.ARRAY_VERTEX].size()))
			var leafy := _cut(m)
			var o: Array
			if leafy:
				o = _heads(a, ix, 9, 0) if kind in CROWNS else _leaves(a, ix, 26)
			else:
				o = _trunk(a)
			if o.is_empty():
				continue
			var t: Texture2D = m.albedo_texture if m is BaseMaterial3D else m.get_shader_parameter("albedo_tex")
			var tint: Color = m.albedo_color if m is BaseMaterial3D else Color.WHITE
			var img := small(t, leafy).get_image() if t else null
			var pos: PackedVector3Array = o[0][Mesh.ARRAY_VERTEX]
			for i in range(0, pos.size(), 3):
				var c := Color(0.2, 0.3, 0.08) if leafy else Color(0.24, 0.17, 0.11)
				if img:
					var uv: Vector2 = o[0][Mesh.ARRAY_TEX_UV][i]
					c = img.get_pixel(int(fposmod(uv.x, 1.0) * (img.get_width() - 1)), int(fposmod(uv.y, 1.0) * (img.get_height() - 1))) * tint
				var luck := fposmod(sin(float(i) * 12.9) * 437.5, 1.0)
				c = c.srgb_to_linear()
				if leafy: # the same fresh greens as near by
					var g := maxf(c.r * 0.3 + c.g * 0.6 + c.b * 0.1, 0.075)
					c = c.lerp(Color(0.62 * g, 1.32 * g, 0.16 * g), 0.55)
				c *= lerpf(0.9, 1.1, luck)
				c.a = 1.0
				var nn: Vector3 = (xf.basis * o[0][Mesh.ARRAY_NORMAL][i]).normalized()
				for k in 3:
					st.set_color(c)
					st.set_normal(nn)
					st.add_vertex(xf * pos[i + k])
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.9
	mat.metallic_specular = 0.2
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(mat)
	_far[kind] = st.commit()
	print("far ", kind, " ", _far[kind].surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() / 3)
	return _far[kind]


## The wood of a far tree: one stem of five sides, as thick as the real one is low down.
static func _trunk(a: Array) -> Array:
	var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var top := 0.0
	for v in vs:
		top = maxf(top, v.y)
	var foot := Vector3.ZERO
	var n := 0
	for v in vs:
		if v.y > top * 0.05 and v.y < top * 0.2:
			foot += v
			n += 1
	if n == 0:
		return []
	foot /= n
	var wide := 0.0
	for v in vs:
		if v.y > top * 0.05 and v.y < top * 0.2:
			wide += Vector2(v.x - foot.x, v.z - foot.z).length() / n
	var pts := PackedVector3Array()
	var tris := PackedInt32Array()
	for ring in 3:
		for k in 5:
			var t := TAU * k / 5.0
			var w: float = clampf(wide, top * 0.008, top * 0.06) * [1.5, 0.85, 0.6][ring]
			pts.append(Vector3(foot.x + cos(t) * w, top * [0.0, 0.2, 0.72][ring], foot.z + sin(t) * w))
			if ring < 2:
				var p := ring * 5 + k
				var q := ring * 5 + (k + 1) % 5
				tris.append_array([p, p + 5, q, q, p + 5, q + 5])
	var src := PackedInt32Array()
	src.resize(15)
	return _flat(a, pts, src, tris)


static func _facets(mesh: Mesh, want: int) -> Mesh:
	if _meshes.has(mesh):
		return _meshes[mesh]
	var out := ArrayMesh.new()
	for s in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(s)
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var r := _planes(a, ix, "as it is" if want == 0 else "far")
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r[0], [], {}, r[1])
		out.surface_set_material(s, mesh.surface_get_material(s))
	_meshes[mesh] = out
	return out


static func _cut(m: Material) -> bool:
	return m is ShaderMaterial and float(m.get_shader_parameter("cut") if m.get_shader_parameter("cut") != null else 0.0) > 0.0 or m is BaseMaterial3D and m.transparency in [BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR, BaseMaterial3D.TRANSPARENCY_ALPHA_HASH, BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS]


static func _all(n: Node, out: Array[Node] = []) -> Array[Node]:
	out.append(n)
	for c in n.get_children():
		_all(c, out)
	return out


static func dress_one(n: MeshInstance3D) -> void:
	if n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY or n.mesh is QuadMesh or n.mesh is PlaneMesh:
		return
	var mats: Array[Material] = []
	for s in n.mesh.get_surface_count():
		mats.append(n.get_active_material(s))
	if mats.any(func(m): return _skip(m)):
		return
	var ground: bool = n.mesh.get_surface_count() == 1 and n.get_parent() is SliceLevel and mats[0] is ShaderMaterial and mats[0].shader.resource_path == ""
	if ground: # stays curved: only its grain goes
		n.material_override = material_of(mats[0])
		(n.material_override as ShaderMaterial).shader = soft_ground(mats[0].shader)
		return
	var kind := "body" if n.skin else "thing"
	var over := n.material_override
	n.mesh = mesh_of(n.mesh, kind, null, mats)
	if over:
		n.material_override = material_of(over)
	else:
		for s in n.mesh.get_surface_count():
			if n.get_surface_override_material(s):
				n.set_surface_override_material(s, material_of(mats[s]))


## Glows, smoke, water and see-through things stay as they are.
static func _skip(m: Material) -> bool:
	if m == null:
		return false
	if m is BaseMaterial3D:
		return m.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED or m.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA or m.blend_mode != BaseMaterial3D.BLEND_MODE_MIX or m.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED
	if m is ShaderMaterial:
		var code: String = m.shader.code
		return "ALPHA =" in code or "unshaded" in code or "POSITION =" in code or "skip_vertex_transform" in code
	return false


# --- materials --------------------------------------------------------------------------

static func material_of(m: Material) -> Material:
	if m == null:
		return null
	if _mats.has(m):
		return _mats[m]
	var out: Material
	if m is BaseMaterial3D:
		var b: BaseMaterial3D = m.duplicate()
		b.normal_enabled = false
		b.heightmap_enabled = false
		b.detail_enabled = false
		b.ao_enabled = false
		b.roughness_texture = null
		b.metallic_texture = null
		if m.metallic_texture:
			b.metallic = 0.0
		b.roughness = clampf(m.roughness, 0.55, 0.9)
		b.uv1_triplanar = false
		b.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
		b.cull_mode = BaseMaterial3D.CULL_DISABLED
		if m.albedo_texture:
			b.albedo_texture = small(m.albedo_texture, m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED)
		out = b
	elif m is ShaderMaterial:
		var s: ShaderMaterial = m.duplicate()
		s.shader = shader_of(m.shader)
		var leafy: bool = float(m.get_shader_parameter("cut") if m.get_shader_parameter("cut") != null else 0.0) > 0.0
		var t: Variant = m.get_shader_parameter("albedo_tex")
		if t is Texture2D:
			s.set_shader_parameter("albedo_tex", small(t, leafy))
		if m.get_shader_parameter("moss") != null: # clean, sunlit stone, with a little moss
			s.set_shader_parameter("age", 0.35)
			s.set_shader_parameter("tint", Vector3(1.32, 1.2, 1.02))
		s.next_pass = m.next_pass
		out = s
	else:
		out = m
	_mats[m] = out
	_mats[out] = out
	return out


## The same shader without its fine grain: no bumps, pictures read from their small
## copies, and one place on the picture for a whole face.
static func shader_of(sh: Shader) -> Shader:
	if _shaders.has(sh):
		return _shaders[sh]
	var code := sh.code
	var inc := RegEx.create_from_string("#include \"([^\"]+)\"")
	for i in 3:
		var hit := inc.search(code)
		if hit == null:
			break
		code = code.replace(hit.get_string(0), (load(hit.get_string(1)) as ShaderInclude).code)
	var bumps := RegEx.create_from_string("\\n[^\\n;]*\\bNORMAL_MAP(_DEPTH)?\\s*=[^;]*;")
	code = bumps.sub(code, "\n", true)
	if "uniform float folds" in code: # leaves: lit as one soft crown, each a little lighter or darker
		code = code.replace("void vertex() {", "uniform float round_ = 0.0; // a crown of round heads, not single leaves\nvoid vertex() {")
		# a round head folds away whole too, as soon as its edge comes before him; CUSTOM0.w is its size
		code = code.replace("CUSTOM0.w * 0.8;", """CUSTOM0.w * 0.8;
		if (round_ > 0.5) {
			float wide = CUSTOM0.w * length(MODEL_MATRIX[0].xyz);
			off = 1.15 + 1.6 * max(length(mid - eye - dir * along) - wide * 0.85, 0.0) / hero_room;
			along -= wide * 0.5;
		}""")
		code = code.replace("void fragment() {", """void fragment() {
	if (cut > 0.0) {
		vec3 up_ = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
		NORMAL = round_ > 0.5 ? (FRONT_FACING ? NORMAL : -NORMAL) : normalize((dot(NORMAL, up_) < 0.0 ? -NORMAL : NORMAL) + up_ * 0.35);
	}""")
		var last := code.rfind("}")
		code = code.substr(0, last) + """	if (cut > 0.0) {
		float luck = fract(sin(dot(floor(wp * 9.0), vec3(12.9, 78.2, 37.7))) * 437.5);
		ALBEDO *= round_ > 0.5 ? mix(0.92, 1.08, luck) : mix(0.72, 1.22, luck);
		// fresh, clean greens, each kind of tree still its own
		float light = max(dot(ALBEDO, vec3(0.3, 0.6, 0.1)), 0.075);
		ALBEDO = mix(ALBEDO, vec3(0.62, 1.32, 0.16) * light, 0.55 * (1.0 - sick));
		if (round_ > 0.5) { BACKLIGHT = ALBEDO * 0.45; EMISSION += ALBEDO * 0.07; }
	} else {
		ALBEDO = mix(ALBEDO, vec3(1.25, 0.86, 0.60) * max(dot(ALBEDO, vec3(0.33)), 0.045), 0.6) * 1.35; // warm bark
	}
}""" + code.substr(last + 1)
	code = _coarse(code)
	# where a face reads its painted-on colour: its own middle
	if "varying vec3 wp;" in code:
		var mid := "(MODEL_MATRIX * vec4(CUSTOM1.xyz, 1.0)).xyz;"
		code = code.replace("wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;", "wp = " + mid)
		code = code.replace("wp = VERTEX;", "wp = CUSTOM1.xyz;")
	var out := Shader.new()
	out.code = code
	_shaders[sh] = out
	_shaders[out] = out
	return out


static func soft_ground(sh: Shader) -> Shader:
	var out := Shader.new()
	out.code = shader_of(sh).code.replace("wp = CUSTOM1.xyz;", "wp = VERTEX;").replace("wp = (MODEL_MATRIX * vec4(CUSTOM1.xyz, 1.0)).xyz;", "wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;")
	return out


static func _coarse(code: String) -> String:
	var out := ""
	var at := 0
	while true:
		var i := code.find("texture(", at)
		if i < 0:
			break
		if i > 0 and (code[i - 1].is_valid_identifier() or code[i - 1] == "_"):
			out += code.substr(at, i + 8 - at)
			at = i + 8
			continue
		var depth := 1
		var commas := 0
		var j := i + 8
		while depth > 0:
			var c := code[j]
			depth += 1 if c == "(" else -1 if c == ")" else 0
			if c == "," and depth == 1:
				commas += 1
			j += 1
		var inside := _coarse(code.substr(i + 8, j - i - 9))
		var name := inside.get_slice(",", 0).strip_edges()
		var lod := 0.0 if name in ["albedo_tex", "mask", "patches", "noise_tex", "noise", "glow_tex", "mr_tex", "ao_tex"] else BLUR
		if commas > 1:
			inside = inside.substr(0, inside.rfind(","))
		out += code.substr(at, i - at) + "textureLod(" + inside + ", %.1f)" % lod
		at = j
	return out + code.substr(at)


## A picture small enough that one dot of it is the colour of a whole patch.
## For leaves the see-through parts are filled with the colour of the leaf.
static func small(t: Texture2D, leafy := false) -> Texture2D:
	if _small.has(t):
		return _small[t]
	var img := t.get_image()
	if img == null:
		return t
	img = img.duplicate()
	if img.is_compressed():
		img.decompress()
	img.clear_mipmaps()
	img.convert(Image.FORMAT_RGBA8)
	var side := 48.0 if leafy else 96.0
	if leafy: # only what is leaf may colour the leaf
		img.premultiply_alpha()
	var k := minf(side / maxf(img.get_width(), img.get_height()), 1.0)
	while maxi(img.get_width(), img.get_height()) > side * 2.0:
		img.resize(maxi(img.get_width() / 2, 1), maxi(img.get_height() / 2, 1), Image.INTERPOLATE_BILINEAR)
	k = minf(side / maxf(img.get_width(), img.get_height()), 1.0)
	img.resize(maxi(int(img.get_width() * k), 1), maxi(int(img.get_height() * k), 1), Image.INTERPOLATE_BILINEAR)
	if leafy:
		var sum := Color(0, 0, 0, 0)
		for x in img.get_width():
			for y in img.get_height():
				sum += img.get_pixel(x, y)
		var mean := Color(sum.r / sum.a, sum.g / sum.a, sum.b / sum.a) if sum.a > 0.0 else Color(0.3, 0.4, 0.15)
		for x in img.get_width():
			for y in img.get_height():
				var c := img.get_pixel(x, y)
				var own := Color(c.r / c.a, c.g / c.a, c.b / c.a) if c.a > 0.3 else mean
				img.set_pixel(x, y, own.lerp(mean, 0.4))
	var out := ImageTexture.create_from_image(img)
	_small[t] = out
	_small[out] = out
	return out



# --- meshes -----------------------------------------------------------------------------

static func mesh_of(mesh: Mesh, kind: String, over: Material = null, mats: Array[Material] = []) -> Mesh:
	if _meshes.has(mesh):
		return _meshes[mesh]
	var own := mesh.surface_get_material(0) if mesh.get_surface_count() > 0 else null
	if own is ShaderMaterial and own.shader.resource_path.ends_with("grass.gdshader"):
		var shades: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		_meshes[mesh] = mesh if Array(shades).any(func(c): return c.b > 0.5) else _tuft(own)
		return _meshes[mesh]
	if mesh is ImmediateMesh or mesh.get_surface_count() == 0 or mesh is ArrayMesh and range(mesh.get_surface_count()).any(func(s): return mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES):
		return mesh # lines and trails
	var t0 := Time.get_ticks_msec()
	var out := ArrayMesh.new()
	var before := 0
	var after := 0
	for s in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(s)
		var m: Material = over if over else mats[s] if s < mats.size() else mesh.surface_get_material(s)
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(a[Mesh.ARRAY_VERTEX].size()))
		before += ix.size() / 3
		if kind in CROWNS and m is ShaderMaterial and float(m.get_shader_parameter("folds") if m.get_shader_parameter("folds") else 0.0) > 1.5:
			continue # twigs: the round heads stand for them, and few planes would make splinters of them
		var r: Array = (_heads(a, ix, 72 if diag(a) > 5.0 else 9, 1) if kind in CROWNS else _leaves(a, ix)) if _cut(m) else _planes(a, ix, kind)
		if r.is_empty():
			continue
		if kind in CROWNS and _cut(m):
			for mat in [material_of(m), material_of(mesh.surface_get_material(s) if mesh.surface_get_material(s) else m)]:
				if mat is ShaderMaterial:
					mat.set_shader_parameter("round_", 1.0)
		after += r[0][Mesh.ARRAY_VERTEX].size() / 3
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r[0], [], {}, r[1])
		out.surface_set_material(out.get_surface_count() - 1, material_of(mesh.surface_get_material(s) if mesh.surface_get_material(s) else m))
	var e: Array = report.get_or_add(kind, [0, 0, 0, 0])
	e[0] += 1
	e[1] += before
	e[2] += after
	e[3] += Time.get_ticks_msec() - t0
	_meshes[mesh] = out
	_meshes[out] = out
	return out


## A tuft of five broad blades in place of nine thin ones.
static func _tuft(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b in 5:
		var a := TAU * b / 5.0 + 0.4 * sin(b * 5.0)
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-out.z, 0, out.x) * 0.085
		var tall := 0.62 + 0.3 * absf(sin(b * 2.3))
		var pts := [out * 0.05 - side, out * 0.05 + side, out * (0.26 + 0.1 * sin(b)) + Vector3(0, tall, 0)]
		for k in 3:
			st.set_color(Color(fposmod(b * 0.618, 1.0), 0, 0))
			st.set_normal(out)
			st.set_uv(Vector2(b / 5.0, [0.35, 0.35, 0.95][k]))
			st.add_vertex(pts[k])
	st.set_material(mat)
	return st.commit()


## How long the side of a plane is, as a part of the whole thing.
static func _grain(kind: String) -> float:
	return {"body": 0.020, "ground": 0.0, "thing": 0.050}.get(kind, 0.075)


static func _planes(a: Array, ix: PackedInt32Array, kind: String) -> Array:
	var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var weld := PackedInt32Array()
	weld.resize(vs.size())
	var pts := PackedVector3Array()
	var first := PackedInt32Array()
	var seen := {}
	var lo := vs[0]
	var hi := vs[0]
	for v in vs:
		lo = lo.min(v)
		hi = hi.max(v)
	var diag := (hi - lo).length()
	var q := maxf(diag * 0.0004, 0.00001)
	for i in vs.size():
		var key := Vector3i((vs[i] / q).round())
		if not seen.has(key):
			seen[key] = pts.size()
			pts.append(vs[i])
			first.append(i)
		weld[i] = seen[key]
	var tris := PackedInt32Array()
	var area := 0.0
	for i in range(0, ix.size(), 3):
		var x := weld[ix[i]]
		var y := weld[ix[i + 1]]
		var z := weld[ix[i + 2]]
		if x != y and y != z and x != z:
			tris.append_array([x, y, z])
			area += (pts[y] - pts[x]).cross(pts[z] - pts[x]).length() * 0.5
	if tris.is_empty():
		return []
	if kind == "as it is":
		pass
	else:
		var plant := not kind in ["body", "thing", "far", "rock_moss_set_01"] # wood: thin branches must stay branches
		var big := kind == "thing" and diag > 4.0 # a building keeps its steps and mouldings
		var side := (0.016 if big else 0.022 if plant else _grain(kind)) * diag
		var want := int(clampf(area / (0.43 * side * side), 24, 6000)) * 3
		if tris.size() > want:
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for p in pts:
				st.add_vertex(p)
			for i in tris:
				st.add_index(i)
			var fewer := st.generate_lod(0.006 if big else 0.018 if kind == "body" else 0.005 if plant else 0.06, want)
			if fewer.size() >= 12:
				tris = fewer
	if kind in ["k_banyan", "k_banyan_old"]:
		_hang_roots(pts, first, tris, lo, hi)
	return _flat(a, pts, first, tris)


## The banyan's hanging roots: thin five-sided stems from the boughs, some down to the ground.
static func _hang_roots(pts: PackedVector3Array, first: PackedInt32Array, tris: PackedInt32Array, lo: Vector3, hi: Vector3) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = pts.size()
	var tall := hi.y - lo.y
	var boughs := []
	for i in pts.size():
		var off := Vector2(pts[i].x - (lo.x + hi.x) * 0.5, pts[i].z - (lo.z + hi.z) * 0.5).length()
		if pts[i].y > lo.y + tall * 0.34 and pts[i].y < lo.y + tall * 0.7 and off > tall * 0.15:
			boughs.append(i)
	if boughs.is_empty():
		return
	for n in 16:
		var i: int = boughs[rng.randi() % boughs.size()]
		var top := pts[i]
		var down := lo.y - 0.2 if n % 3 == 0 else lerpf(lo.y, top.y, rng.randf_range(0.25, 0.6))
		var w := rng.randf_range(0.004, 0.008) * tall * (1.5 if n % 3 == 0 else 1.0)
		var lean := Vector3(rng.randf_range(-0.3, 0.3), 0, rng.randf_range(-0.3, 0.3))
		var b := pts.size()
		for ring in 4:
			var t := ring / 3.0
			var c := top.lerp(Vector3(top.x, down, top.z) + lean, t) + Vector3(rng.randf_range(-0.07, 0.07), 0, rng.randf_range(-0.07, 0.07)) * (1.0 if ring in [1, 2] else 0.0)
			var thick: float = w * ([1.3, 0.8, 0.85, 1.7][ring] if n % 3 == 0 else [1.2, 0.9, 0.7, 0.15][ring])
			for k in 5:
				var u := TAU * k / 5.0
				pts.append(c + Vector3(cos(u) * thick, 0, sin(u) * thick))
				first.append(first[i])
				if ring < 3:
					var p := b + ring * 5 + k
					var q := b + ring * 5 + (k + 1) % 5
					tris.append_array([p, q, p + 5, q, q + 5, p + 5])


## Every face gets corners of its own, one direction and one place on the picture.
static func _flat(a: Array, pts: PackedVector3Array, first: PackedInt32Array, tris: PackedInt32Array) -> Array:
	var n := tris.size()
	var pos := PackedVector3Array()
	var nor := PackedVector3Array()
	var mid := PackedFloat32Array()
	pos.resize(n)
	nor.resize(n)
	mid.resize(n * 4)
	var src := PackedInt32Array()
	src.resize(n)
	var old: Variant = a[Mesh.ARRAY_NORMAL]
	for i in range(0, n, 3):
		var p := pts[tris[i]]
		var q := pts[tris[i + 1]]
		var r := pts[tris[i + 2]]
		var d := (r - p).cross(q - p).normalized()
		if old != null and old.size() > 0 and d.dot(old[first[tris[i]]] + old[first[tris[i + 1]]] + old[first[tris[i + 2]]]) < 0.0 and false:
			d = -d
		var c := (p + q + r) / 3.0
		for k in 3:
			pos[i + k] = pts[tris[i + k]]
			nor[i + k] = d
			src[i + k] = first[tris[i + k]]
			mid[(i + k) * 4] = c.x
			mid[(i + k) * 4 + 1] = c.y
			mid[(i + k) * 4 + 2] = c.z
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = pos
	o[Mesh.ARRAY_NORMAL] = nor
	var flags := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
	o[Mesh.ARRAY_CUSTOM1] = mid
	for w in [Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_COLOR]:
		if a[w] != null and a[w].size() > 0:
			var list: Variant = a[w].duplicate()
			list.resize(n)
			for i in n: # the whole face reads at one corner
				list[i] = a[w][src[i - i % 3]] if w != Mesh.ARRAY_COLOR else (a[w][src[i - i % 3]] + a[w][src[i - i % 3 + 1]] + a[w][src[i - i % 3 + 2]]) / 3.0
			o[w] = list
	if a[Mesh.ARRAY_BONES] != null and a[Mesh.ARRAY_BONES].size() > 0:
		var per: int = a[Mesh.ARRAY_BONES].size() / a[Mesh.ARRAY_VERTEX].size()
		var bones := PackedInt32Array()
		var weights := PackedFloat32Array()
		bones.resize(n * per)
		weights.resize(n * per)
		for i in n:
			for k in per:
				bones[i * per + k] = a[Mesh.ARRAY_BONES][src[i] * per + k]
				weights[i * per + k] = a[Mesh.ARRAY_WEIGHTS][src[i] * per + k]
		o[Mesh.ARRAY_BONES] = bones
		o[Mesh.ARRAY_WEIGHTS] = weights
		if per == 8:
			flags |= Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
	if a[Mesh.ARRAY_CUSTOM0] is PackedFloat32Array and a[Mesh.ARRAY_CUSTOM0].size() == a[Mesh.ARRAY_VERTEX].size() * 4:
		var leaf := PackedFloat32Array()
		leaf.resize(n * 4)
		for i in n:
			for k in 4:
				leaf[i * 4 + k] = a[Mesh.ARRAY_CUSTOM0][src[i] * 4 + k]
		o[Mesh.ARRAY_CUSTOM0] = leaf
		flags |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	return [o, flags]


## A leaf is a picture on a card, cut out along its edge. In its place: a pointed
## leaf of a few flat planes, as long and as wide as the card, folded at its rib.
static func _leaves(a: Array, ix: PackedInt32Array, most := 1100) -> Array:
	var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var root := PackedInt32Array(range(vs.size()))
	for i in range(0, ix.size(), 3):
		var x := ix[i]
		while root[x] != x:
			root[x] = root[root[x]]
			x = root[x]
		for k in [1, 2]:
			var y := ix[i + k]
			while root[y] != y:
				root[y] = root[root[y]]
				y = root[y]
			root[y] = x
	var cards := {}
	for i in vs.size():
		var x := i
		while root[x] != x:
			x = root[x]
		cards.get_or_add(x, PackedInt32Array()).append(i)
	var pts := PackedVector3Array()
	var from := PackedInt32Array()
	var tris := PackedInt32Array()
	var keys := cards.keys()
	var every := maxi(1, ceili(float(keys.size()) / most)) # a full crown needs no more leaves than this
	var grow := pow(every, 0.30) if most > 100 else pow(every, 0.42)
	for ci in range(0, keys.size(), every):
		var card: PackedInt32Array = cards[keys[ci]]
		if card.size() < 3:
			continue
		var c := Vector3.ZERO
		for i in card:
			c += vs[i]
		c /= card.size()
		var e := card[0]
		for i in card:
			if vs[i].distance_squared_to(c) > vs[e].distance_squared_to(c):
				e = i
		var f := e
		for i in card:
			if vs[i].distance_squared_to(vs[e]) > vs[f].distance_squared_to(vs[e]):
				f = i
		var along := vs[f] - vs[e]
		var length := along.length()
		if length < 0.0001:
			continue
		along /= length
		var side := Vector3.ZERO
		for i in card:
			var d := vs[i] - c
			d -= along * d.dot(along)
			if d.length_squared() > side.length_squared():
				side = d
		var wide := side.length()
		if wide < 0.0001:
			continue
		side /= wide
		var up := along.cross(side)
		var steps := clampi(card.size() / 8, 1, 4)
		var rib := [vs[e]]
		var half := [0.0]
		for k in steps:
			var lo := float(k + 1) / (steps + 1) - 0.5 / (steps + 1)
			var sum := Vector3.ZERO
			var count := 0
			for i in card:
				var t := (vs[i] - vs[e]).dot(along) / length
				if t >= lo and t <= lo + 1.0 / (steps + 1):
					sum += vs[i]
					count += 1
			var p: Vector3 = vs[e].lerp(vs[f], float(k + 1) / (steps + 1))
			if count > 1:
				var off := sum / count - p
				p += off - along * off.dot(along)
			rib.append(p)
			half.append(wide * 0.55 * sin(PI * pow(float(k + 1) / (steps + 1), 0.8)))
		rib.append(vs[f])
		half.append(0.0)
		var b := pts.size()
		for k in rib.size():
			var p: Vector3 = c + (rib[k] - c) * grow
			var h: float = half[k] * grow
			pts.append(p + up * h * 0.22)
			pts.append(p + side * h)
			pts.append(p - side * h)
			for z in 3:
				from.append(card[(k * 7 + z) % card.size()])
		for k in rib.size() - 1:
			var j := b + k * 3
			if k == 0:
				tris.append_array([j, j + 4, j + 3, j, j + 3, j + 5])
			elif k == rib.size() - 2:
				tris.append_array([j, j + 1, j + 3, j, j + 3, j + 2])
			else:
				tris.append_array([j, j + 1, j + 4, j, j + 4, j + 3, j, j + 3, j + 5, j, j + 5, j + 2])
	if tris.is_empty():
		return []
	return _flat(a, pts, from, tris)


static func diag(a: Array) -> float:
	var b := AABB(a[Mesh.ARRAY_VERTEX][0], Vector3.ZERO)
	for v in a[Mesh.ARRAY_VERTEX]:
		b = b.expand(v)
	return b.size.length()


## A crown is not a thousand loose leaves but a few round heads of them, each a
## ball of flat planes: no spikes, no ragged edge.
static func _heads(a: Array, ix: PackedInt32Array, many: int, fine: int) -> Array:
	var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var from := PackedInt32Array() # a sample of the leaves is enough to find the heads
	var every := maxi(1, vs.size() / 2400)
	for i in range(0, vs.size(), every):
		from.append(i)
	many = mini(many, maxi(1, from.size() / 12))
	var mid := PackedVector3Array([vs[from[0]]]) # spread out: always the leaf farthest from all so far
	var off := PackedFloat32Array()
	off.resize(from.size())
	off.fill(1e9)
	while mid.size() < many:
		var best := 0
		for j in from.size():
			off[j] = minf(off[j], vs[from[j]].distance_squared_to(mid[-1]))
			if off[j] > off[best]:
				best = j
		mid.append(vs[from[best]])
	var mine := PackedInt32Array()
	mine.resize(from.size())
	for turn in 5:
		var sum := PackedVector3Array()
		var count := PackedInt32Array()
		sum.resize(many)
		count.resize(many)
		for j in from.size():
			var b := 0
			for k in many:
				if vs[from[j]].distance_squared_to(mid[k]) < vs[from[j]].distance_squared_to(mid[b]):
					b = k
			mine[j] = b
			sum[b] += vs[from[j]]
			count[b] += 1
		for k in many:
			if count[k]:
				mid[k] = sum[k] / count[k]
	var ball := _ball(fine)
	var pts := PackedVector3Array()
	var src := PackedInt32Array()
	var tris := PackedInt32Array()
	var whole := [] ## of each head: its middle and its size
	for k in many:
		var spread := Vector3.ZERO
		var n := 0
		var core := -1
		for j in from.size():
			if mine[j] == k:
				var d := (vs[from[j]] - mid[k]).abs()
				spread += d * d
				n += 1
				if core < 0 or vs[from[j]].distance_squared_to(mid[k]) < vs[core].distance_squared_to(mid[k]):
					core = from[j]
		if n < 4:
			continue
		var size := Vector3(sqrt(spread.x / n), sqrt(spread.y / n), sqrt(spread.z / n))
		var even := (size.x + size.y + size.z) / 3.0
		size = size.lerp(Vector3.ONE * even, 0.55) * 2.15
		whole.append(Vector4(mid[k].x, mid[k].y, mid[k].z, maxf(size.x, size.z)))
		var base := pts.size()
		for p: Vector3 in ball[0]:
			var luck := fposmod(sin(p.dot(Vector3(12.9, 78.2, 37.7)) + k * 3.1) * 437.5, 1.0)
			var q := p * size * lerpf(0.86, 1.12, luck)
			q.y *= 0.72 if p.y < 0.0 else 1.0 # flatter below
			pts.append(mid[k] + q)
			src.append(core)
		for i: int in ball[1]:
			tris.append(base + i)
	if tris.is_empty():
		return []
	var out := _flat(a, pts, src, tris)
	var pos: PackedVector3Array = out[0][Mesh.ARRAY_VERTEX]
	var nor: PackedVector3Array = out[0][Mesh.ARRAY_NORMAL]
	var each: int = ball[1].size()
	for i in pos.size(): # half flat, half round: planes that one sees, without hard edges
		var c := Vector3.ZERO
		if i % each == 0:
			for k in each:
				c += pos[i + k] / each
			for k in each:
				nor[i + k] = (nor[i + k] * 0.55 + (pos[i + k] - c).normalized() * 0.6).normalized()
	out[0][Mesh.ARRAY_NORMAL] = nor
	if out[0][Mesh.ARRAY_CUSTOM0] is PackedFloat32Array:
		var fold: PackedFloat32Array = out[0][Mesh.ARRAY_CUSTOM0]
		for i in pos.size():
			var w: Vector4 = whole[i / each]
			for c in 4:
				fold[i * 4 + c] = w[c]
		out[0][Mesh.ARRAY_CUSTOM0] = fold
	return out


static func _ball(fine: int) -> Array:
	var g := (1.0 + sqrt(5.0)) / 2.0
	var p: Array[Vector3] = []
	for v in [Vector3(-1, g, 0), Vector3(1, g, 0), Vector3(-1, -g, 0), Vector3(1, -g, 0), Vector3(0, -1, g), Vector3(0, 1, g), Vector3(0, -1, -g), Vector3(0, 1, -g), Vector3(g, 0, -1), Vector3(g, 0, 1), Vector3(-g, 0, -1), Vector3(-g, 0, 1)]:
		p.append(v.normalized())
	# turned as Godot wants them: clockwise seen from outside
	var t := [0, 5, 11, 0, 1, 5, 0, 7, 1, 0, 10, 7, 0, 11, 10, 1, 9, 5, 5, 4, 11, 11, 2, 10, 10, 6, 7, 7, 8, 1, 3, 4, 9, 3, 2, 4, 3, 6, 2, 3, 8, 6, 3, 9, 8, 4, 5, 9, 2, 11, 4, 6, 10, 2, 8, 7, 6, 9, 1, 8]
	for f in fine:
		var half := {}
		var next := []
		for i in range(0, t.size(), 3):
			var m := []
			for e in 3:
				var x: int = t[i + e]
				var y: int = t[i + (e + 1) % 3]
				var key := Vector2i(mini(x, y), maxi(x, y))
				if not half.has(key):
					half[key] = p.size()
					p.append((p[x] + p[y]).normalized())
				m.append(half[key])
			next.append_array([t[i], m[0], m[2], t[i + 1], m[1], m[0], t[i + 2], m[2], m[1], m[0], m[1], m[2]])
		t = next
	return [p, t]
