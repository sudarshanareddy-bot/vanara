class_name Enemy
extends Ent
## Every enemy and boss. How each one fights comes from data/catalog.json
## (enemy_variants and boss_variants): health, speed, weapon, and its "ai":
##   charge  - runs at you in a straight line (boars, elephants, chariots)
##   lunge   - hides, then strikes from close range (snakes, crocodiles)
##   melee   - walks up and hits (spies, soldiers, ghouls)
##   ranged  - keeps its distance and throws or shoots (archers, raiders)
##   caster  - teleports and throws fire (sorcerers)
##   support - stays back and makes others stronger (drummers)
## Bosses use "patterns", a list of special attacks they cycle through.

var info := {}
var style := {}
var is_boss := false
var hp := 4
var max_hp := 4
var speed := 140.0
var dmg := 1
var face := Vector2(-1, 0)
var vel := Vector2.ZERO
var walk := 0.0
var st := "idle"
var st_t := 0.0
var flash := 0.0
var home := Vector2.ZERO
var cd := 0.0
var dead_t := 0.0
var surrendered := false
var spared := false
var solid_t := 0.0       # bosses: vulnerable window
var smoke_form := false
var pattern_i := 0
var target_pos := Vector2.ZERO
var leap_from := Vector2.ZERO
var buffed := 0.0
var noticed := false
var alpha := 1.0
var lifetime := -1.0     # summoned illusions vanish after a while


func setup() -> void:
	super.setup()
	is_boss = data.get("type") == "boss"
	var vname := str(p("variant", "spy"))
	info = Game.variant_info("boss" if is_boss else "enemy", vname)
	style = Game.char_style(str(info.get("look", vname)))
	max_hp = int(data.get("hp", info.get("hp", 4)))
	hp = max_hp
	speed = float(info.get("speed", 140))
	dmg = int(info.get("dmg", 1))
	radius = float(info.get("radius", 14.0)) * float(style.get("scale", 1.0))
	home = position
	st = "hide" if info.get("ai", "") == "lunge" else "idle"
	st_t = randf()
	cd = randf_range(0.5, 1.5)


func hostile() -> bool:
	return not dead and not spared and not surrendered


func tick(dt: float) -> void:
	flash = maxf(0.0, flash - dt)
	buffed = maxf(0.0, buffed - dt)
	if dead:
		dead_t += dt
		if dead_t > 1.2 and not removed:
			removed = true
			visible = false
		return
	if lifetime > 0.0:
		lifetime -= dt
		if lifetime <= 0.0:
			_die(true)
			return
	if surrendered:
		st_t += dt
		return
	var pl: Player = world.player
	var to := pl.position - position
	var d := to.length()
	var sees := pl.visible_to_enemies() and d < float(info.get("sight", 340.0))
	if sees and not noticed:
		noticed = true
	if not sees and noticed and not pl.visible_to_enemies():
		noticed = false   # lost track of the hidden player
	st_t += dt
	cd -= dt
	if is_boss:
		_boss(dt, pl, to, d)
	else:
		match str(info.get("ai", "melee")):
			"charge": _charge(dt, pl, to, d, sees)
			"lunge": _lunge(dt, pl, to, d, sees)
			"ranged": _ranged(dt, pl, to, d, sees)
			"caster": _caster(dt, pl, to, d, sees)
			"support": _support(dt, pl, to, d, sees)
			_: _melee(dt, pl, to, d, sees)
	if vel.length() > 5.0:
		var moved: Vector2 = world.move_body(self, vel * dt, false)
		walk += moved.length() * 0.09
		if absf(vel.x) > 5.0:
			face = Vector2(signf(vel.x), 0)
	elev = world.terrain.elev(position)


func _speed() -> float:
	return speed * (1.3 if buffed > 0.0 else 1.0)


func _wander(dt: float) -> void:
	if position.distance_to(home) > 60.0:
		vel = (home - position).normalized() * _speed() * 0.4
	else:
		vel = Vector2(sin(st_t * 0.7 + home.x), cos(st_t * 0.5 + home.y)) * _speed() * 0.25


func _melee(dt: float, pl: Player, to: Vector2, d: float, sees: bool) -> void:
	if st == "windup":
		vel = Vector2.ZERO
		if st_t > 0.35:
			st = "strike"
			st_t = 0.0
			if d < 58.0 and absf(pl.z) < 30.0:
				pl.hurt(dmg + (1 if buffed > 0.0 else 0), position, 180.0, str(info.get("hit_kind", "")))
		return
	if st == "strike":
		if st_t > 0.3:
			st = "idle"
		return
	if sees or (noticed and d < 200.0):
		var avoid := Vector2.ZERO
		for e in world.ents:
			if e != self and e is Enemy and not e.dead and e.position.distance_to(position) < 40.0:
				avoid += (position - e.position).normalized()
		if d > 44.0:
			vel = (to.normalized() + avoid * 0.6).normalized() * _speed()
		else:
			vel = Vector2.ZERO
			if cd <= 0.0:
				st = "windup"
				st_t = 0.0
				cd = float(info.get("rate", 1.2))
				face = Vector2(signf(to.x), 0) if to.x != 0 else face
	else:
		_wander(dt)


