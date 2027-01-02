class_name SliceCharacters
extends RefCounted
## Everybody's card and, where an artist has made one, everybody's new model.
##   slice/characters/<name>.json   his card: height, bearing, weapon grips (docs/CHARACTERS.md)
##   slice/characters/<name>.glb    his model; without it he keeps the body in slice/poly/cast
##   slice/characters/_roles.json   who in the stories wears whose body, and who stands in a crowd
## A model needs only bones with known names. Its own proportions, its pose when it was
## made (arms out or down), its size and its colours are its own affair: it is laid on the
## game's bones here, and every movement, weapon and scene goes on as before.

const DIR := "res://slice/characters/"

## The bones that carry a body, each with the bone at its far end (which tells its direction).
const LIMBS := {
	"DEF-upper_arm": "DEF-forearm", "DEF-forearm": "DEF-hand", "DEF-thigh": "DEF-shin", "DEF-shin": "DEF-foot",
}
const FINGERS := ["thumb", "f_index", "f_middle", "f_ring", "f_pinky"]
## What other tools call the same bones, without case, signs and "mixamorig".
const OTHER_NAMES := {
	"DEF-hips": ["hips", "pelvis"], "DEF-spine.001": ["spine", "spine01", "spine1"], "DEF-spine.002": ["spine1", "spine02", "chest", "spine2"],
	"DEF-spine.003": ["spine2", "spine03", "upperchest", "spine3"], "DEF-neck": ["neck", "neck01", "neck1"], "DEF-head": ["head"],
	"DEF-shoulder": ["shoulder", "clavicle"], "DEF-upper_arm": ["upperarm", "arm"], "DEF-forearm": ["forearm", "lowerarm"], "DEF-hand": ["hand"],
	"DEF-thigh": ["upleg", "thigh", "upperleg"], "DEF-shin": ["leg", "calf", "shin", "lowerleg"], "DEF-foot": ["foot"], "DEF-toe": ["toebase", "ball", "toes", "toe"],
	"DEF-thumb": ["handthumb", "thumb"], "DEF-f_index": ["handindex", "index", "findex"], "DEF-f_middle": ["handmiddle", "middle", "fmiddle"],
	"DEF-f_ring": ["handring", "ring", "fring"], "DEF-f_pinky": ["handpinky", "pinky", "little", "fpinky"],
}

static var _cards := {}
static var _made := {} ## name: [mesh, places of the joints, bindings], worked out once


static func card(name: String) -> Dictionary:
	if not _cards.has(name):
		var f := DIR + name + ".json"
		_cards[name] = JSON.parse_string(FileAccess.get_file_as_string(f)) if FileAccess.file_exists(f) else {}
	return _cards[name]


static func roles() -> Dictionary:
	return card("_roles")


## Who plays `who`: {"body": file in cast, "tall": metres, "is": whose card}. Empty if nobody does.
static func of(who: String) -> Dictionary:
	var role: Dictionary = roles().plays.get(who, {})
	var name: String = role.get("is", who)
	var c := card(name)
	if c.is_empty() or not c.has("tall"):
		return {}
	return {"is": name, "body": role.get("body", c.get("body", name)), "tall": float(role.get("tall", c.tall))}


## The name on the card of a body file: "res://slice/poly/cast/rama_empty.json" is "rama".
static func name_of(file: String) -> String:
	return file.get_file().get_basename().trim_suffix("_empty")


static var old := "old-bodies" in OS.get_cmdline_user_args() ## the bodies before the artist came, to compare


static func has_model(name: String) -> bool:
	return not old and not name.ends_with("_bare") and ResourceLoader.exists(DIR + String(card(name).get("model", name)) + ".glb")


