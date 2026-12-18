class_name Player
extends Ent
## Angada, the hero. Moves in any direction, jumps and double jumps, fights
## with a 3-hit gada combo, rolls, slams, slides down mud, leaps across river
## stones, swings on branches by his tail, hides in trees and throws stones.

const SPEED := 235.0
const GRAV := 1350.0

var vel := Vector2.ZERO
var face := Vector2(0, 1)
var vz := 0.0
var jumps := 0
var hp := 5
var max_hp := 5
var inv := 0.0          # invulnerable after a hit
var atk := 0.0          # attack animation timer
var atk_cd := 0.0
var combo := 0
var combo_t := 0.0
var roll := 0.0
var roll_cd := 0.0
var walk := 0.0
var sq := 1.0
var flash := 0.0
var carry := false      # carrying a stone overhead
var leap := {}          # automatic leap or mighty leap in progress
var swing := {}         # tail swing in progress
var hidden_in: Ent = null
var snared := 0.0
var snare_mash := 0
var poison := 0.0
var poison_tick := 0.0
var regen := 0.0
var smoke := 0.0        # resin smoke: enemies can't see you
var shield := 0.0
var shrink := 0.0
var stance := 0.0
var tree_club := 0.0
var slam := false
var dead_t := 0.0
var cds := {}           # power cooldowns
var power_i := 0
var revive_used := false
var step_t := 0.0
var style := {}
var weapon_flash := 0.0
var last_input_mouse := false


func setup() -> void:
	super.setup()
	radius = 12.0
	style = Game.char_style("angada")
	max_hp = 5 + Game.bhakti_level() - 1 + int(Game.progress.get("blessings", 0))
	hp = max_hp


func is_airborne() -> bool:
	return z > 2.0 or not leap.is_empty() or not swing.is_empty()


func visible_to_enemies() -> bool:
	return hidden_in == null and smoke <= 0.0 and shrink <= 0.0 and not dead


func move_input() -> Vector2:
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if v == Vector2.ZERO and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not world.ui_blocking():
		var to: Vector2 = world.get_global_mouse_position() - position + Vector2(0, elev)
		if to.length() > 12.0:
			v = to.normalized()
	return v


func tick(dt: float) -> void:
	for k in cds.keys():
		cds[k] = maxf(0.0, cds[k] - dt)
	inv = maxf(0.0, inv - dt)
	flash = maxf(0.0, flash - dt)
	atk = maxf(0.0, atk - dt)
	atk_cd = maxf(0.0, atk_cd - dt)
	combo_t = maxf(0.0, combo_t - dt)
	roll_cd = maxf(0.0, roll_cd - dt)
	smoke = maxf(0.0, smoke - dt)
	shield = maxf(0.0, shield - dt)
	shrink = maxf(0.0, shrink - dt)
	stance = maxf(0.0, stance - dt)
	tree_club = maxf(0.0, tree_club - dt)
	weapon_flash = maxf(0.0, weapon_flash - dt)
	sq = lerpf(sq, 1.0, minf(1.0, dt * 10.0))
	if dead:
		dead_t += dt
		if dead_t > 1.6:
			world.respawn_player()
		return
	_status(dt)
	if snared > 0.0:
		snared -= dt
		if Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("roll"):
			snare_mash += 1
			sq = 0.8
			if snare_mash >= 6:
				snared = 0.0
				world.toast("You bite through the net!", 1.5)
		return
	if not leap.is_empty():
		_do_leap(dt)
		return
	if not swing.is_empty():
		_do_swing(dt)
		return
	if hidden_in:
		_hidden(dt)
		return
	_actions()
	_movement(dt)


func _status(dt: float) -> void:
	if poison > 0.0:
		poison -= dt
		poison_tick += dt
		if poison_tick > 3.0:
			poison_tick = 0.0
			hurt(1, position, 0.0, "poison")
	if regen > 0.0:
		var before := int(regen / 2.0)
		regen -= dt
		if int(regen / 2.0) < before and hp < max_hp:
			hp += 1
			world.fx.text(position + Vector2(0, -80 - elev), "+1", Color("ff9a3a"))


