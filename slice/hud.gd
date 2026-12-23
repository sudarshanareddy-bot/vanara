class_name SliceHud
extends CanvasLayer
## Diablo-style HUD for the slice: health and Bhakti orbs, skill bar,
## objective, toasts, story cards, boss bar, enemy bars, damage vignette,
## death screen, plus a film grain + vignette overlay over everything.

var level: SliceLevel
var root: Control
var hp_orb: Control
var bh_orb: Control
var obj_label: Label
var toast_label: Label
var prompt_label: Label
var story_box: VBoxContainer
var story_kicker: Label
var story_title: Label
var story_body: Label
var boss_box: Control
var boss_name: Label
var boss_fill := -1.0
var boss_enraged := false
var draw_layer: Control
var hurt_t := 0.0
var death_box: Control
var fade: ColorRect
var slots: Array = []
var heart_t := 0.0
var font_title: Font
var font_body: Font

const ORB_SHADER := """
shader_type canvas_item;
uniform float fill = 1.0;
uniform vec4 liquid : source_color;
uniform vec4 deep : source_color;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	if (r > 1.0) discard;
	float lvl = 1.0 - fill * 2.0;
	float wave = sin(p.x * 6.0 + TIME * 2.0) * 0.03 + sin(p.x * 11.0 - TIME * 3.1) * 0.015;
	float inside = step(lvl + wave, p.y);
	float swirl = sin(p.x * 8.0 + p.y * 5.0 + TIME * 1.3) * 0.5 + 0.5;
	vec3 liq = mix(deep.rgb, liquid.rgb, (1.0 - (p.y - lvl) * 0.5) * 0.8 + swirl * 0.2);
	vec3 empty = vec3(0.02, 0.015, 0.015);
	vec3 c = mix(empty, liq, inside);
	float hl = smoothstep(0.55, 0.0, length(p - vec2(-0.35, -0.45))) * 0.35;
	float rim = smoothstep(0.86, 1.0, r);
	c = c * (1.0 - rim * 0.8) + hl;
	float surf = (1.0 - smoothstep(0.0, 0.04, abs(p.y - (lvl + wave)))) * inside * 0.0 + (1.0 - smoothstep(0.0, 0.03, abs(p.y - (lvl + wave)))) * 0.6;
	c += liquid.rgb * surf * step(0.02, fill) * step(fill, 0.98);
	COLOR = vec4(c, 1.0);
}
"""

const POST_SHADER := """
shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform float hurt = 0.0;
uniform float low = 0.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec3 c = texture(screen, SCREEN_UV).rgb;
	vec2 q = SCREEN_UV - 0.5;
	float v = smoothstep(0.85, 0.25, length(q * vec2(1.0, 1.25)));
	c *= mix(0.35, 1.0, v);
	float g = hash(SCREEN_UV * 731.0 + fract(TIME * 7.0)) - 0.5;
	c += g * 0.035;
	float edge = 1.0 - smoothstep(0.15, 0.62, length(q * vec2(1.0, 1.3)));
	c = mix(c, vec3(0.35, 0.0, 0.0), (1.0 - edge) * (hurt * 0.8 + low * (0.35 + 0.15 * sin(TIME * 6.0))));
	COLOR = vec4(c, 1.0);
}
"""


func _init() -> void:
	layer = 5
	font_title = load("res://slice/assets/fonts/Cinzel.ttf")
	font_body = load("res://slice/assets/fonts/CormorantGaramond.ttf")


