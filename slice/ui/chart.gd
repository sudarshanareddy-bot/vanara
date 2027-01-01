class_name SliceChart
extends RefCounted
## The painted map (painting.gd), turned like the camera: up on the map is up on
## the screen. The small round one stands in the corner and shows on its rim
## where to go; the large one is a page of the menu.

const NEAR := 2.5 ## dots of the screen to a metre on the small map
const R := 88.0
const PAPER := Color("e4d2a6")
const INK := Color("3c2018")
const K := 0.70710678
const DISC := """
shader_type canvas_item;
uniform sampler2D land : filter_linear, repeat_disable;
uniform vec2 at; // where he is on the painting, 0 to 1
uniform float share; // how much of the painting is seen
uniform float wide;
uniform float lean; // how far the picture is turned from the one the painting was made for
uniform sampler2D veil : filter_linear, repeat_disable; // white where he has been
void fragment() {
	vec2 p = (UV - 0.5) * wide;
	vec2 q = mat2(vec2(cos(lean), -sin(lean)), vec2(sin(lean), cos(lean))) * (UV - 0.5) * share;
	vec3 c = texture(land, at + q).rgb;
	float s = texture(veil, clamp(at + q, 0.0, 1.0)).r;
	c = mix(vec3(0.69, 0.57, 0.33), c, 0.25 + 0.75 * smoothstep(0.12, 0.75, s));
	float r = length(p) / (wide * 0.5);
	c *= 1.0 - 0.35 * smoothstep(0.7, 1.0, r);
	COLOR = vec4(c, COLOR.a * (1.0 - smoothstep(0.97, 1.0, r)));
}
"""

var lv: SliceLevel
var land: Texture2D
var painting: SlicePainting
var disc: ColorRect
var rim: Control
var lean := 0.0 ## radians the camera is turned from the usual picture; both maps turn with it
var _still := 0.0 ## seconds it has not turned


func setup(level: SliceLevel, board: Control) -> void:
	lv = level
	painting = SlicePainting.new()
	board.add_child(painting)
	painting.paint(lv)
	land = painting.get_texture()
	disc = ColorRect.new()
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = DISC
	m.set_shader_parameter("land", land)
	m.set_shader_parameter("share", R / NEAR / painting.reach)
	m.set_shader_parameter("wide", R * 2.0)
	disc.material = m
	board.add_child(disc)
	SliceUi.pin(disc, Control.PRESET_TOP_RIGHT, Vector2(-R * 2.0 - 34.0, 26), Vector2(R, R) * 2.0)
	rim = Control.new()
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(rim)
	SliceUi.pin(rim, Control.PRESET_TOP_RIGHT, Vector2(-R * 2.0 - 34.0, 26), Vector2(R, R) * 2.0)
	rim.draw.connect(_draw_rim)


func tick() -> void:
	_turn_with(lv.cam)
	(disc.material as ShaderMaterial).set_shader_parameter("lean", lean)
	(disc.material as ShaderMaterial).set_shader_parameter("veil", lv.finds.veil)
	(disc.material as ShaderMaterial).set_shader_parameter("at", painting.spot(lv.hero.position.x, lv.hero.position.z))
	rim.queue_redraw()


## The maps take their turn from the camera itself, so that up on them is up on the screen in every level, camera area and
## look to the side. A scene's pictures do not count: they look where they like.
func _turn_with(cam: Camera3D) -> void:
	if cam == null or lv.in_scene():
		return
	var right := Vector2(cam.global_basis.x.x, cam.global_basis.x.z)
	if right.length() < 0.5:
		return
	var now := -turn(right.x, right.y).angle()
	_still = _still + 1.0 if absf(angle_difference(now, lean)) < 0.01 else 0.0
	lean = now
	if _still == 20.0 and absf(angle_difference(painting.lean, lean)) > 0.5: # its trees and hills stand upright again
		painting.stand_up(lean)


## From metres on the land to dots on the screen, as the camera looks just now. Everything on both maps goes through here.
func to_screen(x: float, z: float) -> Vector2:
	return turn(x, z).rotated(lean)


## From metres on the land to a direction on the painting (and on the screen, where the usual camera looks).
static func turn(x: float, z: float) -> Vector2:
	return Vector2(z - x, -x - z) * K


