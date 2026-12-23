class_name SliceEditor
extends Node
## The level editor's window on the land: its camera, what is under the
## pointer, choosing, placing and dragging. The buttons and pages round it are
## in panel.gd, the kinds of things in things.gd, undo and files in desk.gd.
## The land it shows is the game's own (SliceLevel), built as a draft: without
## the wild jungle, so that a change shows within a moment.

const PICK := 24.0 ## how near the pointer must be, in dots
const PITCH := 58.0
const WAIT := 0.45 ## seconds of rest before the land is built again

var main: Node
var d := {} ## the level's file, being changed
var things: Array = []
var chosen: SliceThings.Thing
var under: SliceThings.Thing ## the pointer is over it
var tool := "" ## what the next click places; "" to choose
var grown := false ## the whole jungle is shown
var lv: SliceLevel
var cam: Camera3D
var board: Control
var panel: SliceEditorPanel
var focus := Vector2.ZERO
var far := 34.0
var _want_far := 34.0
var _dirty := -1.0 ## seconds until the change is remembered
var _rebuild := false
var _drag := false
var _pan := false
var _grab := Vector2.ZERO
var _grab_y := 0.0 ## it is dragged at this height, so that no hill makes it jump
var _down_at := Vector2.ZERO
var _chain := false ## a path is being drawn on


func _ready() -> void:
	main = get_parent()
	main.hud.set_play_visible(false)
	main.hud.process_mode = Node.PROCESS_MODE_DISABLED
	main.hud.hide()
	lv = main.level
	lv.process_mode = Node.PROCESS_MODE_DISABLED
	lv.mode = "edit"
	d = SliceDesk.now()
	focus = Vector2(SliceDesk.view[0], SliceDesk.view[1])
	far = SliceDesk.view[2]
	_want_far = far
	cam = Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.5
	cam.far = 500.0
	add_child(cam)
	var paper := CanvasLayer.new()
	paper.layer = 5
	add_child(paper)
	board = Control.new()
	board.set_anchors_preset(Control.PRESET_FULL_RECT)
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.draw.connect(_draw)
	paper.add_child(board)
	panel = SliceEditorPanel.new()
	panel.ed = self
	paper.add_child(panel)
	_settle()
	refresh(SliceDesk.chosen)
	Input.set_custom_mouse_cursor(null)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if SliceDesk.news != "":
		panel.say(SliceDesk.news)
		SliceDesk.news = ""


## The new land is there: look at it with this camera, and far.
func _settle() -> void:
	cam.make_current()
	lv.env.fog_enabled = false
	lv.env.volumetric_fog_enabled = false
	for m in lv.get_children():
		if m is GeometryInstance3D:
			m.visibility_range_end = 0.0
	RenderingServer.global_shader_parameter_set("hero_chest", Vector3(0, -1000, 0))
	(lv.get_node("Sun") as DirectionalLight3D).directional_shadow_max_distance = 130.0


# ------------------------------------------------------------------ changes
## Something was changed. It is remembered, and built, once the hand rests.
func touched(builds := true) -> void:
	_rebuild = _rebuild or builds
	_dirty = WAIT
	board.queue_redraw()


## Remembers a change at once, and shows the things as they are now.
func done(key := "", builds := true) -> void:
	if builds:
		_rebuild = true
		_dirty = WAIT
	SliceDesk.remember(d)
	refresh(key)


func refresh(key := "") -> void:
	things = SliceThings.things(d)
	chosen = null
	under = null
	for t in things:
		if t.key == key:
			chosen = t
	panel.show_thing()
	panel.show_state()
	board.queue_redraw()


func choose(t: SliceThings.Thing) -> void:
	chosen = t
	panel.show_thing()
	board.queue_redraw()


func undo(back := true) -> void:
	_flush()
	if not (SliceDesk.undo() if back else SliceDesk.redo()):
		panel.say("Nothing to undo" if back else "Nothing to do again")
		return
	d = SliceDesk.now()
	refresh(chosen.key if chosen else "")
	_rebuild = true
	_dirty = WAIT


func _flush() -> void:
	if _dirty >= 0.0:
		SliceDesk.remember(d)


