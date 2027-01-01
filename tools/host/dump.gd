extends SceneTree
## First step of the crowd's bodies (slice/host.gd): writes each person's mesh and his movements to /tmp/host.
## Then tools/host/thin.py makes them light, then tools/host/pack.gd puts them into slice/assets/host.
##   tools/host/make.sh does all three.

## who: {"foe": a kind of rakshasa or "", "holds": [weapon, side] (vanaras only)}
const WHO := {"soldier": ["", "gada"], "hillman1": ["", "sapling"], "scout": ["", "cudgel"], "bear": ["", ""], "hillman2": ["", ""], "r_warrior": ["warrior", ""], "r_shield": ["shield", ""], "r_archer": ["archer", ""], "r_pike": ["warrior", "pike"]}
const FPS := 15.0
## name: [[clip, seconds or 0 for all of it, from], ...]; one after the other, round and round
const MOVES := {
	"stand": [["Idle", 6.0]], "ready": [["Gada_Ready", 0]], "run": [["Jog_Fwd", 0]], "walk": [["Walk", 0]], "cheer": [["Cheer", 0], ["Idle", 1.2]], # a rakshasa has no Cheer: pack.gd leaves it out
	"blows": [["Gada_Ready", 0.5], ["Gada_1", 0], ["Gada_2", 0], ["Gada_Ready", 0.6], ["Gada_Over", 0], ["Hit_Chest", 0]],
	"claws": [["Zombie_Scratch", 0], ["Hit_Chest", 0], ["Gada_Ready", 0.4], ["Sword_Regular_A", 0], ["Gada_Kick", 0], ["Sword_Regular_C", 0]],
	"falls": [["Hit_Chest", 0], ["Death01", 0]], "up": [["Get_Up", 0]], "push": [["Push", 0]], "climb": [["Climb", 0]],
	"throw": [["OverhandThrow", 0], ["Gada_Ready", 1.7]],
	"shoot": [["Bow_Draw", 0], ["Gada_Ready", 1.1]],
	"point": [["Point", 0]],
}


func _initialize() -> void:
	await process_frame
	PolyGame.on = true
	DirAccess.make_dir_recursive_absolute("/tmp/host")
	for who: String in WHO:
		var q: Array = WHO[who]
		var n: SliceActor
		if q[0] != "":
			n = SliceVanguard.make(q[0])
			root.add_child(n)
			if q[1] != "": # the same man with something else in his hand
				for a in n.skel.get_children():
					if a is BoneAttachment3D:
						a.free()
				PolyDemon.give(n.skel, q[1], "R")
		else:
			n = SliceVanara.new()
			n.set_meta("who", who)
			root.add_child(n)
			n.setup("runner")
			if q[1] != "":
				SliceRakshasa.hold(n.skel, PolyArms.make(q[1]), "R", 1.0)
		await process_frame
		_dump(who, n)
		n.queue_free()
	quit()


