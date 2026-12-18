class_name Look
extends RefCounted
## All the game's drawings. Everything is drawn from simple shapes with a
## bold dark outline, so it can be changed by numbers in data files.
##
## To replace any drawing with your own picture: save a PNG named after its
## look id (for example "tree_banyan.png", "char_angada.png", "prop_temple.png")
## into the art/ folder. The bottom-centre of the picture is placed on the
## object's feet. The game uses your picture instead of the built-in drawing.

const INK := Color("2b1d14")
static var _tex_cache := {}


static func tex(look_id: String) -> Texture2D:
	if _tex_cache.has(look_id):
		return _tex_cache[look_id]
	var t: Texture2D = null
	var ext := Game.external_dir("art").path_join(look_id + ".png")
	if FileAccess.file_exists(ext):
		var img := Image.load_from_file(ext)
		if img:
			t = ImageTexture.create_from_image(img)
	if t == null and ResourceLoader.exists("res://art/%s.png" % look_id):
		t = load("res://art/%s.png" % look_id)
	_tex_cache[look_id] = t
	return t


static func clear_cache() -> void:
	_tex_cache.clear()


static func draw_tex(ci: CanvasItem, t: Texture2D, feet: Vector2, scale: float, flip := false, mod := Color.WHITE) -> void:
	var sz := t.get_size() * scale
	var r := Rect2(feet - Vector2(sz.x / 2.0, sz.y), sz)
	if flip:
		ci.draw_set_transform(feet, 0.0, Vector2(-1, 1))
		r.position = Vector2(-sz.x / 2.0, -sz.y)
	ci.draw_texture_rect(t, r, false, mod)
	ci.draw_set_transform(Vector2.ZERO)


# ------------------------------------------------------------------ helpers
static func jit(v: Vector2, _i: int) -> Vector2:
	# Lines used to "boil" (move a little 10 times a second). Removed after the
	# 18 Dec playtest: everything must stay still.
	return v


static func line(ci: CanvasItem, pts: Array, col: Color, w: float, seed := 0) -> void:
	var p := PackedVector2Array()
	for i in pts.size():
		p.append(jit(pts[i], seed + i * 2))
	ci.draw_polyline(p, col, w, true)
	ci.draw_circle(p[0], w * 0.5, col)
	ci.draw_circle(p[p.size() - 1], w * 0.5, col)
	for i in range(1, p.size() - 1):
		ci.draw_circle(p[i], w * 0.5, col)


static func circ(ci: CanvasItem, c: Vector2, r: float, fill: Color, w := 3.0, ink := INK) -> void:
	c = jit(c, int(r * 7.0))
	ci.draw_circle(c, r + w * 0.5, ink)
	ci.draw_circle(c, maxf(0.5, r - w * 0.5), fill)


static func ellipse_pts(c: Vector2, rx: float, ry: float, rot := 0.0, n := 22) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		p.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	return p


static func ellipse(ci: CanvasItem, c: Vector2, rx: float, ry: float, fill: Color, w := 3.0, rot := 0.0, ink := INK) -> void:
	var p := ellipse_pts(c, rx, ry, rot)
	ci.draw_colored_polygon(p, fill)
	if w > 0.0:
		p.append(p[0])
		ci.draw_polyline(p, ink, w, true)


static func poly(ci: CanvasItem, pts: Array, fill: Color, w := 3.0, ink := INK, seed := 0) -> void:
	var p := PackedVector2Array()
	for i in pts.size():
		p.append(jit(pts[i], seed + i))
	if fill.a > 0.0 and Geometry2D.triangulate_polygon(p).size() > 0:
		ci.draw_colored_polygon(p, fill)
	if w > 0.0:
		p.append(p[0])
		ci.draw_polyline(p, ink, w, true)


static func blobs(ci: CanvasItem, o: Vector2, s: float, sw: float, list: Array, c1: Color, c2: Color) -> void:
	for b in list:
		ci.draw_circle(jit(o + Vector2(b[0] + sw, b[1]) * s, b[0]), b[2] * s + 2.0, INK)
	for b in list:
		ci.draw_circle(jit(o + Vector2(b[0] + sw, b[1]) * s, b[0]), b[2] * s - 1.4, c1)
	for b in list:
		ci.draw_circle(o + Vector2(b[0] + sw - 5, b[1] - 6) * s, b[2] * s * 0.5, c2)


static func shadow(ci: CanvasItem, at: Vector2, w: float, z := 0.0) -> void:
	var s := maxf(0.4, 1.0 - z / 160.0)
	ellipse(ci, at, w * s, w * 0.38 * s, Color(0.16, 0.12, 0.04, 0.25), 0.0)


static func col(d: Dictionary, key: String, fallback: String) -> Color:
	var v: Variant = d.get(key, fallback)
	if v == null or str(v) == "":
		return Color(0, 0, 0, 0)
	return Color(str(v))


