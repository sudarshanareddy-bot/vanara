class_name SliceEditor
extends Node
## The level editor's window on the land: its camera, what is under the
## pointer, choosing, placing and dragging. The buttons and pages round it are
## in panel.gd, the kinds of things in things.gd, undo and files in desk.gd.
## The land it shows is the game's own (SliceLevel), built as a draft: without
## the wild jungle, so that a change shows within a moment.

const PICK := 24.0 ## how near the pointer must be, in dots
const PITCH := 58.0
const STROKE := 1.5 ## metres between two points of a stroke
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
var sky_page := false ## the page about the surroundings is open, and the land is seen in its own light
var _sky_seen := false
var _drawing := -1 ## the road or river whose points are being set
var _chain := false ## a path is being drawn on
var turned := 0.0 ## radians from the way the game itself looks
var tilt := PITCH ## degrees
var _spin := false ## the middle button turns the view
var _stroke: Array = [] ## the ground is being shaped: where the mouse went
var figures: SliceEditorFigures
var posing := false ## a picture from straight above is being taken
var _quiet := 0.0 ## seconds since the last change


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
	turned = SliceDesk.turned
	tilt = SliceDesk.tilt
	figures = SliceEditorFigures.new()
	add_child(figures)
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
	figures.show_all(d, lv.world)
	refresh(SliceDesk.chosen)
	Input.set_custom_mouse_cursor(null)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if SliceDesk.news != "":
		panel.say(SliceDesk.news)
		SliceDesk.news = ""
	if SliceDesk.by_itself and SliceDesk.id == "" and SliceDesk.steps.size() == 1:
		panel.name_it()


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
	_quiet = 0.0
	board.queue_redraw()


## Remembers a change at once, and shows the things as they are now.
func done(key := "", builds := true) -> void:
	if builds:
		_rebuild = true
		_dirty = WAIT
	_quiet = 0.0
	SliceDesk.remember(d)
	refresh(key)
	figures.show_all(d, lv.world)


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
	if t:
		sky_page = false
	if _sky_seen != (sky_page or SliceDesk.brush.sky):
		show_sky()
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


## The page about the whole level: its surroundings, or its name and size.
func look_at_sky(yes: bool) -> void:
	take("")
	sky_page = yes
	choose(null)


## The builder works by daylight. The level's own sky is seen while the page about it is open, or for as long as wished.
func show_sky() -> void:
	var on: bool = sky_page or SliceDesk.brush.sky
	lv.weather.wish = d.sky.get("own", {}) if on else {}
	lv.weather.show_now(d.sky.time if on else "day", d.sky.weather if on else "clear")
	lv.weather.process_mode = Node.PROCESS_MODE_ALWAYS if on else Node.PROCESS_MODE_INHERIT # the rain falls
	lv.mood.process_mode = lv.weather.process_mode # and the mist drifts
	lv.env.fog_enabled = on
	lv.env.volumetric_fog_enabled = on and SliceLevel.quality >= 1
	RenderingServer.global_shader_parameter_set("hero_chest", Vector3(0, -1000, 0))
	_sky_seen = on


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
	if PolyGame.on: # the light the game has with its new people
		lv.env.tonemap_mode = Environment.TONE_MAPPER_AGX
		lv.env.tonemap_exposure = 1.4
	was.hide()
	was.queue_free()
	_settle()
	show_sky()
	figures.show_all(d, lv.world)
	board.queue_redraw()


func _process(dt: float) -> void:
	if posing:
		return
	_quiet += dt
	if _quiet > 2.0 and SliceDesk.by_itself and SliceDesk.changed():
		_quiet = 0.0
		if not SliceDesk.keep():
			panel.say("NOT saved. The level on the disk is as it was before. Is the disk full, or another program using the file?")
		panel.show_state()
	var busy := panel.typing()
	if not busy:
		var go := Vector2.ZERO # up the screen is +x +z
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): go.y += 1
		if (Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) and not Input.is_key_pressed(KEY_CTRL): go.y -= 1
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): go.x -= 1
		if (Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) and not Input.is_key_pressed(KEY_CTRL): go.x += 1
		if go != Vector2.ZERO:
			focus += _across(go.normalized()) * far * dt * 0.9
		turned += (float(Input.is_key_pressed(KEY_E)) - float(Input.is_key_pressed(KEY_Q))) * dt * 1.6
	far = lerpf(far, _want_far, clampf(dt * 10.0, 0, 1))
	focus = focus.clamp(lv.plan.middle - lv.plan.half, lv.plan.middle + lv.plan.half)
	_look()
	if _sky_seen:
		var near := minf(1.0, 20.0 / far) # as much haze as he sees while playing, though the eye is farther away here
		lv.env.fog_density = lv.weather.now.fog_thick * near
		lv.env.volumetric_fog_density = lv.weather.now.mist * near
		RenderingServer.global_shader_parameter_set("hero_chest", Vector3(focus.x, lv.world.height(focus.x, focus.y) + 1.0, focus.y)) # the rain falls round it
		lv.mood.round_about(Vector3(focus.x, lv.world.height(focus.x, focus.y), focus.y))
	if _dirty >= 0.0 and not _drag and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_dirty -= dt
		if _dirty < 0.0:
			SliceDesk.remember(d)
			panel.show_state()
			if _rebuild:
				build()
			else:
				figures.show_all(d, lv.world)
	board.queue_redraw()


