class_name AnimLib
extends RefCounted
## Animation set for every character in the slice.
## Base rig + clips: Quaternius Universal Animation Library 1 (CC0).
## Extra combat clips come from Library 2, which uses an Unreal-style rig;
## they are retargeted onto the Library 1 rig here, once, at start-up.
## Both libraries share the same mannequin mesh and proportions.

const BASE := "res://slice/assets/anim/UAL1.glb"
const EXTRA := "res://slice/assets/anim/UAL2.glb"
const EXTRA_CLIPS := ["Sword_Regular_A", "Sword_Regular_B", "Sword_Regular_C", "Hit_Knockback",
	"Zombie_Idle", "Zombie_Walk_Fwd", "Zombie_Scratch", "OverhandThrow", "Melee_Hook", "Sword_Block",
	"Idle_FoldArms", "Idle_No",
	"Farm_Harvest", "Farm_PlantSeed", "Farm_Watering", "TreeChopping", "Chest_Open", "Idle_Lantern", "Walk_Carry", "Yes", "Idle_Rail", "Idle_Rail_Call", "Consume"] # people at work (extras/doings.gd)
## Climbing, leaping and landing clips from Mesh2Motion (CC0), already moved
## onto this rig by tools/build_moves.gd.
const MOVES := "res://slice/assets/anim/moves.res"

## Blows made pose by pose (slice/anim/blows.gd), baked by tools/forge_moves.gd.
const FORGED := "res://slice/assets/anim/forged.res"

const LOOPS := ["Idle", "Idle_Talking", "Idle_Torch", "Walk", "Walk_Formal", "Jog_Fwd", "Sprint",
	"Crouch_Idle", "Crouch_Fwd", "Spell_Simple_Idle", "Sword_Idle", "Pistol_Idle", "Swim_Idle", "Swim_Fwd",
	"Sitting_Idle", "Sitting_Talking", "Zombie_Idle", "Zombie_Walk_Fwd", "Dance",
	"Leap_Fly", "Perch", "Bound_Run", "Climb_Trunk", "Climb_Wall", "Ledge_Hang", "Freefall", "Leap_Super", "Jump_Air", "Tumble", "Wall_Run",
	"Polearm_Idle", "Polearm_Run", "Dizzy", "Idle_Hurt", "Rope_Hang", "Rope_Swing", "Idle_FoldArms", "Fixing_Kneeling", "Push",
	"Farm_Harvest", "Farm_PlantSeed", "Farm_Watering", "TreeChopping", "Idle_Lantern", "Walk_Carry", "Idle_Rail"]

## UAL2 bone -> UAL1 bone
const MAP := {
	"pelvis": "DEF-hips", "spine_01": "DEF-spine.001", "spine_02": "DEF-spine.002", "spine_03": "DEF-spine.003",
	"neck_01": "DEF-neck", "Head": "DEF-head",
	"clavicle_l": "DEF-shoulder.L", "upperarm_l": "DEF-upper_arm.L", "lowerarm_l": "DEF-forearm.L", "hand_l": "DEF-hand.L",
	"clavicle_r": "DEF-shoulder.R", "upperarm_r": "DEF-upper_arm.R", "lowerarm_r": "DEF-forearm.R", "hand_r": "DEF-hand.R",
	"thigh_l": "DEF-thigh.L", "calf_l": "DEF-shin.L", "foot_l": "DEF-foot.L", "ball_l": "DEF-toe.L",
	"thigh_r": "DEF-thigh.R", "calf_r": "DEF-shin.R", "foot_r": "DEF-foot.R", "ball_r": "DEF-toe.R",
	"index_01_l": "DEF-f_index.01.L", "index_02_l": "DEF-f_index.02.L", "index_03_l": "DEF-f_index.03.L",
	"middle_01_l": "DEF-f_middle.01.L", "middle_02_l": "DEF-f_middle.02.L", "middle_03_l": "DEF-f_middle.03.L",
	"ring_01_l": "DEF-f_ring.01.L", "ring_02_l": "DEF-f_ring.02.L", "ring_03_l": "DEF-f_ring.03.L",
	"pinky_01_l": "DEF-f_pinky.01.L", "pinky_02_l": "DEF-f_pinky.02.L", "pinky_03_l": "DEF-f_pinky.03.L",
	"thumb_01_l": "DEF-thumb.01.L", "thumb_02_l": "DEF-thumb.02.L", "thumb_03_l": "DEF-thumb.03.L",
	"index_01_r": "DEF-f_index.01.R", "index_02_r": "DEF-f_index.02.R", "index_03_r": "DEF-f_index.03.R",
	"middle_01_r": "DEF-f_middle.01.R", "middle_02_r": "DEF-f_middle.02.R", "middle_03_r": "DEF-f_middle.03.R",
	"ring_01_r": "DEF-f_ring.01.R", "ring_02_r": "DEF-f_ring.02.R", "ring_03_r": "DEF-f_ring.03.R",
	"pinky_01_r": "DEF-f_pinky.01.R", "pinky_02_r": "DEF-f_pinky.02.R", "pinky_03_r": "DEF-f_pinky.03.R",
	"thumb_01_r": "DEF-thumb.01.R", "thumb_02_r": "DEF-thumb.02.R", "thumb_03_r": "DEF-thumb.03.R",
}