# ------------------------------------------------------------------ signs
## The sign of a kind of objective: its own colour and its own shape.
static func sign_(ci: CanvasItem, at: Vector2, r: float, kind: String, a := 1.0) -> void:
	for q in [[r + 3.5, Color(0.02, 0.06, 0.06, 0.9 * a)], [r, Color(SliceObjectives.colour(kind), a)]]:
		var s: float = q[0]
		var pts := PackedVector2Array()
		match kind:
			"goal": # the one sign of the main goal, wherever it is shown
				pts = [Vector2(0, -1.3), Vector2(1.05, 0), Vector2(0, 1.3), Vector2(-1.05, 0)]
			"camp":
				pts = [Vector2(-1.0, -0.8), Vector2(1.0, -0.8), Vector2(0, 1.0)]
			"quiet": # an eye
				for i in 9:
					pts.append(Vector2(lerpf(-1.35, 1.35, i / 8.0), -0.85 * sin(PI * i / 8.0)))
				for i in range(1, 8):
					pts.append(Vector2(lerpf(1.35, -1.35, i / 8.0), 0.85 * sin(PI * i / 8.0)))
			"side":
				for i in 20:
					pts.append(Vector2.from_angle(TAU * i / 20.0) * 0.92)
			"talk": # words from a mouth
				pts = [Vector2(-1.1, -0.9), Vector2(1.1, -0.9), Vector2(1.1, 0.45), Vector2(0.05, 0.45), Vector2(-0.5, 1.1), Vector2(-0.5, 0.45), Vector2(-1.1, 0.45)]
			"lamp": # a flame
				pts = [Vector2(0, -1.35), Vector2(0.6, -0.3), Vector2(0.75, 0.35), Vector2(0.4, 0.9), Vector2(-0.4, 0.9), Vector2(-0.75, 0.35), Vector2(-0.6, -0.3)]
			"boss":
				for i in 16:
					pts.append(Vector2.from_angle(TAU * i / 16.0) * (1.25 if i % 2 == 0 else 0.7))
			_:
				pts = [Vector2(0, -1.1), Vector2(1.1, 0), Vector2(0, 1.1), Vector2(-1.1, 0)]
		for i in pts.size():
			pts[i] = at + pts[i] * s
		ci.draw_colored_polygon(pts, q[1])
	if kind == "goal":
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -0.55 * r), at + Vector2(0.45 * r, 0), at + Vector2(0, 0.55 * r), at + Vector2(-0.45 * r, 0)]), Color(0.02, 0.06, 0.06, 0.85 * a))
	if kind == "quiet":
		ci.draw_circle(at, r * 0.4, Color(0.02, 0.06, 0.06, a), true, -1.0, true)


static func _arrow(ci: CanvasItem, at: Vector2, d: Vector2, s: float, col: Color) -> void:
	for q in [[s + 3.0, Color(0.02, 0.06, 0.06, 0.9)], [s, col]]:
		var n: float = q[0]
		ci.draw_colored_polygon(PackedVector2Array([at + d * n, at - d * n * 0.8 + d.orthogonal() * n * 0.7, at - d * n * 0.4, at - d * n * 0.8 - d.orthogonal() * n * 0.7]), q[1])


func _me(ci: CanvasItem, at: Vector2, s: float) -> void:
	_arrow(ci, at, to_screen(sin(lv.hero.facing), cos(lv.hero.facing)).normalized(), s, SliceUi.IVORY)


## The way on foot to the main goal, as golden dots.
func _dots(ci: CanvasItem, put: Callable, r: float, shown: Callable) -> void:
	if lv.objectives.closing > 0.0:
		return
	for i in range(0, lv.objectives.trail.size(), 2):
		var p: Vector2 = put.call(lv.objectives.trail[i])
		if shown.call(p):
			ci.draw_circle(p, r + 1.2, Color(0.02, 0.06, 0.06, 0.55), true, -1.0, true)
			ci.draw_circle(p, r, SliceObjectives.colour("goal"), true, -1.0, true)


## Where he has to look for something himself: a soft golden round, never the place.
static func zone_(ci: CanvasItem, at: Vector2, r: float) -> void:
	var col := SliceObjectives.colour("goal")
	ci.draw_circle(at, r, Color(col, 0.20), true, -1.0, true)
	ci.draw_arc(at, r, 0.0, TAU, 64, Color(col, 0.85), 2.0, true)


