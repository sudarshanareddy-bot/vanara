class_name SlicePaintMemory
extends Node
## Somebody remembered: dots of paint rise from the grass and the leaves, gather into him,
## and drift apart again; for a while the whole picture is painted in dots.
## A trial (31 Dec), in no level yet. One piece, for anybody who has a body:
##   var m := SlicePaintMemory.of(figure)   # he is hidden; nothing to see yet
##   m.come(8.0)        # the dots rise and gather, feet first, his face last; then he is there, flecks of paint on him
##   m.world(1.0, 2.5)  # the picture round him turns into dabs of paint, spreading from his heart (0.0: back again)
##   m.go(5.0)          # he drifts apart towards `away`; afterwards the piece is gone and he stays hidden
## In a scene of slice/theatre/scene.gd: "fx": [[1.5, "memory:come", "vali", 8.0], [9.5, "memory:world", "vali", 2.5, 1.0],
## [0.8, "memory:go", "vali", 5.0]]; the cast says "hidden": true for him.
## Costs: `many` dots in one draw for each bone that carries some (about 60), moved by the graphics card
## alone; the painted world is one pass over the whole picture (18 reads of it for each point).
## Building it reads his meshes once on the processor (see `built_in`, milliseconds).

const DOT := preload("res://slice/fx/paint_dot.gdshader")
const WORLD := preload("res://slice/fx/paint_world.gdshader")

var many := 15000 ## dots on him
var away := Vector3(0.7, 0.55, -0.4) ## where they drift when he goes (the low sun, the wind)
var first := [Color(0.42, 0.62, 0.22), Color(0.80, 0.72, 0.30), Color(0.93, 0.50, 0.30)] ## what colours they have in the grass
var tint := Color(1.0, 0.97, 0.9) ## the dots against his own lit body: brighter or duller
var built_in := 0.0

var fig: Node3D
var _mat: ShaderMaterial
var _wmat: ShaderMaterial
var _layer: CanvasLayer
var _made: Array[Node] = []
var _bodies: Array = [] ## [mesh, shadows it cast]
var _v := {"come": 0.0, "go": 0.0, "fine": 0.0, "amount": 0.0}
var _aim := {} ## name -> [from, to, since, secs]
var _t := 0.0
var _heart := Vector3.ZERO
var _leaving := false


static func of(figure: Node3D, opts := {}) -> SlicePaintMemory:
	var m := SlicePaintMemory.new()
	for k in opts:
		m.set(k, opts[k])
	m.fig = figure
	figure.add_child(m)
	return m


## In a scene: [secs, "memory:come" | "memory:world" | "memory:go", who, over how many seconds, how much]
static func cue(figs: Dictionary, f: Array) -> void:
	var who: Node3D = figs.get(f[2])
	if who == null:
		return
	var m: SlicePaintMemory = who.get_meta("memory") if who.has_meta("memory") and is_instance_valid(who.get_meta("memory")) else null
	var secs := float(f[3]) if f.size() > 3 else 6.0
	match f[1].get_slice(":", 1):
		"come":
			if m == null:
				m = SlicePaintMemory.of(who)
				who.set_meta("memory", m)
			m.come(secs)
		"world":
			if m != null:
				m.world(float(f[4]) if f.size() > 4 else 1.0, secs)
		"go":
			if m != null:
				m.go(secs)


func come(secs := 8.0) -> void:
	if _mat == null:
		_build()
	_to("come", 1.0, secs)
	_after(secs * 0.80, func() -> void: # the broad dabs cover him wholly: now he himself stands under them
		_show_body(true)
		_to("fine", 1.0, secs * 0.42))


func world(amount := 1.0, secs := 2.5) -> void:
	if _layer == null:
		_layer = CanvasLayer.new()
		_layer.layer = -1 # under words and bars
		var r := ColorRect.new()
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_wmat = ShaderMaterial.new()
		_wmat.shader = WORLD
		r.material = _wmat
		_layer.add_child(r)
		add_child(_layer)
	_to("amount", amount, secs)


