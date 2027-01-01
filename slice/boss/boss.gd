class_name SliceBoss
extends SliceDemon
## The boss kit. A boss is a file of numbers (slice/boss/<name>.json: stages,
## moves, arena) and, when he has a power of his own, a small script on top of
## this one (slice/boss/vikata.gd is the first).
##
## A move has a "kind". For each kind there is a function _go_<kind>() that
## starts it. While it runs, _on_<state>() is called every frame. A new power is
## therefore: one line in the file, one _go_ and perhaps one _on_ function.
##
## Built in: swing (a chain of blows), slam (a marked circle, then an opening),
## rush (a marked lane; stone in the way leaves him dazed), coals (burning
## coals thrown at whoever keeps away or sits up high).
##
## The rules every boss keeps:
##   each blow is announced by a mark on the ground that fills up, and he stops
##   turning a moment before it lands, with a glint on his weapon;
##   after at most "open_by" moves comes one that leaves him open;
##   a stage cannot be skipped, however hard he is hit;
##   whoever falls to him starts again at the same stage, and is warned a little
##   longer each time, until he gets past it.

const LOCK := 0.24 ## seconds before a blow lands when he stops turning

signal knelt ## beaten, on his knees

var plan := {}
var stage := 0
var arena: SliceArena
var move := {}
var move_id := ""
var blow := {}
var blow_i := 0
var wind := 0.8 ## the warning of the blow under way
var marks: Array = []
var since := 0 ## moves since he was last open
var strain := 0.0 ## heavy blows wear down his footing
var opened := 0.0 ## how long this opening lasts
var ready_at := {} ## move -> when he may use it again
var aloft_t := 0.0 ## how long Angada has sat out of his reach
var quick := 1.0
var tally := {} ## what happened, for the robot player: move -> [used, hit him]
var _recent: Array = []
var _rest := 0.8
var _glint := false
var _dir := Vector3.FORWARD
var _struck := false
var _next := "" ## a move that must follow
var _clock_t := 0.0
var _leaps := false ## this slam is too far for a stride
var plant: SlicePlant ## his feet stay where they stand
var streaks: Array[SliceStreak] = []
var tread: SliceTread
var _blast := Vector3.ZERO ## his roar pushes Angada back


static func read(id: String) -> Dictionary:
	return (load("res://slice/boss/%s.json" % id) as JSON).data


## Before his body is made: what he looks like (lord.gd).
func dress_as(p: Dictionary) -> void:
	plan = p


func prepare(p: Dictionary, a: SliceArena, from_stage := 0) -> void:
	plan = p
	arena = a
	title = p.name
	max_hp = p.hp
	speed = p.speed
	stage = from_stage
	hp = max_hp * plan.stages[stage].from
	quick = plan.stages[stage].get("quick", 1.0) * (1.0 - 0.07 * mini(arena.falls, 3))
	_next = plan.stages[stage].get("opener", "")
	summons_done = stage
	cd = 0.6


## Shares of his health at which a new stage starts, for the bar on screen.
func marks_on_bar() -> Array:
	return plan.stages.slice(1).map(func(s): return s.from)


func tick(dt: float) -> void:
	if state in ["dormant", "dead"]:
		super.tick(dt)
		return
	st_t += dt
	cd -= dt
	_clock_t += dt
	refresh_space()
	strain = maxf(0.0, strain - 5.0 * dt)
	var before := position
	var h: SliceHero = level.hero
	if arena.free and state == "chase" and arena.gone():
		_goes_home(dt)
		_finish(dt, before)
		return
	var to: Vector3 = (whom() - position) * Vector3(1, 0, 1)
	var high: bool = h.position.y - position.y > 1.7 and h.mover.state != "air"
	aloft_t = aloft_t + dt if high else maxf(0.0, aloft_t - dt * 3.0)
	_every_frame(dt)
	_carry(dt, before)
	if _blast.length() > 0.5:
		h.mover.shove(_blast * dt)
		_blast *= exp(-4.0 * dt)
	if h.dead and not state in ["blink", "under"]:
		_clear_marks()
		play_clip("idle", 0.3)
	elif has_method("_on_" + state):
		call("_on_" + state, dt, to, to.length())
	_finish(dt, before)
	if arena.free and level.world.country.wet(position.x, position.z) > -0.4: # he does not wade after him
		position = before
	if state == "emerge":
		model.position.y = arena.entrance.lift if arena.entrance and arena.intro_on() else 0.0


