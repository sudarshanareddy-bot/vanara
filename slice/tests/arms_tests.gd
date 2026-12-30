extends "res://slice/tests/fight_tests.gd"
## Angada's arms in play, through the real buttons, after everything that still moves them (weapon, second hand,
## body kept free): no elbow folded shut or held up like a wing. tools/check.sh arms:playground
## Every clip by itself: godot --headless -s res://tools/arms_check.gd

var _off: Array = [] ## metres from his left fist to the shaft while both hands lift the mace
var _bad := {} ## clip -> [seconds over, worst fold, worst wing]


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	h.skel.skeleton_updated.connect(_measure)
	for way in ["s_up", "s_left", "s_down", "s_right"]:
		Input.action_press(way)
		await _wait(0.9)
		Input.action_release(way)
		await _wait(0.4)
	Input.action_press("s_up")
	await _wait(0.4)
	await _press("s_jump")
	await _wait(0.3)
	await _press("s_jump")
	await _wait(1.2)
	Input.action_release("s_up")
	await _press("s_dodge")
	await _wait(1.0)
	for i in 4:
		await _press("s_attack")
		await _wait(0.26)
	await _wait(1.0)
	await _press("s_heavy")
	await _wait(1.6)
	await _press("s_parry", 0.8)
	await _wait(0.6)
	h.skel.skeleton_updated.disconnect(_measure)
	t._check(_bad.size() >= 8 and _bad.has("Jog_Fwd"), "he ran, leapt, rolled, struck and parried (%s)" % ", ".join(PackedStringArray(_bad.keys())))
	_off.sort()
	t._check(not _off.is_empty() and _off[_off.size() / 2] < 0.06, "both hands lift the mace for the heavy blow (left fist %s m from the shaft)" % [_off.slice(0, 60, 6)])
	for c in _bad:
		var v: Array = _bad[c]
		t._check(v[0] < SliceArms.LONG, "%s: elbow folded %d at most, over the shoulder %d (%.2f s wrong)" % [c, v[1], v[2], v[0]])


func _measure() -> void:
	var c := String(h.anim.current_animation)
	if c == "":
		return
	var gait := c in SliceForge.GOING and c != "Jog_Fwd" # the run of the library, a real runner: his fist comes up high, and that looks right
	var now := SliceArms.now(h.skel, gait)
	var v: Array = _bad.get(c, [0.0, 0.0, -90.0])
	v[1] = maxf(v[1], now[0])
	v[2] = maxf(v[2], now[1])
	if SliceArms.over(now, gait):
		v[0] += 1.0 / 60.0
	_bad[c] = v
	var a := h.arsenal
	if c == "Gada_Over" and h.anim.current_animation_position < 0.45: # both hands lift it
		var shaft := h.skel.get_bone_global_pose(h.skel.find_bone("DEF-hand.R")) * a.grip * (a.models[a.held].get_meta("hold", Transform3D()) as Transform3D)
		var fist := h.skel.get_bone_global_pose(h.skel.find_bone("DEF-hand.L")) * a.left.position
		var y := shaft.basis.y.normalized()
		_off.append(snappedf(fist.distance_to(shaft.origin + y * clampf((fist - shaft.origin).dot(y), -0.27, 0.33)), 0.01))
