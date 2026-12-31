class_name SliceUi
extends RefCounted
## The look of everything on screen: palm-leaf strips written in dark ink,
## as India's books were made for two thousand years, saffron petals, lotus
## lines and deep peacock-green shade. Colours, letters, buttons and shapes
## are all here, so that the look can be changed in one place.

const INK := Color("3b1f12") ## writing on a leaf
const INK_SOFT := Color("6a4326")
const RED := Color("a3271a") ## kumkum: titles on a leaf, what matters now
const LEAF := Color("ecd29a")
const LEAF_LIT := Color("ffe9b4")
const IVORY := Color("fff4dc") ## writing on the world
const GOLD := Color("ffc24a")
const SAFFRON := Color("ff8f1f")
const SHADE := Color("0c2b2a") ## deep peacock green, behind ivory writing
const GREEN := Color("8ee07a")
const EVIL := Color("c4220f")

static var _title: Font
static var _body: Font
static var _leaf: Shader


static func title_font() -> Font:
	if _title == null:
		var f := FontVariation.new()
		f.base_font = load("res://slice/assets/fonts/Eczar.ttf")
		f.variation_opentype = {"wght": 650}
		_title = f
	return _title


static func body_font() -> Font:
	if _body == null:
		_body = load("res://slice/assets/fonts/Mukta-SemiBold.ttf")
	return _body


static func label(parent: Node, t: String, f: Font, size: int, col: Color, line := 0) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if line > 0:
		l.add_theme_color_override("font_outline_color", Color(SHADE, 0.85))
		l.add_theme_constant_override("outline_size", line)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent:
		parent.add_child(l)
	return l


static func pin(c: Control, preset: int, off: Vector2, sz: Vector2) -> void:
	c.set_anchors_preset(preset)
	c.offset_left = off.x
	c.offset_top = off.y
	c.offset_right = off.x + sz.x
	c.offset_bottom = off.y + sz.y


# ------------------------------------------------------------------ the palm leaf
const LEAF_CODE := """
shader_type canvas_item;
uniform vec2 size = vec2(400.0, 60.0);
uniform float lit = 0.0;
uniform float seed = 0.0;
uniform float hole = -1.0;
uniform float frame = 0.0;
uniform float round = 3.0;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7)) + seed * 7.3) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	vec2 p = UV * size;
	// the knife never cuts quite straight
	vec2 w = vec2(vn(vec2(p.y * 0.05, 3.0)), vn(vec2(p.x * 0.006, 9.0))) * vec2(3.5, 2.6);
	vec2 q = abs(p - size * 0.5) - size * 0.5 + round + 1.0 + w;
	float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - round;
	// the veins of a palm leaf run straight along it, close and fine
	float vein = vn(vec2(p.x * 0.0015, p.y * 0.9)) * 0.55 + vn(vec2(p.x * 0.004, p.y * 2.3)) * 0.45;
	float blot = vn(p * vec2(0.006, 0.03)) * 0.65 + vn(p * vec2(0.03, 0.09)) * 0.35;
	vec3 c = mix(vec3(0.865, 0.745, 0.515), vec3(0.965, 0.885, 0.70), vein * 0.55 + 0.35);
	c = mix(c, vec3(0.80, 0.64, 0.38), smoothstep(0.52, 0.95, blot) * mix(0.42, 0.16, frame));
	c = mix(c, c * vec3(0.66, 0.50, 0.34), smoothstep(-5.0, 0.0, d) * 0.7);
	// age browns the cut ends most
	c = mix(c, c * vec3(0.78, 0.64, 0.46), smoothstep(26.0, 0.0, min(p.x, size.x - p.x) + 8.0 * blot) * 0.7);
	c = mix(c, vec3(1.0, 0.93, 0.74), lit * 0.6);
	if (frame > 0.5) {
		float a = 1.0 - smoothstep(0.7, 1.7, abs(d + 15.0));
		float b = 1.0 - smoothstep(0.3, 1.2, abs(d + 20.0));
		c = mix(c, vec3(0.64, 0.15, 0.10), max(a, b * 0.7) * 0.72);
	}
	float al = 1.0 - smoothstep(-0.8, 0.5, d);
	if (hole > 0.0) {
		float r = length(p - vec2(hole, size.y * 0.5));
		c = mix(c, vec3(0.36, 0.20, 0.11), 1.0 - smoothstep(6.0, 7.5, r));
		c = mix(c, vec3(0.13, 0.09, 0.06), 1.0 - smoothstep(3.6, 5.0, r));
	}
	COLOR = vec4(c, al * COLOR.a);
}
"""


