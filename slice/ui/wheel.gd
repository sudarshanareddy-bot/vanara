class_name SliceWheel
extends Control
## The weapon wheel: hold the button, time nearly stops, point at a weapon and
## let go. A quick press changes back to the weapon he held before.
## New weapons join by themselves when he makes them (SliceMoves.ORDER).

const TELL := {
	"gada": ["Gada", "Heavy and slow. Breaks a guard and knocks enemies back."],
	"spear": ["Spear", "Long and quick. Keeps enemies at a distance, and can be thrown."],
	"sling": ["Sling", "Strikes from far away, or from up in a tree."],
}
const SLOW := 0.12

var hud: SliceHud
var open := false
var pick := -1
var last := "spear" ## what he held before this one
var _held := 0.0
var _down := false
var _k := 0.0
const LONG := 0.55 ## seconds held without pointing
var _pointed := false
var _point := Vector2.ZERO
var _now := ""


# ------------------------------------------------------------------ what is on it; the medicine wheel answers otherwise
func button() -> String:
	return "s_wheel"


func pressed() -> bool:
	return hud.level.hero.me.fights and Input.is_action_just_pressed(button()) and not hud.level.gifts.aiming()


func items() -> Array:
	return hud.level.hero.weapons()


## Does holding the button on, without pointing, mean something of its own?
func holds() -> bool:
	return false


func long_hold() -> void:
	pass


func _pointing() -> bool:
	return Input.get_vector("s_aim_left", "s_aim_right", "s_aim_up", "s_aim_down").length() > 0.4 or Input.get_vector("s_left", "s_right", "s_up", "s_down").length() > 0.4


func held() -> String:
	return hud.level.hero.weapon


func choose(id: String) -> void:
	hud.level.hero.equip(id)


func tap() -> void:
	if SliceKeys.pad: # there is no row of numbers there: each press takes the next
		hud.level.hero._cycle(1)
	else:
		hud.level.hero.equip(last)


func numbers() -> bool:
	return true


func picture(id: String) -> String:
	return id


## How many are left, or -1 when they are not counted.
func count(id: String) -> int:
	return {"spear": hud.level.hero.spears, "bow": hud.level.hero.arrows}.get(id, -1)


func tell(id: String) -> Array:
	return TELL.get(id, [SliceMoves.KIT[id].name, SliceBag.recipe(id).get("tell", "")])


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _input(ev: InputEvent) -> void:
	if open and ev is InputEventMouseMotion:
		_point = (_point + ev.relative).limit_length(90.0)


func _process(dt: float) -> void:
	var lv := hud.level
	if lv == null or lv.hero == null:
		return
	var real := dt / maxf(Engine.time_scale, 0.01)
	var h := lv.hero
	if held() != _now:
		if _now in items() and held() in items():
			last = _now
		_now = held()
	var may: bool = lv.mode == "play" and not get_tree().paused and not h.dead and (h.input_enabled or open)
	if may and not lv.wheel_open and pressed():
		if items().size() < 2 and not holds():
			return tap() # nothing to choose from: at once
		_down = true
		_held = 0.0
		_point = Vector2.ZERO
		_pointed = false
	if _down:
		_held += real
		if not may:
			_close(false)
		elif not Input.is_action_pressed(button()):
			if open:
				_close(true)
			else:
				_down = false
				tap()
		elif holds() and _held > LONG and not _pointed:
			_close(false) # held on without pointing at anything
			long_hold()
		elif not open and _held > 0.17 and items().size() > 1:
			open = true
			pick = items().find(held())
			h.input_enabled = false
	if open:
		var stick := Input.get_vector("s_aim_left", "s_aim_right", "s_aim_up", "s_aim_down")
		if stick.length() < 0.4:
			stick = Input.get_vector("s_left", "s_right", "s_up", "s_down")
		var way := stick * 90.0 if SliceKeys.pad else _point
		if way.length() > 30.0:
			_pointed = true
			var least := INF
			for i in items().size():
				var off := absf(way.angle_to(_way(i)))
				if off < least:
					least = off
					if pick != i:
						pick = i
						lv.audio.play("click", -14.0)
		for i in items().size(): # or by its number
			if open and numbers() and Input.is_action_just_pressed("s_weapon%d" % (i + 1)):
				pick = i
				_close(true)
	if open:
		lv.wheel_open = true
	_k = move_toward(_k, 1.0 if open else 0.0, real * 9.0)
	visible = _k > 0.0
	if visible:
		queue_redraw()


