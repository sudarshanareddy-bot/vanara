class_name TrapEnt
extends Ent
## Rakshasa traps: hidden spike pits, snare nets, rolling logs, poison darts,
## fire lines and illusion floors. Jump or double jump over them; strike an
## illusion floor or look for odd leaf piles to reveal a pit.

var kind := "spike"
var w := 60.0
var h := 40.0
var armed := true
var revealed := false
var t := 0.0
var log_pos := Vector2.ZERO


func setup() -> void:
	super.setup()
	kind = str(p("variant", "spike"))
	w = float(p("w", 60))
	h = float(p("h", 40))
	armed = true
	revealed = false
	log_pos = Vector2.ZERO


func _area() -> Rect2:
	return Rect2(position - Vector2(w, h) / 2.0, Vector2(w, h))


func tick(dt: float) -> void:
	t += dt
	var pl: Player = world.player
	var on_ground := pl.z < 14.0 and pl.leap.is_empty() and pl.swing.is_empty() and pl.hidden_in == null
	match kind:
		"spike":
			if not revealed and pl.position.distance_to(position) < maxf(w, h) * 0.5 + 50.0:
				pass
			if on_ground and _area().has_point(pl.position):
				revealed = true
				pl.hurt(1, position, 0.0)
				pl.position = world.last_safe
				world.fx.burst(position, Color("8a6a2a"), 12, 140.0)
		"snare":
			if armed and on_ground and pl.position.distance_to(position) < 22.0:
				armed = false
				pl.hurt(0, position, 0.0, "net")
		"log":
			# a log rolls down this lane (w x h) over and over
			var lane := float(p("length", 320))
			var period := 3.0
			var ph := fmod(t, period) / period
			log_pos = Vector2(0, -lane / 2.0 + ph * lane)
			if on_ground and (position + log_pos).distance_to(pl.position) < 30.0:
				pl.hurt(1, position + log_pos - Vector2(0, 30), 220.0)
		"darts":
			if fmod(t, 2.2) < dt and pl.position.distance_to(position) < 360.0:
				var dir := Vector2(float(p("dx", 1)), float(p("dy", 0))).normalized()
				world.projectile(position + Vector2(0, -24), dir * 380.0, 1, self, "dart")
		"fire":
			armed = fmod(t, 4.0) < 2.4
			if armed and on_ground and _area().has_point(pl.position):
				pl.hurt(1, position, 120.0)
		"illusion":
			if on_ground and _area().has_point(pl.position) and not revealed:
				revealed = true
				pl.hurt(1, position, 0.0)
				pl.position = world.last_safe
		"thorns":
			for e in world.ents:
				if e is Enemy and not e.dead and _area().has_point(e.position):
					e.speed = float(e.info.get("speed", 140)) * 0.5
					if fmod(t, 1.0) < dt:
						e.hit(1, position, 0.0)


func hit(_n: int, _from: Vector2, _knock: float = 0.0, _kind := "") -> bool:
	if kind == "illusion" or kind == "spike":
		revealed = true
		return true
	return false


func _draw() -> void:
	var loc := Vector2(0, -elev)
	Look.trap(self, loc, kind, w, h, armed, revealed or world.edit_mode)
	if kind == "log":
		var lp := loc + log_pos
		Look.ellipse(self, lp + Vector2(0, -8), 42, 14, Color("8a5a30"), 3.0)
		Look.ellipse(self, lp + Vector2(40, -8), 6, 13, Color("c8a070"), 2.4)
	if world.edit_mode:
		draw_rect(Rect2(loc - Vector2(w, h) / 2.0, Vector2(w, h)), Color(0.8, 0.2, 0.1, 0.6), false, 2.0)
		draw_string(ThemeDB.fallback_font, loc + Vector2(-w / 2.0, -h / 2.0 - 4), "trap: " + kind, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Look.INK)
	draw_editor_marks()


func editor_rect() -> Rect2:
	return Rect2(Vector2(-w, -h) / 2.0 + Vector2(0, -elev), Vector2(w, h))