func _ready() -> void:
	var post := ColorRect.new()
	post.set_anchors_preset(Control.PRESET_FULL_RECT)
	post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pm := ShaderMaterial.new()
	var ps := Shader.new()
	ps.code = POST_SHADER
	pm.shader = ps
	post.material = pm
	post.name = "Post"
	add_child(post)
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	draw_layer = Control.new()
	draw_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	draw_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	draw_layer.draw.connect(_draw_world_ui)
	root.add_child(draw_layer)
	hp_orb = _orb(Color(0.75, 0.05, 0.03), Color(0.2, 0.0, 0.0))
	_pin(hp_orb, Control.PRESET_BOTTOM_LEFT, Vector2(40, -200), Vector2(164, 164))
	bh_orb = _orb(Color(1.0, 0.62, 0.16), Color(0.35, 0.15, 0.0))
	_pin(bh_orb, Control.PRESET_BOTTOM_RIGHT, Vector2(-204, -200), Vector2(164, 164))
	_skill_bar()
	obj_label = _label(font_title, 22, Color(0.95, 0.9, 0.78))
	_pin(obj_label, Control.PRESET_TOP_RIGHT, Vector2(-720, 30), Vector2(690, 40))
	obj_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	toast_label = _label(font_title, 26, Color(0.95, 0.82, 0.55))
	_pin(toast_label, Control.PRESET_CENTER_TOP, Vector2(-600, 150), Vector2(1200, 40))
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.modulate.a = 0.0
	prompt_label = _label(font_title, 24, Color(1.0, 0.85, 0.5))
	_pin(prompt_label, Control.PRESET_CENTER_BOTTOM, Vector2(-400, -240), Vector2(800, 40))
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	story_box = VBoxContainer.new()
	_pin(story_box, Control.PRESET_CENTER, Vector2(-560, -330), Vector2(1120, 260))
	story_box.alignment = BoxContainer.ALIGNMENT_CENTER
	story_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(story_box)
	story_kicker = _label(font_title, 22, Color(0.7, 0.55, 0.35), story_box)
	story_title = _label(font_title, 64, Color(0.92, 0.78, 0.5), story_box)
	story_body = _label(font_body, 30, Color(0.82, 0.76, 0.68), story_box)
	for l in [story_kicker, story_title, story_body]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_box.modulate.a = 0.0
	boss_name = _label(font_title, 26, Color(0.9, 0.75, 0.6))
	_pin(boss_name, Control.PRESET_CENTER_TOP, Vector2(-450, 40), Vector2(900, 36))
	boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_box = VBoxContainer.new()
	death_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	(death_box as VBoxContainer).alignment = BoxContainer.ALIGNMENT_CENTER
	death_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(death_box)
	var dl := _label(font_title, 96, Color(0.6, 0.04, 0.02), death_box)
	dl.text = "YOU HAVE FALLEN"
	dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var dl2 := _label(font_body, 30, Color(0.7, 0.6, 0.55), death_box)
	dl2.text = "Rama's name carries you back to the last light"
	dl2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_box.modulate.a = 0.0
	fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade)


func _orb(liq: Color, deep: Color) -> Control:
	var frame := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.025, 0.02)
	sb.border_color = Color(0.36, 0.26, 0.14)
	sb.set_border_width_all(6)
	sb.set_corner_radius_all(90)
	sb.shadow_color = Color(0, 0, 0, 0.8)
	sb.shadow_size = 12
	frame.add_theme_stylebox_override("panel", sb)
	root.add_child(frame)
	var r := ColorRect.new()
	r.size = Vector2(148, 148)
	r.position = Vector2(8, 8)
	var m := ShaderMaterial.new()
	var s := Shader.new()
	s.code = ORB_SHADER
	m.shader = s
	m.set_shader_parameter("liquid", liq)
	m.set_shader_parameter("deep", deep)
	r.material = m
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(r)
	var l := _label(font_title, 20, Color(0.95, 0.9, 0.85), frame)
	l.position = Vector2(0, 62)
	l.size = Vector2(164, 30)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.name = "Value"
	return frame


