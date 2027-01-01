class_name SliceHud
extends CanvasLayer
## What stands on the screen while he plays: health as a row of saffron
## petals, Bhakti as a lotus, the weapon in his hand, the task, hints with the
## right buttons in them, story cards, Vikata's bar, and the stealth signs.
## How things look (colours, letters, leaves, buttons) is in ui/ui.gd.

var level: SliceLevel
var root: Control
var gift_edge := 0.0 ## where the words beside the god's sign end, in the board's pixels (0: no sign): the strip of moves keeps clear of them
var tops: SliceTops ## how high the things are that the signs float over
var point_at := Vector3.INF ## one place that matters more than all others: a giant's wound
var board: Control ## petals, lotus, weapon, task
var hush: ColorRect ## the soft edges of the picture while he is hidden
var draw_layer: Control ## signs that belong to places in the world
var front: Control ## prompt and Vikata's bar, over the signs
var coach: SliceCoach
var chart := SliceChart.new() ## the small map, and the picture for the large one
var wheel: SliceWheel
var cures: SliceCureWheel
var wake_line: Label ## under "fallen": devotion.gd words it by chapter
var trap_wheel: SliceTrapWheel
var story_box: VBoxContainer
var story_kicker: Label
var story_title: Label
var story_body: Label
var death_box: Control
var fade: ColorRect
var fps_label: Label
var font_title: Font
var font_body: Font
var boss_name := ""
var boss_fill := -1.0
var boss_goal := false ## his goal stays on the screen beside the bar: a fight that asks for more than blows
var boss_ghost := 1.0
var boss_enraged := false
var boss_marks: Array = [0.7, 0.35] ## where a new stage of his begins
var hurt_t := 0.0
var heart_t := 0.0
var show_buttons := true ## the buttons beside petals and weapon
var _task := ""
var _task_t := 0.0 ## how long the task has read like this
var _prompt := ""
var _prompt_k := 0.0
var _prompt_was := ""
var _toast: Control
var _toast_line := ""
var _toast_tw: Tween
var _story_tw: Tween
var _death_tw: Tween
var _ghost := 100.0 ## health just lost, still showing pale
var _ghost_wait := 0.0
var _weapon_was := ""
var _weapon_t := 0.0
var _bloom := 0.0 ## the lotus opens when the Wave is ready
var _t := 0.0

const PETALS := 10
const WAVE := 40.0
const POST_SHADER := """
shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform float hurt = 0.0;
uniform float low = 0.0;
void fragment() {
	vec3 c = texture(screen, SCREEN_UV).rgb;
	vec2 q = SCREEN_UV - 0.5;
	// only pain reddens the edges, never the middle where the fight is; in peace the picture is left alone
	float edge = smoothstep(0.36, 0.74, length(q * vec2(1.0, 1.3)));
	c = mix(c, vec3(0.42, 0.02, 0.0), edge * (hurt * 0.8 + low * (0.3 + 0.12 * sin(TIME * 6.0))));
	COLOR = vec4(c, 1.0);
}
"""


func _init() -> void:
	layer = 5
	font_title = SliceUi.title_font()
	font_body = SliceUi.body_font()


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
	post.visible = false
	add_child(post)
	root = _full(null)
	root.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(root)
	hush = ColorRect.new()
	hush.set_anchors_preset(Control.PRESET_FULL_RECT)
	hush.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hush.material = ShaderMaterial.new()
	(hush.material as ShaderMaterial).shader = load("res://slice/hush.gdshader")
	hush.visible = false
	root.add_child(hush)
	draw_layer = _full(root)
	draw_layer.draw.connect(_draw_world_ui)
	board = _full(root)
	board.draw.connect(_draw_board)
	front = _full(root)
	front.draw.connect(_draw_front)
	coach = SliceCoach.new()
	coach.hud = self
	root.add_child(coach)
	_build_story()
	_build_toast()
	_build_death()
	wheel = SliceWheel.new()
	wheel.hud = self
	root.add_child(wheel)
	cures = SliceCureWheel.new()
	cures.hud = self
	root.add_child(cures)
	trap_wheel = SliceTrapWheel.new()
	trap_wheel.hud = self
	root.add_child(trap_wheel)
	fade = ColorRect.new()
	fade.color = Color(0.02, 0.05, 0.045, 0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade)


func _full(parent: Node) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent:
		parent.add_child(c)
	return c


func _build_story() -> void:
	story_box = VBoxContainer.new()
	SliceUi.pin(story_box, Control.PRESET_CENTER_TOP, Vector2(-520, 118), Vector2(1040, 250))
	story_box.alignment = BoxContainer.ALIGNMENT_CENTER
	story_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	story_box.add_theme_constant_override("separation", 2)
	story_box.draw.connect(func():
		var s := story_box.size
		var tex := _glow()
		story_box.draw_texture_rect(tex, Rect2(-s.x * 0.2, -s.y * 0.5, s.x * 1.4, s.y * 2.0), false, Color(1, 1, 1, 1)))
	root.add_child(story_box)
	story_kicker = SliceUi.label(story_box, "", font_body, 22, SliceUi.GOLD, 5)
	story_title = SliceUi.label(story_box, "", font_title, 68, SliceUi.IVORY, 8)
	var line := Control.new()
	line.custom_minimum_size = Vector2(0, 30)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.draw.connect(func(): SliceUi.divider(line, line.size * Vector2(0.5, 0.5), 260.0, SliceUi.GOLD, 9.0))
	story_box.add_child(line)
	_story_line = line
	story_body = SliceUi.label(story_box, "", font_body, 25, SliceUi.IVORY, 5)
	for l in [story_kicker, story_title, story_body]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_box.modulate.a = 0.0


## A soft round shade behind words in the middle of the screen.
static var _glow_tex: GradientTexture2D


static func _glow() -> GradientTexture2D:
	if _glow_tex == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		g.colors = PackedColorArray([Color(SliceUi.SHADE, 0.84), Color(SliceUi.SHADE, 0.62), Color(SliceUi.SHADE, 0.0)])
		_glow_tex = GradientTexture2D.new()
		_glow_tex.gradient = g
		_glow_tex.fill = GradientTexture2D.FILL_RADIAL
		_glow_tex.fill_from = Vector2(0.5, 0.5)
		_glow_tex.fill_to = Vector2(0.5, 0.0)
		_glow_tex.width = 256
		_glow_tex.height = 256
	return _glow_tex


func _build_toast() -> void:
	_toast = Control.new()
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	SliceUi.leaf(_toast, -1.0, false, 11.0)
	_toast.draw.connect(func():
		var w := SliceUi.line_width(_toast_line, font_body, 24)
		SliceUi.draw_line(_toast, Vector2((_toast.size.x - w) * 0.5, _toast.size.y * 0.5), _toast_line, font_body, 24, SliceUi.INK))
	root.add_child(_toast)
	_toast.modulate.a = 0.0


func _build_death() -> void:
	death_box = _full(root)
	var wash := ColorRect.new()
	wash.color = Color(0.20, 0.035, 0.03, 0.62)
	wash.set_anchors_preset(Control.PRESET_FULL_RECT)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	death_box.add_child(wash)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.anchor_top = 0.05 # above him: he is seen sinking to his knees
	box.anchor_bottom = 0.41
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	death_box.add_child(box)
	# a band of dusk behind the words, so that they stand out before any land
	var band := TextureRect.new()
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	g.gradient.colors = PackedColorArray([Color(0.05, 0.01, 0.01, 0.0), Color(0.05, 0.01, 0.01, 0.8), Color(0.05, 0.01, 0.01, 0.8), Color(0.05, 0.01, 0.01, 0.0)])
	g.fill_to = Vector2(0, 1)
	g.width = 4
	band.texture = g
	band.stretch_mode = TextureRect.STRETCH_SCALE
	band.anchor_right = 1.0
	band.anchor_top = 0.02
	band.anchor_bottom = 0.44
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	death_box.add_child(band)
	death_box.move_child(band, 1)
	var a := SliceUi.label(box, "%s falls" % level.hero.me.name, font_title, 88, SliceUi.IVORY, 8)
	var line := Control.new()
	line.custom_minimum_size = Vector2(0, 34)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.draw.connect(func(): SliceUi.divider(line, line.size * 0.5, 300.0, SliceUi.GOLD, 10.0))
	box.add_child(line)
	var b := SliceUi.label(box, "Rama's name carries you back to the last light", font_body, 27, SliceUi.LEAF_LIT, 5)
	wake_line = b
	for l in [a, b]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_box.modulate.a = 0.0


func set_play_visible(v: bool) -> void:
	for n in [board, draw_layer, front, coach, _toast]:
		n.visible = v


## A great moment has the picture to itself: only words, tips and the circle stay.
## Cards and notes that come in the middle of it wait until it is over.
## asks: he has something to do in it, so the line that names the button stays.
func scene(on: bool, asks := false) -> void:
	for n in [board, coach]:
		n.visible = not on
	front.visible = not on or asks
	if on:
		if _story_tw:
			_story_tw.kill()
		story_box.modulate.a = 0.0
		if _toast_tw and _toast_tw.is_running():
			_toast_tw.kill()
			_later.toast = [_toast_line]
		_toast.modulate.a = 0.0
	words_low(on)
	if _saved: # not before it has shown for the first time
		_saved.visible = not on


var _in_scene := false
var _later := {} ## "toast" or "story" -> what it was to say


## The last words of a boss, while the eye rests on his face.
func words_low(on: bool) -> void:
	_in_scene = on
	_seat_words()
	if not on:
		for what in _later:
			callv(what, _later[what])
		_later.clear()


## In a great moment the words stand at the very foot, off the faces. In play
## they stand high in the picture, over the far land: the middle and the foot
## belong to Angada, his friends and those he fights.
## Where spoken words begin: at the very top, so that three lines end above the
## goals at the right; lower only while a boss has his bar there.
func _words_top() -> float:
	return 104.0 if boss_fill >= 0.0 else 34.0


func _seat_words() -> void:
	if say_box:
		_over = false
		say_box.grow_vertical = Control.GROW_DIRECTION_BEGIN if _in_scene else Control.GROW_DIRECTION_END
		_say_who.add_theme_font_size_override("font_size", 22 if _in_scene else 20)
		_say_what.add_theme_font_size_override("font_size", 26 if _in_scene else 24)
		if _in_scene:
			SliceUi.pin(say_box, Control.PRESET_CENTER_BOTTOM, Vector2(-620, -104), Vector2(1240, 100))
		else:
			SliceUi.pin(say_box, Control.PRESET_CENTER_TOP, Vector2(-330, _words_top()), Vector2(660, 0))
		say_box.queue_redraw()


const WORDS := 470.0 ## how wide words over a head may be
var _over := false ## the words stand over the head of whoever speaks, not at the top
var _over_at := Vector2.ZERO