## A sub boss whom Angada has left: home again, and a little better every second (never more than this stage began with).
func _goes_home(dt: float) -> void:
	var back: Vector3 = (arena.home - position) * Vector3(1, 0, 1)
	hp = minf(maxf(hp, max_hp * plan.stages[stage].from), hp + max_hp * 0.012 * dt)
	cd = maxf(cd, 0.5)
	if back.length() > 1.5:
		turn_towards(back, dt, 5.0)
		position += _towards(arena.home) * speed * 0.8 * dt
		play_clip("walk", 0.25, 1.0)
	else:
		turn_towards((level.hero.position - position) * Vector3(1, 0, 1), dt, 3.0)
		play_clip("idle", 0.3)


## States in which he stands and fights: his feet belong to the ground, not to the clip.
const STANDS := ["windup", "strike", "raise", "shove", "paw", "scoop", "throwing", "exposed", "volley", "hurl", "lanes", "quake", "pull", "call", "calling", "turn", "stomp"]


## What his weight does: planted feet, dust under each step, a streak behind the weapon.
func _carry(dt: float, _before: Vector3) -> void:
	if skel == null or _bodiless():
		return
	if plant == null:
		plant = SlicePlant.under(skel, level, tall() / 1.8)
		tread = SliceTread.new()
		tread.setup(level, skel, tall() / 1.8)
		for side in arms:
			streaks.append(SliceStreak.along(arms[side]))
		if arms.is_empty():
			for b in ["DEF-hand.R", "DEF-hand.L"]:
				var on := BoneAttachment3D.new()
				on.bone_name = b
				skel.add_child(on)
				streaks.append(SliceStreak.behind(on, 0.0, 0.26 / maxf(on.global_basis.get_scale().y, 0.001) * tall() / 1.8))
	plant.stands = state in STANDS and lift <= 0.05
	var near := state in ["windup", "raise", "stomp", "scoop"] and st_t > wind - 0.2 or state in ["strike", "exposed"] and st_t >= 0.0 and st_t < 0.12 and move_name in ["swing", "step", "slam"]
	for s in streaks:
		s.on = near and visible
		s.colour = SliceStreak.of_boss(plan)
	if state in ["chase", "rush"] and visible and dt > 0.0:
		var way := (position - _stood) / dt
		tread.tick(dt, position, way, true, false)
	_stood = position


var _stood := Vector3.ZERO


## Some ride, and some have no legs of their own.
func _bodiless() -> bool:
	return plan.get("route", "") == "beast" or has_node("Horse") and (get_node("Horse") as Node3D).visible


## For the boss's own script.
func _every_frame(_dt: float) -> void:
	pass


func _windup() -> float:
	return wind


# ------------------------------------------------------------------ choosing
func _on_emerge(_dt: float, to: Vector3, _dist: float) -> void:
	play_clip("idle")
	facing = atan2(to.x, to.z)
	if st_t > 0.9:
		_set_state("chase")


func _on_chase(dt: float, to: Vector3, dist: float) -> void:
	turn_towards(to, dt, 7.0)
	if summons_done < stage and _next == "" and cd <= 0.6:
		# first he shows what is new, then he calls for help
		summons_done = stage
		if plan.stages[stage].has("calls"):
			_set_state("call")
			play_action("Boss_Roar", 1.1, 0.15)
			_voice("roar", position, 0.0, 0.9)
			return
	if cd <= 0.0:
		var id := _next if _next != "" else _choose(dist)
		_next = ""
		if id != "":
			_lost_for = 0.0
			begin(id)
			return
		_lost_for += dt
		if _lost_for > 0.6 and dist < 4.0: # none of his blows fits so close: he gives ground
			position -= to.normalized() * speed * 0.7 * dt
			play_clip("walk", 0.2, -0.9)
			return
	if dist > 3.4:
		var by := _towards(whom()) if dist > 4.0 else to.normalized()
		position += by * speed * quick * dt
		play_clip("walk", 0.2, 1.25 * quick)
	else:
		play_clip("idle", 0.25)


