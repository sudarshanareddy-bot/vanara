extends CanvasLayer
## Cutscenes: illustrated panels with narration, as the design doc plans
## (cheap to make, easy to redraw later). Each panel lists its cast and
## a backdrop; the words come from data/cutscenes.json. A panel can also show
## a finished picture: put a PNG in art/ and name it in the panel's "image".

var scene := {}
var i := 0
var t := 0.0
var done_cb: Callable
var canvas: Control
const INK := Color("2b1d14")


func play(data: Dictionary, then: Callable) -> void:
	scene = data
	done_cb = then
	layer = 20
	canvas = Control.new()
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.draw.connect(_draw_panel)
	add_child(canvas)


func _process(dt: float) -> void:
	t += dt
	canvas.queue_redraw()


func _unhandled_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("use") or ev.is_action_pressed("jump") or ev.is_action_pressed("attack") or (ev is InputEventKey and ev.pressed and ev.keycode == KEY_ENTER):
		get_viewport().set_input_as_handled()
		var panels: Array = scene.get("panels", [])
		var txt := str(panels[i].get("text", "")) if i < panels.size() else ""
		if t * 50.0 < txt.length():
			t = 999.0
			return
		i += 1
		t = 0.0
		Sfx.play("talk")
		if i >= panels.size():
			_finish()
	elif ev.is_action_pressed("pause"):
		_finish()


func _finish() -> void:
	set_process(false)
	set_process_unhandled_input(false)
	if done_cb.is_valid():
		done_cb.call()


var _figs := {}


func _figure(id: String, st: Dictionary) -> Figure3D:
	if not _figs.has(id):
		var f := Figure3D.new(st, str(st.get("body", "")), 4.0)
		add_child(f)
		_figs[id] = f
	return _figs[id]


func _draw_panel() -> void:
	var s := canvas.size
	var panels: Array = scene.get("panels", [])
	if i >= panels.size():
		return
	var pnl: Dictionary = panels[i]
	canvas.draw_rect(Rect2(Vector2.ZERO, s), Color("2b1d14"))
	var frame := Rect2(80, 60, s.x - 160, s.y - 300)
	var sky := Color(str(pnl.get("sky", "f6d28a")))
	canvas.draw_rect(frame, sky)
	var img := str(pnl.get("image", ""))
	var tex := Look.tex(img) if img != "" else null
	if tex:
		canvas.draw_texture_rect(tex, frame, false)
	else:
		var ground := Color(str(pnl.get("ground", "a9d133")))
		canvas.draw_rect(Rect2(frame.position + Vector2(0, frame.size.y * 0.62), Vector2(frame.size.x, frame.size.y * 0.38)), ground)
		var bd := str(pnl.get("backdrop", ""))
		var base_y := frame.position.y + frame.size.y * 0.78
		match bd:
			"forest":
				for k in 7:
					Look.tree(canvas, Vector2(frame.position.x + 60 + k * frame.size.x / 7.0, base_y - 40), ["banyan", "sal", "neem", "mango"][k % 4], 1.6, sin(Game.clock + k))
			"sea":
				canvas.draw_rect(Rect2(frame.position + Vector2(0, frame.size.y * 0.55), Vector2(frame.size.x, frame.size.y * 0.45)), Color("55bde6"))
			"palace", "lanka":
				Look.prop(canvas, Vector2(frame.position.x + frame.size.x * 0.75, base_y - 30), "palace", 1.4)
			"temple":
				Look.prop(canvas, Vector2(frame.position.x + frame.size.x * 0.78, base_y - 20), "temple", 1.1)
			"fire":
				for k in 12:
					Look.prop(canvas, Vector2(frame.position.x + 40 + k * frame.size.x / 12.0, base_y - 60 - (k % 3) * 20), "fire", 2.5)
			"sky":
				canvas.draw_rect(frame, Color("8fd3ff"))
		var cast: Array = pnl.get("cast", [])
		for k in cast.size():
			var id := str(cast[k])
			var x := frame.position.x + frame.size.x * (k + 1) / (cast.size() + 1.0)
			var st := Game.char_style(id)
			var sc := 2.4 * (1.0 / maxf(1.0, float(st.get("scale", 1.0)) * 0.7))
			var feet := Vector2(x, base_y + 40)
			var pose := {"face": Vector2(1 if k < cast.size() / 2.0 else -1, 0.5), "moving": false}
			canvas.draw_set_transform(Vector2.ZERO)
			if Look.tex("char_" + id) != null:
				pose.scale = sc
				if str(st.get("body", "")) != "":
					Look.animal(canvas, feet, id, st, pose)
				else:
					Look.stick(canvas, feet, st, pose)
			else:
				var f := _figure(id, st)
				f.pose_to(pose)
				f.draw_on(canvas, feet, false, sc * 0.85)
	canvas.draw_rect(frame, INK, false, 6.0)
	var font := ThemeDB.fallback_font
	canvas.draw_string(font, Vector2(90, 46), str(scene.get("title", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("ffd98a"))
	var txt := str(pnl.get("text", ""))
	canvas.draw_multiline_string(font, Vector2(100, s.y - 200), txt.substr(0, int(t * 50.0)), HORIZONTAL_ALIGNMENT_LEFT, s.x - 200, 30, -1, Color("fffdf4"))
	canvas.draw_string(font, Vector2(s.x - 420, s.y - 30), "E / Space: next   Esc: skip   (%d/%d)" % [i + 1, panels.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("c8b8a0"))