func _actions() -> void:
	if Input.is_action_just_pressed("jump"):
		if not is_airborne():
			var sw: Ent = world.nearest_ent(position, 80.0, func(e): return e.data.get("type") == "swing" and e.active)
			if sw:
				start_swing(sw)
				return
			vz = 430.0
			jumps = 1
			sq = 1.25
			Sfx.play("jump")
		elif jumps < 2:
			vz = 400.0
			jumps = 2
			sq = 1.25
			Sfx.play("jump", 1.25)
			world.fx.burst(position + Vector2(0, -elev - z), Color("fff4d0"), 6, 90.0)
	if Input.is_action_just_pressed("attack") and not world.ui_blocking():
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			var to: Vector2 = world.get_global_mouse_position() - (position + Vector2(0, -elev))
			if to.length() > 4:
				face = to.normalized()
			last_input_mouse = true
		else:
			last_input_mouse = false
		if carry:
			_throw()
		elif z > 30.0 and not slam:
			slam = true
			vz = -900.0
		else:
			_attack()
	if Input.is_action_just_pressed("roll") and roll_cd <= 0.0 and not is_airborne():
		roll = 0.38
		roll_cd = 0.65
		inv = maxf(inv, 0.38)
		Sfx.play("swing", 0.7)
	if Input.is_action_just_pressed("use"):
		var target: Ent = world.focus
		if target:
			target.interact()
	if Input.is_action_just_pressed("weapon_next"):
		cycle_weapon(1)
	if Input.is_action_just_pressed("weapon_prev"):
		cycle_weapon(-1)
	if Input.is_action_just_pressed("power"):
		use_power()
	if Input.is_action_just_pressed("power_next"):
		var owned := Game.owned_powers()
		if owned.size() > 0:
			power_i = (power_i + 1) % owned.size()
			world.toast("Power: " + Game.POWER_INFO[owned[power_i]].name, 1.4)
	for i in 3:
		if Input.is_action_just_pressed("med%d" % (i + 1)):
			use_med(i)


func _movement(dt: float) -> void:
	var t: Terrain = world.terrain
	var k := t.kind(position)
	var mv := move_input()
	if roll > 0.0:
		roll -= dt
		vel = face * 430.0
	elif k == Terrain.MUD and z < 2.0:
		# mud slope: slide downhill (down the screen), steer left and right
		vel.y = minf(vel.y + 700.0 * dt, 520.0)
		vel.x = lerpf(vel.x, mv.x * 260.0, minf(1.0, dt * 4.0))
		if mv.y < -0.5:
			vel.y = maxf(vel.y - 900.0 * dt, 120.0)
		face = Vector2(vel.x * 0.3, 1).normalized()
	else:
		var spd := SPEED * (0.55 if k == Terrain.VINE else 1.0) * (0.85 if carry else 1.0) * (1.15 if shrink > 0 else 1.0)
		var target := mv * spd
		vel = vel.lerp(target, minf(1.0, dt * (14.0 if mv != Vector2.ZERO else 18.0)))
		if mv.length() > 0.1:
			face = mv.normalized()
	# auto-leap across water
	if not is_airborne() and mv.length() > 0.3 and roll <= 0.0:
		var ahead := position + mv.normalized() * 22.0
		if t.kind(ahead) == Terrain.WATER:
			if _try_auto_leap(mv.normalized()):
				return
	# jump physics
	if z > 0.0 or vz != 0.0:
		vz -= GRAV * dt
		z += vz * dt
		if z <= 0.0:
			z = 0.0
			vz = 0.0
			jumps = 0
			sq = 0.7
			if slam:
				slam = false
				world.shockwave(position, 95.0, 2 + _dmg_bonus(), self)
				world.shake(0.25)
				Sfx.play("thud")
	var moved: Vector2 = world.move_body(self, vel * dt, is_airborne() and z > 24.0)
	if moved.length() > 0.5:
		walk += moved.length() * 0.09
		step_t += moved.length()
		if step_t > 46.0 and z <= 0.0:
			step_t = 0.0
			Sfx.play("step")
	elev = lerpf(elev, t.elev(position), minf(1.0, dt * 12.0))
	# jump into a tree to hide
	if z > 26.0 and vz < 0.0:
		var tr: Ent = world.nearest_ent(position, 44.0, func(e): return e.data.get("type") == "tree" and e.can_hide())
		if tr:
			hidden_in = tr
			position = tr.position
			z = 0.0
			vz = 0.0
			jumps = 0
			Sfx.play("swing", 0.5)
			world.toast("Hidden in the tree. Strike to pounce, move to climb down.", 2.2)


