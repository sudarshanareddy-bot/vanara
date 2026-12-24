extends Node3D
## Vanara Blocky Test: the bridge to Lanka in a faceted style.
## Angada lifts stones, carries them out and lays them; vanaras do the same.
## Test arguments: shot=<name> out=<png>   film=<folder> secs=<n>   robot

const RUN := 6.4
const JUMP := 7.2
const COMBO := [["Sword_Regular_A", 0.02, 0.24, 0.46, 1.25], ["Sword_Regular_B", 0.06, 0.27, 0.55, 1.25], ["Sword_Regular_C", 0.25, 0.82, 1.35, 1.7]]
const LINES := {
	"rama": ["Rama", "Every stone you carry, carries us to Sita. Go well, son of Vali."],
	"lakshmana": ["Lakshmana", "The sea has given way. Now let Lanka watch us come."],
	"nala": ["Nala", "Lay them close, prince! My father Vishvakarma built for the gods. I build for Rama."],
	"jambavan": ["Jambavan", "I have seen many ages, child. I have never seen stones float for love."],
	"hanuman": ["Hanuman", "His name is on the stone. How could it sink?"],
}

var land: Land
var hero: Figure
var cam: Camera3D
var yaw := 0.0
var pitch := -0.2
var pos := Vector3(1.0, 0, 13)
var vel := Vector3.ZERO
var grounded := true
var jumps := 0
var act := "" ## attack, roll, lift, land, down
var act_t := 0.0
var act_len := 0.0
var combo := 0
var queued := false
var struck := false
var load_: Node3D ## the stone over his head
var loose: Array[Node3D] = [] ## stones to lift
var boulders: Array = [] ## [node, blows left]
var folk := {}
var carriers: Array[Dictionary] = []
var foes: Array[Dictionary] = []
var foes_came := false
var hp := 100.0
var laid := 0
var won := false
var args := {}
var said := 0.0
var shake := 0.0
var _hud := {}
var _snd := {}
var _step := 0.0
var _robot := false
var _mouse := false


func _ready() -> void:
	for s in OS.get_cmdline_user_args():
		var kv := s.split("=")
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_robot = args.has("robot") or args.has("film")
	land = Land.new()
	add_child(land)
	cam = Camera3D.new()
	cam.fov = 52
	cam.far = 2500
	add_child(cam)
	hero = _person("angada", pos, PI)
	hero.hold(Props.gada(), "R", Transform3D(Basis(), Vector3(0, 0.09, 0.02)))
	_people()
	_stones()
	_sounds()
	_screen()
	_tick_camera(1.0)
	if args.has("shot"):
		_shot()
	elif args.has("film"):
		_film()
	else:
		if not _robot:
			_grab(true)
		_say("", "The bridge to Lanka. Lift a stone, carry it out, and lay it at the end.", 9.0)


func _person(who: String, at: Vector3, face: float, seed_v := 1) -> Figure:
	var f := Figure.new()
	add_child(f)
	f.make(who, seed_v)
	f.position = Vector3(at.x, maxf(land.floor_y(at.x, at.z), at.y), at.z)
	f.facing = face
	f.rotation.y = face
	f.play_clip("Idle")
	f.anim.seek(seed_v * 0.37, true)
	return f


func _slab(at: Vector3, size: Vector3, seed_v: int) -> void:
	# a flat-topped rock to stand on; its top is at at.y
	var s := Shape.new(null, seed_v)
	s.shade = 0.08
	s.ball(Vector3.ZERO, Vector3(size.x, size.z, size.y), Color("7a6656"), Callable(), Shape.PLAIN, 0.14, 1, 0.7)
	var m := s.node()
	m.rotation.x = -PI / 2
	m.position = at - Vector3(0, size.y * 0.7, 0)
	add_child(m)


func _people() -> void:
	# Rama and Lakshmana watch from a rock above the first stones
	_slab(Vector3(8.6, 2.15, 2.2), Vector3(3.6, 2.6, 2.8), 41)
	folk.rama = _person("rama", Vector3(8.0, 2.15, 1.6), PI + 0.55)
	folk.rama.pose.want("bow")
	folk.rama.pose.want("bless")
	folk.rama.hold(Props.bow(), "L", Transform3D(Basis(), Vector3(0, 0.09, 0.03)), true)
	folk.lakshmana = _person("lakshmana", Vector3(9.9, 2.15, 2.7), PI + 0.25, 3)
	folk.lakshmana.pose.want("bow")
	folk.lakshmana.hold(Props.bow(), "L", Transform3D(Basis(), Vector3(0, 0.09, 0.03)), true)
	folk.jambavan = _person("jambavan", Vector3(-5.2, 0, 7.4), 2.2, 4)
	folk.jambavan.pose.want("staff")
	folk.jambavan.hold(Props.staff(), "R", Transform3D(Basis(), Vector3(0, 0.09, 0.02)), true)
	folk.nala = _person("nala", Vector3(Land.bend(-60) - 1.9, 0, -60), PI, 2)
	folk.nala.pose.want("point")
	folk.nala.pose.want("hips")
	# Hanuman brings the top of a hill, trees and all
	folk.hanuman = _person("hanuman", Vector3(Land.bend(-24), 0, -24), PI, 5)
	folk.hanuman.pose.want("carry")
	carriers.append({"f": folk.hanuman, "z": -8.0, "lane": 0.0, "load": _hill(), "speed": 1.5, "state": "out", "big": true, "t": 0.0})
	for i in 7:
		var f := _person("worker", Vector3(0, 0, -5), PI, i + 1)
		var out := i % 3 != 2
		var c := {"f": f, "z": 4.0 - i * 8.5, "lane": (1.7 if out else -1.9) + 0.25 * sin(i * 2.0), "load": null, "speed": 2.2 + 0.12 * (i % 3), "state": "out" if out else "back", "big": false, "t": 0.0}
		if out:
			c.load = _burden(i)
		carriers.append(c)
	for c in carriers:
		if c.load:
			add_child(c.load)