func _skill_bar() -> void:
	var bar := HBoxContainer.new()
	_pin(bar, Control.PRESET_CENTER_BOTTOM, Vector2(-489, -110), Vector2(978, 84))
	bar.add_theme_constant_override("separation", 14)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar)
	for s in [["LMB", "Gada"], ["Q", "Bhakti Wave"], ["RMB", "Heavy"], ["SHIFT", "Dodge"], ["F", "Neem Salve"], ["C", "Tail hang"], ["SPACE", "Jump"], ["CTRL", "Crouch"]]:
		var p := Panel.new()
		p.custom_minimum_size = Vector2(110, 80)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.04, 0.03, 0.025, 0.92)
		sb.border_color = Color(0.32, 0.23, 0.12)
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(4)
		p.add_theme_stylebox_override("panel", sb)
		bar.add_child(p)
		var k := _label(font_title, 15, Color(0.6, 0.5, 0.35), p)
		k.text = s[0]
		k.position = Vector2(0, 8)
		k.size = Vector2(110, 20)
		k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var n := _label(font_title, 15, Color(0.9, 0.8, 0.62), p)
		n.text = s[1]
		n.position = Vector2(0, 32)
		n.size = Vector2(110, 20)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var e := _label(font_body, 18, Color(0.75, 0.65, 0.5), p)
		e.position = Vector2(0, 52)
		e.size = Vector2(110, 20)
		e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var cover := ColorRect.new()
		cover.color = Color(0, 0, 0, 0.6)
		cover.size = Vector2(110, 0)
		cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(cover)
		slots.append({"panel": p, "name": n, "extra": e, "cover": cover, "style": sb})


	weapon_bar = HBoxContainer.new()
	_pin(weapon_bar, Control.PRESET_CENTER_BOTTOM, Vector2(-427, -146), Vector2(854, 30))
	weapon_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	weapon_bar.add_theme_constant_override("separation", 34)
	weapon_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(weapon_bar)
	for i in SliceMoves.ORDER.size():
		var l := _label(font_title, 18, Color.WHITE, weapon_bar)
		l.text = "%d  %s" % [i + 1, SliceMoves.KIT[SliceMoves.ORDER[i]].name]
		weapon_labels.append(l)


var weapon_bar: HBoxContainer
var weapon_labels: Array[Label] = []


func _pin(c: Control, preset: int, off: Vector2, sz: Vector2) -> void:
	c.set_anchors_preset(preset)
	c.offset_left = off.x
	c.offset_top = off.y
	c.offset_right = off.x + sz.x
	c.offset_bottom = off.y + sz.y


func _label(f: Font, size: int, col: Color, parent: Control = null) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", mini(6, int(size * 0.2))) # small letters drown in a thick one
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(parent if parent else root).add_child(l)
	return l


func set_play_visible(v: bool) -> void:
	for n in [hp_orb, bh_orb, obj_label, weapon_bar, slots[0].panel.get_parent()]:
		n.visible = v


# ------------------------------------------------------------------ API used by the level
func objective(t: String) -> void:
	obj_label.text = t


func prompt(t: String) -> void:
	prompt_label.text = t


func toast(t: String) -> void:
	toast_label.text = t
	var tw := create_tween()
	tw.tween_property(toast_label, "modulate:a", 1.0, 0.25)
	tw.tween_interval(2.4)
	tw.tween_property(toast_label, "modulate:a", 0.0, 0.8)


func story(kicker: String, title: String, body: String, hold := 3.0) -> void:
	story_kicker.text = kicker
	story_title.text = title
	story_body.text = body
	story_kicker.visible = kicker != ""
	var tw := create_tween()
	tw.tween_property(story_box, "modulate:a", 1.0, 1.0)
	tw.tween_interval(hold)
	tw.tween_property(story_box, "modulate:a", 0.0, 1.2)


func boss_bar(n: String, f: float, enraged: bool) -> void:
	boss_name.text = n
	boss_fill = f
	boss_enraged = enraged


func hurt() -> void:
	hurt_t = 1.0


func death() -> void:
	create_tween().tween_property(death_box, "modulate:a", 1.0, 1.2)


func revive() -> void:
	create_tween().tween_property(death_box, "modulate:a", 0.0, 0.6)


func fade_to(a: float, t := 0.8) -> Tween:
	var tw := create_tween()
	tw.tween_property(fade, "color:a", a, t)
	return tw


var fps_label: Label


func show_fps(on: bool) -> void:
	if fps_label == null:
		fps_label = _label(font_title, 20, Color(0.7, 1.0, 0.6))
		_pin(fps_label, Control.PRESET_TOP_LEFT, Vector2(16, 10), Vector2(200, 30))
	fps_label.visible = on


