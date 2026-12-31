extends RefCounted
## part=gifts level=<id>: does he hold the power each step needs, as the level itself gives it, and still after a save is read there?
## Goes through the steps in order, each called done; before each one the game is saved and read again. Fails where a step needs a
## god's power (its mechanic says so, or the list on the screen names the power button) and he has not got it.

const NEEDS := {"twin_works": "ashvins", "wedged_rock": "ashvins", "leaning_tree": "indra", "fort_water": "indra", "chain_lift": "indra", "lamp_cart": "indra",
	"windfall": "vayu", "wind_wheel": "vayu", "smoke_pits": "vayu", "river_stairs": "varuna", "living_wall": "varuna", "river_home": "varuna", "sleeper": "varuna", "ravine": "varuna",
	"landings": "agni", "seizer_reef": "agni", "chained": "ocean", "stones": "ocean", "makara": "ocean", "long_road": "ocean", "wounded_road": "vishvakarma", "sky_towers": "garuda", "fed_posts": "vishvakarma"}
const SUN := ["rw_c2_25_cave", "rw_c2_26_sun", "rw_c2_27_maya"] ## the light is a thing he carries there, not a power

var t: Node
var lv: SliceLevel


func holds() -> Array:
	var out := []
	for g in lv.gifts.have:
		out.append("%s %d" % [g, lv.gifts.grown(g)])
	out.sort()
	return out


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	var p := lv.progress
	p.going = true
	var how: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://slice/how.json")).get(lv.plan.id, {})
	var first := true
	for m in lv.missions:
		var needs := ""
		for x in lv.extras:
			if m.id in x.d.get("opens", []) and NEEDS.has(x.d.do):
				needs = NEEDS[x.d.do]
		var button: bool = "[s_gift]" in JSON.stringify(how.get(m.id, "")) and not lv.plan.id in SUN
		var had := holds()
		if not first and lv.stage == "roam": # a won level keeps no save
			p.save()
			for x in lv.extras: # a level that is really loaded begins with a new hut, which gives him the flame once more
				if x.d.do == "widow_hut":
					x._given = false
			p.go_on()
			await t._frames(8)
			t._check(had.all(func(q): return q in holds()), "%s: a save read before \"%s\" gives him back %s (he has %s)" % [lv.plan.id, m.id, had, holds()])
		first = false
		var gives: String = str(m.d.get("gives", ""))
		for x in lv.extras:
			if m.id in x.d.get("opens", []):
				if x.d.do in ["dry_well", "wind_speaks", "widow_hut"]:
					gives = "by the way"
		if gives == "" and (needs != "" or button):
			t._check(needs in lv.gifts.have if needs != "" else not lv.gifts.have.is_empty(), "%s: \"%s\" needs %s, he has %s" % [lv.plan.id, m.id, needs if needs != "" else "a power", lv.gifts.have])
		# done, as the game itself would leave it
		m.entered = true
		if m.d.get("say", "") is String and m.d.get("say", "") != "":
			lv.story.said.append(m.d.say)
		if lv.gifts.book().has(gives):
			lv.gifts.grant(gives, false)
			if int(m.d.get("to", 0)) > 0:
				lv.gifts.grow(gives, int(m.d.to), false)
		for x in lv.extras:
			if m.id in x.d.get("opens", []) and not x.on:
				x.recall({"on": true, "given": true})
				x.on = true
		if not m.done:
			m.done = true
		await t._frames(12)
	t._check(true, "%s: %d steps, at the end he has %s" % [lv.plan.id, lv.missions.size(), holds()])