func _on_call(_dt: float, _to: Vector3, _dist: float) -> void:
	if st_t > 1.0 and move_name != "called":
		move_name = "called"
		level.boss_summon(self)
	if st_t > 1.8:
		stop_action()
		cd = 1.2
		_set_state("chase")


var _lost_for := 0.0 ## how long he has found nothing to do


## The same blow never comes three times running. If it is all he can do from here he first
## changes his ground, and only strikes so again when that has led to nothing.
func _choose(dist: float) -> String:
	var id := _pick(dist, false)
	return id if id != "" or _lost_for < 1.4 else _pick(dist, true)


## Whether he can do this at all as things stand (arts.gd).
func _can(_m: Dictionary) -> bool:
	return true


func _pick(dist: float, again: bool) -> String:
	var s: Dictionary = plan.stages[stage]
	var best := ""
	var most := 0.0
	var due: bool = since >= int(plan.open_by)
	var out_of_reach := aloft_t > 1.6
	for id: String in s.moves:
		var m: Dictionary = plan.moves[id]
		if not _can(m) or _clock_t < ready_at.get(id, 0.0) or dist < m.near and not out_of_reach or dist > m.far:
			continue
		if not again and _recent.size() > 1 and _recent[-1] == id and _recent[-2] == id:
			continue
		if out_of_reach and m.kind == "swing":
			continue
		var want: float = s.moves[id] * (0.4 + randf())
		if _recent.size() > 0 and _recent[-1] == id:
			want *= 0.4
		if due:
			want *= 6.0 if m.has("open") or m.has("then") else 0.2
		if out_of_reach and m.kind == "coals":
			want += 7.0
		if want > most:
			most = want
			best = id
	return best


func begin(id: String) -> void:
	move_id = id
	move = plan.moves[id]
	_recent.append(id)
	since += 1
	ready_at[id] = _clock_t + move.get("every", 0.0)
	tally[id] = tally.get(id, [0, 0])
	tally[id][0] += 1
	_clear_marks()
	stop_action()
	call("_go_" + move.kind)


## He is done with this move and gathers himself.
func _over(rest := 0.45) -> void:
	_clear_marks()
	_flare(0.0)
	_rest = rest
	_set_state("recover")
	var p: Array = plan.stages[stage].pause
	cd = rest + randf_range(p[0], p[1]) * (1.6 if _helpers() > 0 else 1.0)


func _on_recover(dt: float, to: Vector3, _dist: float) -> void:
	if st_t > _rest * 0.6:
		turn_towards(to, dt, 3.0)
	if st_t > _rest:
		stop_action()
		_set_state("chase")


func _helpers() -> int:
	var n := 0
	for d in level.demons:
		if is_instance_valid(d) and d != self and d.group == group and not d.dead:
			n += 1
	return n


# ------------------------------------------------------------------ marks and warnings
func _mark(shape: String, at: Vector3, yaw: float, size: Dictionary) -> SliceMark:
	var m := SliceMark.new()
	level.add_child(m)
	m.lay(level, shape, at, yaw, size)
	marks.append(m)
	return m


func _clear_marks() -> void:
	for m in marks:
		if is_instance_valid(m):
			m.fade()
	marks.clear()