## Lays a leaf behind a control and keeps it as large as the control is.
static func leaf(c: Control, hole := -1.0, frame := false, seed_ := -1.0) -> ShaderMaterial:
	if _leaf == null:
		_leaf = Shader.new()
		_leaf.code = LEAF_CODE
	var m := ShaderMaterial.new()
	m.shader = _leaf
	m.set_shader_parameter("hole", hole)
	m.set_shader_parameter("frame", 1.0 if frame else 0.0)
	m.set_shader_parameter("seed", seed_ if seed_ >= 0.0 else randf() * 40.0)
	var shade := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.set_corner_radius_all(8)
	sb.shadow_color = Color(0.02, 0.06, 0.05, 0.42)
	sb.shadow_size = 9
	sb.shadow_offset = Vector2(2, 5)
	shade.add_theme_stylebox_override("panel", sb)
	var r := ColorRect.new()
	r.material = m
	for x: Control in [shade, r]:
		x.show_behind_parent = true
		x.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(x, false, Node.INTERNAL_MODE_FRONT)
		x.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fit := func(): m.set_shader_parameter("size", c.size)
	c.resized.connect(fit)
	fit.call()
	return m


# ------------------------------------------------------------------ words with buttons in them
static var _split := {}


## "Hold [s_interact] Untie" -> ["Hold ", "[s_interact]", " Untie"]
static func parts(t: String) -> Array:
	if SliceKeys.held("s_bag"):
		t = t.replace("[s_bag]", "hold [s_bag]")
	if _split.has(t):
		return _split[t]
	var out := []
	var rest := t
	while true:
		var a := rest.find("[")
		var b := rest.find("]", a)
		if a < 0 or b < 0:
			break
		if a > 0:
			out.append(rest.left(a))
		out.append(rest.substr(a, b - a + 1))
		rest = rest.substr(b + 1)
	if rest != "":
		out.append(rest)
	if _split.size() > 400:
		_split.clear()
	_split[t] = out
	return out


static func plain(t: String) -> String:
	var s := ""
	for p: String in parts(t):
		s += _word_for(p) if p.begins_with("[") else p
	return s


static func _word_for(p: String) -> String:
	match p:
		"[move]": return "Left stick" if SliceKeys.pad else "%s %s %s %s" % ["s_up", "s_left", "s_down", "s_right"].map(func(a): return SliceKeys.words(a, false))
		"[aim]": return "Right stick" if SliceKeys.pad else "Mouse"
	return SliceKeys.words(p.substr(1, p.length() - 2))


