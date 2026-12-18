class_name World
extends Node2D
## Runs one level: builds the ground and everything in it from the level
## file, moves the player and enemies, and follows the level's story steps.

signal level_won
signal request_cutscene(id: String)

const SCRIPTS := {
	"tree": preload("res://scripts/level/tree_ent.gd"),
	"enemy": preload("res://scripts/level/enemy.gd"),
	"boss": preload("res://scripts/level/enemy.gd"),
	"npc": preload("res://scripts/level/npc.gd"),
	"ally": preload("res://scripts/level/npc.gd"),
	"trap": preload("res://scripts/level/trap_ent.gd"),
}
const PROP := preload("res://scripts/level/prop_ent.gd")
const PLAYER := preload("res://scripts/level/player.gd")

var level: Dictionary = {}
var level_file := ""
var edit_mode := false
var terrain: Terrain
var layer: Node2D          # y-sorted: everything that stands on the ground
var fx: Fx
var cam: Camera2D
var player: Player
var ents: Array = []
var hud: Node              # set by main
var focus: Ent = null      # what E would use right now
var last_safe := Vector2.ZERO
var checkpoint_pos := Vector2.ZERO
var seen_tips := {}
var paused := false
var won := false
var step := 0
var step_count := {}
var step_t := 0.0
var flags := {}
var waves: Array = []
var shake_t := 0.0
var cam_ready := false
var lit_count := 0
var run_bhakti := 0
var down := {}             # tag -> number of enemies down


func load_level(data: Dictionary, file: String, editing: bool) -> void:
	level = data
	level_file = file
	edit_mode = editing
	for c in get_children():
		c.queue_free()
	ents.clear()
	terrain = Terrain.new()
	terrain.z_index = -10
	add_child(terrain)
	terrain.set_palette(Game.catalog.get("biomes", {}).get(str(level.get("biome", "kishkindha")), {}))
	terrain.build(level)
	layer = Node2D.new()
	layer.y_sort_enabled = true
	add_child(layer)
	fx = Fx.new()
	fx.world = self
	fx.z_index = 50
	add_child(fx)
	cam = Camera2D.new()
	add_child(cam)
	cam.limit_left = 0
	cam.limit_top = -int(terrain.cliff_h)
	cam.limit_right = terrain.size.x
	cam.limit_bottom = terrain.size.y
	cam.position_smoothing_enabled = false   # smoothed by hand in _process, in step with movement
	cam.make_current()
	var start := Vector2(terrain.size) / 2.0
	for e in level.get("entities", []):
		if e.get("type") == "player_start":
			start = Vector2(float(e.x), float(e.y))
		spawn_from_data(e)
	player = PLAYER.new()
	player.world = self
	player.data = {"type": "player", "x": start.x, "y": start.y}
	layer.add_child(player)
	player.setup()
	player.visible = not editing
	last_safe = start
	checkpoint_pos = start
	cam.position = start
	cam.reset_smoothing()
	step = 0
	won = false
	flags.clear()
	down.clear()
	run_bhakti = 0
	if not editing:
		_start_step()


func spawn_from_data(e: Dictionary) -> Ent:
	var t := str(e.get("type", "decor"))
	var sc: Script = SCRIPTS.get(t, PROP)
	var n: Ent = sc.new()
	n.world = self
	n.data = e
	layer.add_child(n)
	n.setup()
	ents.append(n)
	return n


func running() -> bool:
	return not edit_mode and not paused and not won and not ui_blocking()


func ui_blocking() -> bool:
	return hud != null and hud.has_method("blocking") and hud.blocking()


func _process(dt: float) -> void:
	dt = minf(dt, 1.0 / 30.0)
	if edit_mode or player == null:
		return
	if not running():
		return
	player.tick(dt)
	for e in ents:
		if e.active and not e.removed:
			e.tick(dt)
	_waves(dt)
	_update_focus()
	_story(dt)
	# camera follows the player, looking up a little when on high ground
	var target := player.position + Vector2(0, -player.elev - 30.0) + player.vel * 0.15
	cam.position = cam.position.lerp(target, 1.0 - exp(-dt * 7.0)) if cam_ready else target
	cam_ready = true
	if shake_t > 0.0 and Game.setting("screen_shake", false):
		shake_t -= dt
		cam.offset = Vector2(sin(shake_t * 90.0), cos(shake_t * 77.0)) * 5.0 * shake_t / 0.3
	else:
		cam.offset = Vector2.ZERO