## Right and up on the screen, as x and z in the land.
func _across(v: Vector2) -> Vector2:
	return (Vector2(-1, 1) * v.x + Vector2(1, 1) * v.y).rotated(turned) * 0.7071


func _look() -> void:
	var p := deg_to_rad(lerpf(tilt, maxf(tilt, 78.0), clampf((far - 40.0) / 80.0, 0, 1)))
	var at := Vector3(focus.x, lv.world.height(focus.x, focus.y), focus.y)
	at.y = clampf(at.y, 0.0, 3.0)
	var back := Vector2(-0.7071, -0.7071).rotated(turned) * cos(p)
	cam.position = at + Vector3(back.x, sin(p), back.y) * far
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
		if _spin:
			turned += ev.relative.x * 0.007
			tilt = clampf(tilt + ev.relative.y * 0.25, 20.0, 88.0)
		elif not _stroke.is_empty():
			var to := land_under(ev.position)
			if to.distance_to(_stroke.back()) > STROKE and _stroke.size() < 90:
				_stroke.append(to)
		elif _pan:
			focus -= _across(Vector2(ev.relative.x, -ev.relative.y / sin(deg_to_rad(tilt)))) * far * 0.00082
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
		MOUSE_BUTTON_WHEEL_UP when ev.shift_pressed and chosen: resize(1.0)
		MOUSE_BUTTON_WHEEL_DOWN when ev.shift_pressed and chosen: resize(-1.0)
		MOUSE_BUTTON_WHEEL_UP: _want_far = maxf(_want_far * 0.88, 10.0)
		MOUSE_BUTTON_WHEEL_DOWN: _want_far = minf(_want_far * 1.14, 170.0)
		MOUSE_BUTTON_MIDDLE: _spin = ev.pressed
		MOUSE_BUTTON_RIGHT:
			_pan = ev.pressed
			if ev.pressed:
				_down_at = ev.position
			elif ev.position.distance_to(_down_at) < 5.0: # a click, not a pull: let go of the tool
				take("")
		MOUSE_BUTTON_LEFT:
			if not ev.pressed:
				_drag = false
				_end_stroke()
				return
			panel.let_go()
			if tool.begins_with("shape:") or tool.begins_with("plants:"):
				_stroke = [land_under(ev.position)]
				return
			if tool != "":
				place(land_under(ev.position), ev.shift_pressed)
				return
			var t := thing_at(ev.position)
			if t and "/plus/" in t.key: # it becomes a point of the line, and hangs on the mouse
				var k := int(t.key.get_slice("/", 1))
				var i := int(t.key.get_slice("/", 3))
				var way: Array = d.lines[k].way
				way.insert(i + 1, [t.arr[0], t.arr[1], (way[i][2] + way[i + 1][2]) * 0.5])
				done("lines/%d/%d" % [k, i + 1])
				t = chosen
			else:
				choose(t)
			if t:
				_drag = true
				_down_at = ev.position
				_grab_y = lv.world.height(t.at().x, t.at().y)
				_grab = t.at() - _level_with(ev.position)


## The hand lets go: what was drawn is laid on the land.
func _end_stroke() -> void:
	if _stroke.is_empty():
		return
	var way := _stroke
	_stroke = []
	_flush()
	var key := SliceThings.add(d, tool, way[0])
	if tool.begins_with("plants:"):
		d.plants.back().way = way.map(func(q): return [snappedf(q.x, 0.1), snappedf(q.y, 0.1)])
		done("") # the brush stays in the hand, and its settings on the right
		return
	d.shape.back().way = way.map(func(q): return [snappedf(q.x, 0.1), snappedf(q.y, 0.1)])
	lv.reshape(d.shape.back())
	done(key)
	_dirty = 2.0 # the ground is there already; the rest of the land waits until he has finished drawing