## Shared by every windup: the mark fills, he follows Angada and then commits.
func _warn(dt: float, to: Vector3, rate := 6.0) -> bool:
	var k := clampf(st_t / wind, 0, 1)
	_flare(k)
	for m in marks:
		m.fill(k)
	if not _white and parries() and st_t >= wind - SliceParry.lead():
		_white = true
		SliceParry.glint(self)
	if st_t < wind - LOCK:
		turn_towards(to, dt, rate)
	elif not _glint:
		_glint = true
		if arms.has("R") and not parries(): # red: get out of the way
			SliceBits.of(level).star(arms.R.global_transform * Vector3(0, 0.6, 0), 0.9, Color(3.0, 0.25, 0.1), 0.2)
	return st_t >= wind


## push: metres a second he is thrown back; 0 he only staggers.
func _hit_hero(amount: float, from: Vector3, push := 0.0, way := Vector3.ZERO) -> bool:
	var landed: bool = level.hero.take_hit(amount, from)
	if landed and push > 0.0:
		var off: Vector3 = way if way != Vector3.ZERO else (level.hero.position - from) * Vector3(1, 0, 1)
		_blast = (off.normalized() if off.length() > 0.05 else forward()) * push
		level.hero.knock(_blast)
		level.kick(0.45)
	if landed:
		tally[move_id][1] += 1
	return landed


# ------------------------------------------------------------------ swing: a chain of blows
## His swings flash white and can be parried; everything else is to be dodged.
func parries() -> bool:
	return state == "windup" and move_name == "swing"


var _white := false ## the flash that says so has been seen
var _parried := 0 ## blows of this swing that Angada has turned aside

## Every blow of a swing turned aside, and he stands open. Each one alone shakes his footing.
func turned_aside(clean: bool, _from: Vector3) -> void:
	_parried += 1
	strain += 24.0 if clean else 14.0
	_flare(0.0)
	_clear_marks()
	for s in streaks: # the blow is stopped, so nothing of it hangs in the air
		s.on = false
		s._rows.clear()
	play_action("Hit_Chest", 1.3, 0.04)
	_set_state("strike")
	st_t = -0.12 # a breath longer until the next one


func _go_swing() -> void:
	blow_i = 0
	_parried = 0
	_chain = _otherwise(move.blows) if move_id == _swung else move.blows
	_swung = "" if move_id == _swung else move_id
	_draw_back(_chain[0])


var _chain: Array = [] ## the blows of this swing, in the order he strikes them now
var _swung := "" ## the swing he struck as it is written the last time

## The same swing again is not the same picture again: he opens it from below or with
## a lunge. Each blow keeps its time and its weight, only a lunge is long and narrow.
func _otherwise(as_written: Array) -> Array:
	if not as_written.all(func(b): return b.clip in ["Boss_Cleave", "Boss_Back", "Boss_Hew"]):
		return as_written
	var out := as_written.duplicate(true)
	if randf() < 0.5:
		out[0].clip = "Boss_Rise" # ends high on his left: the way back follows as it is written
	else:
		out[0].clip = "Boss_Lunge"
		out[0].range += 1.0
		out[0].wide = 1.7
		if out.size() > 1 and out[1].clip == "Boss_Back": # out of the lunge it comes from the right
			out[1].clip = "Boss_Cleave"
	return out


func _draw_back(b: Dictionary) -> void:
	blow = b
	wind = b.wind / quick * randf_range(0.82, 1.24) # now quick, now held back
	_glint = false
	_white = false
	_struck = false
	move_name = "swing"
	_set_state("windup")
	_attack_clip(b.clip)
	_clear_marks()
	if b.has("wide"):
		_mark("lane", position, facing, {"far": b.range, "wide": b.wide})
	else:
		_mark("fan", position, facing, {"far": b.range, "arc": b.arc})
	_voice("growl%d" % (randi() % 2), position, -6.0, 0.62)


func _on_windup(dt: float, to: Vector3, dist: float) -> void:
	var due := _warn(dt, to)
	if not marks.is_empty():
		marks[0].turn(position, facing)
	# he steps into it, so that backing straight away is not enough
	if st_t < wind - LOCK and dist > 2.6:
		position += forward() * 2.6 * dt
	if due:
		_swing_lands(to, dist)