func _update_focus() -> void:
	focus = null
	if player.hidden_in or player.is_airborne():
		return
	var best := 72.0
	for e in ents:
		if not e.active or e.dead and not (e is Enemy and e.surrendered):
			continue
		if e.interact_label() == "":
			continue
		var d: float = e.position.distance_to(player.position) - e.radius * 0.5
		if d < best:
			best = d
			focus = e


# ------------------------------------------------------------------ movement
func move_body(b: Ent, delta: Vector2, ignore_props: bool) -> Vector2:
	## Moves a body, sliding along cliffs, water and solid props.
	var start := b.position
	var steps := int(ceil(delta.length() / 8.0))
	if steps == 0:
		return Vector2.ZERO
	var d := delta / steps
	for i in steps:
		var tried := false
		for v in [d, Vector2(d.x, 0), Vector2(0, d.y)]:
			if v == Vector2.ZERO:
				continue
			var np: Vector2 = b.position + v
			if _free(b, b.position, np, ignore_props):
				b.position = np
				tried = true
				break
		if not tried:
			break
	return b.position - start


func _free(b: Ent, from: Vector2, to: Vector2, ignore_props: bool) -> bool:
	var r := b.radius
	var airborne := b == player and player.z > 24.0
	for off in [Vector2.ZERO, Vector2(r, 0), Vector2(-r, 0), Vector2(0, r * 0.5), Vector2(0, -r * 0.5)]:
		var a: Vector2 = from + off
		var c: Vector2 = to + off
		if not terrain.can_step(a, c):
			# jumping lets you drop down from the plateau
			if not (airborne and terrain.kind(a) == Terrain.HIGH and terrain.walkable_kind(terrain.kind(c))):
				return false
	if ignore_props:
		return true
	for e in ents:
		if e == b or e.removed:
			continue
		if e is PropEnt and e.blocks(to, r):
			return false
		var solid := false
		if e is PropEnt:
			solid = e.solid()
		elif e is TreeEnt:
			solid = e.radius > 0.0
		if solid and absf(e.elev - b.elev) < 10.0:
			var dist := to.distance_to(e.position)
			if dist < e.radius + r and dist < from.distance_to(e.position):
				return false
	return true


# ------------------------------------------------------------------ combat
func nearest_ent(at: Vector2, max_d: float, filter: Callable) -> Ent:
	var best: Ent = null
	var bd := max_d
	for e in ents:
		if e.removed or not filter.call(e):
			continue
		var d: float = e.position.distance_to(at)
		if d < bd:
			bd = d
			best = e
	return best


func damage_area(at: Vector2, r: float, dmg: int, src: Node, knock: float) -> int:
	var n := 0
	for e in ents:
		if e == src or e.removed or not e.active:
			continue
		if (e.hostile() or (e is Enemy and e.surrendered)) and e.position.distance_to(at) < r + e.radius:
			if e.hit(dmg, src.position, knock):
				n += 1
		elif e is TrapEnt and e.position.distance_to(at) < r + 30.0:
			e.hit(dmg, src.position)
		elif e is PropEnt and e.p("breakable", false) and e.position.distance_to(at) < r + 40.0:
			e.hit(dmg, src.position)
	return n


func shockwave(at: Vector2, r: float, dmg: int, src: Node) -> void:
	fx.ring(at + Vector2(0, -player.elev), r, Color("ffc34a"))
	fx.burst(at, Color("ffd070"), 16, 220.0)
	for e in ents:
		if e.hostile() and e.active and e.position.distance_to(at) < r:
			e.hit(dmg, at, 260.0, "thunder" if dmg >= 5 else "")


func boss_wave(at: Vector2, r: float, dmg: int, _src: Node) -> void:
	waves.append({"p": at, "t": 0.0, "max": r, "dmg": dmg, "hit": false})
	fx.ring(at, r, Color("8a6a5a"), 0.6)


func _waves(dt: float) -> void:
	for w in waves:
		w.t += dt
		var cur: float = w.max * minf(1.0, w.t / 0.6)
		var d := player.position.distance_to(w.p)
		if not w.hit and absf(d - cur) < 22.0 and player.z < 12.0:
			w.hit = true
			player.hurt(w.dmg, w.p, 220.0)
	waves = waves.filter(func(w): return w.t < 0.6)