func _hidden(_dt: float) -> void:
	position = hidden_in.position
	if Input.is_action_just_pressed("attack"):
		var e: Ent = world.nearest_ent(position, 190.0, func(x): return x.hostile() and x.active and not x.dead)
		var dest := position + face * 60.0
		if e:
			dest = e.position
		hidden_in = null
		leap = {"from": position, "to": dest, "t": 0.0, "d": 0.4, "h": 70.0, "pounce": e}
		Sfx.play("jump", 0.8)
		return
	var mv := move_input()
	if mv.length() > 0.5 or Input.is_action_just_pressed("jump"):
		var out := position + (mv.normalized() if mv.length() > 0.5 else face) * 52.0
		hidden_in = null
		leap = {"from": position, "to": out, "t": 0.0, "d": 0.3, "h": 40.0}


func _try_auto_leap(dir: Vector2) -> bool:
	var t: Terrain = world.terrain
	var best: Ent = null
	var bd := 1e9
	for e in world.ents:
		if e.data.get("type") != "stepstone" or not e.active:
			continue
		var to: Vector2 = e.position - position
		var d := to.length()
		if d > 20.0 and d < 200.0 and to.normalized().dot(dir) > 0.55 and d < bd:
			bd = d
			best = e
	var dest := Vector2.INF
	if best:
		dest = best.position
	else:
		# land on the far bank if it is close
		for dist in range(60, 200, 12):
			var q := position + dir * dist
			if t.walkable_kind(t.kind(q)) and t.kind(q) != Terrain.HIGH:
				dest = q
				break
	if dest == Vector2.INF:
		return false
	leap = {"from": position, "to": dest, "t": 0.0, "d": 0.45, "h": 55.0}
	Sfx.play("jump", 0.9)
	return true


func _do_leap(dt: float) -> void:
	leap.t += dt / leap.d
	var tt := minf(1.0, leap.t)
	position = leap.from.lerp(leap.to, tt)
	z = sin(tt * PI) * leap.h
	walk += dt * 6.0
	elev = lerpf(elev, world.terrain.elev(position), minf(1.0, dt * 10.0))
	if tt >= 1.0:
		z = 0.0
		sq = 0.7
		var pounce: Variant = leap.get("pounce")
		leap = {}
		if pounce and is_instance_valid(pounce):
			pounce.hit(3 + _dmg_bonus(), position, 200.0)
			world.shake(0.2)
			Sfx.play("hit")
		if world.terrain.kind(position) == Terrain.WATER and not _on_stone():
			# fell short: back to the last safe spot
			Sfx.play("splash")
			world.fx.burst(position, Color("9adcf5"), 12, 160.0)
			hurt(1, position, 0.0, "water")
			position = world.last_safe
		else:
			world.last_safe = position


func _on_stone() -> bool:
	return world.nearest_ent(position, 34.0, func(e): return e.data.get("type") == "stepstone") != null


func start_swing(sw: Ent) -> void:
	var to := sw.position + Vector2(float(sw.p("dx", 260)), float(sw.p("dy", 0)))
	swing = {"from": position, "to": to, "pivot": sw.position, "t": 0.0}
	Sfx.play("swing")
	world.toast("Tail swing!", 1.0)


func _do_swing(dt: float) -> void:
	swing.t += dt / 0.85
	var tt := minf(1.0, swing.t)
	position = swing.from.lerp(swing.to, tt) + Vector2(0, sin(tt * PI) * 40.0)
	z = 26.0 + (1.0 - sin(tt * PI)) * 26.0
	if tt >= 1.0:
		z = 0.0
		swing = {}
		sq = 0.7
		world.last_safe = position


func weapon() -> Dictionary:
	## The weapon in Angada's hands (from data/catalog.json "weapons").
	var all: Dictionary = Game.catalog.get("weapons", {})
	var id := str(Game.progress.get("weapon", "gada"))
	if not all.has(id) or not Game.owns_weapon(id):
		id = "gada"
	var w: Dictionary = all.get(id, {"name": "Gada", "kind": "melee", "dmg": 1})
	w = w.duplicate()
	w.id = id
	return w


func cycle_weapon(step: int) -> void:
	var owned := Game.owned_weapons()
	if owned.size() <= 1:
		world.toast("You only have your gada. Craft more weapons at a workbench [C].", 2.2)
		return
	var i := owned.find(str(Game.progress.get("weapon", "gada")))
	i = posmod(i + step, owned.size())
	Game.progress.weapon = owned[i]
	Game.save_progress()
	var w := weapon()
	Sfx.play("click")
	world.toast("%s  (%s)" % [w.name, "ranged" if w.kind == "ranged" else "melee"], 1.2)
	weapon_flash = 0.6