func _swing_lands(to: Vector3, dist: float) -> void:
	level.audio.play_at("swing2", position, 0.0, 0.7)
	_clear_marks()
	var off := rad_to_deg(forward().angle_to(to)) if dist > 0.1 else 0.0
	var above: float = absf(whom().y - position.y)
	var before: bool = absf(sin(deg_to_rad(off))) * dist < blow.wide * 0.5 + 0.2 and off < 90.0 if blow.has("wide") else off < blow.arc * 0.5
	if dist < blow.range + 0.25 and before and above < 1.5:
		if is_instance_valid(lured):
			level.gifts.lure_hit(blow.dmg)
		elif parries() and level.hero.parry.meets(self):
			return
		else:
			var had: float = level.hero.hp
			if _hit_hero(blow.dmg, position, 10.0 if blow.clip == "Boss_Hew" else 0.0) and move_name == "swing":
				level.hero.parry.struck_by(self, had - level.hero.hp)
	_set_state("strike")


func _on_strike(_dt: float, _to: Vector3, _dist: float) -> void:
	_flare(maxf(0.0, 1.0 - st_t * 4.0))
	if st_t < 0.28:
		return
	if _parried >= _chain.size():
		_parried = 0
		level.hud.toast("Every blow parried! Strike now")
		_voice("roar", position, -4.0, 1.2)
		open_up(2.2, "parry")
		return
	_after_blow()


func _after_blow() -> void:
	blow_i += 1
	if blow_i < _chain.size():
		_draw_back(_chain[blow_i])
	else:
		_over(move.get("tired", 0.8))


# ------------------------------------------------------------------ slam: a circle, then he is open
func _go_slam() -> void:
	wind = move.wind / quick * randf_range(0.85, 1.2)
	_glint = false
	var h: SliceHero = level.hero
	# where Angada is going, within the reach of his axe
	var at: Vector3 = whom() + Vector3(h.vel.x, 0, h.vel.z) * (0.0 if is_instance_valid(lured) else 0.25)
	var off: Vector3 = (at - position) * Vector3(1, 0, 1)
	target_pos = position + off.limit_length(7.0)
	target_pos.y = level.world.floor_at(target_pos + Vector3(0, 0.5, 0), 0.0, false).y
	move_name = "slam"
	_set_state("raise")
	_leaps = off.length() > 3.4
	_attack_clip("Boss_Slam")
	_mark("ring", target_pos, 0.0, {"far": move.radius})
	_voice("roar", position, -7.0, 1.25)


func _on_raise(dt: float, _to: Vector3, _dist: float) -> void:
	var to := (target_pos - position) * Vector3(1, 0, 1)
	# he goes to it, so that the axe comes down in the middle of the ring: a stride if
	# it is near, else a leap with the weapon high over his head
	var k := clampf(st_t / wind, 0, 1)
	var off_at := 0.62 if _leaps else 0.2
	if to.length() > 2.2 and k > off_at:
		position += to.normalized() * minf((to.length() - 2.2) / maxf(wind * 0.96 - st_t, 0.05), 22.0 if _leaps else 11.0) * dt
	if _leaps:
		if k > off_at and k - dt / wind <= off_at:
			SliceFx.burst(level, position, "dust", Vector3.UP, 1.2)
			level.audio.play_at("swing2", position, 0.0, 0.5)
		lift = 0.36 * tall() * sin(PI * clampf((k - off_at) / (0.97 - off_at), 0, 1))
	if _warn(dt, to, 10.0):
		lift = 0.0
		level.ground_impact(target_pos, 2.0)
		SliceFx.crack(level, target_pos, move.radius * 0.9)
		_clear_marks()
		var gap: Vector3 = level.hero.position - target_pos
		if Vector2(gap.x, gap.z).length() < move.radius and gap.y < 0.9:
			_hit_hero(move.dmg, target_pos, 13.0)
		_slam_lands()


