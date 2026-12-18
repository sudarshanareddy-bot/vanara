class_name PropEnt
extends Ent
## Things in the world that are not characters or trees: rocks, boulders,
## stones to throw, shrines (checkpoints), sacred rocks, workbenches,
## gates and barriers, river stepping stones, swing branches, buildings,
## pickups, story zones and the level exit.

var kind := "rock"
var look_id := "rock"
var scale_f := 1.0
var lit := false
var w := 0.0
var h := 0.0
var hp := 6


func setup() -> void:
	super.setup()
	kind = str(data.get("type", "decor"))
	scale_f = float(p("scale", 1.0))
	look_id = kind
	w = float(p("w", 0))
	h = float(p("h", 0))
	match kind:
		"decor":
			look_id = str(p("variant", "temple"))
			radius = float(Game.variant_info("decor", look_id).get("radius", 0)) * scale_f
			hp = 6
		"rock": radius = 18.0 * scale_f
		"boulder": radius = 40.0 * scale_f
		"shrine": radius = 12.0
		"sacred_rock": radius = 22.0
		"bench": radius = 26.0
		"barrier":
			look_id = "barrier"
			radius = 0.0   # barriers block with their rectangle (see blocks())
		_: radius = 0.0
	lit = false


func blocks(at: Vector2, r: float) -> bool:
	## Rectangle blockers (barriers). Circle blockers use radius.
	if kind != "barrier" or not active or dead:
		return false
	var rect := Rect2(position - Vector2(w, h) / 2.0, Vector2(w, h)).grow(r)
	return rect.has_point(at)


func solid() -> bool:
	return radius > 0.0 and active and not dead and kind != "pickup"


func interact_label() -> String:
	match kind:
		"pebble": return "Pick up" if not world.player.carry else ""
		"shrine": return "Light diya" if not lit else ""
		"sacred_rock": return "Chant" if not lit else ""
		"bench": return "Craft"
	return ""


func interact() -> void:
	match kind:
		"pebble":
			world.player.carry = true
			dead = true
			visible = false
			Sfx.play("pickup", 0.7)
		"shrine":
			lit = true
			world.checkpoint(self)
			world.add_bhakti(5, "You lit a diya for Rama")
			world.story_event("light", tag)
		"sacred_rock":
			lit = true
			world.add_bhakti(8, "You chanted Rama's name at the sacred rock")
		"bench":
			world.open_crafting()


func hit(n: int, _from: Vector2, _knock: float = 0.0, _kind := "") -> bool:
	if kind == "decor" and p("breakable", false) and not dead:
		hp -= n
		world.fx.burst(position + Vector2(0, -30), Color("c9c2b8"), 10, 150.0)
		if hp <= 0:
			dead = true
			visible = false
			world.story_event("break", tag)
		return true
	return false


func tick(_dt: float) -> void:
	if kind == "pickup" and not dead:
		var pl: Player = world.player
		if pl.position.distance_to(position) < 30.0 and pl.z < 30.0:
			dead = true
			visible = false
			world.collect(str(p("variant", "mango")), self)
	elif kind == "zone" or kind == "exit":
		var pl2: Player = world.player
		var r := Rect2(position - Vector2(w, h) / 2.0, Vector2(w, h)) if w > 0.0 else Rect2(position - Vector2(60, 60), Vector2(120, 120))
		if active and r.has_point(pl2.position):
			world.story_event("reach", tag if tag != "" else kind)


func _draw() -> void:
	if dead:
		return
	match kind:
		"pickup":
			Look.shadow(self, Vector2(0, -elev), 8.0, 6.0)
			Look.pickup(self, Vector2(0, -elev), str(p("variant", "mango")))
		"stepstone":
			Look.prop(self, Vector2.ZERO, "stepstone", scale_f)
		"zone":
			if world.edit_mode:
				var r := Rect2(-Vector2(w, h) / 2.0, Vector2(w, h)) if w > 0.0 else Rect2(-Vector2(60, 60), Vector2(120, 120))
				draw_rect(r, Color(0.2, 0.5, 1.0, 0.18))
				draw_rect(r, Color(0.2, 0.4, 0.9, 0.8), false, 2.0)
		"exit":
			Look.prop(self, Vector2(0, -elev), "exit", scale_f)
		"barrier":
			if active:
				var n := maxi(1, int(maxf(w, h) / 110.0))
				for i in n:
					var off := Vector2(0, -h / 2.0 + (i + 0.5) * h / n) if h > w else Vector2(-w / 2.0 + (i + 0.5) * w / n, 0)
					Look.prop(self, off + Vector2(0, -elev), "barrier", 1.0)
				if world.edit_mode:
					draw_rect(Rect2(-Vector2(w, h) / 2.0, Vector2(w, h)), Color(0.9, 0.3, 0.1, 0.7), false, 2.0)
		"player_start":
			if world.edit_mode:
				Look.stick(self, Vector2(0, -elev), Game.char_style("angada"), {"face": Vector2(0, 1)})
				draw_string(ThemeDB.fallback_font, Vector2(-26, 18), "START", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Look.INK)
		"shrine":
			Look.shadow(self, Vector2(0, -elev), 16.0)
			Look.prop(self, Vector2(0, -elev), "shrine", scale_f, {"lit": lit})
		_:
			if radius > 0.0:
				Look.shadow(self, Vector2(0, -elev), radius + 6.0)
			Look.prop(self, Vector2(0, -elev), look_id, scale_f, data)
	if kind == "sacred_rock" and lit:
		draw_circle(Vector2(0, -elev - 20), 34, Color(1, 0.85, 0.3, 0.18))
	draw_editor_marks()


func editor_rect() -> Rect2:
	if (kind == "zone" or kind == "barrier" or kind == "exit") and w > 0.0:
		return Rect2(-Vector2(w, h) / 2.0, Vector2(w, h))
	if kind == "decor":
		var s := 120.0 * scale_f
		return Rect2(Vector2(-s, -elev - s * 1.4), Vector2(s * 2, s * 1.5))
	return super.editor_rect()