## Builds the land from the file as it is now.
func build() -> void:
	_rebuild = false
	var was := lv
	var fresh := SliceLevel.new()
	fresh.plan = SlicePlan.new()
	fresh.plan.take(d.duplicate(true))
	fresh.plan.id = SliceDesk.id
	fresh.draft = not grown
	fresh.process_mode = Node.PROCESS_MODE_DISABLED
	fresh.mode = "edit"
	main.add_child(fresh)
	main.move_child(fresh, was.get_index())
	fresh.hud = main.hud
	main.level = fresh
	main.hud.level = fresh
	lv = fresh
	was.hide()
	was.queue_free()
	_settle()
	board.queue_redraw()


func _process(dt: float) -> void:
	var busy := panel.typing()
	if not busy:
		var go := Vector2.ZERO # up the screen is +x +z
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): go.y += 1
		if (Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) and not Input.is_key_pressed(KEY_CTRL): go.y -= 1
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): go.x -= 1
		if (Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) and not Input.is_key_pressed(KEY_CTRL): go.x += 1
		if go != Vector2.ZERO:
			focus += _across(go.normalized()) * far * dt * 0.9
	far = lerpf(far, _want_far, clampf(dt * 10.0, 0, 1))
	focus = focus.clamp(lv.plan.middle - lv.plan.half, lv.plan.middle + lv.plan.half)
	_look()
	if _dirty >= 0.0 and not _drag and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_dirty -= dt
		if _dirty < 0.0:
			SliceDesk.remember(d)
			panel.show_state()
			if _rebuild:
				build()
	board.queue_redraw()


## Right and up on the screen, as x and z in the land.
func _across(v: Vector2) -> Vector2:
	return (Vector2(-1, 1) * v.x + Vector2(1, 1) * v.y) * 0.7071


func _look() -> void:
	var p := deg_to_rad(lerpf(PITCH, 78.0, clampf((far - 40.0) / 80.0, 0, 1)))
	var at := Vector3(focus.x, lv.world.height(focus.x, focus.y), focus.y)
	at.y = clampf(at.y, 0.0, 3.0)
	cam.position = at + Vector3(-0.7071 * cos(p), sin(p), -0.7071 * cos(p)) * far
	cam.look_at(at)
	lv.hero.position = at - Vector3(0, 40, 0)


## The place in the land under this point of the screen.
func land_under(p: Vector2) -> Vector2:
	var from := cam.project_ray_origin(p)
	var dir := cam.project_ray_normal(p)
	var t := 0.0
	var step := 1.0
	for i in 600:
		var q := from + dir * t
		if q.y < maxf(lv.world.height(q.x, q.z), SliceWorld.WATER) or q.y < -6.0:
			if step < 0.05:
				break
			t -= step
			step *= 0.25
		t += step
	var hit := from + dir * t
	return Vector2(hit.x, hit.z)


## The place under this point of the screen if the land were flat there.
func _level_with(p: Vector2) -> Vector2:
	var from := cam.project_ray_origin(p)
	var dir := cam.project_ray_normal(p)
	var hit := from + dir * ((_grab_y - from.y) / dir.y)
	return Vector2(hit.x, hit.z)


func _on_board(p: Vector2, up := 0.4) -> Vector2:
	return cam.unproject_position(Vector3(p.x, lv.world.height(p.x, p.y) + up, p.y))


func _seen(p: Vector2) -> bool:
	return not cam.is_position_behind(Vector3(p.x, lv.world.height(p.x, p.y), p.y))


func thing_at(p: Vector2) -> SliceThings.Thing:
	var best: SliceThings.Thing = null
	var least := PICK
	for t: SliceThings.Thing in things:
		if not _shown(t) or not _seen(t.at()):
			continue
		var gap := _on_board(t.at()).distance_to(p) - (5.0 if not t.small else 0.0) - (6.0 if t == chosen else 0.0)
		if gap < least:
			least = gap
			best = t
	return best


## Points of something else are shown only while that is being worked on.
func _shown(t: SliceThings.Thing) -> bool:
	if not t.small or t.owner == "" or chosen == null:
		return not t.small or t.owner == ""
	return chosen.key.begins_with(t.owner) or t.owner.begins_with(chosen.key) or t.owner.begins_with(chosen.key.get_slice("/", 0) + "/" + chosen.key.get_slice("/", 1) + "/")


