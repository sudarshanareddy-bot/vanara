extends RefCounted
## part=passage level=<id>: does this level begin and end the shared way (slice/passage.gd)? He walks in on firm
## ground and the buttons are his; when the last goal is done he walks on, the picture closes once and the level
## says that it is over. Says too where he only stands because the ground gives him no room.

var t: Node
var lv: SliceLevel


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	var h := lv.hero
	var p: SlicePassage = lv.passage
	var start := lv.plan.start
	var y0 := lv.height_at(start.x, start.z)
	var walked := Vector2(h.position.x - start.x, h.position.z - start.z).length()
	var walks := p._to != Vector3.INF
	print("  note he walks in %.1f m" % walked if walks else "  note he does not walk in: no room, or a scene begins at the start")
	t._check(h.input_enabled, "the buttons are his from the first moment")
	var low := 0.0
	for i in 240:
		await t._frames(1)
		low = maxf(low, absf(h.position.y - lv.height_at(h.position.x, h.position.z)))
	t._check(not walks or h.led == Vector3.ZERO and Vector2(h.position.x - start.x, h.position.z - start.z).length() < 0.8, "after four seconds he stands where the level begins (%.1f m off)" % Vector2(h.position.x - start.x, h.position.z - start.z).length())
	t._check(low < 0.5 and absf(h.position.y - y0) < 0.8, "he neither fell nor floated on the way in (%.2f m)" % low)
	t._check(t.main.hud.fade.color.a < 0.05, "the picture is open")
	# the end, from where he stands
	var over := [false, 0.0]
	lv.finished.connect(func(_s):
		over[0] = true
		over[1] = t.main.hud.fade.color.a)
	lv.progress.won()
	lv.stage = "won"
	lv._end_card()
	var stood := h.position
	var secs := 0.0
	low = 0.0
	while not over[0] and secs < 9.0:
		await t._frames(1)
		secs += 1.0 / 60.0
		low = maxf(low, absf(h.position.y - lv.height_at(h.position.x, h.position.z)))
	var went := stood.distance_to(h.position)
	print("  note he walks out %.1f m" % went if went > 1.0 else "  note NO ROOM to walk out: he stands")
	t._check(over[0] and secs < 7.0, "the level ends %.1f s after its last goal" % secs)
	t._check(over[0] and over[1] > 0.98, "the picture has closed before anything else shows")
	t._check(low < 0.5, "he neither fell nor floated on the way out (%.2f m)" % low)
	t._check(not h.input_enabled and h.led == Vector3.ZERO, "he stands still behind the dark")
