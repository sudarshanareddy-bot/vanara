class_name SliceStill
extends CanvasLayer
## Behind the menu the land is not drawn anew in every picture: on the home screen the painting
## covers it, and in a pause it stands still, so one picture of it is taken and shown. A menu then
## costs next to nothing. After a change of the graphics it is drawn again and a new picture taken.

const CAP := 120 ## pictures a second a resting menu needs at most, if nothing else holds it back
const LIVE := 0.5 ## seconds the land is drawn again after a change, before it rests once more

var main: Node
var resting := "" ## "covered", "still", or "" while the land is drawn
var _pic := TextureRect.new()
var _live := 0.0
var _taking := false
var _fps := 0 ## the limit that held before


func _init() -> void:
	layer = -100 # over the land, under every word and sign
	process_mode = Node.PROCESS_MODE_ALWAYS
	_pic.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pic.visible = false
	add_child(_pic)


func _ready() -> void:
	get_viewport().size_changed.connect(again)


func _exit_tree() -> void:
	_draw_land()


## The land has changed behind the page: show it, then rest again.
func again() -> void:
	_live = LIVE
	if resting == "still":
		_draw_land()


## What the land may do now.
func wanted() -> String:
	var page: String = main.menu.page
	if page in ["", "wait"] or SliceDesk.on and not SliceDesk.trying: # behind the loading page it is prepared
		return ""
	if main.level.mode == "title":
		return "covered" if main.menu.covers() else ""
	return "still" if get_tree().paused else ""


func _process(dt: float) -> void:
	if main.film.playing(): # it sees to the land itself
		if resting != "":
			Engine.max_fps = _fps
		resting = ""
		_pic.visible = false
		return
	_live -= dt
	var want := wanted()
	if want == resting or _taking:
		return
	if want == "still":
		if _live <= 0.0:
			_take()
		return
	_draw_land()
	if want == "covered":
		get_viewport().disable_3d = true
		_rest(want)


func _rest(how: String) -> void:
	resting = how
	_fps = Engine.max_fps
	Engine.max_fps = CAP if _fps == 0 else mini(_fps, CAP)


func _draw_land() -> void:
	if resting != "":
		get_viewport().disable_3d = false
		Engine.max_fps = _fps
	resting = ""
	_pic.visible = false
	_pic.texture = null


## One picture of the land alone, without words and signs.
func _take() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_taking = true
	_draw_land()
	var vp := get_viewport()
	RenderingServer.viewport_set_disable_2d(vp.get_viewport_rid(), true)
	await RenderingServer.frame_post_draw
	RenderingServer.viewport_set_disable_2d(vp.get_viewport_rid(), false)
	_taking = false
	if wanted() != "still" or main.film.playing() or _live > 0.0:
		return
	_pic.texture = ImageTexture.create_from_image(vp.get_texture().get_image())
	_pic.visible = true
	vp.disable_3d = true
	_rest("still")
