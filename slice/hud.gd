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
	obj_label = _label(font_title, 22, Color(0.85, 0.78, 0.65))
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
	_pin(bar, Control.PRESET_CENTER_BOTTOM, Vector2(-427, -110), Vector2(854, 84))
	bar.add_theme_constant_override("separation", 14)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar)
	for s in [["LMB", "Gada"], ["Q", "Bhakti Wave"], ["RMB", "Heavy"], ["SHIFT", "Dodge"], ["F", "Neem Salve"], ["C", "Tail hang"], ["SPACE", "Jump"]]:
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
	l.add_theme_constant_override("outline_size", 6)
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
	draw_layer.queue_redraw()


func _draw_world_ui() -> void:
	if level == null or level.cam == null or level.mode != "play":
		return
	var now := Time.get_ticks_msec() / 1000.0
	for d in level.demons:
		if not is_instance_valid(d) or d.dead or d.kind == "brute" or d.state == "dormant" or not d.visible:
			continue
		if d.hp >= d.max_hp and now - d.last_hit > 3.0:
			continue
		var p: Vector3 = d.global_position + Vector3(0, 2.3, 0)
		if level.cam.is_position_behind(p):
			continue
		var s := level.cam.unproject_position(p)
		var w := 70.0
		draw_layer.draw_rect(Rect2(s.x - w / 2 - 2, s.y - 2, w + 4, 9), Color(0, 0, 0, 0.85))
		draw_layer.draw_rect(Rect2(s.x - w / 2, s.y, w * clampf(d.hp / d.max_hp, 0, 1), 5), Color(0.7, 0.05, 0.03) if d.kind == "grunt" else Color(0.55, 0.2, 0.8))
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