## Words go to whoever says them: they stand over his head while he is in the picture, and go
## with him. False: he is not to be seen, or a boss is there, and they stand at the top.
func _words_over(real: float) -> bool:
	var yes := _say_t > 0.0 and boss_fill < 0.0 and is_instance_valid(_say_by) and _say_by.is_visible_in_tree()
	var s := Vector2.ZERO
	var all := draw_layer.size
	if yes:
		var tall: float = _say_by.tall() if _say_by.has_method("tall") else 1.9 * _say_by.scale.y
		var head := _say_by.global_position + Vector3(0, tall + 0.35, 0)
		s = _on_screen(head)
		yes = not level.cam.is_position_behind(head) and Rect2(Vector2(40, 60), all - Vector2(80, 200)).has_point(s)
	if not yes:
		if _over and _say_t > 0.0 or _over and say_box.modulate.a <= 0.0: # he has gone out of the picture
			_over = false
			_seat_words()
		return _over
	if not _over:
		SliceUi.pin(say_box, Control.PRESET_TOP_LEFT, Vector2.ZERO, Vector2(WORDS, 0))
	var high := minf(say_box.get_combined_minimum_size().y, 220.0) # before the words are laid out it is as tall as the screen
	var to := Vector2(clampf(s.x - WORDS * 0.5, 24.0, all.x - WORDS - 24.0), maxf(s.y - high - 44.0, 24.0))
	if to.y < 400.0: # the small map and the goals are there
		to.x = minf(to.x, all.x - 460.0 - WORDS)
		if _goal_left:
			to.x = maxf(to.x, GOALS + 100.0)
	if _toast.modulate.a > 0.05:
		to.y = maxf(to.y, 166.0)
	_over_at = _over_at.lerp(to, 1.0 - exp(-real * 14.0)) if _over else to
	_over = true
	say_box.position = _over_at.round()
	say_box.size = Vector2(WORDS, high)
	return true


# ------------------------------------------------------------------ what the level says
func objective(t: String) -> void:
	if t != _task:
		_task = t
		_task_t = 0.0


## What he can do here and now, with the button in brackets: "[s_interact]  Light the diya".
func prompt(t: String) -> void:
	_prompt = t


## A word of advice goes the moment it has been followed.
func unsay(t: String) -> void:
	if _toast_next == t:
		_toast_next = ""
	if _toast_line == t and _toast.modulate.a > 0.0:
		if _toast_tw:
			_toast_tw.kill()
		_toast.modulate.a = 0.0


## now: an answer to a button or a warning. That cannot wait: whoever speaks goes
## on afterwards. A line with "!" in it is always one.
## Takes a note away before its time, when it is no longer true.
func untoast(t: String) -> void:
	if _toast_next == t:
		_toast_next = ""
	if _toast_line == t:
		if _toast_tw:
			_toast_tw.kill()
		_toast.modulate.a = 0.0


func toast(t: String, now := false) -> void:
	if _in_scene:
		_later.toast = [t]
		return
	now = now or "!" in t
	if now and _say_t > 0.0 and not _title_up():
		if _say_t > 1.0:
			_say_next = [_say_who.text, _say_what.text, _say_t, _say_by if is_instance_valid(_say_by) else null]
		_say_t = 0.0
	elif not now and (_say_t > 0.0 or not _say_next.is_empty() or _title_up()):
		_toast_next = t
		_toast_wait = 0.0
		return
	_clear_note()
	_toast_next = ""
	_toast_up = 0.0
	_toast_now = now
	_toast_line = t
	var w := SliceUi.line_width(t, font_body, 24) + 84.0
	SliceUi.pin(_toast, Control.PRESET_CENTER_TOP, Vector2(-w * 0.5, 104), Vector2(w, 50))
	_toast.queue_redraw()
	if _toast_tw:
		_toast_tw.kill()
	_toast_tw = create_tween()
	_toast_tw.tween_property(_toast, "modulate:a", 1.0, 0.16)
	_toast_tw.tween_interval(clampf(1.4 + t.length() * 0.035, 2.2, 5.0))
	_toast_tw.tween_property(_toast, "modulate:a", 0.0, 0.6)


var _toast_next := "" ## the notice that waits for words or a title to end; only the newest matters
var _toast_wait := 0.0
var _toast_now := false ## the one that is up cannot wait
var _toast_up := 0.0 ## how long the present one has been up


## Words and titles come before a notice. Hardly read, it comes again afterwards.
func _clear_toast() -> void:
	if _toast_tw == null or not _toast_tw.is_running():
		return
	_toast_tw.kill()
	_toast.modulate.a = 0.0
	if _toast_up < 1.5 and _toast_next == "":
		_toast_next = _toast_line
		_toast_wait = 0.0


## The strip hangs below a title, so that neither covers the other.
func _toast_place() -> void:
	if _toast.modulate.a <= 0.0:
		return
	if story_box.modulate.a > 0.02 and story_box.offset_top > 0.0: # not the low one
		_toast.offset_top = maxf(_toast.offset_top, story_box.offset_bottom + 44.0)
		_toast.offset_bottom = _toast.offset_top + 50.0


## A small flame in the corner: the journey is saved.
func saved() -> void:
	if _saved == null:
		_saved = Control.new()
		_saved.mouse_filter = Control.MOUSE_FILTER_IGNORE
		SliceUi.pin(_saved, Control.PRESET_TOP_RIGHT, Vector2(-470, 14), Vector2(130, 40))
		_saved.draw.connect(func():
			var bob := sin(Time.get_ticks_msec() * 0.011) * 1.2
			var c := Vector2(22, 26)
			for f in [[9.0, 25.0, Color(1.0, 0.45, 0.08)], [5.0, 15.0, Color(1.0, 0.85, 0.4)]]:
				var pts := PackedVector2Array()
				for i in 17: # a drop with its point up
					var a := TAU * i / 16.0
					pts.append(c + Vector2(sin(a) * f[0] * (0.5 - 0.5 * cos(a)) ** 0.7 + bob * maxf(cos(a), 0.0), 2.0 - f[1] * 0.42 * (cos(a) + 1.0)))
				_saved.draw_colored_polygon(pts, f[2])
			_saved.draw_colored_polygon(PackedVector2Array([c + Vector2(-15, 1), c + Vector2(15, 1), c + Vector2(8, 10), c + Vector2(-8, 10)]), SliceUi.GOLD)
			SliceUi.draw_line(_saved, Vector2(50, 24), "Saved", font_body, 23, SliceUi.IVORY, 6))
		root.add_child(_saved)
	if _saved_tw:
		_saved_tw.kill()
	_saved.modulate.a = 0.0
	_saved_tw = create_tween()
	_saved_tw.tween_property(_saved, "modulate:a", 1.0, 0.25)
	_saved_tw.tween_method(func(_v): _saved.queue_redraw(), 0.0, 1.0, 1.6)
	_saved_tw.tween_property(_saved, "modulate:a", 0.0, 0.7)


var _saved: Control
var _saved_tw: Tween


var _story_line: Control


## A step of the level, a place or a deed: a small card at the top of the picture,
## clear of Angada and of whoever he is fighting. The big one is for a level and its lord.
## One at a time: what was done is read before the name of what comes next.
## tells: the step whose end it tells of, or whose beginning if it `opens` it.
func note(kicker: String, title: String, body: String, hold_for := 3.0, tells := "", opens := false) -> void:
	if not _in_scene and not top_free():
		_wait_note([kicker, title, body, hold_for, tells, opens])
		return
	story(kicker, title, body, hold_for, false, true)
	_note_now = [kicker, title, body, hold_for, tells, opens]
	_note_t = 0.0


## The next step has begun: a card that still waits to say how the last one ended,
## and where to go now, is no longer true.
func next_step() -> void:
	_notes = _notes.filter(func(n): return n[4] == "" or n[5])
	if not _note_now.is_empty() and _note_now[4] != "" and not _note_now[5]:
		_note_t = maxf(_note_t, 1.8) # and one that is up does not come again


## A step is over: the card that opened it has nothing more to say. It is dropped
## if it still waits, and taken away if it is up.
func step_over(id: String) -> void:
	_notes = _notes.filter(func(n): return n[4] != id or not n[5])
	if _note_now.is_empty() or _note_now[4] != id or not _note_now[5]:
		return
	_note_t = maxf(_note_t, 1.8)
	if _in_scene: # it was to come after the scene
		if _later.has("story") and _later.story[1] == _note_now[1]:
			_later.erase("story")
			_note_now = []
		return
	if _story_tw != null and _story_tw.is_running():
		_story_tw.kill()
		_story_tw = create_tween()
		_story_tw.tween_property(story_box, "modulate:a", 0.0, 0.3)


var _notes: Array = []
var _notes_t := 0.0 ## how long the newest of them has waited
const OLD_NEWS := 12.0 ## a card that waited longer tells of something long past


func _wait_note(n: Array) -> void:
	_notes.append(n)
	_notes_t = 0.0
	if _notes.size() > 2: # he is quicker than the cards: only the newest matter
		_notes.pop_front()


## The top of the picture holds one thing at a time: first what somebody says,
## then a title, then a notice.
func top_free() -> bool:
	return _toast_next == "" and _say_t <= 0.0 and _say_next.is_empty() and story_box.modulate.a < 0.02 and not (_story_tw != null and _story_tw.is_running()) and _toast.modulate.a < 0.02 and not (_toast_tw != null and _toast_tw.is_running())


## Nothing at the foot teaches him either: neither the strip of his moves nor a leaf with a hint. And nobody is at his heels.
func calm() -> bool:
	return top_free() and not _chased() and not _taught() and (level.limits == null or level.limits.alpha <= 0.0)


var _note_now: Array = [] ## the small card that is up
var _note_t := 0.0 ## for how long
var _again: Array = [] ## the one that was interrupted
var _say_next: Array = [] ## words that wait until the title of the level is gone


## A small card gives way at once. Hardly read, it comes again afterwards, but
## never into a fight.
func _clear_note() -> void:
	if _note_now.is_empty() or story_box.modulate.a < 0.02 and not (_story_tw != null and _story_tw.is_running()):
		return
	if _note_t < 1.8 and not _chased():
		_again = _note_now
		_notes.push_front(_note_now)
		_notes_t = 0.0
	_note_now = []
	if _story_tw:
		_story_tw.kill()
	story_box.modulate.a = 0.0


## Somebody who knows where he is, is after him.
func _chased() -> bool:
	return level != null and level.demons.any(func(d): return is_instance_valid(d) and not d.dead and not d.seized and d.visible and d.state != "dormant" and not d.look.has("friend") and not d.unaware() and d.lost < 1.4 and d.position.distance_to(level.hero.position) < 34.0)


## A lesson is on the screen: a button that is asked for, a leaf with a hint.
func _taught() -> bool:
	return coach.shown != "" or level.guide != null and level.guide.asks()


## The large title of a level or its boss is on the screen.
func _title_up() -> bool:
	return _note_now.is_empty() and story_box.offset_top > 0.0 and _story_tw != null and _story_tw.is_running()