func _charge(dt: float, pl: Player, to: Vector2, d: float, sees: bool) -> void:
	match st:
		"idle":
			_wander(dt)
			if sees and cd <= 0.0:
				st = "aim"
				st_t = 0.0
				target_pos = to.normalized()
		"aim":
			vel = Vector2.ZERO
			face = Vector2(signf(target_pos.x), 0) if target_pos.x != 0 else face
			if st_t > 0.55:
				st = "run"
				st_t = 0.0
				target_pos = (pl.position - position).normalized()
		"run":
			vel = target_pos * _speed() * 2.6
			if d < radius + 18.0 and pl.z < 25.0:
				pl.hurt(dmg, position, 260.0)
			if st_t > 0.9:
				st = "idle"
				cd = 1.4
				st_t = 0.0


func _lunge(dt: float, pl: Player, to: Vector2, d: float, sees: bool) -> void:
	match st:
		"hide":
			vel = Vector2.ZERO
			if sees and d < 130.0:
				st = "rise"
				st_t = 0.0
		"rise":
			if st_t > 0.4:
				st = "strike"
				st_t = 0.0
				target_pos = to.normalized()
		"strike":
			vel = target_pos * 420.0 if st_t < 0.2 else Vector2.ZERO
			if st_t < 0.25 and d < 34.0 and pl.z < 20.0:
				pl.hurt(dmg, position, 120.0, "poison_bite" if info.get("poison", false) else "")
				st_t = 0.25
			if st_t > 0.8:
				st = "back"
				st_t = 0.0
		"back":
			vel = (home - position).normalized() * 120.0 if position.distance_to(home) > 8.0 else Vector2.ZERO
			if st_t > 1.2:
				st = "hide"


func _ranged(dt: float, pl: Player, to: Vector2, d: float, sees: bool) -> void:
	if not sees:
		_wander(dt)
		return
	var want := float(info.get("range", 230.0))
	if d < want - 60.0:
		vel = -to.normalized() * _speed() * 0.8
	elif d > want + 40.0:
		vel = to.normalized() * _speed() * 0.7
	else:
		vel = vel.lerp(Vector2.ZERO, minf(1.0, dt * 6.0))
	face = Vector2(signf(to.x), 0) if to.x != 0 else face
	if cd <= 0.0:
		cd = float(info.get("rate", 1.8))
		world.projectile(position + Vector2(0, -elev - 40), (pl.position - position).normalized() * float(info.get("shot_speed", 320.0)), dmg, self, str(info.get("projectile", "arrow")))


func _caster(dt: float, pl: Player, to: Vector2, d: float, sees: bool) -> void:
	_ranged(dt, pl, to, d, sees)
	if sees and st_t > 3.5:
		st_t = 0.0
		world.fx.burst(position, Color("8a4ac8"), 14, 120.0)
		var a := randf() * TAU
		var dest := pl.position + Vector2(cos(a), sin(a)) * 220.0
		if world.terrain.walkable_kind(world.terrain.kind(dest)):
			position = dest
		world.fx.burst(position, Color("8a4ac8"), 14, 120.0)


func _support(dt: float, pl: Player, to: Vector2, d: float, sees: bool) -> void:
	if sees and d < 180.0:
		vel = -to.normalized() * _speed() * 0.6
	else:
		_wander(dt)
	if cd <= 0.0:
		cd = 2.0
		for e in world.ents:
			if e is Enemy and e != self and not e.dead and e.position.distance_to(position) < 260.0:
				e.buffed = 2.5
		world.fx.ring(position, 260.0, Color("e0402a"))


