class_name SliceVanara
extends SliceActor
## One of Angada's people: a furred body made by tools/rakshasa/vanaras.py, a
## tail that moves by itself, eyes that follow whoever he talks to. Used for
## everyone in slice/stories and for the captive scouts.

const DIR := "res://slice/assets/vanara/"
## body, how long the tail is, the colour of its fur
const LOOKS := {
	"chapala": {"body": "chapala", "tail": 0.95, "fur": Color(0.36, 0.2, 0.115)},
	"runner": {"body": "runner", "tail": 0.85, "fur": Color(0.43, 0.29, 0.18)},
	"hanuman": {"body": "hanuman", "tail": 1.15, "fur": Color(0.5, 0.29, 0.115)},
	"jambavan": {"body": "jambavan", "tail": 0.14, "fur": Color(0.08, 0.058, 0.046)}, # the king of the bears
	"king": {"body": "king", "tail": 1.1, "fur": Color(0.55, 0.32, 0.12)}, # Vali, and Sugriva after him
	"queen": {"body": "queen", "tail": 0.95, "fur": Color(0.45, 0.25, 0.12)},
	"prince": {"body": "prince", "bare": true}, # Rama and Lakshmana: people, without fur or tail
	"lady": {"body": "lady", "bare": true},
	# rakshasas who talk: kind from slice/rakshasa.gd KINDS
	"ravana": {"rakshasa": "archer", "tall": 1.42, "heads": true, "room": 1.25, "tint": Color(0.7, 0.48, 0.42), "bare": true},
	"indrajit": {"rakshasa": "archer", "tall": 1.12, "tint": Color(0.6, 0.68, 0.85), "bare": true},
	"general": {"rakshasa": "brute", "tall": 1.0, "tint": Color(0.85, 0.7, 0.6), "bare": true},
	"kumbhakarna": {"rakshasa": "brute", "tall": 4.4, "tint": Color(0.75, 0.6, 0.5), "bare": true},
	"rakshasa": {"rakshasa": "warrior", "tall": 1.0, "tint": Color.WHITE, "bare": true},
	"vulture": {"bird": 1.06, "own": "vulture", "bare": true}, # Sampati: tools/animals/vulture.py
	"garuda": {"bird": 1.9, "own": "garuda", "bare": true}, # tools/animals/garuda.py
	"parrot": {"bird": 1.15, "own": "parrot", "bare": true}, # Shuka, when he flies: tools/animals/parrot.py
}
const FAR := 4 ## layers of fur when seen from the game's camera
const NEAR := 14 ## and when the camera leans in for a talk

static var _tail_mesh: ArrayMesh

var look := "runner"
var tint := Color.WHITE
var eyes: SliceLookMod
var stride := 3.6 ## metres a second at which his feet do not slide in "Jog_Fwd"
var _furs: Array[MeshInstance3D] = []
var _tail: Node3D
var _layers := 0
var manner := "" ## whose own way of moving he has (slice/anim/manners.gd); "": everybody's
var armed := false ## holds his weapon: then he stands, walks and runs with it
var _now_and_then := 6.0 ## seconds until he does something of his own while he stands
var _fresh := true ## has not stood yet: a crowd must not breathe all at once
var _stick: Node3D ## the walking stick in his hand
var _prop: Node3D ## a flute, a drum
var _prop_is := ""
var _since := 0.0
var bears: SliceVanara ## whom he carries in his arms
var _laid: Node3D ## and the same on the ground beside him
var _asked := "" ## what the game last asked him to play
var wakeful := false ## one whose steps are felt even when nobody sees him
var dozing := false
var bare: bool: ## a person: no fur, no tail
	get: return LOOKS.get(look, {}).get("bare", false)
var _path: Array = []
var _t := 0.0
var _gone := Callable()


