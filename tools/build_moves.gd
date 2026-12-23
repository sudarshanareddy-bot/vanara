extends SceneTree
## Builds slice/assets/anim/moves.res: the climbing, leaping and landing clips
## from Mesh2Motion (CC0), moved onto the Library 1 rig every character shares.
##   git clone https://github.com/Mesh2Motion/mesh2motion-app <dir>
##   node tools/unpack_meshopt.mjs <dir>/static/assets/human/animations <clips>
##   godot --headless -s res://tools/build_moves.gd -- <clips>

const CLIPS := {
	"climb-pipe": "Climb_Trunk", "climb-wall": "Climb_Wall", "ledge-hang": "Ledge_Hang", "ledge-climb-up": "Ledge_Climb",
	"freefall": "Freefall", "flying-forward-super": "Leap_Super", "jump-running": "Run_Jump", "jump-air": "Jump_Air",
	"land-three-point": "Land_Hero", "backflip": "Backflip", "tumbling": "Tumble", "jump-attack": "Jump_Attack",
	"sword-attack-air-vertical": "Air_Slam", "two-handed-overhead-slam": "Overhead_Slam", "wall-run": "Wall_Run", "power-burst": "Power_Burst",
	"spear-thrust": "Spear_Thrust", "spear-throw": "Spear_Throw", "staff-combo": "Staff_Combo", "staff-spin": "Staff_Spin",
	"two-handed-horizontal-swing": "Two_Hand_Swing", "rope-hang": "Rope_Hang", "rope-swing": "Rope_Swing",
	"kick-spin": "Kick_Spin", "kick-roundhouse": "Kick_Roundhouse", "kick-front": "Kick_Front", "polearm-idle": "Polearm_Idle", "polearm-run": "Polearm_Run",
	"rope-pull": "Rope_Pull",
	"golf-drive": "Golf_Drive", "sword-dash-rm": "Sword_Dash", "knife-throw": "Knife_Throw",
	"death-a": "Death_A", "death-b": "Death_B", "death-c": "Death_C", "dizzy": "Dizzy", "idle-hurt": "Idle_Hurt", "laytoidle": "Get_Up",
}


func _init() -> void:
	var dir: String = OS.get_cmdline_user_args()[0]
	var base: Node = (load(AnimLib.BASE) as PackedScene).instantiate()
	var dst: Skeleton3D = SliceActor._find(base, "Skeleton3D")
	var ap: AnimationPlayer = SliceActor._find(base, "AnimationPlayer")
	var prefix := str(ap.get_node(ap.root_node).get_path_to(dst))
	var lib := AnimationLibrary.new()
	for f in CLIPS:
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		var err := doc.append_from_file(dir.path_join(f + ".glb"), st)
		if err != OK:
			push_error("cannot read " + f)
			continue
		var src := doc.generate_scene(st)
		var sk: Skeleton3D = SliceActor._find(src, "Skeleton3D")
		var sap: AnimationPlayer = SliceActor._find(src, "AnimationPlayer")
		var a := sap.get_animation(sap.get_animation_list()[0])
		var sp := str(sap.get_node(sap.root_node).get_path_to(sk))
		var out := AnimLib._retarget(a, sk, sp, dst, prefix)
		var tm := AnimLib._track_map(a, sp)
		var info := ""
		for b in ["root", "pelvis"]:
			if tm.pos.has(b):
				var lo := Vector3.INF
				var hi := -Vector3.INF
				for k in a.track_get_key_count(tm.pos[b]):
					lo = lo.min(a.track_get_key_value(tm.pos[b], k))
					hi = hi.max(a.track_get_key_value(tm.pos[b], k))
				info += " %s %.2v..%.2v" % [b, lo, hi]
		print(CLIPS[f], " %.2fs" % a.length, info)
		lib.add_animation(CLIPS[f], out)
		src.free()
	base.free()
	print("saved ", ResourceSaver.save(lib, "res://slice/assets/anim/moves.res", ResourceSaver.FLAG_COMPRESS))
	quit()