func _burden(i: int) -> Node3D:
	if i % 4 == 3:
		return Props.log_(2.6, 30 + i)
	return Props.stone(Vector3(0.62, 0.46, 0.55) * (0.9 + 0.1 * (i % 3)), 50 + i)


func _hill() -> Node3D:
	var n := Node3D.new()
	var s := Shape.new(null, 77)
	s.shade = 0.08
	s.ball(Vector3(0, 0.7, 0), Vector3(1.9, 0.95, 1.6), func(p: Vector3) -> Color: return Color("6f9c3a") if p.y > 1.08 else (Color("6b574a") if p.y > 0.4 else Color("54463e")), Callable(), Shape.PLAIN, 0.2, 2)
	n.add_child(s.node())
	for q in [[-0.8, 0.2, 0.30], [0.5, -0.4, 0.36], [0.9, 0.5, 0.24], [-0.1, 0.6, 0.27], [-0.4, -0.6, 0.25]]:
		var m := MeshInstance3D.new()
		m.mesh = land._tree(int(q[2] * 100) % 2)
		m.scale = Vector3.ONE * q[2] * 1.15
		m.rotation.y = q[0] * 5.0 + q[1] * 3.0
		m.position = Vector3(q[0], 1.5 - 0.22 * (q[0] * q[0] + q[1] * q[1]), q[1])
		n.add_child(m)
	return n


func _stones() -> void:
	for i in 9: # the heap by the path
		var st := Props.stone(Vector3(0.62, 0.48, 0.55) * randf_range(0.9, 1.1), 200 + i)
		var a := i * 2.4
		var r := 0.55 + 0.45 * sqrt(i)
		st.position = Vector3(-3.6 + cos(a) * r, 0, 9.6 + sin(a) * r * 0.8)
		st.position.y = land.floor_y(st.position.x, st.position.z) + (0.38 if i > 2 else 0.98)
		st.rotation.y = 0.5 + 0.35 * sin(i * 3.0)
		add_child(st)
		loose.append(st)
	for p in [Vector2(6, 13), Vector2(-9, 13.5), Vector2(4.5, 19), Vector2(-3, 20)]:
		var b := Props.stone(Vector3(1.15, 1.0, 1.05), int(p.x * 3 + 300), false, Color("7a675a"))
		b.position = Vector3(p.x, land.floor_y(p.x, p.y) + 0.55, p.y)
		add_child(b)
		boulders.append([b, 3])


func _sounds() -> void:
	for n in ["step", "swing0", "swing1", "slam", "hit0", "conch", "wind"]:
		var a := AudioStreamPlayer.new()
		a.stream = load("res://slice/assets/audio/%s.wav" % n)
		add_child(a)
		_snd[n] = a
	_snd.step.volume_db = -14
	_snd.wind.volume_db = -14
	if not args.has("shot"):
		_snd.wind.finished.connect(_snd.wind.play)
		_snd.wind.play()


func _screen() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var serif: Font = load("res://slice/assets/fonts/Eczar.ttf")
	var mk := func(size: int, anchor: int, off: Vector4, align: int) -> Label:
		var l := Label.new()
		l.add_theme_font_override("font", serif)
		l.add_theme_font_size_override("font_size", size)
		l.add_theme_color_override("font_color", Color("fff1d6"))
		l.add_theme_color_override("font_shadow_color", Color(0.1, 0.04, 0.0, 0.75))
		l.add_theme_constant_override("shadow_offset_y", 2)
		l.add_theme_constant_override("shadow_outline_size", 6)
		l.set_anchors_preset(anchor)
		l.offset_left = off.x
		l.offset_top = off.y
		l.offset_right = off.z
		l.offset_bottom = off.w
		l.horizontal_alignment = align
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		layer.add_child(l)
		return l
	_hud.goal = mk.call(26, Control.PRESET_TOP_LEFT, Vector4(36, 26, 640, 110), HORIZONTAL_ALIGNMENT_LEFT)
	_hud.keys = mk.call(19, Control.PRESET_BOTTOM_LEFT, Vector4(36, -58, 1250, -20), HORIZONTAL_ALIGNMENT_LEFT)
	_hud.keys.text = "WASD move    Mouse look    Space jump    Left click strike    Shift roll    E lift, lay, talk    Esc pause"
	_hud.hint = mk.call(26, Control.PRESET_CENTER_BOTTOM, Vector4(-400, -240, 400, -190), HORIZONTAL_ALIGNMENT_CENTER)
	_hud.say = mk.call(28, Control.PRESET_CENTER_BOTTOM, Vector4(-520, -170, 520, -80), HORIZONTAL_ALIGNMENT_CENTER)
	_hud.pause = mk.call(40, Control.PRESET_CENTER, Vector4(-500, -110, 500, 110), HORIZONTAL_ALIGNMENT_CENTER)
	_hud.pause.text = "Paused\nClick to go on\nPress Q to leave"
	_hud.pause.visible = false
	_hud.hurt = ColorRect.new()
	_hud.hurt.color = Color(0.7, 0.05, 0.0, 0.0)
	_hud.hurt.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.hurt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_hud.hurt)
	layer.visible = not args.has("shot") and not args.has("film")


func _say(who: String, what: String, secs := 6.0) -> void:
	_hud.say.text = what if who == "" else "%s: %s" % [who, what]
	said = secs


func _grab(on: bool) -> void:
	_mouse = on
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if on else Input.MOUSE_MODE_VISIBLE
	_hud.pause.visible = not on
	get_tree().paused = not on
	process_mode = Node.PROCESS_MODE_ALWAYS if not on else Node.PROCESS_MODE_INHERIT


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _mouse:
		_grab(false)


