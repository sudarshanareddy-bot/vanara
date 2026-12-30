class_name SlicePadPage
extends Control
## The controller, drawn, with what every button does beside it. It reads the
## bindings, so a button the player changed says its new move.

const SAY := {
	"s_jump": "Jump\nAgain in the air: twice", "s_dodge": "Dodge, or let go", "s_attack": "Attack", "s_heavy": "Heavy attack\nHold to charge it",
	"s_interact": "Use, talk, help up\nFinish or take down", "s_hang": "On a tree: hang", "s_lock": "Look and aim\nPress: lock on", "s_parry": "Parry",
	"s_power": "Bhakti Wave", "s_shield": "Rama Nama shield", "s_ally": "Call your companions", "s_gift": "God's power\nHold to aim it",
	"s_heal": "Medicine\nHold to choose", "s_crouch": "Move\nPress: crouch", "s_call": "Crouched: koel call", "s_trap": "Crouched: set a trap",
	"s_wheel": "Next weapon\nHold to choose", "s_bag": "Hold: satchel", "s_map": "Map", "s_pause": "Pause",
	"s_moves": "List of moves", "s_next": "Next weapon",
}
## [button, where on the pad (its height is 1), side, row of its words]
const PLACES := [
	["a:4+", Vector2(-0.52, -0.47), -1, 0], ["b:9", Vector2(-0.52, -0.355), -1, 1], ["b:4", Vector2(-0.12, -0.13), -1, 2], ["b:7", Vector2(-0.52, -0.13), -1, 3],
	["b:11", Vector2(-0.27, 0.065), -1, 4], ["b:13", Vector2(-0.345, 0.14), -1, 5], ["b:14", Vector2(-0.195, 0.14), -1, 6], ["b:12", Vector2(-0.27, 0.215), -1, 7],
	["a:5+", Vector2(0.52, -0.47), 1, 0], ["b:10", Vector2(0.52, -0.355), 1, 1], ["b:6", Vector2(0.12, -0.13), 1, 2], ["b:3", Vector2(0.52, -0.235), 1, 3],
	["b:1", Vector2(0.625, -0.13), 1, 4], ["b:2", Vector2(0.415, -0.13), 1, 5], ["b:0", Vector2(0.52, -0.025), 1, 6], ["b:8", Vector2(0.27, 0.14), 1, 7],
]
const HIGH := 484.0


func _init() -> void:
	custom_minimum_size.y = HIGH
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_to_group("shows_buttons")


## What a button does, in the words above: one line for each move it holds.
static func says(code: String) -> String:
	var out: Array[String] = []
	for a in SliceKeys.ACTIONS:
		if SliceKeys.bound(a[0], true) == code and a[1] != "":
			out.append(SliceDevotion.plain(SAY.get(a[0], a[1])))
	var late := func(s: String) -> bool: return s.begins_with("Crouched") or s.begins_with("On a tree") or s.begins_with("Hold:")
	out.sort_custom(func(a: String, b: String) -> bool: return not late.call(a) and late.call(b))
	return "\n".join(out)


static func _curve(points: Array) -> PackedVector2Array:
	var c := Curve2D.new()
	for i in points.size():
		var a: Vector2 = points[posmod(i - 1, points.size())]
		var b: Vector2 = points[(i + 1) % points.size()]
		var pull := (b - a) * 0.19
		c.add_point(points[i], -pull, pull)
	c.add_point(points[0], -(points[1] - points[points.size() - 1]) * 0.19)
	return c.tessellate(4, 2.0)


func _draw() -> void:
	var k := minf(size.x * 0.245, 330.0)
	var mid := Vector2(size.x * 0.5 - 10.0, HIGH * 0.52)
	var at := func(p: Vector2) -> Vector2: return mid + p * k
	# the body: one side by hand, the other its mirror
	var half := [Vector2(0.17, -0.30), Vector2(0.42, -0.33), Vector2(0.62, -0.28), Vector2(0.76, -0.08), Vector2(0.86, 0.22), Vector2(0.85, 0.44), Vector2(0.72, 0.50), Vector2(0.56, 0.38), Vector2(0.40, 0.28), Vector2(0.15, 0.27)]
	var body := half.map(func(p: Vector2) -> Vector2: return at.call(p))
	half.reverse()
	body.append_array(half.map(func(p: Vector2) -> Vector2: return at.call(p * Vector2(-1, 1))))
	var skin := _curve(body)
	draw_colored_polygon(skin, Color(SliceUi.INK, 0.86))
	draw_polyline(skin, SliceUi.GOLD, 2.4, true)
	for p in [Vector2(-0.52, -0.13), Vector2(0.27, 0.14)]: # wells of the two sticks
		draw_circle(at.call(p), k * 0.118, Color(0, 0, 0, 0.35), true, -1.0, true)
		draw_arc(at.call(p), k * 0.118, 0, TAU, 40, Color(SliceUi.GOLD, 0.6), 1.5, true)
	draw_circle(at.call(Vector2(-0.27, 0.14)), k * 0.135, Color(0, 0, 0, 0.3), true, -1.0, true)
	SliceUi.divider(self, at.call(Vector2(0, -0.2)), k * 0.09, SliceUi.GOLD, 9.0)
	var font := SliceUi.body_font()
	var row := (HIGH - 24.0) / 8.0
	for q in PLACES:
		var side: int = q[2]
		var t := says(q[0])
		if t == "":
			continue
		var spot: Vector2 = at.call(q[1])
		var y: float = 12.0 + row * (q[3] + 0.5)
		var edge := size.x * 0.5 - 10.0 + side * k * 1.0
		var lines := t.split("\n")
		var lead := PackedVector2Array([spot, Vector2(edge - side * k * 0.04, y), Vector2(edge + side * 10.0, y)])
		draw_polyline(lead, Color(SliceUi.RED, 0.6), 1.5, true)
		SliceUi.draw_code(self, q[0], Vector2(edge + side * 32.0, y), 32.0)
		for i in lines.size():
			var ly := y + (i - (lines.size() - 1) * 0.5) * 22.0
			var x := edge + side * 60.0
			if side < 0:
				x -= font.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
			SliceUi.draw_line(self, Vector2(x, ly), lines[i], font, 19, SliceUi.INK if i == 0 else SliceUi.INK_SOFT)
	for q in PLACES: # the buttons over the lines
		SliceUi.draw_code(self, q[0], at.call(q[1]), k * (0.17 if q[0] in ["b:7", "b:8"] else 0.085 if str(q[0]).begins_with("b:1") and int(str(q[0]).substr(2)) >= 11 else 0.1))
