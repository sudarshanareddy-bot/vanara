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
void fragment() {
	vec2 p = (UV - 0.5) * wide;
	vec3 c = texture(land, at + (UV - 0.5) * share).rgb;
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
	(disc.material as ShaderMaterial).set_shader_parameter("at", painting.spot(lv.hero.position.x, lv.hero.position.z))
	rim.queue_redraw()


## From metres on the land to a direction on the screen.
static func turn(x: float, z: float) -> Vector2:
	return Vector2(z - x, -x - z) * K


# ------------------------------------------------------------------ signs
## The sign of a kind of objective: its own colour and its own shape.
static func sign_(ci: CanvasItem, at: Vector2, r: float, kind: String, a := 1.0) -> void:
	for q in [[r + 3.5, Color(0.02, 0.06, 0.06, 0.9 * a)], [r, Color(SliceObjectives.colour(kind), a)]]:
		var s: float = q[0]
		var pts := PackedVector2Array()
		match kind:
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
	if kind == "quiet":
		ci.draw_circle(at, r * 0.4, Color(0.02, 0.06, 0.06, a), true, -1.0, true)


static func _arrow(ci: CanvasItem, at: Vector2, d: Vector2, s: float, col: Color) -> void:
	for q in [[s + 3.0, Color(0.02, 0.06, 0.06, 0.9)], [s, col]]:
		var n: float = q[0]
		ci.draw_colored_polygon(PackedVector2Array([at + d * n, at - d * n * 0.8 + d.orthogonal() * n * 0.7, at - d * n * 0.4, at - d * n * 0.8 - d.orthogonal() * n * 0.7]), q[1])


func _me(ci: CanvasItem, at: Vector2, s: float) -> void:
	_arrow(ci, at, turn(sin(lv.hero.facing), cos(lv.hero.facing)).normalized(), s, SliceUi.IVORY)


func _draw_rim() -> void:
	var c := Vector2(R, R)
	rim.draw_arc(c, R, 0, TAU, 96, Color(SliceUi.SHADE, 0.95), 7.0, true)
	rim.draw_arc(c, R, 0, TAU, 96, Color(SliceUi.LEAF, 0.9), 2.0, true)
	var hp := lv.hero.position
	for l in lv.lamps:
		var p := turn(l.at.x - hp.x, l.at.z - hp.z) * NEAR
		if p.length() < R - 8.0:
			rim.draw_circle(c + p, 4.0, SliceUi.LEAF_LIT if l.lit else Color(SliceUi.SHADE, 0.9), true, -1.0, true)
	for a in lv.allies.band:
		var p := turn(a.position.x - hp.x, a.position.z - hp.z) * NEAR
		if p.length() < R - 6.0:
			rim.draw_circle(c + p, 4.0, SliceUi.GREEN, true, -1.0, true)
	_me(rim, c, 9.0)
	# the last of the list first, so that what matters most lies on top
	for i in range(lv.objectives.list.size() - 1, -1, -1):
		var o: Dictionary = lv.objectives.list[i]
		if not o.on:
			continue
		for at: Vector3 in o.at:
			var p := turn(at.x - hp.x, at.z - hp.z) * NEAR
			if p.length() < R - 12.0:
				sign_(rim, c + p, 8.0, o.kind)
			else:
				var d := p.normalized()
				_arrow(rim, c + d * (R + 9.0), d, 11.0, SliceObjectives.colour(o.kind))
				sign_(rim, c + d * (R - 9.0), 7.0, o.kind)
	if not SliceKeys.pad:
		var t := "[s_map]  Map"
		SliceUi.draw_line(rim, Vector2(-SliceUi.line_width(t, SliceUi.body_font(), 18) - 14.0, 12.0), t, SliceUi.body_font(), 18, SliceUi.IVORY, 5)


# ------------------------------------------------------------------ the large map
## The part of the painting that fills the sheet.
func _cut(s: Vector2, side: float, from: Vector2) -> Rect2:
	var k := land.get_size().x / side
	return Rect2((Vector2(14, 14) - from) * k, (s - Vector2(28, 28)) * k)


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


## The far places. Until he has seen one from a lookout nobody has told him its name.
func _names(ci: CanvasItem, put: Callable) -> void:
	var font := SliceUi.title_font()
	for p in lv.world.country.places:
		var q := painting.on_map(p)
		var at: Vector2 = put.call(q.x, q.y) + Vector2(0, 13)
		var known := lv.lookouts.knows(p.name)
		var t: String = p.name if known else "?"
		var size := 23 if known else 30
		var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		at.x = clampf(at.x, w * 0.5 + 24.0, (ci as Control).size.x - w * 0.5 - 24.0)
		ci.draw_string_outline(font, at + Vector2(-w * 0.5, 10), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 9, Color(PAPER, 0.92))
		ci.draw_string(font, at + Vector2(-w * 0.5, 10), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, INK)
	for l in lv.lookouts.list:
		var at: Vector2 = put.call(l.pos.x, l.pos.z)
		var col := SliceUi.SAFFRON if l.seen else Color(PAPER, 0.95)
		ci.draw_line(at, at + Vector2(0, -20), INK, 3.0, true)
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-1, -23), at + Vector2(17, -17), at + Vector2(-1, -10)]), INK)
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(1, -20.5), at + Vector2(13, -17), at + Vector2(1, -12.5)]), col)


