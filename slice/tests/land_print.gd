extends Node
## Writes down everything of a level that has a fixed place, as text, so that
## two versions of the game can be compared line by line:
##   godot --headless -- --slice-print to=/tmp/a.txt [level=prologue]
## Same text = the level is the same: land, plants, solid things, people.

var out: PackedStringArray = []
var _digits := RegEx.create_from_string("-?\\d+\\.\\d+(e-?\\d+)?")


func _ready() -> void:
	var main := get_parent()
	var lv: SliceLevel = main.level
	await get_tree().process_frame
	var w := lv.world
	_line("heights", w.heights)
	var facts := PackedFloat32Array()
	for x in range(-60, 61, 2):
		for z in range(-40, 161, 2):
			facts.append_array([lv.shape_dist(Vector2(x, z)), lv.corruption_at(x, z), w.rim(x, z), w.pond_at(x, z), 1.0 if w.cover_at(x, z) else 0.0])
	_line("trail, burnt ground, rim, ponds, hiding", facts)
	_line("covers", w.covers)
	_line("boxes", w.boxes.map(func(b): return [b.c, b.h, b.yaw, b.y0, b.y1]))
	var seen := {}
	var wood := PackedVector3Array()
	for k in w.limbs:
		for l in w.limbs[k]:
			if not seen.has(l):
				seen[l] = true
				wood.append_array([l.a, l.b, Vector3(l.ra, l.rb, l.bark.size())])
	_line("limbs", wood)
	_line("trees", lv._tree_spots)
	_line("boughs over beats", lv.over_beat)
	_line("palms", lv.palms.map(func(q): return q.at))
	_line("lamps", lv.lamps.map(func(l): return [l.id, l.title, l.position, l.at]))
	_line("animals", lv.wildlife.map(func(a): return [a.kind, a.home]))
	for name_ in lv._mm:
		for e in lv._mm[name_]:
			_line(name_, e.list)
	_line("flower beds", lv.meadow.beds)
	for c in lv.meadow.get_children(): # without a screen the places themselves cannot be read back
		if c is MultiMeshInstance3D:
			_line("meadow", [c.position, c.multimesh.instance_count])
	for f in get_tree().get_nodes_in_group("camp_fire"):
		_line("fire", f.position)
	await main._begin()
	await get_tree().process_frame
	for d in lv.demons:
		_line("rakshasa", [d.kind, d.group, d.get_meta("post"), d.home, d.beat, d.looks])
	for s in lv.mood.sites:
		_line("shadow", [s.id, s.at, s.reach])
	var to := "/tmp/land.txt"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("to="):
			to = a.substr(3)
	var f := FileAccess.open(to, FileAccess.WRITE)
	f.store_string("\n".join(out))
	print("wrote ", out.size(), " lines to ", to)
	get_tree().quit()


func _line(what: String, v: Variant) -> void:
	var t := var_to_str(v)
	if t.length() < 40000: # a thousandth of a millimetre is no difference
		var short := ""
		var at := 0
		for m in _digits.search_all(t):
			short += t.substr(at, m.get_start() - at) + "%.4f" % float(m.get_string())
			at = m.get_end()
		t = (short + t.substr(at)).replace("-0.0000", "0.0000")
	out.append("%s  %d  %s" % [what, v.size() if v is Array or v is PackedFloat32Array or v is PackedVector3Array else 1, t.md5_text() if t.length() > 400 else t.replace("\n", " ")])