## His weapon is in the ground.
func _slam_lands() -> void:
	open_up(move.open, "stuck")


# ------------------------------------------------------------------ shove: he will not stand and be beaten
const SHOVE := {"kind": "shove", "radius": 4.0, "dmg": 9.0, "wind": 0.7}

var _nerve := 0.0 ## blows he took while he was not open


func _throw_off() -> void:
	_nerve = 0.0
	move_id = "shove"
	move = SHOVE
	tally[move_id] = tally.get(move_id, [0, 0])
	tally[move_id][0] += 1
	_clear_marks()
	stop_action()
	wind = SHOVE.wind / quick
	_glint = true
	_set_state("shove")
	_attack_clip("Boss_Roar")
	_voice("growl1", position, 2.0, 0.6)
	_mark("ring", position, 0.0, {"far": SHOVE.radius})


func _on_shove(dt: float, to: Vector3, dist: float) -> void:
	if _warn(dt, to, 2.0):
		_clear_marks()
		level.ground_impact(position, 1.4)
		if dist < SHOVE.radius and not is_instance_valid(lured) and level.hero.position.y - position.y < 1.4:
			_hit_hero(SHOVE.dmg, position, 13.0)
		_over(0.35)


# ------------------------------------------------------------------ rush: a lane, and stone at its end
func _go_rush() -> void:
	wind = move.wind / quick
	_glint = false
	_struck = false
	move_name = "rush"
	_set_state("paw")
	_attack_clip("Boss_Paw")
	action_left = 9.0
	_mark("lane", position, facing, {"far": 24.0, "wide": move.width})
	_voice("roar", position, -8.0, 0.8)


func _on_paw(dt: float, to: Vector3, _dist: float) -> void:
	var due := _warn(dt, to, 5.0)
	marks[0].turn(position, facing)
	if due:
		_dir = forward()
		_clear_marks()
		stop_action()
		_set_state("rush")
		level.audio.play_at("swing2", position, 0.0, 0.5)


func _on_rush(dt: float, _to: Vector3, _dist: float) -> void:
	play_clip("Sprint", 0.1, 1.15)
	var left := dt
	while left > 0.0 and state == "rush":
		var h := minf(left, 1.0 / 60.0)
		left -= h
		var next: Vector3 = position + _dir * move.pace * h
		var hero: SliceHero = level.hero
		var gap: Vector3 = (hero.position - position) * Vector3(1, 0, 1)
		if not _struck and gap.length() < move.width * 0.5 + 0.7 and absf(hero.position.y - position.y) < 1.6:
			_struck = true
			var side := _dir.cross(Vector3.UP) # out of his way, to the side he stood on
			_hit_hero(move.dmg, position, 15.0, _dir * 0.55 + side * (1.0 if gap.dot(side) >= 0.0 else -1.0))
		var c: Dictionary = level.world.collide(Vector3(next.x, position.y, next.z), radius * 0.8)
		if c.n != Vector3.ZERO and _dir.dot(c.n) < -0.45:
			_crash(c)
			return
		if level.world.in_ring(next, radius).distance_to(next) > 0.02 or st_t > (1.25 if arena.free else 2.0):
			SliceFx.burst(level, position + _dir, "dust", Vector3.UP, 1.4)
			play_action("Hit_Chest", 0.7, 0.1)
			_over(move.tired)
			return
		position = next


func _crash(c: Dictionary) -> void:
	level.ground_impact(position + _dir * 1.2, 1.8)
	level.kick(0.6)
	arena.struck(c.box)
	open_up(move.open, "crash")


# ------------------------------------------------------------------ coals
func _go_coals() -> void:
	wind = move.wind / quick
	_glint = false
	blow_i = 0
	move_name = "coals"
	_set_state("scoop")
	_attack_clip("Boss_Throw")


func _on_scoop(dt: float, to: Vector3, _dist: float) -> void:
	if _warn(dt, to, 8.0):
		_set_state("throwing")