func projectile(from: Vector2, vel: Vector2, dmg: int, src: Node, kind: String) -> void:
	fx.shot(from, vel, dmg, src, kind)


func spawn_enemy(variant: String, at: Vector2, life := -1.0) -> Ent:
	var d := {"type": "enemy", "variant": variant, "x": at.x, "y": at.y, "tag": "summoned"}
	var e: Enemy = spawn_from_data(d)
	e.noticed = true
	if life > 0.0:
		e.lifetime = life
	return e


func spawn_pickup(kind: String, at: Vector2) -> void:
	spawn_from_data({"type": "pickup", "variant": kind, "x": at.x, "y": at.y})


func spawn_allies(at: Vector2, n: int) -> void:
	for i in n:
		var a: Npc = spawn_from_data({"type": "ally", "variant": "vanara_soldier", "follow": true, "x": at.x - 40 + i * 80, "y": at.y + 40})
		a.life = 20.0


func on_enemy_down(e: Enemy) -> void:
	var t := e.tag
	down[t] = int(down.get(t, 0)) + 1
	if e.is_boss:
		Sfx.play("win", 0.8)
		shake(0.5)
	story_event("defeat", t)


func shake(t: float) -> void:
	shake_t = maxf(shake_t, t)


# ------------------------------------------------------------------ player support
func add_bhakti(n: int, why: String) -> void:
	var before := Game.bhakti_level()
	Game.progress.bhakti = maxi(0, int(Game.progress.bhakti) + n)
	run_bhakti += n
	toast(("+%d" % n if n > 0 else str(n)) + " Bhakti: " + why, 2.4)
	if n > 0:
		Sfx.play("bhakti")
	var after := Game.bhakti_level()
	if after > before:
		player.max_hp += after - before
		player.heal(after - before)
		var msg := "Bhakti level %d!" % after
		if Game.BHAKTI_POWERS.has(after):
			msg += " New power: " + Game.POWER_INFO[Game.BHAKTI_POWERS[after]].name
		toast(msg, 3.5)


func collect(kind: String, src: Ent) -> void:
	Sfx.play("pickup")
	var inv: Dictionary = Game.progress.inventory
	match kind:
		"mango", "fruit", "bael", "coconut":
			player.heal(1)
			fx.text(src.position + Vector2(0, -50), "+1 petal", Color("ff9a3a"))
		"blessing":
			Game.progress.blessings = int(Game.progress.get("blessings", 0)) + 1
			player.max_hp += 1
			player.heal(1)
			toast("Rama's blessing: +1 health petal", 2.4)
		"scroll":
			add_bhakti(5, "You found a lore scroll")
			var lore := str(src.p("text", ""))
			if lore != "":
				say("Lore scroll", [lore], null)
		_:
			inv[kind] = int(inv.get(kind, 0)) + 1
			fx.text(src.position + Vector2(0, -50), "+1 " + str(Game.catalog.get("items", {}).get(kind, kind)), Color("fff4d0"))
	story_event("collect", kind)


func checkpoint(e: Ent) -> void:
	checkpoint_pos = e.position + Vector2(0, 30)
	player.heal(player.max_hp)
	lit_count += 1
	toast("Diya lit. You will return here if you fall.", 2.0)
	Game.save_progress()


func respawn_player() -> void:
	player.dead = false
	player.hp = player.max_hp
	player.position = checkpoint_pos
	player.inv = 1.5
	player.z = 0.0
	player.vel = Vector2.ZERO
	last_safe = checkpoint_pos
	cam.position = checkpoint_pos
	cam.reset_smoothing()
	toast("Jambavan's voice: \"Rise, Angada. Again.\"", 2.0)


func toast(s: String, t := 3.0) -> void:
	if hud:
		hud.toast(s, t)


func say(who: String, lines: Array, npc: Node) -> void:
	if hud and lines.size() > 0:
		hud.show_dialog(who, lines, func():
			if npc and npc.has_method("on_talk_done"):
				npc.on_talk_done())
	elif npc and npc.has_method("on_talk_done"):
		npc.on_talk_done()