func _tick_top(real: float) -> void:
	if _in_scene:
		return
	_note_t += real
	_toast_up += real
	_toast_wait += real
	if _toast_wait > OLD_NEWS:
		_toast_next = ""
	_notes_t += real
	if _notes_t > OLD_NEWS:
		_notes.clear()
	if not _again.is_empty() and _chased():
		_notes = _notes.filter(func(n): return not is_same(n, _again))
		_again = []
	if _title_up() and _chased(): # a fight has begun: the large title gives way, it never lies over blows
		_story_tw.kill()
		_story_tw = null
		create_tween().tween_property(story_box, "modulate:a", 0.0, 0.3)
	var title_up := _title_up()
	var warned := _toast_now and _toast_tw != null and _toast_tw.is_running()
	if not _say_next.is_empty() and not title_up and not warned:
		var s := _say_next
		_say_next = []
		say(s[0], s[1], s[2], s[3] if is_instance_valid(s[3]) else null)
	elif _toast_next != "" and _say_t <= 0.0 and not title_up:
		toast(_toast_next)
	elif not _notes.is_empty() and top_free():
		callv("note", _notes.pop_front())


func story(kicker: String, title: String, body: String, hold_for := 3.0, low := false, small := false) -> void:
	if _in_scene:
		_later.story = [kicker, title, body, hold_for, low, small]
		return
	if not small:
		_notes.clear()
		_note_now = []
	if not small and not low: # a large title: the rest waits for it
		_clear_toast()
		if _say_t > 1.0:
			_say_next = [_say_who.text, _say_what.text, _say_t, _say_by if is_instance_valid(_say_by) else null]
		_say_t = 0.0
	# low: leaves the middle free for whoever is being introduced
	SliceUi.pin(story_box, Control.PRESET_CENTER_BOTTOM if low else Control.PRESET_CENTER_TOP, Vector2(-CARD * 0.5 if small else -520, -300 if low else 64 if small else 118), Vector2(CARD if small else 1040, 120 if small else 250))
	story_title.add_theme_font_size_override("font_size", 38 if small else 68)
	story_body.add_theme_font_size_override("font_size", 23 if small else 25)
	story_kicker.add_theme_font_size_override("font_size", 19 if small else 22)
	_story_line.visible = not small
	story_kicker.text = _titled(kicker) if kicker == kicker.to_upper() else kicker
	story_title.text = _titled(title) if title == title.to_upper() else title
	story_body.text = body
	story_kicker.visible = kicker != ""
	if _story_tw:
		_story_tw.kill()
	_story_tw = create_tween()
	_story_tw.tween_property(story_box, "modulate:a", 1.0, 0.7)
	_story_tw.tween_interval(maxf(hold_for, body.length() * 0.05))
	_story_tw.tween_property(story_box, "modulate:a", 0.0, 0.5 if small else 1.0)


## "THE FALL OF KUMBHAKARNA" -> "The Fall of Kumbhakarna": the small words stay small.
static func _titled(t: String) -> String:
	var words := t.capitalize().split(" ")
	for i in range(1, words.size()):
		if words[i].to_lower() in ["of", "the", "a", "an", "and", "in", "on", "to", "at", "by", "for", "from", "with"] and not words[i - 1][-1] in [",", ".", ":"]:
			words[i] = words[i].to_lower()
	return " ".join(words)


func boss_bar(n: String, f: float, enraged: bool) -> void:
	if boss_fill < 0.0:
		boss_ghost = f
	boss_name = _titled(n)
	boss_fill = f
	boss_enraged = enraged


func hurt() -> void:
	hurt_t = 1.0


func death() -> void:
	if _death_tw:
		_death_tw.kill()
	if _story_tw:
		_story_tw.kill()
	_death_tw = create_tween()
	_death_tw.tween_property(story_box, "modulate:a", 0.0, 0.3) # one word at a time
	_death_tw.parallel().tween_property(death_box, "modulate:a", 1.0, 1.0)
	_death_tw.tween_interval(1.85) # then dark for a moment: nobody sees him set on his feet again
	_death_tw.tween_property(fade, "color:a", 1.0, 0.5)


func revive() -> void:
	if _death_tw:
		_death_tw.kill()
	death_box.modulate.a = 0.0
	_death_tw = create_tween()
	_death_tw.tween_property(fade, "color:a", 0.0, 0.8)


var _fade_n := 0


## The newest wish alone moves it: an older one that still runs could otherwise leave the game black for good.
func fade_to(a: float, t := 0.8) -> Tween:
	_fade_n += 1
	var n := _fade_n
	var tw := create_tween()
	tw.tween_method(func(x: float) -> void:
		if n == _fade_n:
			fade.color.a = x, fade.color.a, a, t)
	return tw


var _black := 0.0 ## seconds the picture has been closed while he could play
const TOO_LONG := 2.5


## Whoever closed the picture and forgot it (he died, a scene began, a step ended in between): it opens by itself.
func _never_black(real: float) -> void:
	var shut: bool = fade.color.a > 0.95 and level.mode == "play" and level.stage in ["roam", "boss"] and not level.hero.dead and level.hero.led == Vector3.ZERO
	_black = _black + real if shut else 0.0
	if _black > TOO_LONG:
		push_warning("the picture was closed for %.1f s and nobody opened it" % _black)
		_black = 0.0
		fade_to(0.0, 0.5)


func show_fps(on: bool) -> void:
	if fps_label == null:
		fps_label = SliceUi.label(root, "", font_body, 20, SliceUi.GREEN, 5)
		SliceUi.pin(fps_label, Control.PRESET_TOP_LEFT, Vector2(16, 10), Vector2(200, 30))
	fps_label.visible = on


# ------------------------------------------------------------------ every frame
var _beat := false


func _process(dt: float) -> void:
	if fps_label and fps_label.visible:
		fps_label.text = "%d FPS" % Engine.get_frames_per_second()
	_toast_place()
	_tick_top(dt / maxf(Engine.time_scale, 0.01))
	if level == null or level.hero == null:
		return
	var real := dt / maxf(Engine.time_scale, 0.01) # slow motion must not slow the signs
	_t += real
	_task_t += real
	var h := level.hero
	_never_black(real)
	front.z_index = 1 if fade.color.a > 0.3 and level.guide and level.guide.asks() else 0 # a button he must press is never under the black
	hurt_t = maxf(0.0, hurt_t - dt * 2.2)
	var low := clampf(1.0 - h.hp / (h.max_hp * 0.3), 0, 1) if not h.dead and level.mode == "play" else 0.0
	var post := get_node("Post") as ColorRect
	post.visible = hurt_t > 0.0 or low > 0.0
	if post.visible:
		post.material.set_shader_parameter("hurt", hurt_t * 0.5)
		post.material.set_shader_parameter("low", low)
	if low > 0.0:
		heart_t -= dt
		if heart_t <= 0.0:
			heart_t = 1.0 - low * 0.35
			level.audio.play("heartbeat", -6.0 + low * 4.0, 0.0)
	# lost petals stay pale for a moment before they drop
	var share: float = 100.0 * h.hp / h.max_hp
	if share >= _ghost:
		_ghost = share
		_ghost_wait = 0.5
	else:
		_ghost_wait -= real
		if _ghost_wait <= 0.0:
			_ghost = maxf(share, _ghost - real * 55.0)
	if hurt_t > 0.95:
		_ghost_wait = 0.5
	if boss_fill >= 0.0:
		boss_ghost = maxf(boss_fill, boss_ghost - real * 0.12)
	_bloom = move_toward(_bloom, 1.0 if h.bhakti >= WAVE else 0.0, real * 3.0)
	if h.weapon != _weapon_was:
		_weapon_was = h.weapon
		_weapon_t = 2.4
	_weapon_t -= real
	if _prompt != "":
		_prompt_was = _prompt
	_prompt_k = move_toward(_prompt_k, 1.0 if _prompt != "" else 0.0, real * 8.0)
	if say_box:
		_say_t = maxf(0.0, _say_t - real)
		say_box.modulate.a = clampf(_say_t * 1.5, 0.0, 1.0)
		if not _in_scene and not _words_over(real): # below a note, if there is one
			say_box.offset_top = move_toward(say_box.offset_top, 166.0 if _toast.modulate.a > 0.05 else _words_top(), real * 400.0)
	# nothing but the title while a boss makes his entrance
	var bare: float = 0.0 if level.arena and level.arena.intro_on() else 1.0
	board.modulate.a = move_toward(board.modulate.a, bare, real * 4.0)
	_seat_goals(real)
	front.modulate.a = board.modulate.a
	hush.visible = level.hero._shade > 0.0 and level.mode == "play"
	if hush.visible:
		(hush.material as ShaderMaterial).set_shader_parameter("k", smoothstep(0.0, 1.0, level.hero._shade))
	draw_layer.modulate.a = board.modulate.a
	if bare == 0.0 and _toast_tw:
		_toast_tw.kill()
		_toast.modulate.a = move_toward(_toast.modulate.a, 0.0, real * 4.0)
	draw_layer.queue_redraw() # signs over heads go with the camera, at every picture
	_beat = not _beat # the still signs take turns: every other picture is enough for them
	if _beat:
		chart.tick()
		front.queue_redraw()
	else:
		board.queue_redraw()


# ------------------------------------------------------------------ petals, lotus, weapon, task
func _draw_board() -> void:
	if level == null or level.hero == null:
		return
	var h := level.hero
	var s := board.size
	_draw_devotion(Vector2(88, s.y - 88))
	_draw_bhakti(h, Vector2(88, s.y - 88))
	_draw_health(h, Vector2(184, s.y - 78))
	_draw_salves(h, Vector2(172, s.y - 40))
	if not level.solemn() and not level.at_rest(): # his weapons are laid aside
		_draw_weapon(h, Vector2(s.x - 96, s.y - 92))
	_draw_mark()
	_draw_task(s)
	if level.limits == null or level.limits.alpha < 0.4: # the strip of his moves lies there for a while
		_draw_gift(Vector2(maxf(616.0, 184.0 + _petals_of(h) * 34.0 + 34.0), s.y - 66)) # beside the last petal, however many
	_draw_feed(s)
	_draw_band()


## With a pad: four petals close round the foe he keeps his eye on.
func _draw_mark() -> void:
	var m := level.mark
	if not m.on() or m.shown <= 0.0:
		return
	var p := m.foe.global_position + Vector3(0, m.foe.tall() * 0.55, 0)
	if level.cam.is_position_behind(p):
		return
	var c := _on_screen(p)
	var wide := clampf(c.distance_to(_on_screen(p + Vector3(0, m.foe.tall() * 0.5, 0))) * 0.8, 26.0, 130.0)
	var r := wide * (1.6 - 0.6 * m.shown)
	for i in 4:
		var a := TAU * i / 4.0 + PI * 0.25
		var at := c + Vector2.from_angle(a) * r
		board.draw_colored_polygon(SliceUi.petal(at, 17.0, 8.0, a - PI * 0.5), Color(SliceUi.SHADE, 0.7 * m.shown))
		board.draw_colored_polygon(SliceUi.petal(at, 14.0, 5.5, a - PI * 0.5), Color(SliceUi.GOLD, m.shown))