func _unhandled_input(e: InputEvent) -> void:
	if _robot:
		return
	if e is InputEventMouseMotion and _mouse:
		yaw -= e.relative.x * 0.0028
		pitch = clampf(pitch - e.relative.y * 0.0024, -1.1, 0.35)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if not _mouse:
			_grab(true)
		else:
			strike()
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_ESCAPE:
				_grab(not _mouse)
			KEY_Q:
				if not _mouse:
					get_tree().quit()
			KEY_SPACE:
				if _mouse: jump()
			KEY_E:
				if _mouse: use()
			KEY_SHIFT:
				if _mouse: roll()


# --- what Angada can do ---------------------------------------------------------

func jump() -> void:
	if act in ["lift", "down"] or load_ or jumps >= 2:
		return
	act = ""
	hero.stop_action()
	vel.y = JUMP if jumps == 0 else JUMP * 0.92
	hero.play_action("Jump_Start" if jumps == 0 else "Backflip", 1.6 if jumps == 0 else 1.5, 0.06)
	jumps += 1
	grounded = false
	_snd.swing0.play()


func roll() -> void:
	if act != "" and act != "attack" or load_ or not grounded:
		return
	act = "roll"
	act_t = 0.0
	act_len = hero.play_action("Roll", 1.7, 0.06) * 0.85
	vel = hero.forward() * 9.0


func strike() -> void:
	if load_ or act in ["roll", "lift", "down"]:
		return
	if act == "attack":
		queued = true
		return
	_blow(0)


func _blow(i: int) -> void:
	combo = i
	var m: Array = COMBO[i]
	act = "attack"
	act_t = m[1]
	act_len = m[3]
	struck = false
	queued = false
	hero.stop_action()
	hero.play_action(m[0], m[4], 0.09)
	hero.anim.seek(m[1], true)
	hero.action_left = 9.0
	var t := _nearest_target(4.5)
	if t != Vector3.INF:
		hero.facing = atan2(t.x - pos.x, t.z - pos.z)
	vel = hero.forward() * 5.0 + Vector3(0, vel.y, 0)
	_snd["swing%d" % (i % 2)].play()


func _nearest_target(reach: float) -> Vector3:
	var best := Vector3.INF
	var bd := reach
	for f in foes:
		if f.hp > 0 and f.f.position.distance_to(pos) < bd:
			bd = f.f.position.distance_to(pos)
			best = f.f.position
	for b in boulders:
		if b[0].position.distance_to(pos) < minf(bd, 3.0):
			bd = b[0].position.distance_to(pos)
			best = b[0].position
	return best


func _land_blow() -> void:
	var at := pos + hero.forward() * 1.3
	var any := false
	for f in foes:
		if f.hp > 0 and f.f.position.distance_to(at) < 1.9 + 0.5 * int(combo == 2):
			any = true
			f.hp -= 2 if combo == 2 else 1
			f.t = 0.0
			f.push = (f.f.position - pos).normalized() * (6.0 if combo == 2 else 2.5)
			f.f.flash()
			land.chips(f.f.position + Vector3(0, 1.3, 0), Color("ffb347"), 12)
			if f.hp <= 0:
				f.f.dead = true
				f.f.stop_action()
				f.f.play_action("Death01", 1.2)
			else:
				f.f.play_action("Hit_Chest" if combo < 2 else "Hit_Knockback", 1.1)
			f.state = "hurt"
	for b in boulders.duplicate():
		if b[0].position.distance_to(at) < 2.0:
			any = true
			b[1] -= 1
			land.chips(b[0].position + Vector3(0, 0.6, 0))
			if b[1] <= 0:
				boulders.erase(b)
				for k in 2:
					var st := Props.stone(Vector3(0.62, 0.48, 0.55), 400 + loose.size())
					st.position = b[0].position + Vector3(k * 1.1 - 0.55, 0, 0)
					st.position.y = land.floor_y(st.position.x, st.position.z) + 0.36
					st.rotation.y = randf_range(-0.5, 0.5)
					add_child(st)
					loose.append(st)
				land.chips(b[0].position, Color("9a8676"), 30)
				b[0].queue_free()
	if any:
		shake = 0.22 if combo == 2 else 0.12
		_snd.slam.play() if combo == 2 else _snd.hit0.play()


## E: lay what he carries, lift what lies near, or talk.
func use() -> void:
	if act in ["lift", "attack", "roll", "down"] or not grounded:
		return
	if load_:
		if _at_end():
			_lay()
		else:
			_put_down()
		return
	var st := _near_stone()
	if st:
		act = "lift"
		act_t = 0.0
		act_len = hero.play_action("PickUp_Table", 1.5, 0.12) * 0.8
		vel = Vector3.ZERO
		hero.facing = atan2(st.position.x - pos.x, st.position.z - pos.z)
		set_meta("lifting", st)
		return
	var who := _near_person()
	if who != "":
		_say(LINES[who][0], LINES[who][1])


func _near_stone() -> Node3D:
	var best: Node3D = null
	var bd := 2.1
	for s in loose:
		var d := Vector2(s.position.x - pos.x, s.position.z - pos.z).length()
		if d < bd:
			bd = d
			best = s
	return best


func _near_person() -> String:
	for w in folk:
		var p: Vector3 = folk[w].position
		if Vector2(p.x - pos.x, p.z - pos.z).length() < (3.9 if w in ["rama", "lakshmana"] else 2.8):
			return w
	return ""


func _at_end() -> bool:
	return pos.z < -land.built + 5.0 and land.built < Land.GOAL


func _put_down() -> void:
	var s := load_
	load_ = null
	hero.pose.want("carry", 0.0)
	hero.held.visible = true
	var at := pos + hero.forward() * 1.0
	var y := land.floor_y(at.x, at.z)
	if y < -50:
		at = pos
		y = pos.y
	var t := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(s, "position", Vector3(at.x, y + 0.36, at.z), 0.28)
	loose.append(s)