func _process(dt: float) -> void:
	if fps_label and fps_label.visible:
		fps_label.text = "%d FPS" % Engine.get_frames_per_second()
	if level == null or level.hero == null:
		return
	var h := level.hero
	hurt_t = maxf(0.0, hurt_t - dt * 2.2)
	var low := clampf(1.0 - h.hp / (h.max_hp * 0.3), 0, 1) if not h.dead else 0.0
	var post := get_node("Post") as ColorRect
	post.material.set_shader_parameter("hurt", hurt_t * 0.5)
	post.material.set_shader_parameter("low", low)
	if low > 0.0 and level.mode == "play":
		heart_t -= dt
		if heart_t <= 0.0:
			heart_t = 1.0 - low * 0.35
			level.audio.play("heartbeat", -6.0 + low * 4.0, 0.0)
	(hp_orb.get_child(0) as ColorRect).material.set_shader_parameter("fill", h.hp / h.max_hp)
	(bh_orb.get_child(0) as ColorRect).material.set_shader_parameter("fill", h.bhakti / h.max_bhakti)
	(hp_orb.get_node("Value") as Label).text = "%d" % ceil(h.hp)
	(bh_orb.get_node("Value") as Label).text = "%d" % floor(h.bhakti)
	slots[1].extra.text = "40 Bhakti"
	slots[7].style.border_color = Color(0.55, 0.85, 0.45) if h.crouching else Color(0.32, 0.23, 0.12)
	slots[1].cover.size.y = 80.0 if h.bhakti < 40.0 else 0.0
	slots[3].cover.size.y = 80.0 * (h.dodge_cd / 0.75)
	slots[4].extra.text = "%d / %d" % [h.salves, h.max_salves]
	slots[4].cover.size.y = 80.0 if h.salves == 0 else 0.0
	slots[0].style.border_color = Color(0.85, 0.6, 0.25) if h.attacking() else Color(0.32, 0.23, 0.12)
	slots[0].name.text = SliceMoves.KIT[h.weapon].name
	slots[0].extra.text = "%d blows left" % h.palm_life if h.weapon == "tree" else ""
	slots[2].extra.text = {"spear": "Throw  %d" % h.spears, "sling": "Charged shot", "tree": "Crush"}.get(h.weapon, "Hold: charge")
	slots[2].cover.size.y = 80.0 * h.charge
	slots[2].cover.color = Color(1.0, 0.7, 0.2, 0.35)
	for i in weapon_labels.size():
		var on: bool = SliceMoves.ORDER[i] == h.weapon
		weapon_labels[i].modulate = Color(1.0, 0.82, 0.45) if on else Color(0.75, 0.7, 0.62, 0.75)
	_say_t = maxf(0.0, _say_t - dt)
	if say_box:
		say_box.modulate.a = clampf(_say_t * 1.5, 0.0, 1.0)
	draw_layer.queue_redraw()


var say_box: VBoxContainer
var _say_who: Label
var _say_what: Label
var _say_t := 0.0
var _hold := 0.0
var _plate_box: StyleBoxFlat
var _eye := 0.0 ## the eye under him fades in when he sneaks


## Somebody speaks: a line near the foot of the screen.
func say(who: String, what: String, secs := 6.0) -> void:
	if say_box == null:
		say_box = VBoxContainer.new()
		say_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(say_box)
		_pin(say_box, Control.PRESET_CENTER_BOTTOM, Vector2(-430, -425), Vector2(860, 110))
		_say_who = _label(font_title, 20, Color(1.0, 0.72, 0.35), say_box)
		_say_what = _label(font_body, 30, Color(0.95, 0.9, 0.82), say_box)
		for l in [_say_who, _say_what]:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_say_who.text = who
	_say_what.text = what
	_say_t = secs


## How far a held button has got, 0 to 1.
func hold(k: float) -> void:
	_hold = k


func _on_screen(p: Vector3) -> Vector2:
	return level.cam.unproject_position(p)