func _draw_bhakti(h: SliceHero, at: Vector2) -> void:
	board.draw_circle(at, 66.0, Color(SliceUi.SHADE, 0.80), true, -1.0, true)
	board.draw_arc(at, 66.0, 0, TAU, 64, Color(SliceUi.GOLD, 0.55 + 0.35 * _bloom), 2.0, true)
	var got: float = h.bhakti / h.max_bhakti * PETALS
	var long := 32.0 + 3.0 * _bloom
	for i in PETALS:
		var a := TAU * i / PETALS
		var foot := at + Vector2(0, -25).rotated(a)
		var k := clampf(got - i, 0.0, 1.0)
		var shape := SliceUi.petal(foot, long, 19.0, a)
		board.draw_colored_polygon(shape, Color(0.02, 0.09, 0.085, 0.75))
		if k > 0.02:
			var full := SliceUi.petal(foot, long * k, 19.0 * minf(1.0, 0.35 + k * 0.65), a)
			board.draw_colored_polygon(full, SliceUi.SAFFRON.lerp(SliceUi.GOLD, 0.35 + 0.65 * _bloom))
		shape.append(shape[0])
		board.draw_polyline(shape, Color(SliceUi.GOLD, 0.4 + 0.4 * k), 1.3, true)
	# the flame in the middle burns when the Wave is ready
	var beat := 1.0 + 0.06 * sin(_t * 4.0) * _bloom
	if _bloom > 0.0:
		board.draw_circle(at, 24.0 * beat, Color(SliceUi.GOLD, 0.22 * _bloom), true, -1.0, true)
	board.draw_colored_polygon(SliceUi.petal(at + Vector2(0, 14), 32.0 * beat, 18.0 * beat), Color(0.35, 0.28, 0.2, 0.8).lerp(SliceUi.SAFFRON, _bloom))
	board.draw_colored_polygon(SliceUi.petal(at + Vector2(0, 12), 19.0 * beat, 10.0 * beat), Color(0.5, 0.42, 0.3, 0.8).lerp(SliceUi.LEAF_LIT, _bloom))
	var dv := level.devotion
	if dv.d.level > 0:
		_badge(board, at + Vector2(-51, 51), dv.d.level, 1.0, 14.0)
	if dv.shield_left() > 0.0: # the shield runs out along the inside
		board.draw_arc(at, 62.0, -PI * 0.5, -PI * 0.5 + TAU * dv.shield_left(), 60, SliceUi.LEAF_LIT, 4.0, true)
	elif dv.has("shield") and show_buttons and dv.shield_button().begins_with("["):
		SliceUi.draw_glyph(board, "s_shield", at + Vector2(48, 6), 17, 0.9 if level.hero.bhakti >= dv.power("shield").cost else 0.4)
	if show_buttons:
		SliceUi.draw_glyph(board, "s_power", at + Vector2(48, 48), 20, 0.55 + 0.45 * _bloom)


## Round the lotus: how far his devotion has grown towards the next blessing,
## the number of the last one, and for a moment the deed that made it grow.
func _draw_devotion(at: Vector2) -> void:
	var dv := level.devotion
	const R := 72.5
	var lit: float = dv.glow
	board.draw_arc(at, R, 0, TAU, 72, Color(SliceUi.SHADE, 0.75), 6.5, true)
	var k: float = dv.shown
	if k > 0.004:
		board.draw_arc(at, R, -PI * 0.5, -PI * 0.5 + TAU * k, 72, Color("ff7a1f").lerp(SliceUi.LEAF_LIT, lit), 4.5 + 2.5 * lit, true)
		board.draw_circle(at + Vector2(0, -R).rotated(TAU * k), 4.0 + 3.0 * lit, SliceUi.LEAF_LIT, true, -1.0, true)
	if dv.said.is_empty():
		return
	var a := clampf(dv.said.t * 4.0, 0.0, 1.0) * clampf((4.0 - dv.said.t) * 2.0, 0.0, 1.0)
	var line: String = dv.said.says
	var p := Vector2(178, at.y - 66 + 8.0 * (1.0 - a)) # over the petals
	var wide := SliceUi.line_width(line, font_body, 22) + 44
	SliceUi.veil(board, Rect2(p + Vector2(-18, -20), Vector2(wide + 40, 40)), 0.7 * a, false)
	var good: bool = dv.said.good
	board.draw_colored_polygon(SliceUi.petal(p + Vector2(6, 9), 24.0, 14.0), Color(SliceUi.SAFFRON if good else Color("7a6a58"), a))
	board.draw_colored_polygon(SliceUi.petal(p + Vector2(6, 7), 13.0, 7.0), Color(SliceUi.LEAF_LIT if good else Color("a39078"), a))
	SliceUi.draw_line(board, p + Vector2(24, 0), line, font_body, 22, Color(SliceUi.IVORY if good else Color("ffb09a"), a))


func _petals_of(h: SliceHero) -> int:
	return clampi(roundi(h.max_hp / 10.0), PETALS, 14) # blessings add petals


func _draw_health(h: SliceHero, foot: Vector2) -> void:
	var share: float = 100.0 * h.hp / h.max_hp
	var low := share <= 30.0 and not h.dead
	var many := _petals_of(h) # blessings add petals
	var gap := minf(34.0, 380.0 / (many - 1)) # closer together, before the row runs into the gift of the gods
	for i in many:
		var p := foot + Vector2(i * gap, 0)
		var lo := i * 100.0 / many
		var one := 100.0 / many
		var k := clampf((share - lo) / one, 0.0, 1.0)
		var g := clampf((_ghost - lo) / one, 0.0, 1.0)
		var beat := 1.0 + (0.07 * maxf(0.0, sin(_t * 7.0)) if low and k > 0.0 else 0.0)
		board.draw_colored_polygon(SliceUi.petal(p + Vector2(0, 4), 52.0 * beat, 34.0 * beat), Color(SliceUi.SHADE, 0.8))
		if g > k + 0.01:
			_fill_petal(p, beat, g, Color(1.0, 0.93, 0.8, 0.95), Color(1.0, 0.93, 0.8, 0.95))
		if k > 0.01:
			if low:
				_fill_petal(p, beat, k, Color("ff5a35"), Color("b3180f"))
			else:
				_fill_petal(p, beat, k, Color("ffc04a"), Color("f2620f"))
		var edge := SliceUi.petal(p, 44.0 * beat, 27.0 * beat)
		edge.append(edge[0])
		board.draw_polyline(edge, Color(SliceUi.LEAF_LIT, 0.75 if k > 0.0 else 0.28), 1.4, true)


## A petal filled from its foot up to k, pale at the tip.
func _fill_petal(p: Vector2, beat: float, k: float, tip: Color, base: Color) -> void:
	var body := SliceUi.petal(p, 44.0 * beat, 27.0 * beat)
	if k < 0.99:
		var top := p.y - 44.0 * beat * k
		var cut := Geometry2D.intersect_polygons(body, PackedVector2Array([Vector2(p.x - 30, top), Vector2(p.x + 30, top), Vector2(p.x + 30, p.y + 5), Vector2(p.x - 30, p.y + 5)]))
		if cut.is_empty():
			return
		body = cut[0]
	if body.size() < 3 or Geometry2D.triangulate_polygon(body).is_empty():
		return
	var cols := PackedColorArray()
	for q in body:
		cols.append(base.lerp(tip, clampf((p.y - q.y) / 44.0, 0, 1)))
	board.draw_polygon(body, cols)


## Salves as before; beside them whatever else he has gathered. A ring marks
## the one the button takes.
func _draw_salves(h: SliceHero, at: Vector2) -> void:
	var x := at.x
	var bag := level.bag
	var want: bool = h.hp < h.max_hp * 0.6 and bag.mend_left <= 0.0
	var other: bool = bag.d.cure != "salve" and bag.has(bag.d.cure) > 0
	for i in h.max_salves:
		var on: bool = i < h.salves
		board.draw_circle(Vector2(x + 14, at.y), 17.5, Color(SliceUi.SHADE, 0.84), true, -1.0, true)
		SliceUi.draw_icon(board, "salve", Vector2(x + 14, at.y), 30.0, Color.WHITE if on else Color(0.45, 0.5, 0.48, 0.45))
		x += 40.0
	var ring := Vector2(at.x + 14 + maxi(h.salves - 1, 0) * 40.0, at.y)
	for id in bag.cures():
		if id == "salve":
			continue
		var c := Vector2(x + 18, at.y)
		board.draw_circle(c, 17.5, Color(SliceUi.SHADE, 0.84), true, -1.0, true)
		SliceUi.draw_icon(board, id, c, 30.0)
		_badge(board, c + Vector2(13, 11), bag.has(id), 1.0, 10.0)
		if id == bag.d.cure:
			ring = c
		x += 46.0
	if bag.cures().size() > 1 and (other or h.salves > 0):
		board.draw_arc(ring, 18.5, 0, TAU, 32, Color(SliceUi.GOLD, 0.9), 2.0, true)
	if show_buttons:
		SliceUi.draw_glyph(board, "s_heal", Vector2(x + 14, at.y), 18, 1.0 if want else 0.62)
	# the trap he would set, beside the medicine
	var own := bag.traps()
	if own:
		var id: String = bag.d.trap if bag.d.trap in own else own[0]
		x += 62.0 if show_buttons else 34.0
		board.draw_circle(Vector2(x, at.y), 17.5, Color(SliceUi.SHADE, 0.84), true, -1.0, true)
		SliceUi.draw_icon(board, id, Vector2(x, at.y), 30.0)
		_badge(board, Vector2(x + 13, at.y + 11), bag.has(id), 1.0, 10.0)
		if show_buttons:
			SliceUi.draw_glyph(board, "s_trap", Vector2(x + 36, at.y), 18, 0.62)
	if want and (h.salves > 0 or other):
		board.draw_arc(ring, 20.5 + 2.5 * sin(_t * 6.0), 0, TAU, 32, SliceUi.GOLD, 2.0, true)
	# what is at work in him: a ring that runs out
	var y := at.y - 100.0
	for q in [["poison", h.poison, 30.0], ["balm", bag.mend_left, 60.0], ["coconut", bag.swift, 20.0], ["bark", bag.ward, 25.0]]:
		if q[1] <= 0.0:
			continue
		var c := Vector2(at.x + 14.0, y)
		board.draw_circle(c, 19.0, Color(SliceUi.SHADE, 0.84), true, -1.0, true)
		SliceUi.draw_icon(board, q[0], c, 30.0)
		board.draw_arc(c, 19.0, -PI / 2, -PI / 2 + TAU * clampf(q[1] / q[2], 0, 1), 32, SliceUi.GREEN if q[0] != "poison" else Color("b4ff3c"), 3.0, true)
		at.x += 46.0


func _badge(ci: CanvasItem, c: Vector2, n: int, a := 1.0, r := 13.0) -> void:
	ci.draw_circle(c, r, Color(SliceUi.SHADE, a), true, -1.0, true)
	ci.draw_arc(c, r, 0, TAU, 24, Color(SliceUi.GOLD, 0.8 * a), 1.3, true)
	_centre(ci, str(n), c, int(r * 1.45), Color(SliceUi.IVORY, a))


