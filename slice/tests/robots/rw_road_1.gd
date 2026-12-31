extends RefCounted
## Hanuman's night flight for the herbs (extras/herb_flight.gd) with the real buttons: the leap, up and down, the three lights, the peak.


func solve(w: Variant, m: SliceTask) -> Variant:
	var lv: SliceLevel = w.lv
	var h := lv.hero
	var f: Variant = lv.extras.filter(func(x): return x.id == "flight")[0]
	var seen := ""
	for n in 60 * 200:
		if m.done:
			break
		if lv.in_scene():
			w._stop()
			await w.t._frames(8)
			continue
		if f.part() != seen:
			seen = f.part()
			print("    %.0f s: %s, he plays %s" % [lv.elapsed, seen, h.me.who])
		var up := 0.0
		match seen:
			"wait":
				var to: Vector3 = Vector3(f.d.at[0], 0, f.d.at[1])
				if w._flat(to, h.position) > 1.0:
					w._steer(to)
				else:
					w._stop()
			"press":
				w._stop()
				w._key("s_jump", f.charge < 1.0)
			"far", "hills", "snow": up = sin(lv.elapsed * 0.7)
			"rounds":
				var off: float = f.sign_at().y - f.man.position.y
				up = signf(off) if f.found < 3 and absf(off) > 2.0 else 0.0
			"grip": w._key("s_interact", true)
			"home": w._key("s_interact", false)
		if not seen in ["wait", "press"]:
			w._key("s_jump", up > 0.5)
			w._key("s_crouch", up < -0.5)
		await w.t._frames(2)
	for a in ["s_jump", "s_crouch", "s_interact"]:
		w._key(a, false)
	return true
