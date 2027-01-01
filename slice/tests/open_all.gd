extends SceneTree
## Opens every level of the journey in the level builder's words, without a picture: whatever cannot be read says so.
##   godot --headless -s res://slice/tests/open_all.gd
func _init() -> void:
	for id in SlicePlan.list():
		if id.begins_with("my_"):
			continue
		var d := SliceDesk.full(SlicePlan.open(id).d)
		var n := SliceThings.things(d).size()
		var back: Variant = JSON.parse_string(SliceDesk.write(d))
		var lost := []
		for k in SlicePlan.open(id).d:
			if k != "id" and k != "format" and back is Dictionary and not back.has(k) and not (SlicePlan.FIRST.has(k) and SliceDesk._same(SlicePlan.open(id).d[k], SlicePlan.FIRST[k])):
				lost.append(k)
		print("OPEN %s %d things%s" % [id, n, " LOST " + str(lost) if lost else ""])
	quit()