## What he has just gathered, one line each, at the right edge.
func _draw_feed(s: Vector2) -> void:
	var y := s.y * 0.5 - 40.0
	if not _goal_left: # below the goals, never over them
		y = maxf(y, _goal_rect.end.y + 30.0)
	for f in level.bag.feed:
		var a := minf(clampf((3.2 - f[2]) * 2.0, 0.0, 1.0), clampf(f[2] * 8.0, 0.0, 1.0))
		var id: String = f[0]
		var t := "%s%s" % [SliceBag.name_of(id), "" if f[1] == 1 else "  ×%d" % f[1]]
		var after := "eaten" if f[3] or SliceBag.book.food.has(id) else ("full" if level.bag.full(id) else str(level.bag.has(id)))
		var w := SliceUi.line_width(t, font_body, 23)
		var w2 := SliceUi.line_width(after, font_body, 20)
		var x := s.x - 34.0 - w2
		SliceUi.veil(board, Rect2(x - w - 110, y - 21, s.x - x + w + 110, 42), 0.7 * a, true, false)
		SliceUi.draw_line(board, Vector2(x, y), after, font_body, 20, Color(SliceUi.GOLD, a))
		SliceUi.draw_line(board, Vector2(x - w - 16, y), t, font_body, 23, Color(SliceUi.IVORY, a))
		SliceUi.draw_icon(board, id, Vector2(x - w - 42, y), 38.0 * (1.0 + 0.35 * maxf(0.0, 1.0 - f[2] * 5.0)), Color(1, 1, 1, a))
		y += 46.0


func _draw_weapon(h: SliceHero, at: Vector2) -> void:
	if not h.me.fights:
		return
	var ready_ := Color(SliceUi.GOLD, 0.9 if h.attacking() else 0.55)
	board.draw_circle(at, 64.0, Color(SliceUi.SHADE, 0.84), true, -1.0, true)
	board.draw_arc(at, 64.0, 0, TAU, 64, ready_, 2.0, true)
	for i in 16: # a ring of beads, as on a temple lamp
		board.draw_circle(at + Vector2(0, -57).rotated(TAU * i / 16.0), 1.7, Color(SliceUi.GOLD, 0.5), true, -1.0, true)
	SliceUi.draw_icon(board, "hands" if h.weapon == "fists" else h.weapon, at, 88.0)
	if h.charge > 0.02:
		board.draw_arc(at, 64.0, -PI / 2, -PI / 2 + TAU * h.charge, 48, SliceUi.LEAF_LIT if h.charge >= 1.0 else SliceUi.SAFFRON, 7.0, true)
	var count := {"spear": h.spears, "tree": h.palm_life, "bow": h.arrows}.get(h.weapon, -1) as int
	if count >= 0:
		var c := at + Vector2(46, -46)
		board.draw_circle(c, 17.0, SliceUi.SHADE, true, -1.0, true)
		board.draw_arc(c, 17.0, 0, TAU, 32, SliceUi.GOLD, 1.6, true)
		_centre(board, str(count), c, 22, SliceUi.IVORY if count > 0 else Color("ff7a63"))
	# the others, one press away
	var x := at.x - 114.0
	var small: float = 1.0 if h.weapons().size() <= 4 else 0.74 # with many weapons the row draws together
	for i in range(h.weapons().size() - 1, -1, -1):
		var w: String = h.weapons()[i]
		if w == h.weapon:
			continue
		var c := Vector2(x, at.y + 30)
		board.draw_circle(c, 36.0 * small, Color(SliceUi.SHADE, 0.84), true, -1.0, true)
		SliceUi.draw_icon(board, w, c, 64.0 * small, Color.WHITE)
		if show_buttons and not SliceKeys.pad and level.playground == null and not level.trial: # there the numbers choose powers
			SliceUi.draw_glyph(board, "s_weapon%d" % (i + 1), c + Vector2(-26, -30) * small, 18 if small == 1.0 else 15)
		x -= 82.0 * small
	if show_buttons and not h.laden:
		SliceUi.draw_glyph(board, "s_wheel", Vector2(x + (14 if SliceKeys.pad else 4), at.y + 30), 17, 0.8)
		var heavy: String = {"spear": "Throw", "sling": "Far shot", "bow": "Full draw", "tree": "Crush"}.get(h.weapon, "Heavy")
		var y := at.y - 92.0
		for t: String in [] if level.solemn() or level.at_rest() else ["[s_heavy]  " + heavy, "[s_attack]  " + ("Shoot" if h.weapon in SliceMoves.SHOOTS else "Strike")]:
			var w := SliceUi.line_width(t, font_body, 21)
			SliceUi.draw_line(board, Vector2(board.size.x - 32 - w, y), t, font_body, 21, SliceUi.IVORY, 7)
			y -= 38.0
	if _weapon_t > 0.0:
		var n: String = SliceMoves.KIT[h.weapon].name
		var a := minf(_weapon_t * 2.0, 1.0)
		var w := font_title.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
		SliceUi.draw_line(board, Vector2(at.x - 84.0 - w, at.y - 48), n, font_title, 28, Color(SliceUi.GOLD, a), 7)


## The gift of a god: the god's own sign, and a ring that fills until it can be used.
## Kept: a picture loaded only for one drawing is gone before it is shown.
var _signs := {}


func _god_sign(id: String) -> Texture2D:
	if not _signs.has(id):
		_signs[id] = load("res://slice/ui/icons/gods/%s.svg" % id)
	return _signs[id]


## What he defends shows at its foot how much it can still take, and flares when it
## is struck. Struck out of his sight, it calls from the edge of the picture.
func _ward_bar(w: SliceWard, now: float) -> void:
	var hurt := clampf(1.0 - (now - w.last_hit) / 0.6, 0.0, 1.0)
	var p := w.global_position + Vector3(0, -0.25, 0)
	var s := _on_screen(p) + Vector2(0, 14)
	var room := Rect2(Vector2.ZERO, draw_layer.size).grow_individual(-350, -150, -330, -190)
	if level.cam.is_position_behind(p) or not Rect2(Vector2.ZERO, draw_layer.size).grow(-20).has_point(s):
		if now - w.last_hit > 2.5:
			return
		if level.cam.is_position_behind(p):
			s = draw_layer.size - s
		s = s.clamp(room.position, room.end)
	const W := 132.0
	var f := clampf(w.hp / w.max_hp, 0.0, 1.0)
	var col: Color = SliceUi.EVIL.lerp(Color(1.0, 0.76, 0.3), smoothstep(0.2, 0.5, f)).lerp(Color.WHITE, hurt * 0.7)
	draw_layer.draw_style_box(SliceUi.box(Color(SliceUi.SHADE, 0.9), 7), Rect2(s.x - W * 0.5 - 3, s.y - 3, W + 6, 16).grow(3.0 * hurt))
	if f > 0.03:
		draw_layer.draw_style_box(SliceUi.box(col, 5), Rect2(s.x - W * 0.5, s.y, W * f, 10))


func _draw_gift(at: Vector2) -> void:
	var g := level.gifts
	gift_edge = 0.0
	if g.now() == "":
		return
	var k := g.ready_share()
	var c := g.col()
	board.draw_circle(at, 34.0, Color(SliceUi.SHADE, 0.84), true, -1.0, true)
	board.draw_texture_rect(_god_sign(g.now()), Rect2(at - Vector2(24, 24), Vector2(48, 48)), false, Color(c.lightened(0.25), 0.35 + 0.6 * float(k >= 1.0)))
	board.draw_arc(at, 34.0, -PI / 2, -PI / 2 + TAU * minf(k, 0.999), 48, c, 4.0, true)
	if show_buttons:
		SliceUi.draw_glyph(board, "s_gift", at + Vector2(28, 28), 19)
	if g.news != null and g.news.waits(g.now()): # it has learned something that he has not tried: a slow ring, until he does
		var beat := fmod(Time.get_ticks_msec() / 1000.0, 2.2) / 2.2
		board.draw_arc(at, 36.0 + 16.0 * beat, 0.0, TAU, 48, Color(SliceUi.GOLD, 0.75 * (1.0 - beat)), 3.0, true)
	var does: String = g.label() if g.has_method("label") else "" # what the button does this moment, if that is not what its name says
	var up := Vector2(0, -30.0 * level.limits.alpha) if level.limits else Vector2.ZERO # the strip of moves lies below: the word gives way upward
	gift_edge = at.x + 44.0 + SliceUi.line_width(does if does != "" else SliceGifts.title(g.now()), font_body, 23)
	if does != "":
		SliceUi.draw_line(board, at + up + Vector2(44, -4), does, font_body, 23, Color(SliceUi.GOLD.lightened(0.3), 1.0 - clampf(_eye * 2.0, 0.0, 1.0)), 5)
		return
	SliceUi.draw_line(board, at + up + Vector2(44, -4), SliceGifts.title(g.now()), font_body, 19, Color(SliceUi.IVORY, (0.55 + 0.45 * k) * (1.0 - clampf(_eye * 2.0, 0.0, 1.0))), 5) # the word of the eye stands there too