## An almond eye: shut when hidden, wide when they see him.
func _draw_eye(c: Vector2, open: float, col: Color) -> void:
	var up := PackedVector2Array()
	var all := PackedVector2Array()
	for i in 17:
		var k := i / 16.0 * 2.0 - 1.0
		up.append(c + Vector2(k * 19.0, -(1.0 - k * k) * 10.0 * open))
	var down := PackedVector2Array()
	for i in 17:
		var k := i / 16.0 * 2.0 - 1.0
		down.append(c + Vector2(k * 19.0, (1.0 - k * k) * maxf(10.0 * open, 3.0)))
	if open > 0.15:
		all.append_array(up)
		var back := down.duplicate()
		back.reverse()
		all.append_array(back.slice(1, 16))
		draw_layer.draw_colored_polygon(all, Color(0, 0, 0, 0.55 * col.a))
		draw_layer.draw_circle(c, 5.5 * minf(open * 1.3, 1.0), col)
	for q in [[up, 5.0, Color(0, 0, 0, 0.6 * col.a)], [down, 5.0, Color(0, 0, 0, 0.6 * col.a)], [up, 2.4, col], [down, 2.4, col]]:
		if q[0] == up and open <= 0.15:
			continue
		draw_layer.draw_polyline(q[0], q[2], q[1], true)
	if open <= 0.15:
		for x in [-10.0, 0.0, 10.0]:
			draw_layer.draw_line(c + Vector2(x, 3.0 - absf(x) * 0.08), c + Vector2(x * 1.35, 9.0 - absf(x) * 0.1), col, 2.2, true)


## Who has noticed what: a mark over each head, an arc round Angada pointing
## at everyone who is making him out, and the eye that says how well he is hidden.
func _draw_stealth() -> void:
	var h := level.hero
	if h.dead:
		return
	var me := _on_screen(h.global_position + Vector3(0, 1.0, 0))
	var most := 0.0
	var hunted := false
	var sought := false
	for d in level.demons:
		if not is_instance_valid(d) or d.dead or d.seized or d.group == "boss" or not d.visible or d.state == "dormant":
			continue
		var hunts: bool = not d.unaware()
		if d.position.distance_to(h.position) > 34.0:
			continue
		hunted = hunted or hunts and d.lost < 1.4
		sought = sought or d.state == "search" or hunts
		if d.unaware():
			most = maxf(most, d.aware if d.state != "search" or d.noticing else 0.0)
		var fresh: bool = hunts and d.st_t < 1.2 and d.state == "chase"
		if not (d.aware > 0.03 and d.unaware() or fresh):
			continue
		var col := Color(1.0, 0.9, 0.6).lerp(Color(1.0, 0.5, 0.05), smoothstep(0.1, 0.45, d.aware))
		if hunts or d.aware > 0.92:
			col = Color(1.0, 0.16, 0.08)
		var over: Vector3 = d.global_position + Vector3(0, d.tall() + 0.55, 0)
		if not level.cam.is_position_behind(over):
			var s := _on_screen(over)
			var sign_: String = "!" if hunts else "?"
			if d.state in ["suspect", "search"] or hunts:
				_mark(s, sign_, col, d.aware)
			else:
				# an outline that fills as he makes up his mind
				_mark(s, "", col, d.aware)
		if d.noticing or fresh:
			var to := _on_screen(d.global_position + Vector3(0, 1.0, 0)) - me
			if level.cam.is_position_behind(d.global_position):
				to = -to
			var a := to.angle()
			var w: float = 0.12 + 0.3 * d.aware
			draw_layer.draw_arc(me, 92.0, a - w - 0.03, a + w + 0.03, 20, Color(0, 0, 0, 0.5), 9.0, true)
			draw_layer.draw_arc(me, 92.0, a - w, a + w, 20, col, 5.0, true)
	var show: bool = h.takedown.is_empty() and h.crouching or most > 0.05 or sought
	_eye = move_toward(_eye, 1.0 if show else 0.0, 0.08)
	if _eye > 0.0:
		var word := "In the open"
		var col := Color(0.95, 0.9, 0.8)
		var open := 0.75
		if h.hidden():
			word = "Hidden"
			col = Color(0.55, 0.95, 0.5)
			open = 0.0
		elif h.in_crown():
			word = "In the leaves"
			col = Color(0.55, 0.95, 0.5)
			open = 0.25
		elif h.crouching:
			word = "Low"
			open = 0.45
		if hunted:
			word = "Hunted"
			col = Color(1.0, 0.42, 0.3)
			open = 1.0
		elif most > 0.05 and not h.hidden():
			col = Color(1.0, 0.6, 0.1)
			open = maxf(open, 0.6 + most * 0.4)
			word = "Noticed" if most >= SliceSenses.SUSPECT else word
		elif sought:
			word += "  ·  they are searching"
		col.a = _eye
		var c := Vector2(draw_layer.size.x * 0.5, draw_layer.size.y - 272.0) # above the prompt
		var wide := font_title.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		draw_layer.draw_style_box(_plate(_eye), Rect2(c.x - wide * 0.5 - 44.0, c.y - 20.0, wide + 88.0, 40.0))
		_draw_eye(c + Vector2(-wide * 0.5 - 16.0, 0), open, col)
		draw_layer.draw_string(font_title, c + Vector2(-wide * 0.5 + 16.0, 8.5), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, col)
	if _hold > 0.0:
		draw_layer.draw_arc(me, 34.0, 0, TAU, 32, Color(0, 0, 0, 0.55), 9.0, true)
		draw_layer.draw_arc(me, 34.0, -PI / 2, -PI / 2 + TAU * minf(_hold, 1.0), 32, Color(1.0, 0.8, 0.4), 6.0, true)