func setup(look_ := "runner", tint_ := Color.WHITE) -> void:
	look = look_
	tint = tint_
	if PolyGame.on and PolyGame.embody(self):
		return
	if LOOKS[look].has("bird"):
		_bird(LOOKS[look].bird, LOOKS[look].get("own", "eagle"))
		return
	if LOOKS[look].has("rakshasa"):
		_demon(LOOKS[look])
		return
	var body: String = LOOKS[look].body
	model = (load(DIR + body + ".glb") as PackedScene).instantiate()
	add_child(model)
	skel = _find(model, "Skeleton3D")
	for m in _all(model, "MeshInstance3D"):
		meshes.append(m)
		var skin: bool = m.name.begins_with("Body")
		for s in m.mesh.get_surface_count():
			m.set_surface_override_material(s, skin_mat(body, tint) if skin else SliceRakshasa.gear_mat())
	anim = AnimationPlayer.new()
	model.add_child(anim)
	if body == "lady":
		_veil(Color(0.72, 0.16, 0.08) if tint == Color.WHITE else Color.from_hsv(fposmod(tint.r * 7.0 + tint.b * 3.0, 1.0), 0.62, 0.6))
	if SliceRakshasa.clips(skel, body):
		anim.add_animation_library("", SliceRakshasa.clips(skel, body))
	eyes = SliceLookMod.new()
	skel.add_child(eyes)
	var att := BoneAttachment3D.new()
	att.bone_name = "DEF-hips"
	skel.add_child(att)
	_tail = Node3D.new()
	att.add_child(_tail)
	near(false)
	play_clip("Idle")


func _demon(l: Dictionary) -> void:
	var kind: Dictionary = SliceRakshasa.KINDS[SlicePlan.rakshasa(l.rakshasa)]
	model = (load(SliceRakshasa.DIR + kind.body + ".glb") as PackedScene).instantiate()
	model.scale = Vector3.ONE * float(l.tall)
	add_child(model)
	skel = _find(model, "Skeleton3D")
	for m in _all(model, "MeshInstance3D"):
		meshes.append(m)
	var col: Color = l.tint * tint
	SliceRakshasa.dress(meshes, kind.body, col)
	anim = AnimationPlayer.new()
	model.add_child(anim)
	anim.add_animation_library("", SliceRakshasa.clips(skel, kind.body))
	eyes = SliceLookMod.new()
	skel.add_child(eyes)
	if l.get("heads", false):
		SliceRakshasa.ten_heads(meshes, skel, kind.body, col)
	play_clip("Idle")


const BIRD_CLIPS := {
	"eagle": {"Idle": "idle", "Idle_Talking": "idle", "Crouch_Idle": "idle", "Jog_Fwd": "hop", "Walk": "hop", "Leap_Fly": "flap", "fly": "glide", "flap": "flap"},
	"garuda": {"Idle": "idle", "Idle_Talking": "idle", "Crouch_Idle": "bow", "Walk": "idle", "Jog_Fwd": "idle", "Leap_Fly": "flap", "fly": "glide", "flap": "flap", "Fixing_Kneeling": "bow"},
	"parrot": {"Idle": "idle", "Idle_Talking": "talk", "Crouch_Idle": "idle", "Jog_Fwd": "hop", "Walk": "hop", "Leap_Fly": "flap", "fly": "glide", "flap": "flap"},
	"vulture": {"Idle": "idle", "Idle_Talking": "talk", "Crouch_Idle": "crouch", "Jog_Fwd": "walk", "Walk": "walk", "Leap_Fly": "flap", "fly": "glide", "flap": "flap", "Fixing_Kneeling": "bow"},
}


## One of the great birds, on his own feet.
func _bird(size: float, kind: String) -> void:
	model = (load("res://slice/assets/wildlife/%s.glb" % kind) as PackedScene).instantiate()
	model.scale = Vector3.ONE * size
	add_child(model)
	skel = _find(model, "Skeleton3D")
	for m in _all(model, "MeshInstance3D"):
		meshes.append(m)
		if kind == "eagle":
			var mat := (m.mesh.surface_get_material(0) as BaseMaterial3D).duplicate() as BaseMaterial3D
			mat.albedo_color = tint
			mat.roughness = 0.9
			m.set_surface_override_material(0, mat)
		else: # made in flat planes, with his colours on the points
			m.set_meta("dressed", true)
			var own := ShaderMaterial.new()
			own.shader = load("res://slice/poly/poly_body.gdshader")
			own.set_shader_parameter("noise_tex", SliceRakshasa.noise())
			own.set_shader_parameter("rough", 0.86)
			own.set_shader_parameter("tint", Color.WHITE)
			m.set_surface_override_material(0, own)
	anim = _find(model, "AnimationPlayer")
	anim_names = BIRD_CLIPS[kind].duplicate()
	if kind == "vulture":
		stride = 0.84 * size
	for c in anim.get_animation_list():
		if c != "grow":
			anim.get_animation(c).loop_mode = Animation.LOOP_LINEAR
	eyes = SliceLookMod.new()
	if skel.find_bone("DEF-head") >= 0:
		skel.add_child(eyes)
	else:
		add_child(eyes) # a small bird turns his whole self
	play_clip("Idle")