# ------------------------------------------------------------------ characters
## style: from data/characters/<id>.json. pose keys:
## walk (phase), moving, face (Vector2), arm (angle or null), carry, roll (0..1),
## dead (0..1), flash, ouch, sq (squash), scale, weapon_glow
static func stick(ci: CanvasItem, feet: Vector2, style: Dictionary, pose: Dictionary) -> void:
	var s: float = float(style.get("scale", 1.0)) * float(pose.get("scale", 1.0))
	var face: Vector2 = pose.get("face", Vector2(0, 1))
	var ph: float = pose.get("walk", 0.0)
	var moving: bool = pose.get("moving", false)
	var side := absf(face.x) > absf(face.y) * 0.8
	var back := (not side) and face.y < 0
	var fl := -1.0 if face.x < 0 else 1.0
	var flash: bool = pose.get("flash", false)
	var ink := Color.WHITE if flash else col(style, "ink", "2b1d14")
	var lw: float = float(style.get("line", 3.6))
	var sq: float = pose.get("sq", 1.0)
	var clock := Game.clock
	var bob := absf(sin(ph)) * 3.0 if moving else sin(clock * 3.0) * 0.8
	var rot := 0.0
	if pose.get("roll", 0.0) > 0.0:
		rot = (1.0 - pose.roll) * TAU * fl
	if pose.get("dead", 0.0) > 0.0:
		rot = minf(1.0, pose.dead * 3.0) * PI / 2.0
	var tex_id := "char_" + str(style.get("id", ""))
	var t := tex(tex_id)
	if t:
		ci.draw_set_transform(feet, rot, Vector2(1, sq))
		draw_tex(ci, t, Vector2.ZERO, s * 0.5, fl < 0, Color(4, 4, 4) if flash else Color.WHITE)
		ci.draw_set_transform(Vector2.ZERO)
		return
	ci.draw_set_transform(feet, rot, Vector2(fl * (2.0 - sq) * s, sq * s))
	var hip_y := -24.0 - bob
	var neck_y := -46.0 - bob
	var hy := -58.0 - bob
	var lean := (4.0 if side else 0.0) if moving else 0.0
	var tailc := Color.WHITE if flash else col(style, "tail", "")
	if tailc.a > 0 and not back:
		var tw := sin(clock * 3.0) * 3.0 + (sin(ph * 2.0) * 3.0 if moving else 0.0)
		line(ci, [Vector2(-2, hip_y + 2), Vector2(-14, hip_y - 4), Vector2(-22 + tw, hip_y - 18), Vector2(-14 + tw, hip_y - 28), Vector2(-9 + tw, hip_y - 22)], tailc, 3.0, 40)
	# legs
	var sw := sin(ph) if moving else 0.0
	var legc := ink
	if side:
		line(ci, [Vector2(lean, hip_y), Vector2(sw * 7 + lean * 0.5, hip_y + 12), Vector2(sw * 12, 0)], legc, lw, 1)
		line(ci, [Vector2(lean, hip_y), Vector2(-sw * 7 + lean * 0.5, hip_y + 12), Vector2(-sw * 12, 0)], legc, lw, 5)
	else:
		line(ci, [Vector2(-1, hip_y), Vector2(-5, hip_y + 12), Vector2(-7, -maxf(0, sw) * 6)], legc, lw, 1)
		line(ci, [Vector2(1, hip_y), Vector2(5, hip_y + 12), Vector2(7, -maxf(0, -sw) * 6)], legc, lw, 5)
	var cloth := col(style, "cloth", "")
	if cloth.a > 0:
		poly(ci, [Vector2(-8, hip_y - 4), Vector2(8, hip_y - 4), Vector2(10, hip_y + 8), Vector2(-10, hip_y + 8)], Color.WHITE if flash else cloth, 2.4, ink, 9)
	# body
	var armor := col(style, "armor", "")
	if armor.a > 0:
		ellipse(ci, Vector2(lean * 1.2, (hip_y + neck_y) / 2.0), 9.5 * float(style.get("bulk", 1.0)), 12, Color.WHITE if flash else armor, 2.4, 0.0, ink)
	line(ci, [Vector2(lean, hip_y), Vector2(lean * 1.5, neck_y)], ink, lw, 13)
	var sash := col(style, "sash", "")
	if sash.a > 0:
		line(ci, [Vector2(lean - 6, neck_y + 3), Vector2(lean + 7, hip_y - 3)], Color.WHITE if flash else sash, 4.0, 60)
	# arms + weapon
	var sx := lean * 1.5
	var sy := neck_y + 5
	var swing := sin(ph) * 0.6 if moving else 0.0
	var carry: bool = pose.get("carry", false)
	if carry:
		line(ci, [Vector2(sx, sy), Vector2(sx - 9, sy - 12), Vector2(sx - 5, sy - 30)], ink, lw, 20)
	elif side:
		line(ci, [Vector2(sx, sy), Vector2(sx - 6 - swing * 8, sy + 10), Vector2(sx - 8 - swing * 12, sy + 20)], ink, lw, 20)
	else:
		line(ci, [Vector2(sx, sy), Vector2(sx - 10, sy + 9), Vector2(sx - 13, sy + 19)], ink, lw, 20)
	var hand := Vector2.ZERO
	var wa := -1.1
	var arm: Variant = pose.get("arm", null)
	if carry:
		hand = Vector2(sx + 5, sy - 30)
		line(ci, [Vector2(sx, sy), Vector2(sx + 9, sy - 12), hand], ink, lw, 24)
		wa = 1.9
	elif arm != null:
		var a: float = arm
		hand = Vector2(sx + cos(a) * 20, sy + sin(a) * 20)
		line(ci, [Vector2(sx, sy), Vector2(sx + cos(a) * 10 + 2, sy + sin(a) * 10 + 2), hand], ink, lw, 24)
		wa = a
	else:
		hand = Vector2(sx + 9 + swing * 8, sy + 17)
		line(ci, [Vector2(sx, sy), Vector2(sx + 8, sy + 9), hand], ink, lw, 24)
	if not carry:
		_weapon(ci, str(pose.get("weapon", style.get("weapon", "none"))), hand, wa, style, flash, ink)
	# head
	var headc := Color.WHITE if flash else col(style, "head", "c98a4b")
	var hr: float = float(style.get("head_size", 12.0))
	var look := 0.0 if moving else sin(clock * 0.6 + feet.x) * 1.5
	var hx := lean * 1.6 + (1.0 if side else 0.0) + look
	if style.get("ears", false):
		for ex in ([-8.0] if side else [-hr, hr]):
			circ(ci, Vector2(hx + ex, hy - 2), 4.5, headc, 2.4, ink)
	circ(ci, Vector2(hx, hy), hr, headc, lw, ink)
	if style.get("dots", false):
		for i in 6:
			ci.draw_circle(Vector2(hx + cos(i * 1.1) * hr * 0.6, hy + sin(i * 1.7) * hr * 0.6), 1.3, ink)
	if style.get("horns", false):
		for ex in ([2.0] if side else [-6.0, 6.0]):
			poly(ci, [Vector2(hx + ex - 3, hy - hr + 3), Vector2(hx + ex * 1.6 + (6.0 if side else 0.0), hy - hr - 10), Vector2(hx + ex + 3, hy - hr + 2)], Color("f2ead2"), 2.0, ink, 70)
	if not back:
		var muz := col(style, "muzzle", "")
		if muz.a > 0:
			ellipse(ci, Vector2(hx + (5.0 if side else 0.0), hy + 4), 6.0 if side else 7.5, 5.5, Color.WHITE if flash else muz, 2.0, 0.0, ink)
		var eo := 0.0 if side else clampf(face.x * 3.0, -3.0, 3.0)
		var eyes := [6.0] if side else [-4.5 + eo, 4.5 + eo]
		var blink := fmod(clock + feet.x * 0.013, 3.4) < 0.13
		var eyec := col(style, "eye", "")
		for e in eyes:
			if pose.get("ouch", false):
				line(ci, [Vector2(hx + e - 2.5, hy - 4.5), Vector2(hx + e + 2.5, hy + 0.5)], ink, 2.0, 80)
				line(ci, [Vector2(hx + e + 2.5, hy - 4.5), Vector2(hx + e - 2.5, hy + 0.5)], ink, 2.0, 82)
			elif eyec.a > 0:
				ci.draw_circle(Vector2(hx + e, hy - 2), 2.6, eyec)
			elif blink:
				line(ci, [Vector2(hx + e - 2.5, hy - 2), Vector2(hx + e + 2.5, hy - 2)], ink, 2.0, 84)
			else:
				ci.draw_circle(Vector2(hx + e, hy - 2.5), 3.8, ink)
				ci.draw_circle(Vector2(hx + e, hy - 2.5), 2.8, Color.WHITE)
				ci.draw_circle(Vector2(hx + e + (1.0 if side else eo * 0.4), hy - 2), 1.9, ink)
		if style.get("angry", false):
			line(ci, [Vector2(hx - 8, hy - 7), Vector2(hx - 1, hy - 4)], ink, 2.0, 70)
			line(ci, [Vector2(hx + 8, hy - 7), Vector2(hx + 1, hy - 4)], ink, 2.0, 72)
		if muz.a > 0:
			ci.draw_arc(Vector2(hx + (6.0 if side else eo * 0.6), hy + 4), 3.0, 0.3, PI - 0.3, 8, ink, 2.0, true)
		if style.get("beard", false):
			poly(ci, [Vector2(hx - 8, hy + 5), Vector2(hx, hy + 20), Vector2(hx + 8, hy + 5)], Color("f2e6cf"), 2.0, ink, 90)
	var crown := col(style, "crown", "")
	if crown.a > 0:
		poly(ci, [Vector2(hx - 7, hy - hr + 3), Vector2(hx - 6, hy - hr - 4), Vector2(hx - 2, hy - hr), Vector2(hx, hy - hr - 9), Vector2(hx + 2, hy - hr), Vector2(hx + 6, hy - hr - 4), Vector2(hx + 7, hy - hr + 3)], Color.WHITE if flash else crown, 2.0, ink, 30)
		ci.draw_circle(Vector2(hx, hy - hr), 1.8, Color("e0402a"))
	var hair := col(style, "hair", "")
	if hair.a > 0:
		ci.draw_arc(Vector2(hx, hy), hr - 1, PI * 1.05, PI * 1.95, 12, hair, 5.0, true)
		if style.get("topknot", false):
			circ(ci, Vector2(hx, hy - hr - 3), 4.5, hair, 2.0, ink)
	if tailc.a > 0 and back:
		var tw2 := sin(clock * 4.0) * 4.0
		line(ci, [Vector2(0, hip_y + 2), Vector2(6, hip_y + 8), Vector2(14 + tw2, hip_y - 6), Vector2(8 + tw2, hip_y - 16)], tailc, 3.0, 40)
	ci.draw_set_transform(Vector2.ZERO)