# ------------------------------------------------------------------ mouse and keys
func _unhandled_input(ev: InputEvent) -> void:
	if panel.page != "":
		if ev is InputEventKey and ev.pressed and ev.keycode == KEY_ESCAPE:
			panel.close_page()
		return
	if ev is InputEventMouseButton:
		_button(ev)
	elif ev is InputEventMouseMotion:
		if _pan:
			focus -= _across(Vector2(ev.relative.x, -ev.relative.y / sin(deg_to_rad(PITCH)))) * far * 0.00082
		elif _drag and chosen:
			if ev.position.distance_to(_down_at) > 5.0 or _dirty >= 0.0:
				var to := _level_with(ev.position) + _grab
				if ev.shift_pressed:
					to = to.round()
				chosen.move(to)
				touched(chosen.builds)
				panel.show_place()
		else:
			under = thing_at(ev.position) if tool == "" else null
	elif ev is InputEventKey and ev.pressed and not panel.typing():
		_key(ev)


func _button(ev: InputEventMouseButton) -> void:
	match ev.button_index:
		MOUSE_BUTTON_WHEEL_UP: _want_far = maxf(_want_far * 0.88, 10.0)
		MOUSE_BUTTON_WHEEL_DOWN: _want_far = minf(_want_far * 1.14, 170.0)
		MOUSE_BUTTON_MIDDLE: _pan = ev.pressed
		MOUSE_BUTTON_RIGHT:
			_pan = ev.pressed
			if ev.pressed:
				_down_at = ev.position
			elif ev.position.distance_to(_down_at) < 5.0: # a click, not a pull: let go of the tool
				take("")
		MOUSE_BUTTON_LEFT:
			if not ev.pressed:
				_drag = false
				return
			panel.let_go()
			if tool != "":
				place(land_under(ev.position), ev.shift_pressed)
				return
			var t := thing_at(ev.position)
			choose(t)
			if t:
				_drag = true
				_down_at = ev.position
				_grab_y = lv.world.height(t.at().x, t.at().y)
				_grab = t.at() - _level_with(ev.position)


func take(what: String) -> void:
	_end_path()
	tool = what
	under = null
	panel.show_tools()


## Puts the tool's thing down here. A path goes on from click to click; with
## Shift the same thing can be placed again and again.
func place(at: Vector2, again := false) -> void:
	if lv.world.rim(at.x, at.y) > 0.0 and tool != "hill":
		panel.say("That is outside the land. Its size can be changed under Level")
		return
	_flush()
	if tool == "path":
		for q: Array in d.trail: # a path that ends near another joins it
			for e in [0, 2]:
				if Vector2(q[e], q[e + 1]).distance_to(at) < 2.0 and not (_chain and is_same(q, d.trail.back())):
					at = Vector2(q[e], q[e + 1])
		if _chain:
			var s: Array = d.trail.back()
			s[2] = snappedf(at.x, 0.1)
			s[3] = snappedf(at.y, 0.1)
			done("trail/%d/1" % (d.trail.size() - 1))
		d.trail.append([snappedf(at.x, 0.1), snappedf(at.y, 0.1), snappedf(at.x, 0.1), snappedf(at.y, 0.1), 3.8])
		_chain = true
		return
	var got := SliceThings.add(d, tool, at, chosen.key if chosen else "")
	var easy := tool.get_slice(":", 0) in ["tree", "palm", "hide", "animal", "foe", "stake", "burning", "fallen"]
	if not again and not easy: # such things are placed many at a time
		take("")
	done(got)


## A path that was only begun is taken away again.
func _end_path() -> void:
	if _chain:
		_chain = false
		var s: Array = d.trail.back()
		if Vector2(s[0] - s[2], s[1] - s[3]).length() < 0.4:
			d.trail.pop_back()
		done("")


func _key(ev: InputEventKey) -> void:
	if ev.ctrl_pressed or ev.meta_pressed:
		match ev.keycode:
			KEY_Z: undo(not ev.shift_pressed)
			KEY_Y: undo(false)
			KEY_S: save()
			KEY_D: twice()
		return
	match ev.keycode:
		KEY_ESCAPE:
			if tool != "":
				take("")
			elif chosen:
				choose(null)
			else:
				panel.ask_to_leave()
		KEY_DELETE, KEY_BACKSPACE: remove()
		KEY_R: turn(-15.0 if ev.shift_pressed else 15.0)
		KEY_F: find()
		KEY_F5: play()
		KEY_F6: play(true)


func remove() -> void:
	if chosen == null:
		return
	var builds := chosen.builds or chosen.key.count("/") == 1
	if SliceThings.remove(d, chosen):
		done("", builds)
	else:
		panel.say("This cannot be taken away; drag it to where it should be")