static func skin_mat(body: String, tint_: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://slice/rakshasa_skin.gdshader")
	m.set_shader_parameter("albedo_tex", load(DIR + body + "_skin.png"))
	m.set_shader_parameter("normal_tex", load(DIR + body + "_normal.png"))
	m.set_shader_parameter("noise_tex", SliceRakshasa.noise())
	m.set_shader_parameter("tint", tint_)
	if body in ["prince", "lady"]:
		m.set_shader_parameter("bumps", 0.3)
	return m


## The end of her sari, drawn over her hair and falling down her back. It is
## one cloth that follows head, shoulders and hips.
func _veil(col: Color) -> void:
	# height, half width, how far back, how far forward, how much of the circle it closes (radians each side of the back)
	var cut := [[1.672, 0.01, -0.02, 0.03, 3.0], [1.665, 0.06, 0.045, 0.085, 2.6], [1.635, 0.092, 0.085, 0.11, 2.25], [1.58, 0.112, 0.11, 0.12, 2.0], [1.52, 0.118, 0.115, 0.115, 1.85], [1.45, 0.12, 0.12, 0.1, 1.8],
		[1.395, 0.165, 0.13, 0.1, 1.75], [1.35, 0.235, 0.145, 0.1, 1.65], [1.26, 0.262, 0.165, 0.09, 1.45], [1.1, 0.25, 0.17, 0.08, 1.3], [0.9, 0.24, 0.18, 0.06, 1.2], [0.7, 0.26, 0.2, 0.05, 1.15]]
	var bones := [skel.find_bone("DEF-head"), skel.find_bone("DEF-spine.003"), skel.find_bone("DEF-hips")]
	const N := 32
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r: Array in cut:
		var y: float = r[0]
		var head := smoothstep(1.4, 1.5, y)
		var hips := smoothstep(1.15, 0.85, y)
		for i in N + 1:
			var a: float = lerpf(-r[4], r[4], float(i) / N)
			var fold := 1.0 + 0.045 * sin(a * 9.0) * smoothstep(1.5, 1.0, y)
			var deep: float = r[2] if cos(a) > 0.0 else r[3]
			st.set_uv(Vector2(float(i) / N, y))
			st.set_bones(PackedInt32Array([bones[0], bones[1], bones[2], 0]))
			st.set_weights(PackedFloat32Array([head, (1.0 - head) * (1.0 - hips), hips, 0.0]))
			st.add_vertex(Vector3(sin(a) * r[1] * fold, y, -cos(a) * deep * fold + 0.028 * head))
	for j in cut.size() - 1:
		for i in N:
			var q := j * (N + 1) + i
			for k in [q, q + N + 1, q + 1, q + 1, q + N + 1, q + N + 2]:
				st.add_index(k)
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.name = "Veil"
	m.mesh = st.commit()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://slice/theatre/veil.gdshader")
	mat.set_shader_parameter("cloth", col)
	m.material_override = mat
	skel.add_child(m)
	m.skin = skel.create_skin_from_rest_transforms()
	m.skeleton = NodePath("..")


## Thick fur costs much and shows only close by.
func near(yes: bool) -> void:
	var n := NEAR if yes else FAR
	if n == _layers:
		return
	_layers = n
	if bare or has_meta("poly"):
		return
	for f in _furs:
		f.queue_free()
	_furs.clear()
	var body: String = LOOKS[look].body
	var tex: Texture2D = load(DIR + body + "_skin.png")
	for i in n + 1:
		var m := ShaderMaterial.new()
		m.shader = load("res://slice/vanara_fur.gdshader")
		m.set_shader_parameter("layer", float(i) / n)
		m.set_shader_parameter("albedo_tex", tex)
		m.set_shader_parameter("tint", tint)
		if i > 0:
			for b in meshes:
				if b.name.begins_with("Body"):
					var f := MeshInstance3D.new()
					f.mesh = b.mesh
					f.skin = b.skin
					f.material_override = m
					f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					f.lod_bias = 4.0 if yes else 0.6
					b.add_sibling(f)
					f.transform = b.transform
					f.skeleton = b.skeleton
					_furs.append(f)
		var t := MeshInstance3D.new()
		t.mesh = tail_mesh()
		var tm: ShaderMaterial = m.duplicate()
		tm.set_shader_parameter("tail", LOOKS[look].tail)
		tm.set_shader_parameter("tail_col", LOOKS[look].fur)
		tm.set_shader_parameter("phase", float(get_instance_id() % 7))
		t.material_override = tm
		t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if i == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		t.custom_aabb = AABB(Vector3(-1, -1, -1.4), Vector3(2, 2, 1.8))
		_tail.add_child(t)
		_furs.append(t)


## A straight tail; vanara_fur.gdshader bends it. Vertex: x, y which way out, z how thick there.
static func tail_mesh() -> ArrayMesh:
	if _tail_mesh:
		return _tail_mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const RINGS := 28
	const SIDES := 9
	for j in RINGS + 1:
		var s := j / float(RINGS)
		var thick := lerpf(0.028, 0.013, s) * (1.0 if j < RINGS else 0.05)
		var long := lerpf(0.3, 0.24, s) + 0.75 * smoothstep(0.72, 0.9, s) * (1.0 - smoothstep(0.97, 1.0, s) * 0.5)
		for i in SIDES + 1:
			var a := TAU * i / SIDES
			st.set_uv(Vector2(i / float(SIDES), s))
			st.set_color(Color(long, 0, 0))
			st.set_normal(Vector3(cos(a), sin(a), 0))
			st.add_vertex(Vector3(cos(a), sin(a), thick))
	for j in RINGS:
		for i in SIDES:
			var q := j * (SIDES + 1) + i
			for k in [q, q + 1, q + SIDES + 1, q + 1, q + SIDES + 2, q + SIDES + 1]:
				st.add_index(k)
	_tail_mesh = st.commit()
	return _tail_mesh


## Nobody sees him: his body rests, while he goes on with what he does. The bones of a
## crowd cost more time than everything else in a big camp.
const COMMON := {"Walk": 1.4, "Walk_Formal": 1.4, "Jog_Fwd": 3.6, "Polearm_Run": 3.6, "Crouch_Fwd": 1.9} ## metres a second at which everybody's feet do not slide
const ARMED := {"Idle": "Arms_Idle", "Walk": "Arms_Walk", "Walk_Formal": "Arms_Walk", "Jog_Fwd": "Arms_Run"}


## From his soles to the crown of his head, standing straight, in metres.
func tall() -> float:
	return model.scale.y * PolyDemon.MAN if PolyGame.on and model else 1.75


## He takes somebody in his arms: that one lies across them wherever he goes ("Bear", "Bear_Walk" for himself), until put_down.
func carry(who_: SliceVanara, clip := "Borne") -> void:
	bears = who_
	who_.play_clip(clip, 0.3)


## Lays him down before his feet, still in the clip he was in; whoever calls this gives him the next one.
func put_down() -> SliceVanara:
	var o := bears
	bears = null
	return o


## Both hands under him: one behind his back, one under his knees, his head at the left shoulder.
func _bear() -> void:
	if not is_instance_valid(bears):
		bears = null
		return
	var hands := Vector3.ZERO
	for s in ["L", "R"]:
		hands += skel.global_transform * skel.get_bone_global_pose(skel.find_bone("DEF-hand." + s)).origin * 0.5
	bears.global_rotation = Vector3(0, global_rotation.y - PI / 2, 0)
	bears.facing = bears.rotation.y
	var under := bears.skel.get_bone_global_pose(bears.skel.find_bone("DEF-spine.001")).origin * 0.5
	for s in ["L", "R"]:
		under += bears.skel.get_bone_global_pose(bears.skel.find_bone("DEF-shin." + s)).origin * 0.25
	bears.global_position += hands + Vector3(0, 0.075, 0) - bears.skel.global_transform * under


## Gives him the clips of `whose` manners (slice/anim/manners.gd), or everybody's. True if there are any.
func take_manner(whose: String) -> bool:
	var common := AngadaLook.clips(skel)
	var own := SliceManners.library(whose, common)
	if anim.has_animation_library(""):
		anim.remove_animation_library("")
	anim.add_animation_library("", own if own else common)
	manner = whose if own else ""
	if _laid:
		_laid.queue_free()
		_laid = null
	var old := skel.get_node_or_null("Stick")
	if old:
		skel.remove_child(old)
		old.queue_free()
	if own and SliceManners.STICKS.has(whose):
		SliceRakshasa.hold(skel, PolyArms.make(SliceManners.STICKS[whose][1]), SliceManners.STICKS[whose][0], 1.0)
		skel.get_child(-1).name = "Stick"
	_stick = skel.get_node_or_null("Stick")
	stop_action()
	_clip = ""
	_fresh = true
	return own != null


## What a movement is done with, the flute or the drum, is there as long as the movement is.
func _with_prop(what: String) -> void:
	if what == _prop_is:
		return
	_prop_is = what
	if _prop and is_instance_valid(_prop):
		_prop.queue_free()
	_prop = null
	match what:
		"flute": # in his right fist
			var o := PolyArms.make("flute")
			SliceRakshasa.hold(skel, o, "R", 1.0)
			_prop = o.get_parent()
			_prop.name = "Prop"
		"drum": # across his lap
			_prop = PolyArms.make("drum")
			model.add_child(_prop)
			_prop.position = Vector3(0, 0.40, 0.27)
		"veena": # across the lap, its neck at the left shoulder
			_prop = SliceStageThings.make("veena")
			model.add_child(_prop)
			_prop.position = Vector3(-0.16, 0.36, 0.30)
			_prop.rotation = Vector3(0, deg_to_rad(12), deg_to_rad(38))


## For some things he needs both hands: then the stick lies beside him.
func _lay_stick(down: bool) -> void:
	if down == (_laid != null):
		_since = 0.0
		return
	_since += get_process_delta_time()
	if not down and _since < 0.35: # his hand is not back at his side yet
		return
	_stick.visible = not down
	if down:
		_laid = PolyArms.make(SliceManners.STICKS[manner][1])
		add_child(_laid)
		var side := -1.0 if SliceManners.STICKS[manner][0] == "R" else 1.0
		_laid.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5).rotated(Vector3.UP, side * 0.25), Vector3(side * 0.52, 0.03, 0.45))
	else:
		_laid.queue_free()
		_laid = null