static func weapon_icon(ci: CanvasItem, c: Vector2, w: String, style: Dictionary) -> void:
	## Small picture of a weapon for the HUD weapon bar.
	match w:
		"sling":
			line(ci, [c + Vector2(-16, 16), c + Vector2(0, -4), c + Vector2(16, 16)], Color("8a5a30"), 4.0)
			line(ci, [c + Vector2(0, -4), c + Vector2(0, -18)], Color("8a5a30"), 4.0)
			circ(ci, c + Vector2(0, -20), 5, Color("c8c2b8"), 2.0)
		"bow":
			ci.draw_arc(c + Vector2(-8, 0), 20, -1.2, 1.2, 14, Color("8a5a30"), 4.0, true)
			ci.draw_line(c + Vector2(-8, 0) + Vector2(cos(-1.2), sin(-1.2)) * 20, c + Vector2(-8, 0) + Vector2(cos(1.2), sin(1.2)) * 20, INK, 1.5, true)
			ci.draw_line(c + Vector2(-6, 0), c + Vector2(18, 0), INK, 2.5, true)
		_:
			_weapon(ci, w, c + Vector2(-12, 16), -0.9, style, false, INK)


static func _weapon(ci: CanvasItem, w: String, hand: Vector2, a: float, style: Dictionary, flash: bool, ink: Color) -> void:
	var big: float = float(style.get("weapon_size", 1.0))
	match w:
		"gada":
			var e := hand + Vector2(cos(a), sin(a)) * 30.0 * big
			line(ci, [hand, e], Color.WHITE if flash else Color("6b4423"), 3.4, 30)
			ellipse(ci, e, 8.5 * big, 9.5 * big, Color.WHITE if flash else col(style, "weapon_color", "f3c23f"), 2.6, a, ink)
		"club":
			var e := hand + Vector2(cos(a), sin(a)) * 34.0 * big
			line(ci, [hand, e], Color("8a5a30"), 7.0 * big, 30)
		"tree":
			var e := hand + Vector2(cos(a), sin(a)) * 60.0
			line(ci, [hand, e], Color("7a5030"), 8.0, 30)
			blobs(ci, e, 0.5, 0.0, [[0, 0, 26], [-16, 8, 18], [16, 8, 18]], Color("3f8f2a"), Color("5fae35"))
		"sword":
			var e := hand + Vector2(cos(a), sin(a)) * 32.0 * big
			line(ci, [hand, e], Color.WHITE if flash else Color("9aa3ad"), 4.5, 34)
			line(ci, [hand, e], ink, 1.6, 36)
		"spear":
			var e := hand + Vector2(cos(a), sin(a)) * 46.0 * big
			var b := hand - Vector2(cos(a), sin(a)) * 14.0
			line(ci, [b, e], Color("8a5a30"), 3.0, 34)
			poly(ci, [e + Vector2(cos(a), sin(a)) * 10, e + Vector2(-sin(a), cos(a)) * 4, e - Vector2(-sin(a), cos(a)) * 4], Color("c9ced4"), 1.6, ink, 35)
		"axe":
			var e := hand + Vector2(cos(a), sin(a)) * 40.0 * big
			line(ci, [hand, e], Color("6b4423"), 4.0, 34)
			ellipse(ci, e, 12 * big, 7 * big, Color("c9ced4"), 2.4, a + PI / 2, ink)
		"bow":
			ci.draw_arc(hand, 16, a - 1.2, a + 1.2, 10, Color("8a5a30"), 3.0, true)
		"sling":
			line(ci, [hand, hand + Vector2(cos(a), sin(a)) * 14.0], Color("8a5a30"), 3.0, 34)
		"staff":
			var e := hand + Vector2(cos(a), sin(a)) * 40.0
			line(ci, [hand - Vector2(cos(a), sin(a)) * 18, e], Color("8a5a30"), 3.0, 34)
			circ(ci, e, 4.5, col(style, "weapon_color", "8fd3ff"), 2.0, ink)
		"drum":
			ellipse(ci, hand + Vector2(4, 4), 10, 7, Color("c0502a"), 2.4)
		"fan":
			ellipse(ci, hand + Vector2(6, -4), 10, 6, Color("d8b04a"), 2.0)