# ------------------------------------------------------------------ bosses
func _boss(dt: float, pl: Player, to: Vector2, d: float) -> void:
	var patterns: Array = info.get("patterns", ["slam"])
	solid_t = maxf(0.0, solid_t - dt)
	match st:
		"idle":
			# chase for a moment, then start the next special attack
			if d > 70.0:
				vel = to.normalized() * _speed()
			else:
				vel = Vector2.ZERO
				if cd <= 0.0:
					cd = 1.0
					st = "windup"
					st_t = 0.0
			if st_t > 1.8:
				st = str(patterns[pattern_i % patterns.size()])
				pattern_i += 1
				st_t = 0.0
				target_pos = pl.position
				leap_from = position
				vel = Vector2.ZERO
		"windup":
			vel = Vector2.ZERO
			if st_t > 0.45:
				if d < 70.0 + radius:
					pl.hurt(dmg, position, 220.0)
				st = "idle"
				st_t = 0.4
		"slam":
			# leap up and crash down where the player was: a shockwave you must jump over
			var tt := minf(1.0, st_t / 0.85)
			position = leap_from.lerp(target_pos, tt)
			z = sin(tt * PI) * 140.0
			if tt >= 1.0:
				z = 0.0
				world.boss_wave(position, 170.0, dmg, self)
				world.shake(0.35)
				Sfx.play("thud")
				solid_t = 1.6
				st = "tired"
				st_t = 0.0
		"tired":
			vel = Vector2.ZERO
			if st_t > 1.6:
				st = "idle"
				st_t = 0.0
		"smoke":
			# turn to smoke and re-form behind the player
			smoke_form = true
			alpha = maxf(0.25, 1.0 - st_t * 2.0)
			vel = Vector2.ZERO
			if st_t > 0.9:
				var back := pl.position - pl.face * 90.0
				if world.terrain.walkable_kind(world.terrain.kind(back)):
					position = back
				smoke_form = false
				alpha = 1.0
				st = "windup"
				st_t = 0.0
		"hurl":
			vel = Vector2.ZERO
			if st_t > 0.5 and cd <= 0.0:
				cd = 0.35
				var base := (pl.position - position).angle()
				for k in [-0.25, 0.0, 0.25]:
					world.projectile(position + Vector2(0, -elev - 70), Vector2.from_angle(base + k) * 330.0, dmg, self, str(info.get("projectile", "rock")))
			if st_t > 1.6:
				st = "idle"
				st_t = 0.0
		"clones", "summon":
			vel = Vector2.ZERO
			if st_t > 0.6:
				var n := 2 if st == "clones" else int(info.get("summon_count", 2))
				var kind := "illusion" if st == "clones" else str(info.get("summon", "spy"))
				for i in n:
					world.spawn_enemy(kind, position + Vector2.from_angle(randf() * TAU) * 90.0, 10.0 if st == "clones" else -1.0)
				world.fx.burst(position, Color("ffd24a"), 20, 180.0)
				st = "idle"
				st_t = 0.0
		"charge":
			if st_t < 0.5:
				vel = Vector2.ZERO
				target_pos = (pl.position - position).normalized()
			elif st_t < 1.4:
				vel = target_pos * _speed() * 3.0
				if d < radius + 20.0 and pl.z < 30.0:
					pl.hurt(dmg, position, 300.0)
			else:
				solid_t = 1.0
				st = "tired"
				st_t = 0.6
		"shadow":
			# a grabbing circle where the player stands: get out or stand in tree shade
			vel = Vector2.ZERO
			if st_t < 0.05:
				world.fx.ring(target_pos, 60.0, Color("2a3a8a"), 1.0)
			if st_t > 1.0:
				var safe: bool = world.nearest_ent(pl.position, 70.0, func(e): return e.data.get("type") == "tree") != null
				if pl.position.distance_to(target_pos) < 60.0 and not safe:
					pl.snared = 1.5
					pl.snare_mash = 3
					world.toast("Your shadow is seized! Stand in tree shade!", 1.6)
				st = "idle"
				st_t = 0.0
		"whirl":
			vel = Vector2.ZERO
			if d < 380.0 and pl.z < 10.0 and pl.stance <= 0.0:
				world.move_body(pl, (position - pl.position).normalized() * 110.0 * dt, false)
			if st_t > 2.2:
				solid_t = 1.2
				st = "tired"
				st_t = 0.4
		"rings":
			vel = Vector2.ZERO
			if st_t > 0.4 and cd <= 0.0:
				cd = 0.7
				world.boss_wave(position, 220.0, dmg, self)
			if st_t > 2.2:
				solid_t = 1.0
				st = "tired"
				st_t = 0.4
		"dive":
			var tt2 := minf(1.0, st_t / 1.3)
			z = sin(tt2 * PI) * 260.0
			alpha = 1.0
			position = leap_from.lerp(target_pos, tt2)
			if tt2 >= 1.0:
				z = 0.0
				world.boss_wave(position, 120.0, dmg + 1, self)
				solid_t = 1.4
				st = "tired"
				st_t = 0.0
		"invisible":
			alpha = 0.12
			vel = to.normalized() * _speed() * 0.6
			if st_t > 2.0:
				alpha = 1.0
				st = "hurl"
				st_t = 0.4
		_:
			st = "idle"


func boss_vulnerable() -> bool:
	if not info.get("needs_opening", false):
		return not smoke_form and st != "dive"
	return solid_t > 0.0 or st == "tired"