## The game asks for the clips everybody has; who has manners of his own gives his.
func play_clip(key: String, blend := 0.2, speed := 1.0) -> void:
	if manner == "" or anim == null:
		return super(key, blend, speed)
	_asked = key
	if action != "" and action_left > 0.0 and _own_time():
		if key in ["Idle", "Polearm_Idle"]:
			return
		stop_action() # he goes, or lifts his weapon: no time for that now
		blend = maxf(blend, 0.25)
	var n: String = {"Polearm_Idle": "Idle", "Polearm_Run": "Jog_Fwd"}.get(key, key)
	if n == "Idle_Talking" and SliceManners.STICKS.has(manner): # everybody's clip has no hand on a stick: his own talk
		n = "Talk_1"
	var held: String = ARMED.get(n, "Arms_" + n)
	if armed and anim.has_animation(held):
		n = held
	if anim.has_animation(n) and anim.get_animation(n).has_meta("pace"): # his steps are as long as they are
		speed *= float(COMMON.get(key, 1.4)) / float(anim.get_animation(n).get_meta("pace"))
	super(n, blend, speed)
	if _fresh and _clip == n and n.ends_with("Idle"):
		_fresh = false
		_now_and_then = randf_range(1.5, 11.0)
		anim.seek(randf() * anim.current_animation_length, true)


