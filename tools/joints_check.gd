extends SceneTree
## Can a body do that? Every movement of a rakshasa or boss as the game shows it (with slice/clear.gd at work): how far his
## back, neck and wrists are turned, and whether a hand is pushed about from one picture to the next.
##   godot --headless --fixed-fps 60 -s res://tools/joints_check.gd -- who=r_mahaparshva [only=Boss_Cleave] [all]
## Prints one line per fault and ends with "joints ok" or "joints: n faults" (exit 1). `all`: every movement, faulty or not.

## Degrees a body can do, a little more than an anatomy book says, for this is a fight. "shove": metres a second that
## slice/clear.gd moves a hand which its clip did not move so.
const MOST := {"back": 52.0, "neck": 78.0, "wrist": 78.0, "twist": 115.0, "shove": 7.0}
const LONG := {"back": 4, "neck": 4, "wrist": 6, "twist": 6, "shove": 2} ## pictures (of 60 a second) it must last to be seen

var _now := {}
var _sk: Skeleton3D


## What this bone does beside its rest, as seen from `on`: [turn about the bone's own length (or the body's up), the rest of it].
func _split(on: int, b: int, axis: Vector3) -> Array:
	var rest := _sk.get_bone_global_rest(on).basis.orthonormalized().inverse() * _sk.get_bone_global_rest(b).basis.orthonormalized()
	var now := _sk.get_bone_global_pose(on).basis.orthonormalized().inverse() * _sk.get_bone_global_pose(b).basis.orthonormalized()
	var q := (now * rest.inverse()).get_rotation_quaternion()
	var a := _sk.get_bone_global_rest(on).basis.orthonormalized().inverse() * axis
	var twist := 2.0 * atan2(Vector3(q.x, q.y, q.z).dot(a.normalized()), q.w)
	twist = wrapf(twist, -PI, PI)
	var swing := q * Quaternion(a.normalized(), twist).inverse()
	return [absf(rad_to_deg(twist)), rad_to_deg(2.0 * acos(clampf(absf(swing.w), 0.0, 1.0)))]


func _see() -> void:
	var b := func(n: String) -> int: return _sk.find_bone("DEF-" + n)
	_now = {"back": _split(b.call("hips"), b.call("spine.003"), Vector3.UP)[0], "neck": _split(b.call("spine.003"), b.call("head"), Vector3.UP)[0]}
	for s in ["R", "L"]:
		var fa: int = b.call("forearm." + s)
		var ha: int = b.call("hand." + s)
		var line: Vector3 = (_sk.get_bone_global_rest(ha).origin - _sk.get_bone_global_rest(fa).origin).normalized()
		var w := _split(fa, ha, line)
		_now["wrist " + s] = w[1]
		_now["twist " + s] = w[0]
		_now["at " + s] = _sk.get_bone_global_pose(ha).origin


func _initialize() -> void:
	await process_frame
	PolyGame.on = true
	var arms: Dictionary = (load("res://slice/tests/brood_film.gd") as GDScript).get_script_constant_map().ARMS
	var who := ["r_mahaparshva", "r_vikata"]
	var only := []
	var all := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("who="):
			who = Array(a.substr(4).split(","))
		if a.begins_with("only="):
			only = Array(a.substr(5).split(","))
		all = all or a == "all"
	var faults := 0
	for w: String in who:
		var a := SliceActor.new()
		root.add_child(a)
		PolyDemon.build(a, {"poly": SliceManners.body_of(w) if w.begins_with("r_") else w + "_empty", "ways": w, "tall": PolyDemon.MAN})
		for i in 2:
			if arms.get(w, ["", ""])[i] != "":
				PolyDemon.give(a.skel, arms[w][i], ["R", "L"][i])
		_sk = a.skel
		var clear := _sk.get_node_or_null("Clear") as SliceClear
		if clear:
			clear.set_meta("check", true)
		_sk.skeleton_updated.connect(_see)
		var own: AnimationLibrary = load(SliceManners.DIR + w + ".res")
		for n in a.anim.get_animation_list():
			if not (only.is_empty() and own.has_animation(n) or n in only):
				continue
			var an := a.anim.get_animation(n)
			var path := {}
			for raw in [true, false]:
				SliceClear.off = raw
				a.anim.play(n, 0.0)
				a.anim.seek(0.0, true)
				await process_frame
				var way := []
				for i in int(an.length * 60.0) - 2:
					await process_frame
					way.append(_now)
				path[raw] = way
			var line := []
			var wrong := false
			for k: String in ["back", "neck", "wrist R", "wrist L", "twist R", "twist L", "shove R", "shove L"]:
				var kind := k.get_slice(" ", 0)
				var most := 0.0
				var at := 0
				var made := 0.0 ## the same in the clip itself, before slice/clear.gd
				var many := 0
				for i in range(1, path[false].size()):
					var v := 0.0
					if kind == "shove":
						var s := "at " + k.get_slice(" ", 1)
						v = (path[false][i][s] - path[true][i][s] - path[false][i - 1][s] + path[true][i - 1][s]).length() * 60.0
					else:
						v = path[false][i][k]
						made = maxf(made, path[true][i][k])
					if v > most:
						most = v
						at = i
					many += 1 if v > MOST[kind] else 0
				var bad: bool = many >= LONG[kind]
				if bad:
					faults += 1
					wrong = true
				if bad or all:
					line.append("%s%s %.0f at %.2f (%d%s)" % ["!" if bad else "", k, most, at / 60.0, many, "" if kind == "shove" else ", clip %.0f" % made])
			if wrong or all:
				print(w, " ", n, ": ", ", ".join(line))
		a.free()
	print("joints ok" if faults == 0 else "joints: %d faults" % faults)
	quit(0 if faults == 0 else 1)