func _aim_dir() -> Vector2:
	## Mouse players aim at the cursor; keyboard and gamepad players shoot where Angada faces.
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or last_input_mouse:
		var to: Vector2 = world.get_global_mouse_position() - (position + Vector2(0, -elev - 30))
		if to.length() > 4:
			return to.normalized()
	return face


func _attack() -> void:
	if atk_cd > 0.0:
		return
	var w := weapon()
	if str(w.get("kind", "melee")) == "ranged" and tree_club <= 0.0:
		_shoot(w)
		return
	combo = (combo + 1) % 3 if combo_t > 0.0 else 0
	combo_t = 0.55
	atk = 0.26
	atk_cd = float(w.get("cooldown", 0.22)) if combo < 2 else float(w.get("cooldown", 0.22)) + 0.18
	var heavy := combo == 2
	var dmg := int(w.get("dmg", 1)) + (1 if heavy else 0)
	var reach := float(w.get("reach", 34.0))
	var r := float(w.get("radius", 44.0)) * (1.27 if heavy else 1.0)
	var knock := (220.0 if heavy else 120.0) * float(w.get("knock", 1.0))
	if tree_club > 0.0:
		dmg += 2
		reach = 50.0
		r = 70.0
	Sfx.play("swing", 1.2 if not heavy else 0.8)
	var n: int = world.damage_area(position + face * reach, r, dmg, self, knock)
	if n > 0:
		Sfx.play("hit")
		if heavy:
			world.shake(0.15)
	if heavy and w.get("shockwave", false):
		world.shockwave(position + face * reach, 110.0, 1, self)
	# break boulders/gates with heavy hits
	if heavy:
		var b: Ent = world.nearest_ent(position + face * reach, 60.0, func(e): return e.data.get("type") == "decor" and e.p("breakable", false))
		if b:
			b.hit(dmg, position)


func _shoot(w: Dictionary) -> void:
	var dir := _aim_dir()
	face = dir
	atk = 0.22
	atk_cd = float(w.get("cooldown", 0.5))
	world.projectile(position + Vector2(0, -elev - 34) + dir * 14.0, dir * float(w.get("speed", 560.0)), int(w.get("dmg", 2)), self, str(w.get("shot", "stone")))
	Sfx.play("swing", 1.5)


func _dmg_bonus() -> int:
	return int(weapon().get("dmg", 1)) - 1


func _throw() -> void:
	carry = false
	var dmg := 3
	world.projectile(position + Vector2(0, -elev - 50), face * 520.0, dmg, self, "stone")
	Sfx.play("swing")
	atk = 0.2


func use_med(i: int) -> void:
	var ids := ["sap", "neem", "resin"]
	var names := ["Banyan sap", "Neem paste", "Sal resin"]
	var inv_d: Dictionary = Game.progress.inventory
	if int(inv_d.get(ids[i], 0)) <= 0:
		world.toast("No %s. Gather it from a %s tree." % [names[i], ["banyan", "neem", "sal"][i]], 2.0)
		return
	inv_d[ids[i]] = int(inv_d[ids[i]]) - 1
	match i:
		0:
			regen = 6.0
			world.toast("Banyan sap: wounds close slowly", 1.6)
		1:
			poison = 0.0
			snared = 0.0
			world.toast("Neem paste: poison cured", 1.6)
		2:
			smoke = 6.0
			world.fx.burst(position, Color("cfc8c0"), 20, 120.0)
			world.toast("Resin smoke: enemies lose sight of you", 1.6)
	Sfx.play("pickup", 0.8)


func use_power() -> void:
	var owned := Game.owned_powers()
	if owned.is_empty():
		world.toast("No powers yet. Finish missions and earn Bhakti to unlock them.", 2.2)
		return
	power_i = power_i % owned.size()
	var pw: String = owned[power_i]
	if cds.get(pw, 0.0) > 0.0:
		return
	cds[pw] = Game.POWER_INFO[pw].cd
	Sfx.play("power")
	match pw:
		"tree_club":
			tree_club = 7.0
			world.toast("You tear up a young tree!", 1.4)
		"shield":
			shield = 4.0
		"boulder":
			world.projectile(position + Vector2(0, -elev - 60), face * 420.0, 5, self, "boulder")
		"shrink":
			shrink = 6.0
		"leap":
			var dest := position + face * 300.0
			for d in range(300, 40, -20):
				var q := position + face * d
				if world.terrain.walkable_kind(world.terrain.kind(q)):
					dest = q
					break
			leap = {"from": position, "to": dest, "t": 0.0, "d": 0.8, "h": 150.0}
		"grip":
			var e: Ent = world.nearest_ent(position, 90.0, func(x): return x.hostile() and not x.dead)
			if e:
				e.hit(4, position, 420.0, "grip")
				world.shake(0.2)
			else:
				cds[pw] = 0.5
		"rally":
			world.spawn_allies(position, 2)
			world.toast("Vanaras, to me!", 1.4)
		"stance":
			stance = 5.0
			world.toast("Unmoving stance", 1.2)
		"thunder":
			world.shockwave(position, 150.0, 5, self)
			world.fx.lightning(position + Vector2(0, -elev))
			world.shake(0.4)
			Sfx.play("thunder")
		"feather":
			poison = 0.0
			snared = 0.0
			shield = maxf(shield, 3.0)
			world.toast("Garuda's feather frees you", 1.4)