# ------------------------------------------------------------------ animals
static func animal(ci: CanvasItem, feet: Vector2, kind: String, style: Dictionary, pose: Dictionary) -> void:
	var t := tex("char_" + kind)
	var face: Vector2 = pose.get("face", Vector2(1, 0))
	var fl := -1.0 if face.x < 0 else 1.0
	var flash: bool = pose.get("flash", false)
	var s: float = float(style.get("scale", 1.0)) * float(pose.get("scale", 1.0))
	if t:
		draw_tex(ci, t, feet, s * 0.5, fl < 0, Color(4, 4, 4) if flash else Color.WHITE)
		return
	var body := Color.WHITE if flash else col(style, "head", "6b4a32")
	var ph: float = pose.get("walk", 0.0)
	var rot := minf(1.0, float(pose.get("dead", 0.0)) * 3.0) * PI / 2.0
	ci.draw_set_transform(feet, rot, Vector2(fl * s, s))
	match str(style.get("body", "boar")):
		"snake":
			var pts := []
			var up: float = pose.get("rise", 0.0)
			for i in 9:
				pts.append(Vector2(-28 + i * 6, -4 + sin(Game.clock * 6 + i) * 3 - (up * (i - 4) * 4 if i > 4 else 0.0)))
			line(ci, pts, INK, 9, 3)
			line(ci, pts, body, 6, 3)
			circ(ci, pts[8] + Vector2(3, 0), 5, body, 2.4)
			ci.draw_circle(pts[8] + Vector2(5, -2), 1.5, INK)
		"crab":
			for i in 3:
				line(ci, [Vector2(-10 + i * 6, -8), Vector2(-18 + i * 4, 0)], INK, 2.4, i)
				line(ci, [Vector2(10 - i * 6, -8), Vector2(18 - i * 4, 0)], INK, 2.4, i + 5)
			ellipse(ci, Vector2(0, -12), 18, 11, body, 3.0)
			circ(ci, Vector2(20, -20), 6, body, 2.4)
			circ(ci, Vector2(-20, -20), 6, body, 2.4)
		"croc":
			ellipse(ci, Vector2(0, -8), 34, 9, body, 3.0)
			poly(ci, [Vector2(30, -12), Vector2(56, -8), Vector2(30, -3)], body, 3.0)
			for i in 5:
				line(ci, [Vector2(-20 + i * 10, -16), Vector2(-16 + i * 10, -20)], INK, 2.0, i)
		"elephant":
			var b := sin(ph) * 2.0
			for lx in [-22.0, -8.0, 10.0, 24.0]:
				line(ci, [Vector2(lx, -30), Vector2(lx + sin(ph + lx) * 4.0, 0)], INK, 11.0, int(lx))
				line(ci, [Vector2(lx, -30), Vector2(lx + sin(ph + lx) * 4.0, 0)], body, 7.0, int(lx))
			ellipse(ci, Vector2(0, -48 - b), 40, 26, body, 3.0)
			circ(ci, Vector2(38, -60 - b), 18, body, 3.0)
			line(ci, [Vector2(52, -58 - b), Vector2(60, -40), Vector2(56, -24)], INK, 9.0, 4)
			line(ci, [Vector2(52, -58 - b), Vector2(60, -40), Vector2(56, -24)], body, 5.0, 4)
			ellipse(ci, Vector2(0, -76 - b), 22, 8, Color("c0402a"), 2.4)
		"vulture":
			ellipse(ci, Vector2(0, -26), 14, 18, body, 3.0)
			for sgn in [-1.0, 1.0]:
				poly(ci, [Vector2(sgn * 8, -34), Vector2(sgn * 44, -44 + sin(Game.clock * 3) * 6), Vector2(sgn * 10, -18)], body, 3.0)
			circ(ci, Vector2(0, -50), 8, Color("e8d0b0"), 2.6)
		_:
			# boar
			var b := absf(sin(ph)) * 2.0
			for lx in [-14.0, -6.0, 8.0, 16.0]:
				line(ci, [Vector2(lx, -12), Vector2(lx + sin(ph + lx) * 4.0, 0)], INK, 3.2, int(lx))
			ellipse(ci, Vector2(0, -20 - b), 24, 13, body, 3.0)
			ellipse(ci, Vector2(24, -22 - b), 9, 8, body, 3.0)
			poly(ci, [Vector2(30, -18 - b), Vector2(36, -26 - b), Vector2(33, -16 - b)], Color("f2ead2"), 1.8)
			ci.draw_circle(Vector2(25, -26 - b), 1.8, INK)
			line(ci, [Vector2(-8, -32 - b), Vector2(0, -36 - b), Vector2(8, -32 - b)], INK, 2.4, 9)
	ci.draw_set_transform(Vector2.ZERO)