func _lay() -> void:
	var s := load_
	load_ = null
	laid += 1
	hero.pose.want("carry", 0.0)
	hero.held.visible = true
	hero.play_action("Push", 1.6, 0.1)
	hero.action_left = 0.5
	var z := -land.built - 1.6
	_toss(s, Vector3(Land.bend(z), 0.0, z), 3.4)


## A stone flies into the sea, water leaps up, the bridge grows by some paces.
func _toss(s: Node3D, to: Vector3, paces: float) -> void:
	var from := s.position
	var t := create_tween()
	t.tween_method(func(k: float) -> void:
		s.position = from.lerp(to, k) + Vector3.UP * 2.0 * sin(PI * k), 0.0, 1.0, 0.7)
	t.tween_callback(func() -> void:
		s.queue_free()
		land.splash(to, 1.5 if paces > 1.0 else 1.0)
		if paces > 1.0:
			_snd.slam.play()
			shake = 0.12
		land.grow(paces)
		folk.nala.set_meta("go", true)
		_check_end())


func _check_end() -> void:
	if land.built >= 74.0 and not foes_came:
		foes_came = true
		_say("Nala", "Rakshasas, out of the water! Guard the bridge, prince!", 6.0)
		for i in 3:
			var z := -land.built + 12.0 + i * 3.0
			var side := 1.0 if i % 2 else -1.0
			var f := _person("rakshasa", Vector3(Land.bend(z) + side * 2.2, 0, z), 0.0, i + 1)
			f.hold(Props.spiked_club(), "R", Transform3D(Basis(), Vector3(0, 0.09, 0.02)))
			land.splash(f.position + Vector3(side * 1.5, -0.8, 0), 1.6)
			foes.append({"f": f, "hp": 5, "state": "rise", "t": 0.0, "push": Vector3.ZERO, "hit": false})
	if land.built >= Land.GOAL and not won:
		won = true
		_snd.conch.play()
		_say("", "Jai Shri Rama! The first stretch of the bridge stands. Lanka is in sight.", 14.0)
		for w in carriers:
			w.state = "cheer"
			if w.load and not w.big:
				w.load.queue_free()
				w.load = null
				w.f.pose.want("carry", 1.0)


# --- every frame ----------------------------------------------------------------

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	if get_tree().paused:
		return
	_tick_hero(dt)
	for c in carriers:
		_tick_carrier(c, dt)
	for f in foes:
		_tick_foe(f, dt)
	for w in folk:
		if w != "hanuman":
			folk[w].tick_common(dt)
	var n: Figure = folk.nala
	var nz := -land.built + 2.6
	if n.position.z > nz + 0.4: # the builder keeps at the front
		n.position.z = move_toward(n.position.z, nz, dt * 2.0)
		n.position.x = Land.bend(n.position.z) - 2.0
		n.play_clip("Walk", 0.25, 1.2)
	else:
		n.play_clip("Idle", 0.3)
	_tick_camera(dt)
	said -= dt
	if said <= 0.0:
		_hud.say.text = ""
	_hud.goal.text = "The bridge: %d of %d paces\nLaid by you: %d" % [int(land.built), int(Land.GOAL), laid]
	var h := ""
	if load_:
		h = "E   Lay the stone" if _at_end() else ("Carry it to the end of the bridge" if not won else "E   Put it down")
	elif _near_stone():
		h = "E   Lift"
	elif _near_person() != "":
		h = "E   Talk to " + LINES[_near_person()][0]
	_hud.hint.text = h
	hp = minf(100.0, hp + dt * 5.0)
	_hud.hurt.color.a = lerpf(_hud.hurt.color.a, 0.0, dt * 4.0)


func wish() -> Vector3:
	if _robot:
		return get_meta("wish", Vector3.ZERO)
	var v := Vector2(
		float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))).limit_length()
	return Basis(Vector3.UP, yaw) * Vector3(v.x, 0, v.y)