func hit(n: int, from: Vector2, knock: float = 0.0, kind := "") -> bool:
	if dead or spared or not active:
		return false
	if surrendered:
		# striking someone who surrendered breaks the warrior's code
		world.add_bhakti(-10, "You struck a foe who surrendered")
		_die()
		return true
	if is_boss and not boss_vulnerable():
		world.fx.text(position + Vector2(0, -100 - elev), "no effect", Color("ffffff"))
		return false
	if info.get("armor_front", false) and kind != "grip" and kind != "thunder":
		var from_dir := (from - position).normalized()
		if from_dir.dot(face) > 0.4:
			world.fx.text(position + Vector2(0, -90 - elev), "blocked!", Color("ffffff"))
			Sfx.play("click")
			return false
	hp -= n
	flash = 0.15
	world.fx.burst(position + Vector2(0, -30 - elev), Color("fff4d0"), 6, 140.0)
	if knock > 0.0 and not is_boss:
		world.move_body(self, (position - from).normalized() * knock * 0.15, false)
	if st == "hide":
		st = "back"
	noticed = true
	if hp <= 0:
		if info.get("nonlethal", false):
			surrendered = true
			hp = 0
			world.toast(str(info.get("yield_text", "He gives up!")), 2.5)
			world.on_enemy_down(self)
		else:
			_die()
	elif info.get("surrender", false) and not is_boss and hp <= 1 and randf() < float(info.get("surrender_chance", 0.35)):
		surrendered = true
		vel = Vector2.ZERO
		world.toast("The rakshasa throws down his weapon. Spare him: press E", 2.4)
		world.on_enemy_down(self)
	return true


func _die(silent := false) -> void:
	dead = true
	dead_t = 0.0
	vel = Vector2.ZERO
	if not silent:
		world.fx.burst(position + Vector2(0, -20 - elev), Color("c9c2b8"), 12, 160.0)
		Sfx.play("thud", 1.2)
		if not surrendered:
			world.on_enemy_down(self)
		if randf() < float(info.get("drop_iron", 0.3)) and not info.get("animal", false):
			world.spawn_pickup("iron", position)
	surrendered = false


func interact_label() -> String:
	return "Spare" if surrendered and not spared and not dead else ""


func interact() -> void:
	if surrendered and not spared:
		spared = true
		world.add_bhakti(15, "Mercy to a foe who surrendered, as Rama taught")
		Sfx.play("bhakti")
		var tw := create_tween()
		tw.tween_property(self, "modulate:a", 0.0, 1.0)
		tw.tween_callback(_vanish)


func _vanish() -> void:
	removed = true
	visible = false


func _draw() -> void:
	if removed:
		return
	if world.edit_mode and not active:
		modulate.a = 0.5
	Look.shadow(self, Vector2(0, -elev), radius + 4.0, z)
	var pose := {"face": face, "walk": walk, "moving": vel.length() > 20.0, "flash": flash > 0.0,
		"dead": dead_t if dead else 0.0, "ouch": dead}
	if st == "windup" or st == "aim":
		pose.arm = -2.4
	elif st == "strike" or st == "run":
		pose.arm = 0.4
	if surrendered:
		pose.arm = -1.5
		pose.weapon = "none"
	if st == "hide":
		pose.rise = 0.0
	elif st == "rise" or st == "strike":
		pose.rise = 1.0
	var c := Color(1, 1, 1, alpha)
	modulate = c if not (world.edit_mode and not active) else Color(1, 1, 1, 0.5)
	if info.get("animal", false):
		Look.animal(self, feet(), str(info.get("look", "boar")), style, pose)
	else:
		Look.stick(self, feet(), style, pose)
	if smoke_form:
		for i in 7:
			draw_circle(feet() + Vector2(sin(Game.clock * 3 + i) * 26, -30 - i * 9), 18, Color(0.4, 0.4, 0.4, 0.4))
	if is_boss and solid_t > 0.0 and info.get("needs_opening", false):
		draw_arc(feet() + Vector2(0, -40 * float(style.get("scale", 1.0))), 30.0 * float(style.get("scale", 1.0)), 0, TAU, 24, Color("ffd24a"), 3.0, true)
	if st == "windup" or st == "aim" or st == "rise":
		draw_string(ThemeDB.fallback_font, feet() + Vector2(-4, -80 * float(style.get("scale", 1.0))), "!", HORIZONTAL_ALIGNMENT_CENTER, -1, 26, Color("e0402a"))
	if surrendered:
		draw_string(ThemeDB.fallback_font, feet() + Vector2(-20, -82), "mercy", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("2b1d14"))
	if buffed > 0.0:
		draw_arc(feet() + Vector2(0, -30), 24, 0, TAU, 16, Color("e0402a"), 2.0, true)
	draw_editor_marks()
