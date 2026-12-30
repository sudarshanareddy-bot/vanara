extends RefCounted
## No tree is climbed: he runs and jumps at every trunk from all sides, and his hands never take hold
## there. What he does climb close by must be rock or masonry.  tools/check.sh trunks:<level id>

const DT := 1.0 / 60.0


func run(t: Node, lv: SliceLevel) -> void:
	var w := lv.world
	var m := SliceMover.new()
	m.world = w
	var held := {}
	var rock := 0
	var tries := 0
	var sat := 0
	var all: Array = w.perches
	var each := maxi(1, all.size() / 60)
	var stumps := all.filter(func(q): return q.kind == "stump")
	for p: SliceWorld.Perch in stumps + range(0, all.size(), each).map(func(i): return all[i]):
		var got := false
		for k in 8:
			var d := Vector3(cos(k * TAU / 8), 0, sin(k * TAU / 8))
			for how in ["run", "jump", "double"]:
				m.place(p.foot - d * 2.4)
				if absf(m.pos.y - p.foot.y) > 1.5 or m.floor_kind != "land":
					continue
				tries += 1
				m.face = d
				for f in 80:
					if how != "run" and f == 12 or how == "double" and f == 30:
						m.press_jump()
					m.tick(DT, d * SliceMover.SPEED, d, Vector2.ZERO, false, true)
					m.events.clear()
					if m.state in ["wall", "cliff", "hoist"]:
						var stone: bool = m.state == "cliff" or m._box != null and m._box.seat == null
						if stone:
							rock += 1
							var key := "%s at %s %.0v" % [m.state, p.kind, p.foot]
							held[key] = held.get(key, 0) + 1
						else:
							t._check(false, "he climbs %s at %.1v (%s, %s)" % [p.kind, p.foot, how, m.state])
						break
					if m.perch:
						sat += 1
						got = got or m.perch == p
						break
		if p.kind == "stump":
			t._check(got, "one jump brings him onto the stem at %.1v" % p.foot)
	t._check(tries > 0, "%d runs and leaps at %d trees: %d ended in the crown, %d on rock or masonry beside it" % [tries, ceili(all.size() / float(each)), sat, rock])
	for k in held:
		print("    ", k, " x", held[k])