func _tick_hero(dt: float) -> void:
	hero.tick_common(dt)
	var w := wish()
	var speed := RUN * (0.5 if load_ else 1.0)
	match act:
		"":
			var want := w * speed
			var k := 1.0 - exp(-(12.0 if grounded else 4.0) * dt)
			vel.x = lerpf(vel.x, want.x, k)
			vel.z = lerpf(vel.z, want.z, k)
			hero.turn_towards(w, dt, 12.0)
		"attack":
			var m: Array = COMBO[combo]
			act_t += dt * m[4]
			vel.x *= exp(-7.0 * dt)
			vel.z *= exp(-7.0 * dt)
			if not struck and act_t >= m[2]:
				struck = true
				_land_blow()
			if struck and queued and combo < 2 and act_t > m[2] + 0.07:
				_blow(combo + 1)
			elif act_t >= act_len:
				act = ""
				hero.stop_action()
		"roll":
			act_t += dt
			if act_t > act_len:
				act = ""
				hero.stop_action()
		"lift":
			act_t += dt
			vel.x = 0
			vel.z = 0
			var st: Node3D = get_meta("lifting")
			if act_t > act_len * 0.45 and load_ == null:
				load_ = st
				loose.erase(st)
				hero.held.visible = false
				hero.pose.want("carry")
				set_meta("lift_from", st.position)
			if act_t > act_len:
				act = ""
				hero.stop_action()
		"down":
			act_t += dt
			vel = Vector3.ZERO
			if act_t > act_len:
				act = ""
				hero.stop_action()
	if act == "" or not grounded:
		vel.y -= 18.0 * dt
	var next := pos + vel * dt
	next.x = clampf(next.x, -60, 60)
	next.z = clampf(next.z, -Land.GOAL - 18.0, 46.0)
	var fy := land.floor_y(next.x, next.z)
	# water is the edge of the world here; he slides along it
	if fy < -50:
		if land.floor_y(next.x, pos.z) > -50:
			next.z = pos.z
		elif land.floor_y(pos.x, next.z) > -50:
			next.x = pos.x
		else:
			next.x = pos.x
			next.z = pos.z
		fy = land.floor_y(next.x, next.z)
	for b in boulders:
		var d := Vector2(next.x - b[0].position.x, next.z - b[0].position.z)
		if d.length() < 1.35:
			d = d.normalized() * 1.35
			next.x = b[0].position.x + d.x
			next.z = b[0].position.z + d.y
	var rk := Vector2(next.x - 8.6, next.z - 2.2)
	if rk.length() < 3.3:
		rk = rk.normalized() * 3.3
		next.x = 8.6 + rk.x
		next.z = 2.2 + rk.y
	if next.y <= fy or (grounded and vel.y <= 0.0 and next.y - fy < 0.45):
		if not grounded and vel.y < -4.0:
			hero.stop_action()
			hero.play_action("NinjaJump_Land", 1.8, 0.05)
			hero.action_left = 0.18
			_snd.step.play()
		next.y = fy
		vel.y = 0.0
		grounded = true
		jumps = 0
	else:
		grounded = false
	pos = next
	hero.position = pos
	var flat := Vector2(vel.x, vel.z).length()
	if act == "":
		if not grounded:
			hero.play_clip("NinjaJump_Idle", 0.15)
		elif flat > 0.5:
			if hero.action == "NinjaJump_Land":
				hero.stop_action()
			if load_:
				hero.play_clip("Walk", 0.2, flat / 1.75)
			else:
				hero.play_clip("Jog_Fwd", 0.15, clampf(flat / 5.4, 0.6, 1.3))
			_step += flat * dt
			if _step > 1.7:
				_step = 0.0
				_snd.step.pitch_scale = randf_range(0.85, 1.1)
				_snd.step.play()
		else:
			hero.play_clip("Idle", 0.2)
	hero.tail_lift = clampf(flat / RUN, 0, 1)
	if load_:
		var k := smoothstep(act_len * 0.45, act_len, act_t) if act == "lift" else 1.0
		var over := _over(hero, 0.34)
		load_.position = (get_meta("lift_from", over) as Vector3).lerp(over, k)
		load_.rotation = Vector3(0, hero.rotation.y, 0)


## The point between his raised hands.
func _over(f: Figure, up: float) -> Vector3:
	var a := f.skel.get_bone_global_pose(f.skel.find_bone("DEF-hand.L")).origin
	var b := f.skel.get_bone_global_pose(f.skel.find_bone("DEF-hand.R")).origin
	var m := f.skel.global_transform * ((a + b) * 0.5)
	return Vector3(m.x, maxf(m.y, f.position.y + 1.95 * f.look.size) + up, m.z)


func _tick_carrier(c: Dictionary, dt: float) -> void:
	var f: Figure = c.f
	f.tick_common(dt)
	var end := -land.built + (3.4 if not c.big else 7.0)
	c.t += dt
	match c.state:
		"out":
			f.pose.want("carry")
			c.z -= c.speed * dt
			f.play_clip("Walk", 0.2, c.speed / 1.5)
			f.facing = lerp_angle(f.facing, PI, dt * 5.0)
			if c.z <= end:
				if c.big:
					c.state = "wait"
				else:
					c.state = "throw"
					c.t = 0.0
					f.play_action("Push", 1.5, 0.1)
					f.action_left = 0.7
					f.pose.want("carry", 0.0)
					var l: Node3D = c.load
					c.load = null
					if not won:
						_toss(l, Vector3(Land.bend(-land.built) + c.lane, 0, -land.built - 1.2), 0.5)
					else:
						l.queue_free()
		"wait": # Hanuman stands with his hill until there is room to go on
			f.play_clip("Idle", 0.3)
			if c.z > end + 2.5 and not won:
				c.state = "out"
		"throw":
			if c.t > 0.75:
				c.state = "back"
				c.lane = -c.lane
		"back":
			c.z += 3.1 * dt
			f.play_clip("Jog_Fwd", 0.25, 0.78)
			f.facing = lerp_angle(f.facing, 0.0, dt * 6.0)
			if c.z > 6.0:
				c.state = "out"
				c.lane = absf(c.lane)
				c.load = _burden(randi() % 8)
				add_child(c.load)
		"cheer":
			f.play_clip("Dance" if not c.big else "Idle", 0.3)
	var x: float = Land.bend(c.z) + c.lane * smoothstep(8.0, 2.0, c.z)
	var p := Vector3(x, land.floor_y(x, c.z), c.z)
	# they make way for him
	var d := p - pos
	d.y = 0
	if d.length() < 1.1 and not c.big:
		p += d.normalized() * (1.1 - d.length()) * 0.8
	if p.y > -50:
		f.position.x = lerpf(f.position.x, p.x, 1.0 - exp(-8.0 * dt))
		f.position.y = p.y
		f.position.z = p.z
	if c.load:
		c.load.position = _over(f, 0.12 if c.big else 0.3)
		c.load.rotation.y = f.rotation.y