## Dresses the game's bones in the artist's model.
static func put(skel: Skeleton3D, name: String, hands := []) -> MeshInstance3D:
	for n: String in card(name).get("extra", []): # joints that only this model has (trial): forearm twist, pads, hair
		if skel.find_bone(n) < 0:
			var side := n.right(2)
			var up := "DEF-head"
			if n.begins_with("DEF-forearm_twist"):
				up = "DEF-forearm" + side
			elif n.begins_with("pad"):
				up = "DEF-shoulder" + side
			elif n.begins_with("hpad"):
				up = "DEF-hips"
			elif not n.ends_with(".01"):
				up = n.left(-2) + "%02d" % (int(side) - 1)
			var b := skel.add_bone(n)
			skel.set_bone_parent(b, skel.find_bone(up))
			skel.reset_bone_pose(b)
	if not _made.has(name):
		_made[name] = _fit(skel, name)
	var m: Dictionary = _made[name]
	for i in skel.get_bone_count(): # the joints go where this body has them
		if m.places.has(i):
			var up := skel.get_bone_parent(i)
			var rest := skel.get_bone_rest(i)
			rest.origin = (skel.get_bone_global_rest(up).affine_inverse() if up >= 0 else Transform3D()) * (m.places[i] as Vector3)
			skel.set_bone_rest(i, rest)
			skel.set_bone_pose_position(i, rest.origin)
	skel.motion_scale = m.stride
	skel.set_meta("held", m.held)
	skel.set_meta("trial", m.trial)
	if m.has("shaftR"):
		skel.set_meta("shaft", m.shaftR)
	if m.bow_turn != 0.0: # his hand is made for a bow turned a little, so that the string passes the wrist
		skel.set_meta("bow_turn", m.bow_turn)
	skel.set_meta("who", name)
	PolyFingers.fit(skel, {"fingers": m.fingers, "bends": m.bends}, hands)
	var skin := Skin.new()
	for b in m.binds:
		var i := PolyPad.joint(skel, b[0]) if String(b[0]).begins_with("pad.") else skel.find_bone(b[0])
		skin.add_named_bind(b[0], skel.get_bone_global_rest(i).affine_inverse() * (b[1] as Transform3D))
	var out := MeshInstance3D.new()
	out.name = "PolyBody"
	out.mesh = m.mesh
	out.skin = skin
	skel.add_child(out)
	out.skeleton = NodePath("..")
	out.extra_cull_margin = 1.0
	SliceFace.give(skel, out)
	if name != "kumbhakarna": # he is climbed
		SliceClear.give(skel, name)
	return out


## Our bone for each of theirs that we know: {our name: their number}.
static func known(their: Skeleton3D) -> Dictionary:
	var plain := {}
	for i in their.get_bone_count():
		var n := String(their.get_bone_name(i))
		plain[n] = i
		plain[_plain(n)] = i
	var out := {}
	var take := func(ours: String, names: Array) -> void:
		for n in names:
			if plain.has(n) and not plain[n] in out.values():
				out[ours] = plain[n]
				return
	for i in their.get_bone_count(): # ours by their own names, and what only we have: tail, cloth, pads
		var n := String(their.get_bone_name(i)).replace("_L", ".L") if String(their.get_bone_name(i)).begins_with("DEF") else String(their.get_bone_name(i))
		if n.begins_with("DEF-") or n.begins_with("tail") or n.begins_with("cloth_") or n.begins_with("pad") or n.begins_with("hpad") or n.begins_with("swing_"):
			for sign_ in ["_L", "_R"]:
				if n.ends_with(sign_):
					n = n.trim_suffix(sign_) + "." + sign_[1]
			out[_dotted(n)] = i
	for ours in OTHER_NAMES:
		if ours in ["DEF-hips", "DEF-neck", "DEF-head"] or ours.begins_with("DEF-spine"):
			if not out.has(ours):
				take.call(ours, OTHER_NAMES[ours])
			continue
		for s in [["L", "left", "l"], ["R", "right", "r"]]:
			var finger: bool = ours.trim_prefix("DEF-") in FINGERS
			for j in (["01", "02", "03"] if finger else [""]):
				var full: String = ours + ("." + j if finger else "") + "." + s[0]
				if out.has(full):
					continue
				var names := []
				for n in OTHER_NAMES[ours]:
					for num in ([j, j.right(1), ["proximal", "intermediate", "distal"][int(j) - 1]] if finger else [""]):
						names.append_array([s[1] + n + num, n + num + s[2], n + num + s[1]])
				take.call(full, names)
	return out


static func _plain(n: String) -> String:
	var out := ""
	for c in n.to_lower().replace("mixamorig", ""):
		if c in "abcdefghijklmnopqrstuvwxyz0123456789":
			out += c
	return out


## "DEF-spine_001" and "tail_01" as some tools write our names: with the dot again.
static func _dotted(n: String) -> String:
	var r := RegEx.create_from_string("_(\\d+)")
	return r.sub(n, ".$1", true)