## Bigger or smaller: the first thing about it that is a size.
func resize(by: float) -> void:
	if tool.begins_with("plants:"):
		SliceDesk.brush.wide = clampf(SliceDesk.brush.wide + by, 2.0, 24.0)
		panel.show_thing()
		return
	if chosen == null:
		return
	for p in chosen.props:
		if p.type == "num" and (p.says == "Size" or p.says.begins_with("How wide") or p.says == "How tall"):
			var now := float(p.of[p.at])
			p.of[p.at] = snappedf(clampf(now + by * maxf(now * 0.1, p.step), minf(p.lo, now), maxf(p.hi, now)), 0.001)
			if chosen.ring > 0.0:
				chosen.ring = p.of[p.at]
			touched(chosen.builds)
			panel.show_thing()
			return
	panel.say("The size of this cannot be changed")


## One kind of plants over the whole land, in place of all that was painted.
func fill(mix: String) -> void:
	_flush()
	d.plants.clear()
	SliceThings.add(d, "plants:" + mix, lv.plan.middle)
	d.plants.back().all = true
	done("")


## Back to where the game itself looks from.
func straight() -> void:
	turned = 0.0
	tilt = PITCH


func take(what: String) -> void:
	_stroke = []
	_end_path()
	var brush := tool.begins_with("plants:") or what.begins_with("plants:")
	tool = what
	under = null
	if what != "":
		sky_page = false
	if brush or _sky_seen and what != "":
		choose(null)
	panel.show_tools()


## Puts the tool's thing down here. A path goes on from click to click; with
## Shift the same thing can be placed again and again.
func place(at: Vector2, again := false) -> void:
	if lv.world.rim(at.x, at.y) > 0.0 and tool != "hill":
		panel.say("That is outside the land. Its size can be changed under Level")
		return
	_flush()
	if tool.begins_with("line:"):
		if _drawing < 0 or _drawing >= d.lines.size():
			var key := SliceThings.add(d, tool, at)
			_drawing = d.lines.size() - 1
			return done(key, false)
		var way: Array = d.lines[_drawing].way
		if Vector2(way[-1][0], way[-1][1]).distance_to(at) < 0.7: # a double click ends it
			return take("")
		way.append([snappedf(at.x, 0.1), snappedf(at.y, 0.1), 100.0])
		return done("lines/%d/%d" % [_drawing, way.size() - 1])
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
	if _drawing >= 0:
		var k := _drawing
		_drawing = -1
		if k < d.lines.size() and d.lines[k].way.size() < 2:
			d.lines.remove_at(k)
			done("", false)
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
			KEY_S: ask_save()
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
		KEY_HOME: straight()
		KEY_PLUS, KEY_EQUAL, KEY_KP_ADD: resize(1.0)
		KEY_MINUS, KEY_KP_SUBTRACT: resize(-1.0)
		KEY_H: panel.show_card(not SliceDesk.card)
		KEY_F7: fight()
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
	if chosen.turn[1] is int:
		while of.size() <= chosen.turn[1]: # an older file says nothing of it
			of.append(0.0)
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
## The first time it is asked what the level is to be called.
func ask_save() -> void:
	if SliceDesk.id == "":
		panel.name_it()
	else:
		save()


## Straight to the boss battle.
func fight() -> void:
	if d.boss.is_empty():
		return panel.say("There is no boss yet. Rakshasas, then Boss battle, puts one down")
	SliceDesk.fight = true
	_end_path()
	_flush()
	_go_play()


func save() -> bool:
	_end_path()
	_flush()
	var ok := SliceDesk.save()
	_quiet = 0.0
	panel.say("Saved. Older copies are under More" if ok else "NOT saved. The level on the disk is as it was before. Is the disk full, or another program using the file?")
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
	if SliceDesk.by_itself:
		SliceDesk.keep()
	SliceDesk.view = [focus.x, focus.y, _want_far]
	SliceDesk.turned = turned
	SliceDesk.tilt = tilt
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


## Puts the level, its notes, its notebook and two pictures where Claude finds them.
func hand_over() -> void:
	if not save():
		return
	if _rebuild:
		build()
	var pictures := {}
	var was := [chosen, far, tool]
	chosen = null
	under = null
	tool = ""
	if DisplayServer.get_name() != "headless":
		panel.hide()
		board.hide()
		for i in 3:
			await get_tree().process_frame
		pictures["as it looks.png"] = await _picture()
		board.show()
		posing = true
		far = 60.0
		var half: Vector2 = lv.plan.half
		var wide: Vector2 = get_viewport().get_visible_rect().size
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = maxf(half.y * 2.0, half.x * 2.0 * wide.y / wide.x) * 1.08
		var up := Vector3(lv.plan.middle.x, 100.0, lv.plan.middle.y)
		cam.look_at_from_position(up, up + Vector3.DOWN, Vector3(0, 0, 1))
		board.queue_redraw()
		pictures["from above.png"] = await _picture()
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		posing = false
		panel.show()
	far = was[1]
	var to := SliceHandOver.write(self, pictures)
	choose(was[0])
	take(was[2])
	panel.handed(to)


