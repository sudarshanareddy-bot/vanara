extends Node
## The word "mix" beside any robot (best part=honest): how much of the playing is combat, puzzle and climbing, walking? tools/mix.sh, docs/QA.md. Goal (Reddy, 1 January): 60 percent combat, 40 percent puzzle and climbing.
## Combat: a foe who is awake within 18 m, a boss, a hunt, a step that is a fight. Puzzle: a step that asks for thinking or for climbing, or he hangs, climbs, flies, and nobody attacks him.
## Scenes and talks are not play. "stuck": the robot stands still for 15 s with no foe near; not counted, it is the robot's fault.

const FIGHTS := ["fight", "line", "defend", "stand", "bout", "seized", "chase", "vanguard", "surge"]
const THINKS := ["solve", "marks", "carry", "sneak", "escort", "gift", "remedy", "foot", "props", "span", "alike", "flight"]
const HUNTS := ["the Seizer", "guard Nala", "his tree is cut down", "two Laghus"] ## what an extra offers that is a fight

var lv: SliceLevel
var sums := {"combat": 0.0, "puzzle": 0.0, "walk": 0.0, "scene": 0.0, "stuck": 0.0}
var steps := {} ## puzzle step -> seconds the robot needed
var longest := 0.0 ## without combat
var _quiet := 0.0
var _t := 0.0
var _said := 0.0
var _still := 0.0
var _was := Vector3.ZERO


static func on(level: SliceLevel) -> void:
	var s: Node = load("res://slice/tests/mix.gd").new()
	s.lv = level
	level.get_tree().root.add_child.call_deferred(s)


func _process(dt: float) -> void:
	if not is_instance_valid(lv) or lv.mode != "play" and not lv.in_scene():
		return
	_t += dt
	if _t < 0.25:
		return
	var step: SliceTask = null
	for m in lv.missions:
		if not m.done:
			step = m
			break
	var what := _what(step)
	if lv.hero.position.distance_to(_was) > 1.5 or what in ["combat", "scene"]:
		_was = lv.hero.position
		_still = 0.0
	_still += _t
	if _still > 15.0:
		what = "stuck"
	sums[what] += _t
	if what == "puzzle" and step != null:
		steps[step.id] = steps.get(step.id, 0.0) + _t
	if what == "combat":
		_quiet = 0.0
	elif what in ["puzzle", "walk"]:
		_quiet += _t
		longest = maxf(longest, _quiet)
	_said += _t
	_t = 0.0
	if _said > 5.0: # a run that is stopped has still said how far it was
		_said = 0.0
		_say(step)


func _what(step: SliceTask) -> String:
	if not lv.story.talk.is_empty() or lv.in_scene():
		return "scene"
	if lv.stage == "boss":
		return "combat"
	for f in lv.demons:
		if is_instance_valid(f) and not f.dead and f.visible and not f.unaware() and f.position.distance_to(lv.hero.position) < (40.0 if f.state == "flee" else 18.0):
			return "combat"
	var offer := ""
	for x: SliceExtra in lv.extras:
		offer = x.offers()
		if offer != "":
			break
	if offer in HUNTS:
		return "combat"
	if step != null and step.entered and step.d.type in FIGHTS:
		return "combat"
	if offer != "" or lv.hero.mover.state in ["hang", "hoist", "vault", "fly", "perch", "limb", "swim"] or step != null and step.entered and step.d.type in THINKS:
		return "puzzle"
	return "walk"


## A person needs longer for a puzzle than a robot that knows the answer: at least 40 s for each step that is one.
func _say(step: SliceTask) -> void:
	var person := 0.0
	for id in steps:
		person += maxf(steps[id], 40.0)
	var robot: float = sums.combat + sums.puzzle + sums.walk
	var whole: float = maxf(sums.combat + person + sums.walk, 1.0)
	print("MIX %s | combat %d%% puzzle %d%% walk %d%% | robot: combat %d puzzle %d walk %d s, scenes %d, stuck %d | longest without combat %d s | %d puzzles | at %s, %s" % [lv.plan.id, roundi(100.0 * sums.combat / whole), roundi(100.0 * person / whole), roundi(100.0 * sums.walk / whole), sums.combat, sums.puzzle, sums.walk, sums.scene, sums.stuck, longest, steps.size(), step.id if step else "end", "whole" if lv.stage == "won" or lv.mode == "done" or step == null else "not finished (%d s)" % robot])
