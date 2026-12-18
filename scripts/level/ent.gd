class_name Ent
extends Node2D
## Base for everything placed in a level (trees, enemies, shrines...).
## `data` is the entity's entry in the level file; the editor changes it
## directly and calls setup() again.

var world: Node            # the World that owns this entity
var data: Dictionary = {}  # this entity's line in the level file
var tag := ""              # name used by story steps ("spies", "boss", "jambavan")
var radius := 0.0          # collision radius on the ground (0 = walk through)
var elev := 0.0            # ground height under the entity (raised plateau = cliff height)
var z := 0.0               # height in the air (jumps)
var active := true         # false = asleep until a story step wakes it
var dead := false
var removed := false


func setup() -> void:
	position = Vector2(float(data.get("x", 0)), float(data.get("y", 0)))
	tag = str(data.get("tag", ""))
	active = not bool(data.get("asleep", false))
	visible = active or world.edit_mode
	if world.terrain:
		elev = world.terrain.elev(position)
	queue_redraw()


func p(key: String, fallback: Variant = null) -> Variant:
	## Read a property from the level data, falling back to the catalog default.
	if data.has(key):
		return data[key]
	var td := Game.type_info(str(data.get("type", "")))
	return td.get("defaults", {}).get(key, fallback)


func tick(_dt: float) -> void:
	pass


func wake() -> void:
	active = true
	visible = true


func hostile() -> bool:
	return false


func interact_label() -> String:
	return ""


func interact() -> void:
	pass


func hit(_dmg: int, _from: Vector2, _knock: float = 0.0, _kind := "") -> bool:
	## Returns true if the hit landed.
	return false


func feet() -> Vector2:
	## Where to draw the feet (local coordinates): shifted up by height.
	return Vector2(0, -elev - z)


func editor_rect() -> Rect2:
	## Area the editor uses to click-select this entity (local coordinates).
	var r := maxf(radius, 22.0)
	return Rect2(Vector2(-r, -elev - r * 2.2), Vector2(r * 2, r * 2.4))


func _process(_dt: float) -> void:
	queue_redraw()


var fig: Figure3D = null   # solid 3D model (built on first draw)


func draw_figure(style: Dictionary, pose: Dictionary, animal_kind := "") -> void:
	## Draws the character as a solid 3D model. A drawing in art/char_<id>.png
	## replaces it with a flat picture instead.
	var id := str(style.get("id", ""))
	if Look.tex("char_" + id) != null:
		if animal_kind != "":
			Look.animal(self, feet(), id, style, pose)
		else:
			Look.stick(self, feet(), style, pose)
		return
	if fig != null and (fig.style != style or fig.body_kind != animal_kind):
		fig.queue_free()
		fig = null
	if fig == null:
		fig = Figure3D.new(style, animal_kind)
		add_child(fig)
	fig.pose_to(pose)
	fig.draw_on(self, feet(), bool(pose.get("flash", false)))


func draw_editor_marks() -> void:
	if world.edit_mode and tag != "":
		draw_string(ThemeDB.fallback_font, Vector2(-30, -elev + 18), "#" + tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("2b1d14"))
	if world.edit_mode and not active:
		draw_string(ThemeDB.fallback_font, Vector2(-30, -elev + 32), "(asleep)", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("6b4423"))