static var _ready_done := false
static var library: AnimationLibrary
static var hit_times := {} ## clip -> seconds of the fastest hand movement (the impact)


## Call once with a fresh instance of BASE (its AnimationLibrary is shared
## by every instance, so the extra clips appear on all of them).
static func prepare(base_inst: Node) -> void:
	if _ready_done:
		return
	_ready_done = true
	var dst_skel: Skeleton3D = SliceActor._find(base_inst, "Skeleton3D")
	var dst_ap: AnimationPlayer = SliceActor._find(base_inst, "AnimationPlayer")
	var src: Node = (load(EXTRA) as PackedScene).instantiate()
	var src_skel: Skeleton3D = SliceActor._find(src, "Skeleton3D")
	var src_ap: AnimationPlayer = SliceActor._find(src, "AnimationPlayer")
	var lib: AnimationLibrary = dst_ap.get_animation_library("")
	library = lib
	var dst_prefix := str(dst_ap.get_node(dst_ap.root_node).get_path_to(dst_skel))
	var src_prefix := str(src_ap.get_node(src_ap.root_node).get_path_to(src_skel))
	for clip in EXTRA_CLIPS:
		if src_ap.has_animation(clip) and not lib.has_animation(clip):
			lib.add_animation(clip, _retarget(src_ap.get_animation(clip), src_skel, src_prefix, dst_skel, dst_prefix))
	var moves: AnimationLibrary = load(MOVES)
	for clip in moves.get_animation_list():
		if not lib.has_animation(clip):
			lib.add_animation(clip, moves.get_animation(clip))
	var forged: AnimationLibrary = load(FORGED)
	for clip in forged.get_animation_list():
		lib.add_animation(clip, forged.get_animation(clip))
		if SliceBlows.CLIPS[clip].has("hit"):
			hit_times[clip] = SliceBlows.CLIPS[clip].hit
	for a in lib.get_animation_list():
		var res := lib.get_animation(a)
		# Godot strips the "_Loop" suffix on import, so loops are listed by name.
		res.loop_mode = Animation.LOOP_LINEAR if a in LOOPS or SliceBlows.CLIPS.get(a, {}).has("loop") else Animation.LOOP_NONE
		if a.begins_with("Sword") or a.begins_with("Punch") or a.begins_with("Zombie_Scratch") or a in ["Melee_Hook", "OverhandThrow", "Spell_Simple_Shoot", "Air_Slam", "Overhead_Slam", "Jump_Attack", "Two_Hand_Swing", "Spear_Thrust"]:
			hit_times[a] = _impact_time(res, dst_skel, dst_prefix)
	src.free()


## Gives a model rigged with tools/rig_to_ual.py the shared clip library.
static func attach(model: Node) -> AnimationPlayer:
	if not _ready_done:
		var b: Node = (load(BASE) as PackedScene).instantiate()
		prepare(b)
		b.free()
	var ap: AnimationPlayer = SliceActor._find(model, "AnimationPlayer")
	if ap == null:
		ap = AnimationPlayer.new()
		ap.name = "AnimationPlayer"
		model.add_child(ap)
	if ap.has_animation_library(""):
		ap.remove_animation_library("")
	ap.add_animation_library("", library)
	return ap


static func _track_map(anim: Animation, prefix: String) -> Dictionary:
	var rot := {}
	var pos := {}
	for t in anim.get_track_count():
		var p := str(anim.track_get_path(t))
		if not p.begins_with(prefix + ":"):
			continue
		var bone := p.substr(prefix.length() + 1)
		if anim.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			rot[bone] = t
		elif anim.track_get_type(t) == Animation.TYPE_POSITION_3D:
			pos[bone] = t
	return {"rot": rot, "pos": pos}