func twice() -> void:
	if chosen:
		var key := SliceThings.twice(d, chosen)
		if key != "":
			done(key)


func turn(by: float) -> void:
	if chosen == null or chosen.turn.is_empty():
		return
	var of: Variant = chosen.turn[0]
	match chosen.turn[1]:
		"looks":
			var looks: Array = of.get("looks", [])
			of.looks = [fposmod((looks[0] if looks else 0.0) + by, 360.0)]
		"yaw": of.yaw = fposmod(of.yaw + by, 360.0)
		_: of[chosen.turn[1]] = snappedf(wrapf(of[chosen.turn[1]] + deg_to_rad(by), -PI, PI), 0.001)
	touched(chosen.builds)


func find() -> void:
	focus = chosen.at() if chosen else Vector2(d.start[0], d.start[1])


# ------------------------------------------------------------------ the whole of it
func save() -> bool:
	_end_path()
	_flush()
	var ok := SliceDesk.save()
	panel.say("Saved. Older copies are under History" if ok else "It could not be saved. Is the disk full?")
	panel.show_state()
	return ok


## Plays the level as the player will: from its start, or from what is in view.
func play(here := false) -> void:
	_end_path()
	_flush()
	var bad := check().filter(func(q): return q.bad)
	if not bad.is_empty() and not here:
		panel.checks(true)
		return
	_go_play(here)


func _go_play(here := false) -> void:
	SliceDesk.view = [focus.x, focus.y, _want_far]
	SliceDesk.chosen = chosen.key if chosen else ""
	SliceDesk.from = Vector3(focus.x, 0, focus.y) if here else Vector3.INF
	SliceDesk.trying = true
	panel.wait("The jungle grows")
	for i in 3:
		await get_tree().process_frame
	get_tree().reload_current_scene()


## What a careful friend would say about it.
func check() -> Array:
	if _rebuild:
		build()
	return SlicePlanCheck.of(lv)


func grow(yes: bool) -> void:
	grown = yes
	if yes:
		panel.wait("The jungle grows")
		for i in 3:
			await get_tree().process_frame
	build()
	panel.wait("")


func leave() -> void:
	SliceDesk.close()
	get_tree().reload_current_scene()


# ------------------------------------------------------------------ signs over the land
func _ring(at: Vector2, r: float, col: Color, wide := 2.0) -> void:
	var pts := PackedVector2Array()
	for i in 49:
		var p := at + Vector2.from_angle(TAU * i / 48.0) * r
		if not _seen(p):
			return
		pts.append(_on_board(p, 0.15))
	board.draw_polyline(pts, Color(0, 0, 0, 0.45), wide + 2.5, true)
	board.draw_polyline(pts, col, wide, true)


func _line(a: Vector2, b: Vector2, col: Color, arrow := false, wide := 3.0) -> void:
	var pts := PackedVector2Array()
	var n := clampi(int(a.distance_to(b) / 1.5), 1, 60)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		if not _seen(p):
			return
		pts.append(_on_board(p, 0.25))
	board.draw_polyline(pts, Color(0, 0, 0, 0.45), wide + 2.5, true)
	board.draw_polyline(pts, col, wide, true)
	if arrow:
		var m := pts[pts.size() / 2]
		var v := (pts[-1] - pts[0]).normalized() * 11.0
		board.draw_colored_polygon(PackedVector2Array([m + v, m - v * 0.6 + v.orthogonal() * 0.7, m - v * 0.6 - v.orthogonal() * 0.7]), col)


func _draw() -> void:
	if things.is_empty() or lv == null or not is_instance_valid(lv):
		return
	var steps := {}
	for t: SliceThings.Thing in things:
		if t.key.begins_with("tasks/") and t.item is Dictionary and t.item.has("type"):
			steps[t.item.id] = t
	# the way through the steps
	for id in steps:
		var after: String = steps[id].item.after
		if steps.has(after):
			_line(steps[after].at(), steps[id].at(), Color(SliceUi.GOLD, 0.35), true, 2.0)
	if chosen:
		_draw_ways()
	for pass_ in 2: # what is chosen lies on top
		for t: SliceThings.Thing in things:
			if (t == chosen or t == under) == (pass_ == 1) and _shown(t) and _seen(t.at()):
				_token(t)
	if tool != "" and not panel.over():
		var at := land_under(board.get_local_mouse_position())
		if _chain:
			_line(Vector2(d.trail.back()[0], d.trail.back()[1]), at, SliceUi.LEAF_LIT)
		_ring(at, {"clearing": 8.0, "hill": 7.0, "pond": 5.0, "burnt": 9.0, "camp": 12.0, "path": 3.8, "hide": 1.7}.get(tool.get_slice(":", 0), 1.2), SliceUi.LEAF_LIT)


