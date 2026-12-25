class_name SlicePace
extends Node
## Watches how long each picture takes, and writes down the slow moments, so that
## a playtest shows by itself where the game drops. The list is slow_moments.txt,
## beside the game (or in its save folder, if that place may not be written to).
##   A line: when, level, place, how long, what took the time, what was going on.

const SLOW := 26.0 ## milliseconds: under 40 pictures a second
const MOST := 400 ## lines in one sitting

static var laps := {} ## what the level spent on each of its parts in this frame, in microseconds
static var _at := 0

var main: Node
var said: Array[String] = []
var frames := 0
var slow := 0
var worst := 0.0
var _sum := 0.0
var _last := 0
var _built := 0.0
var _quiet := 0.0
var _path := ""
var _run := {} ## a stretch of slow pictures, told in one line
var _level := ""


static func begin() -> void:
	laps.clear()
	_at = Time.get_ticks_usec()


static func lap(name_: String) -> void:
	var now := Time.get_ticks_usec()
	laps[name_] = now - _at
	_at = now


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -1000 # before everything else: one whole picture lies between two calls
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)


func _process(_dt: float) -> void:
	var now := Time.get_ticks_usec()
	var ms := (now - _last) / 1000.0
	_last = now
	var lv: SliceLevel = main.level
	if lv == null or lv.mode != "play" or main.paused or not get_window().has_focus():
		_quiet = 1.5
		_close()
		return
	var built := _pipelines()
	var fresh := built - _built
	_built = built
	_quiet -= ms / 1000.0
	if _quiet > 0.0:
		return
	frames += 1
	_sum += ms
	_ease(ms / 1000.0)
	if ms < SLOW:
		if not _run.is_empty():
			_run.calm += 1
			if _run.calm > 20:
				_close()
		return
	slow += 1
	worst = maxf(worst, ms)
	if _run.is_empty():
		_run = {"ms": 0.0, "many": 0, "calm": 0, "sum": 0.0}
	_run.calm = 0
	_run.many += 1
	_run.sum += ms
	if ms > _run.ms:
		_run.ms = ms
		_run.tells = _tells(lv, fresh)


## When the graphics card alone needs longer than a sixtieth of a second for a
## while, the land is drawn a little coarser (never under four fifths, signs and
## words stay sharp), and finer again as soon as there is room.
var _card := 0.0
var _wait := 4.0
func _ease(secs: float) -> void:
	if main._testing or SliceLevel.quality < 1:
		return
	var vp := get_viewport()
	_card = lerpf(_card, RenderingServer.viewport_get_measured_render_time_gpu(vp.get_viewport_rid()), 0.04)
	_wait -= secs
	if _wait > 0.0 or _card <= 0.0:
		return
	var now := vp.scaling_3d_scale
	var to := now
	if _card > 15.0:
		to = maxf(0.8, now - 0.1)
	elif _card < 9.5:
		to = minf(1.0, now + 0.1)
	if absf(to - now) > 0.01:
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR if to > 0.99 else Viewport.SCALING_3D_MODE_FSR
		vp.scaling_3d_scale = to
		_wait = 6.0


## What the machine and the game were busy with in the picture just gone.
func _tells(lv: SliceLevel, fresh: float) -> String:
	var rid := get_viewport().get_viewport_rid()
	var parts: Array = laps.keys()
	parts.sort_custom(func(a, b): return laps[a] > laps[b])
	var most := []
	for p in parts.slice(0, 3):
		most.append("%s %.1f" % [p, laps[p] / 1000.0])
	var near := 0
	for x in lv.demons:
		if is_instance_valid(x) and x.position.distance_to(lv.hero.position) < 25.0:
			near += 1
	var step := ""
	for m in lv.missions:
		if m.entered and not m.done:
			step = m.id
	return "%s  at %d,%d  step %s%s%s | %s | card %.1f at %d%%, drawing calls %d, new looks prepared %d, memory %d MB | rakshasas near %d, weapon %s, moving %s" % [lv.plan.id, lv.hero.position.x, lv.hero.position.z, step if step else "none",
		", boss" if lv.boss_started else "", ", scene" if lv.hero.mounted else "", ", ".join(most), RenderingServer.viewport_get_measured_render_time_gpu(rid), int(get_viewport().scaling_3d_scale * 100.0), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), int(fresh),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576, near, lv.hero.weapon, lv.hero.mover.state]


func _pipelines() -> float:
	var n := 0.0
	for m in [Performance.PIPELINE_COMPILATIONS_CANVAS, Performance.PIPELINE_COMPILATIONS_MESH, Performance.PIPELINE_COMPILATIONS_SURFACE, Performance.PIPELINE_COMPILATIONS_DRAW, Performance.PIPELINE_COMPILATIONS_SPECIALIZATION]:
		n += Performance.get_monitor(m)
	return n


func _close() -> void:
	if _run.is_empty():
		return
	var line := "%s  %.0f ms%s  %s" % [Time.get_time_string_from_system(), _run.ms, "" if _run.many == 1 else " (%d slow pictures, %.0f ms each)" % [_run.many, _run.sum / _run.many], _run.tells]
	_run = {}
	said.append(line)
	if said.size() <= MOST:
		_write(line)


func _write(line: String) -> void:
	if main._testing and not "pace" in OS.get_cmdline_user_args():
		return
	if _path == "":
		_path = _open()
	var f := FileAccess.open(_path, FileAccess.READ_WRITE)
	if f:
		f.seek_end()
		f.store_line(line)


func _open() -> String:
	var head := "\nVanara %s, %s, %s, %s, window %s, graphics %d\n" % [ProjectSettings.get_setting("application/config/version", ""), Time.get_datetime_string_from_system(), RenderingServer.get_video_adapter_name(), OS.get_processor_name(), get_window().size, SliceLevel.quality]
	for p in [OS.get_executable_path().get_base_dir().path_join("slow_moments.txt") if OS.has_feature("template") else "", "user://slow_moments.txt"]:
		if p == "":
			continue
		var f := FileAccess.open(p, FileAccess.READ_WRITE) if FileAccess.file_exists(p) else FileAccess.open(p, FileAccess.WRITE)
		if f:
			f.seek_end()
			f.store_string(head)
			return p
	return "user://slow_moments.txt"


func _exit_tree() -> void:
	_close()
	if frames > 600 and _path != "":
		_write("Together: %d pictures, %.1f ms each, %d slow ones, the slowest %.0f ms" % [frames, _sum / frames, slow, worst])
