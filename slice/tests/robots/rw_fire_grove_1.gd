extends "res://slice/tests/march_tests.gd"
## Jatayu's flight after the chariot for the honest robot: stick, wings and beak.

const STEPS := ["chase"]


func solve(_w: Variant, m: SliceTask) -> void:
	var x: SliceExtra = lv.extras.filter(func(q): return q.d.do == "sky_chase")[0]
	var told := -1
	var till: float = lv.elapsed + 300.0
	while not m.done and lv.stage == "roam" and lv.elapsed < till:
		if x.act != told:
			told = x.act
			print("    flight: act %d, %d blows, at %.0f s" % [x.act, x.blows, lv.elapsed])
		if x.act == 0:
			if lv.tip.contains("s_jump"):
				press("s_jump")
				await wait(0.05)
				press("s_jump", false)
			await wait(0.2)
			continue
		var aim: Vector2 = x._sway - x.off + Vector2(0, 0.4 if x.act != 3 else -1.0)
		var back: bool = x.act == 3 and x.sword > 0.0
		hold("s_left", aim.x > 0.7)
		hold("s_right", aim.x < -0.7)
		hold("s_jump", aim.y > 0.6)
		hold("s_crouch", aim.y < -0.6)
		hold("s_up", not back)
		hold("s_down", back)
		if x.can_strike() and not back:
			press("s_attack")
			await wait(0.05)
			press("s_attack", false)
		await wait(0.033)
	for k in ["s_left", "s_right", "s_jump", "s_crouch", "s_up", "s_down"]:
		press(k, false)


func hold(key: String, yes: bool) -> void:
	if Input.is_action_pressed(key) != yes:
		press(key, yes)