func _token(t: SliceThings.Thing) -> void:
	var p := _on_board(t.at())
	if not board.get_rect().grow(20).has_point(p):
		return
	var on := t == chosen
	var col: Color = SliceThings.COLOURS[t.look]
	var r := (7.0 if t.small else 11.0) + (3.0 if on else 1.5 if t == under else 0.0)
	if t.look == "plant" and not on and far > 60.0:
		r *= 0.6
	if on and t.ring > 0.0:
		_ring(t.at(), t.ring, col)
	elif t.ring > 0.0 and t.look in ["land", "foe", "story"] and not t.small:
		_ring(t.at(), t.ring, Color(col, 0.3), 1.2)
	board.draw_circle(p, r + 3.0, SliceUi.LEAF_LIT if on else Color(0, 0, 0, 0.6), true, -1, true)
	match t.look:
		"foe": board.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0)]), col)
		"stone": board.draw_rect(Rect2(p - Vector2.ONE * r * 0.72, Vector2.ONE * r * 1.44), col)
		"animal": board.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r * 0.9, r * 0.6), p + Vector2(-r * 0.9, r * 0.6)]), col)
		_: board.draw_circle(p, r, col, true, -1, true)
	if not t.turn.is_empty() and on:
		var a: float = {"looks": 0.0}.get(t.turn[1], 0.0)
		if t.turn[1] is int: # a row of numbers: its own place in it, never compared with a word
			a = t.turn[0][t.turn[1]]
		elif t.turn[1] == "looks":
			a = deg_to_rad(t.turn[0].looks[0]) if t.turn[0].get("looks", []) else 0.0
		elif t.turn[1] == "yaw":
			a = deg_to_rad(t.turn[0].yaw)
		else:
			a = t.turn[0][t.turn[1]]
		_line(t.at(), t.at() + Vector2(sin(a), cos(a)) * 4.0, SliceUi.LEAF_LIT, true, 2.0)
	var number := ""
	if t.key.begins_with("tasks/") and t.key.count("/") == 1:
		number = str(int(t.key.get_slice("/", 1)) + 1)
		var f := SliceUi.title_font()
		board.draw_string(f, p + Vector2(-5, 6), number, HORIZONTAL_ALIGNMENT_CENTER, 10, 17, SliceUi.INK)
	if on or t == under or (t.look == "story" and not t.small and far < 90.0):
		var f := SliceUi.body_font()
		board.draw_string_outline(f, p + Vector2(r + 8, 6), t.says, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, 7, Color(0, 0, 0, 0.75))
		board.draw_string(f, p + Vector2(r + 8, 6), t.says, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, SliceUi.LEAF_LIT)


## Paths and rounds that belong to what is chosen.
func _draw_ways() -> void:
	var top := chosen.key.get_slice("/", 0) + "/" + chosen.key.get_slice("/", 1)
	for t: SliceThings.Thing in things:
		if not t.key.begins_with(top) or not t.item is Dictionary:
			continue
		var beat: Array = t.item.get("beat", []) if t.item.has("kind") else []
		for i in beat.size():
			var b: Array = beat[(i + 1) % beat.size()]
			_line(Vector2(beat[i][0], beat[i][1]), Vector2(b[0], b[1]), Color(SliceThings.COLOURS.foe, 0.8), true, 2.0)
		if t.key != top or not t.item.has("type"):
			continue
		var way: Array = t.item.get("path", []) if t.item.type != "marks" else (t.item.marks if t.item.secs > 0.0 else [])
		var from: Array = t.item.entry if t.item.type == "marks" else t.item.get("at", t.item.entry)
		for p in way:
			_line(Vector2(from[0], from[1]), Vector2(p[0], p[1]), SliceUi.GOLD, true)
			from = p
	if chosen.key.begins_with("trail/") and chosen.key.count("/") == 2 and not _chain:
		_line(Vector2(chosen.arr[0], chosen.arr[1]), Vector2(chosen.arr[2], chosen.arr[3]), SliceUi.LEAF_LIT)
