class_name TreeEnt
extends Ent
## A tree. Each species gives something when you shake it (press E):
## fruit, medicine or wood. Jump into its canopy to hide.

var variant := "mango"
var scale_f := 1.4
var fruit := 0
var gathered := false
var shake := 0.0
var phase := 0.0


func setup() -> void:
	super.setup()
	variant = str(p("variant", "mango"))
	scale_f = float(p("scale", 1.4))
	var info := Game.variant_info("tree", variant)
	radius = float(info.get("radius", 17.0)) * scale_f / 1.4
	fruit = int(p("fruit", info.get("fruit", 0)))
	if p("on_cliff", false):
		radius = 0.0
		set_process(world.edit_mode)   # scenery: drawn once, no sway (keeps big forests fast)
	phase = position.x * 0.01
	gathered = false


func can_hide() -> bool:
	if p("on_cliff", false):
		return false
	return Game.variant_info("tree", variant).get("hide", true)


func interact_label() -> String:
	if p("on_cliff", false):
		return ""   # scenery tree on top of a cliff: out of reach
	var info := Game.variant_info("tree", variant)
	if info.get("sacred", false):
		return "Pray" if not gathered else ""
	if fruit > 0:
		return "Shake"
	if not gathered and (info.has("wood") or info.has("med")):
		return "Gather"
	return ""


func interact() -> void:
	var info := Game.variant_info("tree", variant)
	shake = 0.5
	Sfx.play("swing", 0.6)
	if info.get("sacred", false):
		gathered = true
		world.add_bhakti(10, "You prayed beneath the sacred %s" % info.get("name", "tree"))
		return
	if fruit > 0:
		fruit -= 1
		world.spawn_pickup(str(info.get("fruit_item", "mango")), position + Vector2(randf_range(-30, 30), 26))
		return
	if not gathered:
		gathered = true
		var inv: Dictionary = Game.progress.inventory
		var msg := []
		if info.has("wood"):
			var n := int(info.get("wood_n", 1))
			inv[info.wood] = int(inv.get(info.wood, 0)) + n
			for i in n:
				world.story_event("collect", str(info.wood))
			msg.append("+%d %s" % [n, Game.catalog.get("items", {}).get(info.wood, info.wood)])
		if info.has("med"):
			inv[info.med] = int(inv.get(info.med, 0)) + 1
			msg.append("+1 %s" % Game.catalog.get("items", {}).get(info.med, info.med))
		world.toast("%s: %s" % [info.get("name", variant), ", ".join(msg)], 2.2)
		world.fx.text(position + Vector2(0, -120), ", ".join(msg), Color("fff4d0"))
		Sfx.play("pickup")
		var lore := str(info.get("tip", ""))
		if lore != "" and not world.seen_tips.has(variant):
			world.seen_tips[variant] = true
			world.toast(lore, 3.5)


func tick(dt: float) -> void:
	shake = maxf(0.0, shake - dt)
	if Game.variant_info("tree", variant).get("hurts", false):
		var pl: Player = world.player
		if pl.position.distance_to(position) < radius + 16.0 and pl.z < 10.0:
			pl.hurt(1, position, 200.0)


func _draw() -> void:
	var sway := sin(Game.clock * 1.3 + phase) * 2.0 + (sin(Game.clock * 60.0) * 5.0 if shake > 0.0 else 0.0)
	var hiding: bool = world.player != null and world.player.hidden_in == self
	Look.shadow(self, Vector2(0, -elev), 30.0 * scale_f, 0.0)
	Look.tree(self, Vector2(0, -elev), variant, scale_f, sway + (sin(Game.clock * 9.0) * 1.5 if hiding else 0.0), fruit, hiding)
	if hiding:
		var c := Vector2(0, -elev - 75.0 * scale_f)
		draw_circle(c + Vector2(-5, 0), 3.2, Color.WHITE)
		draw_circle(c + Vector2(5, 0), 3.2, Color.WHITE)
		draw_circle(c + Vector2(-5, 0), 1.6, Look.INK)
		draw_circle(c + Vector2(5, 0), 1.6, Look.INK)
	draw_editor_marks()


func editor_rect() -> Rect2:
	return Rect2(Vector2(-34, -elev - 110) * scale_f / 1.4, Vector2(68, 116) * scale_f / 1.4)