# ------------------------------------------------------------------ trees
const TREES := {
	"mango": {"trunk": "8a5a30", "c1": "4f9b2a", "c2": "7cc63e", "h": 46, "w": 8, "shape": "round"},
	"banyan": {"trunk": "7a5030", "c1": "3f8f2a", "c2": "5fae35", "h": 50, "w": 13, "shape": "wide", "roots": true},
	"peepal": {"trunk": "8a6a40", "c1": "5aa03a", "c2": "8cd05a", "h": 54, "w": 11, "shape": "heart"},
	"neem": {"trunk": "9a6a3e", "c1": "6fbf3c", "c2": "9ad85a", "h": 40, "w": 6, "shape": "feather"},
	"bamboo": {"trunk": "a8b84a", "c1": "8cc04a", "c2": "b8e070", "h": 120, "w": 3, "shape": "bamboo"},
	"sal": {"trunk": "6e4a2a", "c1": "3d8a32", "c2": "62b048", "h": 80, "w": 7, "shape": "tall"},
	"teak": {"trunk": "8a6a4a", "c1": "6a9a2a", "c2": "a0c850", "h": 60, "w": 8, "shape": "broad"},
	"arjuna": {"trunk": "c8b8a0", "c1": "4a9a3a", "c2": "72c05a", "h": 56, "w": 9, "shape": "lean"},
	"bael": {"trunk": "7a6040", "c1": "5a9a30", "c2": "88c850", "h": 44, "w": 7, "shape": "round", "fruit": "c8d850"},
	"amla": {"trunk": "8a6a40", "c1": "7ab840", "c2": "a8e070", "h": 24, "w": 5, "shape": "bush", "fruit": "d8f0a0"},
	"ashoka": {"trunk": "6b4423", "c1": "2f7a2a", "c2": "3a8a30", "h": 30, "w": 6, "shape": "cone"},
	"sandalwood": {"trunk": "a06a40", "c1": "4a8a4a", "c2": "70b070", "h": 42, "w": 6, "shape": "round"},
	"khair": {"trunk": "5a3a22", "c1": "8aa040", "c2": "b0c868", "h": 34, "w": 5, "shape": "flat", "thorns": true},
	"palm": {"trunk": "b08452", "c1": "4e9f2e", "c2": "5fb236", "h": 118, "w": 13, "shape": "palm"},
}


static func tree(ci: CanvasItem, feet: Vector2, variant: String, s: float, sway: float, fruit := 0, hidden := false) -> void:
	var t := tex("tree_" + variant)
	if t:
		draw_tex(ci, t, feet, s * 0.5)
		return
	var d: Dictionary = TREES.get(variant, TREES.mango)
	var c1 := Color(d.c1)
	var c2 := Color(d.c2)
	if hidden:
		c1 = c1.darkened(0.15)
	var h: float = d.h
	var w: float = d.w
	var tc := Color(d.trunk)
	ci.draw_set_transform(feet, 0.0, Vector2(s, s))
	var shape: String = d.shape
	if d.get("roots", false):
		for rx in [-40.0, -28.0, 30.0, 42.0, -12.0, 14.0]:
			line(ci, [Vector2(rx + sway, -60), Vector2(rx + sway * 0.5 + 3, -30), Vector2(rx, -2)], Color("6b4423"), 2.0, int(rx))
	if shape == "palm":
		ci.draw_set_transform(Vector2.ZERO)
		_palm(ci, feet, s, sway, fruit)
		return
	if shape == "bamboo":
		for i in 5:
			var x := -14.0 + i * 7.0
			var top := Vector2(x + sway * (1.0 + i * 0.3), -h + i * 9)
			line(ci, [Vector2(x, 0), top], INK, 6.0, i)
			line(ci, [Vector2(x, 0), top], tc, 3.6, i)
			for k in 4:
				var p := Vector2(x, 0).lerp(top, 0.25 + k * 0.2)
				line(ci, [p + Vector2(-3, 0), p + Vector2(3, 0)], INK, 1.6, k)
				poly(ci, [p, p + Vector2(14 * (1 if k % 2 else -1), -8), p + Vector2(4 * (1 if k % 2 else -1), -2)], c1, 1.6, INK, k)
		ci.draw_set_transform(Vector2.ZERO)
		return
	poly(ci, [Vector2(-w, 0), Vector2(-w * 0.7, -h), Vector2(w * 0.7, -h), Vector2(w, 0)], tc, 3.0)
	line(ci, [Vector2(-2, -8), Vector2(-1, -h * 0.6)], tc.darkened(0.3), 2.0, 3)
	var bl := []
	match shape:
		"wide": bl = [[-40, -64, 24], [40, -64, 24], [-20, -78, 28], [20, -80, 28], [0, -96, 26], [-34, -90, 18], [34, -92, 18], [0, -62, 24]]
		"heart": bl = [[-22, -70, 24], [22, -70, 24], [0, -90, 30], [0, -60, 22], [-14, -104, 18], [14, -104, 18], [0, -118, 12]]
		"feather":
			for i in 11:
				var a := i * 2.4
				bl.append([cos(a) * (10 + i * 2.2), -74 + sin(a) * (8 + i * 1.4) - i, 11])
		"tall": bl = [[0, -84, 18], [-12, -100, 16], [12, -104, 16], [0, -122, 18], [-8, -140, 13], [8, -144, 12], [0, -156, 10]]
		"broad": bl = [[-30, -66, 22], [30, -66, 22], [0, -80, 30], [-16, -94, 20], [16, -96, 20]]
		"lean": bl = [[10, -62, 20], [30, -72, 22], [50, -64, 18], [24, -90, 20]]
		"bush": bl = [[-14, -18, 14], [14, -18, 14], [0, -28, 16], [0, -12, 14]]
		"flat": bl = [[-30, -40, 14], [-10, -44, 16], [12, -44, 16], [30, -40, 14]]
		"cone":
			for i in 5:
				var ww := 38.0 - i * 6.0
				var yy := -(34.0 + i * 20.0)
				var dx := sway * (i / 4.0)
				poly(ci, [Vector2(-ww + dx, yy), Vector2(dx, yy - 34), Vector2(ww + dx, yy), Vector2(dx, yy + 10)], c1 if i % 2 else c2.darkened(0.1), 3.0, INK, i * 3)
			for i in 5:
				ci.draw_circle(Vector2(sin(i * 2.1) * 18, -(50 + i * 17)), 2.6, Color("ff7a2a"))
			ci.draw_set_transform(Vector2.ZERO)
			return
		_: bl = [[-24, -62, 26], [22, -64, 26], [0, -82, 30], [-12, -96, 22], [14, -98, 22], [0, -58, 24]]
	ci.draw_set_transform(Vector2.ZERO)
	blobs(ci, feet, s, sway, bl, c1, c2)
	ci.draw_set_transform(feet, 0.0, Vector2(s, s))
	if d.get("thorns", false):
		for i in 8:
			var p := Vector2(-34 + i * 9, -36 - (i % 3) * 5)
			line(ci, [p, p + Vector2(3, -6)], INK, 1.6, i)
	var fc := Color(d.get("fruit", "ffb12e"))
	var spots := [[-20, -70], [18, -74], [2, -92], [-8, -60], [26, -60]]
	for i in mini(fruit, spots.size()):
		ellipse(ci, Vector2(spots[i][0] + sway, spots[i][1]), 6, 8, fc, 2.0, 0.3)
	ci.draw_set_transform(Vector2.ZERO)