func _close(take: bool) -> void:
	var h := hud.level.hero
	_down = false
	if open:
		open = false
		h.input_enabled = true
		if take and pick >= 0:
			choose(items()[pick])
		hud.level.wheel_open = false


func _way(i: int) -> Vector2:
	return Vector2.UP.rotated(TAU * i / items().size())


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(SliceUi.SHADE, 0.38 * _k))
	var c := size * 0.5
	var n := items().size()
	var out := 190.0 * (0.85 + 0.15 * _k)
	var each := TAU / n
	for i in n:
		var on := i == pick
		var mid := _way(i).angle()
		var pts := PackedVector2Array()
		var r1 := out + (14.0 if on else 0.0)
		for q in 25:
			pts.append(c + Vector2.from_angle(mid - each * 0.5 + 0.03 + (each - 0.06) * q / 24.0) * r1)
		for q in 25:
			pts.append(c + Vector2.from_angle(mid + each * 0.5 - 0.05 - (each - 0.10) * q / 24.0) * 74.0)
		draw_colored_polygon(pts, Color(SliceUi.LEAF_LIT if on else SliceUi.SHADE, (0.96 if on else 0.82) * _k))
		pts.append(pts[0])
		draw_polyline(pts, Color(SliceUi.RED if on else SliceUi.GOLD, (1.0 if on else 0.5) * _k), 2.4 if on else 1.6, true)
		var at := c + _way(i) * (r1 + 74.0) * 0.5
		SliceUi.draw_icon(self, picture(items()[i]), at, 104.0 if on else 84.0, Color(1, 1, 1, _k))
		var n_left := count(items()[i])
		if n_left >= 0:
			hud._badge(self, at + Vector2(30, 28), n_left, _k)
		if not SliceKeys.pad and numbers():
			SliceUi.draw_glyph(self, "s_weapon%d" % (i + 1), c + _way(i) * (r1 - 4.0), 17, _k)
	draw_circle(c, 66.0, Color(SliceUi.SHADE, 0.9 * _k), true, -1.0, true)
	draw_arc(c, 66.0, 0, TAU, 64, Color(SliceUi.GOLD, 0.6 * _k), 1.6, true)
	if not SliceKeys.pad and _point.length() > 8.0:
		draw_circle(c + _point * 0.55, 6.0, Color(SliceUi.GOLD, _k), true, -1.0, true)
	else:
		SliceUi.divider(self, c + Vector2(0, -2), 40.0, Color(SliceUi.GOLD, _k), 12.0)
	if pick >= 0:
		var id: String = items()[pick]
		var t: Array = tell(id)
		var y := c.y + out + 56.0
		var w := SliceUi.line_width(t[0], hud.font_title, 40)
		var w2 := SliceUi.line_width(t[1], hud.font_body, 24)
		SliceUi.veil(self, Rect2(c.x - w2 * 0.5 - 90, y - 32, w2 + 180, 92), 0.74 * _k)
		SliceUi.draw_line(self, Vector2(c.x - w * 0.5, y), t[0], hud.font_title, 40, Color(SliceUi.GOLD, _k))
		SliceUi.draw_line(self, Vector2(c.x - w2 * 0.5, y + 38), t[1], hud.font_body, 24, Color(SliceUi.IVORY, _k))