func _draw_plate(l: Label) -> void:
	var wide := font_title.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x + 44.0
	var r := l.get_global_rect()
	var x := r.end.x - wide + 22.0 if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT else r.get_center().x - wide * 0.5
	draw_layer.draw_style_box(_plate(l.modulate.a * 0.8), Rect2(x, r.position.y - 4.0, wide, minf(r.size.y, 40.0) + 4.0))


## Where the task wants him: a small saffron mark, at the edge of the screen
## when the place is out of sight.
func _draw_goals() -> void:
	for m in level.missions:
		for at: Vector3 in m.goals():
			var s := _on_screen(at + Vector3(0, 2.75, 0))
			if level.cam.is_position_behind(at):
				s = draw_layer.size - s
			var room := Rect2(Vector2(70, 100), draw_layer.size - Vector2(140, 330))
			var col := Color(1.0, 0.72, 0.25)
			var away := not room.has_point(s)
			if away:
				var c := room.get_center()
				var v := s - c
				v *= minf(room.size.x * 0.5 / maxf(absf(v.x), 0.01), room.size.y * 0.5 / maxf(absf(v.y), 0.01))
				s = c + v
				var d := v.normalized()
				var tip := s + d * 26.0
				var side := d.orthogonal() * 8.0
				draw_layer.draw_colored_polygon(PackedVector2Array([tip, s + d * 13.0 + side, s + d * 13.0 - side]), col)
			for q in [[10.5, Color(0, 0, 0, 0.75)], [7.0, col]]:
				draw_layer.draw_colored_polygon(PackedVector2Array([s + Vector2(0, -q[0]), s + Vector2(q[0], 0), s + Vector2(0, q[0]), s + Vector2(-q[0], 0)]), q[1])
			if away:
				var far := "%d m" % roundi(at.distance_to(level.hero.position))
				draw_layer.draw_string_outline(font_body, s + Vector2(-14, 28), far, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color(0, 0, 0, 0.8))
				draw_layer.draw_string(font_body, s + Vector2(-14, 28), far, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.95, 0.9, 0.8))


## The dark plate behind words that must be read over any leaf or stone.
func _plate(show: float) -> StyleBoxFlat:
	if _plate_box == null:
		_plate_box = StyleBoxFlat.new()
		_plate_box.set_corner_radius_all(20)
	_plate_box.bg_color = Color(0.03, 0.03, 0.02, 0.62 * show)
	return _plate_box


