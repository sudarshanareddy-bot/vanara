class_name SliceParryLesson
extends RefCounted
## The first parry, led by the hand: a level that says "teach": ["parry"] has it in its first fights, until a parry has worked.
## A dangerous one (SliceDemon.grave) strikes alone, slowly and with single blows, the others wait round him. When his weapon flashes the world nearly
## stands still and the button is shown large. Until then he neither reels nor falls, so that whoever only strikes sees it too.
## After TRIES blows without a parry (or LONGEST seconds) it lets go, and the fight is like any other.
## Called every frame by coach.gd; its line on the leaf is the lesson "parry" there.

const TRIES := 5
const LONGEST := 60.0
const SLOWER := 0.5 ## seconds he swings longer than others
const THINK := 1.1 ## real seconds between the flash and the blow, whatever "Parry timing" says
const SOFT := 0.4 ## what is left of his blows
const LEAF := 1.4 ## seconds to read the leaf before his first blow

var teacher: SliceDemon
var on := false
var over := false ## tried often enough in this level
var tries := 0
var _was := ""
var _wait := 0.0
var _whole := 0.0


func tick(real: float, seen: bool, read: float, h: SliceHero, lv: SliceLevel) -> void:
	on = false
	if over or not lv.plan.d.get("teach", []).has("parry") or SliceCoach.learned.has("parry") or not SliceCoach.enabled or not h.me.fights or h.dead:
		return _let_go()
	if not is_instance_valid(teacher) or teacher.dead or teacher.unaware() or teacher.position.distance_to(h.position) > 14.0:
		_let_go()
		_choose(h, lv)
	if teacher == null:
		return
	on = true
	_wait += real
	_whole += real
	for d in lv.demons: # one at a time
		if is_instance_valid(d) and d != teacher and not d.dead and d.position.distance_to(h.position) < 20.0:
			d.cd = maxf(d.cd, 0.6)
	h.parry._empty = 0.0 # a press too early costs nothing here
	if not seen or read < LEAF and _wait < 8.0 or not h.mover.grounded():
		teacher.cd = maxf(teacher.cd, 0.4)
	if teacher.state == "windup":
		teacher._again = false
		if teacher._glinted and h.parry.t < 0.0 and h.mover.grounded():
			lv.slow_motion(0.08, clampf(SliceParry.lead() / THINK, 0.05, 1.0))
			lv.guide.press("s_parry", "Parry now")
	if teacher.state == "strike" and _was == "windup":
		tries += 1
	_was = teacher.state
	if (tries >= TRIES or _whole > LONGEST) and teacher.state != "strike":
		over = true
		_let_go()
		on = false
		lv.hud.toast("Parrying takes practice. Any weapon that flashes white can be parried.")


func _choose(h: SliceHero, lv: SliceLevel) -> void:
	var near := 12.0
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and d.visible and d.grave and d.melee() and not d.heavy() and d.group != "boss" and not d.look.has("friend") and not d.unaware() and d.state != "dormant" and d.position.distance_to(h.position) < near:
			near = d.position.distance_to(h.position)
			teacher = d
	if teacher:
		teacher.slower = SLOWER
		teacher.dmg *= SOFT
		_was = teacher.state


func _let_go() -> void:
	if is_instance_valid(teacher):
		teacher.slower = 0.0
		teacher.dmg /= SOFT
	teacher = null