func _centre(ci: CanvasItem, t: String, at: Vector2, size: int, col: Color) -> void:
	var w := font_body.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	ci.draw_string(font_body, at + Vector2(-w * 0.5, size * 0.34), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


## His companions, top left: a ring for the strength they have left, a petal that
## opens when they can be called again, and the button that calls them.
func _draw_band() -> void:
	var y := 60.0 if fps_label == null or not fps_label.visible else 84.0
	var fight := level._live_demons() > 0
	var any := false
	for a in level.allies.band:
		if a.state == "post":
			continue
		var c := Vector2(58, y)
		var share: float = a.ward.hp / a.ward.max_hp
		var down: bool = a.state == "down"
		var out: bool = a.state == "apart"
		var ready: bool = a.ready_to_call()
		any = any or ready
		var dim := 0.5 if out else 1.0
		SliceUi.veil(board, Rect2(Vector2(20, y - 26), Vector2(230, 52)), 0.62 * dim, false)
		board.draw_circle(c, 23.0, Color(SliceUi.SHADE, 0.92), true, -1.0, true)
		board.draw_arc(c, 20.5, 0, TAU, 48, Color(SliceUi.IVORY, 0.16), 4.0, true)
		var col := Color("ff5a35") if share < 0.35 else SliceUi.GREEN
		if share > 0.01:
			board.draw_arc(c, 20.5, -PI * 0.5, -PI * 0.5 + TAU * share, 48, Color(col, dim), 4.0, true)
		if down:
			var beat := 0.65 + 0.35 * sin(_t * 6.0)
			board.draw_arc(c, 20.5, -PI * 0.5, -PI * 0.5 + TAU * clampf(a.st_t / SliceAlly.REST, 0, 1), 48, Color(1.0, 0.8, 0.45, beat), 4.0, true)
		_centre(board, a.title.left(1), c + Vector2(0, 1), 25, Color(SliceUi.IVORY, dim))
		var line: String = a.title
		var under: String = "needs a hand" if down else "keeps watch" if out else "waits here" if a.state == "wait" else ""
		SliceUi.draw_line(board, Vector2(92, y - (9 if under != "" else 0)), line, font_body, 22, Color(SliceUi.IVORY, dim))
		if under != "":
			SliceUi.draw_line(board, Vector2(92, y + 13), under, font_body, 18, Color(Color("ff9a70") if down else SliceUi.GOLD, dim))
		elif fight or a.call_cd > 0.0:
			var k := clampf(1.0 - a.call_cd / float(a.k.again), 0.0, 1.0)
			var p := Vector2(104 + font_body.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x, y + 10)
			board.draw_colored_polygon(SliceUi.petal(p, 24.0, 14.0), Color(SliceUi.SHADE, 0.9))
			if k > 0.05:
				board.draw_colored_polygon(SliceUi.petal(p, 23.0 * k, 13.0 * k), SliceUi.SAFFRON if ready else Color(SliceUi.LEAF, 0.55))
		y += 58.0
	if any and fight and level.stage != "boss":
		SliceUi.draw_line(board, Vector2(40, y - 6), level.allies.button() + "  Call them in", font_body, 20, SliceUi.IVORY, 5)


## What to do now, under the small map: each with the sign and the colour that
## its marks have in the world and on the map, and how far it is.
const CARD := 680.0 ## how wide the small card at the top is
const GOAL_ROW := 28.0


const GOALS := 380.0 ## no line of the goals is wider than this
const NEWS := 8.0 ## seconds a second goal is shown when it is new; after that it stands on the pause page, and its sign in the world
var _goal_left := false ## the goals stand at the left just now: he, or the thing he must reach, is where they would be
var _goal_k := 1.0 ## they fade while they change sides
var _goal_wait := 0.0
var _goal_rect := Rect2() ## where they were drawn last
var _goal_news := {} ## second goals -> how long each has been on the screen


## Words with buttons in them, in rows no wider than room.
static func rows_of(t: String, f: Font, big: int, room: float) -> PackedStringArray:
	var out := PackedStringArray()
	var row := ""
	for w in t.split(" "):
		var longer := w if row == "" else row + " " + w
		if row != "" and SliceUi.line_width(longer, f, big) > room:
			out.append(row.strip_edges())
			row = w
		else:
			row = longer
	if row.strip_edges() != "" or out.is_empty():
		out.append(row.strip_edges())
	return out


## Where the goals begin: under the small map, or at the left under his companions.
func _goal_top(left: bool) -> float:
	if not left:
		return 26.0 + SliceChart.R * 2.0 + 40.0
	var n: int = level.allies.band.filter(func(a): return a.state != "post").size() if level.allies else 0
	return 84.0 + (n * 58.0 + 34.0 if n > 0 else 0.0)


## The goals never lie over Angada, and not over what he has to reach if it can be helped.
func _seat_goals(real: float) -> void:
	_goal_wait -= real
	var all := board.size
	var wide := GOALS + 90.0
	var tall := maxf(_goal_rect.size.y, 90.0)
	var cost := [0.0, 0.5]
	for i in 2:
		var r := Rect2(0.0 if i == 1 else all.x - wide, _goal_top(i == 1) - 26.0, wide, tall)
		var h := level.hero.global_position
		var foot := _on_screen(h)
		var head := _on_screen(h + Vector3(0, 2.0, 0))
		if r.intersects(Rect2(minf(foot.x, head.x) - 30.0, head.y, absf(foot.x - head.x) + 60.0, maxf(foot.y - head.y, 1.0)).grow(24.0)):
			cost[i] += 10.0
		var goals: Array = level.objectives.list[0].at if not level.objectives.list.is_empty() else []
		if level.guide and level.guide.marks():
			goals = [level.guide.place]
		for p: Vector3 in goals:
			if not level.cam.is_position_behind(p) and r.grow(20.0).has_point(_on_screen(p + Vector3(0, 1.0, 0))):
				cost[i] += 2.0
	var to: bool = cost[1] < cost[0]
	if to != _goal_left and _goal_wait <= 0.0:
		_goal_k = move_toward(_goal_k, 0.0, real * 6.0)
		if _goal_k <= 0.0:
			_goal_left = to
			_goal_wait = 2.0
	else:
		_goal_k = move_toward(_goal_k, 1.0, real * 6.0)
	for o in level.objectives.list:
		_goal_news[o.id + o.goal] = _goal_news.get(o.id + o.goal, 0.0) + real


## Rows at the side where the goals are now; says where the next thing begins.
func _goal_rows(s: Vector2, y: float, rows: PackedStringArray, f: Font, big: int, col: Color, step: float) -> float:
	for row in rows:
		var x := 66.0 if _goal_left else s.x - 66.0 - SliceUi.line_width(row, f, big)
		SliceUi.draw_line(board, Vector2(x, y), row, f, big, col, 5)
		y += step
	return y


func _goal_veil(s: Vector2, y: float, wide: float, tall: float, a: float) -> void:
	var w := wide + 130.0
	SliceUi.veil(board, Rect2(0.0 if _goal_left else s.x - w, y, w, tall), a, not _goal_left, _goal_left)


func _widest(rows: PackedStringArray, f: Font, big: int) -> float:
	var w := 0.0
	for row in rows:
		w = maxf(w, SliceUi.line_width(row, f, big))
	return w


func _draw_task(s: Vector2) -> void:
	var y := _goal_top(_goal_left)
	_goal_rect = Rect2(0.0 if _goal_left else s.x - GOALS - 90.0, y - 26.0, GOALS + 90.0, 0.0)
	if boss_fill >= 0.0 and not boss_goal: # the bar says it
		y = _draw_steps(s, y, _goal_k) # and how he is beaten, if somebody lists it
		_goal_rect.end.y = y
		return
	var clear := 1.0 - story_box.modulate.a if _title_up() else 1.0 # it waits for a large title
	clear *= _goal_k
	if clear < 0.02:
		return
	var edge := 40.0 if _goal_left else s.x - 40.0
	if level.objectives.closing > 0.0: # the one he has just reached: ticked off, then it goes, and only then the next one comes
		var k := 1.0 - level.objectives.closing / SliceObjectives.CLOSES
		var a := clear * clampf((1.0 - k) * 4.0, 0.0, 1.0)
		var rows := rows_of(level.objectives.closed.goal, font_title, 24, GOALS)
		_goal_veil(s, y - 22, _widest(rows, font_title, 24), 44.0 + (rows.size() - 1) * GOAL_ROW, 0.74 * a)
		_tick_sign(board, Vector2(edge, y), 12.0 * (1.0 + 0.6 * maxf(0.0, 1.0 - k * 5.0)), a)
		_goal_rect.end.y = _goal_rows(s, y, rows, font_title, 24, Color(SliceUi.IVORY.lerp(SliceUi.GREEN, 0.45), a), GOAL_ROW)
		return
	var mine := "done:" + level.objectives.busy.id if level.objectives.busy else ""
	var steps_of := 0
	for i in level.objectives.list.size():
		if level.guide and level.objectives.list[i].id == "done:" + level.guide.of:
			steps_of = i
	for i in level.objectives.list.size():
		var o: Dictionary = level.objectives.list[i]
		var a := clear
		if i > 0 and o.id != mine: # only what counts now stays
			a *= clampf(NEWS - _goal_news.get(o.id + o.goal, 0.0), 0.0, 1.0)
		if a < 0.02:
			continue
		var small: bool = o.get("small", false)
		var goal: String = ("Side goal: " + o.goal) if small else o.goal
		var big := 18 if o.look == "side" else 24
		var bits: Array = [] if o.state == "" else [o.state] # how far it is stands at its sign, and only there
		var rows := rows_of(goal, font_title, big, GOALS)
		var under := rows_of("  ·  ".join(bits), font_body, 20, GOALS) if not bits.is_empty() else PackedStringArray()
		var w := _widest(rows, font_title, big)
		_goal_veil(s, y - 22, maxf(w, _widest(under, font_body, 20)), 44.0 + (rows.size() - 1) * GOAL_ROW + under.size() * 28.0, 0.74 * a)
		if i == 0 and level.objectives.fresh > 0.0: # a new one: its colour runs under it
			board.draw_rect(Rect2(66.0 if _goal_left else s.x - 66.0 - w, y + 17 + (rows.size() - 1) * GOAL_ROW, w, 2.5), Color(SliceObjectives.colour(o.look), level.objectives.fresh * a))
		SliceChart.sign_(board, Vector2(edge, y), (11.0 if i == 0 else 9.0) * (1.0 + 0.5 * (level.objectives.fresh if i == 0 else 0.0)), o.look, a)
		y = _goal_rows(s, y, rows, font_title, big, Color(SliceUi.IVORY, a), GOAL_ROW)
		y = _goal_rows(s, y + 2.0, under, font_body, 20, Color(SliceObjectives.colour(o.look).lerp(SliceUi.IVORY, 0.35), a), 28.0)
		y += 18.0
		if i == steps_of:
			y = _draw_steps(s, y, clear)
	_goal_rect.end.y = y


func _draw_front() -> void:
	if level == null or level.mode != "play":
		return
	var s := front.size
	if level.guide and level.guide.asks() and level.hero and not level.hero.dead:
		_draw_ask(level.guide.ask)
	elif _prompt_k > 0.0 and _prompt_was != "" and level.hero and not level.hero.dead:
		var w := SliceUi.line_width(_prompt_was, font_body, 25)
		var y := s.y - (146.0 if s.x > 1400.0 else 170.0) + (1.0 - _prompt_k) * 8.0
		front.draw_style_box(SliceUi.box(Color(SliceUi.SHADE, 0.80 * _prompt_k), 25, Color(SliceUi.GOLD, 0.5 * _prompt_k), 1), Rect2(s.x * 0.5 - w * 0.5 - 28, y - 25, w + 56, 50))
		SliceUi.draw_line(front, Vector2((s.x - w) * 0.5, y), _prompt_was, font_body, 25, Color(SliceUi.IVORY, _prompt_k))
	if boss_fill >= 0.0 and front.z_index == 0:
		_draw_boss(s)


## The button he needs at this moment (guide.gd): large, in a ring. One that must be held says so, beats while he does not
## hold it, and its ring fills while he does.
func _draw_ask(q: Dictionary) -> void:
	var s := front.size
	var c := Vector2(s.x * (0.82 if _in_scene else 0.5), s.y - (240.0 if _in_scene else 152.0)) # in a great moment beside the picture's middle and over the spoken words
	var down: bool = q.down and q.hold
	var beat := 0.0 if down else 0.5 + 0.5 * sin(_t * 6.0)
	var r := 40.0 + 3.0 * beat
	var col: Color = SliceUi.GREEN if down else SliceUi.GOLD
	front.draw_circle(c, r + 5.0, Color(SliceUi.SHADE, 0.85), true, -1.0, true)
	if not down:
		front.draw_arc(c, r + 10.0 + 14.0 * fmod(_t * 1.2, 1.0), 0.0, TAU, 48, Color(col, 0.6 * (1.0 - fmod(_t * 1.2, 1.0))), 3.0, true)
	front.draw_arc(c, r, 0.0, TAU, 48, Color(col, 0.35 if q.k > 0.0 else 0.95), 5.0, true)
	if q.k > 0.0:
		front.draw_arc(c, r, -PI * 0.5, -PI * 0.5 + TAU * float(q.k), 48, col, 8.0, true)
	var key: String = "[%s]" % q.button
	SliceUi.draw_line(front, c - Vector2(SliceUi.line_width(key, font_body, 38) * 0.5, 0), key, font_body, 38, SliceUi.IVORY)
	var said: String = (("Keep holding.  " if down else "HOLD.  ") if q.hold else "") + q.words
	var w := SliceUi.line_width(said, font_body, 29)
	var y := c.y + 80.0
	front.draw_style_box(SliceUi.box(Color(SliceUi.SHADE, 0.85), 25, Color(col, 0.7), 1), Rect2(c.x - w * 0.5 - 28, y - 27, w + 56, 54))
	SliceUi.draw_line(front, Vector2(c.x - w * 0.5, y), said, font_body, 29, SliceUi.IVORY)


## What he has to do now (guide.gd): only the line he is at, with a dot for each of the list: done, now, still to come.
## The whole list stands on the pause page. Says where the next thing begins.
func _draw_steps(s: Vector2, y: float, a: float) -> float:
	var g: SliceGuide = level.guide
	if g == null or not g.lists() or a < 0.02 or g.list.is_empty():
		return y
	var rows := rows_of(g.list[g.line()], font_body, 23, GOALS)
	var wide := _widest(rows, font_body, 23)
	var many: bool = g.list.size() > 1
	_goal_veil(s, y - 20, wide, rows.size() * 32.0 + (28.0 if many else 8.0), 0.8 * a)
	board.draw_rect(Rect2(58.0 if _goal_left else s.x - 74.0 - wide, y - 17, wide + 16, rows.size() * 32.0 + 2.0), Color(SliceUi.GOLD, (0.10 + 0.4 * g.fresh) * a))
	board.draw_circle(Vector2(40.0 if _goal_left else s.x - 40.0, y), 8.0 + 2.0 * sin(_t * 5.0), Color(SliceUi.GOLD, a), true, -1.0, true)
	y = _goal_rows(s, y, rows, font_body, 23, Color(SliceUi.GOLD.lerp(SliceUi.IVORY, 0.35), a), 32.0)
	if many:
		for i in g.list.size():
			var c := Vector2(74.0 + i * 20.0 if _goal_left else s.x - 74.0 - (g.list.size() - 1 - i) * 20.0, y - 1.0)
			if i < g.at_step:
				board.draw_circle(c, 4.5, Color(SliceUi.GREEN, a), true, -1.0, true)
			elif i == g.line():
				board.draw_circle(c, 5.5, Color(SliceUi.GOLD, a), true, -1.0, true)
			else:
				board.draw_arc(c, 4.5, 0.0, TAU, 20, Color(SliceUi.IVORY, 0.55 * a), 1.8, true)
		y += 22.0
	return y + 14.0


func _draw_boss(s: Vector2) -> void:
	const BW := 720.0
	var x := (s.x - BW) * 0.5
	var nw := font_title.get_string_size(boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
	SliceUi.veil(front, Rect2(x - 60, 18, BW + 120, 74), 0.6)
	SliceUi.draw_line(front, Vector2((s.x - nw) * 0.5, 41), boss_name, font_title, 30, SliceUi.IVORY)
	var r := Rect2(x, 64, BW, 14)
	front.draw_style_box(SliceUi.box(Color(0.03, 0.06, 0.06, 0.95), 8, Color(SliceUi.LEAF, 0.8), 1), r.grow(2))
	if boss_ghost > 0.01:
		front.draw_style_box(SliceUi.box(Color(1.0, 0.86, 0.7), 7), Rect2(r.position, Vector2(BW * boss_ghost, 14)))
	if boss_fill > 0.01:
		front.draw_style_box(SliceUi.box(Color("ff4a1c") if boss_enraged else SliceUi.EVIL, 7), Rect2(r.position, Vector2(BW * boss_fill, 14)))
	for i in boss_marks:
		var c := Vector2(x + BW * i, 71)
		front.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -11), c + Vector2(6, 0), c + Vector2(0, 11), c + Vector2(-6, 0)]), SliceUi.LEAF)