func _draw_rim() -> void:
	var c := Vector2(R, R)
	rim.draw_arc(c, R, 0, TAU, 96, Color(SliceUi.SHADE, 0.95), 7.0, true)
	rim.draw_arc(c, R, 0, TAU, 96, Color(SliceUi.LEAF, 0.9), 2.0, true)
	var hp := lv.hero.position
	for l in lv.lamps:
		var p := to_screen(l.at.x - hp.x, l.at.z - hp.z) * NEAR
		if p.length() < R - 8.0 and lv.finds.found.has("lamp:" + l.id):
			rim.draw_circle(c + p, 4.0, SliceUi.LEAF_LIT if l.lit else Color(SliceUi.SHADE, 0.9), true, -1.0, true)
	for a in lv.allies.band:
		var p := to_screen(a.position.x - hp.x, a.position.z - hp.z) * NEAR
		if p.length() < R - 6.0:
			rim.draw_circle(c + p, 4.0, SliceUi.GREEN, true, -1.0, true)
	for o in lv.objectives.list:
		if o.has("zone"):
			var p := to_screen(o.zone[0] - hp.x, o.zone[1] - hp.z) * NEAR
			var r: float = o.zone[2] * NEAR
			if p.length() + r < R - 4.0:
				zone_(rim, c + p, r)
			elif p.length() > r: # it lies partly outside: where it is, as an arrow
				_arrow(rim, c + p.normalized() * (R + 9.0), p.normalized(), 11.0, SliceObjectives.colour("goal"))
	_dots(rim, func(p: Vector3) -> Vector2: return c + to_screen(p.x - hp.x, p.z - hp.z) * NEAR, 2.3, func(p: Vector2) -> bool: return p.distance_to(c) < R - 7.0 and p.distance_to(c) > 11.0)
	_me(rim, c, 9.0)
	# the last of the list first, so that what matters most lies on top
	for i in range(lv.objectives.list.size() - 1, -1, -1):
		var o: Dictionary = lv.objectives.list[i]
		if lv.objectives.closing > 0.0 and o.look == "goal": # the last one is just being ticked off
			continue
		for k in o.marks.size():
			var q: Dictionary = o.marks[k]
			var p := to_screen(q.at.x - hp.x, q.at.z - hp.z) * NEAR
			var r := (9.0 if o.look == "goal" else 5.5) * (1.0 if k == 0 else 0.6)
			if p.length() < R - 12.0:
				sign_(rim, c + p, r, o.look)
			elif k == 0: # out of the map: the way to go, as the arrow at the edge of the screen shows it
				var d := to_screen(q.dir.x, q.dir.z).normalized()
				_arrow(rim, c + d * (R + 9.0), d, 11.0 if o.look == "goal" else 7.0, SliceObjectives.colour(o.look))
				sign_(rim, c + d * (R - 9.0), r, o.look)
	if not SliceKeys.pad:
		var t := "[s_map]  Map"
		SliceUi.draw_line(rim, Vector2(-SliceUi.line_width(t, SliceUi.body_font(), 18) - 14.0, 12.0), t, SliceUi.body_font(), 18, SliceUi.IVORY, 5)
	var note := "F8  Add a note"
	SliceUi.draw_line(rim, Vector2(-SliceUi.line_width(note, SliceUi.body_font(), 15) - 14.0, 34.0), note, SliceUi.body_font(), 15, SliceUi.IVORY.darkened(0.2), 4)


# ------------------------------------------------------------------ what the large map (atlas.gd) is made of
## A border like those of the old albums: a red band between fine gold lines.
func _frame(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, INK)
	ci.draw_rect(r.grow(-2.0), Color("8f2f1e"))
	ci.draw_rect(r.grow(-6.0), Color("d9a441"), false, 1.5)
	for side in 4:
		var long := r.size.x if side % 2 == 0 else r.size.y
		var n := int(long / 34.0)
		for i in range(1, n):
			var u := long * i / n
			var p: Vector2 = [Vector2(u, 7), Vector2(r.size.x - 7, u), Vector2(u, r.size.y - 7), Vector2(7, u)][side]
			ci.draw_circle(p, 2.4, Color("f0c768"), true, -1.0, true)
	ci.draw_rect(r.grow(-12.0), INK)
	ci.draw_rect(r.grow(-13.0), PAPER)


## North, as the map lies just now.
func _compass(ci: CanvasItem, c: Vector2) -> void:
	ci.draw_circle(c, 40.0, Color(PAPER, 0.88), true, -1.0, true)
	ci.draw_arc(c, 40.0, 0, TAU, 64, INK, 2.0, true)
	ci.draw_arc(c, 35.0, 0, TAU, 64, Color("8f2f1e"), 1.5, true)
	for i in 8:
		var d := to_screen(0, -1).rotated(TAU * i / 8.0)
		var long := 31.0 if i % 2 == 0 else 17.0
		var tip := c + d * long
		var n := d.orthogonal() * 6.0
		ci.draw_colored_polygon(PackedVector2Array([c, c + d * 9.0 + n, tip]), Color("8f2f1e") if i == 0 else INK)
		ci.draw_colored_polygon(PackedVector2Array([c, c + d * 9.0 - n, tip]), Color("d9a441"))
	var f := SliceUi.title_font()
	var at := c + to_screen(0, -1) * 53.0
	ci.draw_string_outline(f, at + Vector2(-7, 8), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 7, Color(PAPER, 0.95))
	ci.draw_string(f, at + Vector2(-7, 8), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, INK)