## Works out how the model lies on our bones: where its joints go, and how each of its parts
## is carried from the pose it was made in to the pose our bones rest in.
static func _fit(skel: Skeleton3D, name: String) -> Dictionary:
	var c := card(name)
	var scene := (load(DIR + String(c.get("model", name)) + ".glb") as PackedScene).instantiate() as Node3D
	var their: Skeleton3D = SliceActor._find(scene, "Skeleton3D")
	assert(their != null, "%s.glb has no bones" % name)
	var into := _in_scene(their, scene)
	var have := known(their)
	for n in ["DEF-hips", "DEF-head", "DEF-upper_arm.L", "DEF-hand.L", "DEF-thigh.L", "DEF-foot.L", "DEF-upper_arm.R", "DEF-hand.R", "DEF-thigh.R", "DEF-foot.R"]:
		if not have.has(n):
			push_error("%s.glb: no bone for %s (docs/CHARACTERS.md lists the names)" % [name, n])
	# all in one mesh, in the pose it was made in, on the ground, looking to +Z
	var at := func(ours: String) -> Vector3: return into * their.get_bone_global_rest(have[ours]).origin
	var face := Basis()
	var across: Vector3 = at.call("DEF-upper_arm.L") - at.call("DEF-upper_arm.R")
	if across.x < 0.0:
		face = Basis(Vector3.UP, PI)
	var low := INF
	for m: MeshInstance3D in SliceActor._all(scene, "MeshInstance3D"):
		if m.skin:
			low = minf(low, (_whole(m, their, into)).position.y)
	var ours_at := func(n: String) -> Vector3: return skel.get_bone_global_rest(skel.find_bone(n)).origin
	var up: float = (ours_at.call("DEF-head").y + 0.012) / maxf(at.call("DEF-head").y - low, 0.01) * float(c.get("size", 1.0))
	var whole := Transform3D(face.scaled(Vector3.ONE * up), Vector3(0, -low * up, 0)) * into
	var was := {} # where each joint is in the model, in our size
	for n in have:
		was[n] = whole * their.get_bone_global_rest(have[n]).origin
	# one by one down from the hips: limbs keep their own length and take our direction
	var place := {}
	var turn := {}
	for i in skel.get_bone_count():
		var n := String(skel.get_bone_name(i))
		var p := skel.get_bone_parent(i)
		var pn := String(skel.get_bone_name(p)) if p >= 0 else ""
		var our := skel.get_bone_global_rest(i).origin
		var our_up := skel.get_bone_global_rest(p).origin if p >= 0 else Vector3.ZERO
		var pt: Basis = turn.get(pn, Basis())
		if n == "root":
			place[n] = Vector3.ZERO
			turn[n] = Basis()
			continue
		if was.has(n) and was.has(pn):
			place[n] = place[pn] + pt * (was[n] - was[pn])
		elif was.has(n) and place.has(pn): # the bone between is missing in theirs
			var q := p
			while q >= 0 and not was.has(String(skel.get_bone_name(q))):
				q = skel.get_bone_parent(q)
			var qn := String(skel.get_bone_name(q)) if q >= 0 else ""
			place[n] = place[qn] + turn[qn] * (was[n] - was[qn]) if q >= 0 else was[n]
		else: # none of theirs: it keeps its place beside the bone above it
			place[n] = place[pn] + (our - our_up) * up_size(skel, was)
		turn[n] = _turn(skel, n, was, pt)
	# on the ground: his soles where they were made, his hips over his feet
	var foot: float = (was["DEF-foot.L"].y + was["DEF-foot.R"].y - place["DEF-foot.L"].y - place["DEF-foot.R"].y) * 0.5
	var hips: Vector3 = ours_at.call("DEF-hips")
	var stride: float = (place["DEF-hips"].y + foot) / hips.y
	var move := Vector3(-place["DEF-hips"].x, foot, hips.z * stride - place["DEF-hips"].z)
	var out := {"places": {}, "stride": stride, "fingers": {}, "bends": {}, "binds": [], "held": {}, "bow_turn": deg_to_rad(c.get("bow_turn", 0.0))}
	for n in place:
		if n != "root":
			place[n] += move
		out.places[skel.find_bone(n)] = place[n]
	var hero: Dictionary = PolyAngada._data("res://slice/poly/cast/angada_empty.json") # how a hand closes, bone by bone
	for n in hero.fingers:
		out.fingers[n] = [place[n].x, place[n].y, place[n].z]
	out.bends = hero.bends
	for s in ["L", "R"]: # where the fist closes: as in Angada's, by the size of this hand
		var hand: float = (place["DEF-f_middle.01." + s] - place["DEF-hand." + s]).length() / 0.11
		var h: Array = c.held[s] if c.has("held") else [hero.held[s][0] * hand, hero.held[s][1] * hand, hero.held[s][2] * hand]
		out.held[s] = h
	for s in ["L", "R"]:
		if have.has("pad." + s):
			turn["pad." + s] = (turn["DEF-shoulder." + s] as Basis).slerp(turn["DEF-upper_arm." + s], PolyPad.FOLLOWS)
			place["pad." + s] = place["DEF-upper_arm." + s]
			was["pad." + s] = was["DEF-upper_arm." + s]
	# every part of it, bound to our bones
	var name_at := {} # their bone: ours, or the nearest of ours above it (hair, a cape)
	for n in have:
		if place.has(n):
			name_at[have[n]] = n
	for i in their.get_bone_count():
		var q := i
		while q >= 0 and not name_at.has(q):
			q = their.get_bone_parent(q)
		name_at[i] = name_at[q] if q >= 0 else "DEF-hips"
	var mesh := ArrayMesh.new()
	var binds := []
	var shapes := [] # of his face: blink, open, brows
	for m: MeshInstance3D in SliceActor._all(scene, "MeshInstance3D"):
		for i in m.mesh.get_blend_shape_count() if m.mesh is ArrayMesh else 0:
			if not m.mesh.get_blend_shape_name(i) in shapes:
				shapes.append(m.mesh.get_blend_shape_name(i))
				mesh.blend_shape_mode = m.mesh.blend_shape_mode
	for n in shapes:
		mesh.add_blend_shape(n)
	for m: MeshInstance3D in SliceActor._all(scene, "MeshInstance3D"):
		if m.mesh == null:
			continue
		var first := binds.size()
		if m.skin:
			for b in m.skin.get_bind_count():
				var i := their.find_bone(m.skin.get_bind_name(b)) if m.skin.get_bind_name(b) != &"" else m.skin.get_bind_bone(b)
				var n: String = name_at[i]
				var carry := Transform3D(turn[n], place[n] - turn[n] * (was[n] as Vector3))
				binds.append([n, carry * whole * their.get_bone_global_rest(i) * m.skin.get_bind_pose(b)])
		else: # something hung on one bone: a crown, a pendant
			var n := "DEF-head"
			var x := _in_scene(m, scene)
			if m.get_parent() is BoneAttachment3D:
				var i := their.find_bone((m.get_parent() as BoneAttachment3D).bone_name)
				n = name_at.get(i, n)
				x = into * their.get_bone_global_rest(i) * m.transform
			var carry := Transform3D(turn[n], place[n] - turn[n] * (was[n] as Vector3))
			binds.append([n, carry * Transform3D(face.scaled(Vector3.ONE * up), Vector3(0, -low * up, 0)) * x])
		for k in m.mesh.get_surface_count():
			var a := m.mesh.surface_get_arrays(k)
			if c.has("without"):
				_leave_out(a, c.without)
			var count: int = a[Mesh.ARRAY_VERTEX].size()
			var flags := 0
			if a[Mesh.ARRAY_BONES] == null or not m.skin:
				var ix := PackedInt32Array()
				var w := PackedFloat32Array()
				for v in count:
					ix.append_array([first, 0, 0, 0])
					w.append_array([1.0, 0.0, 0.0, 0.0])
				a[Mesh.ARRAY_BONES] = ix
				a[Mesh.ARRAY_WEIGHTS] = w
			else:
				var ix: PackedInt32Array = a[Mesh.ARRAY_BONES]
				for v in ix.size():
					ix[v] += first
				a[Mesh.ARRAY_BONES] = ix
				if ix.size() == count * 8:
					flags = Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, _shaped(m.mesh, k, a, shapes, mesh.blend_shape_mode), {}, flags)
			var mat := m.get_active_material(k)
			mesh.surface_set_material(mesh.get_surface_count() - 1, mat if mat else StandardMaterial3D.new())
	out.binds = binds
	out.mesh = mesh
	out.trial = {"have": have, "turn": turn, "place": place, "was": was, "whole": whole}
	if c.has("fist"): # told in the model's own axes, in the pose it was made in
		for s in ["L", "R"]:
			var b: Basis = turn["DEF-hand." + s] * whole.basis
			var f: Array = c.fist[s]
			var v := b * Vector3(f[0][0], f[0][1], f[0][2])
			out.held[s] = [v.x, v.y, v.z]
			out["shaft" + s] = (b * Vector3(f[1][0], f[1][1], f[1][2])).normalized()
	scene.free()
	return out


