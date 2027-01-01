extends RefCounted
## part=own file=spots_tests level=<id> at=<x,z;x,z> far=<metres>: the ground from above as letters, one for 2 m, to find places for
## fights and camps. . flat  / slope  # steep or solid  ~ water  T a tree he can sit in  ! on his way (trail)  0-9 tens of height at the left.


func run(_from: Node, lv: SliceLevel) -> void:
	var at := "0,0"
	var far := 24
	for a in OS.get_cmdline_user_args():
		if a.begins_with("at="):
			at = a.substr(3)
		elif a.begins_with("far="):
			far = int(a.substr(4))
	var w := lv.world
	for p in at.split(";"):
		var cx := float(p.get_slice(",", 0))
		var cz := float(p.get_slice(",", 1))
		var head := "MAP z\\x   "
		for i in range(-far, far + 1, 2):
			head += str(absi(int(cx + i)) / 10 % 10) if absi(int(cx + i)) % 10 < 2 else " "
		print(head + "   x from %d to %d; + is the middle" % [cx - far, cx + far])
		for j in range(-far, far + 1, 2):
			var line := ""
			var z := cz + j
			for i in range(-far, far + 1, 2):
				var x := cx + i
				var y := lv.height_at(x, z)
				var c := "."
				if y < SliceWorld.WATER + 0.3 or w.pond_at(x, z) > -0.3 or w.country.wet(x, z) > -0.4:
					c = "~"
				elif w.collide(Vector3(x, y + 0.5, z), 0.6).n != Vector3.ZERO or w.grad(x, z).length() > 0.85:
					c = "#"
				elif w.grad(x, z).length() > 0.35:
					c = "/"
				for q in w.perches:
					if absf(q.foot.x - x) < 1.0 and absf(q.foot.z - z) < 1.0:
						c = "T"
				if i == 0 and j == 0:
					c = "+"
				line += c
			print("MAP %4d %4.1f %s" % [z, lv.height_at(cx, z), line])