static func _palm(ci: CanvasItem, feet: Vector2, s: float, sway: float, fruit: int) -> void:
	var lean := fmod(feet.x * 0.37, 1.0) * 30.0 - 15.0
	var top := feet + Vector2(lean * s, -118 * s)
	var pts := []
	for i in 9:
		var q := i / 8.0
		pts.append(feet.lerp(top, q) + Vector2(lean * 0.2 * s * 2 * q * (1 - q), 0))
	line(ci, pts, INK, 13 * s + 6, 2)
	line(ci, pts, Color("b08452"), 13 * s, 2)
	for i in 7:
		var a := -PI / 2 + (i - 3) * 0.55 + sway * 0.02
		var L := 58 * s
		var e := top + Vector2(cos(a) * L * 1.2, sin(a) * L * 0.55 + 18 * s)
		var mid := (top + e) / 2.0
		poly(ci, [top, mid + Vector2(sin(a) * 10, -22 * s), e, mid + Vector2(0, -6 * s)], Color("4e9f2e") if i % 2 else Color("5fb236"), 2.6, INK, i)
	for i in mini(fruit, 3):
		circ(ci, top + Vector2([-6, 6, 0][i], [6, 7, 11][i]) * s, 5 * s, Color("7a4a22"), 2.0)


# ------------------------------------------------------------------ props
static func prop(ci: CanvasItem, feet: Vector2, look_id: String, s: float, state := {}) -> void:
	var t := tex("prop_" + look_id)
	if t:
		draw_tex(ci, t, feet, s * 0.5)
		return
	ci.draw_set_transform(feet, 0.0, Vector2(s, s))
	match look_id:
		"rock":
			ellipse(ci, Vector2(0, -12), 22, 17, Color("b9b4ad"))
			ellipse(ci, Vector2(-6, -18), 9, 6, Color("d9d5cf"), 0.0, -0.3)
		"boulder":
			ellipse(ci, Vector2(0, -30), 44, 34, Color("a8a29a"), 3.4)
			ellipse(ci, Vector2(-12, -42), 16, 10, Color("ccc7c0"), 0.0, -0.3)
			line(ci, [Vector2(10, -50), Vector2(18, -30), Vector2(12, -16)], INK, 2.0, 5)
		"pebble":
			ellipse(ci, Vector2(0, -5), 8, 6, Color("c8c2b8"), 2.4)
		"temple":
			poly(ci, [Vector2(-110, 0), Vector2(110, 0), Vector2(110, -70), Vector2(-110, -70)], Color("d9b77a"), 4.0)
			for i in 5:
				var x := -88.0 + i * 44.0
				poly(ci, [Vector2(x - 7, 0), Vector2(x + 7, 0), Vector2(x + 7, -70), Vector2(x - 7, -70)], Color("efd9a8"), 2.4)
			poly(ci, [Vector2(-120, -70), Vector2(120, -70), Vector2(80, -110), Vector2(-80, -110)], Color("c99a5a"), 4.0)
			poly(ci, [Vector2(-50, -110), Vector2(50, -110), Vector2(20, -190), Vector2(-20, -190)], Color("d98a4a"), 4.0)
			circ(ci, Vector2(0, -196), 8, Color("f3c23f"), 3.0)
			poly(ci, [Vector2(-18, 0), Vector2(18, 0), Vector2(18, -40), Vector2(0, -52), Vector2(-18, -40)], Color("3a2416"), 3.0)
		"shrine":
			var lit: bool = state.get("lit", false)
			poly(ci, [Vector2(-14, 0), Vector2(14, 0), Vector2(12, -34), Vector2(-12, -34)], Color("c9ad7c"), 2.6)
			poly(ci, [Vector2(-18, -34), Vector2(18, -34), Vector2(0, -50)], Color("b5452c"), 2.6)
			ellipse(ci, Vector2(0, -14), 8, 4, Color("f3c23f"), 2.0)
			if lit:
				var f := sin(Game.clock * 14.0) * 1.5
				ci.draw_circle(Vector2(0, -22), 14, Color(1, 0.8, 0.3, 0.25))
				poly(ci, [Vector2(-4, -16), Vector2(4, -16), Vector2(f, -30)], Color("ffb12e"), 1.6)
		"sacred_rock":
			ellipse(ci, Vector2(0, -18), 26, 20, Color("8f8a84"), 3.2)
			line(ci, [Vector2(-5, -30), Vector2(-5, -14)], Color("e0402a"), 3.0, 1)
			line(ci, [Vector2(5, -30), Vector2(5, -14)], Color("e0402a"), 3.0, 2)
			line(ci, [Vector2(0, -32), Vector2(0, -12)], Color("f3f0e8"), 2.4, 3)
		"bench":
			poly(ci, [Vector2(-30, -16), Vector2(30, -16), Vector2(26, -26), Vector2(-26, -26)], Color("a0703e"), 3.0)
			line(ci, [Vector2(-24, -16), Vector2(-24, 0)], INK, 4.0, 1)
			line(ci, [Vector2(24, -16), Vector2(24, 0)], INK, 4.0, 2)
			ellipse(ci, Vector2(-10, -30), 8, 4, Color("b9b4ad"), 2.0)
			line(ci, [Vector2(6, -28), Vector2(20, -38)], Color("6b4423"), 3.0, 3)
		"cave":
			poly(ci, [Vector2(-70, 0), Vector2(-60, -50), Vector2(0, -66), Vector2(60, -50), Vector2(70, 0)], Color("1d140d"), 4.0)
		"hut":
			poly(ci, [Vector2(-40, 0), Vector2(40, 0), Vector2(40, -40), Vector2(-40, -40)], Color("c8a070"), 3.0)
			poly(ci, [Vector2(-52, -40), Vector2(52, -40), Vector2(0, -84)], Color("b89048"), 3.0)
			poly(ci, [Vector2(-10, 0), Vector2(10, 0), Vector2(10, -26), Vector2(-10, -26)], Color("3a2416"), 2.4)
		"wall":
			poly(ci, [Vector2(-60, 0), Vector2(60, 0), Vector2(60, -60), Vector2(-60, -60)], Color("c8b088"), 3.4)
			for i in 4:
				poly(ci, [Vector2(-60 + i * 32, -60), Vector2(-44 + i * 32, -60), Vector2(-44 + i * 32, -72), Vector2(-60 + i * 32, -72)], Color("c8b088"), 3.0)
		"palace":
			poly(ci, [Vector2(-140, 0), Vector2(140, 0), Vector2(140, -90), Vector2(-140, -90)], Color("e8d4a8"), 4.0)
			for i in 3:
				var x := -90.0 + i * 90.0
				poly(ci, [Vector2(x - 30, -90), Vector2(x + 30, -90), Vector2(x, -150)], Color("d06a3a"), 3.4)
				circ(ci, Vector2(x, -156), 6, Color("f3c23f"), 2.4)
			poly(ci, [Vector2(-22, 0), Vector2(22, 0), Vector2(22, -50), Vector2(0, -64), Vector2(-22, -50)], Color("3a2416"), 3.0)
		"gate", "barrier":
			for i in 7:
				var x := -48.0 + i * 16.0
				poly(ci, [Vector2(x - 6, 0), Vector2(x + 6, 0), Vector2(x + 6, -56), Vector2(x, -66), Vector2(x - 6, -56)], Color("8a5a30"), 2.6, INK, i)
			line(ci, [Vector2(-56, -40), Vector2(56, -40)], Color("6b4423"), 4.0, 3)
		"exit":
			line(ci, [Vector2(-30, 0), Vector2(-30, -70)], INK, 5.0, 1)
			line(ci, [Vector2(30, 0), Vector2(30, -70)], INK, 5.0, 2)
			poly(ci, [Vector2(-40, -70), Vector2(40, -70), Vector2(30, -84), Vector2(-30, -84)], Color("e0662b"), 3.0)
			var wv := sin(Game.clock * 4.0) * 4.0
			poly(ci, [Vector2(30, -70), Vector2(58 + wv, -62), Vector2(30, -54)], Color("ffb12e"), 2.4)
		"boat":
			poly(ci, [Vector2(-60, -20), Vector2(60, -20), Vector2(44, 0), Vector2(-44, 0)], Color("6b4423"), 3.4)
			line(ci, [Vector2(0, -20), Vector2(0, -90)], INK, 4.0, 3)
			poly(ci, [Vector2(4, -88), Vector2(44, -40), Vector2(4, -36)], Color("e8dcc0"), 2.6)
		"banner":
			line(ci, [Vector2(0, 0), Vector2(0, -90)], INK, 4.0, 3)
			var wv := sin(Game.clock * 3.0) * 5.0
			poly(ci, [Vector2(0, -90), Vector2(40 + wv, -84), Vector2(36, -60), Vector2(0, -56)], Color(str(state.get("color", "b5452c"))), 2.6)
		"fire":
			for i in 3:
				var f := sin(Game.clock * 12.0 + i) * 3.0
				poly(ci, [Vector2(-10 + i * 10, 0), Vector2(-2 + i * 10, 0), Vector2(-6 + i * 10 + f, -24 - i % 2 * 8)], Color("ff8a2a"), 2.0, INK, i)
		"bridge":
			poly(ci, [Vector2(-40, -10), Vector2(40, -10), Vector2(36, 10), Vector2(-36, 10)], Color("b9b4ad"), 3.0)
			line(ci, [Vector2(-10, -2), Vector2(10, -2)], Color("e0402a"), 2.4, 3)
		"bones":
			line(ci, [Vector2(-12, -4), Vector2(12, -8)], Color("f2ead2"), 4.0, 1)
			circ(ci, Vector2(16, -10), 6, Color("f2ead2"), 2.0)
		"stepstone":
			ellipse(ci, Vector2(0, 0), 28, 18, Color("8f8a84"), 3.0)
			ellipse(ci, Vector2(-6, -4), 12, 6, Color("b9b4ad"), 0.0)
		"swing":
			line(ci, [Vector2(-8, 0), Vector2(-6, -110)], INK, 7.0, 1)
			line(ci, [Vector2(-8, 0), Vector2(-6, -110)], Color("7a5030"), 4.0, 1)
			line(ci, [Vector2(-6, -100), Vector2(30, -110)], Color("7a5030"), 5.0, 2)
			var sw := sin(Game.clock * 2.0) * 5.0
			line(ci, [Vector2(26, -108), Vector2(26 + sw, -60)], Color("6b8a2a"), 3.0, 3)
			ci.draw_arc(Vector2(26 + sw, -56), 5, 0, TAU, 10, INK, 2.4, true)
		"zone":
			pass
		_:
			ellipse(ci, Vector2(0, -14), 18, 14, Color("e0662b"))
	ci.draw_set_transform(Vector2.ZERO)