func _tick_foe(e: Dictionary, dt: float) -> void:
	var f: Figure = e.f
	f.tick_common(dt)
	e.t += dt
	f.position += e.push * dt
	e.push *= exp(-6.0 * dt)
	f.position.x = clampf(f.position.x, Land.bend(f.position.z) - Land.HALF + 0.3, Land.bend(f.position.z) + Land.HALF - 0.3)
	f.position.z = clampf(f.position.z, -land.built + 0.5, 2.0)
	if e.hp <= 0:
		if e.t > 2.6:
			f.position.y -= dt * 0.9
			f.visible = e.t < 5.0
		return
	var to := pos - f.position
	to.y = 0
	var d := to.length()
	match e.state:
		"rise":
			f.position.y = lerpf(-1.6, Land.TOP, minf(e.t / 0.7, 1.0))
			f.play_clip("Climb_Wall", 0.1, 1.5)
			if e.t > 0.7:
				e.state = "come"
		"come":
			f.position.y = Land.TOP
			f.turn_towards(to, dt, 6.0)
			for o in foes:
				var a: Vector3 = f.position - o.f.position
				if o != e and o.hp > 0 and a.length() < 1.5:
					f.position += a.normalized() * dt * 1.5
			if d > 2.1:
				f.position += to.normalized() * 2.7 * dt
				f.play_clip("Walk", 0.2, 1.7)
			else:
				e.state = "swing"
				e.t = 0.0
				e.hit = false
				f.play_action("Sword_Regular_C", 0.85, 0.15)
		"swing":
			if e.t < 0.6:
				f.turn_towards(to, dt, 3.0)
			if not e.hit and e.t > 0.96:
				e.hit = true
				if d < 2.6 and f.forward().dot(to.normalized()) > 0.3 and act != "roll" and act != "down":
					_hurt(to.normalized())
			if e.t > 1.9:
				e.state = "rest"
				e.t = 0.0
		"rest":
			f.play_clip("Sword_Idle", 0.2)
			f.turn_towards(to, dt, 4.0)
			if e.t > 0.9:
				e.state = "come"
		"hurt":
			f.position.y = Land.TOP
			if e.t > 0.7:
				e.state = "come"


func _hurt(from: Vector3) -> void:
	hp -= 18.0
	shake = 0.2
	_hud.hurt.color.a = 0.3
	_snd.hit0.play()
	hero.flash()
	if load_:
		_put_down()
	act = "down"
	act_t = 0.0
	vel = Vector3.ZERO
	if hp <= 0.0:
		hp = 60.0
		act_len = hero.play_action("Get_Up", 1.2)
		_say("", "Angada falls, and rises again.", 4.0)
	else:
		act_len = hero.play_action("Hit_Chest", 1.5) * 0.6
	hero.facing = atan2(-from.x, -from.z)


func _tick_camera(dt: float) -> void:
	if args.has("shot"):
		return
	var look := pos + Vector3(0, 1.75 + (0.5 if load_ else 0.0), 0)
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
	var dist := 6.4 + (0.8 if load_ else 0.0)
	var at := look + b * Vector3(0.7, 0.2, dist)
	var fy := maxf(land.land_y(at.x, at.z), 0.3) + 0.5
	at.y = maxf(at.y, fy)
	shake = move_toward(shake, 0.0, dt)
	var j := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake * 0.35
	cam.position = cam.position.lerp(at, 1.0 - exp(-14.0 * dt)) + j if dt < 1.0 else at
	cam.look_at(look + b * Vector3(0.7, 0, 0))


# --- pictures, films, a robot ------------------------------------------------------

const SHOTS := {
	"two": [Vector3(-0.55, 2.35, 4.6), Vector3(0.15, 2.12, -1.0), 35, Vector3(-1.05, 1, -0.2), 0.42, "Idle", 0.5, false],
	"solo": [Vector3(-0.50, 2.15, 5.20), Vector3(0.10, 1.84, -0.5), 23.5, Vector3(9, 0, 11), PI, "Idle", 0.5, false],
	"solo_near": [Vector3(0.90, 2.45, 2.70), Vector3(0.24, 2.36, -0.4), 22, Vector3(9, 0, 11), PI, "Idle", 0.5, false],
	"face": [Vector3(-0.35, 2.75, 1.75), Vector3(-0.98, 2.62, -0.2), 30, Vector3(-1.05, 1, -0.2), 0.42, "Idle", 0.5, false],
	"run": [Vector3(1.3, 3.1, 2.6), Vector3(1.0, 2.0, -5), 50, Vector3(0.3, 1, -2.2), PI + 0.35, "Jog_Fwd", 0.28, false],
	"group": [Vector3(-1.2, 2.55, 6.4), Vector3(0.35, 2.05, -4.5), 40, Vector3(-1.75, 1, -0.4), 0.75, "Idle", 0.5, false],
	# name: [camera, looks at, lens, Angada at, facing, clip, moment, carries]
	"bridge": [Vector3(-4.6, 3.1, 2.6), Vector3(4.0, 2.0, -22), 46, Vector3(-0.8, 0, -5.0), PI + 0.35, "Walk", 0.35, true],
	"hero": [Vector3(-2.4, 1.6, -7.8), Vector3(0.1, 1.5, -3.6), 40, Vector3(0.3, 0, -4), PI + 0.5, "Idle", 0.5, false],
	"rama": [Vector3(4.2, 3.1, -3.4), Vector3(8.8, 3.1, 2.3), 38, Vector3(-3, 0, 9), PI, "Idle", 0.2, false],
	"play": [Vector3(3.4, 3.7, 17.6), Vector3(0.2, 1.5, 2), 52, Vector3(1.4, 0, 11.5), PI + 0.1, "Jog_Fwd", 0.25, false],
	"hill": [Vector3(-3.4, 1.7, -30.5), Vector3(0.9, 2.9, -20), 50, Vector3(9, 0, 11), PI, "Idle", 0.2, false],
	"fight": [Vector3(6.4, 2.7, -42.5), Vector3(4.9, 1.7, -48.5), 48, Vector3(5.0, 0, -47.0), PI + 0.1, "Sword_Regular_C", 0.74, false],
}