# ------------------------------------------------------------------ somebody speaks
var say_box: VBoxContainer
var _say_who: Label
var _say_what: Label
var _say_t := 0.0
var _say_by: Node3D
var _hold := 0.0
var _hold_at := -10 ## the frame in which somebody last filled the circle
var _eye := 0.0 ## the eye at the foot of the screen fades in when he sneaks


## Somebody speaks. `by` is his body, where the name alone does not lead to him.
func say(who: String, what: String, secs := 6.0, by: Node3D = null) -> void:
	if not _in_scene:
		if _title_up():
			_say_next = [who, what, secs, by]
			return
		_clear_note()
		_clear_toast()
	if say_box == null:
		say_box = VBoxContainer.new()
		say_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		say_box.add_theme_constant_override("separation", -2)
		say_box.draw.connect(func():
			var wide: float = say_box.size.x
			if not _in_scene: # no wider than the words
				wide = minf(wide, maxf(_words_wide(_say_who), _words_wide(_say_what)))
			if _in_scene: # they stand on the black bar
				return
			if say_box.size.y > 260.0: # in the frame in which new words come it is still as tall as the screen; it is drawn again once it has its size
				return
			SliceUi.veil(say_box, Rect2(Vector2((say_box.size.x - wide) * 0.5 - 60, -8), Vector2(wide + 120, say_box.size.y + 16)), 0.5 if _in_scene else 0.7))
		root.add_child(say_box)
		_say_who = SliceUi.label(say_box, "", font_title, 22, SliceUi.GOLD)
		_say_what = SliceUi.label(say_box, "", font_body, 26, SliceUi.IVORY)
		for l in [_say_who, _say_what]:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_seat_words()
	var folk: Variant = SliceStory.read("people").get(who) # a level names him by his key; the player reads his name
	_say_who.text = folk.name if folk is Dictionary else who
	_say_what.text = what
	_say_t = secs
	_say_by = by if by else _voice(who, _say_who.text)
	say_box.queue_redraw()


func _words_wide(l: Label) -> float:
	return l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x


## The body that belongs to a voice, null if nobody in sight of the story has it.
func _voice(who: String, named: String) -> Node3D:
	for a in level.allies.band:
		if a.title == named or a.who == who:
			return a
	if level.story:
		return level.story.fig_of(who if SliceStory.read("people").has(who) else level.story.known_as(named))
	return null


## Who is speaking: a small golden petal over his head, or, when he is not in the
## picture, his name at its edge with the way to him.
func _draw_voice() -> void:
	if _in_scene or _say_t <= 0.0 or not is_instance_valid(_say_by) or _say_by == level.hero or not _say_by.is_visible_in_tree():
		return
	var col := Color(SliceUi.GOLD, clampf(_say_t * 1.5, 0.0, 1.0))
	var tall: float = _say_by.tall() if _say_by.has_method("tall") else 1.9
	var head: Vector3 = _say_by.global_position + Vector3(0, tall + 0.35, 0)
	var behind := level.cam.is_position_behind(head)
	var s := _on_screen(head)
	var all := draw_layer.size
	var room := Rect2(Vector2(60, 90), all - Vector2(120, 260))
	if not behind and room.has_point(s):
		s.y += sin(_t * 4.0) * 3.0
		var tip := PackedVector2Array([s, s + Vector2(-9, -11), s + Vector2(-13, -24), s + Vector2(0, -19), s + Vector2(13, -24), s + Vector2(9, -11)])
		var back := PackedVector2Array()
		for q in tip:
			back.append(s + Vector2(0, -14) + (q - s - Vector2(0, -14)) * 1.35)
		draw_layer.draw_colored_polygon(back, Color(SliceUi.SHADE, col.a * 0.9))
		draw_layer.draw_colored_polygon(tip, col)
		return
	if behind:
		s = all - s
	var c := room.get_center()
	var v := s - c
	if behind: # he is behind the eye: show it at the foot, left or right
		v.y = absf(v.y)
	v *= minf(room.size.x * 0.5 / maxf(absf(v.x), 0.01), room.size.y * 0.5 / maxf(absf(v.y), 0.01))
	s = c + v
	if s.x > all.x - 440.0 and s.y < 400.0: # the small map and the goals are there
		s.y = 400.0
	SliceChart._arrow(draw_layer, s, v.normalized(), 13.0, col)
	var name_ := _say_who.text
	var w := font_body.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	SliceUi.draw_line(draw_layer, Vector2(clampf(s.x - w * 0.5, 30, all.x - w - 30), s.y - 28), name_, font_body, 20, col, 7)


func speaking() -> bool:
	return say_box != null and say_box.visible and _say_t > 0.0


## How far a held button has got, 0 to 1.
func hold(k: float) -> void:
	_hold = k
	_hold_at = Engine.get_process_frames()


## How full the circle round him is. Whoever fills it says so every frame; when
## nobody does (it is done, he let go, he was hit, the scene changed) it is
## gone, so no piece of work can leave it standing on him.
func held() -> float:
	return _hold if Engine.get_process_frames() - _hold_at <= 2 else 0.0


# ------------------------------------------------------------------ signs in the world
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
		if not is_instance_valid(d) or d.dead or d.seized or d.group == "boss" or not d.visible or d.state == "dormant" or d.look.has("friend"):
			continue
		var hunts: bool = not d.unaware()
		if d.position.distance_to(h.position) > 34.0:
			continue
		hunted = hunted or hunts and d.lost < 1.4
		sought = sought or d.state == "search" or hunts
		if d.unaware():
			most = maxf(most, d.aware if d.state != "search" or d.noticing else 0.0)
		var fresh: bool = hunts and d.grave and d.st_t < 1.2 and d.state == "chase"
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
		var seen := _on_screen(d.global_position + Vector3(0, 1.0, 0))
		var gone := level.cam.is_position_behind(d.global_position)
		# whoever is in the picture has his own sign; one outside it is pointed at, well clear of Angada's body
		if d.noticing or fresh and (gone or not Rect2(Vector2.ZERO, draw_layer.size).has_point(seen)):
			var to := (seen - me) * (-1.0 if gone else 1.0)
			var wide_ := maxf(120.0, _on_screen(h.global_position).distance_to(_on_screen(h.global_position + Vector3(0, 2.0, 0))) * 1.3)
			var way := to.normalized()
			SliceChart._arrow(draw_layer, me + way * wide_, way, 11.0 + 5.0 * d.aware, col)
	var show: bool = h.takedown.is_empty() and h.crouching or most > 0.05 or sought
	show = show and level.quarry() == null # he hunts now, he does not hide
	if hunted: # the fight says it itself, and a lesson about it stands there alone
		show = false
		_eye = 0.0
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
		if most > 0.05 and not h.hidden():
			col = Color(1.0, 0.6, 0.1)
			open = maxf(open, 0.6 + most * 0.4)
			word = "Noticed" if most >= SliceSenses.SUSPECT else word
		elif sought:
			word = word if h.hidden() else "They are searching"
		col.a = _eye
		var c := Vector2(draw_layer.size.x * 0.5, draw_layer.size.y - 52.0)
		var wide := font_body.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x
		if level.gifts.now() != "": # never over the sign of the god's gift
			c.x = maxf(c.x, maxf(616.0, 184.0 + _petals_of(h) * 34.0 + 34.0) + 110.0 + wide * 0.5)
		draw_layer.draw_style_box(SliceUi.box(Color(SliceUi.SHADE, 0.72 * _eye), 19), Rect2(c.x - wide * 0.5 - 44.0, c.y - 19.0, wide + 76.0, 38.0))
		_draw_eye(c + Vector2(-wide * 0.5 - 16.0, 0), open, col)
		draw_layer.draw_string(font_body, c + Vector2(-wide * 0.5 + 16.0, 8.0), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, col)
	if h._shade > 0.0 and h.takedown.is_empty(): # over his head: an eye that is shut
		var top := _on_screen(h.global_position + Vector3(0, 1.75, 0))
		draw_layer.draw_circle(top, 17.0, Color(SliceUi.SHADE, 0.75 * h._shade), true, -1.0, true)
		draw_layer.draw_arc(top, 17.0, 0, TAU, 32, Color(0.55, 0.95, 0.5, 0.8 * h._shade), 1.6, true)
		draw_layer.draw_set_transform(top - Vector2(0, 3), 0.0, Vector2.ONE * 0.6)
		_draw_eye(Vector2.ZERO, 0.0, Color(0.7, 1.0, 0.6, h._shade))
		draw_layer.draw_set_transform(Vector2.ZERO)
	var full := held()
	if full > 0.0:
		draw_layer.draw_arc(me, 34.0, 0, TAU, 32, Color(0, 0, 0, 0.55), 9.0, true)
		draw_layer.draw_arc(me, 34.0, -PI / 2, -PI / 2 + TAU * minf(full, 1.0), 32, Color(1.0, 0.8, 0.4), 6.0, true)


