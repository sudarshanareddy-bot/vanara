class_name SliceGiftNews
extends Control
## A god's power has grown, and a button now does something else: a calm card low in the picture names the button and
## what it does from now on, and stays until he has done it once. Any power, any level: SliceGifts.grow(id, step, true, news)
##   news = {"kicker": "THE ASHVINS' GIFT HAS GROWN", "button": "s_gift" (an action of keys.gd; the glyph follows keyboard
##           or pad), "does": "Change places", "was": "Call him back" (what it did until now, struck out; may be missing),
##           "how": one plain sentence, "first": the word `used()` hears when he has done it (missing: the power's id,
##           which powers.gd says whenever that power is sent)}
## After STAYS seconds the card goes; the god's sign in the corner keeps a slow ring until the first use (hud.gd _draw_gift).

const STAYS := 14.0
const THANKS := 1.1 ## seconds the card glows and fades once he has done it

var lv: SliceLevel
var alpha := 0.0
var _now: Dictionary = {}
var _queue: Array = []
var _t := 0.0
var _done := -1.0 ## counts up once he has done it
var _waits: Dictionary = {} ## power id: the word that ends its ring


func setup(level: SliceLevel) -> void:
	lv = level
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func tell(id: String, news: Dictionary) -> void:
	var n := news.duplicate()
	n.id = id
	n.first = str(n.get("first", id))
	_waits[id] = n.first
	_queue.append(n)


## He did something that a card may be waiting for.
func used(what: String) -> void:
	for id in _waits.keys():
		if _waits[id] == what:
			_waits.erase(id)
	if not _now.is_empty() and _now.first == what and _done < 0.0:
		_done = 0.0
		_t = maxf(_t, 0.4)
	_queue = _queue.filter(func(n): return n.first != what)


## The god's sign keeps its ring: this power has something new that he has not tried.
func waits(id: String) -> bool:
	return _waits.has(id)


func up() -> bool:
	return not _now.is_empty()


func _process(dt: float) -> void:
	if lv == null or not is_instance_valid(lv) or lv.hud == null:
		return
	var quiet: bool = lv.in_scene() or not lv.story.talk.is_empty() # nobody learns a button while he listens
	if _now.is_empty() and not _queue.is_empty() and not quiet:
		_now = _queue.pop_front()
		_t = 0.0
		_done = -1.0
	if _now.is_empty():
		if visible:
			visible = false
		return
	var want := 1.0
	if _done >= 0.0:
		_done += dt
		want = 0.0 if _done > THANKS * 0.45 else 1.0
	elif not quiet:
		_t += dt
		want = 0.0 if _t > STAYS else 1.0
	else:
		want = 0.0
	alpha = move_toward(alpha, want, dt * (1.6 if want > alpha else 2.4))
	if alpha <= 0.0 and (_done >= 0.0 or _t > STAYS):
		_now = {}
	visible = alpha > 0.0
	queue_redraw()


func _draw() -> void:
	if alpha <= 0.0 or _now.is_empty():
		return
	var f := SliceUi.body_font()
	var s := size
	var big := 30
	var small := 20
	var kicker := str(_now.get("kicker", "THE GIFT HAS GROWN"))
	var does := "[%s]  %s" % [_now.get("button", "s_gift"), _now.get("does", "")]
	var was := str(_now.get("was", ""))
	var how := str(_now.get("how", ""))
	var w_does := SliceUi.line_width(does, f, big)
	var w_was := SliceUi.line_width(was, f, small) if was != "" else 0.0
	var gap := 46.0 if was != "" else 0.0
	var w_line := w_was + gap + w_does
	var w := maxf(maxf(w_line, SliceUi.line_width(how, f, small)), SliceUi.line_width(kicker, f, 16)) + 150.0
	var mid := Vector2(s.x * 0.5, s.y - 250.0) # clear of the strip of moves and of the god's sign, below Angada's feet in most pictures
	var glow := clampf(1.0 - _done / THANKS, 0.0, 1.0) if _done >= 0.0 else 0.0
	SliceUi.veil(self, Rect2(mid.x - w * 0.5, mid.y - 62.0, w, 124.0), 0.8 * alpha)
	draw_line(Vector2(mid.x - w * 0.3, mid.y - 62.0), Vector2(mid.x + w * 0.3, mid.y - 62.0), Color(SliceUi.GOLD, 0.55 * alpha), 1.5, true)
	draw_line(Vector2(mid.x - w * 0.3, mid.y + 62.0), Vector2(mid.x + w * 0.3, mid.y + 62.0), Color(SliceUi.GOLD, 0.55 * alpha), 1.5, true)
	SliceUi.draw_line(self, Vector2(mid.x - SliceUi.line_width(kicker, f, 16) * 0.5, mid.y - 40.0), kicker, f, 16, Color(SliceUi.GOLD, alpha), 4)
	var x := mid.x - w_line * 0.5
	if was != "":
		SliceUi.draw_line(self, Vector2(x, mid.y), was, f, small, Color(SliceUi.IVORY, 0.5 * alpha), 4)
		draw_line(Vector2(x - 3, mid.y + 1), Vector2(x + w_was + 3, mid.y + 1), Color(SliceUi.SAFFRON, 0.9 * alpha), 2.0, true)
		var c := Vector2(x + w_was + gap * 0.5, mid.y)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-6, -7), c + Vector2(7, 0), c + Vector2(-6, 7)]), Color(SliceUi.GOLD, 0.9 * alpha))
		x += w_was + gap
	SliceUi.draw_line(self, Vector2(x, mid.y), does, f, big, Color(SliceUi.IVORY.lerp(SliceUi.GOLD, glow), alpha), 5)
	if how != "":
		SliceUi.draw_line(self, Vector2(mid.x - SliceUi.line_width(how, f, small) * 0.5, mid.y + 38.0), how, f, small, Color(SliceUi.IVORY, 0.9 * alpha), 4)