func _on_throwing(dt: float, to: Vector3, _dist: float) -> void:
	turn_towards(to, dt, 5.0)
	if blow_i < move.shots and st_t >= blow_i * 0.28:
		var from := position + Vector3(0, tall() * 0.8, 0) + forward() * 0.9
		arena.coal(from, level.hero.position + Vector3(0, 0.9, 0) + level.hero.vel * 0.25 * blow_i, move.dmg)
		level.audio.play_at("bolt", position, -6.0, 0.7)
		blow_i += 1
	if st_t > move.shots * 0.28 + 0.3:
		_over(0.5)


# ------------------------------------------------------------------ open, hurt, next stage, beaten
## The moment to strike: he takes full force for so long.
func open_up(secs: float, why: String) -> void:
	_clear_marks()
	_flare(0.0)
	since = 0
	strain = 0.0
	opened = secs
	cd = secs + 0.5
	tally["open_" + why] = tally.get("open_" + why, 0) + 1
	_set_state("exposed")
	# the clip lasts as long as he is open: when he stirs, the player's time is up
	anim.speed_scale = 1.0
	play_action({"stuck": "Boss_Stuck", "spent": "Boss_Spent", "mud": own_or("In_Mud", "Boss_Reel")}.get(why, "Boss_Reel"), 3.0 / maxf(secs, 0.5), 0.08 if why == "stuck" else 0.12)
	if stars == null:
		stars = SliceFx.daze(tall())
		add_child(stars)


func _on_exposed(dt: float, _to: Vector3, _dist: float) -> void:
	if stars:
		stars.rotation.y += dt * 5.0
	if action == "": # knocked out of the clip by a blow
		play_clip("Dizzy" if st_t < opened - 0.4 else "idle", 0.25)
	if st_t > opened:
		_end_stars()
		stop_action()
		anim.speed_scale = 1.0
		_set_state("chase")


func _end_stars() -> void:
	if stars:
		stars.queue_free()
		stars = null


func _set_state(s: String) -> void:
	super._set_state(s)
	if s in ["ridden", "chase", "held", "exposed", "rest"]:
		_flare(0.0) # no blow is coming: his edges stop burning
	if s != "exposed":
		_end_stars()


## What share of a blow reaches him now.
func _share(_from: Vector3, _power: float, _effect: String, _wear: float) -> float:
	return 1.0


func take_hit(amount: float, from: Vector3, power := 1.0, effect := "", wear := 5.0) -> void:
	if dead or state in ["dormant", "emerge", "turn", "blink", "held"]:
		return
	if state == "stunned":
		if st_t > 0.5: # any blow ends it, if nobody finishes him properly
			hp = 0.0
			die(position - from)
		return
	amount *= _share(from, power, effect, wear)
	if state == "exposed":
		amount *= plan.open_bonus
	var last: bool = stage + 1 >= plan.stages.size()
	var least: float = 0.0 if last else max_hp * plan.stages[stage + 1].from
	hp = maxf(hp - amount, least)
	hits_taken += 1
	last_hit = Time.get_ticks_msec() / 1000.0
	flash(1.0)
	if hp <= least + 0.001:
		_clear_marks()
		if last:
			_to_his_knees()
		else:
			_turn_stage()
		return
	if state != "exposed":
		_nerve += 1.0
		if _nerve >= 8.0 and state in ["chase", "recover"]:
			_throw_off()
			return
		strain += wear
		if strain >= plan.strain and not state in ["rush", "under", "sink"]:
			level.hud.toast("%s loses %s footing! Strike now" % [plan.name.get_slice(",", 0), "her" if plan.get("she", false) else "his"])
			_voice("roar", position, -4.0, 1.2)
			open_up(2.4, "strain")