## A lozenge that fills from below, with ? or ! beside it once he acts.
func _mark(s: Vector2, sign_: String, col: Color, fill: float) -> void:
	if sign_ != "":
		var wide := font_title.get_string_size(sign_, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
		draw_layer.draw_string_outline(font_title, s + Vector2(-wide * 0.5, 0), sign_, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, 10, Color(0, 0, 0, 0.9))
		draw_layer.draw_string(font_title, s + Vector2(-wide * 0.5, 0), sign_, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, col)
		if sign_ == "!":
			return
		draw_layer.draw_rect(Rect2(s.x - 17, s.y + 6, 34, 6), Color(0, 0, 0, 0.8))
		draw_layer.draw_rect(Rect2(s.x - 16, s.y + 7, 32 * clampf(fill, 0, 1), 4), col)
		return
	const R := 11.0
	var body := PackedVector2Array([s + Vector2(0, -2 * R), s + Vector2(R * 0.8, -R), s, s + Vector2(-R * 0.8, -R)])
	draw_layer.draw_colored_polygon(body, Color(0, 0, 0, 0.7))
	var k := clampf(fill / SliceSenses.SUSPECT, 0.02, 1.0)
	var y := s.y - 2 * R * k
	var part := PackedVector2Array()
	for c in Geometry2D.intersect_polygons(body, PackedVector2Array([Vector2(s.x - 40, y), Vector2(s.x + 40, y), Vector2(s.x + 40, s.y + 5), Vector2(s.x - 40, s.y + 5)])):
		part = c
		break
	if part.size() >= 3:
		draw_layer.draw_colored_polygon(part, col)
	body.append(body[0])
	draw_layer.draw_polyline(body, col, 2.0, true)


func _draw_world_ui() -> void:
	if level == null or level.cam == null or level.mode != "play":
		return
	for l: Label in [obj_label, prompt_label, toast_label]:
		if l.text != "" and l.modulate.a > 0.01 and l.visible:
			_draw_plate(l)
	if say_box and _say_t > 0.0 and _say_what.text != "":
		draw_layer.draw_style_box(_plate(say_box.modulate.a), say_box.get_global_rect().grow_individual(24, 8, 24, 12))
	_draw_goals()
	_draw_stealth()
	var now := Time.get_ticks_msec() / 1000.0
	for d in level.demons:
		if not is_instance_valid(d) or d.dead or d.kind == "brute" or d.state == "dormant" or not d.visible:
			continue
		if d.hp >= d.max_hp and now - d.last_hit > 3.0:
			continue
		var p: Vector3 = d.global_position + Vector3(0, d.tall() + 0.45, 0)
		if level.cam.is_position_behind(p):
			continue
		var s := level.cam.unproject_position(p)
		var w := 70.0
		draw_layer.draw_rect(Rect2(s.x - w / 2 - 2, s.y - 2, w + 4, 9), Color(0, 0, 0, 0.85))
		draw_layer.draw_rect(Rect2(s.x - w / 2, s.y, w * clampf(d.hp / d.max_hp, 0, 1), 5), Color(0.7, 0.05, 0.03) if d.kind != "spy" else Color(0.55, 0.2, 0.8))
	if boss_fill >= 0.0:
		var vw := draw_layer.size.x
		var bw := 760.0
		var x := (vw - bw) / 2
		draw_layer.draw_rect(Rect2(x - 4, 80, bw + 8, 22), Color(0.0, 0.0, 0.0, 0.9))
		draw_layer.draw_rect(Rect2(x - 4, 80, bw + 8, 22), Color(0.4, 0.28, 0.14), false, 2.0)
		var col := Color(0.75, 0.06, 0.03) if not boss_enraged else Color(0.95, 0.25, 0.05)
		draw_layer.draw_rect(Rect2(x, 84, bw * boss_fill, 14), col)
		for i in [0.7, 0.35]:
			draw_layer.draw_line(Vector2(x + bw * i, 82), Vector2(x + bw * i, 100), Color(0.9, 0.75, 0.5, 0.7), 2.0)
