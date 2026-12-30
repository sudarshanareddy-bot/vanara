extends RefCounted
## How the treetops look where he sits, one line for each kind: --slice-tests part=crowns.
## How far his soles are above the drawn wood and leaves, in centimetres.

func run(from: Node, lv: SliceLevel) -> void:
	var seen := {}
	for p: SliceWorld.Perch in lv.world.perches:
		if seen.has(p.kind) or p.limbs.is_empty() or p.limb.tree.is_empty():
			continue
		seen[p.kind] = true
		var inv: Transform3D = p.limb.tree.inv
		var out := inv.affine_inverse()
		var hi := -INF
		var near := INF
		var where := Vector3.ZERO
		for v in (p.limb.tree.mesh as TriangleMesh).get_faces():
			var w := out * v - p.top
			if w.length() < near:
				near = w.length()
				where = w
			if Vector2(w.x, w.z).length() < 1.2:
				hi = maxf(hi, w.y)
		var ends := p.limbs.filter(func(l): return l.nexts.is_empty()).map(func(l): return [snappedf(l.b.y - p.top.y, 0.1), snappedf(Vector2(l.b.x - p.top.x, l.b.z - p.top.z).length(), 0.1), snappedf(l.rb if "rb" in l else 0.0, 0.01)])
		ends.sort_custom(func(x, y): return x[0] > y[0])
		print("CROWN %s tall %.1f wide %.1f | nearest wood %.2f m at %.2v | highest wood within 1.2 m: %.2f | branch ends (height, aside, thick) %s" % [p.kind, p.top.y - p.foot.y, p.wide, near, where, hi, ends.slice(0, 5)])
	var h := lv.hero
	var kinds := {}
	# the bones as they are drawn: feet and hands are laid on the bark after the clip
	var bones := {}
	h.skel.skeleton_updated.connect(func() -> void:
		for b in ["DEF-toe.L", "DEF-toe.R", "DEF-f_middle.03.L", "DEF-hips", "DEF-shin.L", "DEF-shin.R", "DEF-thigh.L", "DEF-foot.R", "DEF-foot.L", "DEF-hand.L", "DEF-upper_arm.L"]:
			bones[b] = (h.skel.global_transform * h.skel.get_bone_global_pose(h.skel.find_bone(b))).origin)
	await from._frames(90)
	for p: SliceWorld.Perch in lv.world.perches:
		if kinds.has(p.kind):
			continue
		kinds[p.kind] = true
		h.mover.place(p.top)
		h.mover._sit(p)
		var bough: Dictionary = h.mover.find_bough()
		if not bough.is_empty():
			print("HANG %s %.1f m below the seat, branch %.2f m thick, crowded %.2f" % [p.kind, p.top.y - bough.p.y, bough.r * 2.0, h.mover._crowded(bough.p, bough.r)])
		for face in [0.0, 1.1, 2.6, 4.4]:
			h.mover.place(p.top)
			h.mover._sit(p)
			h.facing = face
			await from._frames(70)
			var far := []
			var sag: Vector3 = h.position - p.top
			for b in ["DEF-toe.L", "DEF-toe.R", "DEF-f_middle.03.L"]:
				var q: Vector3 = bones[b] - sag
				var on: Vector3 = SliceRoost.hold(p, q)[0]
				far.append("%.2f (%.2f higher)" % [q.distance_to(on), q.y - on.y])
			if face == 0.0 and kinds.size() == 1:
				for m in h.skel.get_children():
					if m is SkeletonModifier3D:
						print("  mod ", m.name, " ", m.active, " ", m.influence)
				var g: Dictionary = SliceLimbs.on(h.skel)._goals
				for s in g:
					print("  goal %s %.2v k %.2f new %d" % [s, g[s].at - h.position, g[s].k, g[s].new])
				print("  toes %.2v %.2v ankle %.2v flat %s clip %s" % [bones["DEF-toe.L"] - h.position, bones["DEF-toe.R"] - h.position, bones["DEF-foot.L"] - h.position, SliceLimbs.on(h.skel).flat_feet, h.anim.current_animation])
				print("  thigh %.2v knees %.2v %.2v ankles %.2v %.2v" % [bones["DEF-thigh.L"] - h.position, bones["DEF-shin.L"] - h.position, bones["DEF-shin.R"] - h.position, bones["DEF-foot.L"] - h.position, bones["DEF-foot.R"] - h.position])
				print("  hips %.2v shoulder %.2v wrist %.2v" % [bones["DEF-hips"] - h.position, bones["DEF-upper_arm.L"] - h.position, bones["DEF-hand.L"] - h.position])
			print("GRIP %s facing %.1f: left foot, right foot, hand are %s m from the bark; arms %d" % [p.kind, face, far, p.arms.size()])
	from._check(seen.size() > 0, "kinds seen: %d" % seen.size())