static func pickup(ci: CanvasItem, feet: Vector2, kind: String) -> void:
	var t := tex("item_" + kind)
	var bob := Vector2(0, -6 + sin(Game.clock * 4.0 + feet.x) * 3.0)
	if t:
		draw_tex(ci, t, feet + bob, 0.5)
		return
	match kind:
		"mango", "fruit":
			ellipse(ci, feet + bob + Vector2(0, -8), 7, 9, Color("ffb12e"), 2.2, 0.3)
			line(ci, [feet + bob + Vector2(1, -17), feet + bob + Vector2(5, -21)], Color("3f8f2a"), 2.4, 1)
		"blessing":
			for i in 6:
				var a := i * TAU / 6.0
				ellipse(ci, feet + bob + Vector2(0, -12) + Vector2(cos(a), sin(a)) * 6, 5, 3, Color("ffd24a"), 1.6, a)
			circ(ci, feet + bob + Vector2(0, -12), 4, Color("e0402a"), 1.6)
		"scroll":
			poly(ci, [feet + bob + Vector2(-10, -16), feet + bob + Vector2(10, -16), feet + bob + Vector2(10, -4), feet + bob + Vector2(-10, -4)], Color("e8d8a8"), 2.2)
			line(ci, [feet + bob + Vector2(-6, -12), feet + bob + Vector2(6, -12)], INK, 1.4, 2)
		"honey":
			ellipse(ci, feet + bob + Vector2(0, -10), 8, 7, Color("e8a020"), 2.2)
		"iron":
			poly(ci, [feet + bob + Vector2(-8, -6), feet + bob + Vector2(8, -6), feet + bob + Vector2(4, -14), feet + bob + Vector2(-6, -12)], Color("7a8088"), 2.2)
		_:
			# wood / medicine: a little bundle
			ellipse(ci, feet + bob + Vector2(0, -8), 9, 5, Color("a0703e"), 2.2)