## Where to go. All of it is read from objectives.gd ("marks"), as the maps read it: the sign of the main goal, golden and the same
## everywhere, floating over the top of what it means; of side goals a small violet one. Out of sight it waits at the edge of
## the screen with an arrow that points the way he can walk. When the goal moves on, its sign glides over to the next.
func _draw_goals() -> void:
	if not board.visible: # a great moment has the picture to itself
		return
	if tops == null:
		tops = SliceTops.new(level)
	var ob: SliceObjectives = level.objectives
	var real := get_process_delta_time() / maxf(Engine.time_scale, 0.1)
	if ob.closing > 0.0: # reached: a ring runs out from where its sign was
		var k := 1.0 - ob.closing / SliceObjectives.CLOSES
		if _sign_at != Vector2.INF and k < 0.5:
			draw_layer.draw_arc(_sign_at, 14.0 + 70.0 * k, 0.0, TAU, 48, Color(SliceUi.GREEN, 1.0 - k * 2.0), 4.0, true)
			_tick_sign(draw_layer, _sign_at, 13.0, 1.0 - k * 2.0)
	for i in range(ob.list.size() - 1, -1, -1):
		var o: Dictionary = ob.list[i]
		var main: bool = o.look == "goal"
		if main and ob.closing > 0.0:
			continue
		for k in o.marks.size():
			var q: Dictionary = o.marks[k]
			var top: Vector3 = tops.over(q.at, "%s %d" % [o.id, k], get_process_delta_time()) if point_at == Vector3.INF else q.at
			_goal_mark(q, top, o.look, (13.0 if main else 8.0) * (1.0 if k == 0 else 0.65), ob.fresh if main else 0.0, k == 0, o.get("quiet", false), real)


var _sign_at := Vector2.INF ## where the main goal's sign was drawn last,
var _sign_of := Vector3.INF ## for which place,
var _sign_from := Vector2.INF ## and where from it is gliding
var _sign_k := 1.0


## q: a mark of objectives.gd. top: the highest point of it, over which the sign floats. first: the one of its goal that counts; only
## that one has an arrow at the edge, its metres and how much higher or lower it is. quiet: shown only while it is out of the picture.
func _goal_mark(q: Dictionary, top: Vector3, look: String, r: float, fresh: float, first: bool, quiet: bool, real: float) -> void:
	var at: Vector3 = q.at
	var col := SliceObjectives.colour(look)
	r *= 1.0 + 0.35 * fresh * absf(sin(_t * 5.0))
	var s := _on_screen(top) - Vector2(0, r + 20.0 + 3.0 * sin(_t * 2.6))
	var foot := _on_screen(at)
	var behind: bool = level.cam.is_position_behind(at)
	# clear of the small map and the list on the right
	var room := Rect2(Vector2(70, 100), draw_layer.size - Vector2(350, 330))
	var wide := Rect2(Vector2(20, 60), draw_layer.size - Vector2(40, 260))
	var list := Rect2(draw_layer.size.x - 420, 0, 420, 400)
	var left := Rect2(0, 0, GOALS + 90.0, 330) if _goal_left else Rect2() # the goals stand there: only that corner is taken, not the whole side
	var words := Rect2()
	if say_box and not _in_scene and _say_t > 0.0: # not over somebody's words
		words = say_box.get_rect().grow_individual(30, 60, 30, r + 34.0)
		if not behind and words.has_point(s):
			s.y = words.end.y
	var seen := func(p: Vector2) -> bool: return not left.has_point(p) and (room.has_point(p) or wide.has_point(p) and not list.has_point(p))
	var away: bool = behind or not seen.call(s)
	if away and not behind and seen.call(foot) and s.y < foot.y: # so tall that its top is out of the picture
		s = Vector2(clampf(s.x, wide.position.x, list.position.x - 20.0 if foot.x < list.position.x else wide.end.x), wide.position.y + 24.0)
		away = not seen.call(s)
	if away and not first or quiet and not away:
		return
	var d := Vector2.ZERO
	if away:
		if is_instance_valid(say_box) and say_box.is_visible_in_tree() and say_box.modulate.a > 0.1: # above the words being spoken
			room.size.y = minf(room.size.y, draw_layer.size.y * 0.6 - room.position.y)
		var c := room.get_center()
		d = chart.to_screen(q.dir.x, q.dir.z).normalized() # the very direction the small map shows
		if d == Vector2.ZERO:
			d = Vector2.UP
		s = c + d * minf(room.size.x * 0.5 / maxf(absf(d.x), 0.01), room.size.y * 0.5 / maxf(absf(d.y), 0.01))
		if words.has_point(s):
			s.y = words.end.y + 8.0
		if left.has_point(s):
			s.y = left.end.y + r
	if look == "goal" and first:
		if _sign_of == Vector3.INF or _sign_of.distance_to(at) > 3.0: # another place: it glides there, so that the eye can follow
			_sign_from = _sign_at if _sign_of != Vector3.INF else Vector2.INF
			_sign_k = 0.0 if _sign_from != Vector2.INF else 1.0
		_sign_of = at
		_sign_k = minf(1.0, _sign_k + real / 0.7)
		if _sign_k < 1.0:
			s = _sign_from.lerp(s, smoothstep(0.0, 1.0, _sign_k))
		_sign_at = s
	if away:
		SliceChart._arrow(draw_layer, s + d * (r + 17.0), d, 10.0 if look == "goal" else 7.0, col)
	elif first: # a small tip under it says: this one, below me
		var tip := s + Vector2(0, r + 13.0)
		for p in [[8.5, Color(0.02, 0.06, 0.06, 0.9)], [5.0, col]]:
			var n: float = p[0]
			draw_layer.draw_colored_polygon(PackedVector2Array([tip + Vector2(-n * 1.25, -n * 0.6), tip + Vector2(n * 1.25, -n * 0.6), tip + Vector2(0, n * 0.8)]), p[1])
	SliceChart.sign_(draw_layer, s, r, look)
	if first and q.dist > 6.0:
		var t := "%d m" % roundi(q.dist)
		var w := font_body.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		var p := s + Vector2(-w * 0.5, r + 17.0 if away and d.y < 0.5 or away and absf(d.x) > 0.7 else -r - 17.0)
		SliceUi.draw_line(draw_layer, p, t, font_body, 20, SliceUi.IVORY, 7)
		if absf(q.up) > 3.0: # it is higher up, or lower down, than he stands
			var c := p + Vector2(w + 13.0, 0)
			var way := Vector2(0, -1.0 if q.up > 0.0 else 1.0)
			for n: Array in [[9.0, Color(0.02, 0.06, 0.06, 0.9)], [6.0, SliceUi.IVORY]]:
				draw_layer.draw_colored_polygon(PackedVector2Array([c + way * n[0], c + Vector2(n[0], 0) - way * n[0] * 0.7, c - Vector2(n[0], 0) - way * n[0] * 0.7]), n[1])


## Done: a green tick where the goal's sign stood.
func _tick_sign(ci: CanvasItem, c: Vector2, r: float, a: float) -> void:
	var pts := PackedVector2Array([c + Vector2(-0.8, 0.0) * r, c + Vector2(-0.2, 0.65) * r, c + Vector2(0.95, -0.7) * r])
	ci.draw_polyline(pts, Color(0.02, 0.06, 0.06, 0.9 * a), r * 0.62, true)
	ci.draw_polyline(pts, Color(SliceUi.GREEN, a), r * 0.34, true)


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
	if not Geometry2D.triangulate_polygon(part).is_empty(): # a sliver cannot be drawn
		draw_layer.draw_colored_polygon(part, col)
	body.append(body[0])
	draw_layer.draw_polyline(body, col, 2.0, true)


func _draw_world_ui() -> void:
	if level == null or level.cam == null or level.mode != "play":
		return
	_draw_goals()
	var g: SliceGuide = level.guide
	if g and g.marks() and g.words != "" and not g.stands() and board.visible and not level.cam.is_position_behind(g.place):
		var p := _on_screen(g.place + Vector3(0, 0.1, 0)) + Vector2(-SliceUi.line_width(g.words, font_body, 24) * 0.5, 34)
		SliceUi.draw_line(draw_layer, p, g.words, font_body, 24, SliceUi.IVORY, 7)
	_draw_stealth()
	_draw_voice()
	for a in level.allies.band: # the one who needs a hand can be found in the crowd
		if a.state == "down" and not level.cam.is_position_behind(a.position):
			_mark(_on_screen(a.position + Vector3(0, 1.9, 0)), "!", SliceUi.GREEN, 1.0)
	var now := Time.get_ticks_msec() / 1000.0
	for m in level.missions:
		if m is SliceDefend and m.on() and not m.done or m is SliceEscort and m.on() and m.ward.hp < m.ward.max_hp:
			_ward_bar(m.ward, now)
	for d in level.demons:
		if not is_instance_valid(d) or d.dead or d.kind == "brute" or d.state == "dormant" or not d.visible:
			continue
		if d.hp >= d.max_hp and now - d.last_hit > 3.0:
			continue
		var p: Vector3 = d.global_position + Vector3(0, d.tall() + 0.45, 0)
		if level.cam.is_position_behind(p):
			continue
		var s := _on_screen(p)
		const W := 72.0
		draw_layer.draw_style_box(SliceUi.box(Color(SliceUi.SHADE, 0.9), 5), Rect2(s.x - W / 2 - 2, s.y - 2, W + 4, 11))
		var f := clampf(d.hp / d.max_hp, 0, 1)
		if f > 0.03:
			draw_layer.draw_style_box(SliceUi.box(SliceUi.EVIL if d.kind != "spy" else Color("a35bd6"), 4), Rect2(s.x - W / 2, s.y, W * f, 7))