static func _globals(skel: Skeleton3D, anim: Animation, tm: Dictionary, time: float) -> Array:
	var g: Array = []
	g.resize(skel.get_bone_count())
	for i in skel.get_bone_count():
		var n := skel.get_bone_name(i)
		var q: Quaternion = anim.rotation_track_interpolate(tm.rot[n], time) if tm.rot.has(n) else skel.get_bone_rest(i).basis.get_rotation_quaternion()
		var par := skel.get_bone_parent(i)
		g[i] = (g[par] as Quaternion) * q if par >= 0 else q
	return g


static func _retarget(src_anim: Animation, src_skel: Skeleton3D, src_prefix: String, dst_skel: Skeleton3D, dst_prefix: String) -> Animation:
	var tm := _track_map(src_anim, src_prefix)
	var out := Animation.new()
	out.length = src_anim.length
	var src_rest := []
	for i in src_skel.get_bone_count():
		src_rest.append(src_skel.get_bone_global_rest(i).basis.get_rotation_quaternion())
	var dst_rest := []
	for i in dst_skel.get_bone_count():
		dst_rest.append(dst_skel.get_bone_global_rest(i).basis.get_rotation_quaternion())
	var dst_tracks := {}
	for s in MAP:
		var d: String = MAP[s]
		var di := dst_skel.find_bone(d)
		if di < 0 or src_skel.find_bone(s) < 0:
			continue
		var t := out.add_track(Animation.TYPE_ROTATION_3D)
		out.track_set_path(t, NodePath(dst_prefix + ":" + d))
		dst_tracks[di] = t
	var hips_t := out.add_track(Animation.TYPE_POSITION_3D)
	out.track_set_path(hips_t, NodePath(dst_prefix + ":DEF-hips"))
	var inv_map := {}
	for s in MAP:
		inv_map[dst_skel.find_bone(MAP[s])] = src_skel.find_bone(s)
	var step := 1.0 / 30.0
	var time := 0.0
	var sp := src_skel.find_bone("pelvis")
	var dp := dst_skel.find_bone("DEF-hips")
	while time <= src_anim.length + 0.0001:
		var gs := _globals(src_skel, src_anim, tm, time)
		var gd: Array = []
		gd.resize(dst_skel.get_bone_count())
		for i in dst_skel.get_bone_count():
			var par := dst_skel.get_bone_parent(i)
			var gpar: Quaternion = gd[par] if par >= 0 else Quaternion.IDENTITY
			if inv_map.has(i) and inv_map[i] >= 0:
				var si: int = inv_map[i]
				var delta: Quaternion = (gs[si] as Quaternion) * (src_rest[si] as Quaternion).inverse()
				gd[i] = delta * (dst_rest[i] as Quaternion)
			else:
				gd[i] = gpar * dst_skel.get_bone_rest(i).basis.get_rotation_quaternion()
			if dst_tracks.has(i):
				out.rotation_track_insert_key(dst_tracks[i], time, (gpar.inverse() * (gd[i] as Quaternion)).normalized())
		var p: Vector3 = src_anim.position_track_interpolate(tm.pos["pelvis"], time) if tm.pos.has("pelvis") else src_skel.get_bone_rest(sp).origin
		var off := p - src_skel.get_bone_rest(sp).origin
		out.position_track_insert_key(hips_t, time, dst_skel.get_bone_rest(dp).origin + off)
		time += step
	return out


static func _impact_time(anim: Animation, skel: Skeleton3D, prefix: String) -> float:
	## Time when the right hand moves fastest = the moment the blow lands.
	var tm := _track_map(anim, prefix)
	var hand := skel.find_bone("DEF-hand.R")
	var best := anim.length * 0.45
	var best_v := 0.0
	var prev := Vector3.ZERO
	var t := 0.0
	var step := 1.0 / 60.0
	var first := true
	while t <= anim.length:
		var pos := _bone_pos(skel, anim, tm, t, hand)
		if not first:
			var v := pos.distance_to(prev) / step
			if v > best_v and t > anim.length * 0.15:
				best_v = v
				best = t
		prev = pos
		first = false
		t += step
	return best


static func _bone_pos(skel: Skeleton3D, anim: Animation, tm: Dictionary, time: float, bone: int) -> Vector3:
	var chain: Array[int] = []
	var b := bone
	while b >= 0:
		chain.push_front(b)
		b = skel.get_bone_parent(b)
	var xf := Transform3D()
	for i in chain:
		var n := skel.get_bone_name(i)
		var rest := skel.get_bone_rest(i)
		var q: Quaternion = anim.rotation_track_interpolate(tm.rot[n], time) if tm.rot.has(n) else rest.basis.get_rotation_quaternion()
		var p: Vector3 = anim.position_track_interpolate(tm.pos[n], time) if tm.pos.has(n) else rest.origin
		xf = xf * Transform3D(Basis(q), p)
	return xf.origin