## The model without one thing it wears: "without" on a card is {"above": metres in the model's own size, "colours": [[u, v], ...]
## on its little palette}. Only what is of these colours and as high as that is left out, so hair and skin stay.
static func _leave_out(a: Array, w: Dictionary) -> void:
	var at: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var out := PackedInt32Array()
	for i in range(0, ix.size(), 3):
		var c := uv[ix[i]]
		if minf(minf(at[ix[i]].y, at[ix[i + 1]].y), at[ix[i + 2]].y) > float(w.above) and w.colours.any(func(q): return absf(q[0] - c.x) < 0.02 and absf(q[1] - c.y) < 0.02):
			continue
		out.append_array([ix[i], ix[i + 1], ix[i + 2]])
	a[Mesh.ARRAY_INDEX] = out


## One part of the model in every shape of the face; what has none of them stays as it is.
static func _shaped(m: Mesh, k: int, a: Array, shapes: Array, mode: int) -> Array[Array]:
	var out: Array[Array] = []
	var theirs: Array = m.surface_get_blend_shape_arrays(k) if not shapes.is_empty() else []
	for n in shapes:
		var b := []
		b.resize(Mesh.ARRAY_MAX if theirs.is_empty() else theirs[0].size())
		var i := -1
		for j in m.get_blend_shape_count() if m is ArrayMesh else 0:
			if m.get_blend_shape_name(j) == n:
				i = j
		for c in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TANGENT]:
			if a[c] == null:
				continue
			b[c] = theirs[i][c] if i >= 0 else a[c].duplicate()
			if i < 0 and mode == Mesh.BLEND_SHAPE_MODE_RELATIVE:
				b[c].fill(0.0 if c == Mesh.ARRAY_TANGENT else Vector3.ZERO)
		out.append(b)
	return out


