class_name LooksWatch
extends Node
## Lists every look that is drawn for the first time in the middle of play (word "looks" with any
## robot, no picture needed): the graphics card has to prepare it then, and the game can stand still
## for a tenth of a second up to three seconds. Whatever is listed belongs in warm.gd or rehearsal.gd.
## A look = how it is painted (kind of paint, not its colour) and how its mesh is put together.

const PAINT := ["transparency", "blend_mode", "cull_mode", "depth_draw_mode", "no_depth_test", "shading_mode", "diffuse_mode", "specular_mode",
	"vertex_color_use_as_albedo", "vertex_color_is_srgb", "emission_enabled", "normal_enabled", "rim_enabled", "clearcoat_enabled", "anisotropy_enabled", "ao_enabled", "heightmap_enabled",
	"subsurf_scatter_enabled", "backlight_enabled", "refraction_enabled", "detail_enabled", "uv1_triplanar", "uv1_world_triplanar", "disable_receive_shadows", "disable_fog", "billboard_mode",
	"billboard_keep_scale", "grow", "fixed_size", "use_point_size", "use_particle_trails", "proximity_fade_enabled", "distance_fade_mode", "emission_operator"]

var lv: SliceLevel
var play := false ## until then whatever is drawn is prepared behind the loading page
var fresh := 0
var _known := {}
var _bodies := {} ## {mesh of a body: what lay over it}: a coat may come in mid-play
var _wait := [] ## [node, pictures since it came]: polygon paint comes one picture later (poly_game.gd)


static func on(level: SliceLevel) -> LooksWatch:
	var w := LooksWatch.new()
	w.lv = level
	w.process_mode = Node.PROCESS_MODE_ALWAYS
	w.process_priority = 1100
	for n in level.find_children("*", "GeometryInstance3D", true, false):
		w._wait.append([n, 0])
	level.get_tree().node_added.connect(w._came)
	level.add_child(w)
	return w


func _came(n: Node) -> void:
	if n is GeometryInstance3D:
		_wait.append([n, 0])


func _coats() -> void:
	for n in _bodies.keys():
		if not is_instance_valid(n):
			_bodies.erase(n)
			continue
		var over: Material = n.material_overlay
		var now := [over, over.next_pass if over else null]
		if now != _bodies[n]:
			_bodies[n] = now
			_wait.append([n, 2])


func _process(_dt: float) -> void:
	play = lv.mode == "play"
	_coats()
	var some := _wait
	_wait = []
	for q in some:
		if not is_instance_valid(q[0]):
			continue
		if not q[0].is_inside_tree() or not q[0].is_visible_in_tree():
			_wait.append(q) # comes later, or never
			continue
		q[1] += 1
		if play and q[1] < 3:
			_wait.append(q)
			continue
		if q[0] is MeshInstance3D and not _bodies.has(q[0]):
			_bodies[q[0]] = [null, null]
		var made := _looks(q[0])
		if not play and q[1] < 3: # some of them stay for few pictures only
			_wait.append(q)
		if made.is_empty() and q[1] < 9000: # its mesh is still empty
			_wait.append(q)
		for k: String in made:
			if not _known.has(k):
				_known[k] = true
				_known[k.replace(" shadow ", " - ")] = true # who throws a shadow is prepared without one too
				if play:
					fresh += 1
					var up: Node = q[0].get_parent()
					var by := [] # whose it is, nearest first: the maker is often a helper of the second
					while up and by.size() < 3:
						if up.get_script() != null:
							by.append(up.get_script().resource_path.get_file() + ("" if String(up.name).begins_with("@") else " " + up.name))
						up = up.get_parent()
					print("  FRESH LOOK at %.1f s, he is at %d,%d: %s, made by %s: %s" % [lv.elapsed, lv.hero.position.x, lv.hero.position.z, q[0].name, " < ".join(by) if not by.is_empty() else "?", k])
					if "paths" in OS.get_cmdline_user_args():
						print("    ", q[0].get_path(), " mesh ", q[0].get("mesh"), " ", q[0].get_script())


static func _looks(n: GeometryInstance3D) -> Array:
	var out := []
	var kind := "one"
	var meshes: Array = []
	if n is MeshInstance3D:
		meshes = [n.mesh]
		if n.skin or n.skeleton != NodePath("") and n.get_node_or_null(n.skeleton) is Skeleton3D and n.mesh is ArrayMesh and n.mesh.get_surface_count() > 0 and n.mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_BONES:
			kind = "bones"
	elif n is MultiMeshInstance3D and n.multimesh:
		meshes = [n.multimesh.mesh]
		kind = "many%d%d" % [int(n.multimesh.use_colors), int(n.multimesh.use_custom_data)]
	elif n is GPUParticles3D:
		meshes = [n.draw_pass_1]
		kind = "particles"
	elif n is CPUParticles3D:
		meshes = [n.mesh]
		kind = "many11"
	elif n is Sprite3D or n is Label3D:
		out.append("%s %d %d %d %d" % [n.get_class(), n.billboard, n.alpha_cut, int(n.shaded), int(n.no_depth_test)])
	for m: Mesh in meshes:
		if m == null:
			continue
		for i in m.get_surface_count():
			var paint := n.material_override
			if paint == null and n is MeshInstance3D:
				paint = n.get_surface_override_material(i)
			if paint == null:
				paint = m.surface_get_material(i)
			var shape := "%x" % (m.surface_get_format(i) & 0xffffff) if m is ArrayMesh else "solid" if not m is ImmediateMesh else "lines" # all ready-made shapes are put together alike
			for p: Material in [paint, n.material_overlay]:
				if p == null and p == paint:
					out.append("%s %s %s plain" % [kind, shape, "shadow" if n.cast_shadow else "-"])
				while p: # one coat after another
					out.append("%s %s %s %s" % [kind, shape, "shadow" if n.cast_shadow else "-", _paint(p)])
					p = p.next_pass
	return out


static func _paint(p: Material) -> String:
	if p is ShaderMaterial:
		if p.shader == null:
			return "none"
		return (p.shader.resource_path.get_file() if p.shader.resource_path != "" else "code %d %s" % [p.shader.code.hash(), p.shader.code.get_slice("render_mode", 1).left(90).replace("\n", " ")])
	var s := ""
	for k: String in PAINT:
		var v: Variant = p.get(k)
		s += "." if v == null or not v else "%d" % int(v)
	for t in ["albedo_texture", "metallic_texture", "roughness_texture", "orm_texture"]:
		s += "t" if p.get(t) else "."
	return "standard " + s