func hurt(dmg: int, from: Vector2, knock := 160.0, kind := "") -> void:
	if dead or inv > 0.0 or roll > 0.0:
		return
	if hidden_in and kind != "poison":
		return
	if shield > 0.0 and kind != "poison":
		world.fx.text(position + Vector2(0, -90 - elev), "blocked", Color("ffd24a"))
		return
	if kind == "poison_bite":
		poison = 9.0
	if kind == "net":
		snared = 3.5
		snare_mash = 0
		Sfx.play("snare")
		world.toast("Caught in a net! Mash attack to break free", 2.0)
		return
	hp -= dmg
	inv = 0.9
	flash = 0.25
	sq = 0.75
	Sfx.play("hurt")
	world.shake(0.15)
	if stance <= 0.0 and knock > 0.0:
		var dir := (position - from).normalized()
		if dir == Vector2.ZERO:
			dir = -face
		world.move_body(self, dir * knock * 0.18, false)
	if hp <= 0:
		if Game.has_power("sanjeevani") and not revive_used:
			revive_used = true
			hp = max_hp
			inv = 2.0
			world.toast("The Sanjeevani blessing revives you!", 2.0)
			world.fx.burst(position, Color("8cf06a"), 24, 200.0)
			return
		hp = 0
		dead = true
		dead_t = 0.0
		carry = false


func heal(n: int) -> void:
	hp = mini(max_hp, hp + n)


func _draw() -> void:
	if hidden_in:
		return
	Look.shadow(self, Vector2(0, -elev), 15.0, z)
	var pose := {
		"face": face, "walk": walk, "moving": vel.length() > 30.0 and z <= 2.0,
		"flash": flash > 0.0 or (inv > 0.0 and int(inv * 20.0) % 2 == 0 and inv < 0.8),
		"sq": sq, "carry": carry, "scale": 0.6 if shrink > 0.0 else 1.0,
		"roll": (roll / 0.38) if roll > 0.0 else 0.0, "dead": dead_t if dead else 0.0,
		"ouch": dead or flash > 0.0,
	}
	var w := weapon()
	pose.weapon = str(w.get("look", "gada"))
	if w.has("weapon_color"):
		pose.weapon_color = w.weapon_color
	if tree_club > 0.0:
		pose.weapon = "tree"
	if atk > 0.0:
		var prog := 1.0 - atk / 0.26
		var base := -2.2 if combo < 2 else -2.8
		pose.arm = base + prog * (2.6 if combo < 2 else 3.4)
	elif snared > 0.0:
		pose.arm = -1.6
	pose.air = z > 2.0 and roll <= 0.0
	draw_figure(style, pose)
	if carry:
		Look.prop(self, feet() + Vector2(0, -92), "pebble", 1.4)
	if shield > 0.0:
		draw_arc(feet() + Vector2(0, -32), 38, 0, TAU, 32, Color(1, 0.85, 0.3, 0.8), 3.0, true)
		draw_circle(feet() + Vector2(0, -32), 36, Color(1, 0.9, 0.4, 0.15))
	if smoke > 0.0:
		for i in 6:
			draw_circle(feet() + Vector2(sin(Game.clock * 2 + i) * 22, -20 - i * 6), 14, Color(0.85, 0.82, 0.78, 0.35))
	if snared > 0.0:
		for i in 5:
			draw_line(feet() + Vector2(-18 + i * 9, -70), feet() + Vector2(-14 + i * 7, 0), Color("6b8a2a"), 2.0)
	if stance > 0.0:
		draw_arc(feet(), 22, 0, TAU, 20, Color("e0662b"), 3.0, true)