static func trap(ci: CanvasItem, feet: Vector2, kind: String, w: float, h: float, armed: bool, revealed: bool) -> void:
	match kind:
		"spike":
			if revealed:
				ci.draw_rect(Rect2(feet - Vector2(w, h) / 2.0, Vector2(w, h)), Color("3a2416"))
				var n := int(w / 12)
				for i in n:
					var x := feet.x - w / 2 + 6 + i * 12
					poly(ci, [Vector2(x - 4, feet.y + h / 4), Vector2(x + 4, feet.y + h / 4), Vector2(x, feet.y - h / 4)], Color("d0d0d0"), 1.6, INK, i)
			else:
				for i in int(w * h / 500.0) + 3:
					var p := feet + Vector2(fmod(i * 37.1, w) - w / 2, fmod(i * 17.3, h) - h / 2)
					ellipse(ci, p, 6, 3, Color("8a6a2a") if i % 2 else Color("a07a30"), 1.4, i * 0.7)
		"snare":
			if armed:
				ci.draw_arc(feet, 14, 0, TAU, 16, Color("6b8a2a"), 2.4, true)
				line(ci, [feet + Vector2(14, 0), feet + Vector2(24, -6)], Color("6b8a2a"), 2.0, 1)
		"darts":
			poly(ci, [feet + Vector2(-8, -30), feet + Vector2(8, -30), feet + Vector2(8, -10), feet + Vector2(-8, -10)], Color("7a6a5a"), 2.4)
			ci.draw_circle(feet + Vector2(0, -20), 3, INK)
		"fire":
			ci.draw_rect(Rect2(feet - Vector2(w, h) / 2.0, Vector2(w, h)), Color(0.3, 0.2, 0.1, 0.5))
			if armed:
				for i in int(w / 14):
					var f := sin(Game.clock * 12.0 + i) * 3.0
					var x := feet.x - w / 2 + 7 + i * 14
					poly(ci, [Vector2(x - 5, feet.y), Vector2(x + 5, feet.y), Vector2(x + f, feet.y - 22)], Color("ff8a2a"), 1.6, INK, i)
		"illusion":
			if revealed:
				ci.draw_rect(Rect2(feet - Vector2(w, h) / 2.0, Vector2(w, h)), Color("120a06"))
		"thorns":
			for i in int(w * h / 300.0) + 3:
				var p := feet + Vector2(fmod(i * 37.1, w) - w / 2, fmod(i * 17.3, h) - h / 2)
				line(ci, [p, p + Vector2(4, -7)], Color("5a3a22"), 2.0, i)