func go(secs := 5.0) -> void:
	if _mat == null or _leaving:
		return
	_leaving = true
	_to("fine", 0.0, secs * 0.22) # the dabs close over him once more
	_after(secs * 0.22, func() -> void:
		_show_body(false)
		_to("go", 1.0, secs * 0.78))
	_after(secs + 0.1, func() -> void:
		if _v.amount <= 0.001:
			_end()
		else: # the painted world outlives him by a moment
			_to("amount", 0.0, 1.5)
			_after(1.6, _end))


func _end() -> void:
	for b in _bodies:
		if is_instance_valid(b[0]):
			b[0].cast_shadow = b[1]
	fig.visible = false
	for n in _made:
		if is_instance_valid(n):
			n.queue_free()
	fig.remove_meta("memory")
	queue_free()


func _after(secs: float, what: Callable) -> void:
	_aim["@%d" % _aim.size()] = [0.0, 0.0, _t, secs, what]


func _to(name_: String, to: float, secs: float) -> void:
	_aim[name_] = [_v[name_], to, _t, maxf(secs, 0.001)]


func _process(dt: float) -> void:
	_t += dt
	for k: String in _aim.keys():
		var a: Array = _aim[k]
		var u := clampf((_t - a[2]) / a[3], 0.0, 1.0)
		if k.begins_with("@"):
			if u >= 1.0:
				_aim.erase(k)
				a[4].call()
			continue
		_v[k] = lerpf(a[0], a[1], u)
		if u >= 1.0:
			_aim.erase(k)
	if _mat != null:
		_mat.set_shader_parameter("come", _v.come)
		_mat.set_shader_parameter("go", _v.go)
		_mat.set_shader_parameter("fine", _v.fine)
	if _wmat != null:
		var cam := get_viewport().get_camera_3d()
		_layer.visible = _v.amount > 0.001
		if cam != null and _layer.visible:
			var size := get_viewport().get_visible_rect().size
			var at := fig.global_position + _heart
			var p := cam.unproject_position(at) / size
			if cam.is_position_behind(at):
				p = Vector2(0.5, 0.5)
			_wmat.set_shader_parameter("heart", p)
			_wmat.set_shader_parameter("amount", _v.amount)


func _show_body(yes: bool) -> void:
	for b in _bodies:
		if is_instance_valid(b[0]):
			b[0].transparency = 0.0 if yes else 1.0


