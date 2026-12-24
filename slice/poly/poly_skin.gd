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


static func dress(root: Node) -> void:
	for n in _all(root):
		if n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh:
			if n.material_override and _skip(n.material_override):
				continue
			var mm: MultiMesh = n.multimesh
			mm.mesh = mesh_of(mm.mesh, str(n.get_meta("plant", "far")), n.material_override)
			if n.material_override:
				n.material_override = material_of(n.material_override)
		elif n is MeshInstance3D and n.mesh:
			dress_one(n)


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
	var kind := "ground" if n.mesh.get_surface_count() == 1 and n.get_parent() is SliceLevel and mats[0] is ShaderMaterial and mats[0].shader.resource_path == "" else "body" if n.skin else "thing"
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
		code = code.replace("void fragment() {", """void fragment() {
	if (cut > 0.0) {
		vec3 up_ = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
		NORMAL = normalize((dot(NORMAL, up_) < 0.0 ? -NORMAL : NORMAL) + up_ * 0.55);
	}""")
		var last := code.rfind("}")
		code = code.substr(0, last) + "	if (cut > 0.0) ALBEDO *= mix(0.72, 1.22, fract(sin(dot(floor(wp * 9.0), vec3(12.9, 78.2, 37.7))) * 437.5));\n}" + code.substr(last + 1)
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
		var leafy: bool = m is ShaderMaterial and float(m.get_shader_parameter("cut") if m.get_shader_parameter("cut") != null else 0.0) > 0.0 or m is BaseMaterial3D and m.transparency in [BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR, BaseMaterial3D.TRANSPARENCY_ALPHA_HASH, BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS]
		var r: Array = _leaves(a, ix) if leafy else _planes(a, ix, kind)
		if r.is_empty():
			continue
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
	if kind == "ground":
		tris = _wide_ground(pts, tris)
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
	return _flat(a, pts, first, tris)


## The ground is a net of one-metre squares: two-metre planes, shifted a little so
## that they do not stand in rows.
static func _wide_ground(pts: PackedVector3Array, tris: PackedInt32Array) -> PackedInt32Array:
	var at := {}
	for i in pts.size():
		at[Vector2i(roundi(pts[i].x), roundi(pts[i].z))] = i
	var out := PackedInt32Array()
	var lo := Vector2i(1 << 20, 1 << 20)
	var hi := -lo
	for k in at:
		lo = lo.min(k)
		hi = hi.max(k)
	for x in range(lo.x, hi.x, 2):
		for z in range(lo.y, hi.y, 2):
			var c := []
			for o in [Vector2i(0, 0), Vector2i(2, 0), Vector2i(2, 2), Vector2i(0, 2)]:
				var p: Vector2i = (Vector2i(x, z) + o).min(hi)
				var inner := p.x > lo.x and p.x < hi.x - 1 and p.y > lo.y and p.y < hi.y - 1
				var h := hash(p * 7919)
				if inner:
					p += Vector2i(h % 2, (h / 2) % 2)
				c.append(at.get(p, -1))
			if -1 in c:
				continue
			out.append_array([c[0], c[1], c[2], c[0], c[2], c[3]] if hash(Vector2i(x, z)) % 2 else [c[0], c[1], c[3], c[1], c[2], c[3]])
	return out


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
static func _leaves(a: Array, ix: PackedInt32Array) -> Array:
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
	var every := maxi(1, ceili(keys.size() / 1100.0)) # a full crown needs no more leaves than this
	var grow := pow(every, 0.30)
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