## How this body compares with ours in size, for what it has no bones for.
static func up_size(skel: Skeleton3D, was: Dictionary) -> float:
	return was["DEF-hips"].y / skel.get_bone_global_rest(skel.find_bone("DEF-hips")).origin.y


## How a part must be turned to come from the pose it was made in into the pose our bones rest in.
static func _turn(skel: Skeleton3D, n: String, was: Dictionary, above: Basis) -> Basis:
	var rest := func(b: String) -> Vector3: return skel.get_bone_global_rest(skel.find_bone(b)).origin
	var side := n.right(2)
	var kind := n.trim_suffix(side)
	if LIMBS.has(kind) and was.has(n) and was.has(LIMBS[kind] + side):
		var to: String = LIMBS[kind] + side
		var mine: Vector3 = above * (was[to] - was[n])
		return Basis(Quaternion(mine.normalized(), (rest.call(to) - rest.call(n)).normalized())) * above
	if kind == "DEF-hand":
		var a := ["DEF-f_middle.01" + side, "DEF-f_index.01" + side, "DEF-f_pinky.01" + side]
		if was.has(a[0]) and was.has(a[1]) and was.has(a[2]) and was.has(n):
			return _frame(rest.call(a[0]) - rest.call(n), rest.call(a[1]) - rest.call(a[2])) * _frame(was[a[0]] - was[n], was[a[1]] - was[a[2]]).transposed()
	if kind == "DEF-foot" and was.has(n) and was.has("DEF-toe" + side): # flat on the ground, the toes where ours point
		var f: Vector3 = (was["DEF-toe" + side] - was[n]) * Vector3(1, 0, 1)
		var g: Vector3 = (rest.call("DEF-toe" + side) - rest.call(n)) * Vector3(1, 0, 1)
		return Basis(Quaternion(f.normalized(), g.normalized()))
	if n.begins_with("tail.") or n.begins_with("cloth_"):
		var next := n.left(-2) + "%02d" % (int(n.right(2)) + 1)
		if was.has(n) and was.has(next) and skel.find_bone(next) >= 0:
			return Basis(Quaternion((was[next] - was[n]).normalized(), (rest.call(next) - rest.call(n)).normalized()))
	return above


static func _frame(along: Vector3, side: Vector3) -> Basis:
	var x := along.normalized()
	var z := (side - x * x.dot(side)).normalized()
	return Basis(x, z.cross(x), z)


static func _in_scene(n: Node3D, scene: Node) -> Transform3D:
	var x := Transform3D()
	var p: Node = n
	while p is Node3D:
		x = (p as Node3D).transform * x
		if p == scene:
			break
		p = p.get_parent()
	return x


## The box round a skinned mesh as it stands in the pose it was made in.
static func _whole(m: MeshInstance3D, their: Skeleton3D, into: Transform3D) -> AABB:
	var i := their.find_bone(m.skin.get_bind_name(0)) if m.skin.get_bind_name(0) != &"" else m.skin.get_bind_bone(0)
	return into * their.get_bone_global_rest(i) * m.skin.get_bind_pose(0) * m.mesh.get_aabb()