## Dots on every mesh he is made of, each fastened to the bone that carries that bit of him.
func _build() -> void:
	var began := Time.get_ticks_usec()
	_mat = ShaderMaterial.new()
	_mat.shader = DOT
	var ground := fig.global_position
	var lots: Array = [] ## [carrier node, local places, colours, world places]
	var top := 0.5
	var area_all := 0.0
	var parts: Array = []
	for mi: MeshInstance3D in _meshes(fig):
		var part := _read(mi)
		if not part.is_empty():
			parts.append(part)
			area_all += part.area
	if area_all <= 0.0:
		push_warning("SlicePaintMemory: nothing of %s to paint" % fig.name)
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for part: Dictionary in parts:
		var n := int(many * part.area / area_all)
		var by_carrier := {}
		for i in n:
			var tri: int = _pick(part.cum, rng.randf() * part.area)
			var a: Vector3 = part.pts[part.idx[tri * 3]]
			var b: Vector3 = part.pts[part.idx[tri * 3 + 1]]
			var c: Vector3 = part.pts[part.idx[tri * 3 + 2]]
			var u := rng.randf()
			var v := rng.randf()
			if u + v > 1.0:
				u = 1.0 - u
				v = 1.0 - v
			var p: Vector3 = a + (b - a) * u + (c - a) * v # in the space of `part.space`
			var key: int = part.bone[part.idx[tri * 3]] if part.has("bone") else -1
			if not by_carrier.has(key):
				by_carrier[key] = [[], [], []]
			var world_p: Vector3 = part.space * p
			var local: Vector3 = p if key < 0 else part.inv[key] * p
			by_carrier[key][0].append(local)
			by_carrier[key][1].append(part.colour.call(tri, u, v))
			by_carrier[key][2].append(world_p)
			top = maxf(top, world_p.y - ground.y)
		for key: int in by_carrier:
			var carrier: Node3D = part.mesh
			if key >= 0:
				var hold := BoneAttachment3D.new()
				part.skel.add_child(hold)
				hold.bone_idx = key
				_made.append(hold)
				carrier = hold
			lots.append([carrier, by_carrier[key][0], by_carrier[key][1], by_carrier[key][2]])
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	for lot: Array in lots:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = quad
		mm.instance_count = lot[1].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, Transform3D(Basis(), lot[1][i]))
			mm.set_instance_color(i, lot[2][i])
			mm.set_instance_custom_data(i, Color(rng.randf(), clampf((lot[3][i].y - ground.y) / top, 0.0, 1.0), rng.randf(), rng.randf()))
		var dots := MultiMeshInstance3D.new()
		dots.multimesh = mm
		dots.material_override = _mat
		dots.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dots.extra_cull_margin = 14.0
		dots.set_meta("memory_dot", true)
		lot[0].add_child(dots)
		if lot[0] is MeshInstance3D:
			dots.top_level = false
		_made.append(dots)
	_heart = Vector3(0, top * 0.62, 0)
	_mat.set_shader_parameter("mid", ground)
	_mat.set_shader_parameter("away", away)
	_mat.set_shader_parameter("tint", tint)
	for i in 3:
		_mat.set_shader_parameter("first_%d" % i, first[i])
	for mi: MeshInstance3D in _meshes(fig): # he is there, but not to be seen, and a memory throws no shadow
		if mi in _made:
			continue
		_bodies.append([mi, mi.cast_shadow])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.transparency = 1.0
	fig.visible = true
	built_in = (Time.get_ticks_usec() - began) / 1000.0
	if "memory_says" in OS.get_cmdline_user_args():
		print("MEMORY ", fig.get_class(), " at ", fig.global_position, " scale ", fig.global_transform.basis.get_scale(), " top ", top, " ms ", built_in, " lots ", lots.size())
		for part: Dictionary in parts:
			var mi: MeshInstance3D = part.mesh
			print("  ", mi.get_path(), " skin ", mi.skin != null, " skel ", part.has("skel"), " area ", part.area, " pts ", part.pts.size(), " mat ", mi.get_active_material(0), " world0 ", part.space * part.pts[0])
			var m0 := mi.get_active_material(0)
			if m0 is ShaderMaterial:
				for u in m0.shader.get_shader_uniform_list():
					print("     ", u.name, " = ", str(m0.get_shader_parameter(u.name)).left(60))
		for k in fig.get_parent().get_children():
			print("  beside: ", k.name, " ", k.get_class(), " ", k.global_position if k is Node3D else "")


func _meshes(n: Node, out: Array = []) -> Array:
	for c in n.get_children():
		if c is MeshInstance3D and c.visible and c.mesh != null and not c.has_meta("memory_dot"):
			out.append(c)
		if not (c is Node3D) or c.visible:
			_meshes(c, out)
	return out


func _pick(cum: PackedFloat32Array, x: float) -> int:
	var lo := 0
	var hi := cum.size() - 1
	while lo < hi:
		var mid := (lo + hi) >> 1
		if cum[mid] < x:
			lo = mid + 1
		else:
			hi = mid
	return lo