func _shot() -> void:
	var s: Array = SHOTS[args.shot]
	pos = Vector3(s[3].x, maxf(s[3].y, land.floor_y(s[3].x, s[3].z)), s[3].z)
	hero.position = pos
	hero.facing = s[4]
	if args.shot == "fight":
		foes_came = true
		for i in 3:
			var p: Vector3 = [Vector3(5.2, 0, -49.0), Vector3(3.3, 0, -50.2), Vector3(7.0, 0, -51)][i]
			var f := _person("rakshasa", p, atan2(pos.x - p.x, pos.z - p.z), i + 1)
			f.hold(Props.spiked_club(), "R", Transform3D(Basis(), Vector3(0, 0.09, 0.02)))
			f.anim.play(["Hit_Chest", "Sword_Regular_C", "Walk"][i])
			f.anim.seek([0.25, 0.4, 0.3][i], true)
			f.anim.pause()
	if args.shot.begins_with("solo"):
		_solo()
	if args.shot in ["two", "face"]:
		_put("rama", Vector3(0.42, 1, -4.9), 0.95)
		_put("lakshmana", Vector3(-0.42, 1, -6.0), 0.75)
		folk.rama.pose.goal.erase("bless")
		folk.jambavan.hide()
		folk.nala.hide()
		hero.pose.want("shoulder")
		hero.pose.want("hips")
		hero.pose.want("proud")
		hero.pose.head_turn = Vector2(0.35, -0.04)
		hero.pose.snap()
		hero.held.set_meta("tilt", Basis(Quaternion(Vector3.UP, Vector3(-0.42, 0.80, -0.55).normalized())))
		hero._upright.append(hero.held)
		carriers[0].load.queue_free()
		carriers[0].load = null
		folk.hanuman.pose.goal.clear()
		folk.hanuman.pose.poses.clear()
		folk.hanuman.pose.want("rest_on")
		folk.hanuman.pose.head_turn = Vector2(0.25, 0.10)
		var st := Props.stone(Vector3(0.58, 0.46, 0.5), 71)
		st.position = Vector3(0.90, 1.36, -0.04)
		st.rotation = Vector3(-0.15, 0.15, 0.05)
		add_child(st)
		for i in range(1, carriers.size()):
			carriers[i].z = -10.0 - i * 5.0
	if args.shot == "group":
		_put("rama", Vector3(2.35, 1, -0.2), -1.15)
		_put("lakshmana", Vector3(3.75, 1, -0.9), -0.85)
		_put("jambavan", Vector3(0.7, 1, -3.4), 0.1)
		folk.nala.hide()
		hero.pose.want("hips")
		hero.pose.snap()
		carriers[0].z = -3.0
		carriers[0].load.queue_free()
		carriers[0].load = Props.stone(Vector3(0.95, 0.72, 0.8), 71)
		add_child(carriers[0].load)
		for i in range(1, carriers.size()):
			carriers[i].z = -8.0 - i * 5.0
	for f in folk.values():
		f.pose.snap()
	if args.shot in ["hero", "bridge", "hill", "run"]: # keep walkers out of the lens
		for i in carriers.size():
			if i > 0:
				carriers[i].z = -16.0 - i * 6.5 if args.shot != "hill" else -40.0 - i * 3.0 + (36.0 if i % 2 else 0.0)
		carriers[0].z = -21.0 if args.shot == "hill" else -13.5
	for c in carriers:
		if args.shot in ["two", "face"] and c.big:
			continue
		_tick_carrier(c, 0.02)
		c.f.position.x = Land.bend(c.z) + c.lane
		c.f.pose.snap()
		c.f.anim.seek(fposmod(c.z * 0.37, 1.0), true)
	if args.shot == "group":
		_put("hanuman", Vector3(-3.9, 1, -2.4), 1.15)
	if args.shot in ["two", "face"]:
		_put("hanuman", Vector3(1.55, 1, -0.62), -0.72)
		folk.hanuman.anim.play("Fixing_Kneeling")
		folk.hanuman.anim.seek(1.0, true)
		folk.hanuman.anim.pause()
		folk.hanuman.pose.snap()
	hero.rotation.y = hero.facing
	hero.anim.play(s[5])
	hero.anim.seek(s[6], true)
	hero.anim.pause()
	if s[7]:
		load_ = loose[0]
		hero.held.visible = false
		hero.pose.want("carry")
		hero.pose.snap()
	var lens := CameraAttributesPractical.new() # a little blur far away, as a real lens has
	lens.dof_blur_far_enabled = true
	lens.dof_blur_far_distance = s[0].distance_to(s[1]) + 1.0
	lens.dof_blur_far_transition = 14.0 if args.shot.begins_with("solo") else 26.0
	lens.dof_blur_amount = 0.09 if args.shot.begins_with("solo") else 0.05
	cam.attributes = lens
	cam.fov = s[2]
	cam.position = s[0]
	cam.look_at(s[1])
	set_process(false)
	for i in 6:
		await get_tree().process_frame
		for c in carriers:
			if c.load:
				c.load.position = _over(c.f, 0.12 if c.big else 0.3)
				c.load.rotation.y = c.f.rotation.y
		if load_:
			load_.position = _over(hero, 0.34)
			load_.rotation = Vector3(0, hero.rotation.y + 2.6, 0)
	get_viewport().get_texture().get_image().save_png(args.get("out", "/tmp/shot.png"))
	get_tree().quit()


