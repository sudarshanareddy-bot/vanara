class_name Npc
extends Ent
## A character you can talk to (press E). Their words are in the level file
## ("lines", one line per speech bubble), so they can be changed in the editor.
## Allies ("follow": true) walk with you and fight.

var style := {}
var face := Vector2(0, 1)
var walk := 0.0
var vel := Vector2.ZERO
var talked := false
var atk_cd := 0.0
var swing_t := 0.0
var life := -1.0


func setup() -> void:
	super.setup()
	style = Game.char_style(str(p("variant", "villager")))
	radius = 14.0 * float(style.get("scale", 1.0))


func display_name() -> String:
	var n := str(p("name", ""))
	if n == "":
		n = str(style.get("name", str(p("variant", "")).capitalize()))
	return n


func interact_label() -> String:
	if p("follow", false):
		return ""
	var lines: Array = p("lines", [])
	return "Talk" if lines.size() > 0 else ""


func interact() -> void:
	var lines: Array = p("lines", [])
	face = (world.player.position - position).normalized()
	world.say(display_name(), lines, self)


func on_talk_done() -> void:
	talked = true
	world.story_event("talk", tag)


func tick(dt: float) -> void:
	atk_cd = maxf(0.0, atk_cd - dt)
	swing_t = maxf(0.0, swing_t - dt)
	if life > 0.0:
		life -= dt
		if life <= 0.0:
			removed = true
			visible = false
			return
	if not p("follow", false):
		var pl: Player = world.player
		if pl.position.distance_to(position) < 120.0:
			face = face.lerp((pl.position - position).normalized(), minf(1.0, dt * 4.0))
		return
	# ally: find an enemy near, else follow the player
	var foe: Ent = world.nearest_ent(position, 260.0, func(e): return e.hostile() and e.active)
	var goal: Vector2 = world.player.position + Vector2(-50, 30)
	if foe:
		goal = foe.position
		if position.distance_to(foe.position) < 50.0 and atk_cd <= 0.0:
			atk_cd = 0.9
			swing_t = 0.25
			foe.hit(1, position, 80.0)
	var to := goal - position
	vel = to.normalized() * 200.0 if to.length() > 40.0 else Vector2.ZERO
	var moved: Vector2 = world.move_body(self, vel * dt, false)
	walk += moved.length() * 0.09
	if moved.length() > 0.2:
		face = moved.normalized()
	elev = world.terrain.elev(position)


func _draw() -> void:
	Look.shadow(self, Vector2(0, -elev), radius + 2.0, 0.0)
	var pose := {"face": face, "walk": walk, "moving": vel.length() > 20.0}
	if swing_t > 0.0:
		pose.arm = -2.0 + (1.0 - swing_t / 0.25) * 2.6
	if str(style.get("body", "")) != "":
		Look.animal(self, feet(), str(style.get("body")), style, pose)
	else:
		Look.stick(self, feet(), style, pose)
	if not talked and interact_label() != "" and world.player and world.player.position.distance_to(position) > 80.0:
		var b := feet() + Vector2(0, -95 * float(style.get("scale", 1.0)) + sin(Game.clock * 3.0) * 3.0)
		Look.circ(self, b, 9, Color("fffdf4"), 2.4)
		draw_string(ThemeDB.fallback_font, b + Vector2(-3, 5), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Look.INK)
	draw_editor_marks()