static func line_width(t: String, f: Font, size: int) -> float:
	var w := 0.0
	for p: String in parts(t):
		w += glyph_width(p.substr(1, p.length() - 2), size) if p.begins_with("[") else f.get_string_size(p, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	return w


## at: the left end of the line, on its middle height.
static func draw_line(ci: CanvasItem, at: Vector2, t: String, f: Font, size: int, col: Color, outline := 0) -> void:
	var x := at.x
	var base := at.y + (f.get_ascent(size) - f.get_descent(size)) * 0.5
	for p: String in parts(t):
		if p.begins_with("["):
			var id := p.substr(1, p.length() - 2)
			var w := glyph_width(id, size)
			draw_glyph(ci, id, Vector2(x + w * 0.5, at.y), size, col.a)
			x += w
		else:
			if outline > 0:
				ci.draw_string_outline(f, Vector2(x, base), p, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(SHADE, 0.8 * col.a))
			ci.draw_string(f, Vector2(x, base), p, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
			x += f.get_string_size(p, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


# ------------------------------------------------------------------ the buttons themselves
static func _code_of(id: String) -> String:
	match id:
		"move": return "stick:L" if SliceKeys.pad else "wasd"
		"aim": return "stick:R" if SliceKeys.pad else "mouse"
		"wheel": return SliceKeys.bound("s_wheel", true) if SliceKeys.pad else "m:4"
	if id.begins_with("code:"):
		return id.substr(5)
	if SliceKeys.pad and SliceKeys.LOW.has(id) and SliceKeys.shares(id) and not SliceKeys.low:
		return "+" + SliceKeys.bound("s_crouch", true) + "|" + SliceKeys.bound(id, true) # crouch first
	return SliceKeys.bound(id, SliceKeys.pad)


static func glyph_width(id: String, size: int) -> float:
	return _code_width(_code_of(id), size * 1.42) + size * 0.14


static func _code_width(c: String, h: float) -> float:
	if c == "":
		return h
	if c[0] == "+":
		var q := c.substr(1).split("|")
		return _code_width(q[0], h) + _code_width(q[1], h) + h * 0.1
	if c.begins_with("k:"):
		var n := SliceKeys.key_name(int(c.substr(2)))
		return maxf(h, body_font().get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, int(h * 0.56)).x + h * 0.5)
	if c == "wasd":
		return h * 2.62
	if c[0] == "m":
		return h * 0.86
	if c.begins_with("b:") and int(c.substr(2)) in [4, 6, 9, 10]:
		return h * 1.35
	if c.begins_with("a:") and int(c.substr(2)) >= 4:
		return h * 1.25
	return h


## One button, drawn round its middle; as tall as 1.42 letters of this size.
static func draw_glyph(ci: CanvasItem, id: String, at: Vector2, size: int, alpha := 1.0) -> void:
	draw_code(ci, _code_of(id), at, size * 1.42, alpha)


static var _boxes := {}


static func box(col: Color, r: float, edge := Color(0, 0, 0, 0), wide := 0) -> StyleBoxFlat:
	var key := [col, int(r), edge, wide]
	if not _boxes.has(key):
		if _boxes.size() > 300:
			_boxes.clear()
		var b := StyleBoxFlat.new()
		b.bg_color = col
		b.set_corner_radius_all(int(r))
		b.border_color = edge
		b.set_border_width_all(wide)
		b.anti_aliasing_size = 0.7
		_boxes[key] = b
	return _boxes[key]


static func _cap(ci: CanvasItem, at: Vector2, w: float, h: float, text: String, a: float) -> void:
	var r := Rect2(at - Vector2(w, h) * 0.5, Vector2(w, h))
	ci.draw_style_box(box(Color(0.16, 0.09, 0.05, 0.95 * a), h * 0.24), r)
	ci.draw_style_box(box(Color(0.80, 0.68, 0.47, a), h * 0.2), Rect2(r.position + Vector2(1.5, 1.5), r.size - Vector2(3, 3)))
	ci.draw_style_box(box(Color(1.0, 0.965, 0.87, a), h * 0.18), Rect2(r.position + Vector2(2.5, 2), r.size - Vector2(5, 3.5 + h * 0.11)))
	_letters(ci, at - Vector2(0, h * 0.045), text, h * 0.56, Color(INK, a))


static func _letters(ci: CanvasItem, at: Vector2, text: String, size: float, col: Color) -> void:
	var f := body_font()
	var s := int(size)
	var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
	# capitals stand about 0.66 of the size high
	ci.draw_string(f, at + Vector2(-w * 0.5, s * 0.33), text, HORIZONTAL_ALIGNMENT_LEFT, -1, s, col)


static func draw_code(ci: CanvasItem, c: String, at: Vector2, h: float, a := 1.0) -> void:
	if c == "":
		_letters(ci, at, "–", h * 0.6, Color(INK_SOFT, a))
		return
	if c[0] == "+": # one button, then another
		var q := c.substr(1).split("|")
		var w0 := _code_width(q[0], h)
		var w1 := _code_width(q[1], h)
		draw_code(ci, q[0], at + Vector2(-w1 * 0.5 - h * 0.05, 0), h, a)
		draw_code(ci, q[1], at + Vector2(w0 * 0.5 + h * 0.05, 0), h, a)
		return
	var dark := Color(0.13, 0.09, 0.07, 0.95 * a)
	var pale := Color(1.0, 0.965, 0.87, a)
	if c == "wasd":
		var s := h * 0.62
		var gap := s * 1.06
		var x := at + Vector2(0, 0)
		for q in [["s_up", 0, -0.5], ["s_left", -1, 0.5], ["s_down", 0, 0.5], ["s_right", 1, 0.5]]:
			_cap(ci, x + Vector2(q[1], q[2]) * gap, s, s, SliceKeys.key_name(int(SliceKeys.bound(q[0], false).substr(2))).left(2), a)
		return
	if c == "mouse" or c[0] == "m":
		var w := h * 0.78
		var r := Rect2(at - Vector2(w, h * 1.12) * 0.5, Vector2(w, h * 1.12))
		ci.draw_style_box(box(dark, w * 0.5), r)
		ci.draw_style_box(box(pale, w * 0.46), r.grow(-1.8))
		var n := int(c.substr(2)) if c != "mouse" else 0
		var hot := Color(Color("e23a1c"), a)
		var mid := at.y - h * 0.06
		if n in [1, 2]:
			var side := -1.0 if n == 1 else 1.0
			var pts := PackedVector2Array([Vector2(at.x + side * 0.8, mid)])
			for i in 9:
				var t := i / 8.0 * PI * 0.5
				var rr := w * 0.46 - 1.2
				pts.append(Vector2(at.x + side * rr * cos(t), r.position.y + 1.8 + rr - rr * sin(t)))
			pts.append(Vector2(at.x + side * 0.8, r.position.y + 2.4))
			pts.insert(1, Vector2(at.x + side * (w * 0.46 - 1.2), mid))
			ci.draw_colored_polygon(pts, hot)
		ci.draw_line(Vector2(r.position.x + 2, mid), Vector2(r.end.x - 2, mid), dark, 1.4, true)
		ci.draw_line(Vector2(at.x, r.position.y + 2), Vector2(at.x, mid), dark, 1.4, true)
		var ww := w * 0.24
		ci.draw_style_box(box(hot if n in [3, 4, 5] else dark, ww * 0.5), Rect2(at.x - ww * 0.5, r.position.y + h * 0.13, ww, h * 0.26))
		if c == "mouse":
			for d in [Vector2(-1, 0), Vector2(1, 0)]:
				_tri(ci, at + d * w * 0.68, d, h * 0.13, pale)
		if n > 5:
			_letters(ci, at + Vector2(0, h * 0.2), str(n), h * 0.4, Color(INK, a))
		return
	if c.begins_with("k:"):
		_cap(ci, at, _code_width(c, h), h, SliceKeys.key_name(int(c.substr(2))), a)
		return
	if c.begins_with("stick:") or c in ["b:7", "b:8"] or c.begins_with("a:") and int(c.substr(2)) < 4:
		var left := c == "stick:L" or c == "b:7" or c.begins_with("a:0") or c.begins_with("a:1")
		ci.draw_circle(at, h * 0.5, dark, true, -1.0, true)
		ci.draw_circle(at, h * 0.36, pale, true, -1.0, true)
		_letters(ci, at, "L" if left else "R", h * 0.46, Color(INK, a))
		if c in ["b:7", "b:8"]: # press it in
			_tri(ci, at + Vector2(0, -h * 0.44), Vector2.DOWN, h * 0.14, Color(GOLD, a))
		elif c.begins_with("a:"):
			var d := Vector2(1 if c.ends_with("+") else -1, 0) if int(c.substr(2)) % 2 == 0 else Vector2(0, 1 if c.ends_with("+") else -1)
			_tri(ci, at + d * h * 0.44, d, h * 0.13, Color(GOLD, a))
		return
	if c.begins_with("a:"):
		var w := _code_width(c, h) - 2.0
		var t := (["L2", "R2"] if SliceKeys.style == "ps" else ["LT", "RT"])[int(c.substr(2)) - 4] as String
		ci.draw_style_box(_tab(dark, h * 0.44, h * 0.12), Rect2(at - Vector2(w, h * 0.92) * 0.5, Vector2(w, h * 0.92)))
		_letters(ci, at + Vector2(0, h * 0.05), t, h * 0.5, pale)
		return
	var b := int(c.substr(2)) if c.begins_with("b:") else -1
	if b in [9, 10]:
		var w := _code_width(c, h) - 2.0
		var t := (["L1", "R1"] if SliceKeys.style == "ps" else ["LB", "RB"])[b - 9] as String
		ci.draw_style_box(_tab(dark, h * 0.26, h * 0.26), Rect2(at - Vector2(w, h * 0.7) * 0.5, Vector2(w, h * 0.7)))
		_letters(ci, at, t, h * 0.5, pale)
		return
	if b in [4, 6]:
		var w := _code_width(c, h) - 2.0
		ci.draw_style_box(box(dark, h * 0.36), Rect2(at - Vector2(w, h * 0.72) * 0.5, Vector2(w, h * 0.72)))
		if b == 6:
			for i in [-1, 0, 1]:
				ci.draw_line(at + Vector2(-h * 0.2, i * h * 0.13), at + Vector2(h * 0.2, i * h * 0.13), pale, h * 0.06, true)
		else:
			for o in [Vector2(-0.07, -0.05), Vector2(0.07, 0.06)]:
				ci.draw_rect(Rect2(at + o * h - Vector2(h * 0.15, h * 0.1), Vector2(h * 0.3, h * 0.2)), pale, false, 1.6)
		return
	if b >= 11 or c.begins_with("dpad"):
		var arm := h * 0.17
		var hot := {11: [Vector2.UP], 12: [Vector2.DOWN], 13: [Vector2.LEFT], 14: [Vector2.RIGHT]}.get(b, [Vector2.LEFT, Vector2.RIGHT]) as Array
		ci.draw_style_box(box(dark, h * 0.1), Rect2(at - Vector2(h * 0.5, arm), Vector2(h, arm * 2)))
		ci.draw_style_box(box(dark, h * 0.1), Rect2(at - Vector2(arm, h * 0.5), Vector2(arm * 2, h)))
		for d in hot:
			_tri(ci, at + d * h * 0.31, d, h * 0.17, Color(GOLD, a))
		return
	# the four round buttons
	ci.draw_circle(at, h * 0.5, dark, true, -1.0, true)
	var hue := [Color("7fd46a"), Color("ff7a63"), Color("6fb7ff"), Color("ffd257")]
	if SliceKeys.style == "ps":
		var s := h * 0.2
		var lw := h * 0.075
		match b:
			0:
				ci.draw_line(at - Vector2(s, s), at + Vector2(s, s), Color(Color("9cc3ff"), a), lw, true)
				ci.draw_line(at + Vector2(-s, s), at + Vector2(s, -s), Color(Color("9cc3ff"), a), lw, true)
			1: ci.draw_arc(at, s * 1.15, 0, TAU, 24, Color(Color("ff8a8a"), a), lw, true)
			2: ci.draw_rect(Rect2(at - Vector2(s, s), Vector2(s, s) * 2), Color(Color("f3a6e0"), a), false, lw)
			3: ci.draw_polyline(PackedVector2Array([at + Vector2(0, -s * 1.2), at + Vector2(s * 1.15, s * 0.8), at + Vector2(-s * 1.15, s * 0.8), at + Vector2(0, -s * 1.2)]), Color(Color("7fe0b8"), a), lw, true)
		return
	if b >= 0 and b < 4:
		_letters(ci, at, ["A", "B", "X", "Y"][b], h * 0.66, Color(hue[b], a))
	else:
		_letters(ci, at, str(b), h * 0.5, pale)


static func _tab(col: Color, top: float, foot: float) -> StyleBoxFlat:
	var key := ["tab", col, int(top), int(foot)]
	if not _boxes.has(key):
		var b := StyleBoxFlat.new()
		b.bg_color = col
		b.corner_radius_top_left = int(top)
		b.corner_radius_top_right = int(top)
		b.corner_radius_bottom_left = int(foot)
		b.corner_radius_bottom_right = int(foot)
		_boxes[key] = b
	return _boxes[key]


static func _tri(ci: CanvasItem, at: Vector2, d: Vector2, r: float, col: Color) -> void:
	var s := d.orthogonal()
	ci.draw_colored_polygon(PackedVector2Array([at + d * r, at - d * r * 0.6 + s * r, at - d * r * 0.6 - s * r]), col)


# ------------------------------------------------------------------ lotus and petals
## One petal standing on `foot`, leaning by `turn`.
static func petal(foot: Vector2, long: float, wide: float, turn := 0.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	const N := 9
	for side in [1.0, -1.0]:
		for i in N:
			var k: float = i / float(N) if side > 0 else 1.0 - i / float(N)
			# swells below the middle and runs out to a point
			var w := pow(sin(PI * pow(k, 0.72)), 0.9) * wide * 0.5
			out.append(foot + Vector2(side * w, -k * long).rotated(turn))
	return out


## A small lotus with a line running out to each side.
static func divider(ci: CanvasItem, at: Vector2, half: float, col: Color, r := 9.0) -> void:
	for t in [-1.05, 1.05, -0.55, 0.55, 0.0]:
		var p := petal(at + Vector2(0, r * 0.55), r * (1.65 if t == 0.0 else 1.45), r * 0.72, t)
		ci.draw_colored_polygon(p, Color(col, col.a * (1.0 if t == 0.0 else 0.72)))
	for s in [-1.0, 1.0]:
		var a := at + Vector2(s * r * 2.2, r * 0.5)
		var b := at + Vector2(s * half, r * 0.5)
		ci.draw_polyline_colors(PackedVector2Array([a, b]), PackedColorArray([col, Color(col, 0.0)]), 1.6, true)
		ci.draw_circle(a + Vector2(s * 5.0, 0), 2.2, col, true, -1.0, true)


## The soft dark ground behind ivory words: strongest under the words, gone at the ends.
static func veil(ci: CanvasItem, r: Rect2, strength := 0.62, left := true, right := true) -> void:
	var c := Color(SHADE, strength)
	var n := Color(SHADE, 0.0)
	var e := minf(r.size.x * 0.28, 90.0)
	var x := [r.position.x, r.position.x + (e if left else 0.0), r.end.x - (e if right else 0.0), r.end.x]
	var y0 := r.position.y
	var y1 := r.end.y
	for q in [[0, 1, n, c], [1, 2, c, c], [2, 3, c, n]]:
		if x[q[1]] - x[q[0]] > 0.5:
			ci.draw_polygon(PackedVector2Array([Vector2(x[q[0]], y0), Vector2(x[q[1]], y0), Vector2(x[q[1]], y1), Vector2(x[q[0]], y1)]), PackedColorArray([q[2], q[3], q[3], q[2]]))


# ------------------------------------------------------------------ the little pictures
static var _icons := {}


const SILENT := {"nameshield": "stillness", "namestone": "silentstone"} ## the same signs without Rama's name, until Angada knows it


static func icon(what: String) -> Texture2D:
	if not SliceDevotion.rama_known:
		what = SILENT.get(what, what)
	if not _icons.has(what): # kept: what is drawn must outlive the drawing
		_icons[what] = load("res://slice/ui/icons/%s.svg" % ("hands" if what == "fists" else what))
	return _icons[what]


static func draw_icon(ci: CanvasItem, what: String, at: Vector2, size: float, col := Color.WHITE) -> void:
	ci.draw_texture_rect(icon(what), Rect2(at - Vector2(size, size) * 0.5, Vector2(size, size)), false, col)
