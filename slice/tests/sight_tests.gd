extends RefCounted
## Can he and his enemies be seen from the play camera? Walks the drawn path every 2 m and visits every guard's
## post, and counts where a crown or a trunk stands between the camera and them.  tools/check.sh sight:<level id>
## Places under another camera (`views`) and inside a grove meant to be fought under are named, not counted.

const MOST := 0.12 ## this share of the path may lie behind leaves
const BACK := Vector3(-0.7071, 0, -0.7071)


func run(t: Node, lv: SliceLevel) -> void:
	var p := deg_to_rad(SliceLevel.CAM_PITCH)
	var eye := (BACK * cos(p) + Vector3.UP * sin(p)) * SliceLevel.CAM_DIST
	var path: Array[Vector3] = []
	for s in lv.plan.d.trail:
		var a := Vector2(s[0], s[1])
		var b := Vector2(s[2], s[3])
		for i in maxi(1, int(a.distance_to(b) / 2.0)):
			var q := a.lerp(b, i / maxf(1.0, floorf(a.distance_to(b) / 2.0)))
			if not _other_view(lv, q):
				path.append(lv.ground([q.x, q.y]))
	var foes: Array[Vector3] = []
	var names: Array[String] = []
	for m in lv.missions:
		for g in m.d.get("guards", []) if m.d.get("guards") is Array else []:
			if g is Dictionary and g.has("at") and not _other_view(lv, Vector2(g.at[0], g.at[1])):
				foes.append(lv.ground(g.at))
				names.append("%s of %s" % [g.get("kind", "guard"), m.d.id])
	var blame := {}
	var leaves := 0
	var wood := 0
	for q in path:
		var c := _covered(lv, q, eye, blame)
		leaves += int(c == 1)
		wood += int(c == 2)
	var dark := 0
	for i in foes.size():
		var c := _covered(lv, foes[i], eye, blame)
		if c > 0:
			dark += 1
			print("    hidden by %s: %s at %.0v" % ["leaves" if c == 1 else "a trunk", names[i], foes[i]])
	var worst := blame.keys()
	worst.sort_custom(func(a, b): return blame[a] > blame[b])
	for k in worst.slice(0, 14):
		print("    covers %d places: %s" % [blame[k], k])
	var n := maxi(1, path.size())
	t._check(leaves <= n * MOST, "the path: %d of %d places behind leaves (%d%%, at most %d%%)" % [leaves, n, leaves * 100 / n, int(MOST * 100)])
	t._check(wood <= n * 0.03, "the path: %d of %d places behind a trunk" % [wood, n])
	t._check(dark == 0, "the enemies' posts: %d of %d behind a tree" % [dark, foes.size()])


func _other_view(lv: SliceLevel, q: Vector2) -> bool:
	for v in lv.plan.d.get("views", []):
		if absf(q.x - v.at[0]) < v.half[0] and absf(q.y - v.at[1]) < v.half[1]:
			return true
	return false


## 0 free, 1 behind leaves, 2 behind a trunk.
func _covered(lv: SliceLevel, at: Vector3, eye: Vector3, blame: Dictionary) -> int:
	var to := at + Vector3(0, 1.0, 0)
	var from := to + eye
	var worst := 0
	for pc: SliceWorld.Perch in lv.world.perches:
		if pc.closed or pc.kind == "stump" or absf(pc.foot.x - at.x) > 16.0 or absf(pc.foot.z - at.z) > 16.0:
			continue
		var h := pc.top.y - pc.foot.y
		var up := Vector3(0, h, 0)
		var c := 0
		var near := Geometry3D.get_closest_points_between_segments(from, to, pc.foot + up * 0.55, pc.foot + up * 1.1)
		if near[0].distance_to(near[1]) < pc.wide * 0.8 and near[0].distance_to(to) > 1.5:
			c = 1
		near = Geometry3D.get_closest_points_between_segments(from, to, pc.foot, pc.foot + up * 0.6)
		if near[0].distance_to(near[1]) < 0.45 and near[0].distance_to(to) > 0.8:
			c = 2
		if c > 0:
			var k := "%s at %.0f, %.0f" % [pc.kind, pc.foot.x, pc.foot.z]
			blame[k] = blame.get(k, 0) + 1
			worst = maxi(worst, c)
	return worst