## One mesh as he stands now: its points (in his skeleton's space if it has one), triangles, and how to ask a colour.
func _read(mi: MeshInstance3D) -> Dictionary:
	var pts := PackedVector3Array()
	var idx := PackedInt32Array()
	var bone := PackedInt32Array()
	var cols: Array = [] # for each surface: [first triangle, material colour, vertex colours or null, uvs or null, image or null, first point]
	var skel: Skeleton3D = mi.get_node_or_null(mi.skeleton) as Skeleton3D if mi.skin != null or mi.mesh.get_surface_count() > 0 else null
	var pose: Array[Transform3D] = []
	var bind_bone := PackedInt32Array()
	if skel != null and mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_BONES] == null:
		skel = null
	if skel != null:
		if mi.skin != null:
			for i in mi.skin.get_bind_count():
				var b := mi.skin.get_bind_bone(i)
				if b < 0:
					b = skel.find_bone(mi.skin.get_bind_name(i))
				bind_bone.append(b)
				pose.append((skel.get_bone_global_pose(b) if b >= 0 else Transform3D()) * mi.skin.get_bind_pose(i))
		else:
			for b in skel.get_bone_count():
				bind_bone.append(b)
				pose.append(skel.get_bone_global_pose(b) * skel.get_bone_global_rest(b).affine_inverse())
	for s in mi.mesh.get_surface_count():
		var arr := mi.mesh.surface_get_arrays(s)
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var base := pts.size()
		if skel != null:
			var bs: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var ws: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			var per := bs.size() / vs.size()
			for i in vs.size():
				var p := Vector3.ZERO
				var best := 0
				var most := -1.0
				for j in per:
					var w := ws[i * per + j]
					if w <= 0.0:
						continue
					var bi := bs[i * per + j]
					p += (pose[bi] * vs[i]) * w
					if w > most:
						most = w
						best = bind_bone[bi]
				pts.append(p)
				bone.append(best)
		else:
			pts.append_array(vs)
		var first_tri := idx.size() / 3
		if arr[Mesh.ARRAY_INDEX] != null:
			for i: int in arr[Mesh.ARRAY_INDEX]:
				idx.append(base + i)
		else:
			for i in vs.size():
				idx.append(base + i)
		var mat := mi.get_active_material(s)
		var c := Color(0.6, 0.5, 0.4)
		var img: Image = null
		var use_vc := false
		if mat is BaseMaterial3D:
			c = mat.albedo_color
			use_vc = mat.vertex_color_use_as_albedo
			if mat.albedo_texture != null:
				img = mat.albedo_texture.get_image()
		elif mat is ShaderMaterial:
			for name_ in ["albedo", "colour", "color", "tint", "base"]:
				var got: Variant = mat.get_shader_parameter(name_)
				if got is Color:
					c = got
					break
			for name_ in ["albedo_tex", "texture_albedo", "tex", "albedo_texture", "skin"]:
				var got: Variant = mat.get_shader_parameter(name_)
				if got is Texture2D:
					img = got.get_image()
					break
			use_vc = arr[Mesh.ARRAY_COLOR] != null
		if img != null and img.is_compressed():
			img.decompress()
		cols.append([first_tri, c, arr[Mesh.ARRAY_COLOR] if use_vc else null, arr[Mesh.ARRAY_TEX_UV] if img != null else null, img, base])
	if idx.size() < 3:
		return {}
	var cum := PackedFloat32Array()
	var area := 0.0
	for t in idx.size() / 3:
		area += (pts[idx[t * 3 + 1]] - pts[idx[t * 3]]).cross(pts[idx[t * 3 + 2]] - pts[idx[t * 3]]).length() * 0.5
		cum.append(area)
	var out := {"mesh": mi, "pts": pts, "idx": idx, "cum": cum, "area": area, "space": mi.global_transform}
	if skel != null:
		out.bone = bone
		out.skel = skel
		out.space = skel.global_transform
		var inv := {}
		for b in skel.get_bone_count():
			inv[b] = skel.get_bone_global_pose(b).affine_inverse()
		out.inv = inv
	else:
		out.area = area * absf(mi.global_transform.basis.determinant()) ** (2.0 / 3.0)
		for i in cum.size():
			cum[i] *= out.area / maxf(area, 1e-9)
	out.colour = func(tri: int, u: float, v: float) -> Color:
		var k := cols.size() - 1
		while k > 0 and cols[k][0] > tri:
			k -= 1
		var e: Array = cols[k]
		var col: Color = e[1]
		var i0: int = idx[tri * 3] - e[5]
		var i1: int = idx[tri * 3 + 1] - e[5]
		var i2: int = idx[tri * 3 + 2] - e[5]
		if e[2] != null:
			col *= e[2][i0]
		if e[4] != null:
			var uv: Vector2 = e[3][i0] + (e[3][i1] - e[3][i0]) * u + (e[3][i2] - e[3][i0]) * v
			var im: Image = e[4]
			col *= im.get_pixel(posmod(int(uv.x * im.get_width()), im.get_width()), posmod(int(uv.y * im.get_height()), im.get_height()))
		col.a = 1.0
		return col
	return out
