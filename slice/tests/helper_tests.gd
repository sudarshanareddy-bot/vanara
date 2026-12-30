extends RefCounted
## People who stand by when rakshasas come (allies/helper.gd): do they take up arms, strike, and go back to
## their places? part=helpers [who=nila,rama,...], on the road into the first level.

var t: Node
var lv: SliceLevel


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	await t.main._begin()
	await t._frames(20)
	for d in lv.demons:
		d.queue_free()
	lv.demons.clear()
	lv.hero.max_hp = 1e6
	lv.hero.hp = 1e6
	var list := "nila,sugriva,soldier,laghu,rama"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("who="):
			list = a.substr(4)
	for who in list.split(","):
		await _one(who)
	var tara := SliceVanara.new()
	tara.set_meta("who", "tara")
	lv.add_child(tara)
	tara.setup("runner")
	t._check(SliceHelper.of(tara, lv) == null, "Tara does not fight")
	tara.queue_free()


func _one(who: String) -> void:
	var people: Dictionary = SliceStory.read("people").get(who, {"look": "runner"})
	var f := SliceVanara.new()
	f.set_meta("who", who)
	lv.add_child(f)
	f.setup(people.look, Color(people.get("tint", "ffffff")))
	var at := lv.world.collide(lv.hero.position + Vector3(3, 0, 1), 0.5).p as Vector3
	at.y = lv.height_at(at.x, at.z)
	f.position = at
	var help := SliceHelper.of(f, lv)
	t._check(help != null, "%s can fight" % who)
	if help == null:
		return
	for i in 20:
		t._check(not help.tick(1 / 60.0), "%s stands still while there is peace" % who) if i == 19 else help.tick(1 / 60.0)
		await t._frames(1)
	var foe := lv._spawn("grunt", at + Vector3(1.0, 0, 6.0), "film", false)
	foe.state = "chase"
	foe.visible = true
	foe.known = f.position
	var hp := foe.hp
	var far := 0.0
	for i in 60 * 12:
		help.tick(1 / 60.0)
		far = maxf(far, f.position.distance_to(at))
		await t._frames(1)
		if not is_instance_valid(foe) or foe.dead:
			break
	t._check(help.hits >= 2 and (not is_instance_valid(foe) or foe.hp < hp - 12.0), "%s strikes him (%d times, %s of %.0f left)" % [who, help.hits, foe.hp if is_instance_valid(foe) else 0.0, hp])
	t._check(far < SliceHelper.LEASH + 4.0, "and does not run far from his place (%.1f m)" % far)
	if is_instance_valid(foe):
		foe.queue_free()
	lv.demons.erase(foe)
	var secs := 0
	while help.tick(1 / 60.0) and secs < 60 * 15:
		secs += 1
		await t._frames(1)
	t._check(f.position.distance_to(at) < 0.8 and not help.fighting and not help._weapon.visible, "then he is back at his place, his hands empty (%.1f m, %.1f s)" % [f.position.distance_to(at), secs / 60.0])
	f.queue_free()
	await t._frames(3)