func _turn_stage() -> void:
	stage += 1
	var s: Dictionary = plan.stages[stage]
	quick = s.get("quick", 1.0)
	_next = s.get("opener", "")
	enraged = stage + 1 >= plan.stages.size()
	stop_action()
	anim.speed_scale = 1.0
	_set_state("turn")
	var hushed: bool = s.get("hush", false) # he comes without a sound
	if not hushed:
		play_action("Boss_Roar", 1.15, 0.15)
		_voice("roar", position, 2.0, 0.85)
		level.kick(0.6)
	level.slow_motion(0.5, 0.35)
	if s.has("says"):
		if s.says is Array: # a voice: [who, words]
			level.hud.say(s.says[0], s.says[1], 5.0)
		else:
			level.hud.toast(s.says)
	level.on_boss_stage(stage)
	# the roar throws him back, but does not hurt
	var off: Vector3 = (level.hero.position - position) * Vector3(1, 0, 1)
	if off.length() < 5.0 and level.hero.mover.grounded() and not hushed:
		_blast = off.normalized() * 11.0


## The picture is his for a moment: he rises, he speaks, he falls.
func _portrait(dt: float, low := 0.32) -> void:
	if is_instance_valid(level.last_blow): # the film of the last blow has the picture to itself
		return
	var t := tall()
	var way: Vector3 = (level.hero.position - position) * Vector3(1, 0, 1)
	way = way.normalized() if way.length() > 0.3 else forward()
	way = way.rotated(Vector3.UP, 0.42)
	if way.angle_to((level.hero.position - position) * Vector3(1, 0, 1)) < 0.5 and level.hero.position.distance_to(position) > t: # not through Angada's ear
		way = way.rotated(Vector3.UP, 0.35)
	if level.duel: # behind him, over the field, Rama and Ravana
		way = -(level.duel.middle() - position) * Vector3(1, 0, 1)
		way = way.normalized().rotated(Vector3.UP, 0.28)
	var from := position + way * (t * 1.35 + 1.6) + Vector3(0, t * low, 0)
	from.y = maxf(from.y, level.height_at(from.x, from.z) + 0.6)
	level.frame_shot(from, position + Vector3(0, t * 0.62 + model.position.y, 0), 46.0, clampf(dt * 4.0, 0, 1), 3.2)


func _on_turn(dt: float, _to: Vector3, _dist: float) -> void:
	if st_t < 1.25:
		_portrait(dt)
	if st_t > 1.7:
		stop_action()
		cd = 0.0
		_set_state("chase")


func _to_his_knees() -> void:
	hp = 1.0
	knelt.emit()
	level.hud.words_low(true)
	stop_action()
	anim.speed_scale = 1.0
	_set_state("stunned")
	stars = SliceFx.daze(tall())
	add_child(stars)
	_voice("roar", position, -2.0, 0.7)
	level.slow_motion(0.6, 0.4)
	for d in level.demons.duplicate():
		if is_instance_valid(d) and d != self and d.group == group and not d.dead:
			d.die(Vector3.UP)


func _on_stunned(dt: float, _to: Vector3, _dist: float) -> void:
	_kneel(0.0)
	if st_t < 1.5:
		_portrait(dt, 0.24)
	if stars:
		stars.rotation.y += dt * 5.0


## Sinks to his knees and stays there, whatever hits him.
func _kneel(from: float) -> void:
	if action != "Fixing_Kneeling":
		play_action("Fixing_Kneeling", 1.6, 0.2)
		anim.seek(from, true)
		action_left = 9.0
	_hold_clip("Fixing_Kneeling", 1.6)


func _on_held(_dt: float, _to: Vector3, _dist: float) -> void:
	_kneel(1.2)
	if st_t > 4.0:
		die(Vector3.ZERO)


func die(push: Vector3, how := "") -> void:
	_clear_marks()
	_end_stars()
	if not is_instance_valid(level.last_blow):
		level.hud.words_low(false)
	super.die(push, how)
	# from his knees he topples over backwards, away from Angada
	if push.length() > 0.01:
		facing = atan2(-push.x, -push.z)
	play_action("Death01", 0.8, 0.25)
	anim.seek(0.75, true)
	action_left = 9.0
	fly = Vector3.ZERO