func _picture() -> Image:
	for i in 2:
		await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


## Lines every ten metres, for whoever builds from the picture.
func _draw_grid() -> void:
	var a: Vector2 = lv.plan.middle - lv.plan.half
	var b: Vector2 = lv.plan.middle + lv.plan.half
	var f := SliceUi.body_font()
	for x in range(ceili(a.x / 10.0) * 10, floori(b.x) + 1, 10):
		var top := cam.unproject_position(Vector3(x, 0, b.y))
		board.draw_line(top, cam.unproject_position(Vector3(x, 0, a.y)), Color(1, 1, 1, 0.22), 1.0)
		board.draw_string(f, top + Vector2(-12, 14), str(x), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
	for z in range(ceili(a.y / 10.0) * 10, floori(b.y) + 1, 10):
		var left := cam.unproject_position(Vector3(b.x, 0, z))
		board.draw_line(left, cam.unproject_position(Vector3(a.x, 0, z)), Color(1, 1, 1, 0.22), 1.0)
		board.draw_string(f, left + Vector2(-34, 5), str(z), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)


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
	if posing:
		_draw_grid()
	var steps := {}
	for t: SliceThings.Thing in things:
		if t.key.begins_with("tasks/") and t.item is Dictionary and t.item.has("type"):
			steps[t.item.id] = t
	# the way through the steps
	for id in steps:
		var after: String = steps[id].item.after
		if steps.has(after):
			_line(steps[after].at(), steps[id].at(), Color(SliceUi.GOLD, 0.35), true, 2.0)
	for k in d.lines.size():
		_draw_line(k)
	if chosen:
		_draw_ways()
	for t: SliceThings.Thing in things:
		if t.look == "foe" and t.item is Dictionary and t.item.has("kind") and "guards/" in t.key and not t.small and (t == chosen or far < 70.0):
			_sight(t)
	for pass_ in 2: # what is chosen lies on top
		for t: SliceThings.Thing in things:
			if (t == chosen or t == under) == (pass_ == 1) and _shown(t) and _seen(t.at()):
				_token(t)
	if not _stroke.is_empty():
		var wide := _brush()
		for i in _stroke.size():
			if i % 3 == 0 or i == _stroke.size() - 1:
				_ring(_stroke[i], wide, SliceUi.LEAF_LIT, 1.5)
			if i > 0:
				_line(_stroke[i - 1], _stroke[i], SliceUi.LEAF_LIT)
	elif (tool.begins_with("shape:") or tool.begins_with("plants:")) and not panel.over():
		_ring(land_under(board.get_local_mouse_position()), _brush(), SliceUi.LEAF_LIT)
	elif tool != "" and not panel.over():
		var at := land_under(board.get_local_mouse_position())
		if _drawing >= 0 and _drawing < d.lines.size(): # as it would run if he clicked here
			var s: Dictionary = d.lines[_drawing]
			_draw_curve({"way": s.way + [[at.x, at.y, 100.0]], "wide": s.wide}, SliceUi.LEAF_LIT)
		if _chain:
			_line(Vector2(d.trail.back()[0], d.trail.back()[1]), at, SliceUi.LEAF_LIT)
		_ring(at, {"clearing": 8.0, "hill": 7.0, "pond": 5.0, "burnt": 9.0, "camp": 12.0, "path": 3.8, "hide": 1.7, "line": 2.0}.get(tool.get_slice(":", 0), 1.2), SliceUi.LEAF_LIT)


## The two banks of a road or river: faint, clear when it is chosen.
func _draw_line(k: int) -> void:
	var on := k == _drawing or chosen != null and chosen.key.begins_with("lines/%d/" % k)
	if k != _drawing:
		_draw_curve(d.lines[k], Color(SliceThings.COLOURS.water if d.lines[k].do == "river" else SliceThings.COLOURS.land, 0.95 if on else 0.35))


func _draw_curve(s: Dictionary, col: Color) -> void:
	var pts := SliceLines.curve(s)
	var last := []
	for i in pts.size():
		var here := Vector2(pts[i].x, pts[i].y)
		var next := pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]
		var side := Vector2(-next.y, next.x).normalized() * pts[i].z
		if not last.is_empty() and _seen(here):
			_line(last[0], here + side, col)
			_line(last[1], here - side, col)
		last = [here + side, here - side] if _seen(here) else []