## Lanka and the south lie ahead, so north points down over his shoulder.
func _compass(ci: CanvasItem, c: Vector2) -> void:
	ci.draw_circle(c, 40.0, Color(PAPER, 0.88), true, -1.0, true)
	ci.draw_arc(c, 40.0, 0, TAU, 64, INK, 2.0, true)
	ci.draw_arc(c, 35.0, 0, TAU, 64, Color("8f2f1e"), 1.5, true)
	for i in 8:
		var d := turn(0, -1).rotated(TAU * i / 8.0)
		var long := 31.0 if i % 2 == 0 else 17.0
		var tip := c + d * long
		var n := d.orthogonal() * 6.0
		ci.draw_colored_polygon(PackedVector2Array([c, c + d * 9.0 + n, tip]), Color("8f2f1e") if i == 0 else INK)
		ci.draw_colored_polygon(PackedVector2Array([c, c + d * 9.0 - n, tip]), Color("d9a441"))
	var f := SliceUi.title_font()
	var at := c + turn(0, -1) * 53.0
	ci.draw_string_outline(f, at + Vector2(-7, 8), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 7, Color(PAPER, 0.95))
	ci.draw_string(f, at + Vector2(-7, 8), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, INK)


## Draws it as large as fits into a square of the control.
func draw_large(ci: Control) -> void:
	var s := ci.size
	var side := maxf(s.x, s.y) # the sheet is wider than high: a little is cut from head and foot
	var from := (s - Vector2(side, side)) * 0.5
	var put := func(x: float, z: float) -> Vector2: return from + painting.spot(x, z) * side
	_frame(ci, Rect2(Vector2.ZERO, s))
	ci.draw_texture_rect_region(land, Rect2(Vector2(14, 14), s - Vector2(28, 28)), _cut(s, side, from))
	_names(ci, put)
	_compass(ci, Vector2(s.x - 74.0, s.y - 78.0))
	var body := SliceUi.body_font()
	for n in lv.plan.d.stones:
		var p: Vector2 = put.call(n.at[0], n.at[1])
		ci.draw_circle(p, 5.0, Color(SliceUi.SHADE, 0.9), true, -1.0, true)
		ci.draw_circle(p, 3.0, SliceUi.SAFFRON, true, -1.0, true)
	for l in lv.lamps:
		var p: Vector2 = put.call(l.at.x, l.at.z)
		ci.draw_circle(p, 7.0, Color(SliceUi.SHADE, 0.95), true, -1.0, true)
		ci.draw_circle(p, 4.5, SliceUi.LEAF_LIT if l.lit else Color("6b7a72"), true, -1.0, true)
	var shown: Array = lv.objectives.list.map(func(o): return o.id)
	# what is not asked of him yet, or no longer, stands there faintly
	for g in lv.plan.camps:
		if not "camp:" + g in shown:
			var at: Array = lv.plan.camps[g].at
			_faint(ci, put.call(at[0], at[1]), "camp", "Broken" if g in lv.camps_broken else "", g in lv.camps_broken)
	for m in lv.missions:
		if not "done:" + m.id in shown:
			_faint(ci, put.call(m.d.entry[0], m.d.entry[1]), lv.objectives.kind_of(m), "Done" if m.done else "", m.done)
	if not lv.plan.boss.is_empty() and not "stage:won" in shown:
		_faint(ci, put.call(lv.plan.boss_at.x, lv.plan.boss_at.z), "boss", "", false)
	for a in lv.allies.band:
		var p: Vector2 = put.call(a.position.x, a.position.z)
		ci.draw_circle(p, 7.0, Color(SliceUi.SHADE, 0.95), true, -1.0, true)
		ci.draw_circle(p, 5.0, SliceUi.GREEN, true, -1.0, true)
	for i in range(lv.objectives.list.size() - 1, -1, -1):
		var o: Dictionary = lv.objectives.list[i]
		var spots: Array = o.at
		if spots.is_empty() and o.id.begins_with("camp:"):
			spots = [lv.ground(lv.plan.camps[o.id.trim_prefix("camp:")].at)]
		for j in spots.size():
			var p: Vector2 = put.call(spots[j].x, spots[j].z)
			sign_(ci, p, 13.0, o.kind)
			if j == 0:
				var w := body.get_string_size(o.goal, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
				var x := p.x + 24.0 if p.x + w + 34.0 < s.x else p.x - w - 24.0
				SliceUi.draw_line(ci, Vector2(x, p.y), o.goal, body, 22, SliceUi.IVORY, 8)
	_me(ci, put.call(lv.hero.position.x, lv.hero.position.z), 14.0)


func _faint(ci: CanvasItem, p: Vector2, kind: String, word: String, done: bool) -> void:
	sign_(ci, p, 8.0, kind, 0.3 if done else 0.6)
	if word != "":
		SliceUi.draw_line(ci, p + Vector2(15, 0), word, SliceUi.body_font(), 18, Color(SliceUi.IVORY, 0.8), 5)