## The sculpted Angada (tools/sculpt/angada.py) on the stones, alone.
func _solo() -> void:
	for f in folk.values():
		f.hide()
	for i in carriers.size():
		carriers[i].z = -26.0 - i * 5.0
		if i == 0:
			carriers[0].load.hide()
	hero.hide()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://people/angada.json"))
	var s := Shape.new(null, 3)
	s.shade = 0.025
	var pt := func(i: float) -> Vector3: return Vector3(d.v[int(i)][0], d.v[int(i)][1], d.v[int(i)][2])
	for i in d.f.size():
		var f: Array = d.f[i]
		var a: Vector3 = pt.call(f[0])
		var b: Vector3 = pt.call(f[1])
		var c: Vector3 = pt.call(f[2])
		s.tri(a, b, c, (b - a).cross(c - a), Color(d.c[i][0], d.c[i][1], d.c[i][2]), Callable(), int(d.g[i]))
	var n := Node3D.new()
	var s_node: MeshInstance3D = s.node()
	n.add_child(s_node)
	add_child(n)
	n.scale = Vector3.ONE * 1.05
	n.rotation.y = 0.62
	n.position = Vector3(0, 1.0 - 0.088 * 1.05 + 0.01, -0.5)
	# the gada stands on its head beside him, his hand round the grip
	var g := Props.gada()
	n.add_child(g)
	var palm := Vector3(d.palm[0], d.palm[1], d.palm[2])
	var up := -Vector3(d.axis[0], d.axis[1], d.axis[2])
	g.basis = Basis(Quaternion(Vector3.UP, up)).scaled(Vector3.ONE * 0.88)
	g.position = palm + up * 0.10
	# the stone under his raised foot
	var st := Props.stone(Vector3(0.40, 0.36, 0.30), 71, false)
	st.rotation = Vector3(-PI / 2, 0.4, 0)
	var fl := n.to_global(Vector3(d.foot_l[0], d.foot_l[1] - 0.075, d.foot_l[2] + 0.07))
	st.position = fl - Vector3(0, 0.30 * 0.72, 0)
	add_child(st)
	var env: Environment = (land.find_children("*", "WorldEnvironment", false, false)[0] as WorldEnvironment).environment
	env.ssil_enabled = true
	env.ssil_intensity = 1.6
	env.ssil_radius = 3.0
	env.ambient_light_energy = 0.44
	env.tonemap_exposure = 0.94
	env.ambient_light_color = Color("b8b6b6")
	for sun in land.find_children("*", "DirectionalLight3D", false, false):
		if not (sun as DirectionalLight3D).shadow_enabled:
			(sun as DirectionalLight3D).light_color = Color("d8cfc8")
			continue
		(sun as DirectionalLight3D).light_angular_distance = 0.6
		(sun as DirectionalLight3D).shadow_normal_bias = 3.0
		(sun as DirectionalLight3D).directional_shadow_max_distance = 40
	for m in s_node.mesh.get_surface_count():
		var mat: Material = s_node.mesh.surface_get_material(m)
		if mat is StandardMaterial3D and mat.metallic > 0.5: # bright gold: less of the blue sky in it
			mat.metallic = 0.32
	_boulders([n.to_global(Vector3(d.foot_l[0], 0, d.foot_l[2])), n.to_global(Vector3(d.foot_r[0], 0, d.foot_r[2])), n.to_global(palm - up * -0.85)])
	var rim := DirectionalLight3D.new() # a weak warm edge against the sky
	rim.rotation_degrees = Vector3(-24, 160, 0)
	rim.light_color = Color("ffcf9c")
	rim.light_energy = 0.8
	add_child(rim)


## Round dark boulders half sunk in sand, and a deeper sea, for the pictures of one person.
func _boulders(keep: Array) -> void:
	for m in land.find_children("*", "MeshInstance3D", true, false):
		var sea: ShaderMaterial = m.material_override as ShaderMaterial
		if sea and sea.shader.resource_path.ends_with("sea.gdshader"):
			sea.set_shader_parameter("shine", 0.35)
			sea.set_shader_parameter("deep", Color(0.10, 0.215, 0.245))
			sea.set_shader_parameter("shallow", Color(0.17, 0.33, 0.35))
	var sand := Shape.new(null, 9)
	var rim := []
	for i in 22:
		var a := TAU * i / 22.0
		rim.append(Vector3(cos(a) * (9.0 + sin(i * 2.3)), 0.93, 2.6 + sin(a) * (5.4 + 0.6 * sin(i * 1.7))))
	for i in 22:
		sand.tri(Vector3(0, 1.02, 1.5), rim[i], rim[(i + 1) % 22], Vector3.UP, Color("c78a42"))
	add_child(sand.node())
	var r := RandomNumberGenerator.new()
	r.seed = 12
	var rock: StandardMaterial3D = Land.granite().duplicate() # finer, stronger speckles
	rock.uv1_scale = Vector3.ONE * 1.3
	var spots: Image = rock.albedo_texture.get_image()
	spots.decompress()
	for x in spots.get_width():
		for y in spots.get_height():
			var v := clampf((spots.get_pixel(x, y).r - 0.93) * 3.2 + 0.80, 0.45, 1.0)
			spots.set_pixel(x, y, Color(v, v, v))
	spots.generate_mipmaps()
	rock.albedo_texture = ImageTexture.create_from_image(spots)
	var kinds := []
	for i in 5:
		var b := Shape.new(null, 60 + i)
		b.shade = 0.05
		b.ball(Vector3.ZERO, Vector3(1, 0.50, 0.8), [Color("4c4646"), Color("414248"), Color("574d4a")][i % 3], Callable(), Shape.PLAIN, 0.11, 2)
		var mesh: Mesh = b.mesh()
		mesh.surface_set_material(0, rock)
		kinds.append([mesh, []])
	var set_: Array[Vector3] = []
	for i in 2600:
		var far := i > 1500
		var z := r.randf_range(-38.0, -2.4) if far else r.randf_range(-2.6, 3.9)
		var x := Land.bend(z) + r.randf_range(-Land.HALF, Land.HALF) if far else r.randf_range(-5.5, 5.5)
		var size := r.randf_range(0.26, 0.58)
		var ok := true
		for k in keep:
			ok = ok and Vector2(x - k.x, z - k.z).length() > size + 0.16
		for o in set_:
			if Vector2(x - o.x, z - o.z).length() < (size + o.y) * 0.80:
				ok = false
				break
		if not ok:
			continue
		set_.append(Vector3(x, size, z))
		kinds[i % 5][1].append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).rotated(Vector3.RIGHT, r.randf_range(-0.12, 0.12)).scaled(Vector3.ONE * size), Vector3(x, 0.93 + r.randf_range(-0.05, 0.04), z)))
	for k in kinds:
		land.many(k[0], k[1])


func _put(who: String, at: Vector3, face: float) -> void:
	folk[who].position = at
	folk[who].facing = face
	folk[who].rotation.y = face


func _film() -> void:
	pass