## As wide as the next stroke will be: like the last one of its kind.
func _brush() -> float:
	if tool.begins_with("plants:"):
		return SliceDesk.brush.wide
	var kind := tool.get_slice(":", 1)
	var wide: float = SliceShape.KINDS[kind].wide
	for s in d.shape:
		if s.do == kind:
			wide = s.wide
	return wide


## What a guard sees when Angada stands in the open: the outer edge; within the inner line also when he crouches.
func _sight(t: SliceThings.Thing) -> void:
	var g: Dictionary = t.item
	var k: Dictionary = SliceSenses.seeing(SlicePlan.rakshasa(g.kind), SliceThings.sees(g))
	var beat: Array = g.get("beat", [])
	var way := 0.0
	if beat.size() > 1:
		way = atan2(beat[1][0] - beat[0][0], beat[1][1] - beat[0][1])
	else:
		way = deg_to_rad(float(g.looks[0]) if g.get("looks", []) else 180.0)
	var half := deg_to_rad(minf(k.arc, 359.0) * 0.5)
	var col := Color(1.0, 0.5, 0.15, 0.95 if t == chosen else 0.4)
	for r: float in [k.far, k.low]:
		var pts := PackedVector2Array()
		if r == k.far:
			pts.append(_on_board(t.at(), 0.2))
		for i in 25:
			var a := way - half + half * 2.0 * i / 24.0
			var p := t.at() + Vector2(sin(a), cos(a)) * r
			if not _seen(p):
				return
			pts.append(_on_board(p, 0.2))
		if r == k.far:
			pts.append(pts[0])
			if t == chosen and Geometry2D.triangulate_polygon(pts.slice(0, -1)).size() > 0:
				board.draw_colored_polygon(pts.slice(0, -1), Color(col, 0.10))
		board.draw_polyline(pts, col if r == k.far else Color(col, col.a * 0.5), 2.0 if t == chosen else 1.2, true)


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
	if "/plus/" in t.key:
		board.draw_circle(p, r + 2.0, Color(0, 0, 0, 0.7), true, -1, true)
		for v: Vector2 in [Vector2(r, 0), Vector2(0, r)]:
			board.draw_line(p - v, p + v, SliceUi.LEAF_LIT, 3.0, true)
		return
	board.draw_circle(p, r + 3.0, SliceUi.LEAF_LIT if on else Color(0, 0, 0, 0.6), true, -1, true)
	match t.look:
		"foe": board.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0)]), col)
		"note":
			var w := SliceUi.body_font().get_string_size(t.says.left(46), HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
			board.draw_rect(Rect2(p + Vector2(-8, -15), Vector2(w + 16, 28)), Color(SliceUi.LEAF_LIT, 0.95))
			board.draw_string(SliceUi.body_font(), p + Vector2(0, 5), t.says.left(46), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, SliceUi.INK)
			return
		"stone": board.draw_rect(Rect2(p - Vector2.ONE * r * 0.72, Vector2.ONE * r * 1.44), col)
		"animal": board.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r * 0.9, r * 0.6), p + Vector2(-r * 0.9, r * 0.6)]), col)
		_: board.draw_circle(p, r, col, true, -1, true)
	if not t.turn.is_empty() and on:
		var a: float = {"looks": 0.0}.get(t.turn[1], 0.0)
		if t.turn[1] is int: # a row of numbers: its own place in it, never compared with a word
			a = t.turn[0][t.turn[1]] if t.turn[0].size() > t.turn[1] else 0.0
		elif t.turn[1] == "looks":
			a = deg_to_rad(t.turn[0].looks[0] if t.turn[0].get("looks", []) else 180.0)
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
	if on or t == under or posing and t.look in ["foe", "stone"] and not t.small and not t.key.begins_with("rocks/") or (t.look == "story" and not t.small and far < 90.0):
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
	if chosen.key.begins_with("shape/") or chosen.key.begins_with("plants/") and not chosen.item.get("all", false):
		var drawn: Array = chosen.item.way
		for i in range(0, drawn.size(), 3):
			_ring(Vector2(drawn[i][0], drawn[i][1]), chosen.item.wide, SliceUi.LEAF_LIT, 1.5)
	if chosen.key.begins_with("trail/") and chosen.key.count("/") == 2 and not _chain:
		_line(Vector2(chosen.arr[0], chosen.arr[1]), Vector2(chosen.arr[2], chosen.arr[3]), SliceUi.LEAF_LIT)