## How fast a walk or run must play so that his feet do not slide at so many metres a second (for play_clip).
func stride_rate(key: String, speed: float) -> float:
	var big: float = model.global_basis.y.length() if model else 1.0
	return speed / (float(COMMON.get(key, 1.4)) * big)


## His gestures want an empty hand, and he has a weapon in it.
func _full_hands() -> bool:
	return armed and anim.has_animation("Arms_Walk")


## Is he at something that only passes the time or goes with words?
func _own_time() -> bool:
	var a := action.trim_prefix("Arms_")
	return a.begins_with("Idle_") or a.begins_with("Talk_") or a.begins_with("Hear_")


## One of his own small doings: "Idle", "Talk", "Hear". `like`: "Ask", "Loud", or "" for any.
func gesture(kind: String, like := "") -> bool:
	if manner == "" or anim == null or action != "" and not _own_time():
		return false
	if _full_hands(): # only who has learned to do it with the weapon in his hand
		kind = "Arms_" + kind
		if not anim.has_animation(kind + "_1"):
			return false
	var n := "%s_%s" % [kind, like]
	if not anim.has_animation(n):
		var them := []
		for i in range(1, 6):
			if anim.has_animation("%s_%d" % [kind, i]) and "%s_%d" % [kind, i] != get_meta("last_" + kind, ""):
				them.append("%s_%d" % [kind, i])
		if them.is_empty():
			return false
		n = them.pick_random()
	set_meta("last_" + kind, n)
	play_action(n, randf_range(0.94, 1.06), 0.35)
	_now_and_then = randf_range(6.0, 13.0)
	return true


