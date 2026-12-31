extends RefCounted
## Fights a bout (tasks/bout.gd) with the real buttons: turns the stick aside at its flash, steps out of the open arms, takes hold.
## "clumsy" on the command line: his first two answers come too late, to see that nothing is lost by it.


func play(w: Object, m: SliceBout, limit: float) -> void:
	var lv: SliceLevel = m.lv
	var h := lv.hero
	var from := lv.elapsed
	var slips := 2 if "clumsy" in OS.get_cmdline_user_args() else 0
	var was := ""
	print("    start %s waits %s input %s played %s" % [h.position, m.waits(), h.input_enabled, lv.played])
	await w._go(m._at(m.d.area), 2.0)
	print("    there after %.1f s at %s" % [lv.elapsed - from, h.position])
	while not m.done and lv.elapsed < limit and lv.elapsed - from < 150.0:
		if m.state != was and "log" in OS.get_cmdline_user_args():
			was = m.state
			print("    %.1f %s falls %d, his %d, hero %s him %s" % [lv.elapsed - from, m.state, m.wins, m.thrown, h.position.round(), m.him.position.round() if m.him else null])
		if m.him == null:
			await w._go(m._at(m.d.area), 2.0)
		elif m.state == "swing" and m._flashed and m._t < 0.17 and slips <= m.thrown:
			await w._press("s_parry", 2)
		elif m.state == "arms" and m._t < -0.05 and m.him.position.distance_to(h.position) < 3.4 and h.dodge_cd <= 0.0 and slips <= m.thrown:
			w._steer(h.position + m._run.cross(Vector3.UP) * 3.0)
			await w._press("s_dodge", 2)
			w._stop()
		elif m.state in ["open", "past"]:
			w._steer(m.him.position)
			await w.t._frames(1)
			if m.state == "open" and m.him.position.distance_to(h.position) < 2.3:
				w._stop()
				Input.action_press("s_interact")
				while m.state in ["open", "clinch"]:
					await w.t._frames(1)
				Input.action_release("s_interact")
		else:
			w._stop()
		await w.t._frames(1)
	w._stop()
	w.t._check(m.done, "%s: %d falls in %.0f s, turned aside %d, he himself thrown %d times, with the buttons alone" % [m.id, m.wins if not m.done else int(m.d.falls), lv.elapsed - from, m.turned, m.thrown])