func _dump(who: String, n: SliceActor) -> void:
	var sk := n.skel
	var at := Transform3D.IDENTITY # from the skeleton to the man
	var p: Node3D = sk
	while p != n:
		at = p.transform * at
		p = p.get_parent()
	var body: MeshInstance3D = n.meshes[-1]
	var skin := body.skin
	var bind := []
	for b in skin.get_bind_count():
		var i := sk.find_bone(skin.get_bind_name(b)) if skin.get_bind_name(b) != &"" else skin.get_bind_bone(b)
		bind.append([i, skin.get_bind_pose(b)])
	var f := FileAccess.open("/tmp/host/%s.bin" % who, FileAccess.WRITE)
	var head := {"bones": bind.size(), "parts": [], "moves": {}, "fps": FPS, "at": 0, "names": bind.map(func(b): return sk.get_bone_name(b[0]))}
	var put := func(pos: PackedVector3Array, col: PackedColorArray, bones: PackedFloat32Array, weights: PackedFloat32Array, kind: String) -> void:
		head.parts.append([kind, pos.size()])
		f.store_buffer(pos.to_byte_array())
		f.store_buffer(col.to_byte_array())
		f.store_buffer(bones.to_byte_array())
		f.store_buffer(weights.to_byte_array())
	for s in body.mesh.get_surface_count():
		var a := body.mesh.surface_get_arrays(s)
		var ix: Variant = a[Mesh.ARRAY_INDEX]
		var pos: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var col: Variant = a[Mesh.ARRAY_COLOR]
		var bo := PackedFloat32Array(Array(a[Mesh.ARRAY_BONES]))
		var we: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
		var mat := body.get_surface_override_material(s)
		if mat == null:
			mat = body.mesh.surface_get_material(s)
		if ix != null and ix.size() > 0: # laid out one by one
			var p2 := PackedVector3Array()
			var b2 := PackedFloat32Array()
			var w2 := PackedFloat32Array()
			var per := bo.size() / pos.size()
			for i in ix:
				p2.append(pos[i])
				for z in 4:
					b2.append(bo[i * per + z])
					w2.append(we[i * per + z])
			var c2 := PackedColorArray()
			var img := _picture(mat)
			var uv: Variant = a[Mesh.ARRAY_TEX_UV]
			for i in range(0, ix.size(), 3): # one colour for each triangle
				var c := Color(0.5, 0.35, 0.2)
				if img and uv != null:
					var m: Vector2 = (uv[ix[i]] + uv[ix[i + 1]] + uv[ix[i + 2]]) / 3.0
					c = img.get_pixel(clampi(int(fposmod(m.x, 1.0) * img.get_width()), 0, img.get_width() - 1), clampi(int(fposmod(m.y, 1.0) * img.get_height()), 0, img.get_height() - 1))
				elif col != null:
					c = col[ix[i]]
				c2.append_array([c, c, c])
			pos = p2
			bo = b2
			we = w2
			col = c2
		put.call(pos, col, bo, we, "body")
	for c in sk.get_children():
		if not c is BoneAttachment3D:
			continue
		for m: MeshInstance3D in SliceActor._all(c, "MeshInstance3D"):
			var t := Transform3D.IDENTITY
			var u: Node3D = m
			while u != c:
				t = u.transform * t
				u = u.get_parent()
			var hand := sk.find_bone(c.bone_name)
			var k := 0
			for b in bind.size():
				if bind[b][0] == hand:
					k = b
			t = (bind[k][1] as Transform3D).affine_inverse() * t
			for s in m.mesh.get_surface_count():
				var a := m.mesh.surface_get_arrays(s)
				var src: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				var ix := PackedInt32Array(range(src.size()))
				if a[Mesh.ARRAY_INDEX] != null and a[Mesh.ARRAY_INDEX].size() > 0:
					ix = a[Mesh.ARRAY_INDEX]
				var pos := PackedVector3Array()
				var col := PackedColorArray()
				var bo := PackedFloat32Array()
				var we := PackedFloat32Array()
				for i in ix:
					pos.append(t * src[i])
					col.append(a[Mesh.ARRAY_COLOR][i] if a[Mesh.ARRAY_COLOR] != null else Color(0.3, 0.2, 0.1))
					bo.append_array([k, k, k, k])
					we.append_array([1, 0, 0, 0])
				put.call(pos, col, bo, we, "arm")
	head.at = f.get_position()
	var rows := 0
	var out := PackedFloat32Array()
	for mv: String in MOVES:
		var from := rows
		for q: Array in MOVES[mv]:
			if not n.anim.has_animation(q[0]):
				continue
			var long := n.anim.get_animation(q[0]).length
			var start: float = minf(q[2], long - 0.01) if q.size() > 2 else 0.0
			var secs: float = q[1] if q[1] > 0 else long
			n.anim.play(q[0], 0.0)
			for i in maxi(1, roundi(secs * FPS)):
				var t := start + i / FPS
				t = minf(t, long - 0.01) if q.size() > 2 or q[0] in ["Death01"] else fmod(t, long)
				n.anim.seek(t, true)
				for b in bind:
					var m: Transform3D = at * sk.get_bone_global_pose(b[0]) * (b[1] as Transform3D)
					for r in 3:
						out.append_array([m.basis.x[r], m.basis.y[r], m.basis.z[r], m.origin[r]])
				rows += 1
		head.moves[mv] = [from, rows - from]
	f.store_buffer(out.to_byte_array())
	head.rows = rows
	FileAccess.open("/tmp/host/%s.json" % who, FileAccess.WRITE).store_string(JSON.stringify(head))
	print(who, " ", head.parts, " ", rows, " ", head.moves)


func _picture(m: Material) -> Image:
	var t: Texture2D = null
	if m is StandardMaterial3D:
		t = m.albedo_texture
	elif m is ShaderMaterial and m.get_shader_parameter("painted"):
		t = m.get_shader_parameter("skin_tex")
	if t == null:
		print("no picture ", m)
		return null
	var img := t.get_image()
	if img == null:
		print("cannot read ", t.resource_path)
		return null
	if img.is_compressed():
		img.decompress()
	return img