func _doze() -> void:
	var cam := get_viewport().get_camera_3d()
	var off := not wakeful and cam != null and action == "" and _path.is_empty() and cam.global_position.distance_squared_to(global_position) > 200.0 \
		and not get_parent() is SliceScene and not cam.is_position_in_frustum(global_position + Vector3(0, 0.2, 0)) and not cam.is_position_in_frustum(global_position + Vector3(0, 2.0, 0))
	if off != dozing:
		dozing = off
		model.process_mode = Node.PROCESS_MODE_DISABLED if off else Node.PROCESS_MODE_INHERIT


func _process(dt: float) -> void:
	_t += dt
	_doze()
	if dozing:
		return
	if bears:
		_bear()
	if manner != "" and anim.current_animation != "":
		_with_prop(anim.get_animation(anim.current_animation).get_meta("prop", ""))
	if _stick:
		_lay_stick(anim.current_animation != "" and anim.get_animation(anim.current_animation).has_meta("bare"))
	if action != "":
		action_left -= dt
		if action_left <= 0.0:
			action = ""
	elif manner != "" and _asked == "Idle": # nobody stands like a post
		_now_and_then -= dt
		if _now_and_then <= 0.0:
			gesture("Idle")
	if _tail and _tail.is_inside_tree():
		# the tail grows from the hips but hangs as weight tells it to
		var hips := (_tail.get_parent() as Node3D).global_transform
		var yaw := global_rotation.y
		_tail.global_transform = Transform3D(Basis(Vector3.UP, yaw), hips.origin + Basis(Vector3.UP, yaw) * Vector3(0, 0.035, -0.095))
	if not _path.is_empty():
		_leap()


# ------------------------------------------------------------------ through the trees
## Bounds from here to there, over `secs`, after a moment's wait.
func leap(to: Vector3, wait := 0.0, secs := 1.1, then := Callable()) -> void:
	_t = -wait
	_path = [global_position, to, secs]
	_gone = then


func leaping() -> bool:
	return not _path.is_empty()


func _leap() -> void:
	if _t < 0.0:
		return
	var a: Vector3 = _path[0]
	var b: Vector3 = _path[1]
	var k := clampf(_t / float(_path[2]), 0.0, 1.0)
	var run := smoothstep(0.0, 1.0, k)
	global_position = a.lerp(b, run) + Vector3(0, sin(run * PI) * (1.2 + a.distance_to(b) * 0.1), 0)
	var flat := (b - a) * Vector3(1, 0, 1)
	if flat.length() > 0.1:
		facing = lerp_angle(global_rotation.y, atan2(flat.x, flat.z), clampf(get_process_delta_time() * 12.0, 0, 1))
		global_rotation.y = facing
	stop_action()
	play_clip("Leap_Fly", 0.12)
	if k >= 1.0:
		_path.clear()
		if b.y <= a.y:
			play_action("Leap_Land", 1.2, 0.08)
			play_clip("Idle", 0.25)
		if _gone.is_valid():
			_gone.call()


## A freed captive: bows, then is up in the trees and away (used by mission.gd).
func go_free(m: Node, to: Vector3) -> void:
	play_clip("Idle", 0.3)
	var lv: Node = m.lv
	leap(to, 1.6, 1.5, func():
		lv.rustle(to, 1.2)
		queue_free())
