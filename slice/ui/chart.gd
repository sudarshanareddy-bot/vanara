class_name SliceChart
extends RefCounted
## The land drawn as a map, turned like the camera: up on the map is up on the
## screen. The small round one stands in the corner and shows on its rim where
## to go; the large one is a page of the menu.

const DOT := 0.75 ## metres to a dot of the picture
const NEAR := 2.5 ## dots of the screen to a metre on the small map
const R := 88.0
const WATER := Color("1d5f6e")
const K := 0.70710678
const DISC := """
shader_type canvas_item;
uniform sampler2D land : filter_linear, repeat_disable;
uniform vec2 corner; uniform vec2 span; uniform vec2 at;
uniform float dots; uniform float wide; uniform vec3 water : source_color;
void fragment() {
	vec2 p = (UV - 0.5) * wide;
	vec2 q = at + vec2(p.x - p.y, -p.x - p.y) * 0.70710678 / dots;
	vec2 uv = (q - corner) / span;
	vec3 c = texture(land, uv).rgb;
	vec2 out_ = step(uv, vec2(0.0)) + step(vec2(1.0), uv);
	c = mix(c, water, min(1.0, out_.x + out_.y));
	float r = length(p) / (wide * 0.5);
	c *= 1.0 - 0.35 * smoothstep(0.7, 1.0, r);
	COLOR = vec4(c, COLOR.a * (1.0 - smoothstep(0.97, 1.0, r)));
}
"""

var lv: SliceLevel
var land: ImageTexture
var corner: Vector2
var span: Vector2
var disc: ColorRect
var rim: Control


func setup(level: SliceLevel, board: Control) -> void:
	lv = level
	_paint()
	disc = ColorRect.new()
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = DISC
	m.set_shader_parameter("land", land)
	m.set_shader_parameter("corner", corner)
	m.set_shader_parameter("span", span)
	m.set_shader_parameter("dots", NEAR)
	m.set_shader_parameter("wide", R * 2.0)
	m.set_shader_parameter("water", WATER)
	disc.material = m
	board.add_child(disc)
	SliceUi.pin(disc, Control.PRESET_TOP_RIGHT, Vector2(-R * 2.0 - 34.0, 26), Vector2(R, R) * 2.0)
	rim = Control.new()
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(rim)
	SliceUi.pin(rim, Control.PRESET_TOP_RIGHT, Vector2(-R * 2.0 - 34.0, 26), Vector2(R, R) * 2.0)
	rim.draw.connect(_draw_rim)


func tick() -> void:
	(disc.material as ShaderMaterial).set_shader_parameter("at", Vector2(lv.hero.position.x, lv.hero.position.z))
	rim.queue_redraw()


## From metres on the land to a direction on the screen.
static func turn(x: float, z: float) -> Vector2:
	return Vector2(x - z, -x - z) * K


func _paint() -> void:
	var w := lv.world
	var mid := Vector2(lv.plan.d.land.middle[0], lv.plan.d.land.middle[1])
	var half := Vector2(lv.plan.d.land.half[0], lv.plan.d.land.half[1]) + Vector2(4, 4)
	corner = mid - half
	span = half * 2.0
	var img := Image.create(int(span.x / DOT), int(span.y / DOT), false, Image.FORMAT_RGB8)
	for j in img.get_height():
		for i in img.get_width():
			var p := corner + Vector2(i + 0.5, j + 0.5) * DOT
			var y := w.height(p.x, p.y)
			var c := Color("4f8f45").lerp(Color("a5bf6a"), clampf(y / 7.0, 0.0, 1.0))
			if y < SliceWorld.WATER:
				c = WATER
			elif w.grad(p.x, p.y).length() > SliceWorld.STEEP:
				c = Color("8d8672")
			else:
				c = c.lerp(Color("dcbf85"), 0.85 * (1.0 - smoothstep(-0.4, 0.6, lv.shape_dist(p))))
				c = c.lerp(Color("5a3228"), lv.corruption_at(p.x, p.y) * 0.45)
			img.set_pixel(i, j, c)
	for t in lv._tree_spots:
		_blot(img, Vector2(t.x, t.y), 1.5, Color("235c34"), 0.6)
	for b: SliceWorld.Box in w.boxes:
		var n := Vector2i((b.h * 2.0 / DOT).ceil())
		if b.h.x * b.h.y < 0.5:
			continue
		var r := b.h.length()
		for q in _around(img, b.c, r):
			var l := b.local(Vector3(corner.x + (q.x + 0.5) * DOT, 0, corner.y + (q.y + 0.5) * DOT)).abs()
			if l.x < b.h.x and l.y < b.h.y and n.x > 0:
				img.set_pixelv(q, Color("d9d0bb"))
	land = ImageTexture.create_from_image(img)


func _around(img: Image, at: Vector2, r: float) -> Array:
	var a := Vector2i(((at - corner - Vector2(r, r)) / DOT).floor()).max(Vector2i.ZERO)
	var b := Vector2i(((at - corner + Vector2(r, r)) / DOT).ceil()).min(img.get_size() - Vector2i.ONE)
	var out := []
	for j in range(a.y, b.y + 1):
		for i in range(a.x, b.x + 1):
			out.append(Vector2i(i, j))
	return out


func _blot(img: Image, at: Vector2, r: float, col: Color, k: float) -> void:
	for q in _around(img, at, r):
		if (corner + (Vector2(q) + Vector2(0.5, 0.5)) * DOT).distance_to(at) < r:
			img.set_pixelv(q, img.get_pixelv(q).lerp(col, k))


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
## Draws it as large as fits into a square of the control.
func draw_large(ci: Control) -> void:
	var s := ci.size
	var k := minf(s.x, s.y) / ((span.x + span.y) * K)
	var mid := corner + span * 0.5
	var put := func(x: float, z: float) -> Vector2: return s * 0.5 + turn(x - mid.x, z - mid.y) * k
	ci.draw_style_box(SliceUi.box(WATER, 18, SliceUi.LEAF, 2), Rect2(Vector2.ZERO, s))
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	for u in uvs:
		pts.append(put.call(corner.x + span.x * u.x, corner.y + span.y * u.y))
	ci.draw_colored_polygon(pts, Color.WHITE, uvs, land)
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