func open_crafting() -> void:
	if hud:
		hud.open_crafting()


# ------------------------------------------------------------------ story
func steps() -> Array:
	return level.get("story", [])


func objective() -> Array:
	var s := steps()
	if won:
		return ["Level complete!", ""]
	if step >= s.size():
		return ["", ""]
	var st: Dictionary = s[step]
	var hint := str(st.get("hint", ""))
	var when := str(st.get("when", ""))
	if when.begins_with("defeat:"):
		var tg := when.substr(7)
		var total := _count_tag(tg)
		hint += "  (%d/%d)" % [mini(total, int(down.get(tg, 0))), total]
	elif when.begins_with("survive:"):
		hint += "  (%ds)" % maxi(0, int(float(when.substr(8)) - step_t))
	elif when.begins_with("collect:"):
		var parts := when.split(":")
		var have := int(step_count.get(parts[1], 0))
		hint += "  (%d/%s)" % [have, parts[2] if parts.size() > 2 else "1"]
	return [str(st.get("objective", "")), hint]


func _count_tag(tg: String) -> int:
	var n := 0
	for e in ents:
		if e is Enemy and e.tag == tg:
			n += 1
	return n


func _start_step() -> void:
	step_t = 0.0
	step_count.clear()
	var s := steps()
	if step >= s.size():
		_win()
		return
	var st: Dictionary = s[step]
	for a in st.get("start", []):
		_action(str(a))
	if str(st.get("when", "")) == "" or str(st.get("when", "")) == "none":
		_complete_step()


func story_event(kind: String, what: String) -> void:
	if edit_mode or won:
		return
	flags[kind + ":" + what] = true
	if kind == "collect":
		step_count[what] = int(step_count.get(what, 0)) + 1


func _story(dt: float) -> void:
	var s := steps()
	if won or step >= s.size():
		return
	step_t += dt
	var when := str(s[step].get("when", ""))
	var done := false
	if when.begins_with("talk:") or when.begins_with("reach:") or when.begins_with("light:") or when.begins_with("break:"):
		done = flags.has(when)
		if when.begins_with("light:") and when.substr(6).is_valid_int():
			done = lit_count >= int(when.substr(6))
	elif when.begins_with("defeat:"):
		var tg := when.substr(7)
		var alive := 0
		for e in ents:
			if e is Enemy and e.tag == tg and e.hostile():
				alive += 1
		done = alive == 0 and _count_tag(tg) > 0
	elif when == "defeat_all":
		done = true
		for e in ents:
			if e is Enemy and e.hostile() and e.tag != "summoned":
				done = false
				break
	elif when.begins_with("survive:"):
		done = step_t >= float(when.substr(8))
	elif when.begins_with("collect:"):
		var parts := when.split(":")
		done = int(step_count.get(parts[1], 0)) >= (int(parts[2]) if parts.size() > 2 else 1)
	if done:
		_complete_step()


func _complete_step() -> void:
	var st: Dictionary = steps()[step]
	for a in st.get("then", []):
		_action(str(a))
	step += 1
	flags.clear()
	_start_step()


func _action(a: String) -> void:
	var i := a.find(":")
	var verb := a if i < 0 else a.substr(0, i)
	var arg := "" if i < 0 else a.substr(i + 1)
	match verb:
		"say": toast(arg, 3.5)
		"talk":
			var parts := arg.split("|")
			say(parts[0], Array(parts.slice(1)), null)
		"open":
			for e in ents:
				if e.tag == arg and e is PropEnt:
					e.active = false
					e.visible = false
					fx.burst(e.position, Color("8a5a30"), 16, 180.0)
		"wake":
			for e in ents:
				if e.tag == arg:
					e.wake()
			if arg == "boss":
				Sfx.play("boss")
				shake(0.4)
		"power":
			Game.grant_power(arg)
			if Game.POWER_INFO.has(arg):
				toast("New power: %s! %s (Q)" % [Game.POWER_INFO[arg].name, Game.POWER_INFO[arg].desc], 4.0)
				Sfx.play("power")
		"bhakti": add_bhakti(int(arg), "Mission complete")
		"cutscene": request_cutscene.emit(arg)
		"win": _win()


func _win() -> void:
	if won:
		return
	won = true
	Sfx.play("win")
	level_won.emit()
