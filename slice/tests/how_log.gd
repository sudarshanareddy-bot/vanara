class_name HowLog
extends Node
## Option "howlog" beside any part that plays a level: writes for each step when every line of its list (slice/how.json) ticks and when the step ends.
##   HOW <step> <seconds shown> | <line>:<ticked at> ... | lit <line>@<second> ...      a line without a sum: "-"; never: "never"; "late" = only after the end
## "howfrom=<step>": all steps before that one count as done, for robots that begin in the middle. A step still open after 100 s is written too.
## tools/how_odd.py reads the logs in /tmp/checks and names the odd ones.

var lv: SliceLevel
var seen := {}
var skip := ""


static func on(level: SliceLevel) -> void:
	var n := HowLog.new()
	n.lv = level
	n.process_priority = 100
	n.process_mode = Node.PROCESS_MODE_ALWAYS
	level.get_tree().root.add_child(n)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("howfrom="):
			n.skip = a.substr(8)


func _process(_dt: float) -> void:
	if not is_instance_valid(lv) or lv.guide == null:
		return
	if skip != "" and lv.elapsed > 0.5:
		for m: SliceTask in lv.missions:
			if m.id == skip:
				break
			m.entered = true
			m.done = true
		skip = ""
	for m: SliceTask in lv.missions:
		if m.how_now < 0:
			continue
		if not seen.has(m):
			seen[m] = {"from": lv.elapsed, "first": m.d.how.map(func(_q): return -1.0), "lit": [], "end": -1.0, "off": m.d.how.map(func(_q): return 0)}
		var s: Dictionary = seen[m]
		if s.end == -2.0:
			continue
		var t := lv.elapsed - float(s.from)
		if m.done and s.end < 0.0:
			s.end = t
		for i in m.d.how.size():
			var l: Dictionary = m.d.how[i]
			var yes: bool = m._line_done(l, false) or ["at", "did", "high", "once"].any(func(k): return l.has(k)) and m._how > i
			if yes and s.first[i] < 0.0:
				s.first[i] = t
			elif not yes and s.first[i] >= 0.0 and s.end < 0.0 and s.off[i] == 0:
				s.off[i] = 1
		if s.end < 0.0 and (s.lit.is_empty() or s.lit[-1][0] != m.how_now):
			s.lit.append([m.how_now, t])
		if s.end >= 0.0 and t > s.end + 1.5:
			tell(m, s)
		elif s.end < 0.0 and t > 100.0 and not s.has("open"):
			s.open = true
			s.end = t
			tell(m, s)
			s.end = -1.0


func tell(m: SliceTask, s: Dictionary) -> void:
	var out: Array = []
	for i in m.d.how.size():
		var l: Dictionary = m.d.how[i]
		var kind: bool = ["when", "is", "left", "at", "high", "did"].any(func(k): return l.has(k))
		var f: float = s.first[i]
		out.append("%d:%s" % [i, "-" if not kind else "never" if f < 0.0 else "late" if f > s.end else "%.1f%s" % [f, "~" if s.off[i] else ""]])
	print("HOW %s %.1f | %s | lit %s" % [m.id, s.end, " ".join(out), " ".join(s.lit.slice(0, 30).map(func(q): return "%d@%.1f" % q))])
	s.end = -2.0
